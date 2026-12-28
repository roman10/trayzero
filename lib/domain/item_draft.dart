import 'package:collection/collection.dart';

import 'entities/entities.dart';

/// Apply only the changes from [base] to [draft] to the latest stored row.
/// The editor wins for fields it changed, including explicit clears. Keep
/// related values together, e.g. a date and its date-only flag. Ordering,
/// focus and other fields the editor doesn't own come from [latest].
Item rebaseItemDraft(Item base, Item draft, Item latest) {
  Item source(Object? Function(Item) field) =>
      field(base) == field(draft) ? latest : draft;

  T pick<T>(T Function(Item) field) => field(source(field));

  final project = source((i) => (i.projectId, i.sectionId));
  final due = source((i) => (i.dueAt, i.dueDateOnly, i.isAllDay));
  final start = source((i) => (i.deferUntil, i.deferDateOnly));
  final status = source((i) => (i.status, i.previousStatus, i.completedAt));
  final repeatChanged =
      base.recurrence != draft.recurrence ||
      base.recurrenceInterval != draft.recurrenceInterval ||
      base.recurrenceUntil != draft.recurrenceUntil ||
      base.recurrenceCount != draft.recurrenceCount ||
      base.recurrenceDoneCount != draft.recurrenceDoneCount ||
      base.recurrenceMonthlyWeek != draft.recurrenceMonthlyWeek ||
      base.recurrenceMonthlyWeekday != draft.recurrenceMonthlyWeekday ||
      base.recurrenceMonthDay != draft.recurrenceMonthDay ||
      !const ListEquality<int>().equals(
        base.recurrenceByWeekdays,
        draft.recurrenceByWeekdays,
      );
  final repeat = repeatChanged ? draft : latest;

  return Item(
    id: latest.id,
    createdAt: latest.createdAt,
    updatedAt: latest.updatedAt,
    sortOrder: latest.sortOrder,
    projectSortOrder: latest.projectSortOrder,
    focusedAt: latest.focusedAt,
    focusRank: latest.focusRank,
    calendarEventId: latest.calendarEventId,
    addedBy: latest.addedBy,
    title: pick((i) => i.title),
    notes: pick((i) => i.notes),
    waitingOn: pick((i) => i.waitingOn),
    areaId: pick((i) => i.areaId),
    contextId: pick((i) => i.contextId),
    priority: pick((i) => i.priority),
    energy: pick((i) => i.energy),
    timeEstimateMinutes: pick((i) => i.timeEstimateMinutes),
    isTwoMin: pick((i) => i.isTwoMin),
    isAppointment: pick((i) => i.isAppointment),
    projectId: project.projectId,
    sectionId: project.sectionId,
    status: status.status,
    previousStatus: status.previousStatus,
    completedAt: status.completedAt,
    dueAt: due.dueAt,
    dueDateOnly: due.dueDateOnly,
    isAllDay: due.isAllDay,
    deferUntil: start.deferUntil,
    deferDateOnly: start.deferDateOnly,
    recurrence: repeat.recurrence,
    recurrenceInterval: repeat.recurrenceInterval,
    recurrenceUntil: repeat.recurrenceUntil,
    recurrenceCount: repeat.recurrenceCount,
    recurrenceDoneCount: repeat.recurrenceDoneCount,
    recurrenceByWeekdays: repeat.recurrenceByWeekdays,
    recurrenceMonthlyWeek: repeat.recurrenceMonthlyWeek,
    recurrenceMonthlyWeekday: repeat.recurrenceMonthlyWeekday,
    recurrenceMonthDay: repeat.recurrenceMonthDay,
  );
}
