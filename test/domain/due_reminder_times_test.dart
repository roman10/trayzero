import 'package:cleartray/domain/due_reminder_times.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Item item(
    DateTime? dueAt, {
    ItemStatus status = ItemStatus.nextAction,
    bool? dateOnly,
    bool allDay = false,
  }) => Item(
    id: 'i',
    title: 'i',
    status: status,
    dueAt: dueAt,
    dueDateOnly: dateOnly,
    isAllDay: allDay,
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
  );

  ({DateTime due, DateTime? soon})? times(Item i, {int lead = 60}) =>
      dueReminderTimes(i, leadTimeMinutes: lead, morningMinutes: 8 * 60 + 30);

  test('no due date, no reminders', () {
    expect(times(item(null)), isNull);
  });

  test('a due time reminds then, and the lead ahead of it', () {
    final due = DateTime(2026, 12, 24, 15);
    expect(times(item(due)), (due: due, soon: DateTime(2026, 12, 24, 14)));
    expect(times(item(due), lead: 1440), (
      due: due,
      soon: due.subtract(const Duration(days: 1)),
    ));
    expect(times(item(due), lead: 0), (due: due, soon: null));
  });

  test('a time of 12:00 AM is a time', () {
    final due = DateTime(2026, 12, 24);
    expect(times(item(due, dateOnly: false)), (
      due: due,
      soon: DateTime(2026, 12, 23, 23),
    ));
  });

  for (final (name, day) in [
    ('a due day', item(DateTime(2026, 12, 24), dateOnly: true)),
    (
      'an all-day Calendar item',
      item(DateTime(2026, 12, 24), status: ItemStatus.calendar, allDay: true),
    ),
  ]) {
    test('$name reminds in the morning; only a lead of days adds Soon', () {
      final morning = DateTime(2026, 12, 24, 8, 30);
      for (final lead in [0, 10, 60, 1439]) {
        expect(times(day, lead: lead), (due: morning, soon: null));
      }
      expect(times(day, lead: 1440), (
        due: morning,
        soon: DateTime(2026, 12, 23, 8, 30),
      ));
      expect(
        times(day, lead: 3 * 1440 + 60)!.soon,
        DateTime(2026, 12, 21, 8, 30),
      );
    });
  }

  // Clocks change on these days in New York, where the suite is also run.
  for (final day in [DateTime(2026, 11, 1), DateTime(2027, 3, 14)]) {
    test('the hour holds across a clock change on $day', () {
      for (final due in [day, DateTime(day.year, day.month, day.day + 1)]) {
        final at = times(item(due, dateOnly: true), lead: 1440)!;
        expect((at.due.hour, at.due.minute), (8, 30));
        expect((at.soon!.hour, at.soon!.minute), (8, 30));
        expect(
          DateTime(at.soon!.year, at.soon!.month, at.soon!.day + 1),
          DateTime(due.year, due.month, due.day),
        );
      }
    });
  }
}
