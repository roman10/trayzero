import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/process_inbox_decision.dart';
import '../../application/providers.dart';
import '../../domain/entities/entities.dart';
import '../settings/settings_controller.dart';

/// Steps in the GTD clarify flow, in navigation order.
enum ProcessStep { actionable, twoMin, delegate, singleStep, defer, detail }

typedef ProcessCalendarDate = ({DateTime date, bool fromCapture});

final _stepsWithoutDelegation = [
  for (final step in ProcessStep.values)
    if (step != ProcessStep.delegate) step,
];

@immutable
class ProcessInboxState {
  const ProcessInboxState({
    this.step = ProcessStep.actionable,
    this.skipDelegation = false,
    this.waitingOn,
    this.defer,
    this.dueAt,
    this.calendarDate,
    this.appointment = false,
    this.calendarAllDay = false,
    this.recurrence,
    this.replaceRecurrence = false,
    this.selectedContextId,
    this.priority,
    this.energy,
    this.timeEstimate,
    this.selectedAreaId,
    this.selectedProjectId,
    this.doneNow = 0,
    this.filed = 0,
    this.trashed = 0,
  });

  final ProcessStep step;
  final bool skipDelegation;
  final String? waitingOn;
  final DateTime? defer;
  final DateTime? dueAt;
  final ProcessCalendarDate? calendarDate;

  /// "Just show up" for a Calendar filing (ADR 0016). Off by default.
  final bool appointment;

  /// "All day" for a Calendar filing (ADR 0019): [calendarDate] is then
  /// local midnight.
  final bool calendarAllDay;

  /// Quick-pick cadence for a manually chosen due or defer date.
  final Recurrence? recurrence;
  final bool replaceRecurrence;
  final String? selectedContextId;
  final ActionPriority? priority;
  final Energy? energy;
  final int? timeEstimate;
  final String? selectedAreaId;
  final String? selectedProjectId;
  final int doneNow;
  final int filed;
  final int trashed;

  List<ProcessStep> get _steps =>
      skipDelegation ? _stepsWithoutDelegation : ProcessStep.values;
  int get stepCount => _steps.length;
  int get stepIndex => _steps.indexOf(step);
  bool get canGoBack => stepIndex > 0;

  bool get deadlineBeforeStart =>
      calendarDate == null &&
      dueAt != null &&
      defer != null &&
      dueAt!.isBefore(defer!);

  ProcessingDecision detailDecision() {
    final details = InboxActionDetails(
      contextId: selectedContextId,
      priority: priority,
      energy: energy,
      timeEstimateMinutes: timeEstimate,
      projectId: selectedProjectId,
      areaId: selectedAreaId,
      clearArea: selectedAreaId == null,
    );
    final calendar = calendarDate;
    return calendar == null
        ? ToNextActionDecision(
            details: details,
            deferUntil: defer,
            dueAt: dueAt,
            clearDueAt: dueAt == null,
            recurrence: recurrence,
            replaceRecurrence: replaceRecurrence,
          )
        : ToCalendarDecision(
            details: details,
            // A captured date may have had its time of day changed by the
            // All day switch; it is still the captured schedule.
            dueAt: calendar.date,
            keepsCapturedSchedule: calendar.fromCapture,
            recurrence: recurrence,
            isAppointment: appointment,
            isAllDay: calendarAllDay,
          );
  }

