import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/complete_item.dart' show ItemCompletion;
import '../../application/providers.dart';
import '../../core/clock.dart';
import '../../core/haptic_feedback.dart';
import '../../core/notification_scheduler.dart';
import '../../core/platform_capabilities.dart';
import '../../domain/calendar_slot.dart';
import '../../domain/entities/entities.dart';
import '../../domain/item_invariants.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/all_day_switch.dart';
import '../common/appointment_switch.dart';
import '../common/area_picker.dart';
import '../common/complete_with_undo.dart';
import '../common/desktop_readable_width.dart';
import '../common/error_view.dart';
import '../common/priority_selector.dart';
import '../common/project_section_field.dart';
import '../common/reference_section_field.dart';
import '../common/exact_alarm_permission_recovery.dart';
import '../common/notification_permission_recovery.dart';
import '../common/localized_entity_labels.dart';
import '../common/localized_recurrence.dart';
import '../common/more_details_section.dart';
import '../common/play_haptic.dart';
import '../common/undo_snack_bar.dart';
import '../common/tag_picker.dart';
import '../contexts/new_context_sheet.dart';
import 'attachments_section.dart';
import 'item_edit_controller.dart';
import 'recurrence_section.dart';
import 'sections.dart';
import '../settings/settings_controller.dart';

class ItemEditScreen extends ConsumerStatefulWidget {
  const ItemEditScreen({
    required this.itemId,
    this.leading,
    this.projectId,
    super.key,
  });
  final String itemId;
  final Widget? leading;
  final String? projectId;

  static final _open = <_ItemEditScreenState>{};

  /// Saves every open editor's pending draft, including text still inside
  /// the save debounce. Desktop commands that leave an editor without popping
  /// its route (section switching, quitting) call this first. Returns false,
  /// after showing the editor's save error, when a draft could not be saved.
  static Future<bool> flushOpenEditors() async {
    final saved = await Future.wait([
      for (final editor in List.of(_open)) editor._flush(),
    ]);
    return saved.every((ok) => ok);
  }

  @override
  ConsumerState<ItemEditScreen> createState() => _ItemEditScreenState();
}

class _ItemEditScreenState extends ConsumerState<ItemEditScreen> {
  late final TextEditingController _title;
  late final TextEditingController _notes;
  late final TextEditingController _waitingOn;
  late final FocusNode _titleFocus;
  late final FocusNode _notesFocus;
  late final FocusNode _waitingFocus;
  bool _controllersSeeded = false;
  bool _justSaved = false;
  bool _remindersWarned = false;
  bool _changingStatus = false;
  bool _managingItem = false;
  Timer? _debounce;

