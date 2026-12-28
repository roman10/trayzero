import '../domain/entities/entities.dart';

/// True when [next] differs from [previous] in any field that
/// `reconcileItemReminders` reads, so a save must reconcile reminders.
///
/// Every schedule or cancel rewrites the whole saved schedule of
/// flutter_local_notifications on Android's main thread, so a save that
/// changes nothing a reminder depends on should not touch it. The fields are
/// derived from `reconcileItemReminders` and `dueReminderTimes`:
///
/// - `status`, `completedAt`: done/trashed/project or a completion retires
///   all three reminders.
/// - `dueAt` and whether it is a date (ADR 0032): Due time and the Soon lead
///   moment; the Ready timeout.
/// - `deferUntil` and whether it is a date (ADR 0032): Ready time.
/// - `isAllDay`: makes a Calendar item's due a date (with `status` and
///   `dueAt`, above).
/// - `title`: written into every notification title.
/// - `notes`: the body of Due and Soon. Ready uses fixed copy, so notes only
///   matter while a due date exists.
/// - the repeat: written into Due and Soon for a Done from a closed app
///   (ADR 0031), so it too only matters while a due date exists.
///
/// Not read, so deliberately excluded: context, area, project, section,
/// priority, time estimate, two-minute flag, tags, order and `updatedAt`.
/// Lead time, defer surface minutes and strings are constant for a
/// `SaveItem`, and the item id is the key.
///
/// Dates compare with `!=`, which also reports a UTC/local flip as a change:
/// the safe direction.
bool reminderInputsChanged(Item previous, Item next) {
  if (previous.status != next.status ||
      previous.completedAt != next.completedAt ||
      previous.dueAt != next.dueAt ||
      previous.dueIsDate != next.dueIsDate ||
      previous.deferUntil != next.deferUntil ||
      previous.deferIsDate != next.deferIsDate ||
      previous.isAllDay != next.isAllDay ||
      previous.title != next.title) {
    return true;
  }
  return next.dueAt != null &&
      ((previous.notes ?? '') != (next.notes ?? '') ||
          _repeatChanged(previous, next));
}

/// True when [next] has other dates than [previous], so a Snooze of its old
/// ones no longer means anything. A save that only rewords the Item keeps it.
bool reminderDatesChanged(Item previous, Item next) =>
    previous.dueAt != next.dueAt ||
    previous.dueIsDate != next.dueIsDate ||
    previous.deferUntil != next.deferUntil ||
    previous.deferIsDate != next.deferIsDate;

bool _repeatChanged(Item a, Item b) =>
    a.recurrence != b.recurrence ||
    a.recurrenceInterval != b.recurrenceInterval ||
    a.recurrenceUntil != b.recurrenceUntil ||
    a.recurrenceCount != b.recurrenceCount ||
    a.recurrenceDoneCount != b.recurrenceDoneCount ||
    a.recurrenceByWeekdays.join(',') != b.recurrenceByWeekdays.join(',') ||
    a.recurrenceMonthlyWeek != b.recurrenceMonthlyWeek ||
    a.recurrenceMonthlyWeekday != b.recurrenceMonthlyWeekday ||
    a.recurrenceMonthDay != b.recurrenceMonthDay;
