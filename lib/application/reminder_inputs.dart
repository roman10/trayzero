import '../domain/entities/entities.dart';

/// True when [next] differs from [previous] in any field that
/// `reconcileItemReminders` reads, so a save must reconcile reminders.
///
/// Every schedule or cancel rewrites the whole saved schedule of
/// flutter_local_notifications on Android's main thread, so a save that
/// changes nothing a reminder depends on should not touch it. The fields are
/// derived from `reconcileItemReminders` and `isAllDayCalendarItem`:
///
/// - `status`, `completedAt`: done/trashed/project or a completion retires
///   all three reminders.
/// - `dueAt`: Due time and the Soon lead moment; the Ready timeout.
/// - `deferUntil`: Ready time.
/// - `isAllDay`: moves Due to the morning hour and drops Soon (with
///   `status` and `dueAt`, above).
/// - `title`: written into every notification title.
/// - `notes`: the body of Due and Soon. Ready uses fixed copy, so notes only
///   matter while a due date exists.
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
      previous.deferUntil != next.deferUntil ||
      previous.isAllDay != next.isAllDay ||
      previous.title != next.title) {
    return true;
  }
  return next.dueAt != null && (previous.notes ?? '') != (next.notes ?? '');
}
