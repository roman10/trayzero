import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../application/providers.dart';
import '../../core/clock.dart';
import '../../core/id_generator.dart';
import '../../data/repositories/project_repository.dart';
import '../../domain/entities/entities.dart';
import '../../domain/project_sequence.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/adaptive_fab.dart';
import '../common/adaptive_sheet.dart';
import '../common/complete_with_undo.dart';
import '../common/delete_with_undo.dart';
import '../common/fab_clearance.dart';
import '../common/wrapping_toolbar_height.dart';
import '../common/focus_star.dart';
import '../common/item_card.dart';
import '../common/localized_entity_labels.dart';
import '../common/project_display_labels.dart';
import '../common/undo_snack_bar.dart';
import 'add_existing_actions_sheet.dart';
import 'add_project_reference_dialog.dart';
import 'project_movement.dart';
import 'project_reference_row.dart';
import 'share_project_sheet.dart';

/// Selectable range for the project due-date picker. [firstDate] is the
/// earlier of yesterday and the existing due date so an overdue project's
/// `initialDate` never falls outside the range (a showDatePicker assertion);
/// [lastDate] likewise covers a due date set far in the future.
({DateTime first, DateTime last, DateTime initial}) projectDueDatePickerRange(
  DateTime now,
  DateTime? dueAt,
) {
  final yesterday = now.subtract(const Duration(days: 1));
  final horizon = now.add(const Duration(days: 365 * 5));
  final first = dueAt != null && dueAt.isBefore(yesterday) ? dueAt : yesterday;
  final last = dueAt != null && dueAt.isAfter(horizon) ? dueAt : horizon;
  return (first: first, last: last, initial: dueAt ?? now);
}

enum _ProjectMenuAction {
  addExisting,
  addSection,
  originalCapture,
  edit,
  status,
  share,
  delete,
}

enum _SectionMenuAction { rename, moveUp, moveDown, delete }

/// Applies a `ReorderableListView` move to an id list. `newIndex` is the
/// destination index after the item at `oldIndex` is removed — matching the
/// `onReorderItem` callback contract introduced in Flutter 3.42 (the older
/// `onReorder` shifted `newIndex` by one when moving downward; that is now
/// the framework's job). Pure so it is unit-testable without a widget tree.
List<String> reorderedActionIds(List<String> ids, int oldIndex, int newIndex) {
  final next = [...ids];
  next.insert(newIndex, next.removeAt(oldIndex));
  return next;
}

/// Reorders [live] (DB order) to follow [pendingIds]. Ids in [pendingIds]
/// come first in that order; any live item not in it (e.g. just added
/// elsewhere) keeps its DB position at the end. Pure — the caller decides
/// when the pending override is no longer needed.
List<Item> applyManualOrder(List<Item> live, List<String>? pendingIds) {
  if (pendingIds == null) return live;
  final byId = {for (final i in live) i.id: i};
  final ordered = <Item>[];
  for (final id in pendingIds) {
    final it = byId.remove(id);
    if (it != null) ordered.add(it);
  }
  ordered.addAll(live.where((i) => byId.containsKey(i.id)));
  return ordered;
}

/// The draggable list of a project: its next actions, or in a sequential
/// project every open step (next action, waiting-for, calendar) so the
/// order the user sees is the order that decides the current step.
/// Recurring Items sit outside a sequence (`isOpenProjectStep`).
List<Item> reorderableSteps(List<Item> items, {required bool sequential}) =>
    sequential
    ? items.where(isOpenProjectStep).toList()
    : items.where((i) => i.status == ItemStatus.nextAction).toList();

/// One row of a project's step list: a section header or a step.
sealed class StepListRow {
  const StepListRow();
}

final class StepListHeader extends StepListRow {
  const StepListHeader(this.section);
  final Section section;
}

final class StepListItem extends StepListRow {
  const StepListItem(this.item);
  final Item item;
}

/// [steps], in order, under their [sections] (ADR 0015): the steps in no
/// section first, then each section's header followed by its steps. A step
/// whose section no longer exists counts as in none.
List<StepListRow> stepListRows(List<Item> steps, List<Section> sections) {
  if (sections.isEmpty) return [for (final s in steps) StepListItem(s)];
  final known = {for (final s in sections) s.id};
  final bySection = <String?, List<Item>>{};
  for (final step in steps) {
    final id = known.contains(step.sectionId) ? step.sectionId : null;
    (bySection[id] ??= []).add(step);
  }
  return [
    for (final step in bySection[null] ?? const <Item>[]) StepListItem(step),
    for (final section in sections) ...[
      StepListHeader(section),
      for (final step in bySection[section.id] ?? const <Item>[])
        StepListItem(step),
    ],
  ];
}

