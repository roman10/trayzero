import 'package:cleartray/application/save_item.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  late AppDatabase db;
  late ItemRepository items;
  late FakeNotificationScheduler scheduler;
  late SaveItem saveItem;
  late FakeClock clock;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    clock = FakeClock(DateTime(2026, 5, 14, 12));
    items = ItemRepository(db, clock);
    scheduler = FakeNotificationScheduler();
    // Alarms from an earlier save of 'i1', so each cancel has one to clear.
    for (final salt in [1, 2, 3]) {
      scheduler.pending[notificationIdFor('i1', salt)] = null;
    }
    saveItem = SaveItem(items: items, scheduler: scheduler, clock: clock);
  });

  tearDown(() async => db.close());

  Item baseItem() => Item(
    id: 'i1',
    title: 'Email Alice',
    status: ItemStatus.nextAction,
    createdAt: DateTime(2026, 5, 14, 10),
    updatedAt: DateTime(2026, 5, 14, 10),
  );

  test('persists the item with updatedAt stamped from the clock', () async {
    final saved = await saveItem(baseItem());
    expect(saved.updatedAt, DateTime(2026, 5, 14, 12));
    final fetched = await items.getById('i1');
    expect(fetched?.title, 'Email Alice');
  });

  test('schedules a due reminder when dueAt is set', () async {
    final due = DateTime(2026, 5, 20, 9);
    // Only a calendar item carries a hard dueAt (Option A).
    await saveItem(
      baseItem().copyWith(status: ItemStatus.calendar, dueAt: due),
    );
    expect(scheduler.scheduled, hasLength(1));
    expect(scheduler.scheduled.single.at, due);
    expect(scheduler.scheduled.single.title, contains('Email Alice'));
  });

  test('schedules a defer reminder when deferUntil is set', () async {
    final defer = DateTime(2026, 5, 17, 8);
    await saveItem(baseItem().copyWith(deferUntil: defer));
    expect(scheduler.scheduled, hasLength(1));
    expect(scheduler.scheduled.single.at, defer);
    expect(scheduler.scheduled.single.title, startsWith('Ready'));
  });

  test('a start-of-day defer nudges at the configured surface hour', () async {
    final surfaceSaver = SaveItem(
      items: items,
      scheduler: scheduler,
      clock: clock,
      deferSurfaceMinutes: 540, // 09:00
    );
    await surfaceSaver(baseItem().copyWith(deferUntil: DateTime(2026, 5, 18)));
    expect(scheduler.scheduled.single.at, DateTime(2026, 5, 18, 9));
    expect(scheduler.scheduled.single.title, startsWith('Ready'));
  });

  test('an explicit-time defer is left at that exact time', () async {
    final surfaceSaver = SaveItem(
      items: items,
      scheduler: scheduler,
      clock: clock,
      deferSurfaceMinutes: 540,
    );
    final defer = DateTime(2026, 5, 18, 14, 30);
    await surfaceSaver(baseItem().copyWith(deferUntil: defer));
    expect(scheduler.scheduled.single.at, defer);
  });

  test('cancels obsolete reminders when dates are cleared', () async {
    await saveItem(baseItem());
    expect(scheduler.cancelled, hasLength(3)); // due id + defer id + soon id
  });

  test(
    'Next Action persists both dates and arms their own reminders',
    () async {
      final deadline = DateTime(2026, 5, 20, 9);
      final start = DateTime(2026, 5, 18, 8);
      final saved = await saveItem(
        baseItem().copyWith(dueAt: deadline, deferUntil: start),
      );
      expect(saved.dueAt, deadline);
      expect((await items.getById('i1'))!.dueAt, deadline);
      expect(
        scheduler.scheduled.map((s) => (s.id, s.at)),
        unorderedEquals([
          (notificationIdFor('i1', 1), deadline),
          (notificationIdFor('i1', 2), start),
        ]),
      );
    },
  );

  group('pre-due lead-time reminder', () {
    SaveItem withLead(int minutes) => SaveItem(
      items: items,
      scheduler: scheduler,
      clock: clock,
      leadTimeMinutes: minutes,
    );

    Item dated(DateTime due) =>
        baseItem().copyWith(status: ItemStatus.calendar, dueAt: due);

    test('schedules a "Soon" reminder at dueAt minus the lead time', () async {
      await withLead(60)(dated(DateTime(2026, 5, 20, 9)));
      final soon = scheduler.scheduled.firstWhere(
        (s) => s.title.startsWith('Soon'),
      );
      expect(soon.at, DateTime(2026, 5, 20, 8));
      expect(soon.id, notificationIdFor('i1', 3));
      // Due reminder still scheduled independently.
      expect(scheduler.scheduled.any((s) => s.title.startsWith('Due')), isTrue);
    });

    test(
      'lead time 0 schedules no "Soon" reminder and cancels its id',
      () async {
        await withLead(0)(dated(DateTime(2026, 5, 20, 9)));
        expect(
          scheduler.scheduled.any((s) => s.title.startsWith('Soon')),
          isFalse,
        );
        expect(scheduler.cancelled, contains(notificationIdFor('i1', 3)));
      },
    );

    test('skips "Soon" when the lead window has already passed but still '
        'schedules the due reminder', () async {
      // Clock is 2026-05-14 12:00; due is 2h out, lead is 1 day.
      await withLead(1440)(dated(DateTime(2026, 5, 14, 14)));
      expect(
        scheduler.scheduled.any((s) => s.title.startsWith('Soon')),
        isFalse,
      );
      expect(scheduler.scheduled.any((s) => s.title.startsWith('Due')), isTrue);
      expect(scheduler.cancelled, contains(notificationIdFor('i1', 3)));
    });

    test(
      'cancels the "Soon" id when dueAt is cleared even with lead set',
      () async {
        await withLead(60)(baseItem());
        expect(scheduler.cancelled, contains(notificationIdFor('i1', 3)));
      },
    );
  });
  group('stale in-memory copy (ADR 0007 follow-up)', () {
    test('saving an edit keeps a Today star made meanwhile', () async {
      await saveItem(baseItem());
      final stale = (await items.getById('i1'))!;
      final starredAt = DateTime(2026, 5, 14, 12, 30);
      await items.setFocusedAt({'i1': starredAt});

      await saveItem(stale.copyWith(title: 'Email Alice today'));

      final fetched = (await items.getById('i1'))!;
      expect(fetched.title, 'Email Alice today');
      expect(fetched.focusedAt, starredAt);
    });

    test('saving an edit keeps an unstar made meanwhile', () async {
      await saveItem(baseItem().copyWith(focusedAt: DateTime(2026, 5, 14, 9)));
      final stale = (await items.getById('i1'))!;
      expect(stale.focusedAt, isNotNull);
      await items.setFocusedAt({'i1': null});

      await saveItem(stale.copyWith(notes: 'agenda'));

      expect((await items.getById('i1'))!.focusedAt, isNull);
    });

    test('moving to Someday still clears focus', () async {
      await saveItem(baseItem());
      await items.setFocusedAt({'i1': DateTime(2026, 5, 14, 12, 30)});
      final stale = (await items.getById('i1'))!;

      await saveItem(stale.copyWith(status: ItemStatus.someday));

      expect((await items.getById('i1'))!.focusedAt, isNull);
    });
  });

  group('skips the reconcile when no reminder input changed', () {
    test(
      'editing only notes of an item without a due date does no scheduler work',
      () async {
        await saveItem(
          baseItem().copyWith(deferUntil: DateTime(2026, 5, 20, 8)),
        );
        scheduler.scheduled.clear();
        scheduler.cancelled.clear();
        await saveItem(
          baseItem().copyWith(
            deferUntil: DateTime(2026, 5, 20, 8),
            notes: 'new notes',
          ),
        );
        expect(scheduler.scheduled, isEmpty);
        expect(scheduler.cancelled, isEmpty);
        expect((await items.getById('i1'))!.notes, 'new notes');
      },
    );

    test('editing the due date reschedules', () async {
      final due = DateTime(2026, 5, 20, 9);
      final cal = baseItem().copyWith(status: ItemStatus.calendar, dueAt: due);
      await saveItem(cal);
      scheduler.scheduled.clear();
      await saveItem(cal.copyWith(dueAt: due.add(const Duration(hours: 1))));
      expect(scheduler.scheduled, isNotEmpty);
      expect(scheduler.scheduled.first.at, due.add(const Duration(hours: 1)));
    });

    test(
      'editing notes of a dated item refreshes the notification body',
      () async {
        final due = DateTime(2026, 5, 20, 9);
        final cal = baseItem().copyWith(
          status: ItemStatus.calendar,
          dueAt: due,
        );
        await saveItem(cal);
        scheduler.scheduled.clear();
        await saveItem(cal.copyWith(notes: 'bring the contract'));
        expect(scheduler.scheduled.single.body, 'bring the contract');
      },
    );

    test('editing context only does no scheduler work', () async {
      final due = DateTime(2026, 5, 20, 9);
      final cal = baseItem().copyWith(status: ItemStatus.calendar, dueAt: due);
      await saveItem(cal);
      scheduler.scheduled.clear();
      scheduler.cancelled.clear();
      await saveItem(cal.copyWith(timeEstimateMinutes: 30, isTwoMin: true));
      expect(scheduler.scheduled, isEmpty);
      expect(scheduler.cancelled, isEmpty);
    });

    test('a new item still reconciles', () async {
      await saveItem(baseItem().copyWith(deferUntil: DateTime(2026, 5, 20, 8)));
      expect(scheduler.scheduled, hasLength(1));
    });
  });
}
