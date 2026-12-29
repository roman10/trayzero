import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../common/calendar_aware_date_picker.dart';
import 'new_project_dialog.dart';
import '../../application/backup_prompt.dart';
import '../../application/maybe_request_app_review.dart';
import '../../application/providers.dart';
import '../../application/review_prompt_scheduler.dart';
import '../../application/process_inbox_decision.dart';
import '../../core/clock.dart';
import '../../core/platform_capabilities.dart';
import '../../domain/calendar_slot.dart' show startOfDay;
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/adaptive_sheet.dart';
import '../common/added_by_filter.dart';
import '../common/added_by_filter_bar.dart';
import '../common/adaptive_workspace.dart';
import '../common/empty_state.dart';
import '../common/error_view.dart';
import '../common/leave_guard.dart';
import '../common/localized_dates.dart';
import '../common/localized_recurrence.dart';
import '../common/priority_selector.dart';
import '../common/project_display_labels.dart';
import '../common/all_day_switch.dart';
import '../common/area_picker.dart';
import '../common/localized_entity_labels.dart';
import '../common/reminder_delivery_recovery.dart';
import '../common/tag_picker.dart';
import '../common/reference_section_picker.dart';
import '../common/undo_snack_bar.dart';
import '../capture/capture_sheet.dart';
import '../item_edit/sections.dart' show DateTile, pickDue, pickTimeOn;
import '../contexts/new_context_sheet.dart';
import '../inbox/inbox_filter_bar.dart';
import '../inbox/inbox_filter_controller.dart';
import '../inbox/inbox_selection.dart';
import '../common/item_selection.dart';
import '../projects/project_picker.dart';
import '../review/someday_sections.dart' show somedaySectionCounts;
import '../settings/backup_prompt_card.dart';
import '../settings/settings_controller.dart';
import '../shell/app_shell.dart' show focusDesktopCaptureField;
import '../shell/desktop_toolbar.dart' show ShellAppBar;
import 'clarify_one_screen.dart';
import 'edit_captured_sheet.dart';
import 'process_inbox_controller.dart';
import 'step_cards.dart';

/// The Process Inbox flow — a card-stack walking each captured item through
/// GTD's clarify decision tree. State lives in [ProcessInboxController];
/// terminal decisions go through the [ProcessInboxDecisionUseCase] so the
/// "save → schedule reminders" wiring lives in one place.
///
/// On desktop, with room for the inbox beside every outcome, it is the
/// one-screen Clarify workbench ([ClarifyOneScreen]) instead: at `/process`,
/// and as the Inbox page itself ([inboxPage]).
class ProcessInboxScreen extends ConsumerStatefulWidget {
  const ProcessInboxScreen({this.inboxPage = false, this.selection, super.key});

  /// The desktop Inbox page shows the workbench (see `InboxScreen`, which
  /// has checked the room for it): the Inbox's own bar and a calm Inbox zero
  /// rather than Clarify's.
  final bool inboxPage;

  /// The Inbox rows picked for a bulk action. The Inbox page passes its own,
  /// so picking survives the page changing layout; otherwise Clarify keeps
  /// one.
  final ItemSelection? selection;

  @override
  ConsumerState<ProcessInboxScreen> createState() => _ProcessInboxScreenState();
}

/// Items a session must clarify before Inbox Zero counts as a success
/// moment for the store-rating prompt (ADR 0007).
const _reviewPromptMinProcessed = 5;

class _ProcessInboxScreenState extends ConsumerState<ProcessInboxScreen> {
  ItemSelection? _ownSelection;

  ItemSelection get _selection =>
      widget.selection ?? (_ownSelection ??= ItemSelection());

  /// Whether this page filed an item, so its Inbox zero can tell how the
  /// session went.
  bool _decidedHere = false;

  bool _askedForReview = false;
  bool _reviewSuppressedForDecision = false;
  Future<void> _reviewSettled = Future.value();

  void _haptic([HapticFeedbackKind k = HapticFeedbackKind.selection]) {
    final on = ref.read(hapticsEnabledProvider);
    if (!on) return;
    switch (k) {
      case HapticFeedbackKind.selection:
        HapticFeedback.selectionClick();
      case HapticFeedbackKind.light:
        HapticFeedback.lightImpact();
      case HapticFeedbackKind.medium:
        HapticFeedback.mediumImpact();
      case HapticFeedbackKind.heavy:
        HapticFeedback.heavyImpact();
    }
  }

  Future<void> _createProjectInline(
    Item current,
    ProcessInboxController controller,
  ) async {
    final project = await showNewProjectSheet(
      context,
      ref,
      // As chosen in Clarify so far, not as saved on the item.
      initialAreaId: ref.read(processInboxControllerProvider).selectedAreaId,
    );
    if (project == null || !mounted || !_isClarifying(current)) return;
    controller.setSelectedProject(project.id);
  }

