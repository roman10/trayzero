import '../entities/enums.dart';

/// Short weekday names keyed by `DateTime.monday`(1)..`DateTime.sunday`(7).
const _weekdayShort = {
  1: 'Mon',
  2: 'Tue',
  3: 'Wed',
  4: 'Thu',
  5: 'Fri',
  6: 'Sat',
  7: 'Sun',
};

/// Full weekday names, same 1..7 keying. Used by the nth-weekday phrasing.
const _weekdayFull = {
  1: 'Monday',
  2: 'Tuesday',
  3: 'Wednesday',
  4: 'Thursday',
  5: 'Friday',
  6: 'Saturday',
  7: 'Sunday',
};

/// Ordinal words for the monthly nth-weekday qualifier; -1 is "last".
const _weekOrdinal = {
  1: 'first',
  2: 'second',
  3: 'third',
  4: 'fourth',
  5: 'fifth',
  -1: 'last',
};

/// How a *monthly* recurrence picks its day.
enum MonthlyMode {
  /// Same day-of-month as the anchor (clamped for short months).
  dayOfMonth,

  /// The Nth weekday of the month, e.g. "2nd Tuesday", "last Friday".
  nthWeekday,
}

/// Structured recurrence pattern. Pure value object with no storage or IO
/// concerns: it is assembled from an [Item]'s flat columns by
/// `Item.recurrenceRule` and is the single place the *date math* lives, so
/// the rollover policy and (later) calendar RRULE export share one
/// definition of "when does this repeat".
///
/// Only the qualifier relevant to [frequency] is honoured:
/// - weekly  → [byWeekdays] (empty = repeat on the anchor's own weekday)
/// - monthly → [monthlyWeek] + [monthlyWeekday] (both null = day-of-month)
/// - monthly by day-of-month and yearly → [monthDay]
/// - daily carries no qualifier.
class RecurrenceRule {
  const RecurrenceRule({
    required this.frequency,
    this.interval = 1,
    this.byWeekdays = const {},
    this.monthlyWeek,
    this.monthlyWeekday,
    this.monthDay,
  });

  final Recurrence frequency;
  final int interval;

  /// Weekly only. Weekdays the task repeats on, `DateTime.monday`(1) ..
  /// `DateTime.sunday`(7). Empty means "same weekday as the anchor date",
  /// which is the original weekly behaviour.
  final Set<int> byWeekdays;

  /// Monthly nth-weekday only. 1..5, or -1 for "last". Null selects
  /// [MonthlyMode.dayOfMonth].
  final int? monthlyWeek;

  /// Monthly nth-weekday only. `DateTime.monday`..`DateTime.sunday`. Paired
  /// with [monthlyWeek].
  final int? monthlyWeekday;

  /// Monthly by day-of-month and yearly only. The day (29..31) the series
  /// falls on when its month has one, so an occurrence moved to a short
  /// month's last day returns to it afterwards: 31 Jan, 28 Feb, 31 Mar.
  /// Honoured only for a date where the series would land in that month
  /// (see [intendedDay]); any other date keeps its own day, so moving an
  /// occurrence also moves the series. Null = each date's own day.
  final int? monthDay;

  MonthlyMode get monthlyMode =>
      monthlyWeek != null && monthlyWeekday != null
          ? MonthlyMode.nthWeekday
          : MonthlyMode.dayOfMonth;

  /// Plain-English description of the cadence and pattern, e.g.
  /// "Every 2 weeks on Mon, Wed" or "Every month on the last Friday".
  ///
  /// Covers frequency, interval and the structured qualifier only; the end
  /// condition lives on [Item] (it has no date math) and is composed by the
  /// caller. Pure and free of `intl` so it stays unit-testable in the domain.
  String describe() {
    final unit =
        interval == 1 ? frequency.unitNoun : '${frequency.unitNoun}s';
    final every =
        interval == 1 ? 'Every ${frequency.unitNoun}' : 'Every $interval $unit';
    switch (frequency) {
      case Recurrence.daily:
      case Recurrence.yearly:
        return every;
      case Recurrence.weekly:
        if (byWeekdays.isEmpty) return every;
        final days = (byWeekdays.toList()..sort())
            .map((d) => _weekdayShort[d]!)
            .join(', ');
        return '$every on $days';
      case Recurrence.monthly:
        if (monthlyMode == MonthlyMode.dayOfMonth) return every;
        return '$every on the ${_weekOrdinal[monthlyWeek!]!} '
            '${_weekdayFull[monthlyWeekday!]!}';
    }
  }

  /// Terse cadence label with no structured qualifier, for chips and other
  /// compact surfaces: "Daily", "Every 2 weeks", "Monthly". The sentence
  /// form (with weekday / nth-weekday clauses) is [describe].
  String get shortLabel => interval == 1
      ? frequency.label
      : 'Every $interval ${frequency.unitNoun}s';

  /// The occurrence [steps] after [base] (the first one by default),
  /// preserving its time of day.
  ///
  /// Counted from [base] itself, so a month-end date skipping short months
  /// keeps its day: Jan 31 is Mar 31 two steps on, not Mar 28.
  /// A month-end date shortened by a short month returns to its [monthDay].
  DateTime nextAfter(DateTime base, {int steps = 1}) => switch (frequency) {
        Recurrence.daily => _addDays(base, steps * interval),
        Recurrence.weekly => _weeklyAfter(base, steps),
        Recurrence.monthly => monthlyMode == MonthlyMode.nthWeekday
            ? _nthWeekdayInShiftedMonth(base, steps * interval)
            : shiftMonths(base, steps * interval, day: intendedDay(base)),
        Recurrence.yearly =>
          shiftMonths(base, 12 * steps * interval, day: intendedDay(base)),
      };

