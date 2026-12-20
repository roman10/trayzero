import 'package:cleartray/application/complete_item.dart';
import 'package:cleartray/application/complete_past_appointments.dart';
import 'package:cleartray/application/save_item.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/appointment.dart';
import 'package:cleartray/domain/calendar_slot.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  late AppDatabase db;
  late ItemRepository items;
  late FakeClock clock;
  late CompletePastAppointments run;

  final now = DateTime(2026, 12, 9, 9);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    clock = FakeClock(now);
    items = ItemRepository(db, clock);
    final scheduler = FakeNotificationScheduler();
    final saveItem = SaveItem(items: items, scheduler: scheduler, clock: clock);
    run = CompletePastAppointments(
      items: items,
      clock: clock,
      completeItem: CompleteItem(
        items: items,
        scheduler: scheduler,
        clock: clock,
        saveItem: saveItem,
      ),
    );
  });

  tearDown(() async => db.close());

  Item calendarItem(
    String id,
    DateTime due, {
    bool appointment = true,
    Recurrence? recurrence,
    int? minutes,
    bool allDay = false,
  }) => Item(
    id: id,
    title: 'Item $id',
    status: ItemStatus.calendar,
    dueAt: due,
    isAppointment: appointment,
    isAllDay: allDay,
    timeEstimateMinutes: minutes,
    recurrence: recurrence,
    createdAt: now.subtract(const Duration(days: 30)),
    updatedAt: now.subtract(const Duration(days: 30)),
  );

  test('completes an ended appointment, dated at its end', () async {
    final start = DateTime(2026, 12, 8, 10);
    await items.upsert(calendarItem('dentist', start));

    expect(await run(), 1);

    final done = (await items.getById('dentist'))!;
    expect(done.status, ItemStatus.done);
    expect(done.previousStatus, ItemStatus.calendar);
    expect(done.completedAt, start.add(defaultCalendarSlotLength));
    expect(isAttendedAppointment(done), isTrue);
  });

  test('leaves day-specific actions to turn overdue', () async {
    await items.upsert(
      calendarItem('call', DateTime(2026, 12, 8, 9), appointment: false),
    );

    expect(await run(), 0);
    expect((await items.getById('call'))!.status, ItemStatus.calendar);
  });

  test('waits until the one-hour slot has ended', () async {
    await items.upsert(
      calendarItem('now', now.subtract(const Duration(minutes: 30))),
    );
    await items.upsert(calendarItem('later', now.add(const Duration(days: 1))));

    expect(await run(), 0);

    clock.advance(const Duration(minutes: 31));
    expect(await run(), 1);
    expect((await items.getById('now'))!.status, ItemStatus.done);
    expect((await items.getById('later'))!.status, ItemStatus.calendar);
  });

  test('a time estimate sets how long the appointment lasts', () async {
    // A three-hour workshop that started two hours ago is still on.
    final start = now.subtract(const Duration(hours: 2));
    await items.upsert(calendarItem('workshop', start, minutes: 180));

    expect(await run(), 0);

    clock.advance(const Duration(hours: 1));
    expect(await run(), 1);
    final done = (await items.getById('workshop'))!;
    expect(done.completedAt, start.add(const Duration(hours: 3)));
  });

  test('an all-day appointment clears at the end of its day', () async {
    await items.upsert(
      calendarItem('holiday', DateTime(2026, 12, 9), allDay: true),
    );

    expect(await run(), 0, reason: 'still today');

    clock.setTo(DateTime(2026, 12, 10, 0, 1));
    expect(await run(), 1);
    final done = (await items.getById('holiday'))!;
    expect(done.completedAt, DateTime(2026, 12, 10));
    expect(isAttendedAppointment(done), isTrue);
  });

  test(
    'a repeating appointment catches up to its next future occurrence',
    () async {
      // Weekly on Mondays; last opened three weeks ago.
      await items.upsert(
        calendarItem(
          'standup',
          DateTime(2026, 11, 16, 10),
          recurrence: Recurrence.weekly,
        ),
      );

      expect(await run(), 4);

      final open = (await items.allActive())
          .where((i) => i.status == ItemStatus.calendar)
          .toList();
      expect(open, hasLength(1));
      expect(open.single.dueAt, DateTime(2026, 12, 14, 10));
      expect(open.single.isAppointment, isTrue);
    },
  );

  test('a missed series is completed once per occurrence, whatever its '
      'length', () async {
    // Each lasts 26 hours, so it ends after the next one has started.
    await items.upsert(
      calendarItem(
        'shift',
        DateTime(2026, 12, 4, 8),
        recurrence: Recurrence.daily,
        minutes: 26 * 60,
      ).copyWith(recurrenceCount: 10),
    );

    // 4, 5, 6 and 7 December have ended by 9 December 09:00.
    expect(await run(), 4);

    final open = (await items.allActive()).single;
    expect(open.dueAt, DateTime(2026, 12, 8, 8));
    expect(open.recurrenceDoneCount, 4);
  });

  test(
    'the Weekly Review looks back at last week\'s done Calendar items',
    () async {
      await items.upsert(calendarItem('dentist', DateTime(2026, 12, 8, 10)));
      await items.upsert(calendarItem('old', DateTime(2026, 11, 20, 10)));
      await run();

      final past = await items
          .watchCompletedCalendar(from: DateTime(2026, 12, 2), to: now)
          .first;
      expect(past.map((i) => i.id), ['dentist']);
    },
  );

  test('an appointment completed before it started was not attended', () {
    final cancelled = calendarItem('x', DateTime(2026, 12, 10, 10)).copyWith(
      status: ItemStatus.done,
      previousStatus: ItemStatus.calendar,
      completedAt: DateTime(2026, 12, 9, 8),
    );
    expect(isAttendedAppointment(cancelled), isFalse);
  });
}
