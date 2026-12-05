import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/maybe_request_app_review.dart';
import '../../application/providers.dart';
import '../../application/review_prompt_scheduler.dart';
import '../../application/process_inbox_decision.dart';
import '../../core/clock.dart';
import '../../domain/calendar_slot.dart' show startOfDay;
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/adaptive_sheet.dart';
import '../common/adaptive_workspace.dart';
import '../common/empty_state.dart';
import '../common/error_view.dart';
import '../common/localized_dates.dart';
import '../common/localized_recurrence.dart';
import '../common/priority_selector.dart';
import '../common/project_display_labels.dart';
import '../common/all_day_switch.dart';
import '../common/appointment_switch.dart';
import '../common/area_picker.dart';
import '../common/localized_entity_labels.dart';
import '../common/reminder_delivery_recovery.dart';
import '../common/tag_picker.dart';
import '../common/reference_section_picker.dart';
import '../common/undo_snack_bar.dart';
import '../item_edit/sections.dart' show DateTile, nextFullHour, pickTimeOn;
import '../contexts/new_context_sheet.dart';
import '../projects/project_picker.dart';
import '../settings/settings_controller.dart';
import 'edit_captured_sheet.dart';
import 'process_inbox_controller.dart';
import 'step_cards.dart';

/// The Process Inbox flow — a card-stack walking each captured item through
/// GTD's clarify decision tree. State lives in [ProcessInboxController];
/// terminal decisions go through the [ProcessInboxDecisionUseCase] so the
/// "save → schedule reminders" wiring lives in one place.
class ProcessInboxScreen extends ConsumerStatefulWidget {
  const ProcessInboxScreen({super.key});

  @override
  ConsumerState<ProcessInboxScreen> createState() => _ProcessInboxScreenState();
}

/// Items a session must clarify before Inbox Zero counts as a success
/// moment for the store-rating prompt (ADR 0007).
const _reviewPromptMinProcessed = 5;