  /// The title when the title field gained focus. An Item always has a
  /// title, so while the field is empty the draft keeps this one (and
  /// leaving the field puts it back) instead of the last character standing.
  String? _titleBeforeEdit;
  bool _titleEmpty = false;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController();
    _notes = TextEditingController();
    _waitingOn = TextEditingController();
    // Registered first so an emptied title is restored before the blur
    // commit runs.
    _titleFocus = FocusNode()
      ..addListener(_onTitleFocusChange)
      ..addListener(_onFocusChange);
    _notesFocus = FocusNode()..addListener(_onFocusChange);
    _waitingFocus = FocusNode()..addListener(_onFocusChange);
    ItemEditScreen._open.add(this);
  }

  @override
  void dispose() {
    ItemEditScreen._open.remove(this);
    _debounce?.cancel();
    _title.dispose();
    _notes.dispose();
    _waitingOn.dispose();
    _titleFocus.dispose();
    _notesFocus.dispose();
    _waitingFocus.dispose();
    super.dispose();
  }

  void _onTitleFocusChange() {
    if (_titleFocus.hasFocus) {
      _titleBeforeEdit =
          ref
              .read(itemEditControllerProvider(widget.itemId))
              .valueOrNull
              ?.title ??
          _titleBeforeEdit;
      return;
    }
    if (!_titleEmpty || !mounted) return;
    final previous = _titleBeforeEdit;
    if (previous == null) return;
    _title.text = previous;
    setState(() => _titleEmpty = false);
    _updateDraft((c) => c.copyWith(title: previous));
  }

  void _onTitleChanged(String value) {
    final title = value.trim();
    final empty = title.isEmpty;
    if (empty != _titleEmpty) setState(() => _titleEmpty = empty);
    _updateDraft(
      (c) => c.copyWith(title: empty ? (_titleBeforeEdit ?? c.title) : title),
    );
  }

  void _onFocusChange() {
    if (!_titleFocus.hasFocus &&
        !_notesFocus.hasFocus &&
        !_waitingFocus.hasFocus) {
      _commit();
    }
  }

  Future<bool> _flush() async {
    _debounce?.cancel();
    try {
      await ref
          .read(itemEditControllerProvider(widget.itemId).notifier)
          .commit();
      return true;
    } catch (_) {
      // Retry once through the normal path, which reports the failure.
      if (mounted) unawaited(_commit());
      return false;
    }
  }

  void _scheduleDebouncedCommit() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), _commit);
  }

  Future<void> _commit({bool propagateError = false}) async {
    final bool wrote;
    try {
      wrote = await ref
          .read(itemEditControllerProvider(widget.itemId).notifier)
          .commit();
    } catch (_) {
      if (propagateError) rethrow;
      if (!mounted) return;
      setState(() => _justSaved = false);
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.saveError),
            action: SnackBarAction(
              label: l10n.retry,
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                unawaited(_commit());
              },
            ),
          ),
        );
      return;
    }
    if (!mounted || !wrote) return;
    setState(() => _justSaved = true);
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _justSaved = false);
    });
    await _warnIfRemindersBlocked();
  }

  /// If the item now carries a future reminder but Android / iOS would block
  /// delivery, surface it once per screen visit with a one-tap recovery.
  Future<void> _warnIfRemindersBlocked() async {
    if (_remindersWarned || isDesktop) return;
    final item = ref
        .read(itemEditControllerProvider(widget.itemId))
        .valueOrNull;
    if (item == null || item.status == ItemStatus.project) return;
    final now = ref.read(clockProvider).now();
    final hasFutureReminder =
        (item.dueAt?.isAfter(now) ?? false) ||
        (item.deferUntil?.isAfter(now) ?? false);
    if (!hasFutureReminder) return;
    // Fail open: a read error defaults to granted so we never false-nag.
    final status =
        (await ref.read(checkNotificationPermissionProvider).call())
            .valueOrNull ??
        NotificationPermission.granted;
    if (!mounted) return;
    if (status != NotificationPermission.granted) {
      _remindersWarned = true;
      final blocked = status == NotificationPermission.permanentlyDenied;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              blocked ? l10n.remindersBlockedWarning : l10n.remindersOffWarning,
            ),
            duration: const Duration(seconds: 6),
            // Action snackbars otherwise persist for everyone. Keep recovery
            // available without a timeout when screen-reader navigation is on.
            persist: MediaQuery.accessibleNavigationOf(context),
            action: SnackBarAction(
              label: blocked ? l10n.settings : l10n.enable,
              onPressed: () => runNotificationPermissionRecovery(context, ref),
            ),
          ),
        );
      return;
    }
    if (!Platform.isAndroid) return;
    final exactAllowed =
        (await ref.read(checkExactAlarmPermissionProvider).call())
            .valueOrNull ??
        true;
    if (exactAllowed || !mounted) return;
    _remindersWarned = true;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.preciseReminderOffWarning),
          duration: const Duration(seconds: 6),
          persist: MediaQuery.accessibleNavigationOf(context),
          action: SnackBarAction(
            label: l10n.allowExactAlarms,
            onPressed: () => runExactAlarmPermissionRecovery(context, ref),
          ),
        ),
      );
  }

  void _updateDraft(Item Function(Item) f) {
    ref.read(itemEditControllerProvider(widget.itemId).notifier).updateDraft(f);
  }

  Future<bool> _confirmDelete(Item item) async {
    final l10n = AppLocalizations.of(context);
    final reference = item.status == ItemStatus.reference;
    final deleteLabel = reference ? l10n.projectDeleteReference : l10n.delete;
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(
              reference
                  ? l10n.projectDeleteReferenceTitle
                  : l10n.deleteItemConfirmTitle,
            ),
            content: Text(
              reference
                  ? l10n.projectDeleteReferenceBody
                  : l10n.deleteItemConfirmBody,
            ),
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
                child: Text(deleteLabel),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _onDelete(Item item) async {
    if (_managingItem || !await _confirmDelete(item) || !mounted) return;
    setState(() => _managingItem = true);
    FocusManager.instance.primaryFocus?.unfocus();
    try {
      await ref
          .read(itemEditControllerProvider(widget.itemId).notifier)
          .delete();
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context).saveError)),
          );
      }
    } finally {
      if (mounted) setState(() => _managingItem = false);
    }
  }

  Future<void> _removeReferenceFromProject() async {
    final projectId = widget.projectId;
    if (projectId == null || _managingItem) return;
    final id = widget.itemId;
    final controller = ref.read(itemEditControllerProvider(id).notifier);
    final repository = ref.read(itemRepositoryProvider);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    setState(() => _managingItem = true);
    FocusManager.instance.primaryFocus?.unfocus();
    try {
      final removal = await controller.detachReference(projectId);
      if (!messenger.mounted) return;
      if (removal == null) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.saveError)));
        return;
      }
      final snackbar = undoSnackBar(
        messenger.context,
        message: l10n.projectReferenceRemoved,
        onUndo: () async {
          var restored = false;
          try {
            restored = await repository.undoReferenceDetach(removal);
          } catch (_) {
            // A failed restore is shown below, just like an obsolete Undo.
          }
          if (!restored && messenger.mounted) {
            messenger.showSnackBar(SnackBar(content: Text(l10n.saveError)));
          }
        },
      );
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        navigator.pop();
      }
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(snackbar);
    } catch (_) {
      if (messenger.mounted) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.saveError)));
      }
    } finally {
      if (mounted) setState(() => _managingItem = false);
    }
  }

  Future<void> _onComplete() async {
    // Resolved before the screen pops: the snackbar and the next-step prompt
    // outlive this widget.
    final undo = ref.read(undoCompleteProvider);
    final findNextProjectStep = ref.read(findNextProjectStepProvider);
    final findProjectNeedingNextStep = ref.read(
      findProjectNeedingNextStepProvider,
    );
    final changeProjectStatus = ref.read(changeProjectStatusProvider);
    final navigator = Navigator.of(context);
    final l10n = AppLocalizations.of(context);
    final id = widget.itemId;
    ItemCompletion? completed;
    String? closedProjectId;
    Future<void> onUndo() async {
      await undo(id, spawnedRecurrenceId: completed?.spawnedRecurrenceId);
      // The step is open again, so the project the prompt closed is not.
      final projectId = closedProjectId;
      if (projectId != null) {
        await changeProjectStatus(projectId, ProjectStatus.active);
      }
    }

    final snackBar = undoSnackBar(
      context,
      message: l10n.completed,
      onUndo: onUndo,
    );
    await _runStatusAction((n) async {
      final nextStep = await findNextProjectStep.before(id);
      final completion = await n.complete();
      if (completion == null) return null;
      completed = completion;
      final nextUp = await nextStep();
      if (!mounted) return snackBar;
      playHaptic(ref, HapticCue.taskCompleted);
      return nextUp == null
          ? snackBar
          : undoSnackBar(
              context,
              message: l10n.completedNextUp(nextUp.title),
              onUndo: onUndo,
            );
    }, onError: l10n.completeError);
    // A recurring step just spawned its next occurrence: still an open step.
    final completion = completed;
    if (completion == null || completion.spawnedRecurrenceId != null) return;
    closedProjectId = await promptForNextStep(
      navigator,
      null,
      findProjectNeedingNextStep,
      id,
    );
  }

  Future<void> _onReopen() => _runStatusAction((n) async {
    await n.reopen();
    return null;
  }, onError: AppLocalizations.of(context).reopenError);

  /// Runs a terminal status change (complete / reopen) and always leaves the
  /// screen — popping on success, or popping with a SnackBar on failure.
  /// This is wired to a synchronous `onPressed`, so an uncaught throw here
  /// would surface as an invisible dead button; never let that happen.
  Future<void> _runStatusAction(
    Future<SnackBar?> Function(ItemEditController) action, {
    required String onError,
  }) async {
    if (_changingStatus) return;
    _changingStatus = true;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await _commit(propagateError: true);
      if (!mounted) return;
      final onSuccess = await action(
        ref.read(itemEditControllerProvider(widget.itemId).notifier),
      );
      if (onSuccess != null && messenger.mounted) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(onSuccess);
      }
    } catch (_) {
      if (messenger.mounted) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(onError)));
      }
    }
    if (mounted && (ModalRoute.of(context)?.isCurrent ?? true)) {
      navigator.pop();
    } else {
      _changingStatus = false;
    }
  }

  void _seedControllers(Item item) {
    if (_controllersSeeded) return;
    _title.text = item.title;
    _titleBeforeEdit = item.title;
    _notes.text = item.notes ?? '';
    _waitingOn.text = item.waitingOn ?? '';
    _controllersSeeded = true;
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(itemEditControllerProvider(widget.itemId));
    return PopScope(
      canPop: !_managingItem,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) await _commit();
      },
      child: async.when(
        loading: () => Scaffold(
          appBar: widget.leading == null
              ? null
              : AppBar(leading: widget.leading),
          body: const Center(child: CircularProgressIndicator()),
        ),
        error: (e, st) => Scaffold(
          appBar: AppBar(leading: widget.leading),
          body: ErrorView(
            error: e,
            stackTrace: st,
            onRetry: () =>
                ref.invalidate(itemEditControllerProvider(widget.itemId)),
          ),
        ),
        data: (item) {
          _seedControllers(item);
          final editor = _ItemEditView(
            leading: widget.leading,
            item: item,
            title: _title,
            notes: _notes,
            waitingOn: _waitingOn,
            titleFocus: _titleFocus,
            notesFocus: _notesFocus,
            waitingFocus: _waitingFocus,
            justSaved: _justSaved,
            restoredTitle: _titleEmpty ? _titleBeforeEdit : null,
            onTextChange: _scheduleDebouncedCommit,
            onTitleChanged: _onTitleChanged,
            onNotesChanged: (v) => _updateDraft(
              (c) => c.copyWith(
                notes: v.trim().isEmpty ? null : v.trim(),
                clearNotes: v.trim().isEmpty,
              ),
            ),
            onWaitingChanged: (v) => _updateDraft(
              (c) => c.copyWith(
                waitingOn: v.trim().isEmpty ? null : v.trim(),
                clearWaitingOn: v.trim().isEmpty,
              ),
            ),
            updateDraft: _updateDraft,
            commitNow: _commit,
            onDelete: () => _onDelete(item),
            onRemoveFromProject:
                widget.projectId != null &&
                    item.projectId == widget.projectId &&
                    item.status == ItemStatus.reference &&
                    !_managingItem
                ? _removeReferenceFromProject
                : null,
            onComplete: _onComplete,
            onReopen: _onReopen,
          );
          return AbsorbPointer(absorbing: _managingItem, child: editor);
        },
      ),
    );
  }
}

