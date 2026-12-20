import 'entities/entities.dart';

/// When [item]'s "Due" reminder and the early "Soon" one before it fire, or
/// null without a due date.
///
/// A due time reminds at that time, and [leadTimeMinutes] ahead of it. A due
/// day without a time (ADR 0032), all-day Calendar items included, reminds at
/// [morningMinutes] past midnight of its day. It has no time to be an hour
/// ahead of, so only a lead of a day or more gives it a "Soon", at the same
/// hour that many whole days earlier.
///
/// Days are counted on the calendar, not as 24 hours, so a clock change in
/// between does not move the hour.
({DateTime due, DateTime? soon})? dueReminderTimes(
  Item item, {
  required int leadTimeMinutes,
  required int morningMinutes,
}) {
  final due = item.dueAt;
  if (due == null) return null;
  if (!item.dueIsDate) {
    return (
      due: due,
      soon: leadTimeMinutes > 0
          ? due.subtract(Duration(minutes: leadTimeMinutes))
          : null,
    );
  }
  DateTime morning({int daysBefore = 0}) => DateTime(
    due.year,
    due.month,
    due.day - daysBefore,
    morningMinutes ~/ 60,
    morningMinutes % 60,
  );
  final leadDays = leadTimeMinutes ~/ Duration.minutesPerDay;
  return (
    due: morning(),
    soon: leadDays > 0 ? morning(daysBefore: leadDays) : null,
  );
}
