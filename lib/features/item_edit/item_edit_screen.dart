import 'dart:async';
import 'dart:io' show Platform;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../review/someday_sections.dart';
import '../../application/complete_item.dart' show WrittenCompletion;
import '../../application/convert_to_project.dart';
import '../../application/providers.dart';
import '../../application/settle_reminders.dart';
import '../../core/clock.dart';
import '../../core/id_generator.dart';
import '../../core/notification_scheduler.dart';
import '../../core/platform_capabilities.dart';
import '../../domain/calendar_slot.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/added_by_label.dart';
import '../common/adaptive_workspace.dart';
import '../common/all_day_switch.dart';
import '../common/appointment_switch.dart';
import '../common/area_picker.dart';
import '../common/complete_with_undo.dart';
import '../common/desktop_menu.dart';
import '../common/desktop_readable_width.dart';
import '../common/error_view.dart';
import '../common/calendar_length_chips.dart';
import '../common/priority_selector.dart';
import '../common/project_section_field.dart';
import '../common/reference_section_field.dart';
import '../common/exact_alarm_permission_recovery.dart';
import '../common/notification_permission_recovery.dart';
import '../common/localized_recurrence.dart';
import '../common/more_details_section.dart';
import '../common/play_haptic.dart';
import '../common/undo_snack_bar.dart';
import '../common/write_beside_editor.dart';
import '../checklist/checklist_draft.dart';
import '../checklist/checklist_section.dart';
import '../common/tag_picker.dart';
import 'attachments_section.dart';
import 'item_edit_controller.dart';
import 'item_field_edits.dart';
import 'item_inspector.dart';
import 'sections.dart';
import 'snoozed_reminder_row.dart';
import '../settings/settings_controller.dart';
import '../shell/desktop_toolbar.dart' show ShellAppBar;

class ItemEditScreen extends ConsumerStatefulWidget {
  const ItemEditScreen({
    required this.itemId,
    this.leading,
    this.projectId,
    this.onLeave,
    this.onDeleted,
    this.footerBuilder,
    this.inspector = false,
    super.key,
  });
  final String itemId;
  final Widget? leading;
  final String? projectId;

  /// Shown as the desktop inspector beside a list: while the pane sits
  /// beside it, the editor is a compact property list ([ItemInspectorView])
  /// over the same draft; on its own it is the full form.
  final bool inspector;

  /// Replaces popping the route once the item is completed, reopened or
  /// deleted. The desktop inspector moves on to the next row instead.
  final VoidCallback? onLeave;

  /// Replaces popping the route once the item turns out to be deleted
  /// elsewhere, for example by another device.
  final VoidCallback? onDeleted;

  /// Extra content below the fields, built from the current item (the
  /// desktop inspector's project context).
  final Widget? Function(Item item)? footerBuilder;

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

  /// Puts the cursor in the title of the open editor for [itemId]: the
  /// desktop inspector's E key. False when no such editor is on screen.
  static bool focusTitle(String itemId) {
    for (final editor in _open) {
      if (editor.mounted && editor.widget.itemId == itemId) {
        editor._titleFocus.requestFocus();
        return true;
      }
    }
    return false;
  }

  @override
  ConsumerState<ItemEditScreen> createState() => _ItemEditScreenState();
}