class _ItemEditView extends ConsumerWidget {
  const _ItemEditView({
    required this.leading,
    required this.item,
    required this.title,
    required this.notes,
    required this.waitingOn,
    required this.titleFocus,
    required this.notesFocus,
    required this.waitingFocus,
    required this.justSaved,
    required this.restoredTitle,
    required this.onTextChange,
    required this.onTitleChanged,
    required this.onNotesChanged,
    required this.onWaitingChanged,
    required this.updateDraft,
    required this.commitNow,
    required this.onDelete,
    required this.onRemoveFromProject,
    required this.onComplete,
    required this.onReopen,
  });

  final Widget? leading;
  final Item item;
  final TextEditingController title;
  final TextEditingController notes;
  final TextEditingController waitingOn;
  final FocusNode titleFocus;
  final FocusNode notesFocus;
  final FocusNode waitingFocus;
  final bool justSaved;

  /// Set while the title field is empty: the title that leaving restores.
  final String? restoredTitle;
  final VoidCallback onTextChange;
  final ValueChanged<String> onTitleChanged;
  final ValueChanged<String> onNotesChanged;
  final ValueChanged<String> onWaitingChanged;
  final void Function(Item Function(Item)) updateDraft;
  final Future<void> Function() commitNow;
  final VoidCallback onDelete;
  final VoidCallback? onRemoveFromProject;
  final VoidCallback onComplete;
  final VoidCallback onReopen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isReference = item.status == ItemStatus.reference;
    final scheme = Theme.of(context).colorScheme;
    final contexts = ref.watch(contextsProvider).valueOrNull ?? const [];
    final projects =
        ref.watch(projectChoicesProvider(item.projectId)).valueOrNull ??
        const <Project>[];
    final isProjectCapture = item.status == ItemStatus.project;
    final isCalendarItem = item.status == ItemStatus.calendar;
    final isAllDay = isAllDayCalendarItem(item);
    // A timed Calendar item's time estimate is its length (ADR 0019), so it
    // sits with the dates instead of under More details.
    final timeWithDates = isCalendarItem && !isAllDay;
    const estimatePresets = [5, 15, 30, 60, 120];
    final estimate = item.timeEstimateMinutes;
    final showContext =
        item.status == ItemStatus.nextAction ||
        item.status == ItemStatus.someday ||
        isCalendarItem ||
        isProjectCapture;
    final showPriority =
        (item.status == ItemStatus.nextAction ||
            isCalendarItem ||
            isProjectCapture) &&
        ref.watch(actionPriorityModeProvider) != ActionPriorityMode.disabled;
    final tagIds =
        ref.watch(itemTagIdsProvider).valueOrNull?[item.id] ?? const [];
    final canComplete = item.status != ItemStatus.done && !isProjectCapture;
    final deferTile = DateTile(
      label: l10n.deferUntilLabel,
      icon: Icons.snooze,
      dateOnly: true,
      value: item.deferUntil,
      onChange: (d) async {
        updateDraft(
          (c) => c.copyWith(deferUntil: d, clearDeferUntil: d == null),
        );
        await commitNow();
      },
    );
    final timeChips = Wrap(
      spacing: 8,
      children: [
        for (final mins in [
          ...estimatePresets,
          if (estimate != null && !estimatePresets.contains(estimate)) estimate,
        ])
          ChoiceChip(
            label: Text(l10n.minutesShort(mins)),
            selected: estimate == mins,
            onSelected: (sel) async {
              updateDraft(
                (c) => c.copyWith(
                  timeEstimateMinutes: sel ? mins : null,
                  clearTimeEstimate: !sel,
                ),
              );
              await commitNow();
            },
          ),
      ],
    );
    Widget labelled(String label, Widget child) => Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [SectionHeader(label), child],
      ),
    );
    final moreDetails = MoreDetailsSection(
      key: ValueKey('more-details-${item.id}-${item.status.name}-$isAllDay'),
      fields: [
        if (showContext) ...[
          DetailField(
            id: 'energy',
            label: l10n.energySection,
            hasValue: item.energy != null,
            child: labelled(
              l10n.energySection,
              Wrap(
                spacing: 8,
                children: [
                  for (final e in Energy.values)
                    ChoiceChip(
                      label: Text(switch (e) {
                        Energy.low => l10n.energyLow,
                        Energy.medium => l10n.energyMedium,
                        Energy.high => l10n.energyHigh,
                      }),
                      selected: item.energy == e,
                      onSelected: (sel) async {
                        updateDraft(
                          (c) => c.copyWith(
                            energy: sel ? e : null,
                            clearEnergy: !sel,
                          ),
                        );
                        await commitNow();
                      },
                    ),
                ],
              ),
            ),
          ),
          if (!timeWithDates)
            DetailField(
              id: 'time',
              label: l10n.timeEstimateSection,
              hasValue: estimate != null,
              child: labelled(l10n.timeEstimateSection, timeChips),
            ),
        ],
        if (showPriority)
          DetailField(
            id: 'priority',
            label: l10n.prioritySection,
            hasValue: item.priority != null,
            child: labelled(
              l10n.prioritySection,
              PrioritySelector(
                value: item.priority,
                onChanged: (value) async {
                  updateDraft(
                    (c) => c.copyWith(
                      priority: value,
                      clearPriority: value == null,
                    ),
                  );
                  await commitNow();
                },
              ),
            ),
          ),
        // A calendar item's date is Scheduled; Defer until is rarely needed.
        if (isCalendarItem)
          DetailField(
            id: 'defer',
            label: l10n.deferUntilLabel,
            hasValue: item.deferUntil != null,
            child: deferTile,
          ),
        DetailField(
          id: 'area',
          label: l10n.areaOfFocus,
          hasValue: item.areaId != null,
          child: TaskAreaField(
            projectId: item.projectId,
            areaId: item.areaId,
            onChanged: (id) async {
              updateDraft((c) => c.copyWith(areaId: id, clearArea: id == null));
              await commitNow();
            },
          ),
        ),
        DetailField(
          id: 'tags',
          label: l10n.tagsSection,
          hasValue: tagIds.isNotEmpty,
          child: labelled(l10n.tagsSection, ItemTagsField(itemId: item.id)),
        ),
      ],
    );
    return Scaffold(
      appBar: AppBar(
        leading: leading,
        title: Text(l10n.editTitle),
        actions: [
          AnimatedOpacity(
            opacity: justSaved ? 1 : 0,
            duration: const Duration(milliseconds: 200),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Center(
                child: Tooltip(
                  message: l10n.savedIndicator,
                  excludeFromSemantics: true,
                  child: Semantics(
                    label: l10n.savedIndicator,
                    liveRegion: true,
                    child: Icon(
                      Icons.check_circle,
                      size: 20,
                      color: scheme.primary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (canComplete)
            IconButton(
              key: const Key('app-bar-complete'),
              tooltip: l10n.markComplete,
              icon: Icon(Icons.check_circle_outline, color: scheme.primary),
              onPressed: onComplete,
            ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'delete') onDelete();
              if (v == 'detach') onRemoveFromProject?.call();
            },
            itemBuilder: (_) => [
              if (onRemoveFromProject != null)
                PopupMenuItem(
                  value: 'detach',
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.link_off),
                    title: Text(l10n.projectRemoveReference),
                  ),
                ),
              PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.delete_outline),
                  title: Text(
                    isReference ? l10n.projectDeleteReference : l10n.delete,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      // The finishing action stays in reach instead of three screens down.
      bottomNavigationBar: item.status == ItemStatus.done || canComplete
          // Centred at the form's width; heightFactor keeps the bar short.
          ? Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: desktopReadableMaxWidth,
                ),
                child: SafeArea(
                  top: false,
                  minimum: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: item.status == ItemStatus.done
                        ? OutlinedButton.icon(
                            onPressed: onReopen,
                            icon: Icon(Icons.refresh, color: scheme.primary),
                            label: Text(l10n.reopen),
                          )
                        : FilledButton.tonalIcon(
                            onPressed: onComplete,
                            icon: const Icon(Icons.check_circle_outline),
                            label: Text(l10n.markComplete),
                          ),
                  ),
                ),
              ),
            )
          : null,
      body: DesktopReadableWidth(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              TextField(
                controller: title,
                focusNode: titleFocus,
                textCapitalization: TextCapitalization.sentences,
                // Wraps a long title instead of cutting it off; Enter still
                // ends editing, as a title holds one line of text.
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.done,
                minLines: 1,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: l10n.titleLabel,
                  errorText: switch (restoredTitle) {
                    final title? => l10n.titleRequiredKeepsPrevious(title),
                    null => null,
                  },
                  errorMaxLines: 4,
                ),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                onChanged: (v) {
                  onTitleChanged(v);
                  onTextChange();
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notes,
                focusNode: notesFocus,
                textCapitalization: TextCapitalization.sentences,
                minLines: 2,
                maxLines: 6,
                decoration: InputDecoration(labelText: l10n.notesLabel),
                onChanged: (v) {
                  onNotesChanged(v);
                  onTextChange();
                },
              ),
              const SizedBox(height: 8),
              AttachmentsSection(itemId: item.id),
              const SizedBox(height: 4),
              StatusSelector(
                current: item.status,
                onChanged: (s) async {
                  if (s == item.status) return;
                  DateTime? due;
                  if (s == ItemStatus.calendar) {
                    due = await pickDateTime(context, ref, initial: item.dueAt);
                    if (due == null || !context.mounted) return;
                  }
                  updateDraft((c) => changeItemStatus(c, s, dueAt: due));
                  await commitNow();
                },
              ),
              if (item.status == ItemStatus.reference) ...[
                const SizedBox(height: 12),
                ItemReferenceSectionField(itemId: item.id, title: item.title),
              ],
              if (item.status == ItemStatus.waiting) ...[
                const SizedBox(height: 12),
                SectionHeader(l10n.waitingOnSection),
                TextField(
                  controller: waitingOn,
                  focusNode: waitingFocus,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(hintText: l10n.waitingOnHint),
                  onChanged: (v) {
                    onWaitingChanged(v);
                    onTextChange();
                  },
                ),
              ],
              if (showContext) ...[
                const SizedBox(height: 16),
                SectionHeader(l10n.contextSection),
                ContextSelector(
                  contexts: contexts,
                  currentId: item.contextId,
                  onChanged: (id) async {
                    updateDraft(
                      (c) =>
                          c.copyWith(contextId: id, clearContext: id == null),
                    );
                    await commitNow();
                  },
                  onCreate: () async {
                    final created = await showNewContextSheet(context, ref);
                    if (created == null || !context.mounted) return;
                    updateDraft((c) => c.copyWith(contextId: created.id));
                    await commitNow();
                  },
                ),
              ],
              const SizedBox(height: 16),
              ProjectSelector(
                key: ValueKey(item.id),
                projects: projects,
                currentId: item.projectId,
                onChanged: (id) async {
                  // A section belongs to one project, so a move starts in none.
                  updateDraft(
                    (c) => c.copyWith(
                      projectId: id,
                      clearProject: id == null,
                      clearSection: id != c.projectId,
                    ),
                  );
                  await commitNow();
                },
              ),
              // A Reference item has Reference sections (the field above), and
              // its project lists it apart from the steps that sections group.
              if (item.projectId case final projectId?
                  when item.status != ItemStatus.reference)
                ProjectSectionField(
                  key: ValueKey('project-section-$projectId'),
                  projectId: projectId,
                  sectionId: item.sectionId,
                  onChanged: (id) async {
                    updateDraft(
                      (c) =>
                          c.copyWith(sectionId: id, clearSection: id == null),
                    );
                    await commitNow();
                  },
                ),
              const SizedBox(height: 16),
              SectionHeader(l10n.datesSection),
              DateTile(
                label: switch (item.status) {
                  ItemStatus.nextAction => l10n.dueByLabel,
                  ItemStatus.calendar => l10n.scheduled,
                  ItemStatus.done
                      when item.previousStatus == ItemStatus.calendar =>
                    l10n.scheduled,
                  _ => l10n.dueLabel,
                },
                icon: Icons.event,
                value: item.dueAt,
                dateOnly: isAllDay,
                allowClear: item.status != ItemStatus.calendar,
                onChange: (date) async {
                  updateDraft(
                    (item) =>
                        item.copyWith(dueAt: date, clearDueAt: date == null),
                  );
                  await commitNow();
                },
              ),
              if (isCalendarItem)
                AllDaySwitch(
                  key: const Key('edit-all-day-switch'),
                  value: isAllDay,
                  onChanged: (on) async {
                    final due = item.dueAt!;
                    final DateTime next;
                    if (on) {
                      next = startOfDay(due);
                    } else {
                      // A timed slot needs a time: ask for it, keeping the
                      // day. Cancelling leaves the item all day.
                      final picked = await pickTimeOn(context, ref, due);
                      if (picked == null || !context.mounted) return;
                      next = picked;
                    }
                    updateDraft((c) => c.copyWith(dueAt: next, isAllDay: on));
                    await commitNow();
                  },
                ),
              if (timeWithDates)
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(l10n.timeEstimateSection),
                      timeChips,
                      const SizedBox(height: 6),
                      Text(
                        l10n.calendarLengthHint,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              if (isCalendarItem)
                AppointmentSwitch(
                  key: const Key('edit-appointment-switch'),
                  value: item.isAppointment,
                  onChanged: (value) async {
                    updateDraft((c) => c.copyWith(isAppointment: value));
                    await commitNow();
                  },
                )
              else
                deferTile,
              _RepeatField(
                key: ValueKey('repeat-${item.id}'),
                summary: item.recurrence != null
                    ? item.localizedRecurrenceSummary(l10n)
                    : l10n.recurrenceOff,
                children: _recurrenceEditor(context, l10n, scheme),
              ),
              const SizedBox(height: 8),
              moreDetails,
            ],
          ),
        ),
      ),
    );
  }

  /// The full repeat editor, shown when the Repeat row is opened.
  List<Widget> _recurrenceEditor(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme scheme,
  ) {
    // Hard-block: recurrence shifts the due/defer date forward, so it cannot
    // be turned on without one. An item that already has recurrence (e.g. its
    // date was later cleared) keeps its chips live so the user can still turn
    // it Off — never trapped.
    final hasAnchor = item.dueAt != null || item.deferUntil != null;
    final canSetRecurrence = hasAnchor || item.recurrence != null;
    return [
      if (!canSetRecurrence) ...[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            item.status == ItemStatus.nextAction
                ? l10n.recurrenceNeedsDeferHint
                : l10n.recurrenceNeedsDueDateHint,
            style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant),
          ),
        ),
        const SizedBox(height: 8),
      ],
      Wrap(
        spacing: 8,
        children: [
          ChoiceChip(
            label: Text(l10n.recurrenceOff),
            selected: item.recurrence == null,
            onSelected: (_) async {
              updateDraft((c) => c.copyWith(clearRecurrence: true));
              await commitNow();
            },
          ),
          for (final r in Recurrence.values)
            ChoiceChip(
              label: Text(r.localizedLabel(l10n)),
              selected: item.recurrence == r,
              onSelected: canSetRecurrence
                  ? (_) async {
                      updateDraft((c) => c.copyWith(recurrence: r));
                      await commitNow();
                    }
                  : null,
            ),
        ],
      ),
      if (item.recurrence != null) ...[
        const SizedBox(height: 12),
        IntervalStepper(
          recurrence: item.recurrence!,
          interval: item.recurrenceInterval,
          onChanged: (n) async {
            updateDraft((c) => c.copyWith(recurrenceInterval: n));
            await commitNow();
          },
        ),
        RecurrencePatternEditor(
          recurrence: item.recurrence!,
          byWeekdays: item.recurrenceByWeekdays,
          monthlyWeek: item.recurrenceMonthlyWeek,
          monthlyWeekday: item.recurrenceMonthlyWeekday,
          onWeekdaysChanged: (days) async {
            updateDraft((c) => c.copyWith(recurrenceByWeekdays: days));
            await commitNow();
          },
          onDayOfMonth: () async {
            updateDraft((c) => c.copyWith(clearRecurrenceMonthlyNth: true));
            await commitNow();
          },
          onNthWeekday: (week, weekday) async {
            updateDraft(
              (c) => c.copyWith(
                recurrenceMonthlyWeek: week,
                recurrenceMonthlyWeekday: weekday,
              ),
            );
            await commitNow();
          },
        ),
        const SizedBox(height: 16),
        RecurrenceEndPicker(
          until: item.recurrenceUntil,
          count: item.recurrenceCount,
          onNever: () async {
            updateDraft(
              (c) => c.copyWith(
                clearRecurrenceUntil: true,
                clearRecurrenceCount: true,
              ),
            );
            await commitNow();
          },
          onUntil: (d) async {
            updateDraft(
              (c) => c.copyWith(recurrenceUntil: d, clearRecurrenceCount: true),
            );
            await commitNow();
          },
          onCount: (n) async {
            updateDraft(
              (c) => c.copyWith(recurrenceCount: n, clearRecurrenceUntil: true),
            );
            await commitNow();
          },
        ),
        const SizedBox(height: 8),
        if (item.dueAt == null && item.deferUntil == null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.error_outline, size: 16, color: scheme.error),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    item.status == ItemStatus.nextAction
                        ? l10n.recurrenceNoDateNextActionError
                        : l10n.recurrenceNoDateError,
                    style: TextStyle(fontSize: 12.5, color: scheme.error),
                  ),
                ),
              ],
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              l10n.recurrenceExplanation,
              style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant),
            ),
          ),
      ],
    ];
  }
}

/// Repeat folded to one line: its summary, and the full editor on tap.
class _RepeatField extends StatefulWidget {
  const _RepeatField({
    required this.summary,
    required this.children,
    super.key,
  });

  final String summary;
  final List<Widget> children;

  @override
  State<_RepeatField> createState() => _RepeatFieldState();
}

class _RepeatFieldState extends State<_RepeatField> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: _expanded,
          child: ListTile(
            key: const Key('repeat-field'),
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.repeat, color: scheme.primary),
            title: Text(l10n.repeatSection),
            subtitle: Text(widget.summary),
            trailing: Icon(_expanded ? Icons.expand_less : Icons.expand_more),
            onTap: () => setState(() => _expanded = !_expanded),
          ),
        ),
        if (_expanded) ...[...widget.children, const SizedBox(height: 8)],
      ],
    );
  }
}
