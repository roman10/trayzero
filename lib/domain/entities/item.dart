import '../calendar_date.dart';
import '../recurrence/recurrence_rule.dart';
import 'enums.dart';

/// The universal capture entity. Everything the user records starts life
/// as an [Item] in the inbox and is moved to a canonical list during Clarify.
class Item {
  const Item({
    required this.id,
    required this.title,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.notes,
    this.projectId,
    this.sectionId,
    this.areaId,
    this.contextId,
    this.dueAt,
    this.dueDateOnly,
    this.deferUntil,
    this.deferDateOnly,
    this.waitingOn,
    this.priority,
    this.energy,
    this.timeEstimateMinutes,
    this.isTwoMin = false,
    this.isAppointment = false,
    this.isAllDay = false,
    this.completedAt,
    this.previousStatus,
    this.sortOrder = 0,
    this.projectSortOrder = 0,
    this.recurrence,
    this.recurrenceInterval = 1,
    this.recurrenceUntil,
    this.recurrenceCount,
    this.recurrenceDoneCount = 0,
    this.recurrenceByWeekdays = const [],
    this.recurrenceMonthlyWeek,
    this.recurrenceMonthlyWeekday,
    this.recurrenceMonthDay,
    this.calendarEventId,
    this.focusedAt,
    this.focusRank,
    this.addedBy,
  });

  final String id;
  final String title;
  final String? notes;
  final ItemStatus status;
  final String? projectId;

  /// The [Section] of [projectId] this Item is grouped under, or null for
  /// none. Always null without a project (see `enforceItemInvariants`).
  final String? sectionId;

  /// A direct Area assignment. Null lets the task follow its Project’s Area.
  final String? areaId;
  final String? contextId;

  /// The due date, as a local [DateTime]. A date-only one (see [dueIsDate])
  /// is the local midnight of its day, whatever the time zone: the day is
  /// what is stored (ADR 0032).
  final DateTime? dueAt;

  /// Whether [dueAt] is a date without a time, as stored; null for a value
  /// the app has just made, which is date-only when it is local midnight.
  /// Read [dueIsDate] instead.
  final bool? dueDateOnly;

  /// The start ("defer until") date; date-only like [dueAt] (see
  /// [deferIsDate]).
  final DateTime? deferUntil;

  /// Whether [deferUntil] is a date without a time, as stored; null to read
  /// it from the value. Read [deferIsDate] instead.
  final bool? deferDateOnly;

  /// Whether [dueAt] is a calendar date (the same day in every time zone)
  /// rather than a moment (ADR 0032). An all-day Calendar item is. Otherwise
  /// the stored answer decides, so a timed value read in a zone where it
  /// falls on midnight stays timed. A value the app makes is a date when it
  /// is local midnight, as a date picker gives it, but not on Calendar, where
  /// a timed item at 12:00 AM stays timed (ADR 0019).
  bool get dueIsDate {
    final due = dueAt;
    if (due == null) return false;
    final onCalendar = isFromCalendar(status, previousStatus);
    // The All day flag is dormant on other lists: an action there can carry
    // it and still be due at a time.
    if (onCalendar && isAllDay) return true;
    return dueDateOnly ?? (!onCalendar && isLocalMidnight(due));
  }

  /// Whether an Item is a Calendar item, or was one until it was completed
  /// or trashed, so its All day flag still says what its date is.
  static bool isFromCalendar(ItemStatus status, ItemStatus? previousStatus) =>
      status == ItemStatus.calendar ||
      ((status == ItemStatus.done || status == ItemStatus.trashed) &&
          previousStatus == ItemStatus.calendar);

  /// Whether [deferUntil] is a calendar date rather than a moment
  /// (ADR 0032): the stored answer, or local midnight for a value the app
  /// makes.
  bool get deferIsDate {
    final start = deferUntil;
    if (start == null) return false;
    return deferDateOnly ?? isLocalMidnight(start);
  }
  final String? waitingOn;
  final ActionPriority? priority;
  final Energy? energy;
  final int? timeEstimateMinutes;
  final bool isTwoMin;

  /// A Calendar item that needs nothing but attendance (ADR 0016). It
  /// completes itself once it has ended instead of becoming overdue, and its
  /// published event stays in the device calendar. Only acts while the Item
  /// is on Calendar; other lists ignore it.
  final bool isAppointment;

  /// A Calendar item for a day rather than a time (ADR 0019). Its [dueAt] is
  /// local midnight; it reminds in the morning, lasts the whole day and is
  /// published as an all-day event. Only acts while the Item is on Calendar.
  final bool isAllDay;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;