  Future<void> _createContextInline(
    Item current,
    ProcessInboxController controller,
  ) async {
    final created = await showNewContextSheet(context, ref);
    if (created == null || !mounted || !_isClarifying(current)) return;
    controller.setSelectedContext(created.id);
  }

  /// Whether [item] is still the one being clarified. While a dialog is
  /// open a new capture can take over the head of the inbox, or the item
  /// can leave it.
  bool _isClarifying(Item item) =>
      ref.read(processInboxControllerProvider).itemId == item.id;

  /// True while a decision is being saved: the step buttons ignore taps so a
  /// double tap can't file (or trash) the same item twice.
  bool _busy = false;

  /// Opening another place waits for a decision being written, so the item
  /// is filed before Clarify goes.
  final _leaveGuard = BusyLeaveGuard();

  @override
  void initState() {
    super.initState();
    addLeaveGuard(_leaveGuard.call);
  }

  @override
  void dispose() {
    removeLeaveGuard(_leaveGuard.call);
    _leaveGuard.dispose();
    _ownSelection?.dispose();
    super.dispose();
  }

  /// With no sections yet the picker could only offer "New section", so this
  /// goes straight to naming one. Otherwise the picker leads with Unfiled.
  Future<void> _chooseReferenceSection(Item current) async {
    final l = AppLocalizations.of(context);
    // Read at tap time: the step may have been built before sections loaded.
    final sections = ref.read(referenceSectionsProvider).valueOrNull ?? {};
    final ReferenceDestination? choice = sections.isEmpty
        ? (id: null, newName: null)
        : await showReferenceSectionPicker(
            context,
            sections: sections,
            subtitle: current.title,
            includeUnfiled: true,
          );
    if (choice == null || !mounted) return;
    var newSection = choice.newName;
    if (choice.id == null && newSection == null) {
      newSection = await _askForText(
        title: l.referenceNewSection,
        hint: l.nameLabel,
      );
      if (newSection == null || !mounted) return;
    }
    if (!_isClarifying(current)) return;
    await _decide(
      current,
      referenceDecisionFor(
        sections,
        sectionId: choice.id,
        newName: newSection,
      ),
    );
  }

  /// Someday / Maybe in a section (ADR 0025). With no Someday sections it
  /// files at once, as it always has; with some, the picker leads with No
  /// section and can name a new one. Clarify never makes the first Someday
  /// section: that starts in the Someday list.
  Future<void> _chooseSomedaySection(Item current) async {
    final l = AppLocalizations.of(context);
    // Read at tap time: the step may have been built before sections loaded.
    final sections = ref.read(somedaySectionsProvider).valueOrNull ?? {};
    if (sections.isEmpty) return _decide(current, const SomedayDecision());
    // The counts need every Someday item: wait for the list rather than
    // count a list that has not loaded yet as empty.
    final someday = await ref.read(somedayProvider.future);
    if (!mounted) return;
    final choice = await showReferenceSectionPicker(
      context,
      sections: sections,
      subtitle: current.title,
      includeUnfiled: true,
      title: l.somedayMaybe,
      unfiledLabel: l.somedayNoSection,
      counts: somedaySectionCounts(
        someday,
        sections,
        ref.read(somedayFilingsProvider).valueOrNull ?? const {},
      ),
    );
    if (choice == null || !mounted) return;
    var newSection = choice.newName;
    if (choice.id == null && newSection == null) {
      newSection = await _askForText(
        title: l.referenceNewSection,
        hint: l.nameLabel,
      );
      if (newSection == null || !mounted) return;
    }
    if (!_isClarifying(current)) return;
    await _decide(
      current,
      somedayDecisionFor(sections, sectionId: choice.id, newName: newSection),
    );
  }

  /// Rewords the capture on the card. Busy while the sheet is open, so no
  /// decision can file the old wording before the edit is saved.
  Future<void> _editCaptured(Item current) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await showEditCapturedSheet(context, current);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _chooseProjectSetup(Item current) async {
    final choice = await showNewProjectDialog(
      context,
      title: current.title,
      dueAt: current.dueAt,
    );
    if (!mounted || choice == null || !_isClarifying(current)) return;
    await _decide(
      current,
      ToProjectDecision(draft: choice.draft),
      setUpProject: choice.setUp,
    );
  }