  ProcessInboxState copyWith({
    ProcessStep? step,
    bool? skipDelegation,
    String? waitingOn,
    bool clearWaitingOn = false,
    DateTime? defer,
    bool clearDefer = false,
    DateTime? dueAt,
    bool clearDueAt = false,
    ProcessCalendarDate? calendarDate,
    bool clearCalendarDate = false,
    bool? appointment,
    bool? calendarAllDay,
    Recurrence? recurrence,
    bool clearRecurrence = false,
    bool? replaceRecurrence,
    String? selectedContextId,
    bool clearSelectedContext = false,
    Energy? energy,
    bool clearEnergy = false,
    ActionPriority? priority,
    bool clearPriority = false,
    int? timeEstimate,
    bool clearTimeEstimate = false,
    String? selectedProjectId,
    bool clearSelectedProject = false,
    String? selectedAreaId,
    bool clearSelectedArea = false,
    int? doneNow,
    int? filed,
    int? trashed,
  }) =>
      ProcessInboxState(
        step: step ?? this.step,
        skipDelegation: skipDelegation ?? this.skipDelegation,
        waitingOn:
            clearWaitingOn ? null : (waitingOn ?? this.waitingOn),
        defer: clearDefer ? null : (defer ?? this.defer),
        dueAt: clearDueAt ? null : (dueAt ?? this.dueAt),
        calendarDate:
            clearCalendarDate ? null : (calendarDate ?? this.calendarDate),
        appointment: appointment ?? this.appointment,
        calendarAllDay: calendarAllDay ?? this.calendarAllDay,
        recurrence:
            clearRecurrence ? null : (recurrence ?? this.recurrence),
        replaceRecurrence: replaceRecurrence ?? this.replaceRecurrence,
        selectedContextId: clearSelectedContext
            ? null
            : (selectedContextId ?? this.selectedContextId),
        priority: clearPriority ? null : (priority ?? this.priority),
        energy: clearEnergy ? null : (energy ?? this.energy),
        timeEstimate:
            clearTimeEstimate ? null : (timeEstimate ?? this.timeEstimate),
        selectedAreaId: clearSelectedArea ? null : (selectedAreaId ?? this.selectedAreaId),
        selectedProjectId: clearSelectedProject
            ? null
            : (selectedProjectId ?? this.selectedProjectId),
        doneNow: doneNow ?? this.doneNow,
        filed: filed ?? this.filed,
        trashed: trashed ?? this.trashed,
      );
}

/// Holds the wizard state and dispatches the chosen [ProcessingDecision]
/// through the application layer. The widget tree is purely declarative
/// against this controller.
class ProcessInboxController extends Notifier<ProcessInboxState> {
  /// Id of the inbox item the wizard is currently clarifying. The clarify
  /// flow is per-item: when the head of the inbox changes (a decision filed
  /// the item, a skip deferred it, or a fresh capture jumped the queue), the
  /// step pointer and draft fields must restart from step 1. Driving that
  /// reset off the stream — rather than each decision call site — keeps the
  /// item list and the step pointer from ever disagreeing about which item
  /// is on screen, and means no future code path can forget to reset.
  String? _clarifyingId;

  @override
  ProcessInboxState build() {
    ref.listen(skipDelegationProvider, (_, skip) {
      state = state.copyWith(
        skipDelegation: skip,
        step: skip && state.step == ProcessStep.delegate
            ? ProcessStep.singleStep
            : state.step,
      );
    });
    ref.listen(inboxItemsProvider, (_, next) {
      final list = next.valueOrNull;
      final headId =
          (list != null && list.isNotEmpty) ? list.first.id : null;
      if (headId == _clarifyingId) return;
      _clarifyingId = headId;
      state = _fresh(list?.firstOrNull, state);
    });
    final head = ref.read(inboxItemsProvider).valueOrNull?.firstOrNull;
    _clarifyingId = head?.id;
    return _fresh(head, ProcessInboxState(skipDelegation: ref.read(skipDelegationProvider)));
  }

  /// A restarted flow for [head], keeping the session tally. Any captured
  /// metadata is preselected and can be changed or cleared in Add details.
  ProcessInboxState _fresh(Item? head, ProcessInboxState session) =>
      ProcessInboxState(
        skipDelegation: session.skipDelegation,
        dueAt: head?.dueAt,
        selectedContextId: head?.contextId,
        priority: head?.priority,
        energy: head?.energy,
        timeEstimate: head?.timeEstimateMinutes,
        selectedProjectId: head?.projectId,
        selectedAreaId: head?.areaId,
        doneNow: session.doneNow,
        filed: session.filed,
        trashed: session.trashed,
      );

  void advance() {
    final next = (state.stepIndex + 1).clamp(0, state.stepCount - 1);
    state = state.copyWith(step: state._steps[next]);
  }

  void back() {
    final prev = (state.stepIndex - 1).clamp(0, state.stepCount - 1);
    state = state.copyWith(step: state._steps[prev]);
  }

  void setWaitingOn(String? v) =>
      state = state.copyWith(waitingOn: v, clearWaitingOn: v == null);
  void advanceToDetails({
    DateTime? deferUntil,
    ProcessCalendarDate? calendarDate,
    bool allDay = false,
    Recurrence? recurrence,
    bool replaceRecurrence = false,
  }) {
    state = state.copyWith(
      step: ProcessStep.detail,
      calendarAllDay: calendarDate != null && allDay,
      defer: deferUntil,
      clearDefer: deferUntil == null,
      calendarDate: calendarDate,
      clearCalendarDate: calendarDate == null,
      recurrence: recurrence,
      clearRecurrence: recurrence == null,
      replaceRecurrence: replaceRecurrence,
    );
  }

