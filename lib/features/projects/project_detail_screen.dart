import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../common/calendar_aware_date_picker.dart';
import '../../application/providers.dart';
import '../../core/clock.dart';
import '../../core/id_generator.dart';
import '../../core/platform_capabilities.dart';
import '../../data/repositories/project_repository.dart';
import '../../domain/entities/entities.dart';
import '../../domain/new_action_context.dart';
import '../../domain/next_action_draft.dart';
import '../../domain/project_sequence.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/adaptive_fab.dart';
import '../common/adaptive_sheet.dart';
import '../common/complete_with_undo.dart';
import '../common/delete_with_undo.dart';
import '../common/desktop_menu.dart';
import '../common/fab_clearance.dart';
import '../common/wrapping_toolbar_height.dart';
import '../common/focus_star.dart';
import '../common/item_card.dart';
import '../common/localized_dates.dart';
import '../common/item_list_selection.dart';
import '../common/leave_guard.dart';
import '../common/localized_entity_labels.dart';
import '../common/manual_order.dart';
import '../common/project_display_labels.dart';
import '../common/undo_snack_bar.dart';
import '../shell/desktop_toolbar.dart' show ShellAppBar;
import 'add_existing_actions_sheet.dart';
import 'add_next_action_dialog.dart';
import 'add_project_reference_dialog.dart';
import 'project_movement.dart';
import 'project_outline.dart';
import 'project_outline_action_draft.dart';
import 'project_outline_header.dart';
import 'project_reference_row.dart';
import 'project_slivers.dart';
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

/// What a project section's menu can do.
enum ProjectSectionAction { rename, moveUp, moveDown, delete, together, individually }

