import 'package:intl/intl.dart';

import '../../core/due_status.dart';
import '../../domain/calendar_slot.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import 'localized_dates.dart';

/// How a desktop row's date reads: the short label and how urgent it is.
enum ItemRowDateTone { plain, soon, late }

/// A day as a dense desktop row shows it: Today, Tomorrow, a weekday within
/// the coming week, otherwise a short date (with the year when it differs).
String itemRowDay(DateTime at, DateTime now, AppLocalizations l) {
  final delta = dueStatusOf(at, now).dayDelta;
  if (delta == 0) return l.itemRowToday;
  if (delta == 1) return l.itemRowTomorrow;
  final locale = l.dateLocaleName;
  if (delta > 1 && delta < 7) return DateFormat.E(locale).format(at);
  return (at.year == now.year
          ? DateFormat.MMMd(locale)
          : DateFormat.yMMMd(locale))
      .format(at);
}

/// The tone of a date in a row: late when past (overdue), soon on the day
/// itself or the next, plain otherwise. Finished items are never late.
ItemRowDateTone itemRowDateTone(Item item, DateTime at, DateTime now) {
  if (item.status == ItemStatus.done) return ItemRowDateTone.plain;
  final delta = dueStatusOf(at, now).dayDelta;
  if (delta < 0) return ItemRowDateTone.late;
  return delta <= 1 ? ItemRowDateTone.soon : ItemRowDateTone.plain;
}

/// When a Calendar item happens: "Today 10:00", "Wed 14:00",
/// "Dec 14, all day", or just the day for a date without a time.
String itemRowWhen(
  Item item,
  DateTime now,
  AppLocalizations l, {
  bool use24h = false,
}) {
  final at = item.dueAt;
  if (at == null) return '';
  final day = itemRowDay(at, now, l);
  if (isAllDayCalendarItem(item)) return l.itemRowAllDay(day);
  if (item.dueIsDate) return day;
  return l.itemRowDayTime(
    day,
    localizedTimeFormat(l, use24h: use24h).format(at),
  );
}
