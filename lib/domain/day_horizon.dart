import 'calendar_slot.dart';
import 'entities/entities.dart';

/// A timed Calendar item placed on today's line.
class DayLineEvent {
  const DayLineEvent({
    required this.item,
    required this.start,
    required this.end,
  });
  final Item item;
  final DateTime start;

  /// Start plus the item's slot length (ADR 0019). May pass midnight; the
  /// line clamps it.
  final DateTime end;

  int get lengthMinutes => end.difference(start).inMinutes;

  /// Completed today: still on the line, struck through, so the day reads
  /// whole.
  bool get done => item.status == ItemStatus.done;
}

/// Today's Calendar band split for the Do screen's day line: the timed items
/// that sit on the line, the items that cannot (all day, date-only, overdue),
/// the ruler range and the free window before the next commitment.
class DayHorizon {
  const DayHorizon({
    required this.events,
    required this.others,
    required this.rangeStartMinutes,
    required this.rangeEndMinutes,
    required this.next,
    required this.fitMinutes,
  });

  /// Timed items due today, earliest first; those completed today too
  /// ([DayLineEvent.done]).
  final List<DayLineEvent> events;

  /// Band items that cannot be placed on a time ruler, in band order.
  final List<Item> others;

  /// Ruler range as minutes after local midnight; whole hours, 0 to 1440.
  final int rangeStartMinutes;
  final int rangeEndMinutes;

  /// The next open timed item that has not started yet, if any.
  final DayLineEvent? next;

  /// Whole minutes from now until [next], or null when nothing can be fitted:
  /// no upcoming timed item, or one is in progress right now.
  final int? fitMinutes;

  /// True when at least one timed item sits on the line.
  bool get hasEvents => events.isNotEmpty;
}

/// The ruler never starts later than this, nor ends earlier than [_defaultEnd].
const _defaultStart = 8 * 60;
const _defaultEnd = 22 * 60;
const _minutesPerDay = 24 * 60;

/// Splits the Do screen's Calendar [band] (due today and overdue, as
/// `engageCalendarBandProvider` returns it) for the day line at [now].
///
/// - Overdue items, items marked all day, and date-only items (local
///   midnight without the flag: no time of day was chosen) go to
///   [DayHorizon.others].
/// - Every other item due today is an event from its due time for its slot
///   length (time estimate, else one hour).
/// - The free window runs from [now] to the start of the next event. While an
///   event is in progress there is no window: the time is not free. A window
///   under a minute is no window.
///
/// - [done] are Calendar items completed today: those timed today are events
///   too, marked [DayLineEvent.done]. They never make the next commitment
///   or an event in progress.
///
/// The ruler runs 8:00 to 22:00 and widens by whole hours to take in every
/// event and the current time.
DayHorizon buildDayHorizon(
  List<Item> band,
  DateTime now, {
  List<Item> done = const [],
}) {
  final today = startOfDay(now);
  final events = <DayLineEvent>[];
  final others = <Item>[];
  for (final item in done) {
    final due = item.dueAt;
    if (due == null || item.status != ItemStatus.done) continue;
    if (startOfDay(due) != today || item.isAllDay || isStartOfDay(due)) {
      continue;
    }
    events.add(
      DayLineEvent(item: item, start: due, end: calendarSlotEnd(item)!),
    );
  }
  for (final item in band) {
    final due = item.dueAt;
    if (due == null) continue;
    final sameDay = startOfDay(due) == today;
    if (!sameDay || item.isAllDay || isStartOfDay(due)) {
      others.add(item);
    } else {
      events.add(
        DayLineEvent(item: item, start: due, end: calendarSlotEnd(item)!),
      );
    }
  }
  events.sort((a, b) => a.start.compareTo(b.start));

  int minuteOfDay(DateTime d) => d.hour * 60 + d.minute;
  int endMinute(DayLineEvent e) =>
      e.end.difference(today).inMinutes.clamp(0, _minutesPerDay);

  var start = _defaultStart;
  var end = _defaultEnd;
  final nowMinute = minuteOfDay(now);
  start = start < nowMinute ? start : nowMinute;
  end = end > nowMinute + 1 ? end : nowMinute + 1;
  for (final e in events) {
    final s = minuteOfDay(e.start);
    if (s < start) start = s;
    final x = endMinute(e);
    if (x > end) end = x;
  }
  start = start ~/ 60 * 60;
  end = ((end + 59) ~/ 60 * 60).clamp(start + 60, _minutesPerDay);

  final open = events.where((e) => !e.done);
  final inProgress = open.any(
    (e) => !e.start.isAfter(now) && e.end.isAfter(now),
  );
  final next = open.where((e) => e.start.isAfter(now)).firstOrNull;
  var fit = next?.start.difference(now).inMinutes;
  if (inProgress || fit == null || fit < 1) fit = null;

  return DayHorizon(
    events: events,
    others: others,
    rangeStartMinutes: start,
    rangeEndMinutes: end,
    next: next,
    fitMinutes: fit,
  );
}

