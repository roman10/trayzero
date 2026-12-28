import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/process_inbox_decision.dart';
import '../../application/providers.dart';
import '../../application/settle_reminders.dart';
import '../../domain/calendar_slot.dart';
import '../../domain/entities/entities.dart';
import '../common/calendar_aware_date_picker.dart' show PickedDue;
import '../inbox/inbox_filter_controller.dart';
import '../settings/settings_controller.dart';

/// Steps in the GTD clarify flow, in navigation order.
enum ProcessStep { actionable, twoMin, delegate, singleStep, defer, detail }

/// A saved decision, and the reminder work it still owes. [reminders] is
/// already running and never fails.
typedef SavedDecision = ({ProcessingResult result, Future<void> reminders});

typedef ProcessCalendarDate = ({DateTime date, bool fromCapture});

/// The appointment door goes from the first question straight to details.
const _appointmentSteps = [ProcessStep.actionable, ProcessStep.detail];

final _stepsWithoutDelegation = [
  for (final step in ProcessStep.values)
    if (step != ProcessStep.delegate) step,
];

/// The item [ProcessInboxState.itemId] names, or the head of [items] when it
/// is not among them (the inbox is still loading).
Item clarifyingItem(List<Item> items, String? itemId) =>
    items.where((i) => i.id == itemId).firstOrNull ?? items.first;

/// The Reference filing for a section choice: [sectionId] is an existing
/// section ('' or null for Unfiled), [newName] a section to create. A typed
/// name that matches an existing section files into it, so the decision only
/// claims sections it really creates; Undo removes those.
ReferenceDecision referenceDecisionFor(
  Map<String, String> sections, {
  String? sectionId,
  String? newName,
}) {
  final (:id, :create) = _sectionChoice(sections, sectionId, newName);
  return ReferenceDecision(sectionId: id, newSection: create);
}

/// The Someday filing for a section choice (ADR 0025), as
/// [referenceDecisionFor] reads it for Reference.
SomedayDecision somedayDecisionFor(
  Map<String, String> sections, {
  String? sectionId,
  String? newName,
}) {
  final (:id, :create) = _sectionChoice(sections, sectionId, newName);
  return SomedayDecision(sectionId: id, newSection: create);
}

({String? id, String? create}) _sectionChoice(
  Map<String, String> sections,
  String? sectionId,
  String? newName,
) {
  final typedId = newName?.trim().toLowerCase();
  if (typedId != null && sections.containsKey(typedId)) {
    return (id: typedId, create: null);
  }
  return (id: sectionId == '' ? null : sectionId, create: newName);
}

@immutable
class ProcessInboxState {
  const ProcessInboxState({
    this.itemId,
    this.step = ProcessStep.actionable,
    this.skipDelegation = false,
    this.waitingOn,
    this.defer,
    this.deferDateOnly,
    this.dueAt,
    this.dueDateOnly = false,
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
    this.contextFromProject = false,
    this.contextClearedIn,
    this.doneNow = 0,
    this.filed = 0,
    this.trashed = 0,
  });

  /// The inbox item these choices belong to: the head of the inbox, or the
  /// queue row chosen in the desktop one-screen Clarify. Null while the inbox
  /// is empty or loading.
  final String? itemId;
  final ProcessStep step;
  final bool skipDelegation;
  final String? waitingOn;
  final DateTime? defer;

  /// Whether [defer] is a day without a time (see [Item.deferDateOnly]).
  final bool? deferDateOnly;
  final DateTime? dueAt;

  /// Whether [dueAt] is a day without a time.
  final bool dueDateOnly;
  final ProcessCalendarDate? calendarDate;

  /// The Calendar filing is an appointment (ADR 0016): chosen with
  /// Clarify's "Appointment or event to attend", which skips the questions
  /// between the first step and the details. Off by default.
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

  /// [selectedContextId] was filled in from the project's default context
  /// (ADR 0027), so choosing another project may replace it.
  final bool contextFromProject;

  /// The project whose context the user cleared: its default is not filled
  /// in again until another project is chosen.
  final String? contextClearedIn;
  final int doneNow;
  final int filed;
  final int trashed;

  List<ProcessStep> get _steps => appointment
      ? _appointmentSteps
      : skipDelegation
      ? _stepsWithoutDelegation
      : ProcessStep.values;
  int get stepCount => _steps.length;
  int get stepIndex => _steps.indexOf(step);
  bool get canGoBack => stepIndex > 0;

