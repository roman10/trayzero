import 'package:flutter_test/flutter_test.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/item_invariants.dart';

import '../support/harness.dart';

void main() {
  final scheduled = anItem(
    id: 'call',
    title: 'Weekly call with Sam',
    status: ItemStatus.calendar,
    contextId: 'phone',
    dueAt: DateTime(2026, 12, 9),
    recurrence: Recurrence.weekly,
    recurrenceInterval: 2,
    recurrenceUntil: DateTime(2027, 6, 1),
    recurrenceDoneCount: 3,
    recurrenceByWeekdays: const [3],
  ).copyWith(isAllDay: true, isAppointment: true, timeEstimateMinutes: 30);

  test('unscheduling makes a dateless Next action and drops the repeat', () {
    final next = unscheduleCalendarItem(scheduled);

    expect(next.status, ItemStatus.nextAction);
    expect(next.dueAt, isNull);
    expect(next.deferUntil, isNull);
    expect(next.isAllDay, isFalse);
    expect(next.isAppointment, isFalse);
    expect(next.recurrence, isNull);
    expect(next.recurrenceInterval, 1);
    expect(next.recurrenceUntil, isNull);
    expect(next.recurrenceDoneCount, 0);
    expect(next.recurrenceByWeekdays, isEmpty);
    // What the work is stays.
    expect(next.contextId, 'phone');
    expect(next.timeEstimateMinutes, 30);
  });

  test('restoring puts the whole schedule back', () {
    final restored = restoreSchedule(
      unscheduleCalendarItem(scheduled),
      scheduled,
    );

    expect(restored.status, ItemStatus.calendar);
    expect(restored.dueAt, DateTime(2026, 12, 9));
    expect(restored.isAllDay, isTrue);
    expect(restored.isAppointment, isTrue);
    expect(restored.recurrence, Recurrence.weekly);
    expect(restored.recurrenceInterval, 2);
    expect(restored.recurrenceUntil, DateTime(2027, 6, 1));
    expect(restored.recurrenceDoneCount, 3);
    expect(restored.recurrenceByWeekdays, [3]);
  });

  test('restoring keeps edits made since', () {
    final edited = unscheduleCalendarItem(
      scheduled,
    ).copyWith(title: 'Call Sam about the lease', contextId: 'office');

    final restored = restoreSchedule(edited, scheduled);

    expect(restored.title, 'Call Sam about the lease');
    expect(restored.contextId, 'office');
    expect(restored.status, ItemStatus.calendar);
  });

  test('restoring a one-off item leaves it without a repeat', () {
    final oneOff = anItem(
      status: ItemStatus.calendar,
      dueAt: DateTime(2026, 12, 9, 10),
    );

    final restored = restoreSchedule(unscheduleCalendarItem(oneOff), oneOff);

    expect(restored.dueAt, DateTime(2026, 12, 9, 10));
    expect(restored.recurrence, isNull);
    expect(restored.isAllDay, isFalse);
  });
}
