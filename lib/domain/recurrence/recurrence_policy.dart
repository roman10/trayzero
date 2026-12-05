import '../entities/entities.dart';

/// Pure domain function: given a completed recurring item, produce the next
/// scheduled instance. Returns null for non-recurring inputs, when the
/// series has reached its end condition (see [Item.recurrenceUntil] /
/// [Item.recurrenceCount]), and when the item has no anchor date —
/// recurrence shifts the due/defer date forward, so with neither there is
/// nothing to advance and the series cannot meaningfully continue.
///
/// The date math itself lives in [Item.recurrenceRule]
/// ([RecurrenceRule.nextAfter]); this function owns only the rollover
/// policy: end-condition enforcement and field carry-over. It has no DB /
/// IO dependencies — the `CompleteItem` use case supplies a fresh id and
/// the completion timestamp; the rest is deterministic.
Item? nextRecurrenceOf(
  Item completed, {
  required DateTime completedAt,
  required String newId,
}) {
  final rule = completed.recurrenceRule;
  if (rule == null) return null;

  // Count cap: this completion is occurrence number (doneCount + 1). If
  // that already is the last allowed occurrence, the series ends here.
  final cap = completed.recurrenceCount;
  if (cap != null && completed.recurrenceDoneCount + 1 >= cap) return null;

  final nextDueAt =
      completed.dueAt == null ? null : rule.nextAfter(completed.dueAt!);
  final nextDeferUntil = completed.deferUntil == null
      ? null
      : rule.nextAfter(completed.deferUntil!);

  // No anchor: recurrence works by shifting the due (else defer) date
  // forward. With neither, there is nothing to advance — a spawned clone
  // would carry no date and just reappear in the same list, indefinitely.
  // The series ends here regardless of any count cap.
  final nextAnchor = nextDueAt ?? nextDeferUntil;
  if (nextAnchor == null) return null;

  // Until-date cap: stop once the next occurrence's anchor would fall after
  // the end date (inclusive of the whole end day).
  final until = completed.recurrenceUntil;
  if (until != null) {
    final endOfUntilDay =
        DateTime(until.year, until.month, until.day, 23, 59, 59);
    if (nextAnchor.isAfter(endOfUntilDay)) return null;
  }

  // A completed occurrence was clarified work, so its successor is a next
  // action. That includes an Inbox row finished directly (e.g. "Do it now"
  // on an imported repeating task) — respawning it into the Inbox would make
  // the user re-process the same series every cycle.
  final nextStatus = switch (completed.status) {
    ItemStatus.done || ItemStatus.inbox => ItemStatus.nextAction,
    final status => status,
  };

  // Preserve the tickler used when directly completing captured recurring
  // work. Once filed as a Next Action, both dates keep their own meaning.
  final fromCapture = completed.status == ItemStatus.inbox;
  return Item(
    id: newId,
    title: completed.title,
    notes: completed.notes,
    status: nextStatus,
    projectId: completed.projectId,
    sectionId: completed.sectionId,
    areaId: completed.areaId,
    contextId: completed.contextId,
    dueAt: fromCapture ? null : nextDueAt,
    deferUntil: fromCapture ? (nextDeferUntil ?? nextDueAt) : nextDeferUntil,
    waitingOn: completed.waitingOn,
    priority: completed.priority,
    energy: completed.energy,
    timeEstimateMinutes: completed.timeEstimateMinutes,
    // "Do it now" marked the occurrence just finished, not the series: the
    // next one starts as an ordinary action.
    isTwoMin: false,
    isAppointment: completed.isAppointment,
    isAllDay: completed.isAllDay,
    createdAt: completedAt,
    updatedAt: completedAt,
    sortOrder: completed.sortOrder,
    // Keep the spawned occurrence in its project slot, mirroring sortOrder.
    projectSortOrder: completed.projectSortOrder,
    recurrence: completed.recurrence,
    recurrenceInterval: completed.recurrenceInterval,
    recurrenceUntil: completed.recurrenceUntil,
    recurrenceCount: completed.recurrenceCount,
    recurrenceDoneCount: completed.recurrenceDoneCount + 1,
    recurrenceByWeekdays: completed.recurrenceByWeekdays,
    recurrenceMonthlyWeek: completed.recurrenceMonthlyWeek,
    recurrenceMonthlyWeekday: completed.recurrenceMonthlyWeekday,
    // Keep the mirrored calendar series with the live instance: the system
    // calendar already holds the whole recurring event, so the next
    // instance must update that same event rather than spawn a duplicate.
    calendarEventId: completed.calendarEventId,
  );
}
