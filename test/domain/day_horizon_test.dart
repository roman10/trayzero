import 'package:cleartray/domain/day_horizon.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

Item _cal(String id, DateTime due, {int? minutes, bool allDay = false}) {
  final ts = DateTime(2026, 5, 14);
  return Item(
    id: id,
    title: id,
    status: ItemStatus.calendar,
    dueAt: due,
    timeEstimateMinutes: minutes,
    isAllDay: allDay,
    createdAt: ts,
    updatedAt: ts,
  );
}

void main() {
  final today = DateTime(2026, 5, 14);
  DateTime at(int h, [int m = 0, int s = 0]) => DateTime(2026, 5, 14, h, m, s);

  group('events and others', () {
    test('timed items today are events, earliest first, with slot length', () {
      final h = buildDayHorizon([
        _cal('late', at(15, 30), minutes: 45),
        _cal('early', at(10)),
      ], at(9, 11));
      expect(h.events.map((e) => e.item.id), ['early', 'late']);
      expect(h.events[0].lengthMinutes, 60, reason: 'no estimate: one hour');
      expect(h.events[1].lengthMinutes, 45);
      expect(h.others, isEmpty);
    });

    test('all day, date-only and overdue items cannot sit on the line', () {
      final h = buildDayHorizon([
        _cal('overdue', DateTime(2026, 5, 12, 14)),
        _cal('allday', today, allDay: true),
        _cal('dateonly', today),
        _cal('timed', at(11)),
      ], at(9));
      expect(h.events.map((e) => e.item.id), ['timed']);
      expect(h.others.map((i) => i.id), ['overdue', 'allday', 'dateonly']);
    });
  });

  group('ruler range', () {
    test('defaults to 8:00-22:00', () {
      final h = buildDayHorizon([_cal('a', at(10))], at(9));
      expect(h.rangeStartMinutes, 8 * 60);
      expect(h.rangeEndMinutes, 22 * 60);
    });

    test('widens to an early event and to the current time', () {
      expect(
        buildDayHorizon([_cal('a', at(6, 30))], at(9)).rangeStartMinutes,
        6 * 60,
      );
      expect(buildDayHorizon([], at(5, 10)).rangeStartMinutes, 5 * 60);
    });

    test('widens to a late event and rounds up to a whole hour', () {
      final h = buildDayHorizon([_cal('a', at(21), minutes: 150)], at(9));
      expect(h.rangeEndMinutes, 24 * 60, reason: '23:30 rounds to 24:00');
    });

    test('an event running past midnight stops at midnight', () {
      final h = buildDayHorizon([_cal('a', at(23), minutes: 180)], at(9));
      expect(h.rangeEndMinutes, 24 * 60);
    });

    test('now at 23:30 widens the end', () {
      expect(buildDayHorizon([], at(23, 30)).rangeEndMinutes, 24 * 60);
    });
  });

  group('free window', () {
    test('no commitments: no window', () {
      final h = buildDayHorizon([], at(9));
      expect(h.next, isNull);
      expect(h.fitMinutes, isNull);
    });

    test('minutes from now to the next timed item', () {
      final h = buildDayHorizon([_cal('sync', at(10))], at(9, 11));
      expect(h.next!.item.id, 'sync');
      expect(h.fitMinutes, 49);
    });

    test('whole minutes round down', () {
      final h = buildDayHorizon([_cal('sync', at(10))], at(9, 11, 30));
      expect(h.fitMinutes, 48);
    });

    test('an event in progress leaves no window', () {
      final h = buildDayHorizon([
        _cal('now', at(9), minutes: 60),
        _cal('later', at(14)),
      ], at(9, 30));
      expect(h.fitMinutes, isNull);
      expect(h.next!.item.id, 'later');
    });

    test('an event that has ended is ignored', () {
      final h = buildDayHorizon([
        _cal('done', at(8), minutes: 30),
        _cal('later', at(14)),
      ], at(9));
      expect(h.fitMinutes, 300);
      expect(h.next!.item.id, 'later');
    });

    test('an event starting this minute is in progress', () {
      expect(buildDayHorizon([_cal('a', at(9))], at(9)).fitMinutes, isNull);
    });

    test('under a minute is no window', () {
      expect(
        buildDayHorizon([_cal('a', at(9, 1))], at(9, 0, 30)).fitMinutes,
        isNull,
      );
    });

    test('late evening: only today counts, midnight edge', () {
      expect(buildDayHorizon([], at(23, 59)).fitMinutes, isNull);
      expect(
        buildDayHorizon([_cal('late', at(23, 50))], at(23, 45)).fitMinutes,
        5,
      );
    });
  });

  group('done today', () {
    Item done(String id, DateTime due) => _cal(
      id,
      due,
      minutes: 30,
    ).copyWith(status: ItemStatus.done, completedAt: at(8));

    test('timed items completed today are events, never the next one', () {
      final h = buildDayHorizon(
        [_cal('later', at(12))],
        at(9),
        done: [done('early', at(10)), done('allday', today)],
      );
      expect([for (final e in h.events) e.item.id], ['early', 'later']);
      expect(h.events.first.done, isTrue);
      expect(h.next!.item.id, 'later');
      expect(h.fitMinutes, 180);
    });

    test('a done item in progress leaves the time free', () {
      final h = buildDayHorizon(
        [_cal('later', at(12))],
        at(10, 10),
        done: [done('early', at(10))],
      );
      expect(h.fitMinutes, isNotNull);
    });
  });

  group('due group', () {
    final band = [
      _cal('overdue', DateTime(2026, 5, 12, 14)),
      _cal('allday', today, allDay: true),
      _cal('missed', at(8), minutes: 30),
      _cal('running', at(9), minutes: 60),
      _cal('soon', at(9, 50), minutes: 30),
      _cal('later', at(15)),
    ];

    DueGroup group(DateTime now, {bool ruler = true}) =>
        buildDueGroup(band, buildDayHorizon(band, now), now, rulerShown: ruler);

    test('pins the item in progress; lists the missed, overdue and '
        'untimed ones; leaves later ones to the line', () {
      final g = group(at(9, 30));
      expect(g.pin, DuePin.now);
      expect(g.pinned!.item.id, 'running');
      expect([for (final i in g.rows) i.id], ['overdue', 'allday', 'missed']);
      expect(g.late, 2);
      expect(g.count, 4);
    });

    test('pins the next item within 30 minutes', () {
      final g = group(at(10));
      // 10:00: running has ended (missed), soon is in progress.
      expect(g.pin, DuePin.now);
      expect(g.pinned!.item.id, 'soon');
      final next = buildDueGroup(
        [_cal('soon', at(9, 50))],
        buildDayHorizon([_cal('soon', at(9, 50))], at(9, 25)),
        at(9, 25),
        rulerShown: true,
      );
      expect(next.pin, DuePin.next);
      final far = buildDueGroup(
        [_cal('soon', at(9, 50))],
        buildDayHorizon([_cal('soon', at(9, 50))], at(9, 10)),
        at(9, 10),
        rulerShown: true,
      );
      expect(far.pinned, isNull);
      expect(far.count, 0);
    });

    test('without the ruler every band item is listed', () {
      final g = group(at(9, 30), ruler: false);
      expect(g.count, band.length);
    });

    test('late means a past day, or a time today that has passed', () {
      expect(isLateCalendarItem(band[0], at(9)), isTrue);
      expect(isLateCalendarItem(band[1], at(23)), isFalse);
      expect(isLateCalendarItem(band[2], at(8)), isTrue);
      expect(isLateCalendarItem(band[5], at(9)), isFalse);
    });
  });
}