  Future<void> _decide(
    Item current,
    ProcessingDecision d, {
    bool setUpProject = false,
  }) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(processInboxControllerProvider.notifier);
    final purge = ref.read(purgeTrashProvider);
    // With the tap, not after the save and its reminder work.
    _haptic(switch (d) {
      TrashDecision() => HapticFeedbackKind.light,
      DoItNowDecision() => HapticFeedbackKind.medium,
      _ => HapticFeedbackKind.medium,
    });
    setState(() => _busy = true);
    _reviewSuppressedForDecision = false;
    final ProcessingResult result;
    // The decision's reminder work. The next item and the Undo offer do not
    // wait for it; setting reminders again on Undo, and purging, do.
    final Future<void> reminders;
    _leaveGuard.busy = true;
    try {
      (:result, :reminders) = await controller.decide(current, d);
    } catch (_) {
      if (mounted) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.saveError)));
        setState(() => _busy = false);
      }
      return;
    } finally {
      _leaveGuard.busy = false;
    }
    if (!mounted) {
      // Left the screen mid-save: no Undo to offer, so finish a trash now.
      if (d is TrashDecision) {
        await reminders;
        await purge(ids: [current.id]);
      }
      return;
    }
    _decidedHere = true;
    // Every decision but Convert-to-Project can be taken back: the item goes
    // back to the inbox exactly as it was. (Undoing a Project conversion
    // would also have to unwind the Project row it created.)
    messenger.hideCurrentSnackBar();
    final bar = messenger.showSnackBar(
      undoSnackBar(
        context,
        message: switch (d) {
          TrashDecision() => l10n.deletedItemsSnackbar(1),
          DoItNowDecision() => l10n.completed,
          _ => l10n.processFiledSnackbar,
        },
        onUndo: d.isUndoable
            ? () => controller.undoDecision(
                current,
                d,
                spawnedRecurrenceId: result.spawnedRecurrenceId,
                reminders: reminders,
              )
            : null,
      ),
    );
    _reviewSettled = bar.closed.then((_) {});
    if (d is TrashDecision) {
      // The trashed row is only hard-deleted once Undo is no longer possible.
      unawaited(
        bar.closed
            .then((reason) async {
              if (reason != SnackBarClosedReason.action) {
                await reminders;
                await purge(ids: [current.id]);
              }
            })
            .catchError((Object _) {}),
      );
    }
    final now = ref.read(clockProvider).now();
    final needsReminderCheck = switch (d) {
      ToCalendarDecision(:final dueAt) =>
        (dueAt ?? current.dueAt)?.isAfter(now) ?? false,
      ToNextActionDecision(:final dueAt, :final deferUntil) =>
        (dueAt?.isAfter(now) ?? false) || (deferUntil?.isAfter(now) ?? false),
      _ => false,
    };
    try {
      if (needsReminderCheck && mounted) {
        _reviewSuppressedForDecision = await ensureReminderDeliveryReachable(
          context,
          ref,
        );
      }
    } catch (error) {
      // The decision is already saved. Recovery must not lock processing or
      // turn an interrupted permission flow into a rating opportunity.
      _reviewSuppressedForDecision = true;
      debugPrint('[process] Reminder recovery failed: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    final projectId = result.projectId;
    if (setUpProject &&
        projectId != null &&
        ModalRoute.of(context)?.isCurrent == true) {
      messenger.hideCurrentSnackBar();
      await context.pushNamed(
        'process-project-setup',
        pathParameters: {'id': projectId},
      );
    }
    if (mounted) _maybeAskForReview();
  }

  /// Inbox Zero after a real processing session is a success moment; the
  /// policy decides whether to actually ask for a store rating (ADR 0007).
  void _maybeAskForReview() {
    if (_askedForReview ||
        // Visiting an empty Inbox page is no processing session.
        (widget.inboxPage && !_decidedHere) ||
        _busy ||
        _reviewSuppressedForDecision ||
        !mounted ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    final s = ref.read(processInboxControllerProvider);
    final empty = ref.read(inboxItemsProvider).valueOrNull?.isEmpty ?? false;
    if (!empty || s.filed + s.doneNow + s.trashed < _reviewPromptMinProcessed) {
      return;
    }
    _askedForReview = true;
    final route = ModalRoute.of(context);
    ref
        .read(reviewPromptSchedulerProvider)
        .schedule(
          ReviewMoment.inboxZero,
          settled: _reviewSettled,
          isRelevant: () =>
              mounted &&
              (route?.isCurrent ?? false) &&
              (ref.read(inboxItemsProvider).valueOrNull?.isEmpty ?? false),
        );
  }

  /// Has Clarify take what this page lists while it is the page in front:
  /// the filtered rows on the Inbox page, the whole Inbox at `/process`.
  void _claimQueue() {
    if (!(ModalRoute.isCurrentOf(context) ?? true)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
      ref
          .read(processInboxControllerProvider.notifier)
          .followInboxPage(widget.inboxPage);
    });
  }

  void _showAll() =>
      ref.read(inboxAddedByFilterProvider.notifier).set(AddedByFilter.anyone);

  @override
  Widget build(BuildContext context) {
    _claimQueue();
    // The inbox stream and the session tally update in either order, so
    // check whenever either changes.
    ref.listen(inboxItemsProvider, (_, _) => _maybeAskForReview());
    ref.listen(processInboxControllerProvider, (_, _) => _maybeAskForReview());
    final inbox = ref.watch(inboxItemsProvider);
    final view = widget.inboxPage
        ? ref.watch(inboxViewProvider).valueOrNull
        : null;
    final items = view?.items ?? inbox.valueOrNull;
    final state = ref.watch(processInboxControllerProvider);
    final l10n = AppLocalizations.of(context);

    if (items == null) {
      return Scaffold(
        appBar: widget.inboxPage
            ? _workbenchBar(const [])
            : AppBar(title: Text(l10n.processTitle)).inShell(context),
        body: inbox.when(
          data: (_) => const SizedBox.shrink(),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => ErrorView(
            error: error,
            stackTrace: stackTrace,
            onRetry: () => ref.invalidate(inboxItemsProvider),
          ),
        ),
      );
    }

    if (view != null && items.isEmpty && view.total > 0) {
      return _buildNoneShown(view);
    }
    if (items.isEmpty) {
      if (widget.inboxPage) return _buildInboxZero(state);
      return Scaffold(
        appBar: AppBar(title: Text(l10n.processTitle)).inShell(context),
        body: EmptyState(
          icon: Icons.celebration_outlined,
          title: l10n.processCompleteTitle,
          message: state.filed + state.doneNow + state.trashed == 0
              ? l10n.processCompleteNoItems
              : l10n.processCompleteStats(
                  state.filed,
                  state.doneNow,
                  state.trashed,
                ),
          action: FilledButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back),
            label: Text(l10n.back),
          ),
        ),
      );
    }

    final current = clarifyingItem(items, state.itemId);
    if (widget.inboxPage) {
      return _buildOneScreen(items, current, state);
    }
    // Desktop pages with room for the queue beside the outcomes clarify on
    // one screen; narrower ones, phones and tablets keep the step-by-step
    // flow.
    return LayoutBuilder(
      builder: (context, constraints) =>
          isDesktop && hasClarifyOneScreenRoom(context, constraints)
          ? _buildOneScreen(items, current, state)
          : _buildSteps(items, current, state),
    );
  }

  /// The workbench's bar: the Inbox's on the Inbox page, Clarify's with
  /// Back over another page; while rows are picked, their count and actions.
  PreferredSizeWidget _workbenchBar(List<Item> items) => inboxAppBar(
    context,
    ref,
    selection: _selection,
    items: items,
    title: widget.inboxPage ? null : AppLocalizations.of(context).processTitle,
  );

  Widget _buildOneScreen(
    List<Item> items,
    Item current,
    ProcessInboxState state,
  ) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: _selection,
      builder: (context, _) => ClarifyOneScreen(
        items: items,
        current: current,
        busy: _busy,
        appBar: _workbenchBar(items),
        selection: _selection,
        showBackupPrompt: widget.inboxPage,
        filterBar: widget.inboxPage
            ? InboxFilterBar(selection: _selection)
            : null,
        onOpenItem: (id) => context.push(
          Uri(
            path: '/item/$id',
            queryParameters: {'workspace': 'inbox'},
          ).toString(),
        ),
        assignment: _capturedAssignment(current, l10n),
        details: state.step == ProcessStep.detail
            ? _buildStep(state, current, inline: true)
            : null,
        onDecide: (item, decision, {setUpProject = false}) =>
            _decide(item, decision, setUpProject: setUpProject),
        onEditCaptured: _editCaptured,
        onScheduleOnCalendar: (item, {appointment = false}) =>
            _scheduleOnCalendar(item, step: null, appointment: appointment),
      ),
    );
  }

  /// The desktop Inbox page when its filter hides every item. Not Inbox
  /// zero: there is still something to clarify.
  Widget _buildNoneShown(InboxView view) => ListenableBuilder(
    listenable: _selection,
    builder: (context, _) {
      _selection.retain(view.items);
      return Scaffold(
        appBar: _workbenchBar(view.items),
        body: ListView(
          children: [
            InboxFilterBar(selection: _selection),
            AddedByNoMatches(
              filter: view.filter,
              total: view.total,
              onShowAll: _showAll,
            ),
          ],
        ),
      );
    },
  );

  /// The desktop Inbox page with nothing to clarify: a calm Inbox zero, with
  /// the session's tally once this page has filed something.
  Widget _buildInboxZero(ProcessInboxState state) {
    final l10n = AppLocalizations.of(context);
    final tally =
        _decidedHere && state.filed + state.doneNow + state.trashed > 0;
    return ListenableBuilder(
      listenable: _selection,
      builder: (context, _) => Scaffold(
        appBar: _workbenchBar(const []),
        body: CustomScrollView(
          slivers: [
            if (ref.watch(backupPromptVisibleProvider))
              const SliverToBoxAdapter(child: BackupPromptCard()),
            SliverFillRemaining(
              child: EmptyState(
                icon: Icons.inbox_outlined,
                title: tally ? l10n.processCompleteTitle : l10n.inboxEmptyTitle,
                message: tally
                    ? l10n.processCompleteStats(
                        state.filed,
                        state.doneNow,
                        state.trashed,
                      )
                    : l10n.inboxEmptyMessageDesktop,
                action: FilledButton.icon(
                  // The bar's capture field, where the window shows one.
                  onPressed: () {
                    if (!focusDesktopCaptureField()) showCaptureSheet(context);
                  },
                  icon: const Icon(Icons.add),
                  label: Text(l10n.inboxEmptyAction),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSteps(List<Item> items, Item current, ProcessInboxState state) {
    final controller = ref.read(processInboxControllerProvider.notifier);
    final l10n = AppLocalizations.of(context);
    final stepNumber = state.stepIndex + 1;
    final pinFileButton = MediaQuery.sizeOf(context).width < 600;
    final fileButton = state.step == ProcessStep.detail
        ? FilledButton.icon(
            icon: const Icon(Icons.check),
            label: Text(
              state.calendarDate == null
                  ? l10n.processFileNextAction
                  : l10n.processFileCalendar,
              textAlign: TextAlign.center,
            ),
            onPressed: _busy || state.deadlineBeforeStart
                ? null
                : () => _decide(current, state.detailDecision()),
          )
        : null;
    return Scaffold(
      appBar: AppBar(
        leading: state.canGoBack
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                tooltip: l10n.previousStepTooltip,
                onPressed: controller.back,
              )
            : null,
        title: Text(l10n.processTitle),
        actions: [
          IconButton(
            tooltip: l10n.skipItemTooltip,
            icon: const Icon(Icons.skip_next),
            onPressed: () async {
              await controller.skip(current);
              _haptic();
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: LinearProgressIndicator(
            value: stepNumber / state.stepCount,
            minHeight: 3,
          ),
        ),
      ).inShell(context),
      bottomNavigationBar: pinFileButton && fileButton != null
          ? SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: fileButton,
            )
          : null,
      body: SafeArea(
        child: AdaptiveWorkbench(
          key: ValueKey((current.id, state.step)),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          primary: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 16,
                runSpacing: 4,
                children: [
                  Text(l10n.processStepCounter(stepNumber, state.stepCount)),
                  Text(l10n.processItemsRemaining(items.length)),
                ],
              ),
              const SizedBox(height: 12),
              CapturedCard(
                key: ValueKey(current.id),
                item: current,
                assignment: state.step == ProcessStep.detail
                    ? null
                    : _capturedAssignment(current, l10n),
                onEdit: _busy ? null : () => _editCaptured(current),
              ),
            ],
          ),
          detail: AbsorbPointer(
            absorbing: _busy,
            child: _buildStep(
              state,
              current,
              actions: !pinFileButton && fileButton != null
                  ? Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        TextButton(
                          onPressed: controller.back,
                          child: Text(l10n.back),
                        ),
                        fileButton,
                      ],
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  String? _capturedAssignment(Item item, AppLocalizations l10n) {
    final projectId = item.projectId;
    final project = projectId == null
        ? null
        : ref
              .watch(projectsProvider)
              .valueOrNull
              ?.where((p) => p.id == projectId)
              .firstOrNull;
    final projectLabel = project == null
        ? null
        : ref.watch(projectDisplayLabelsProvider(l10n))[project.id];
    final areaId = item.areaId ?? project?.areaId;
    final area = areaId == null
        ? null
        : ref
              .watch(areasProvider)
              .valueOrNull
              ?.where((a) => a.id == areaId)
              .firstOrNull;
    final labels = [
      if (projectLabel != null) projectLabel.text,
      if (area != null &&
          !(projectLabel?.qualified == true && area.id == project?.areaId))
        area.name,
    ];
    return labels.isEmpty ? null : labels.join(' · ');
  }

  Widget _buildStep(
    ProcessInboxState state,
    Item current, {
    Widget? actions,
    bool inline = false,
  }) {
    final controller = ref.read(processInboxControllerProvider.notifier);
    switch (state.step) {
      case ProcessStep.actionable:
        final sections = ref.watch(referenceSectionsProvider).valueOrNull;
        // Kept loaded for the Someday button, which reads it at tap time.
        ref.watch(somedaySectionsProvider);
        ref.watch(somedayFilingsProvider);
        ref.watch(somedayProvider);
        return StepActionable(
          hasSections: sections?.isNotEmpty ?? false,
          onFileIn: () => _chooseReferenceSection(current),
          onYes: controller.advance,
          onAppointment: () => _scheduleOnCalendar(
            current,
            step: ProcessStep.actionable,
            appointment: true,
          ),
          onReference: () => _decide(current, const ReferenceDecision()),
          onSomeday: () => _chooseSomedaySection(current),
          onTrash: () => _decide(current, const TrashDecision()),
        );
      case ProcessStep.twoMin:
        return StepTwoMin(
          onYes: () => _decide(current, const DoItNowDecision()),
          onNo: controller.advance,
        );
      case ProcessStep.delegate:
        final l10n = AppLocalizations.of(context);
        return StepDelegate(
          onYes: () async {
            final who = await _askForText(
              title: l10n.waitingOnPromptTitle,
              hint: l10n.waitingOnPromptHint,
            );
            if (who == null) return;
            await _decide(current, WaitingDecision(who));
          },
          onNo: controller.advance,
        );
      case ProcessStep.singleStep:
        return StepSingleStep(
          onProject: () => _chooseProjectSetup(current),
          onSingle: controller.advance,
        );
      case ProcessStep.defer:
        final captured = current.deferUntil;
        final capturedDue = current.dueAt;
        return StepDefer(
          // Dates recognized at capture (ADR 0007) become one-tap choices.
          capturedStart: captured,
          capturedStartIsDate: current.deferIsDate,
          capturedDue: capturedDue,
          capturedDueIsDate: current.dueIsDate,
          onUseCapturedStart: captured == null
              ? null
              : () => controller.advanceToDetails(
                  deferUntil: captured,
                  deferDateOnly: current.deferDateOnly,
                ),
          onCalendar: () => _scheduleOnCalendar(current),
          onSetDefer: () async {
            final when = await _pickDate(notAfter: state.dueAt);
            if (when == null || !_stillChoosingDate(current)) return;
            final repeat = (await _pickRecurrence())?.value;
            if (!_stillChoosingDate(current)) return;
            controller.advanceToDetails(
              deferUntil: when,
              recurrence: repeat,
              replaceRecurrence: true,
            );
          },
          onSkip: () => controller.advanceToDetails(),
        );
      case ProcessStep.detail:
        final l10n = AppLocalizations.of(context);
        final calendar = state.calendarDate;
        final appointment = calendar != null && state.appointment;
        final projects =
            ref
                .watch(projectChoicesProvider(state.selectedProjectId))
                .valueOrNull ??
            const <Project>[];
        return StepDetail(
          inline: inline,
          contexts: ref.watch(contextsProvider).valueOrNull ?? const [],
          projects: projects,
          selectedContextId: state.selectedContextId,
          selectedProjectId: state.selectedProjectId,
          energy: state.energy,
          timeEstimate: state.timeEstimate,
          capturedTimeEstimate: current.timeEstimateMinutes,
          deferUntil: state.defer,
          deferDateOnly: state.deferDateOnly,
          appointment: appointment,
          calendarAllDay: state.calendarAllDay,
          deadlineField: calendar == null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DateTile(
                      label: l10n.dueByLabel,
                      icon: Icons.event_outlined,
                      value: state.dueAt,
                      dateOnly: state.dueDateOnly,
                      onPick: () async {
                        final due = state.dueAt;
                        final picked = await pickDue(
                          context,
                          ref,
                          initial: due == null
                              ? null
                              : (at: due, dateOnly: state.dueDateOnly),
                          excludeId: current.id,
                        );
                        if (picked != null &&
                            _stillChoosingDate(current, ProcessStep.detail) &&
                            !_busy) {
                          controller.setDeadline(picked);
                        }
                      },
                      onClear: () => controller.setDeadline(null),
                    ),
                    if (state.deadlineBeforeStart)
                      Text(
                        l10n.deadlineBeforeStart,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    const Divider(height: 1),
                    _repeatRow(state, current),
                  ],
                )
              : null,
          allDayField: calendar == null
              ? null
              : AllDaySwitch(
                  key: const Key('process-all-day-switch'),
                  value: state.calendarAllDay,
                  onChanged: (on) async {
                    const step = ProcessStep.detail;
                    final day = calendar.date;
                    if (on) {
                      controller.setCalendarAllDay(true, startOfDay(day));
                      return;
                    }
                    final timed = await pickTimeOn(context, ref, day);
                    if (timed == null || !_stillChoosingDate(current, step)) {
                      return;
                    }
                    controller.setCalendarAllDay(false, timed);
                  },
                ),
          // Just show up is set by the way in, so Clarify only says what
          // it means; the switch stays in the item editor (ADR 0016).
          appointmentField: appointment
              ? ListTile(
                  key: const Key('process-appointment-note'),
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event_available_outlined),
                  title: Text(l10n.appointmentSwitchHelp),
                )
              : null,
          calendarSummary: calendar == null
              ? null
              : (
                  date: l10n.planScheduledOnDate(
                    localizedDeferLabel(
                      calendar.date,
                      l10n,
                      now: ref.read(clockProvider).now(),
                      alwaysShowTime: !state.calendarAllDay,
                      use24h: use24HourOf(context),
                    ),
                  ),
                  repeat: calendar.fromCapture && current.recurrence != null
                      ? current.localizedRecurrenceSummary(l10n)
                      : state.recurrence?.localizedLabel(l10n) ??
                            l10n.recurrenceOff,
                ),
          onChangeCalendarDate: calendar == null
              ? null
              : () async {
                  const step = ProcessStep.detail;
                  final when = await _pickDateTime(
                    current,
                    step: step,
                    initial: calendar.date,
                    // An all-day filing changes day and stays all day.
                    dateOnly: state.calendarAllDay,
                  );
                  if (when == null || !_stillChoosingDate(current, step)) {
                    return;
                  }
                  final repeat = (await _pickRecurrence())?.value;
                  if (!_stillChoosingDate(current, step)) return;
                  controller.advanceToDetails(
                    calendarDate: (date: when, fromCapture: false),
                    allDay: state.calendarAllDay,
                    recurrence: repeat,
                    appointment: state.appointment,
                  );
                },
          onChangeDefer: calendar != null
              ? null
              : () async {
                  const step = ProcessStep.detail;
                  final when = await _pickDate(notAfter: state.dueAt);
                  if (when == null || !_stillChoosingDate(current, step)) {
                    return;
                  }
                  final repeat = (await _pickRecurrence())?.value;
                  if (!_stillChoosingDate(current, step)) return;
                  controller.advanceToDetails(
                    deferUntil: when,
                    recurrence: repeat,
                    replaceRecurrence: true,
                  );
                },
          onClearDefer: state.defer == null
              ? null
              : () => controller.advanceToDetails(),
          selectedAreaId: state.selectedAreaId,
          priority: state.priority,
          hasTags:
              ref
                  .watch(itemTagIdsProvider)
                  .valueOrNull?[current.id]
                  ?.isNotEmpty ??
              false,
          onContext: controller.setSelectedContext,
          onCreateContext: () => _createContextInline(current, controller),
          onProject: controller.setSelectedProject,
          onCreateProject: () => _createProjectInline(current, controller),
          onPickProject: () async {
            final pick = await showProjectPicker(
              context,
              currentId: state.selectedProjectId,
              newProjectAreaId: state.selectedAreaId,
            );
            if (pick == null || !mounted || !_isClarifying(current)) return;
            controller.setSelectedProject(switch (pick) {
              ProjectPickNone() => null,
              ProjectPickId(:final id) => id,
            });
          },
          onEnergy: controller.setEnergy,
          onTime: controller.setTimeEstimate,
          areaField: TaskAreaField(
            areaId: state.selectedAreaId,
            projectId: state.selectedProjectId,
            key: ValueKey(current.id),
            onChanged: controller.setSelectedArea,
          ),
          prioritySelector:
              ref.watch(actionPriorityModeProvider) ==
                  ActionPriorityMode.disabled
              ? null
              : PrioritySelector(
                  value: state.priority,
                  onChanged: controller.setPriority,
                ),
          actions: actions,
          tags: (ref.watch(tagsProvider).valueOrNull ?? const []).isEmpty
              ? null
              : ItemTagsField(itemId: current.id),
        );
    }
  }

  // A new capture can jump to the head while a picker is open. A null [step]
  // is the one-screen Clarify, which has no steps to leave.
  bool _stillChoosingDate(Item item, [ProcessStep? step = ProcessStep.defer]) =>
      mounted &&
      (step == null || ref.read(processInboxControllerProvider).step == step) &&
      _isClarifying(item);

  /// Asks for the Calendar day: opens on the date the item arrived with
  /// (issue #16), its due date before its start date, and asks for a time
  /// unless that date is all day. Keeping that date keeps its repeat rule and
  /// All day, whatever time a day without one is given; another date asks for
  /// a repeat. Then the details of the Calendar filing follow, as an
  /// [appointment] when chosen through that door (ADR 0016).
  Future<void> _scheduleOnCalendar(
    Item current, {
    ProcessStep? step = ProcessStep.defer,
    bool appointment = false,
  }) async {
    final controller = ref.read(processInboxControllerProvider.notifier);
    final due = current.dueAt;
    final captured = due ?? current.deferUntil;
    final isDate = due != null ? current.dueIsDate : current.deferIsDate;
    final allDay = due != null && current.isAllDay;
    final when = await _pickDateTime(
      current,
      step: step,
      initial: captured,
      initialIsDate: isDate,
      dateOnly: allDay,
    );
    if (when == null || !_stillChoosingDate(current, step)) return;
    if ((isDate ? startOfDay(when) : when) == captured) {
      controller.advanceToDetails(
        calendarDate: (date: when, fromCapture: true),
        allDay: allDay,
        appointment: appointment,
      );
      return;
    }
    final repeat = (await _pickRecurrence())?.value;
    if (!_stillChoosingDate(current, step)) return;
    controller.advanceToDetails(
      calendarDate: (date: when, fromCapture: false),
      allDay: allDay,
      recurrence: repeat,
      appointment: appointment,
    );
  }

  /// A next action's repeat, under its deadline: tapping it offers the
  /// quick cadences. Recurrence advances the defer date and the deadline,
  /// so with neither it is disabled and says which date to add.
  Widget _repeatRow(ProcessInboxState state, Item current) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(processInboxControllerProvider.notifier);
    final enabled = state.hasRepeatAnchor;
    // A repeat the item arrived with stays unless another is chosen.
    final keepsCaptured =
        !state.replaceRecurrence &&
        state.recurrence == null &&
        current.recurrence != null;
    final summary = !enabled
        ? l10n.recurrenceNeedsDueDateHint
        : keepsCaptured
        ? current.localizedRecurrenceSummary(l10n)
        : state.recurrence?.localizedLabel(l10n) ?? l10n.recurrenceOff;
    return ListTile(
      key: const Key('process-repeat'),
      contentPadding: EdgeInsets.zero,
      enabled: enabled,
      leading: const Icon(Icons.repeat),
      title: Text(l10n.repeatSection),
      subtitle: Text(summary),
      trailing: enabled ? const Icon(Icons.chevron_right) : null,
      onTap: () async {
        const step = ProcessStep.detail;
        final pick = await _pickRecurrence();
        if (pick == null || !_stillChoosingDate(current, step) || _busy) {
          return;
        }
        controller.setRecurrence(pick.value);
      },
    );
  }

  Future<String?> _askForText({required String title, required String hint}) =>
      showDialog<String>(
        context: context,
        builder: (_) => _AskTextDialog(title: title, hint: hint),
      );

  /// Date-only defer (GTD tickler). Returns local start-of-day so the item
  /// is visible in Next Actions for the whole target day; the "Ready:"
  /// reminder hour is decided separately at save time
  /// (see `deferReminderAt` / `deferSurfaceMinutesProvider`).
  /// [notAfter] is the deadline: a start date past it can't be picked.
  Future<DateTime?> _pickDate({DateTime? notAfter}) async {
    final now = ref.read(clockProvider).now();
    final deadline = notAfter != null && !notAfter.isBefore(startOfDay(now))
        ? notAfter
        : null;
    final date = await showCalendarAwareDatePicker(
      context: context,
      firstDate: now,
      lastDate: deadline ?? now.add(const Duration(days: 365 * 5)),
      initialDate: now,
    );
    if (date == null) return null;
    return DateTime(date.year, date.month, date.day);
  }

  /// Quick cadence pick shown right after a date is set on the calendar /
  /// defer-until paths, and from a next action's Repeat row. The value is
  /// null for a one-off; dismissing the sheet returns null itself, which
  /// the date paths read as a one-off (the safe default) and the Repeat row
  /// as no change. Advanced tuning (interval, weekdays, end condition) stays
  /// in the item editor.
  Future<({Recurrence? value})?> _pickRecurrence() {
    return showAdaptiveSheet<({Recurrence? value})>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final scheme = Theme.of(sheetContext).colorScheme;
        final l10n = AppLocalizations.of(sheetContext);
        ListTile option(String label, IconData icon, Recurrence? value) =>
            ListTile(
              leading: Icon(icon),
              title: Text(label),
              onTap: () => Navigator.pop(sheetContext, (value: value)),
            );
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      l10n.recurrencePrompt,
                      style: TextStyle(
                        fontSize: 11.5,
                        letterSpacing: 0.6,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                option(l10n.recurrenceOff, Icons.block, null),
                for (final r in Recurrence.values)
                  option(r.localizedLabel(l10n), Icons.repeat, r),
              ],
            ),
          ),
        );
      },
    );
  }

  /// [initial] seeds both pickers when changing a date already chosen; with
  /// [initialIsDate] it has no time to offer.
  Future<DateTime?> _pickDateTime(
    Item item, {
    ProcessStep? step = ProcessStep.defer,
    DateTime? initial,
    bool initialIsDate = false,
    bool dateOnly = false,
  }) async {
    final now = ref.read(clockProvider).now();
    final seed = initial != null && initial.isAfter(now) ? initial : null;
    final date = await showCalendarAwareDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 5)),
      initialDate: seed ?? now,
    );
    if (date == null || !mounted || !_stillChoosingDate(item, step)) {
      return null;
    }
    if (dateOnly) return DateTime(date.year, date.month, date.day);
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        seed == null || initialIsDate ? nextFullHour(now) : seed,
      ),
    );
    if (time == null) return null;
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }
}

enum HapticFeedbackKind { selection, light, medium, heavy }

/// Single-field prompt. OK stays disabled until something is typed, so it
/// never closes the dialog without a result.
class _AskTextDialog extends StatefulWidget {
  const _AskTextDialog({required this.title, required this.hint});

  final String title;
  final String hint;

  @override
  State<_AskTextDialog> createState() => _AskTextDialogState();
}

class _AskTextDialogState extends State<_AskTextDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(hintText: widget.hint),
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _controller.text.trim().isEmpty ? null : _submit,
          child: Text(l10n.ok),
        ),
      ],
    );
  }
}