  void setAppointment(bool value) =>
      state = state.copyWith(appointment: value);

  /// Turns All day on or off for the Calendar filing, moving it to [date] on
  /// the same day: local midnight for All day, a chosen time otherwise
  /// (ADR 0019). A captured date stays the captured schedule, so its
  /// recurrence is kept.
  void setCalendarAllDay(bool allDay, DateTime date) {
    final calendar = state.calendarDate;
    if (calendar == null) return;
    state = state.copyWith(
      calendarDate: (date: date, fromCapture: calendar.fromCapture),
      calendarAllDay: allDay,
    );
  }

  void setDeadline(DateTime? date) =>
      state = state.copyWith(dueAt: date, clearDueAt: date == null);

  void setSelectedContext(String? v) => state = state.copyWith(
        selectedContextId: v,
        clearSelectedContext: v == null,
      );
  void setSelectedArea(String? id) =>
      state = state.copyWith(selectedAreaId: id, clearSelectedArea: id == null);
  void setPriority(ActionPriority? v) =>
      state = state.copyWith(priority: v, clearPriority: v == null);
  void setEnergy(Energy? v) =>
      state = state.copyWith(energy: v, clearEnergy: v == null);
  void setTimeEstimate(int? v) =>
      state = state.copyWith(timeEstimate: v, clearTimeEstimate: v == null);
  void setSelectedProject(String? v) => state = state.copyWith(
        selectedProjectId: v,
        clearSelectedProject: v == null,
      );

  /// Persists the decision, then bumps the session tally. The step pointer
  /// resets itself once [inboxItemsProvider] drops [current] and the build
  /// listener sees a new head item — so a thrown decision leaves the item,
  /// step, and tally untouched for a clean retry.
  ///
  Future<ProcessingResult> decide(
    Item current,
    ProcessingDecision decision,
  ) async {
    final result =
        await ref.read(processInboxDecisionProvider).call(current, decision);
    state = switch (decision) {
      TrashDecision() => state.copyWith(trashed: state.trashed + 1),
      DoItNowDecision() => state.copyWith(doneNow: state.doneNow + 1),
      _ => state.copyWith(filed: state.filed + 1),
    };
    return result;
  }

  /// Reverses [decide]: [original] returns to the inbox (the build listener
  /// then restarts the flow on it when it becomes the head again) and the
  /// session tally drops the decision.
  Future<void> undoDecision(
    Item original,
    ProcessingDecision decision, {
    String? spawnedRecurrenceId,
  }) async {
    await ref.read(undoProcessDecisionProvider).call(
          original,
          decision,
          spawnedRecurrenceId: spawnedRecurrenceId,
        );
    int dec(int n) => n > 0 ? n - 1 : 0;
    state = switch (decision) {
      TrashDecision() => state.copyWith(trashed: dec(state.trashed)),
      DoItNowDecision() => state.copyWith(doneNow: dec(state.doneNow)),
      _ => state.copyWith(filed: dec(state.filed)),
    };
  }

  /// Rewords [current] in place. It stays the head of the inbox, so the build
  /// listener keeps the step and the draft choices made so far.
  Future<void> reword(
    Item current, {
    required String title,
    required String? notes,
  }) async {
    await ref.read(saveItemProvider).call(
          current.copyWith(
            title: title,
            notes: notes,
            clearNotes: notes == null,
          ),
        );
  }

  /// Re-queues [current] to the back of the inbox. Unlike [decide], skip
  /// leaves the item *in* the inbox, so when it is the only item the head
  /// never changes and the build listener never fires — skip therefore
  /// restarts the flow explicitly, both to give visible feedback and to
  /// honour its intent: "abandon my progress on this one for now."
  Future<void> skip(Item current) async {
    await ref.read(skipInboxItemProvider).call(current);
    // Seed from whatever is at the head now: the skipped item when it is the
    // only one, else the next item (the listener reseeds if the stream has
    // not caught up yet).
    state = _fresh(ref.read(inboxItemsProvider).valueOrNull?.firstOrNull, state);
  }
}

final processInboxControllerProvider =
    NotifierProvider<ProcessInboxController, ProcessInboxState>(
  ProcessInboxController.new,
);