/// Applies a drag in [rows] (same index contract as [reorderedActionIds]):
/// the new step order, and the steps that changed section. Each step belongs
/// to the section whose header is nearest above it, or to none.
({List<String> ids, Map<String, String?> sectionIds}) reorderStepRows(
  List<StepListRow> rows,
  int oldIndex,
  int newIndex,
) {
  final next = [...rows];
  next.insert(newIndex, next.removeAt(oldIndex));
  final ids = <String>[];
  final sectionIds = <String, String?>{};
  String? current;
  for (final row in next) {
    switch (row) {
      case StepListHeader(:final section):
        current = section.id;
      case StepListItem(:final item):
        ids.add(item.id);
        if (item.sectionId != current) sectionIds[item.id] = current;
    }
  }
  return (ids: ids, sectionIds: sectionIds);
}

class ProjectDetailScreen extends ConsumerStatefulWidget {
  const ProjectDetailScreen({
    required this.projectId,
    this.inboxSetup = false,
    super.key,
  });
  final String projectId;
  final bool inboxSetup;

  @override
  ConsumerState<ProjectDetailScreen> createState() =>
      ProjectDetailScreenState();
}

class ProjectDetailScreenState extends ConsumerState<ProjectDetailScreen> {
  Project? _project;
  late TextEditingController _outcome;
  String? _pendingOutcome;
  Future<void>? _outcomeWrite;
  bool _returningToInbox = false;
  bool _showAllReferences = false;

  /// Optimistic next-action order: the id sequence the user just dropped.
  /// Rendered immediately so the list never snaps back while the batched
  /// write round-trips; cleared by [_reconcilePendingOrder] once
  /// `projectItemsProvider` re-emits in this exact order.
  List<String>? _pendingOrderIds;

  /// Optimistic section moves made by the same drop, keyed by item id.
  Map<String, String?> _pendingSectionIds = const {};

  @override
  void initState() {
    super.initState();
    _outcome = TextEditingController();
    _load();
  }

  Future<void> _load() async {
    final p = await ref
        .read(projectRepositoryProvider)
        .getById(widget.projectId);
    if (!mounted || p == null) return;
    setState(() {
      _project = p;
      _outcome.text = p.outcome ?? '';
    });
  }

  @override
  void dispose() {
    _outcome.dispose();
    super.dispose();
  }

  /// Drops the optimistic override once the persisted stream has caught up
  /// to it, so a *later* external change is never masked by stale ids.
  /// Driven by `ref.listen` (post-frame), never from `build`.
  void _reconcilePendingOrder(List<Item> liveNextActions) {
    final pending = _pendingOrderIds;
    if (pending == null) return;
    final liveIds = liveNextActions.map((e) => e.id).toList();
    // Clear once the write has landed (order matches) OR once the set of
    // actions itself changed (add / complete / delete / move-out): a
    // positional override is meaningless against a different membership and
    // would otherwise mask the real list indefinitely.
    final sections = {for (final i in liveNextActions) i.id: i.sectionId};
    final caughtUp =
        listEquals(liveIds, pending) &&
        _pendingSectionIds.entries.every((e) => sections[e.key] == e.value);
    final membershipChanged = !setEquals(liveIds.toSet(), pending.toSet());
    if (caughtUp || membershipChanged) {
      setState(() {
        _pendingOrderIds = null;
        _pendingSectionIds = const {};
      });
    }
  }

  void _onReorderSteps(List<StepListRow> rows, int oldIndex, int newIndex) {
    final (:ids, :sectionIds) = reorderStepRows(rows, oldIndex, newIndex);
    setState(() {
      _pendingOrderIds = ids;
      _pendingSectionIds = {..._pendingSectionIds, ...sectionIds};
    });
    ref
        .read(reorderProjectActionsProvider)
        .call(widget.projectId, ids, sectionIds: sectionIds);
  }