List<PopupMenuEntry<ProjectSectionAction>> phaseOrderMenu(AppLocalizations l10n, Section section) => [
  appCheckedMenuItem(value: ProjectSectionAction.together,
    checked: !section.oneAtATime, child: Text(l10n.projectAllAtOnce)),
  appCheckedMenuItem(value: ProjectSectionAction.individually,
    checked: section.oneAtATime, child: Text(l10n.projectOneAtATime)),
  AppMenuDivider<ProjectSectionAction>(),
];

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
    this.onOpenItem,
    this.selectedItemId,
    super.key,
  });
  final String projectId;
  final bool inboxSetup;

  /// Beside the desktop inspector (see `ProjectItemWorkspace`): shows an item
  /// in it instead of pushing a route. [selectedItemId] is the open one.
  final ValueChanged<String>? onOpenItem;
  final String? selectedItemId;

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

  /// The card layout's secondary lists that are open, by key.
  final _openLists = <String>{};

  /// Whether the desktop outline is showing; it has its own add button.
  final _outlineFits = ValueNotifier<bool>(false);
  final _outlineActionDraft = isDesktop ? ProjectOutlineActionDraft() : null;

  /// Optimistic next-action order: the id sequence the user just dropped.
  /// Rendered immediately so the list never snaps back while the batched
  /// write round-trips; cleared by [_reconcilePendingOrder] once
  /// `projectItemsProvider` re-emits in this exact order.
  final _expandedPhases = <String>{};
  List<String>? _pendingOrderIds;

  /// Optimistic section moves made by the same drop, keyed by item id.
  Map<String, String?> _pendingSectionIds = const {};

  @override
  void initState() {
    super.initState();
    _outcome = TextEditingController();
    addLeaveGuard(_beforeLeaving);
    _load();
  }

  /// Opening another place waits for the outcome being written.
  Future<bool> _beforeLeaving() async {
    try {
      await commitOutcome();
      return true;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context).saveError)),
          );
      }
      return false;
    }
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
    removeLeaveGuard(_beforeLeaving);
    _outcome.dispose();
    _outlineFits.dispose();
    _outlineActionDraft?.dispose();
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
    final reorder = ref.read(reorderProjectActionsProvider);
    // Beside the desktop inspector the open step goes through its editor, so
    // a stale draft cannot write the old order or section back.
    final open = ItemListSelectionScope.maybeOf(context)?.selectedId;
    runItemListAction(
      context,
      ref,
      open != null && ids.contains(open) ? open : '',
      (_) => reorder(widget.projectId, ids, sectionIds: sectionIds),
    );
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
    ProjectSectionAction action,
    Section section,
    List<Section> sections,
  ) async {
    final repository = ref.read(projectSectionRepositoryProvider);
    final l10n = AppLocalizations.of(context);
    switch (action) {
      case ProjectSectionAction.together || ProjectSectionAction.individually:
        await repository.setOneAtATime(section.id, action == ProjectSectionAction.individually);
      case ProjectSectionAction.rename:
        final name = await _askSectionName(
          l10n.projectSectionRenameTitle,
          initial: section.title,
        );
        if (name != null && name != section.title) {
          await repository.rename(section.id, name);
        }
      case ProjectSectionAction.moveUp || ProjectSectionAction.moveDown:
        final ids = [for (final s in sections) s.id];
        final from = ids.indexOf(section.id);
        final to = action == ProjectSectionAction.moveUp ? from - 1 : from + 1;
        if (from < 0 || to < 0 || to >= ids.length) return;
        ids.insert(to, ids.removeAt(from));
        await repository.reorder(ids);
      case ProjectSectionAction.delete:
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
    final added = await showAddNextActionDialog(
      context,
      projectId: widget.projectId,
      sectionId: sectionId,
      canContinue: true,
    );
    if (added != null) _openDuringSetup(added);
  }

  /// Saves a next action typed in the desktop outline (in [sectionId], if
  /// given).
  Future<void> _createAction(NextActionDraft draft, {String? sectionId}) async {
    final added = await ref
        .read(addProjectNextActionProvider)
        .call(
          widget.projectId,
          draft.title,
          context: const NewActionContext.byDefault().orTyped(draft.contextId),
          sectionId: sectionId,
        );
    _openDuringSetup(added);
  }

  /// Setting up a project from the Inbox goes on to the new action.
  void _openDuringSetup(Item added) {
    if (widget.inboxSetup &&
        mounted &&
        ModalRoute.of(context)?.isCurrent == true) {
      _openItem(added.id);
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
    await ref.read(moveItemToProjectProvider).many(picked, widget.projectId);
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

  Future<void> _chooseMode(Project project, List<Section> sections) async {
    final l10n = AppLocalizations.of(context);
    final mode = await showAdaptiveSheet<ProjectMode>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(child: ListView(shrinkWrap: true, children: [
        for (final mode in ProjectMode.values)
          ListTile(
            title: Text(projectModeLabel(l10n, mode)),
            subtitle: switch (mode) {
              ProjectMode.parallel => null,
              ProjectMode.sequential => Text(sections.isEmpty ? l10n.projectSequentialHint : l10n.projectSequentialSectionsHint),
              ProjectMode.phases => Text(l10n.projectPhasesHint),
            },
            trailing: project.mode == mode ? const Icon(Icons.check) : null,
            onTap: () => Navigator.pop(sheet, mode),
          ),
      ])),
    );
    if (mounted && mode != null && mode != project.mode) await _setMode(mode);
  }

  Future<void> _setMode(ProjectMode mode) async {
    if (_project == null) return;
    final now = ref.read(clockProvider).now();
    await ref
        .read(projectRepositoryProvider)
        .setMode(widget.projectId, mode, now);
    if (mounted) {
      setState(
        () => _project = _project!.copyWith(
          sequential: mode != ProjectMode.parallel,
          phased: mode == ProjectMode.phases,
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

  Future<void> _pickDue(Project p) async {
    final now = ref.read(clockProvider).now();
    final range = projectDueDatePickerRange(now, p.dueAt);
    final picked = await showCalendarAwareDatePicker(
      context: context,
      firstDate: range.first,
      lastDate: range.last,
      initialDate: range.initial,
      excludeId: p.id,
    );
    if (picked == null || !mounted) return;
    await _setDue(picked);
  }

  Future<void> _setDue(DateTime? dueAt) async {
    final p = _project;
    if (p == null) return;
    final now = ref.read(clockProvider).now();
    await ref
        .read(projectRepositoryProvider)
        .updateDetails(
          p.id,
          title: p.title,
          areaId: p.areaId,
          dueAt: dueAt,
          now: now,
        );
    if (!mounted || _project == null) return;
    setState(() {
      _project = _project!.copyWith(
        dueAt: dueAt,
        clearDueAt: dueAt == null,
        updatedAt: now,
      );
    });
  }

  Future<void> _editProject(List<Area> areas) async {
    if (_project == null) return;
    // The stored project: its default context may have been deleted or merged
    // since this screen loaded.
    final p = await ref
        .read(projectRepositoryProvider)
        .getById(widget.projectId);
    if (p == null || !mounted) return;
    final edit = await showAdaptiveSheet<_ProjectEdit>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _EditProjectSheet(project: p, areas: areas),
    );
    if (edit == null || !mounted) return;
    final now = ref.read(clockProvider).now();
    await ref
        .read(projectRepositoryProvider)
        .updateDetails(
          widget.projectId,
          title: edit.title,
          areaId: edit.areaId,
          dueAt: edit.dueAt,
          // An unchanged date keeps what it is (a date, or a moment).
          dueDateOnly: edit.dueAt == p.dueAt ? p.dueDateOnly : null,
          now: now,
          defaultContextId: () => edit.defaultContextId,
        );
    if (mounted) {
      setState(() {
        _project = _project!.copyWith(
          title: edit.title,
          areaId: edit.areaId,
          clearArea: edit.areaId == null,
          dueAt: edit.dueAt,
          clearDueAt: edit.dueAt == null,
          defaultContextId: edit.defaultContextId,
          clearDefaultContext: edit.defaultContextId == null,
          updatedAt: now,
        );
      });
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteProjectConfirmTitle),
        content: Text(l10n.deleteProjectWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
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
    // Keep the open screen in step with status changes and synced modes.
    ref.listen(projectsProvider, (_, next) {
      final current = _project;
      final updated = next.valueOrNull
          ?.where((p) => p.id == widget.projectId)
          .firstOrNull;
      if (current != null && updated != null &&
          (updated.status != current.status || updated.mode != current.mode)) {
        setState(() => _project = current.copyWith(
          status: updated.status,
          sequential: updated.sequential,
          phased: updated.phased,
        ));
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
    final active = p.phased ? activePhase(nextActions, sections) : null;
    final phaseIndex = active == null ? -1 : sections.indexOf(active);
    final upcoming = <String>{
      if (phaseIndex >= 0)
        for (final s in sections.skip(phaseIndex + 1)) s.id,
    };
    // Keep the full ordering for drag writes, even across folded phases.
    final visibleRows = upcoming.isEmpty ? rows : [
      for (final row in rows)
        if (row is! StepListItem || !upcoming.contains(row.item.sectionId) ||
            _expandedPhases.contains(row.item.sectionId)) row,
    ];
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
          ], allSteps: true, phases: p.phased ? sections : null)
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
        : references.take(referencePreviewLimit).toList();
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
          // The desktop outline's header has these, with its own menu.
          ValueListenableBuilder<bool>(
            valueListenable: _outlineFits,
            builder: (_, outline, menu) =>
                outline ? const SizedBox.shrink() : menu!,
            child: PopupMenuButton<_ProjectMenuAction>(
              key: const Key('project-menu'),
              onSelected: (a) => _onMenu(a, areas, originalCapture),
              itemBuilder: (_) => [
                AppMenuItem(
                  value: _ProjectMenuAction.addExisting,
                  child: Text(l10n.addExistingActions),
                ),
                AppMenuItem(
                  value: _ProjectMenuAction.addSection,
                  child: Text(l10n.projectAddSection),
                ),
                if (originalCapture != null)
                  AppMenuItem(
                    value: _ProjectMenuAction.originalCapture,
                    child: Text(l10n.projectOriginalCapture),
                  ),
                AppMenuItem(
                  value: _ProjectMenuAction.edit,
                  child: Text(l10n.editProject),
                ),
                AppMenuItem(
                  value: _ProjectMenuAction.status,
                  child: Text(l10n.projectChangeStatus),
                ),
                AppMenuItem(
                  key: const Key('project-menu-share'),
                  value: _ProjectMenuAction.share,
                  child: Text(l10n.projectShare),
                ),
                AppMenuItem(
                  value: _ProjectMenuAction.delete,
                  child: Text(
                    l10n.delete,
                    style: TextStyle(color: scheme.error),
                  ),
                ),
              ],
            ),
          ),
        ],
      ).inShell(context),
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
      floatingActionButton: isDesktop
          ? ValueListenableBuilder<bool>(
              valueListenable: _outlineFits,
              // The outline's header has its own Add action.
              builder: (_, outline, _) => outline
                  ? const SizedBox.shrink()
                  : AdaptiveExtendedFab(
                      onPressed: () => _addAction(),
                      icon: const Icon(Icons.add_task),
                      label: l10n.addActionFab,
                    ),
            )
          : AdaptiveExtendedFab(
              onPressed: () => _addAction(),
              icon: const Icon(Icons.add_task),
              label: l10n.addActionFab,
            ),
      body: ProjectOutlineSwitch(
        enabled: isDesktop,
        fits: _outlineFits,
        outline: (_) => _outline(
          p: p,
          rows: rows,
          currentPhase: phaseIndex < 0 ? null : phaseIndex + 1,
          sections: sections,
          stepStates: stepStates,
          nextActions: nextActions,
          unsequenced: unsequenced,
          waiting: waiting,
          scheduled: scheduled,
          needsClarifying: needsClarifying,
          someday: someday,
          completed: completed,
          references: references,
          qualifiers: qualifiers,
          movement: movement,
          areas: areas,
          originalCapture: originalCapture,
        ),
        fallback: SafeArea(
        top: false,
        child: CustomScrollView(slivers: [SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, fabClearance(context)),
          // Slivers, so a project of hundreds of items builds only the rows
          // near the viewport.
          sliver: SliverMainAxisGroup(slivers: [
            SliverList.list(children: [
            // An inactive project's actions are missing from Do; say so
            // here, where they are still listed (`project_availability`).
            if (p.status != ProjectStatus.active) ...[
              _InactiveStatusBanner(
                status: p.status,
                onMakeActive: () => _changeStatus(ProjectStatus.active),
              ),
              const SizedBox(height: 12),
            ],
            // Fresh from the inbox, a project with no actions yet is being
            // set up, not stalled: offer a calm hint instead of the warning.
            if (showBanner)
              _MovementBanner(
                movement: movement,
                settingUp: widget.inboxSetup,
              ),
            if (showBanner) const SizedBox(height: 12),
            _SectionHeader(l10n.outcomeSection),
            TextField(
              controller: _outcome,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(hintText: l10n.projectOutcomeHint),
              onChanged: _saveOutcome,
            ),
            const SizedBox(height: 8),
            _ProjectDueTile(
              dueAt: p.dueAt,
              onPick: () => _pickDue(p),
              onClear: () => _setDue(null),
            ),
            const SizedBox(height: 20),
            _SectionHeader(
              p.sequential ? l10n.projectStepsSection : l10n.nextActionsSection,
            ),
            if (sections.length >= 2 || p.phased)
              OutlinedButton.icon(
                key: const Key('project-sequence-mode'),
                onPressed: () => _chooseMode(p, sections),
                icon: const Icon(Icons.expand_more),
                label: Text(projectModeLabel(l10n, p.mode)),
              )
            else SegmentedButton<bool>(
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
              onSelectionChanged: (s) => _setMode(s.single ? ProjectMode.sequential : ProjectMode.parallel),
            ),
            if (p.sequential)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  p.phased
                      ? phaseIndex < 0 ? l10n.projectPhasesHint :
                        l10n.projectPhaseProgress(phaseIndex + 1, sections.length)
                      : sections.isEmpty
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
            ]),
            if (rows.isNotEmpty)
              ProjectStepsSliver(
                itemCount: visibleRows.length,
                onReorderItem: (oldIndex, newIndex) =>
                    _onReorderSteps(
                      rows,
                      rows.indexOf(visibleRows[oldIndex]),
                      rows.indexOf(visibleRows[newIndex]),
                    ),
                rowBuilder: (_, i) =>
                    switch (visibleRows[i]) {
                      StepListHeader(:final section) => _ProjectSectionHeader(
                        key: ValueKey('project-section-${section.id}'),
                        section: section,
                        phased: p.phased,
                        expanded: _expandedPhases.contains(section.id),
                        onToggle: !upcoming.contains(section.id)
                            ? null
                            : () => setState(() {
                                if (!_expandedPhases.add(section.id)) {
                                  _expandedPhases.remove(section.id);
                                }
                              }),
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
              ),
            projectItemsSliver(
              unsequenced,
              (a) => _liveCard(a, qualifiers[a.id], complete: true),
            ),
            if (waiting.isNotEmpty) ...[
              SliverList.list(children: [
                const SizedBox(height: 20),
                _SectionHeader(l10n.waitingFor),
              ]),
              projectItemsSliver(
                waiting,
                (w) => _liveCard(w, qualifiers[w.id]),
              ),
            ],
            SliverList.list(children: [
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
            ]),
            projectItemsSliver(
              visibleReferences,
              (item) => ProjectReferenceRow(
                key: ValueKey(item.id),
                item: item,
                onTap: () => _openItem(item.id, reference: true),
              ),
            ),
            if (references.length > referencePreviewLimit)
              SliverToBoxAdapter(child: Align(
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
              )),
            // Deferred and finished items stay collapsed so the screen
            // keeps the work to do next in view.
            ..._collapsible('section-scheduled', l10n.scheduled, scheduled,
                (i) => _liveCard(i, qualifiers[i.id])),
            ..._collapsible('section-needs-clarifying', l10n.needsClarifying,
                needsClarifying, (i) => _liveCard(i, qualifiers[i.id])),
            ..._collapsible('section-someday', l10n.someday, someday,
                (i) => _liveCard(i, qualifiers[i.id])),
            ..._collapsible('section-completed', l10n.completed, completed,
                (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ItemCard(
                    item: i,
                    areaQualifier: qualifiers[i.id],
                    showProject: false,
                    onTap: () => _openItem(i.id),
                  ),
                )),
          ]),
        )]),
      ),
      ),
    );
  }

  /// A list whose cards collapse behind its header. Used for the project's
  /// secondary lists so a busy project doesn't bury its next actions. Default
  /// collapsed; the count stays visible while collapsed so "Completed (5)"
  /// reads as a progress signal at a glance.
  List<Widget> _collapsible(
    String key,
    String label,
    List<Item> items,
    Widget Function(Item item) card,
  ) {
    if (items.isEmpty) return const [];
    final expanded = _openLists.contains(key);
    return [
      SliverToBoxAdapter(
        child: _CollapsibleHeader(
          key: ValueKey(key),
          label: label,
          count: items.length,
          expanded: expanded,
          onToggle: () => setState(() {
            if (!_openLists.remove(key)) _openLists.add(key);
          }),
        ),
      ),
      if (expanded)
        SliverPadding(
          padding: const EdgeInsets.only(top: 8),
          sliver: projectItemsSliver(items, card),
        ),
    ];
  }

  /// The desktop outline of the project (see [ProjectOutline]).
  Widget _outline({
    required Project p,
    required List<StepListRow> rows,
    required int? currentPhase,
    required List<Section> sections,
    required Map<String, ProjectStepState> stepStates,
    required List<Item> nextActions,
    required List<Item> unsequenced,
    required List<Item> waiting,
    required List<Item> scheduled,
    required List<Item> needsClarifying,
    required List<Item> someday,
    required List<Item> completed,
    required List<Item> references,
    required Map<String, String?> qualifiers,
    required ProjectMovement movement,
    required List<Area> areas,
    required Item? originalCapture,
  }) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final stalled =
        p.status == ProjectStatus.active && movement == ProjectMovement.stalled;
    final awaiting =
        p.status == ProjectStatus.active &&
        movement == ProjectMovement.awaiting;
    final hasNextAction =
        unsequenced.isNotEmpty ||
        nextActions.any((i) => i.status == ItemStatus.nextAction);
    final done = completed.length;
    final total =
        done +
        nextActions.length +
        unsequenced.length +
        waiting.length +
        scheduled.length;
    return ProjectOutline(
      actionDraft: _outlineActionDraft!,
      project: p,
      selectedItemId: widget.selectedItemId,
      rows: rows,
      sections: sections,
      stepStates: stepStates,
      unsequenced: unsequenced,
      waiting: waiting,
      scheduled: scheduled,
      needsClarifying: needsClarifying,
      someday: someday,
      completed: completed,
      references: references,
      showAllReferences: _showAllReferences,
      qualifiers: qualifiers,
      hasNextAction: hasNextAction,
      stalled: stalled && !widget.inboxSetup,
      bottomPadding: 24,
      banners: [
        if (p.status != ProjectStatus.active)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: _InactiveStatusBanner(
              status: p.status,
              onMakeActive: () => _changeStatus(ProjectStatus.active),
            ),
          ),
        if (awaiting)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: _MovementBanner(
              movement: movement,
              settingUp: widget.inboxSetup,
            ),
          ),
      ],
      header: (addAction, addActionFocus) => ProjectOutlineHeader(
        project: p,
        areaName: areas.where((a) => a.id == p.areaId).firstOrNull?.name,
        outcome: _outcome,
        onOutcomeChanged: _saveOutcome,
        done: done,
        total: total,
        onPickStatus: _pickStatus,
        onSetMode: _setMode,
        sectionCount: sections.length,
        currentPhase: currentPhase,
        onPickDue: () => _pickDue(p),
        onClearDue: () => _setDue(null),
        onEdit: () => _editProject(areas),
        onAddAction: addAction,
        addActionFocus: addActionFocus,
        onAddSection: _addSection,
        onShare: () => showShareProjectSheet(context, project: p),
        overflow: PopupMenuButton<_ProjectMenuAction>(
          key: const Key('project-outline-menu'),
          iconSize: 20,
          onSelected: (a) => _onMenu(a, areas, originalCapture),
          itemBuilder: (_) => [
            AppMenuItem(
              value: _ProjectMenuAction.addExisting,
              child: Text(l10n.addExistingActions),
            ),
            if (originalCapture != null)
              AppMenuItem(
                value: _ProjectMenuAction.originalCapture,
                child: Text(l10n.projectOriginalCapture),
              ),
            AppMenuItem(
              value: _ProjectMenuAction.edit,
              child: Text(l10n.editProject),
            ),
            AppMenuItem(
              value: _ProjectMenuAction.delete,
              child: Text(l10n.delete, style: TextStyle(color: scheme.error)),
            ),
          ],
        ),
      ),
      onOpen: _openItem,
      onReorder: (oldIndex, newIndex) =>
          _onReorderSteps(rows, oldIndex, newIndex),
      onAddAction: (draft, sectionId) =>
          _createAction(draft, sectionId: sectionId),
      onSectionMenu: (action, section) =>
          _onSectionMenu(action, section, sections),
      onAddReference: () => _addReference(p),
      onToggleReferences: () =>
          setState(() => _showAllReferences = !_showAllReferences),
      onAddFirstAction: _createAction,
    );
  }

  void _openItem(String id, {bool reference = false}) =>
      widget.onOpenItem != null
      ? widget.onOpenItem!(id)
      : context.push(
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

/// The header a secondary list collapses behind (see `_collapsible`).
class _CollapsibleHeader extends StatelessWidget {
  const _CollapsibleHeader({
    super.key,
    required this.label,
    required this.count,
    required this.expanded,
    required this.onToggle,
  });
  final String label;
  final int count;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Text(
                  '${label.toUpperCase()} ($count)',
                  style: _sectionLabelStyle(scheme),
                ),
                const Spacer(),
                Icon(
                  expanded ? Icons.expand_less : Icons.expand_more,
                  size: 20,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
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
    required this.phased,
    required this.onToggle,
    required this.expanded,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onAdd,
    required this.onMenu,
  });
  final Section section;
  final bool phased;
  final bool expanded;
  final VoidCallback? onToggle;
  final bool canMoveUp;
  final bool canMoveDown;
  final VoidCallback onAdd;
  final ValueChanged<ProjectSectionAction> onMenu;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          if (onToggle != null) IconButton(
            onPressed: onToggle,
            tooltip: section.title,
            icon: Icon(expanded ? Icons.expand_more : Icons.chevron_right),
          ),
          // The user's own casing, a step stronger than the screen's
          // uppercase labels, so a section reads as a group inside the
          // steps rather than as another part of the screen like Waiting.
          Expanded(
            child: Text(
              phased && section.oneAtATime
                  ? '${section.title} · ${l10n.projectOneAtATime}'
                  : section.title,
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
          PopupMenuButton<ProjectSectionAction>(
            tooltip: l10n.projectSectionOptions,
            style: const ButtonStyle(visualDensity: VisualDensity.compact),
            iconSize: 20,
            iconColor: scheme.onSurfaceVariant,
            onSelected: onMenu,
            itemBuilder: (_) => [
              if (phased) ...phaseOrderMenu(l10n, section),
              AppMenuItem(
                value: ProjectSectionAction.rename,
                child: Text(l10n.projectSectionRename),
              ),
              if (canMoveUp)
                AppMenuItem(
                  value: ProjectSectionAction.moveUp,
                  child: Text(l10n.projectSectionMoveUp),
                ),
              if (canMoveDown)
                AppMenuItem(
                  value: ProjectSectionAction.moveDown,
                  child: Text(l10n.projectSectionMoveDown),
                ),
              AppMenuItem(
                value: ProjectSectionAction.delete,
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
  const _MovementBanner({required this.movement, this.settingUp = false});
  final ProjectMovement movement;

  /// Opened from inbox processing to set the project up.
  final bool settingUp;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg, icon, message) = switch (movement) {
      ProjectMovement.stalled when settingUp => (
        scheme.surfaceContainerHigh,
        scheme.onSurface,
        Icons.lightbulb_outline,
        AppLocalizations.of(context).projectSetupFirstActionHint,
      ),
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

/// The project's due date, always visible under the outcome: tap to pick
/// (in the Calendar-aware picker), ✕ to clear.
class _ProjectDueTile extends StatelessWidget {
  const _ProjectDueTile({
    required this.dueAt,
    required this.onPick,
    required this.onClear,
  });

  final DateTime? dueAt;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final due = dueAt;
    return Card.filled(
      key: const Key('project-due-tile'),
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerHigh,
      child: ListTile(
        leading: Icon(Icons.event_outlined, color: scheme.primary),
        title: Text(l10n.dueDate),
        subtitle: Text(
          due == null
              ? l10n.notSet
              : DateFormat.yMMMEd(l10n.dateLocaleName).format(due),
        ),
        trailing: due == null
            ? Icon(Icons.add, color: scheme.onSurfaceVariant)
            : IconButton(
                tooltip: l10n.clearDate,
                icon: const Icon(Icons.close),
                onPressed: onClear,
              ),
        onTap: onPick,
      ),
    );
  }
}

typedef _ProjectEdit = ({
  String title,
  String? areaId,
  String? defaultContextId,
  DateTime? dueAt,
});

/// Rename, Area, default context and due date. The sheet owns its text
/// controller so it lives until the sheet has finished animating away.
class _EditProjectSheet extends ConsumerStatefulWidget {
  const _EditProjectSheet({required this.project, required this.areas});

  final Project project;
  final List<Area> areas;

  @override
  ConsumerState<_EditProjectSheet> createState() => _EditProjectSheetState();
}

class _EditProjectSheetState extends ConsumerState<_EditProjectSheet> {
  late final _title = TextEditingController(text: widget.project.title);
  late String? _areaId = widget.project.areaId;
  late String? _defaultContextId = widget.project.defaultContextId;
  late DateTime? _dueAt = widget.project.dueAt;
  String? _titleError;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDue() async {
    final now = ref.read(clockProvider).now();
    final range = projectDueDatePickerRange(now, _dueAt);
    final picked = await showCalendarAwareDatePicker(
      context: context,
      firstDate: range.first,
      lastDate: range.last,
      initialDate: range.initial,
      excludeId: widget.project.id,
    );
    if (picked != null && mounted) setState(() => _dueAt = picked);
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(
        () => _titleError = AppLocalizations.of(context).projectNameRequired,
      );
      return;
    }
    Navigator.pop<_ProjectEdit>(context, (
      title: title,
      areaId: _areaId,
      defaultContextId: _defaultContextId,
      dueAt: _dueAt,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final due = _dueAt;
    final contexts = ref.watch(contextsProvider).valueOrNull ?? const [];
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.editProject,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _title,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.projectName,
                hintText: l10n.projectNameHint,
                errorText: _titleError,
              ),
              onChanged: _titleError == null
                  ? null
                  : (_) => setState(() => _titleError = null),
            ),
            if (widget.areas.isNotEmpty) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                isExpanded: true,
                itemHeight: null,
                initialValue: _areaId,
                decoration: InputDecoration(
                  labelText: l10n.areaOfFocusOptional,
                ),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(l10n.unfiledOption),
                  ),
                  for (final a in widget.areas)
                    DropdownMenuItem<String?>(value: a.id, child: Text(a.name)),
                ],
                onChanged: (v) => setState(() => _areaId = v),
              ),
            ],
            if (contexts.isNotEmpty) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                key: const Key('project-default-context'),
                isExpanded: true,
                itemHeight: null,
                initialValue: contexts.any((c) => c.id == _defaultContextId)
                    ? _defaultContextId
                    : null,
                decoration: InputDecoration(
                  labelText: l10n.projectDefaultContext,
                ),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(l10n.none),
                  ),
                  for (final c in contexts)
                    DropdownMenuItem<String?>(value: c.id, child: Text(c.name)),
                ],
                onChanged: (v) => setState(() => _defaultContextId = v),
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
                due == null
                    ? l10n.notSet
                    : DateFormat.yMMMd(l10n.dateLocaleName).format(due),
              ),
              trailing: due == null
                  ? const Icon(Icons.add)
                  : IconButton(
                      tooltip: l10n.clearDate,
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => _dueAt = null),
                    ),
              onTap: _pickDue,
            ),
            const SizedBox(height: 16),
            OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.cancel),
                ),
                FilledButton.icon(
                  icon: const Icon(Icons.check),
                  label: Text(l10n.save),
                  onPressed: _save,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