  /// Whether a next action has a date its repeat can advance: recurrence
  /// moves both the defer date and the deadline forward, so either will do.
  bool get hasRepeatAnchor => defer != null || dueAt != null;

  bool get deadlineBeforeStart =>
      calendarDate == null &&
      dueAt != null &&
      defer != null &&
      // A due day without a time lasts until its end.
      dueAt!.isBefore(dueDateOnly ? startOfDay(defer!) : defer!);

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
            deferDateOnly: deferDateOnly,
            dueAt: dueAt,
            dueDateOnly: dueDateOnly,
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
    bool? deferDateOnly,
    bool clearDefer = false,
    DateTime? dueAt,
    bool? dueDateOnly,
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
    bool? contextFromProject,
    String? contextClearedIn,
    bool clearContextClearedIn = false,
    String? selectedAreaId,
    bool clearSelectedArea = false,
    int? doneNow,
    int? filed,
    int? trashed,
  }) =>
      ProcessInboxState(
        itemId: itemId,
        step: step ?? this.step,
        skipDelegation: skipDelegation ?? this.skipDelegation,
        waitingOn:
            clearWaitingOn ? null : (waitingOn ?? this.waitingOn),
        defer: clearDefer ? null : (defer ?? this.defer),
        // Says how the date given with it is meant, so it never outlives it.
        deferDateOnly: clearDefer || defer != null
            ? deferDateOnly
            : this.deferDateOnly,
        dueAt: clearDueAt ? null : (dueAt ?? this.dueAt),
        dueDateOnly: dueDateOnly ?? this.dueDateOnly,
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
        contextFromProject: contextFromProject ?? this.contextFromProject,
        contextClearedIn: clearContextClearedIn
            ? null
            : (contextClearedIn ?? this.contextClearedIn),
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

  /// The item the desktop one-screen Clarify chose from the queue ([choose]).
  /// The flow then keeps to it while the inbox changes around it, so a new
  /// capture no longer takes over, and moves on to its neighbour in the queue
  /// once it leaves the inbox. Null follows the head of the inbox, as the
  /// step-by-step flow does on phones and tablets.
  String? _chosenId;

  /// The inbox as last seen, to find a chosen item's neighbour once it has
  /// left the inbox.
  List<Item> _queue = const [];

  /// Whether the queue is what the Inbox page shows, under its "Added by"
  /// filter, rather than the whole Inbox ([followInboxPage]).
  bool _followsPage = false;

  /// The items to clarify, in order: the whole Inbox, or what the Inbox page
  /// shows of it. Null while the Inbox loads.
  List<Item>? get queue {
    final inbox = ref.read(inboxItemsProvider).valueOrNull;
    if (inbox == null || !_followsPage) return inbox;
    return visibleInboxItems(inbox, ref.read(inboxAddedByFilterProvider));
  }

  /// Clarifies what the Inbox page shows ([on]), or the whole Inbox, as
  /// `/process` does. Whichever of the two is in front says which.
  void followInboxPage(bool on) {
    if (_followsPage == on) return;
    _followsPage = on;
    _queueChanged();
  }

  /// Moves on when the item being clarified is no longer in the queue.
  void _queueChanged() {
    final list = queue;
    final item = _itemToClarify(list);
    if (list != null) _queue = list;
    if (item?.id == _clarifyingId) return;
    _clarifyingId = item?.id;
    state = _fresh(item, state);
  }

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
    // An item that arrived with a project before the projects were loaded
    // gets its default context now.
    ref.listen(projectsProvider, (previous, next) {
      if (previous?.hasValue != true && next.hasValue) {
        state = _withProjectContext(state);
      }
    });
    ref.listen(inboxItemsProvider, (_, _) => _queueChanged());
    ref.listen(inboxAddedByFilterProvider, (_, _) {
      if (_followsPage) _queueChanged();
    });
    final list = queue;
    final head = _itemToClarify(list);
    _queue = list ?? const [];
    _clarifyingId = head?.id;
    return _fresh(head, ProcessInboxState(skipDelegation: ref.read(skipDelegationProvider)));
  }

  /// The item to clarify in [list]: the head, or the chosen item. Once the
  /// chosen item has left the inbox this moves the choice to the next item
  /// after it in the queue, or else the one before it.
  Item? _itemToClarify(List<Item>? list) {
    if (list == null || list.isEmpty) return null;
    final chosen = _chosenId;
    if (chosen == null) return list.first;
    Item? find(String? id) => list.where((i) => i.id == id).firstOrNull;
    if (find(chosen) case final item?) return item;
    final at = _queue.indexWhere((i) => i.id == chosen);
    if (at < 0) {
      // Not in the inbox yet: Undo is putting it back. Stay put meanwhile.
      return find(_clarifyingId) ?? list.first;
    }
    final neighbours = [
      ..._queue.skip(at + 1),
      ..._queue.take(at).toList().reversed,
    ];
    final next =
        neighbours.map((i) => find(i.id)).nonNulls.firstOrNull ?? list.first;
    _chosenId = next.id;
    return next;
  }

  /// A restarted flow for [head], keeping the session tally. Any captured
  /// metadata is preselected and can be changed or cleared in Add details.
  ProcessInboxState _fresh(Item? head, ProcessInboxState session) =>
      _withProjectContext(ProcessInboxState(
        itemId: head?.id,
        skipDelegation: session.skipDelegation,
        dueAt: head?.dueAt,
        dueDateOnly: head?.dueIsDate ?? false,
        selectedContextId: head?.contextId,
        priority: head?.priority,
        energy: head?.energy,
        timeEstimate: head?.timeEstimateMinutes,
        selectedProjectId: head?.projectId,
        selectedAreaId: head?.areaId,
        doneNow: session.doneNow,
        filed: session.filed,
        trashed: session.trashed,
      ));

  /// [draft] with its project's default context filled in (or the previous
  /// project's taken out), unless the user chose a context or cleared this
  /// project's.
  ProcessInboxState _withProjectContext(ProcessInboxState draft) {
    if (draft.selectedContextId != null && !draft.contextFromProject) {
      return draft;
    }
    final projectId = draft.selectedProjectId;
    final contextId = projectId == null || projectId == draft.contextClearedIn
        ? null
        : ref
              .read(projectsProvider)
              .valueOrNull
              ?.where((p) => p.id == projectId)
              .firstOrNull
              ?.defaultContextId;
    return draft.copyWith(
      selectedContextId: contextId,
      clearSelectedContext: contextId == null,
      contextFromProject: contextId != null,
    );
  }

  /// Clarifies [item] from the queue instead of the head of the inbox, from
  /// fresh choices, and keeps to it from now on (see [_chosenId]). Choosing
  /// the item already being clarified keeps its choices.
  void choose(Item item) {
    _chosenId = item.id;
    if (state.itemId == item.id) return;
    _clarifyingId = item.id;
    state = _fresh(item, state);
  }

  void advance() {
    final next = (state.stepIndex + 1).clamp(0, state.stepCount - 1);
    state = state.copyWith(step: state._steps[next]);
  }

  void back() {
    if (state.appointment) {
      // Back from an appointment's details is the first question again,
      // with its date dropped: any answer there starts afresh.
      state = state.copyWith(
        step: ProcessStep.actionable,
        appointment: false,
        clearCalendarDate: true,
        calendarAllDay: false,
        clearRecurrence: true,
        replaceRecurrence: false,
      );
      return;
    }
    final prev = (state.stepIndex - 1).clamp(0, state.stepCount - 1);
    state = state.copyWith(step: state._steps[prev]);
  }

  void setWaitingOn(String? v) =>
      state = state.copyWith(waitingOn: v, clearWaitingOn: v == null);
  void advanceToDetails({
    DateTime? deferUntil,
    bool? deferDateOnly,
    ProcessCalendarDate? calendarDate,
    bool allDay = false,
    Recurrence? recurrence,
    bool replaceRecurrence = false,
    bool appointment = false,
  }) {
    state = state.copyWith(
      step: ProcessStep.detail,
      appointment: calendarDate != null && appointment,
      calendarAllDay: calendarDate != null && allDay,
      defer: deferUntil,
      deferDateOnly: deferDateOnly,
      clearDefer: deferUntil == null,
      calendarDate: calendarDate,
      clearCalendarDate: calendarDate == null,
      recurrence: recurrence,
      clearRecurrence: recurrence == null,
      replaceRecurrence: replaceRecurrence,
    );
  }

  /// Switches a Calendar filing between appointment and day-specific
  /// action, keeping its date (desktop one-screen Clarify).
  void setAppointment(bool value) {
    if (state.calendarDate == null) return;
    state = state.copyWith(appointment: value);
  }

  /// The Repeat row of a next action's details: a quick cadence, or null for
  /// none. It replaces any repeat the item arrived with.
  void setRecurrence(Recurrence? value) => state = state.copyWith(
        recurrence: value,
        clearRecurrence: value == null,
        replaceRecurrence: true,
      );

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

  /// Sets a next action's deadline. Clearing the last date also drops the
  /// repeat chosen for it: with nothing to advance it could not repeat.
  void setDeadline(PickedDue? due) {
    final noDate = due == null && state.defer == null;
    state = state.copyWith(
      dueAt: due?.at,
      dueDateOnly: due?.dateOnly,
      clearDueAt: due == null,
      clearRecurrence: noDate,
    );
  }

  void setSelectedContext(String? v) => state = state.copyWith(
        selectedContextId: v,
        clearSelectedContext: v == null,
        contextFromProject: false,
        contextClearedIn: v == null ? state.selectedProjectId : null,
      );
  void setSelectedArea(String? id) =>
      state = state.copyWith(selectedAreaId: id, clearSelectedArea: id == null);
  void setPriority(ActionPriority? v) =>
      state = state.copyWith(priority: v, clearPriority: v == null);
  void setEnergy(Energy? v) =>
      state = state.copyWith(energy: v, clearEnergy: v == null);
  void setTimeEstimate(int? v) =>
      state = state.copyWith(timeEstimate: v, clearTimeEstimate: v == null);
  void setSelectedProject(String? v) {
    if (v == state.selectedProjectId) return;
    state = _withProjectContext(
      state.copyWith(
        selectedProjectId: v,
        clearSelectedProject: v == null,
        clearContextClearedIn: v != null && v != state.contextClearedIn,
      ),
    );
  }

  /// Persists the decision, then bumps the session tally. The step pointer
  /// resets itself once [inboxItemsProvider] drops [current] and the build
  /// listener sees a new head item — so a thrown decision leaves the item,
  /// step, and tally untouched for a clean retry.
  ///
  /// Completes once the decision is saved; its reminders follow.
  Future<SavedDecision> decide(
    Item current,
    ProcessingDecision decision,
  ) async {
    final decisions = ref.read(processInboxDecisionProvider);
    final result = await decisions.write(current, decision);
    final reminders = settleReminders(
      () => decisions.reconcileReminders(current, result),
    );
    state = switch (decision) {
      TrashDecision() => state.copyWith(trashed: state.trashed + 1),
      DoItNowDecision() => state.copyWith(doneNow: state.doneNow + 1),
      _ => state.copyWith(filed: state.filed + 1),
    };
    return (result: result, reminders: reminders);
  }

  /// Reverses [decide]: [original] returns to the inbox (the build listener
  /// then restarts the flow on it when it becomes the head again, or once it
  /// is back when items are chosen from the queue) and the session tally
  /// drops the decision.
  ///
  /// [reminders] is the decision's own reminder work, from [decide]. The item
  /// is back without waiting for it, but its reminders are set again after it.
  Future<void> undoDecision(
    Item original,
    ProcessingDecision decision, {
    String? spawnedRecurrenceId,
    Future<void>? reminders,
  }) async {
    final undo = ref.read(undoProcessDecisionProvider);
    Future<void> rearm() => settleReminders(() async {
      await reminders;
      await undo.reconcileReminders(
        original,
        spawnedRecurrenceId: spawnedRecurrenceId,
      );
    });

    final choosing = _chosenId != null;
    if (choosing) _chosenId = original.id;
    try {
      await undo.write(
        original,
        decision,
        spawnedRecurrenceId: spawnedRecurrenceId,
      );
    } catch (_) {
      // Keep to the item on screen; the restored one is not coming.
      if (choosing) _chosenId = _clarifyingId;
      // Part of the undo may have been saved.
      await rearm();
      rethrow;
    }
    int dec(int n) => n > 0 ? n - 1 : 0;
    state = switch (decision) {
      TrashDecision() => state.copyWith(trashed: dec(state.trashed)),
      DoItNowDecision() => state.copyWith(doneNow: dec(state.doneNow)),
      _ => state.copyWith(filed: dec(state.filed)),
    };
    await rearm();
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
    final list = queue;
    if (_chosenId != null) {
      // Keeping to a chosen item: move on to the first other one now, the
      // item the head-following flow arrives at.
      final next = list?.where((i) => i.id != current.id).firstOrNull ?? current;
      _chosenId = next.id;
      _clarifyingId = next.id;
      state = _fresh(next, state);
      return;
    }
    // Seed from whatever is at the head now: the skipped item when it is the
    // only one, else the next item (the listener reseeds if the stream has
    // not caught up yet).
    state = _fresh(list?.firstOrNull, state);
  }
}

final processInboxControllerProvider =
    NotifierProvider<ProcessInboxController, ProcessInboxState>(
  ProcessInboxController.new,
);