/// How soon a timed Calendar item must start for Do's Due group to pin it as
/// "Next".
const dueSoonWindow = Duration(minutes: 30);

/// Whether a timed Calendar [item] has a time of day (not all day, not a
/// date-only midnight).
bool hasTimeOfDay(Item item) =>
    item.dueAt != null && !item.isAllDay && !isStartOfDay(item.dueAt!);

/// Whether an open Calendar [item] is late at [now]: its due day has passed,
/// or it was timed earlier today and its start has passed.
bool isLateCalendarItem(Item item, DateTime now) {
  final due = item.dueAt;
  if (due == null || item.status == ItemStatus.done) return false;
  final day = startOfDay(due);
  final today = startOfDay(now);
  if (day.isBefore(today)) return true;
  return day == today && hasTimeOfDay(item) && !due.isAfter(now);
}

/// Which pinned row the Due group leads with.
enum DuePin { now, next }

/// Do's Due group on desktop (the Calendar items that need attention now):
/// at most one pinned row for the timed item in progress or starting within
/// [dueSoonWindow], then the band items the day line does not settle.
class DueGroup {
  const DueGroup({
    required this.pinned,
    required this.pin,
    required this.rows,
    required this.late,
  });

  /// The item in progress ([DuePin.now]) or about to start ([DuePin.next]).
  final DayLineEvent? pinned;
  final DuePin? pin;

  /// Every other row, in band order (most overdue first).
  final List<Item> rows;

  /// How many of [rows] are late (see [isLateCalendarItem]).
  final int late;

  /// The pinned item, then [rows].
  List<Item> get items => [?pinned?.item, ...rows];

  int get count => rows.length + (pinned == null ? 0 : 1);
}

/// Builds Do's Due group from the Calendar [band] and its [horizon] at [now].
///
/// While the day line's ruler is shown ([rulerShown]), a timed item due today
/// is listed only once its start has passed and it is still open; the line
/// holds the rest. Without the ruler every band item is listed.
DueGroup buildDueGroup(
  List<Item> band,
  DayHorizon horizon,
  DateTime now, {
  required bool rulerShown,
}) {
  final open = [
    for (final e in horizon.events)
      if (!e.done) e,
  ];
  final pinnedNow = open
      .where((e) => !e.start.isAfter(now) && e.end.isAfter(now))
      .firstOrNull;
  final pinnedNext = pinnedNow != null
      ? null
      : open
            .where(
              (e) =>
                  e.start.isAfter(now) &&
                  e.start.difference(now) <= dueSoonWindow,
            )
            .firstOrNull;
  final pinned = pinnedNow ?? pinnedNext;
  final onLine = {for (final e in open) e.item.id};
  final rows = [
    for (final item in band)
      if (item.id != pinned?.item.id &&
          (!rulerShown ||
              !onLine.contains(item.id) ||
              !item.dueAt!.isAfter(now)))
        item,
  ];
  return DueGroup(
    pinned: pinned,
    pin: pinnedNow != null
        ? DuePin.now
        : pinnedNext != null
        ? DuePin.next
        : null,
    rows: rows,
    late: rows.where((item) => isLateCalendarItem(item, now)).length,
  );
}
