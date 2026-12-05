import 'package:cleartray/domain/calendar_slot.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/item_invariants.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final created = DateTime(2026, 5, 1);
  Item calendar(DateTime due, {int? minutes, bool allDay = false}) => Item(
    id: 'c',
    title: 'Workshop',
    status: ItemStatus.calendar,
    dueAt: due,
    timeEstimateMinutes: minutes,
    isAllDay: allDay,
    createdAt: created,
    updatedAt: created,
  );

  group('calendarSlotEnd', () {
    final start = DateTime(2026, 5, 20, 10);

    test('a timed item lasts its time estimate', () {
      expect(
        calendarSlotEnd(calendar(start, minutes: 180)),
        DateTime(2026, 5, 20, 13),
      );
    });

    test('without an estimate it lasts one hour', () {
      expect(calendarSlotEnd(calendar(start)), DateTime(2026, 5, 20, 11));
      expect(
        calendarSlotEnd(calendar(start, minutes: 0)),
        DateTime(2026, 5, 20, 11),
      );
    });

    test(
      'an all-day item ends at the next midnight, ignoring the estimate',
      () {
        expect(
          calendarSlotEnd(
            calendar(DateTime(2026, 5, 20), minutes: 30, allDay: true),
          ),
          DateTime(2026, 5, 21),
        );
      },
    );

    test('an item without a date has no slot', () {
      expect(
        calendarSlotEnd(calendar(start).copyWith(clearDueAt: true)),
        isNull,
      );
    });
  });

  group('all-day invariants', () {
    test('an all-day Calendar item is kept at local midnight', () {
      final saved = enforceItemInvariants(
        calendar(DateTime(2026, 5, 20, 15, 30), allDay: true),
      );
      expect(saved.dueAt, DateTime(2026, 5, 20));
    });

    test('the flag is dormant off Calendar: a deadline keeps its time', () {
      final action = calendar(
        DateTime(2026, 5, 20, 15, 30),
        allDay: true,
      ).copyWith(status: ItemStatus.nextAction);
      expect(
        enforceItemInvariants(action).dueAt,
        DateTime(2026, 5, 20, 15, 30),
      );
      expect(isAllDayCalendarItem(action), isFalse);
    });

    test('filing to Calendar with a picked time makes a timed slot', () {
      final action = calendar(
        DateTime(2026, 5, 20),
        allDay: true,
      ).copyWith(status: ItemStatus.nextAction);
      final filed = changeItemStatus(
        action,
        ItemStatus.calendar,
        dueAt: DateTime(2026, 5, 21, 14),
      );
      expect(filed.isAllDay, isFalse);
      expect(filed.dueAt, DateTime(2026, 5, 21, 14));
    });

    test('filing to Calendar on its existing date keeps All day', () {
      final someday = calendar(
        DateTime(2026, 5, 20),
        allDay: true,
      ).copyWith(status: ItemStatus.someday);
      final filed = changeItemStatus(someday, ItemStatus.calendar);
      expect(isAllDayCalendarItem(filed), isTrue);
    });
  });
}