  /// Asks for a section name; null when cancelled or left blank.
  Future<String?> _askSectionName(String title, {String initial = ''}) async {
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController(text: initial);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: l10n.projectSectionNameHint),
          onSubmitted: (_) => Navigator.pop(dialogContext, true),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(initial.isEmpty ? l10n.add : l10n.save),
          ),
        ],
      ),
    );
    final name = ctrl.text.trim();
    return ok == true && name.isNotEmpty ? name : null;
  }

  Future<void> _addSection() async {
    final name = await _askSectionName(
      AppLocalizations.of(context).projectSectionNewTitle,
    );
    if (name == null) return;
    await ref
        .read(projectSectionRepositoryProvider)
        .create(
          widget.projectId,
          name,
          id: ref.read(idGeneratorProvider).newId(),
        );
  }

  Future<void> _onSectionMenu(
    _SectionMenuAction action,
    Section section,
    List<Section> sections,
  ) async {
    final repository = ref.read(projectSectionRepositoryProvider);
    final l10n = AppLocalizations.of(context);
    switch (action) {
      case _SectionMenuAction.rename:
        final name = await _askSectionName(
          l10n.projectSectionRenameTitle,
          initial: section.title,
        );
        if (name != null && name != section.title) {
          await repository.rename(section.id, name);
        }
      case _SectionMenuAction.moveUp || _SectionMenuAction.moveDown:
        final ids = [for (final s in sections) s.id];
        final from = ids.indexOf(section.id);
        final to = action == _SectionMenuAction.moveUp ? from - 1 : from + 1;
        if (from < 0 || to < 0 || to >= ids.length) return;
        ids.insert(to, ids.removeAt(from));
        await repository.reorder(ids);
      case _SectionMenuAction.delete:
        final messenger = ScaffoldMessenger.of(context);
        final removal = await repository.delete(section.id);
        if (removal == null || !mounted) return;
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            undoSnackBar(
              context,
              message: l10n.projectSectionDeleted(section.title),
              onUndo: () => repository.restore(removal),
            ),
          );
    }
  }

  Future<void> _addAction({String? sectionId}) async {
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        // Title, field and buttons scroll together when large text or the
        // keyboard leaves too little height for all of them.
        scrollable: true,
        title: Text(l10n.addNextActionTitle),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: l10n.addNextActionHint),
          // The keyboard's Done / Enter acts like the Add button.
          onSubmitted: (_) => Navigator.pop(dialogContext, true),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.add),
          ),
        ],
      ),
    );
    final title = ctrl.text.trim();
    if (ok != true || title.isEmpty || !mounted) return;
    final now = ref.read(clockProvider).now();
    final id = ref.read(idGeneratorProvider).newId();
    await ref
        .read(saveItemProvider)
        .call(
          Item(
            id: id,
            title: title,
            status: ItemStatus.nextAction,
            projectId: widget.projectId,
            sectionId: sectionId,
            createdAt: now,
            updatedAt: now,
          ),
        );
    if (widget.inboxSetup &&
        mounted &&
        ModalRoute.of(context)?.isCurrent == true) {
      _openItem(id);
    }
  }

  Future<void> _addReference(Project project) => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => AddProjectReferenceDialog(project: project),
  );

  Future<void> _returnToInbox() async {
    if (_returningToInbox) return;
    _returningToInbox = true;
    try {
      await commitOutcome();
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        context.pop();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).saveError)),
        );
      }
    } finally {
      _returningToInbox = false;
    }
  }

  /// Pulls already-captured next actions that belong to no project into
  /// this one — the missing inverse of "Add action" (which creates fresh).
  Future<void> _addExistingAction() async {
    final picked = await showAdaptiveSheet<List<Item>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const AddExistingActionsSheet(),
    );
    if (picked == null || !mounted) return;
    final move = ref.read(moveItemToProjectProvider);
    final projectId = widget.projectId;
    for (final a in picked) {
      await move(a, projectId);
    }
  }

  Future<void> _onMenu(
    _ProjectMenuAction action,
    List<Area> areas,
    Item? originalCapture,
  ) async {
    switch (action) {
      case _ProjectMenuAction.addExisting:
        await _addExistingAction();
      case _ProjectMenuAction.addSection:
        await _addSection();
      case _ProjectMenuAction.originalCapture:
        if (originalCapture != null) {
          await context.pushNamed(
            'item',
            pathParameters: {'id': originalCapture.id},
          );
        }
      case _ProjectMenuAction.edit:
        await _editProject(areas);
      case _ProjectMenuAction.status:
        await _pickStatus();
      case _ProjectMenuAction.share:
        final project = _project;
        if (project != null) {
          await showShareProjectSheet(context, project: project);
        }
      case _ProjectMenuAction.delete:
        await _delete();
    }
  }

  Future<void> _pickStatus() async {
    final current = _project?.status;
    final l10n = AppLocalizations.of(context);
    final picked = await showDialog<ProjectStatus>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(l10n.projectChangeStatus),
        children: [
          for (final s in ProjectStatus.values)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, s),
              child: Row(
                children: [
                  Expanded(child: Text(s.localizedLabel(l10n))),
                  if (s == current) const Icon(Icons.check, size: 20),
                ],
              ),
            ),
        ],
      ),
    );
    if (picked != null && picked != current) await _changeStatus(picked);
  }

  /// Sets the status, then confirms it in a snackbar whose Undo puts the
  /// previous status back.
  Future<void> _changeStatus(ProjectStatus s) async {
    final previous = _project?.status;
    if (previous == null) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    // Read up front so an Undo tapped after this screen closed still applies.
    final id = widget.projectId;
    final repository = ref.read(projectRepositoryProvider);
    final clock = ref.read(clockProvider);
    Future<void> write(ProjectStatus status) async {
      final now = clock.now();
      await repository.changeStatus(id, status, now);
      if (mounted) {
        setState(
          () => _project = _project!.copyWith(status: status, updatedAt: now),
        );
      }
    }

    await write(s);
    if (!mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        undoSnackBar(
          context,
          message: l10n.projectStatusChanged(s.name),
          onUndo: () => write(previous),
        ),
      );
  }

  Future<void> _setSequential(bool sequential) async {
    if (_project == null) return;
    final now = ref.read(clockProvider).now();
    await ref
        .read(projectRepositoryProvider)
        .setSequential(widget.projectId, sequential, now);
    if (mounted) {
      setState(
        () => _project = _project!.copyWith(
          sequential: sequential,
          updatedAt: now,
        ),
      );
    }
  }

  Future<void> _saveOutcome(String text) async {
    _pendingOutcome = text.trim();
    try {
      await commitOutcome();
    } catch (_) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.saveError),
            action: SnackBarAction(
              label: l10n.retry,
              onPressed: () => _saveOutcome(_outcome.text),
            ),
          ),
        );
    }
  }

  /// Wait for the inline outcome write before leaving via main navigation.
  Future<void> commitOutcome() {
    if (_pendingOutcome == null) return Future.value();
    return _outcomeWrite ??= _flushOutcome(
      widget.projectId,
      ref.read(projectRepositoryProvider),
      ref.read(clockProvider),
    ).whenComplete(() => _outcomeWrite = null);
  }

  Future<void> _flushOutcome(
    String id,
    ProjectRepository repository,
    Clock clock,
  ) async {
    // An older write must finish before the latest edit can be persisted.
    while (true) {
      final text = _pendingOutcome;
      if (text == null) return;
      final outcome = text.isEmpty ? null : text;
      final now = clock.now();
      await repository.updateOutcome(id, outcome, now);
      if (_pendingOutcome == text) _pendingOutcome = null;
      if (mounted) {
        setState(() {
          _project = _project!.copyWith(
            outcome: outcome,
            updatedAt: now,
            clearOutcome: outcome == null,
          );
        });
      }
    }
  }

  Future<void> _editProject(List<Area> areas) async {
    if (_project == null) return;
    final l10n = AppLocalizations.of(context);
    final p = _project!;
    final titleCtrl = TextEditingController(text: p.title);
    String? areaId = p.areaId;
    DateTime? dueAt = p.dueAt;
    String? titleError;

    final ok = await showAdaptiveSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.editProject,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l10n.projectName,
                    hintText: l10n.projectNameHint,
                    errorText: titleError,
                  ),
                  onChanged: titleError == null
                      ? null
                      : (_) => setSheetState(() => titleError = null),
                ),
                if (areas.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String?>(
                    initialValue: areaId,
                    decoration: InputDecoration(
                      labelText: l10n.areaOfFocusOptional,
                    ),
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(l10n.unfiledOption),
                      ),
                      for (final a in areas)
                        DropdownMenuItem<String?>(
                          value: a.id,
                          child: Text(a.name),
                        ),
                    ],
                    onChanged: (v) => setSheetState(() => areaId = v),
                  ),
                ],
                const SizedBox(height: 4),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.event_outlined,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: Text(l10n.dueDate),
                  subtitle: Text(
                    dueAt == null
                        ? l10n.notSet
                        : DateFormat.yMMMd().format(dueAt!),
                  ),
                  trailing: dueAt == null
                      ? const Icon(Icons.add)
                      : IconButton(
                          tooltip: l10n.clearDate,
                          icon: const Icon(Icons.close),
                          onPressed: () => setSheetState(() => dueAt = null),
                        ),
                  onTap: () async {
                    final now = ref.read(clockProvider).now();
                    final range = projectDueDatePickerRange(now, dueAt);
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: range.first,
                      lastDate: range.last,
                      initialDate: range.initial,
                    );
                    if (picked == null) return;
                    setSheetState(() => dueAt = picked);
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(l10n.cancel),
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      icon: const Icon(Icons.check),
                      label: Text(l10n.save),
                      onPressed: () {
                        if (titleCtrl.text.trim().isEmpty) {
                          setSheetState(
                            () => titleError = l10n.projectNameRequired,
                          );
                          return;
                        }
                        Navigator.pop(context, true);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final title = titleCtrl.text.trim();
    titleCtrl.dispose();
    if (ok != true || title.isEmpty) return;
    final now = ref.read(clockProvider).now();
    await ref.read(projectRepositoryProvider).updateDetails(
      widget.projectId,
      title: title,
      areaId: areaId,
      dueAt: dueAt,
      now: now,
    );
    if (mounted) {
      setState(() {
        _project = _project!.copyWith(
          title: title,
          areaId: areaId,
          clearArea: areaId == null,
          dueAt: dueAt,
          clearDueAt: dueAt == null,
          updatedAt: now,
        );
      });
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.deleteProjectConfirmTitle),
        content: Text(l10n.deleteProjectWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(projectRepositoryProvider).delete(widget.projectId);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    // Reconcile the optimistic order off the build path: once the persisted
    // stream matches the pending drop, drop the override. Registered before
    // the early return so the subscription is consistent across all builds.
    ref.listen(projectItemsProvider(widget.projectId), (_, next) {
      _reconcilePendingOrder(
        reorderableSteps(
          next.valueOrNull ?? const <Item>[],
          sequential: _project?.sequential ?? false,
        ),
      );
    });
    // The status can change outside this screen, e.g. closing the project
    // from the prompt shown after its last step is completed.
    ref.listen(projectsProvider, (_, next) {
      final current = _project;
      final status = next.valueOrNull
          ?.where((p) => p.id == widget.projectId)
          .firstOrNull
          ?.status;
      if (current != null && status != null && status != current.status) {
        setState(() => _project = current.copyWith(status: status));
      }
    });
    if (_project == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final p = _project!;
    final items =
        ref.watch(projectItemsProvider(widget.projectId)).valueOrNull ??
        const [];
    final liveNextActions = reorderableSteps(items, sequential: p.sequential);
    final nextActions = [
      for (final item in applyManualOrder(liveNextActions, _pendingOrderIds))
        _pendingSectionIds.containsKey(item.id)
            ? item.copyWith(
                sectionId: _pendingSectionIds[item.id],
                clearSection: _pendingSectionIds[item.id] == null,
              )
            : item,
    ];
    final sections =
        ref.watch(projectSectionListProvider(widget.projectId)).valueOrNull ??
        const <Section>[];
    final rows = stepListRows(nextActions, sections);
    final inList = {for (final i in liveNextActions) i.id};
    // Recurring next actions sit outside a sequential project's step list.
    final unsequenced = [
      for (final i in items)
        if (p.sequential &&
            i.status == ItemStatus.nextAction &&
            !inList.contains(i.id))
          i,
    ];
    final waiting = items
        .where((i) => i.status == ItemStatus.waiting && !inList.contains(i.id))
        .toList();
    final scheduled = items
        .where((i) => i.status == ItemStatus.calendar && !inList.contains(i.id))
        .toList();
    // Judged on the shown order, so a drop moves the current step at once.
    final stepStates = p.sequential
        ? projectStepStates([
            for (var i = 0; i < nextActions.length; i++)
              _pendingOrderIds == null
                  ? nextActions[i]
                  : nextActions[i].copyWith(projectSortOrder: i),
          ], allSteps: true)
        : const <String, ProjectStepState>{};
    const referencePreviewLimit = 2;
    final references =
        items.where((item) => item.status == ItemStatus.reference).toList()
          ..sort((a, b) {
            final date = b.createdAt.compareTo(a.createdAt);
            return date == 0
                ? b.projectSortOrder.compareTo(a.projectSortOrder)
                : date;
          });
    final visibleReferences = _showAllReferences
        ? references
        : references.take(referencePreviewLimit);
    final someday = items.where((i) => i.status == ItemStatus.someday).toList();
    final originalCapture = items
        .where((item) => item.status == ItemStatus.project)
        .firstOrNull;
    final needsClarifying = items
        .where((i) => i.status == ItemStatus.inbox)
        .toList();
    final completed =
        ref
            .watch(completedProjectItemsProvider(widget.projectId))
            .valueOrNull ??
        const <Item>[];
    final movement = projectMovement(items);
    final showBanner =
        p.status == ProjectStatus.active && movement != ProjectMovement.healthy;
    final areas = ref.watch(areasProvider).valueOrNull ?? const <Area>[];
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    final qualifiers = {
      for (final section in [
        nextActions,
        waiting,
        scheduled,
        someday,
        needsClarifying,
        completed,
      ])
        ...taskAreaQualifiers(section, [p], areas, l10n),
    };

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: wrappingToolbarHeight(context),
        leading: widget.inboxSetup
            ? BackButton(onPressed: _returnToInbox)
            : null,
        // Titles are user-written outcomes; allow two lines before ellipsis
        // since the actions collapse into a single overflow menu.
        title: Text(
          ref.watch(
                projectDisplayLabelsProvider(
                  l10n,
                ).select((labels) => labels[p.id]?.text),
              ) ??
              p.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          PopupMenuButton<_ProjectMenuAction>(
            key: const Key('project-menu'),
            onSelected: (a) => _onMenu(a, areas, originalCapture),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _ProjectMenuAction.addExisting,
                child: Text(l10n.addExistingActions),
              ),
              PopupMenuItem(
                value: _ProjectMenuAction.addSection,
                child: Text(l10n.projectAddSection),
              ),
              if (originalCapture != null)
                PopupMenuItem(
                  value: _ProjectMenuAction.originalCapture,
                  child: Text(l10n.projectOriginalCapture),
                ),
              PopupMenuItem(
                value: _ProjectMenuAction.edit,
                child: Text(l10n.editProject),
              ),
              PopupMenuItem(
                value: _ProjectMenuAction.status,
                child: Text(l10n.projectChangeStatus),
              ),
              PopupMenuItem(
                key: const Key('project-menu-share'),
                value: _ProjectMenuAction.share,
                child: Text(l10n.projectShare),
              ),
              PopupMenuItem(
                value: _ProjectMenuAction.delete,
                child: Text(l10n.delete, style: TextStyle(color: scheme.error)),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: widget.inboxSetup
          ? SafeArea(
              top: false,
              child: Center(
                heightFactor: 1,
                child: TextButton.icon(
                  onPressed: _returnToInbox,
                  icon: const Icon(Icons.arrow_back),
                  label: Text(
                    l10n.processBackToInbox,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            )
          : null,
      floatingActionButton: AdaptiveExtendedFab(
        onPressed: () => _addAction(),
        icon: const Icon(Icons.add_task),
        label: l10n.addActionFab,
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(16, 8, 16, fabClearance(context)),
          children: [
            // An inactive project's actions are missing from Do; say so
            // here, where they are still listed (`project_availability`).
            if (p.status != ProjectStatus.active) ...[
              _InactiveStatusBanner(
                status: p.status,
                onMakeActive: () => _changeStatus(ProjectStatus.active),
              ),
              const SizedBox(height: 12),
            ],
            if (showBanner) _MovementBanner(movement: movement),
            if (showBanner) const SizedBox(height: 12),
            _SectionHeader(l10n.outcomeSection),
            TextField(
              controller: _outcome,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(hintText: l10n.projectOutcomeHint),
              onChanged: _saveOutcome,
            ),
            const SizedBox(height: 20),
            _SectionHeader(
              p.sequential ? l10n.projectStepsSection : l10n.nextActionsSection,
            ),
            SegmentedButton<bool>(
              key: const Key('project-sequence-mode'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: false,
                  icon: const Icon(Icons.view_stream_outlined),
                  label: Text(l10n.projectModeParallel, softWrap: false),
                ),
                ButtonSegment(
                  value: true,
                  icon: const Icon(Icons.format_list_numbered),
                  label: Text(l10n.projectModeSequential, softWrap: false),
                ),
              ],
              selected: {p.sequential},
              onSelectionChanged: (s) => _setSequential(s.single),
            ),
            if (p.sequential)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  sections.isEmpty
                      ? l10n.projectSequentialHint
                      : l10n.projectSequentialSectionsHint,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            if (nextActions.isEmpty)
              Text(
                l10n.noNextActionsMessage,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            if (rows.isNotEmpty)
              ReorderableListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                onReorderItem: (oldIndex, newIndex) =>
                    _onReorderSteps(rows, oldIndex, newIndex),
                children: [
                  for (final (i, row) in rows.indexed)
                    switch (row) {
                      StepListHeader(:final section) => _ProjectSectionHeader(
                        key: ValueKey('project-section-${section.id}'),
                        section: section,
                        canMoveUp: section != sections.first,
                        canMoveDown: section != sections.last,
                        onAdd: () => _addAction(sectionId: section.id),
                        onMenu: (action) =>
                            _onSectionMenu(action, section, sections),
                      ),
                      StepListItem(:final item) => Padding(
                        key: ValueKey(item.id),
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: ItemCard(
                                item: item,
                                areaQualifier: qualifiers[item.id],
                                showProject: false,
                                projectStep: stepStates[item.id],
                                onTap: () => _openItem(item.id),
                                onComplete: () =>
                                    completeWithUndo(context, ref, item.id),
                                onDelete: () =>
                                    deleteWithUndo(context, ref, item.id),
                                onToggleFocus: () =>
                                    toggleTodayFocus(context, ref, item),
                              ),
                            ),
                            ReorderableDragStartListener(
                              index: i,
                              child: Semantics(
                                label: l10n.reorderHandle,
                                child: SizedBox(
                                  width: kMinInteractiveDimension,
                                  height: kMinInteractiveDimension,
                                  child: Icon(
                                    Icons.drag_handle,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    },
                ],
              ),
            for (final a in unsequenced)
              _liveCard(a, qualifiers[a.id], complete: true),
            if (waiting.isNotEmpty) ...[
              const SizedBox(height: 20),
              _SectionHeader(l10n.waitingFor),
              for (final w in waiting) _liveCard(w, qualifiers[w.id]),
            ],
            const SizedBox(height: 12),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              children: [
                Text(
                  (references.isEmpty
                          ? l10n.reference
                          : l10n.projectReferenceCount(references.length))
                      .toUpperCase(),
                  style: _sectionLabelStyle(scheme),
                ),
                TextButton.icon(
                  onPressed: () => _addReference(p),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.projectAddReference),
                ),
              ],
            ),
            for (final item in visibleReferences)
              ProjectReferenceRow(
                key: ValueKey(item.id),
                item: item,
                onTap: () => _openItem(item.id, reference: true),
              ),
            if (references.length > referencePreviewLimit)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () =>
                      setState(() => _showAllReferences = !_showAllReferences),
                  child: Text(
                    _showAllReferences
                        ? l10n.projectShowFewerReferences
                        : l10n.projectShowAllReferences(references.length),
                  ),
                ),
              ),
            // Deferred and finished items stay collapsed so the screen
            // keeps the work to do next in view.
            if (scheduled.isNotEmpty)
              _CollapsibleSection(
                key: const ValueKey('section-scheduled'),
                label: l10n.scheduled,
                count: scheduled.length,
                children: [
                  for (final i in scheduled) _liveCard(i, qualifiers[i.id]),
                ],
              ),
            if (needsClarifying.isNotEmpty)
              _CollapsibleSection(
                key: const ValueKey('section-needs-clarifying'),
                label: l10n.needsClarifying,
                count: needsClarifying.length,
                children: [
                  for (final i in needsClarifying) _liveCard(i, qualifiers[i.id]),
                ],
              ),
            if (someday.isNotEmpty)
              _CollapsibleSection(
                key: const ValueKey('section-someday'),
                label: l10n.someday,
                count: someday.length,
                children: [
                  for (final i in someday) _liveCard(i, qualifiers[i.id]),
                ],
              ),
            if (completed.isNotEmpty)
              _CollapsibleSection(
                key: const ValueKey('section-completed'),
                label: l10n.completed,
                count: completed.length,
                children: [
                  for (final i in completed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ItemCard(
                        item: i,
                        areaQualifier: qualifiers[i.id],
                        showProject: false,
                        onTap: () => _openItem(i.id),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  void _openItem(String id, {bool reference = false}) => context.push(
    Uri(
      path: '/item/$id',
      queryParameters: widget.inboxSetup
          ? (reference ? {'referenceProject': widget.projectId} : null)
          : {'project': widget.projectId},
    ).toString(),
  );

  /// A card for a non-active project item (scheduled / inbox /
  /// someday). Mirrors the "Waiting for" idiom: tap opens the item, swipe
  /// deletes. No complete affordance — these aren't next actions.
  Widget _liveCard(Item item, String? areaQualifier, {bool complete = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: ItemCard(
      item: item,
      showProject: false,
      areaQualifier: areaQualifier,
      onTap: () => _openItem(item.id),
      onComplete: complete
          ? () => completeWithUndo(context, ref, item.id)
          : null,
      onDelete: () => deleteWithUndo(context, ref, item.id),
      // Shown only for Waiting and Calendar Items (see `canFocus`).
      onToggleFocus: () => toggleTodayFocus(context, ref, item),
    ),
  );
}

/// A section whose body collapses behind its header. Used for the project's
/// secondary lists so a busy project doesn't bury its next actions. Default
/// collapsed; the count stays visible while collapsed so "Completed (5)"
/// reads as a progress signal at a glance.
class _CollapsibleSection extends StatefulWidget {
  const _CollapsibleSection({
    super.key,
    required this.label,
    required this.count,
    required this.children,
  });
  final String label;
  final int count;
  final List<Widget> children;

  @override
  State<_CollapsibleSection> createState() => _CollapsibleSectionState();
}

class _CollapsibleSectionState extends State<_CollapsibleSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Text(
                  '${widget.label.toUpperCase()} (${widget.count})',
                  style: _sectionLabelStyle(scheme),
                ),
                const Spacer(),
                Icon(
                  _expanded ? Icons.expand_less : Icons.expand_more,
                  size: 20,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
        if (_expanded) ...[const SizedBox(height: 8), ...widget.children],
      ],
    );
  }
}

/// The shared look of every section label on this screen (plain headers and
/// collapsible ones alike), so the two never drift apart.
TextStyle _sectionLabelStyle(ColorScheme scheme) => TextStyle(
  fontSize: 11.5,
  letterSpacing: 0.6,
  fontWeight: FontWeight.w600,
  color: scheme.onSurfaceVariant,
);

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      label.toUpperCase(),
      style: _sectionLabelStyle(Theme.of(context).colorScheme),
    ),
  );
}

/// A project section's header (ADR 0015): the same quiet label as the
/// screen's other headers, with an add button and a menu.
class _ProjectSectionHeader extends StatelessWidget {
  const _ProjectSectionHeader({
    super.key,
    required this.section,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onAdd,
    required this.onMenu,
  });
  final Section section;
  final bool canMoveUp;
  final bool canMoveDown;
  final VoidCallback onAdd;
  final ValueChanged<_SectionMenuAction> onMenu;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          // The user's own casing, a step stronger than the screen's
          // uppercase labels, so a section reads as a group inside the
          // steps rather than as another part of the screen like Waiting.
          Expanded(
            child: Text(
              section.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.projectSectionAddAction(section.title),
            visualDensity: VisualDensity.compact,
            iconSize: 20,
            color: scheme.onSurfaceVariant,
            onPressed: onAdd,
            icon: const Icon(Icons.add),
          ),
          PopupMenuButton<_SectionMenuAction>(
            tooltip: l10n.projectSectionOptions,
            style: const ButtonStyle(visualDensity: VisualDensity.compact),
            iconSize: 20,
            iconColor: scheme.onSurfaceVariant,
            onSelected: onMenu,
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _SectionMenuAction.rename,
                child: Text(l10n.projectSectionRename),
              ),
              if (canMoveUp)
                PopupMenuItem(
                  value: _SectionMenuAction.moveUp,
                  child: Text(l10n.projectSectionMoveUp),
                ),
              if (canMoveDown)
                PopupMenuItem(
                  value: _SectionMenuAction.moveDown,
                  child: Text(l10n.projectSectionMoveDown),
                ),
              PopupMenuItem(
                value: _SectionMenuAction.delete,
                child: Text(
                  l10n.projectSectionDelete,
                  style: TextStyle(color: scheme.error),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A calm notice on a project that is on hold, someday, done or dropped: it
/// names the status, explains that the project's actions are hidden from
/// Do, and offers to make the project active again. Neutral colours, unlike
/// the movement banner, because nothing here needs fixing.
class _InactiveStatusBanner extends StatelessWidget {
  const _InactiveStatusBanner({
    required this.status,
    required this.onMakeActive,
  });
  final ProjectStatus status;
  final VoidCallback onMakeActive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final icon = switch (status) {
      ProjectStatus.onHold => Icons.pause_circle_outline,
      ProjectStatus.someday => Icons.cloud_outlined,
      ProjectStatus.done => Icons.check_circle_outline,
      ProjectStatus.dropped => Icons.do_not_disturb_on_outlined,
      ProjectStatus.active => throw StateError(
        'an active project should not render a status banner',
      ),
    };
    return Semantics(
      container: true,
      child: Container(
        key: const Key('project-status-banner'),
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: scheme.onSurfaceVariant),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    status.localizedLabel(l10n),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.projectInactiveBanner,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                  // Below the text rather than beside it, so a long label
                  // at large text wraps instead of squeezing the message.
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: onMakeActive,
                      child: Text(l10n.projectMakeActive),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MovementBanner extends StatelessWidget {
  const _MovementBanner({required this.movement});
  final ProjectMovement movement;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg, icon, message) = switch (movement) {
      ProjectMovement.stalled => (
        scheme.errorContainer,
        scheme.onErrorContainer,
        Icons.warning_amber_rounded,
        AppLocalizations.of(context).projectStalledBanner,
      ),
      ProjectMovement.awaiting => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
        Icons.hourglass_bottom_rounded,
        AppLocalizations.of(context).projectAwaitingBanner,
      ),
      ProjectMovement.healthy => throw StateError(
        'healthy movement should not render a banner',
      ),
    };
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: fg),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message, style: TextStyle(color: fg)),
          ),
        ],
      ),
    );
  }
}