  bool get _keepsMonthDay =>
      frequency == Recurrence.yearly ||
      (frequency == Recurrence.monthly &&
          monthlyMode == MonthlyMode.dayOfMonth);

  /// The day of the month [date]'s series falls on: [monthDay] when [date]
  /// is that day shortened to its month's last day, else [date]'s own day.
  int intendedDay(DateTime date) {
    final anchor = monthDay;
    if (!_keepsMonthDay || anchor == null || anchor <= date.day) {
      return date.day;
    }
    return date.day == _lastDayOf(date.year, date.month) ? anchor : date.day;
  }

  /// Whether a monthly series on [date] repeats on every month's last day.
  /// Day 31 is that day: a shorter month shortens it to its own last one.
  bool isOnLastDay(DateTime date) =>
      frequency == Recurrence.monthly &&
      _keepsMonthDay &&
      intendedDay(date) == 31;

  /// The [monthDay] for the occurrence after one on [dates] (its due date,
  /// then its start date): a day a later month could shorten, or null.
  int? monthDayAfter(List<DateTime?> dates) {
    if (!_keepsMonthDay) return null;
    for (final date in dates.nonNulls) {
      final day = intendedDay(date);
      // Yearly, only February is short.
      if (day > 28 &&
          (frequency == Recurrence.monthly || date.month == DateTime.february)) {
        return day;
      }
    }
    return null;
  }

  DateTime _weeklyAfter(DateTime base, int steps) {
    if (byWeekdays.isEmpty) return _addDays(base, 7 * interval * steps);
    // The first step lands on a selected weekday; from there the pattern
    // repeats every `interval` weeks, one step per selected weekday.
    var next = _nextWeekly(base);
    final cycles = (steps - 1) ~/ byWeekdays.length;
    next = _addDays(next, 7 * interval * cycles);
    for (var i = (steps - 1) % byWeekdays.length; i > 0; i--) {
      next = _nextWeekly(next);
    }
    return next;
  }

  DateTime _nextWeekly(DateTime base) {
    final sorted = byWeekdays.toList()..sort();
    // A selected weekday still ahead in the current Mon–Sun week.
    for (final w in sorted) {
      if (w > base.weekday) {
        return _addDays(base, w - base.weekday);
      }
    }
    // None left this week: jump to the first selected weekday in the week
    // `interval` weeks ahead (Monday-aligned blocks, matching RRULE).
    final daysToBlockStart = (8 - base.weekday) + (interval - 1) * 7;
    return _addDays(base, daysToBlockStart + (sorted.first - 1));
  }

  /// Shift [base] by [days] calendar days, keeping its wall-clock time.
  /// `base.add(Duration(days: n))` adds fixed 24h blocks, which drifts the
  /// time of day (and, for midnight anchors, the date) across a DST change.
  static DateTime _addDays(DateTime base, int days) {
    final make = base.isUtc ? DateTime.utc : DateTime.new;
    return make(
      base.year,
      base.month,
      base.day + days,
      base.hour,
      base.minute,
      base.second,
      base.millisecond,
      base.microsecond,
    );
  }

  DateTime _nthWeekdayInShiftedMonth(DateTime base, int months) {
    final total = base.month - 1 + months;
    final year = base.year + total ~/ 12;
    final month = total % 12 + 1;
    return _nthWeekdayOf(
      year,
      month,
      monthlyWeekday!,
      monthlyWeek!,
      base.hour,
      base.minute,
    );
  }
}

/// Resolve the [nth] [weekday] of [year]/[month]. [nth] is 1..5 or -1
/// ("last"). When a positive [nth] does not exist in the month (e.g. a 5th
/// Tuesday), the last occurrence is used so the series never skips a month.
DateTime _nthWeekdayOf(
  int year,
  int month,
  int weekday,
  int nth,
  int hour,
  int minute,
) {
  final firstWeekday = DateTime(year, month, 1).weekday;
  final offset = (weekday - firstWeekday + 7) % 7;
  final firstOccurrence = 1 + offset;
  final lastDay = DateTime(year, month + 1, 0).day;
  final lastOccurrence =
      firstOccurrence + ((lastDay - firstOccurrence) ~/ 7) * 7;
  final day = nth == -1
      ? lastOccurrence
      : (() {
          final d = firstOccurrence + (nth - 1) * 7;
          return d > lastDay ? lastOccurrence : d;
        })();
  return DateTime(year, month, day, hour, minute);
}

/// [date] moved to its month's last day, keeping its time.
DateTime lastDayOfMonth(DateTime date) => shiftMonths(date, 0, day: 31);

/// Advance [base] by [months] calendar months, clamping the day-of-month so
/// it never overflows into the following month.
///
/// Dart's `DateTime` constructor silently normalises out-of-range days
/// (`DateTime(2026, 2, 31)` becomes 2026-03-03), which would push a
/// month-end recurring task off its intended month entirely. Instead we
/// clamp to the target month's last valid day: Jan 31 monthly → Feb 28
/// (or 29), Feb 29 yearly → Feb 28 in non-leap years.
///
/// [day] replaces [base]'s own day before clamping, for a series whose day
/// a short month shortened ([RecurrenceRule.monthDay]).
DateTime shiftMonths(DateTime base, int months, {int? day}) {
  final total = base.month - 1 + months;
  final year = base.year + total ~/ 12;
  final month = total % 12 + 1;
  final lastDay = _lastDayOf(year, month);
  final wanted = day ?? base.day;
  return DateTime(
    year,
    month,
    wanted < lastDay ? wanted : lastDay,
    base.hour,
    base.minute,
  );
}

// Day 0 of the next month resolves to the last day of [month].
int _lastDayOf(int year, int month) => DateTime(year, month + 1, 0).day;
