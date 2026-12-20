import 'entities/entities.dart';

/// How long a timed Calendar item lasts when it has no time estimate
/// (ADR 0019). Matches the one-hour events published before ADR 0019.
const defaultCalendarSlotLength = Duration(hours: 1);

/// True when [d] is exactly local midnight, the convention for a date-only
/// value (no time of day chosen).
bool isStartOfDay(DateTime d) =>
    d.hour == 0 &&
    d.minute == 0 &&
    d.second == 0 &&
    d.millisecond == 0 &&
    d.microsecond == 0;

/// True when [item] is an all-day Calendar item (ADR 0019). The flag is
/// dormant on other lists, as Just show up is.
bool isAllDayCalendarItem(Item item) =>
    item.status == ItemStatus.calendar && item.isAllDay && item.dueAt != null;

/// When [item]'s calendar slot ends, or null without a date. An all-day item
/// ends at the next local midnight; a timed one lasts its time estimate, or
/// [defaultCalendarSlotLength] when it has none.
///
/// Reads the flag rather than the status so a completed appointment (status
/// done, previousStatus calendar) still knows when it ended.
DateTime? calendarSlotEnd(Item item) {
  final start = item.dueAt;
  if (start == null) return null;
  if (item.isAllDay) {
    return DateTime(start.year, start.month, start.day + 1);
  }
  return start.add(calendarSlotLength(item));
}

/// The length of a timed Calendar slot: the time estimate when set and
/// positive, otherwise [defaultCalendarSlotLength].
Duration calendarSlotLength(Item item) {
  final minutes = item.timeEstimateMinutes;
  return minutes != null && minutes > 0
      ? Duration(minutes: minutes)
      : defaultCalendarSlotLength;
}

/// [d]'s local date at midnight.
DateTime startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);

/// Whether something dated [due] is late at [now]: its day has passed, or it
/// was timed earlier today and that time has passed. A [dateOnly] date (an
/// all-day item, a due or start date without a time) is not late until its
/// day is over; neither is one at 12:00 AM.
bool isLateDate(DateTime due, DateTime now, {bool dateOnly = false}) {
  final day = startOfDay(due);
  final today = startOfDay(now);
  if (day.isBefore(today)) return true;
  return day == today && !dateOnly && !isStartOfDay(due) && !due.isAfter(now);
}