  /// The status this item held immediately before being completed. Set by
  /// `markCompleted`, cleared by `reopen`. Used to restore the item to the
  /// list it came from when a completion is undone.
  final ItemStatus? previousStatus;
  final int sortOrder;

  /// Manual order of this action *within its project*, isolated from
  /// [sortOrder] (the Do/Engage screen's key). Default `0` for every row;
  /// `watchForProject` orders by `projectSortOrder ASC, createdAt ASC`, so an
  /// all-zero project keeps its original creation order until the user drags
  /// to reorder. Meaningless for items with no [projectId].
  final int projectSortOrder;
  final Recurrence? recurrence;
  final int recurrenceInterval;

  /// End condition for the recurrence. At most one is meaningful at a time:
  /// [recurrenceUntil] stops the series once the next occurrence would fall
  /// after this date; [recurrenceCount] caps the total number of
  /// occurrences. Both null means the series repeats indefinitely.
  /// Invariant: both are null whenever [recurrence] is null.
  final DateTime? recurrenceUntil;
  final int? recurrenceCount;

  /// Number of occurrences completed *before* this instance, so this
  /// instance is occurrence number `recurrenceDoneCount + 1`. Advanced by
  /// one on each rollover; used to enforce [recurrenceCount].
  final int recurrenceDoneCount;

  /// Weekly pattern qualifier: weekdays the task repeats on
  /// (`DateTime.monday`(1)..`DateTime.sunday`(7)). Empty = the anchor's own
  /// weekday. Only meaningful when [recurrence] is weekly.
  final List<int> recurrenceByWeekdays;

  /// Monthly pattern qualifier: which week (1..5, or -1 = "last") and which
  /// weekday, e.g. "2nd Tuesday" / "last Friday". Both null = day-of-month.
  /// Only meaningful when [recurrence] is monthly.
  final int? recurrenceMonthlyWeek;
  final int? recurrenceMonthlyWeekday;

  /// The day (29..31) a monthly or yearly series returns to after a short
  /// month shortened it, e.g. 31 for an occurrence on 28 February of a
  /// series on the 31st ([RecurrenceRule.monthDay]). Null for a series on
  /// the date's own day. Set by the recurrence policy, not by editing.
  final int? recurrenceMonthDay;

  /// The structured pattern for this item, or null when non-recurring. The
  /// single source of recurrence date math (see [RecurrenceRule]).
  RecurrenceRule? get recurrenceRule => recurrence == null
      ? null
      : RecurrenceRule(
          frequency: recurrence!,
          interval: recurrenceInterval,
          byWeekdays: recurrenceByWeekdays.toSet(),
          monthlyWeek: recurrenceMonthlyWeek,
          monthlyWeekday: recurrenceMonthlyWeekday,
          monthDay: recurrenceMonthDay,
        );

  /// Platform event id of the calendar event this item is mirrored to.
  /// Set by calendar sync's mirror-out; null when the item is not mirrored.
  final String? calendarEventId;

  /// When the user committed this Item to Today. In Today while it falls on
  /// the current local day; an earlier day means carried over (see
  /// `domain/today_focus.dart`). Null = not focused.
  final DateTime? focusedAt;

  /// The user's manual place in Today (ADR 0021), lowest first. Only means
  /// something while [focusedAt] is set; Items without one follow the ranked
  /// ones in the order they were starred.
  final int? focusRank;

  /// The AI assistant that captured this Item, by client name ("Claude
  /// Code"), or null when the person added it (ADR 0023 §7). Shown while the
  /// Item is in the Inbox; kept after Clarify as a record of where it came
  /// from.
  final String? addedBy;

