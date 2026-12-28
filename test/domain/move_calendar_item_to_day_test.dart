import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/item_invariants.dart';
import 'package:cleartray/domain/recurrence/recurrence_policy.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  Item calendar(DateTime dueAt, {Recurrence? recurrence}) => anItem(
    id: 'a',
    status: ItemStatus.calendar,
    dueAt: dueAt,
    recurrence: recurrence,
  );

  test('a timed item keeps its wall-clock time on every day of a year', () {
    // Crosses the clock changes of whatever zone this runs in.
    final item = calendar(DateTime(2026, 1, 1, 14, 30));
    for (var d = 1; d <= 365; d++) {
      final day = DateTime(2026, 1, d);
      final moved = moveCalendarItemToDay(item, day);
      expect(moved.dueAt, DateTime(2026, 1, d, 14, 30));
      expect((moved.dueAt!.hour, moved.dueAt!.minute), (14, 30));
      expect(moved.isAllDay, isFalse);
    }
  });

  test('12:00 AM stays a time, and a date without a time stays a date', () {
    final day = DateTime(2026, 5, 25);
    final midnight = moveCalendarItemToDay(
      calendar(DateTime(2026, 5, 18)),
      day,
    );
    expect(midnight.dueAt, day);
    expect(midnight.dueIsDate, isFalse);

    for (final item in [
      calendar(DateTime(2026, 5, 18)).copyWith(isAllDay: true),
      calendar(DateTime(2026, 5, 18)).copyWith(dueDateOnly: true),
    ]) {
      final moved = moveCalendarItemToDay(item, day);
      expect(moved.dueAt, day);
      expect(moved.dueIsDate, isTrue);
      expect(moved.isAllDay, item.isAllDay);
    }
  });

  test('a repeat counts from the new day, by its unchanged rule', () {
    final weekly = calendar(
      DateTime(2026, 5, 18, 9),
      recurrence: Recurrence.weekly,
    ).copyWith(recurrenceByWeekdays: [DateTime.monday]);
    final moved = moveCalendarItemToDay(weekly, DateTime(2026, 5, 20));
    expect(moved.recurrenceByWeekdays, [DateTime.monday]);
    expect(firstRepeats(moved, max: 2), [
      DateTime(2026, 5, 20, 9),
      DateTime(2026, 5, 25, 9),
    ]);

    final lastDay = calendar(
      DateTime(2026, 5, 31, 9),
      recurrence: Recurrence.monthly,
    ).copyWith(recurrenceMonthDay: 31);
    final midMonth = moveCalendarItemToDay(lastDay, DateTime(2026, 6, 10));
    expect(midMonth.recurrenceMonthDay, 31);
    expect(firstRepeats(midMonth, max: 2), [
      DateTime(2026, 6, 10, 9),
      DateTime(2026, 7, 10, 9),
    ]);
  });
}
