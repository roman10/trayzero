import 'package:cleartray/core/calendar_gateway.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/recurrence/recurrence_policy.dart';
import 'package:cleartray/application/calendar_sync_service.dart';
import 'package:cleartray/data/repositories/calendar_mirror_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

class _CalendarGatewayWithUpsertHook extends FakeCalendarGateway {
  Future<void> Function()? afterUpsert;

  @override
  Future<String?> upsertEvent(CalendarEventDraft draft) async {
    final eventId = await super.upsertEvent(draft);
    await afterUpsert?.call();
    return eventId;
  }
}

void main() {
  late AppDatabase db;
  late ItemRepository repo;
  late FakeCalendarGateway gateway;
  late CalendarSyncService svc;

  final now = DateTime(2026, 5, 14, 9);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = ItemRepository(db, FakeClock(now));
    gateway = FakeCalendarGateway();
    svc = CalendarSyncService(repo, FakeClock(now), gateway,
      mirrors: CalendarMirrorRepository(db));
  });

  tearDown(() async => db.close());

  Future<void> seed(Item item) => repo.upsert(item);

  // Only hard-landscape (status == calendar) items mirror to the OS calendar,
  // so the default status here is calendar.
  Item dated(String id,
          {DateTime? due, ItemStatus status = ItemStatus.calendar}) =>
      Item(
        id: id,
        title: 'Task $id',
        status: status,
        dueAt: due ?? now.add(const Duration(days: 1)),
        createdAt: now,
        updatedAt: now,
      );

  group('mirrorOut', () {
    test('creates an event and stores the assigned id on the item',
        () async {
      await seed(dated('a'));

      final r = await svc.mirrorOut(calendarId: 'cal-1');

      expect(r.written, 1);
      expect(r.removed, 0);
      expect(gateway.events, hasLength(1));
      final stored = (await repo.getById('a'))!.calendarEventId;
      expect(stored, isNotNull);
      expect(gateway.events.containsKey(stored), isTrue);
      expect(gateway.events[stored]!.title, '[Trayzero] Task a');
    });

    test('the time estimate sets the event length; none means one hour',
        () async {
      final start = now.add(const Duration(days: 1));
      await seed(dated('workshop', due: start)
          .copyWith(timeEstimateMinutes: 180));
      await seed(dated('call', due: start));

      await svc.mirrorOut(calendarId: 'cal-1');

      CalendarEventDraft eventOf(String id) =>
          gateway.events.values.singleWhere((e) => e.title.endsWith(id));
      expect(eventOf('workshop').end, start.add(const Duration(hours: 3)));
      expect(eventOf('workshop').allDay, isFalse);
      expect(eventOf('call').end, start.add(const Duration(hours: 1)));
    });

    test('an all-day item is published as an all-day event', () async {
      await seed(dated('holiday', due: DateTime(2026, 5, 20))
          .copyWith(isAllDay: true, timeEstimateMinutes: 30));

      await svc.mirrorOut(calendarId: 'cal-1');

      final event = gateway.events.values.single;
      expect(event.allDay, isTrue);
      expect(event.start, DateTime(2026, 5, 20));
      expect(event.end, DateTime(2026, 5, 21));
    });

    test('is idempotent: a second run updates the same event, no duplicate',
        () async {
      await seed(dated('a'));
      await svc.mirrorOut(calendarId: 'cal-1');
      final firstId = (await repo.getById('a'))!.calendarEventId;

      final r = await svc.mirrorOut(calendarId: 'cal-1');

      expect(r.written, 1);
      expect(gateway.events, hasLength(1));
      expect((await repo.getById('a'))!.calendarEventId, firstId);
      expect(gateway.events.keys.single, firstId);
    });

    test('a dated next-action is not mirrored (only calendar items are)',
        () async {
      await seed(dated('soft', status: ItemStatus.nextAction));

      final r = await svc.mirrorOut(calendarId: 'cal-1');

      expect(r.written, 0);
      expect(gateway.events, isEmpty);
      expect((await repo.getById('soft'))!.calendarEventId, isNull);
    });

    test('items without a due date are not mirrored', () async {
      await seed(Item(
        id: 'a',
        title: 'No due',
        status: ItemStatus.nextAction,
        createdAt: now,
        updatedAt: now,
      ));

      final r = await svc.mirrorOut(calendarId: 'cal-1');

      expect(r.written, 0);
      expect(gateway.events, isEmpty);
    });

    test('deletes the event and clears the id when the item is completed',
        () async {
      await seed(dated('a'));
      await svc.mirrorOut(calendarId: 'cal-1');
      final eventId = (await repo.getById('a'))!.calendarEventId!;

      await repo.markCompleted('a', now);
      final r = await svc.mirrorOut(calendarId: 'cal-1');

      expect(r.written, 0);
      expect(r.removed, 1);
      expect(gateway.deleted, contains(eventId));
      expect(gateway.events, isEmpty);
      expect((await repo.getById('a'))!.calendarEventId, isNull);
    });

    test('keeps the event of an appointment that took place (ADR 0016)',
        () async {
      final clock = FakeClock(now);
      final svc = CalendarSyncService(repo, clock, gateway,
          mirrors: CalendarMirrorRepository(db));
      final start = now.add(const Duration(hours: 1));
      await seed(dated('dentist', due: start).copyWith(isAppointment: true));
      await svc.mirrorOut(calendarId: 'cal-1');
      final eventId = (await repo.getById('dentist'))!.calendarEventId!;

      clock.advance(const Duration(hours: 3));
      await repo.markCompleted('dentist', start.add(const Duration(hours: 1)));
      final r = await svc.mirrorOut(calendarId: 'cal-1');

      expect(r.removed, 0);
      expect(r.pendingRemovals, 0);
      expect(gateway.deleted, isEmpty);
      expect(gateway.events.keys, [eventId]);
      expect((await repo.getById('dentist'))!.calendarEventId, isNull);
      // Released: removing owned events on disconnect leaves it alone.
      await svc.removeOwned(calendarId: 'cal-1');
      expect(gateway.events.keys, [eventId]);
    });

    test('an ended appointment awaiting completion keeps its event untouched',
        () async {
      final clock = FakeClock(now);
      final svc = CalendarSyncService(repo, clock, gateway,
          mirrors: CalendarMirrorRepository(db));
      final start = now.add(const Duration(hours: 1));
      await seed(dated('dentist', due: start).copyWith(isAppointment: true));
      await svc.mirrorOut(calendarId: 'cal-1');
      final eventId = (await repo.getById('dentist'))!.calendarEventId!;

      clock.advance(const Duration(hours: 3));
      final r = await svc.mirrorOut(calendarId: 'cal-1');

      expect(r.written, 0);
      expect(r.removed, 0);
      expect(gateway.events.keys, [eventId]);
      expect((await repo.getById('dentist'))!.calendarEventId, eventId);
    });

    test('a reopened past appointment is not published again', () async {
      await seed(
        dated('old', due: now.subtract(const Duration(days: 2)))
            .copyWith(isAppointment: true),
      );
      final r = await svc.mirrorOut(calendarId: 'cal-1');
      expect(r.written, 0);
      expect(gateway.events, isEmpty);
    });

    test('removes the event of an appointment completed before it started',
        () async {
      await seed(dated('cancelled').copyWith(isAppointment: true));
      await svc.mirrorOut(calendarId: 'cal-1');
      final eventId = (await repo.getById('cancelled'))!.calendarEventId!;

      await repo.markCompleted('cancelled', now);
      final r = await svc.mirrorOut(calendarId: 'cal-1');

      expect(r.removed, 1);
      expect(gateway.deleted, contains(eventId));
    });

    test('does not mirror items that were imported from the calendar',
        () async {
      gateway.importable = [
        CalendarEventView(
            id: 'e1',
            title: 'Dentist #gtd',
            start: now.add(const Duration(days: 2))),
      ];
      await svc.importIn(calendarId: 'cal-1');

      final r = await svc.mirrorOut(calendarId: 'cal-1');

      expect(r.written, 0);
      expect(gateway.events, isEmpty);
      expect((await repo.getById('cal-e1'))!.calendarEventId, isNull);
    });

    test('deletes the event when the due date is cleared', () async {
      await seed(dated('a'));
      await svc.mirrorOut(calendarId: 'cal-1');

      final item = await repo.getById('a');
      await repo.upsert(item!.copyWith(clearDueAt: true));
      final r = await svc.mirrorOut(calendarId: 'cal-1');

      expect(r.removed, 1);
      expect(gateway.events, isEmpty);
      expect((await repo.getById('a'))!.calendarEventId, isNull);
    });
  });

  group('importIn', () {
    test('imports only #gtd-tagged events, stripping the tag', () async {
      gateway.importable = [
        CalendarEventView(
            id: 'e1',
            title: 'Dentist #gtd',
            start: now.add(const Duration(days: 2))),
        const CalendarEventView(id: 'e2', title: 'Lunch with Sam'),
      ];

      final n = await svc.importIn(calendarId: 'cal-1');

      expect(n, 1);
      final imported = await repo.getById('cal-e1');
      expect(imported, isNotNull);
      expect(imported!.title, 'Dentist');
      expect(imported.status, ItemStatus.calendar);
    });

    test('an imported event keeps its length and all-day day', () async {
      final start = now.add(const Duration(days: 2));
      gateway.importable = [
        CalendarEventView(
          id: 'w',
          title: 'Workshop #gtd',
          start: start,
          end: start.add(const Duration(hours: 3)),
        ),
        CalendarEventView(
          id: 'c',
          title: 'Call #gtd',
          start: start,
          end: start.add(const Duration(hours: 1)),
        ),
        CalendarEventView(
          id: 'h',
          title: 'Holiday #gtd',
          start: DateTime(2026, 5, 25),
          end: DateTime(2026, 5, 25),
          allDay: true,
        ),
      ];

      await svc.importIn(calendarId: 'cal-1');

      expect((await repo.getById('cal-w'))!.timeEstimateMinutes, 180);
      // One hour is the default slot: no estimate chip to add.
      expect((await repo.getById('cal-c'))!.timeEstimateMinutes, isNull);
      final holiday = (await repo.getById('cal-h'))!;
      expect(holiday.isAllDay, isTrue);
      expect(holiday.dueAt, DateTime(2026, 5, 25));
      expect(holiday.timeEstimateMinutes, isNull);
    });

    test('is idempotent on the event id', () async {
      gateway.importable = [
        const CalendarEventView(id: 'e1', title: '#gtd Review'),
      ];

      expect(await svc.importIn(calendarId: 'cal-1'), 1);
      expect(await svc.importIn(calendarId: 'cal-1'), 0);
    });
  });

  group('recurring mirror', () {
    Item recurring(String id) => Item(
          id: id,
          title: 'Standup',
          status: ItemStatus.calendar,
          dueAt: now.add(const Duration(days: 1)),
          createdAt: now,
          updatedAt: now,
          recurrence: Recurrence.weekly,
          recurrenceByWeekdays: const [1, 3, 5],
        );

    test('mirrors a recurring item as one event carrying the rule',
        () async {
      await seed(recurring('r'));

      final res = await svc.mirrorOut(calendarId: 'cal-1');

      expect(res.written, 1);
      expect(gateway.events, hasLength(1));
      final rec = gateway.events.values.single.recurrence;
      expect(rec, isNotNull);
      expect(rec!.frequency, CalendarFrequency.weekly);
      expect(rec.byWeekdays, const [1, 3, 5]);
    });

    test('completing an instance keeps the same series, not a duplicate',
        () async {
      await seed(recurring('r'));
      await svc.mirrorOut(calendarId: 'cal-1');
      final eventId = (await repo.getById('r'))!.calendarEventId;
      expect(eventId, isNotNull);

      // Simulate CompleteItem: mark done + spawn the successor, which
      // carries the calendar series id forward.
      final original = (await repo.getById('r'))!;
      await repo.markCompleted('r', now);
      final next =
          nextRecurrenceOf(original, completedAt: now, newId: 'r2')!;
      expect(next.calendarEventId, eventId);
      await repo.upsert(next);

      final res = await svc.mirrorOut(calendarId: 'cal-1');

      expect(res.removed, 0, reason: 'the live series must survive');
      expect(gateway.deleted, isEmpty);
      expect(gateway.events, hasLength(1));
      expect(gateway.events.containsKey(eventId), isTrue);
      // Ownership moved from the completed instance to its successor.
      expect((await repo.getById('r'))!.calendarEventId, isNull);
      expect((await repo.getById('r2'))!.calendarEventId, eventId);
    });

    test('a late completion moves the same series to the next open date',
        () async {
      final start = DateTime(now.year, now.month, now.day - 9, 0, 1);
      await seed(recurring('r').copyWith(
        dueAt: start,
        recurrence: Recurrence.daily,
        recurrenceByWeekdays: const [],
        recurrenceCount: 5,
      ));
      await svc.mirrorOut(calendarId: 'cal-1');
      final original = (await repo.getById('r'))!;
      await repo.markCompleted('r', now);
      await repo.upsert(
          nextRecurrenceOf(original, completedAt: now, newId: 'r2')!);

      await svc.mirrorOut(calendarId: 'cal-1');

      expect(gateway.deleted, isEmpty);
      final event = gateway.events[original.calendarEventId]!;
      expect(gateway.events, hasLength(1));
      expect(event.start, DateTime(now.year, now.month, now.day + 1, 0, 1));
      // One done; the skipped days did not use up the count.
      expect(event.recurrence!.count, 4);
    });

    test('cleanup finds a successor created during the native write', () async {
      final hookedGateway = _CalendarGatewayWithUpsertHook();
      final mirrors = CalendarMirrorRepository(db);
      final service = CalendarSyncService(
        repo,
        FakeClock(now),
        hookedGateway,
        mirrors: mirrors,
      );
      await seed(recurring('r'));
      await service.mirrorOut(calendarId: 'cal-1');
      final original = (await repo.getById('r'))!;
      final eventId = original.calendarEventId;
      hookedGateway.afterUpsert = () async {
        await db.transaction(() async {
          await repo.markCompleted('r', now);
          await repo.upsert(
            nextRecurrenceOf(original, completedAt: now, newId: 'r2')!,
          );
        });
      };

      final result = await service.mirrorOut(calendarId: 'cal-1');

      expect(result.written, 1);
      expect(result.removed, 0);
      expect(hookedGateway.deleted, isEmpty);
      expect((await mirrors.all()).single.itemId, 'r2');
      expect((await repo.getById('r'))!.calendarEventId, isNull);
      expect((await repo.getById('r2'))!.calendarEventId, eventId);
    });

    test('a non-recurring completed item still has its event removed',
        () async {
      await seed(dated('one-off'));
      await svc.mirrorOut(calendarId: 'cal-1');
      final eventId = (await repo.getById('one-off'))!.calendarEventId!;
      await repo.markCompleted('one-off', now);

      final res = await svc.mirrorOut(calendarId: 'cal-1');

      expect(res.removed, 1);
      expect(gateway.deleted, contains(eventId));
      expect(gateway.events, isEmpty);
    });
  });

  test('requestPermissions delegates to the gateway', () async {
    gateway.permissionGranted = false;
    expect(await svc.requestPermissions(), isFalse);
    gateway.permissionGranted = true;
    expect(await svc.requestPermissions(), isTrue);
  });
  test(
    'selected imports are scoped by source and occurrence, and never republished',
    () async {
      final first = CalendarEventView(
        id: 'series',
        title: 'Appointment',
        start: now,
      );
      final next = CalendarEventView(
        id: 'series',
        title: 'Appointment',
        start: now.add(const Duration(days: 7)),
      );
      gateway.importable = [first, next];
      expect(
        await svc.importSelected(
          calendarId: 'source-a',
          events: [first],
          toInbox: true,
        ),
        1,
      );
      expect(
        await svc.importSelected(
          calendarId: 'source-a',
          events: [first],
          toInbox: true,
        ),
        0,
      );
      expect(
        (await svc.importCandidates(calendarId: 'source-a')).single.start,
        next.start,
      );
      expect(
        await svc.importSelected(
          calendarId: 'source-b',
          events: [first],
          toInbox: false,
        ),
        1,
      );
      expect(
        (await repo.allActive()).map((i) => i.status),
        containsAll([ItemStatus.inbox, ItemStatus.calendar]),
      );
      expect((await svc.mirrorOut(calendarId: 'cal-1')).written, 0);
    },
  );

  test(
    'import picker excludes events owned by the publishing connection',
    () async {
      await seed(dated('owned'));
      await svc.mirrorOut(calendarId: 'cal-1');
      gateway.importable = [
        CalendarEventView(id: gateway.events.keys.single, title: 'Owned'),
        CalendarEventView(id: 'external', title: 'Other', start: now),
      ];
      expect(
        (await svc.importCandidates(calendarId: 'cal-1')).single.id,
        'external',
      );
    },
  );
}