class _ItemEditScreenState extends ConsumerState<ItemEditScreen> {
  late final TextEditingController _title;
  late final TextEditingController _notes;
  late final TextEditingController _waitingOn;
  late final ChecklistDraft _checklist;
  late final FocusNode _titleFocus;
  late final FocusNode _notesFocus;
  late final FocusNode _waitingFocus;
  bool _controllersSeeded = false;
  bool _justSaved = false;
  bool _remindersWarned = false;
  bool _changingStatus = false;
  bool _managingItem = false;
  bool _saveFailed = false;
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
    final repository = ref.read(checklistRepositoryProvider);
    final stored = ref.read(checklistsProvider).valueOrNull;
    _checklist = ChecklistDraft(
      itemId: widget.itemId,
      repository: repository,
      newId: ref.read(idGeneratorProvider).newId,
      onError: _showSaveError,
      initial: stored?[widget.itemId],
    )..addListener(_onChecklistChanged);
    if (stored == null) unawaited(_checklist.refresh());
    ItemEditScreen._open.add(this);
  }

  @override
  void dispose() {
    ItemEditScreen._open.remove(this);
    _debounce?.cancel();
    _checklist.dispose();
    _title.dispose();
    _notes.dispose();
    _waitingOn.dispose();
    _titleFocus.dispose();
    _notesFocus.dispose();
    _waitingFocus.dispose();
    super.dispose();
  }

  void _showSaveError() {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).saveError)),
      );
  }

  /// The item was deleted elsewhere, so typed text can't be saved: says so
  /// and closes the editor.
  void _onDeletedElsewhere() {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).itemDeletedWhileEditing),
        ),
      );
    _closeDeleted();
  }

  /// After the frame: what found the item deleted may be leaving already,
  /// for another row or page.
  void _closeDeleted() => WidgetsBinding.instance
    ..addPostFrameCallback((_) {
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      if (widget.onDeleted case final close?) return close();
      final navigator = Navigator.of(context);
      if (navigator.canPop()) navigator.pop();
    })
    ..scheduleFrame();

  /// The inspector's foot shows whether the checklist is saved too.
  void _onChecklistChanged() {
    if (mounted && widget.inspector) setState(() {});
  }

  /// [undoSnackBar] for a checklist change. Its Undo can outlive the editor,
  /// so [undo] must not use this widget.
  void _offerUndo(String message, Future<void> Function() undo) {
    final messenger = ScaffoldMessenger.of(context);
    final error = AppLocalizations.of(context).saveError;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        undoSnackBar(
          context,
          message: message,
          onUndo: () async {
            try {
              await undo();
            } on Object {
              if (messenger.mounted) {
                messenger.showSnackBar(SnackBar(content: Text(error)));
              }
            }
          },
        ),
      );
  }

  void _onChecklistRemoved(List<ChecklistItem> removed, String message) {
    if (removed.isEmpty) return;
    final repository = ref.read(checklistRepositoryProvider);
    _offerUndo(message, () => repository.restore(removed));
  }

  Future<void> _checklistFromNotes() async {
    final container = ProviderScope.containerOf(context, listen: false);
    final convert = ref.read(checklistFromNotesProvider);
    final id = widget.itemId;
    final message = AppLocalizations.of(context).checklistFromNotesDone;
    try {
      final done = await ref
          .read(itemEditControllerProvider(id).notifier)
          .withDraftHeld(() => convert(id));
      if (done == null || !mounted) return;
      _offerUndo(
        message,
        () => writeBesideEditor(container, id, () => convert.undo(done)),
      );
    } on Object {
      _showSaveError();
    }
  }

  /// The task becomes a Project, so its editor closes as it does when the
  /// task is completed; Undo brings the task back.
  Future<void> _checklistToProject() async {
    if (_managingItem) return;
    final container = ProviderScope.containerOf(context, listen: false);
    final convert = ref.read(convertToProjectProvider);
    final id = widget.itemId;
    final l10n = AppLocalizations.of(context);
    setState(() => _managingItem = true);
    FocusManager.instance.primaryFocus?.unfocus();
    try {
      final done = await ref
          .read(itemEditControllerProvider(id).notifier)
          .withDraftHeld(() => convert.convertChecklist(id));
      if (done == null || !mounted) return;
      _offerUndo(
        l10n.checklistBecameProject(done.actionIds.length),
        () =>
            writeBesideEditor(container, id, () => convert.undoChecklist(done)),
      );
      if (ModalRoute.of(context)?.isCurrent == true) {
        if (widget.onLeave case final leave?) {
          leave();
        } else {
          Navigator.of(context).pop();
        }
      }
    } on Object {
      _showSaveError();
    } finally {
      if (mounted) setState(() => _managingItem = false);
    }
  }

  Widget _checklistSection(Item item, {required bool addButton}) {
    final l10n = AppLocalizations.of(context);
    final completable =
        item.status != ItemStatus.done && item.status != ItemStatus.project;
    return ChecklistSection(
      draft: _checklist,
      notes: _notes,
      addButton: addButton,
      onFromNotes: _checklistFromNotes,
      onRemoved: (line) =>
          _onChecklistRemoved([line], l10n.checklistItemRemoved),
      onDeleted: (lines) => _onChecklistRemoved(lines, l10n.checklistDeleted),
      onTurnIntoProject: ConvertToProject.canBecomeProject(item)
          ? _checklistToProject
          : null,
      onComplete: completable ? _onComplete : null,
    );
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

  void _onNotesChanged(String v) => _updateDraft(
    (c) => c.copyWith(
      notes: v.trim().isEmpty ? null : v.trim(),
      clearNotes: v.trim().isEmpty,
    ),
  );

  void _onWaitingChanged(String v) => _updateDraft(
    (c) => c.copyWith(
      waitingOn: v.trim().isEmpty ? null : v.trim(),
      clearWaitingOn: v.trim().isEmpty,
    ),
  );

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
    final ItemEditController controller;
    final bool wrote;
    try {
      controller = ref.read(itemEditControllerProvider(widget.itemId).notifier);
      wrote = await controller.commit();
    } catch (_) {
      if (mounted) setState(() => _saveFailed = true);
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
    if (_saveFailed && mounted) setState(() => _saveFailed = false);
    // A dialog was in the way of closing when it was found deleted.
    if (controller.isDeleted) _closeDeleted();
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
          // The dialog's own context: beside a desktop list the editor sits
          // in the shell's navigator, not the dialog's.
          builder: (dialog) => AlertDialog(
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
                onPressed: () => Navigator.pop(dialog, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
                onPressed: () => Navigator.pop(dialog, true),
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
        if (widget.onLeave case final leave?) {
          leave();
        } else {
          Navigator.of(context).pop();
        }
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

  /// As [completeWithUndo]: the haptic plays with the tap, the editor leaves
  /// as soon as the completion is saved, and its reminders follow.
  Future<void> _onComplete() async {
    if (_changingStatus) return;
    playCompletionHaptic(ref);
    // Resolved before the screen pops: the snackbar and the next-step prompt
    // outlive this widget.
    final complete = ref.read(completeItemProvider);
    final undo = ref.read(undoCompleteProvider);
    final findNextProjectStep = ref.read(findNextProjectStepProvider);
    final findProjectNeedingNextStep = ref.read(
      findProjectNeedingNextStepProvider,
    );
    final changeProjectStatus = ref.read(changeProjectStatusProvider);
    final navigator = Navigator.of(context);
    final l10n = AppLocalizations.of(context);
    final id = widget.itemId;
    WrittenCompletion? completed;
    var reminders = Future<void>.value();
    String? closedProjectId;
    Future<void> onUndo() async {
      final reopened = await undo.writeMany({id: completed?.successor?.id});
      try {
        // The step is open again, so the project the prompt closed is not.
        final projectId = closedProjectId;
        if (projectId != null) {
          await changeProjectStatus(projectId, ProjectStatus.active);
        }
      } finally {
        await settleReminders(() async {
          await reminders;
          await undo.reconcileReminders(reopened);
        });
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
      Item? nextUp;
      try {
        nextUp = await nextStep();
      } catch (e) {
        // Only the snackbar's wording is at stake; the completion is saved.
        debugPrint('[complete] next step lookup FAILED: $e');
      }
      reminders = settleReminders(() => complete.reconcileReminders(completion));
      return nextUp == null || !mounted
          ? snackBar
          : undoSnackBar(
              context,
              message: l10n.completedNextUp(nextUp.title),
              onUndo: onUndo,
            );
    }, onError: l10n.completeError);
    // A recurring step just spawned its next occurrence: still an open step.
    final completion = completed;
    if (completion == null || completion.successor != null) return;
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
      if (widget.onLeave case final leave?) {
        leave();
        _changingStatus = false;
      } else {
        navigator.pop();
      }
    } else {
      _changingStatus = false;
    }
  }

  /// The autosave as the inspector shows it: changes still inside the save
  /// delay, not yet saved, or being written read as saving.
  ItemSaveState get _saveState {
    if (_saveFailed) return ItemSaveState.failed;
    final controller = ref.read(
      itemEditControllerProvider(widget.itemId).notifier,
    );
    final pending =
        (_debounce?.isActive ?? false) ||
        controller.hasUnsavedDraft ||
        _checklist.hasUnsaved ||
        controller.isSaving;
    return pending ? ItemSaveState.saving : ItemSaveState.saved;
  }

  void _seedControllers(Item item) {
    if (_controllersSeeded) return;
    _title.text = item.title;
    _titleBeforeEdit = item.title;
    _notes.text = item.notes ?? '';
    _waitingOn.text = item.waitingOn ?? '';
    _controllersSeeded = true;
  }

  /// Shows text that changed outside this editor while it was open (an
  /// assistant's rename, ADR 0023, or its Undo). Typing keeps the draft equal
  /// to the fields, so they only differ after such a change.
  void _showOutsideEdits(Item item) {
    if (!_controllersSeeded) return;
    void show(TextEditingController field, String? value) {
      final text = value ?? '';
      if (field.text.trim() != text.trim()) field.text = text;
    }

    if (!_titleEmpty && _title.text.trim() != item.title.trim()) {
      _title.text = item.title;
      _titleBeforeEdit = item.title;
    }
    show(_notes, item.notes);
    show(_waitingOn, item.waitingOn);
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(itemEditControllerProvider(widget.itemId));
    ref.listen(checklistOfProvider(widget.itemId), (_, _) {
      unawaited(_checklist.refresh());
    });
    ref.listen(itemEditControllerProvider(widget.itemId), (_, next) {
      if (next.valueOrNull case final item?) _showOutsideEdits(item);
    });
    return PopScope(
      canPop: !_managingItem,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) await _commit();
      },
      child: async.when(
        loading: () => Scaffold(
          appBar: widget.leading == null
              ? null
              : AppBar(leading: widget.leading).inShell(context),
          body: const Center(child: CircularProgressIndicator()),
        ),
        error: (e, st) => Scaffold(
          appBar: AppBar(leading: widget.leading).inShell(context),
          body: ErrorView(
            error: e,
            stackTrace: st,
            onRetry: () =>
                ref.invalidate(itemEditControllerProvider(widget.itemId)),
          ),
        ),
        data: (item) {
          _seedControllers(item);
          ref.read(itemEditControllerProvider(widget.itemId).notifier)
            ..saveBeside = _checklist.flush
            ..onDeleted = _onDeletedElsewhere;
          final onRemoveFromProject =
              widget.projectId != null &&
                  item.projectId == widget.projectId &&
                  item.status == ItemStatus.reference &&
                  !_managingItem
              ? _removeReferenceFromProject
              : null;
          final Widget editor;
          if (widget.inspector && WorkspaceDetailScope.sidePaneOf(context)) {
            editor = ItemInspectorView(
              leading: widget.leading,
              item: item,
              edits: ItemFieldEdits(
                item: item,
                update: _updateDraft,
                commit: _commit,
              ),
              title: _title,
              notes: _notes,
              waitingOn: _waitingOn,
              titleFocus: _titleFocus,
              notesFocus: _notesFocus,
              waitingFocus: _waitingFocus,
              restoredTitle: _titleEmpty ? _titleBeforeEdit : null,
              saveState: _saveState,
              onTextChange: _scheduleDebouncedCommit,
              onTitleChanged: _onTitleChanged,
              onNotesChanged: _onNotesChanged,
              onWaitingChanged: _onWaitingChanged,
              onDelete: () => _onDelete(item),
              onRemoveFromProject: onRemoveFromProject,
              onComplete: _onComplete,
              onReopen: _onReopen,
              checklist: _checklistSection(item, addButton: true),
              footer: widget.footerBuilder?.call(item),
            );
            return AbsorbPointer(absorbing: _managingItem, child: editor);
          }
          editor = _ItemEditView(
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
            onNotesChanged: _onNotesChanged,
            onWaitingChanged: _onWaitingChanged,
            updateDraft: _updateDraft,
            commitNow: _commit,
            onDelete: () => _onDelete(item),
            onRemoveFromProject: onRemoveFromProject,
            onComplete: _onComplete,
            onReopen: _onReopen,
            checklist: _checklistSection(item, addButton: false),
            addChecklist: AddChecklistButton(draft: _checklist),
            footer: widget.footerBuilder?.call(item),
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
    required this.checklist,
    required this.addChecklist,
    this.footer,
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
  final Widget checklist;
  final Widget addChecklist;
  final Widget? footer;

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
    // Energy and Priority choose among actions; an appointment is attended,
    // not chosen, so they only show when already set (ADR 0016).
    final isAppointment = isCalendarItem && item.isAppointment;
    final showPriority =
        (item.status == ItemStatus.nextAction ||
            isCalendarItem ||
            isProjectCapture) &&
        (!isAppointment || item.priority != null) &&
        ref.watch(actionPriorityModeProvider) != ActionPriorityMode.disabled;
    final tagIds =
        ref.watch(itemTagIdsProvider).valueOrNull?[item.id] ?? const [];
    final canComplete = item.status != ItemStatus.done && !isProjectCapture;
    final edits = ItemFieldEdits(
      item: item,
      update: updateDraft,
      commit: commitNow,
    );
    final deferTile = DateTile(
      label: l10n.deferUntilLabel,
      icon: Icons.snooze,
      dateOnly: true,
      value: item.deferUntil,
      onPick: () async {
        final picked = await pickDateOnly(
          context,
          ref,
          initial: item.deferUntil,
          excludeId: item.id,
        );
        if (picked != null && context.mounted) await edits.setDefer(picked);
      },
      onClear: () => edits.setDefer(null),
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
            onSelected: (sel) => edits.setTimeEstimate(sel ? mins : null),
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
          if (!isAppointment || item.energy != null)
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
                        onSelected: (sel) => edits.setEnergy(sel ? e : null),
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
                onChanged: edits.setPriority,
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
            onChanged: edits.setArea,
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
                AppMenuItem(
                  value: 'detach',
                  child: _menuLabel(
                    Icons.link_off,
                    l10n.projectRemoveReference,
                  ),
                ),
              AppMenuItem(
                value: 'delete',
                child: _menuLabel(
                  Icons.delete_outline,
                  isReference ? l10n.projectDeleteReference : l10n.delete,
                ),
              ),
            ],
          ),
        ],
      ).inShell(context),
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
              checklist,
              AttachmentsSection(itemId: item.id, extraButton: addChecklist),
              if (item.addedBy case final app?)
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 4),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AddedByChip(app: app, maxWidth: 320),
                  ),
                ),
              const SizedBox(height: 4),
              StatusSelector(
                current: item.status,
                onChanged: (s) => edits.setStatus(context, ref, s),
              ),
              if (item.status == ItemStatus.reference) ...[
                const SizedBox(height: 12),
                ItemReferenceSectionField(itemId: item.id, title: item.title),
              ],
              if (item.status == ItemStatus.someday) ...[
                const SizedBox(height: 12),
                ItemSomedaySectionField(
                  itemId: item.id,
                  title: item.title,
                  projectId: item.projectId,
                ),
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
                  onChanged: edits.setContext,
                  onCreate: () => edits.createContext(context, ref),
                ),
              ],
              const SizedBox(height: 16),
              ProjectSelector(
                key: ValueKey(item.id),
                projects: projects,
                currentId: item.projectId,
                itemAreaId: item.areaId,
                onChanged: edits.setProject,
              ),
              // A Reference item has Reference sections (the field above), and
              // its project lists it apart from the steps that sections group.
              if (item.projectId case final projectId?
                  when item.status != ItemStatus.reference)
                ProjectSectionField(
                  key: ValueKey('project-section-$projectId'),
                  projectId: projectId,
                  sectionId: item.sectionId,
                  onChanged: edits.setSection,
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
                dateOnly: item.dueIsDate,
                // A Calendar item needs its date, so clearing it takes the
                // item off the calendar (issue #18).
                clearTooltip: isCalendarItem ? l10n.unscheduleTooltip : null,
                onPick: () async {
                  final picked = await pickItemDue(context, ref, item);
                  if (picked != null && context.mounted) {
                    await edits.setDue(context, picked);
                  }
                },
                onClear: () => edits.setDue(context, null),
              ),
              SnoozedReminderRow(item: item),
              if (isCalendarItem)
                AllDaySwitch(
                  key: const Key('edit-all-day-switch'),
                  value: isAllDay,
                  onChanged: (on) => edits.setAllDay(context, ref, on),
                ),
              if (timeWithDates)
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(l10n.timeEstimateSection),
                      CalendarLengthChips(
                        value: estimate,
                        onChanged: edits.setTimeEstimate,
                      ),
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
                  onChanged: edits.setAppointment,
                )
              else
                deferTile,
              _RepeatField(
                key: ValueKey('repeat-${item.id}'),
                summary: item.recurrence != null
                    ? item.localizedRecurrenceSummary(l10n)
                    : l10n.recurrenceOff,
                children: recurrenceEditorFields(context, edits),
              ),
              const SizedBox(height: 8),
              moreDetails,
              ?footer,
            ],
          ),
        ),
      ),
    );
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

/// An icon and a label in a popup menu item: a compact row on desktop, the
/// Material list tile on phones and tablets.
Widget _menuLabel(IconData icon, String label) => isDesktop
    ? Row(
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 10),
          Flexible(child: Text(label)),
        ],
      )
    : ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon),
        title: Text(label),
      );
