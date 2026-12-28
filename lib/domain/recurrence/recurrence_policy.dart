import '../calendar_slot.dart';
import '../entities/entities.dart';

/// Pure domain function: given a completed recurring item, produce the next
/// scheduled instance. Returns null for non-recurring inputs, when the
/// series has reached its end condition (see [Item.recurrenceUntil] /
/// [Item.recurrenceCount]), and when the item has no anchor date —
/// recurrence shifts the due/defer date forward, so with neither there is
/// nothing to advance and the series cannot meaningfully continue.
///
/// An item completed late skips the repeats that were missed: the next one is
/// the first in the rule's pattern that is not already late at [completedAt]
/// (ADR 0030). Skipped repeats do not count towards [Item.recurrenceCount].
/// With [catchUp] false the series advances exactly one occurrence.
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
  bool catchUp = true,
}) {
  final rule = completed.recurrenceRule;
  if (rule == null) return null;

  // Count cap: this completion is occurrence number (doneCount + 1). If
  // that already is the last allowed occurrence, the series ends here.
  final cap = completed.recurrenceCount;
  if (cap != null && completed.recurrenceDoneCount + 1 >= cap) return null;

  // Both dates move by the same number of repeats, so a start date keeps its
  // distance from the due date.
  final anchor = completed.dueAt ?? completed.deferUntil;
  final anchorIsDate = completed.dueAt != null
      ? completed.dueIsDate
      : completed.deferIsDate;
  final steps = anchor == null || !catchUp
      ? 1
      : _stepsToOpenDate(rule, anchor, completedAt, anchorIsDate);
  DateTime? advance(DateTime? date) =>
      date == null ? null : rule.nextAfter(date, steps: steps);
  final nextDueAt = advance(completed.dueAt);
  final nextDeferUntil = advance(completed.deferUntil);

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
    // Dates keep what they are: a date stays a date, a moment a moment
    // (ADR 0032), even one that falls on midnight here.
    dueAt: fromCapture ? null : nextDueAt,
    dueDateOnly: fromCapture || nextDueAt == null ? null : completed.dueIsDate,
    deferUntil: fromCapture ? (nextDeferUntil ?? nextDueAt) : nextDeferUntil,
    deferDateOnly: fromCapture
        ? (nextDeferUntil != null
              ? completed.deferIsDate
              : nextDueAt != null
              ? completed.dueIsDate
              : null)
        : nextDeferUntil == null
        ? null
        : completed.deferIsDate,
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
    // Carried by the rule rather than read back from the new dates, which a
    // short month may have shortened.
    recurrenceMonthDay:
        rule.monthDayAfter([completed.dueAt, completed.deferUntil]),
    // Keep the mirrored calendar series with the live instance: the system
    // calendar already holds the whole recurring event, so the next
    // instance must update that same event rather than spawn a duplicate.
    calendarEventId: completed.calendarEventId,
  );
}

/// The dates [item]'s series falls on, from its own date, at most [max]:
/// fewer when the series ends before. Empty when it has no date.
List<DateTime> firstRepeats(Item item, {int max = 3}) {
  final rule = item.recurrenceRule;
  final anchor = item.dueAt ?? item.deferUntil;
  if (rule == null || anchor == null || rule.interval < 1) return const [];
  final cap = item.recurrenceCount;
  final left = cap == null ? max : cap - item.recurrenceDoneCount;
  final until = item.recurrenceUntil;
  final dates = [anchor];
  for (var steps = 1; steps < max && steps < left; steps++) {
    final next = rule.nextAfter(anchor, steps: steps);
    if (until != null &&
        !next.isBefore(DateTime(until.year, until.month, until.day + 1))) {
      break;
    }
    dates.add(next);
  }
  return dates;
}

/// How many repeats after [anchor] the first one that is not late at [now]
/// lies. Always 1 for an on-time or early completion: the next repeat is on a
/// later day. Doubles, then bisects, so a very old date costs no more than a
/// recent one.
int _stepsToOpenDate(
  RecurrenceRule rule,
  DateTime anchor,
  DateTime now,
  bool dateOnly,
) {
  // Malformed data: such a rule never moves forward.
  if (rule.interval < 1) return 1;
  bool late(int steps) => isLateDate(
    rule.nextAfter(anchor, steps: steps),
    now,
    dateOnly: dateOnly,
  );
  var open = 1;
  while (late(open)) {
    open *= 2;
  }
  var lastLate = open ~/ 2;
  while (open - lastLate > 1) {
    final middle = (open + lastLate) ~/ 2;
    if (late(middle)) {
      lastLate = middle;
    } else {
      open = middle;
    }
  }
  return open;
}
