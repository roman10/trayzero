import '../domain/entities/entities.dart';

// `Item.recurrenceMonthDay` has no column of its own: device sync and
// backups exchange rows with app versions that predate it, and they must
// keep reading the rule. It shares the monthly-weekday column, which is
// unused while the monthly week is null (Nth-weekday rules set both). Older
// versions ignore it there and carry it to the next occurrence.
//
// It is stored as 1..3 for the 29th..31st, not as the day itself, so an
// older version that turns the rule into "Nth weekday" gets a valid weekday
// as its starting choice.

/// The monthly-weekday column value for [item].
int? monthlyWeekdayColumn(Item item) {
  if (item.recurrenceMonthlyWeek != null) return item.recurrenceMonthlyWeekday;
  final day = item.recurrenceMonthDay;
  return day != null && day >= 29 && day <= 31 ? day - 28 : null;
}

/// The entity's monthly weekday and month day from the stored monthly week
/// and weekday columns.
({int? monthlyWeekday, int? monthDay}) readMonthlyWeekdayColumn(
  int? monthlyWeek,
  int? stored,
) {
  if (monthlyWeek != null) return (monthlyWeekday: stored, monthDay: null);
  return (
    monthlyWeekday: null,
    monthDay: stored != null && stored >= 1 && stored <= 3 ? stored + 28 : null,
  );
}