class _ProcessInboxScreenState extends ConsumerState<ProcessInboxScreen> {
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
    final project = await showNewProjectSheet(context, ref);
    if (project == null ||
        !mounted ||
        ref.read(inboxItemsProvider).valueOrNull?.firstOrNull?.id !=
            current.id) {
      return;
    }
    controller.setSelectedProject(project.id);
  }

  Future<void> _createContextInline(
    Item current,
    ProcessInboxController controller,
  ) async {
    final created = await showNewContextSheet(context, ref);
    if (created == null ||
        !mounted ||
        ref.read(inboxItemsProvider).valueOrNull?.firstOrNull?.id !=
            current.id) {
      return;
    }
    controller.setSelectedContext(created.id);
  }

  /// True while a decision is being saved: the step buttons ignore taps so a
  /// double tap can't file (or trash) the same item twice.
  bool _busy = false;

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
    // A typed name that matches an existing section files into it, so the
    // decision only claims sections it really creates; Undo removes those.
    var sectionId = choice.id == '' ? null : choice.id;
    final typedId = newSection?.trim().toLowerCase();
    if (typedId != null && sections.containsKey(typedId)) {
      sectionId = typedId;
      newSection = null;
    }
    if (ref.read(inboxItemsProvider).valueOrNull?.firstOrNull?.id !=
        current.id) {
      return;
    }
    await _decide(
      current,
      ReferenceDecision(sectionId: sectionId, newSection: newSection),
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
    final l10n = AppLocalizations.of(context);
    final setUp = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text(l10n.newProject),
        content: Text(current.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.processCreateProjectAndContinue),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.processCreateAndSetUpProject),
          ),
        ],
      ),
    );
    if (!mounted ||
        setUp == null ||
        ref.read(inboxItemsProvider).valueOrNull?.firstOrNull?.id !=
            current.id) {
      return;
    }
    await _decide(current, const ToProjectDecision(), setUpProject: setUp);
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
    setState(() => _busy = true);
    _reviewSuppressedForDecision = false;
    final ProcessingResult result;
    try {
      result = await controller.decide(current, d);
    } catch (_) {
      if (mounted) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.saveError)));
        setState(() => _busy = false);
      }
      return;
    }
    if (!mounted) {
      // Left the screen mid-save: no Undo to offer, so finish a trash now.
      if (d is TrashDecision) await purge(ids: [current.id]);
      return;
    }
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
    _haptic(switch (d) {
      TrashDecision() => HapticFeedbackKind.light,
      DoItNowDecision() => HapticFeedbackKind.medium,
      _ => HapticFeedbackKind.medium,
    });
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

  @override
  Widget build(BuildContext context) {
    // The inbox stream and the session tally update in either order, so
    // check whenever either changes.
    ref.listen(inboxItemsProvider, (_, _) => _maybeAskForReview());
    ref.listen(processInboxControllerProvider, (_, _) => _maybeAskForReview());
    final inbox = ref.watch(inboxItemsProvider);
    final items = inbox.valueOrNull;
    final state = ref.watch(processInboxControllerProvider);
    final controller = ref.read(processInboxControllerProvider.notifier);
    final l10n = AppLocalizations.of(context);

    if (items == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.processTitle)),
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

    if (items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.processTitle)),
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

    final current = items.first;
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
      ),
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

  Widget _buildStep(ProcessInboxState state, Item current, {Widget? actions}) {
    final controller = ref.read(processInboxControllerProvider.notifier);
    switch (state.step) {
      case ProcessStep.actionable:
        final sections = ref.watch(referenceSectionsProvider).valueOrNull;
        return StepActionable(
          hasSections: sections?.isNotEmpty ?? false,
          onFileIn: () => _chooseReferenceSection(current),
          onYes: controller.advance,
          onReference: () => _decide(current, const ReferenceDecision()),
          onSomeday: () => _decide(current, const SomedayDecision()),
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
          capturedDue: capturedDue,
          onUseCapturedStart: captured == null
              ? null
              : () => controller.advanceToDetails(deferUntil: captured),
          onUseCapturedDue: capturedDue == null
              ? null
              : () => controller.advanceToDetails(
                  calendarDate: (date: capturedDue, fromCapture: true),
                  allDay: current.isAllDay,
                ),
          onCalendar: () async {
            final when = await _pickDateTime(current);
            if (when == null || !_stillChoosingDate(current)) return;
            final repeat = await _pickRecurrence();
            if (!_stillChoosingDate(current)) return;
            controller.advanceToDetails(
              calendarDate: (date: when, fromCapture: false),
              recurrence: repeat,
            );
          },
          onSetDefer: () async {
            final when = await _pickDate();
            if (when == null || !_stillChoosingDate(current)) return;
            final repeat = await _pickRecurrence();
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
        final projects =
            ref
                .watch(projectChoicesProvider(state.selectedProjectId))
                .valueOrNull ??
            const <Project>[];
        return StepDetail(
          contexts: ref.watch(contextsProvider).valueOrNull ?? const [],
          projects: projects,
          selectedContextId: state.selectedContextId,
          selectedProjectId: state.selectedProjectId,
          energy: state.energy,
          timeEstimate: state.timeEstimate,
          capturedTimeEstimate: current.timeEstimateMinutes,
          deferUntil: state.defer,
          recurrence: state.recurrence,
          deadlineField: calendar == null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DateTile(
                      label: l10n.dueByLabel,
                      icon: Icons.event_outlined,
                      value: state.dueAt,
                      onChange: (date) {
                        if (_stillChoosingDate(current, ProcessStep.detail) &&
                            !_busy) {
                          controller.setDeadline(date);
                        }
                      },
                    ),
                    if (state.deadlineBeforeStart)
                      Text(
                        l10n.deadlineBeforeStart,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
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
          appointmentField: AppointmentSwitch(
            key: const Key('process-appointment-switch'),
            value: state.appointment,
            onChanged: controller.setAppointment,
          ),
          calendarSummary: calendar == null
              ? null
              : (
                  date: l10n.planScheduledOnDate(
                    localizedDeferLabel(
                      calendar.date,
                      l10n,
                      now: ref.read(clockProvider).now(),
                      alwaysShowTime: !state.calendarAllDay,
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
                  final repeat = await _pickRecurrence();
                  if (!_stillChoosingDate(current, step)) return;
                  controller.advanceToDetails(
                    calendarDate: (date: when, fromCapture: false),
                    allDay: state.calendarAllDay,
                    recurrence: repeat,
                  );
                },
          onChangeDefer: calendar != null
              ? null
              : () async {
                  const step = ProcessStep.detail;
                  final when = await _pickDate();
                  if (when == null || !_stillChoosingDate(current, step)) {
                    return;
                  }
                  final repeat = await _pickRecurrence();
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
            );
            if (pick == null ||
                !mounted ||
                ref.read(inboxItemsProvider).valueOrNull?.firstOrNull?.id !=
                    current.id) {
              return;
            }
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

  // A new capture can jump to the head while a picker is open.
  bool _stillChoosingDate(Item item, [ProcessStep step = ProcessStep.defer]) =>
      mounted &&
      ref.read(processInboxControllerProvider).step == step &&
      ref.read(inboxItemsProvider).valueOrNull?.firstOrNull?.id == item.id;

  Future<String?> _askForText({required String title, required String hint}) =>
      showDialog<String>(
        context: context,
        builder: (_) => _AskTextDialog(title: title, hint: hint),
      );

  /// Date-only defer (GTD tickler). Returns local start-of-day so the item
  /// is visible in Next Actions for the whole target day; the "Ready:"
  /// reminder hour is decided separately at save time
  /// (see `deferReminderAt` / `deferSurfaceMinutesProvider`).
  Future<DateTime?> _pickDate() async {
    final now = ref.read(clockProvider).now();
    final date = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 5)),
      initialDate: now,
    );
    if (date == null) return null;
    return DateTime(date.year, date.month, date.day);
  }

  /// Quick cadence pick shown right after a date is set on the calendar /
  /// defer-until paths — the only triage branches that establish the date
  /// anchor recurrence requires. Returns null for a one-off (also the
  /// result of dismissing the sheet, the safe default); advanced tuning
  /// (interval, weekdays, end condition) stays in the item editor.
  Future<Recurrence?> _pickRecurrence() {
    return showAdaptiveSheet<Recurrence?>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final scheme = Theme.of(sheetContext).colorScheme;
        final l10n = AppLocalizations.of(sheetContext);
        ListTile option(String label, IconData icon, Recurrence? value) =>
            ListTile(
              leading: Icon(icon),
              title: Text(label),
              onTap: () => Navigator.pop(sheetContext, value),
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

  /// [initial] seeds both pickers when changing a date already chosen.
  Future<DateTime?> _pickDateTime(
    Item item, {
    ProcessStep step = ProcessStep.defer,
    DateTime? initial,
    bool dateOnly = false,
  }) async {
    final now = ref.read(clockProvider).now();
    final seed = initial != null && initial.isAfter(now) ? initial : null;
    final date = await showDatePicker(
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
      initialTime: TimeOfDay.fromDateTime(seed ?? nextFullHour(now)),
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