  Item copyWith({
    String? title,
    String? notes,
    bool clearNotes = false,
    ItemStatus? status,
    String? projectId,
    bool clearProject = false,
    String? sectionId,
    bool clearSection = false,
    String? areaId,
    bool clearArea = false,
    String? contextId,
    bool clearContext = false,
    DateTime? dueAt,
    bool? dueDateOnly,
    bool clearDueAt = false,
    DateTime? deferUntil,
    bool? deferDateOnly,
    bool clearDeferUntil = false,
    String? waitingOn,
    bool clearWaitingOn = false,
    Energy? energy,
    bool clearEnergy = false,
    ActionPriority? priority,
    bool clearPriority = false,
    int? timeEstimateMinutes,
    bool clearTimeEstimate = false,
    bool? isTwoMin,
    bool? isAppointment,
    bool? isAllDay,
    DateTime? updatedAt,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    ItemStatus? previousStatus,
    bool clearPreviousStatus = false,
    int? sortOrder,
    int? projectSortOrder,
    Recurrence? recurrence,
    bool clearRecurrence = false,
    int? recurrenceInterval,
    DateTime? recurrenceUntil,
    bool clearRecurrenceUntil = false,
    int? recurrenceCount,
    bool clearRecurrenceCount = false,
    int? recurrenceDoneCount,
    List<int>? recurrenceByWeekdays,
    int? recurrenceMonthlyWeek,
    int? recurrenceMonthlyWeekday,
    bool clearRecurrenceMonthlyNth = false,
    int? recurrenceMonthDay,
    bool clearRecurrenceMonthDay = false,
    String? calendarEventId,
    bool clearCalendarEventId = false,
    DateTime? focusedAt,
    bool clearFocusedAt = false,
    int? focusRank,
    bool clearFocusRank = false,
    String? addedBy,
  }) {
    return Item(
      id: id,
      title: title ?? this.title,
      notes: clearNotes ? null : (notes ?? this.notes),
      status: status ?? this.status,
      projectId: clearProject ? null : (projectId ?? this.projectId),
      sectionId: clearSection ? null : (sectionId ?? this.sectionId),
      areaId: clearArea ? null : (areaId ?? this.areaId),
      contextId: clearContext ? null : (contextId ?? this.contextId),
      dueAt: clearDueAt ? null : (dueAt ?? this.dueAt),
      // A new value is judged afresh unless the caller says what it is.
      dueDateOnly: dueAt != null || clearDueAt
          ? dueDateOnly
          : (dueDateOnly ?? this.dueDateOnly),
      deferUntil: clearDeferUntil ? null : (deferUntil ?? this.deferUntil),
      deferDateOnly: deferUntil != null || clearDeferUntil
          ? deferDateOnly
          : (deferDateOnly ?? this.deferDateOnly),
      waitingOn: clearWaitingOn ? null : (waitingOn ?? this.waitingOn),
      priority: clearPriority ? null : (priority ?? this.priority),
      energy: clearEnergy ? null : (energy ?? this.energy),
      timeEstimateMinutes: clearTimeEstimate
          ? null
          : (timeEstimateMinutes ?? this.timeEstimateMinutes),
      isTwoMin: isTwoMin ?? this.isTwoMin,
      isAppointment: isAppointment ?? this.isAppointment,
      isAllDay: isAllDay ?? this.isAllDay,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt:
          clearCompletedAt ? null : (completedAt ?? this.completedAt),
      previousStatus: clearPreviousStatus
          ? null
          : (previousStatus ?? this.previousStatus),
      sortOrder: sortOrder ?? this.sortOrder,
      projectSortOrder: projectSortOrder ?? this.projectSortOrder,
      recurrence: clearRecurrence ? null : (recurrence ?? this.recurrence),
      recurrenceInterval: recurrenceInterval ?? this.recurrenceInterval,
      // Invariant: no end condition can outlive the recurrence itself.
      recurrenceUntil: clearRecurrence || clearRecurrenceUntil
          ? null
          : (recurrenceUntil ?? this.recurrenceUntil),
      recurrenceCount: clearRecurrence || clearRecurrenceCount
          ? null
          : (recurrenceCount ?? this.recurrenceCount),
      recurrenceDoneCount:
          clearRecurrence ? 0 : (recurrenceDoneCount ?? this.recurrenceDoneCount),
      recurrenceByWeekdays: clearRecurrence
          ? const []
          : (recurrenceByWeekdays ?? this.recurrenceByWeekdays),
      recurrenceMonthlyWeek: clearRecurrence || clearRecurrenceMonthlyNth
          ? null
          : (recurrenceMonthlyWeek ?? this.recurrenceMonthlyWeek),
      recurrenceMonthlyWeekday: clearRecurrence || clearRecurrenceMonthlyNth
          ? null
          : (recurrenceMonthlyWeekday ?? this.recurrenceMonthlyWeekday),
      recurrenceMonthDay: clearRecurrence || clearRecurrenceMonthDay
          ? null
          : (recurrenceMonthDay ?? this.recurrenceMonthDay),
      calendarEventId: clearCalendarEventId
          ? null
          : (calendarEventId ?? this.calendarEventId),
      focusedAt: clearFocusedAt ? null : (focusedAt ?? this.focusedAt),
      focusRank: clearFocusRank ? null : (focusRank ?? this.focusRank),
      addedBy: addedBy ?? this.addedBy,
    );
  }
}

/// Preserve the underlying list order within each priority, including unassigned.
List<Item> highestPriorityFirst(List<Item> actions) => [
  for (final priority in [...ActionPriority.values.reversed, null])
    ...actions.where((item) => item.priority == priority),
];
