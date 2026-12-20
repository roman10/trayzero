import 'package:cleartray/application/complete_item.dart';
import 'package:cleartray/application/save_item.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/recurrence/successor_id.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  late AppDatabase db;
  late ItemRepository items;
  late FakeNotificationScheduler scheduler;
  late FakeClock clock;
  late SaveItem saveItem;
  late CompleteItem completeItem;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    clock = FakeClock(DateTime(2026, 5, 14, 12));
    items = ItemRepository(db, clock);
    scheduler = FakeNotificationScheduler();
    saveItem = SaveItem(items: items, scheduler: scheduler, clock: clock);
    completeItem = CompleteItem(
      items: items,
      scheduler: scheduler,
      clock: clock,
      saveItem: saveItem,
    );
  });

  tearDown(() async => db.close());

  test('marks the item done and cancels its reminders', () async {
    await items.upsert(
      Item(
        id: 'i1',
        title: 'Buy milk',
        status: ItemStatus.nextAction,
        createdAt: DateTime(2026, 5, 14),
        updatedAt: DateTime(2026, 5, 14),
      ),
    );
    // Alarms armed by an earlier save of the item.
    for (final salt in [1, 2, 3]) {
      scheduler.pending[notificationIdFor('i1', salt)] = null;
    }
    await completeItem('i1');
    final fetched = await items.getById('i1');
    expect(fetched?.status, ItemStatus.done);
    expect(fetched?.completedAt, isNotNull);
    expect(scheduler.cancelled, hasLength(3)); // due + defer + soon ids
    expect(scheduler.pending, isEmpty);
    expect(scheduler.cancelled, contains(notificationIdFor('i1', 3)));
  });

  test('non-recurring items leave the active list', () async {
    await items.upsert(
      Item(
        id: 'i1',
        title: 'Once',
        status: ItemStatus.nextAction,
        createdAt: DateTime(2026, 5, 14),
        updatedAt: DateTime(2026, 5, 14),
      ),
    );
    await completeItem('i1');
    final active = await items.allActive();
    expect(active, isEmpty);
  });

  test('a retained project capture cannot complete or spawn a recurrence', () async {
    final now = clock.now();
    await items.upsert(
      Item(
        id: 'i1',
        title: 'Plan the offsite',
        status: ItemStatus.project,
        dueAt: now,
        recurrence: Recurrence.weekly,
        createdAt: now,
        updatedAt: now,
      ),
    );

    expect(await completeItem.complete('i1'), isNull);
    expect((await items.getById('i1'))?.status, ItemStatus.project);
    expect(await items.getById('next-1'), isNull);
  });

  test('recurring items spawn a fresh instance with advanced dates', () async {
    // A recurring next action is anchored on `deferUntil` (Option A: it
    // never carries a hard `dueAt`); the tickler advances on rollover.
    await items.upsert(
      Item(
        id: 'i1',
        title: 'Water plants',
        status: ItemStatus.nextAction,
        recurrence: Recurrence.weekly,
        deferUntil: DateTime(2026, 5, 14),
        createdAt: DateTime(2026, 5, 14),
        updatedAt: DateTime(2026, 5, 14),
      ),
    );
    await completeItem('i1');
    final active = await items.allActive();
    expect(active.length, 1);
    expect(active.single.id, isNot('i1'));
    expect(active.single.dueAt, isNull);
    expect(active.single.deferUntil, DateTime(2026, 5, 21));
    expect(active.single.recurrence, Recurrence.weekly);
  });

  test('returns the spawned recurrence id, null otherwise', () async {
    await items.upsert(
      Item(
        id: 'plain',
        title: 'Once',
        status: ItemStatus.nextAction,
        createdAt: DateTime(2026, 5, 14),
        updatedAt: DateTime(2026, 5, 14),
      ),
    );
    expect(await completeItem('plain'), isNull);

    await items.upsert(
      Item(
        id: 'rec',
        title: 'Water plants',
        status: ItemStatus.nextAction,
        recurrence: Recurrence.weekly,
        deferUntil: DateTime(2026, 5, 14),
        createdAt: DateTime(2026, 5, 14),
        updatedAt: DateTime(2026, 5, 14),
      ),
    );
    final spawned = await completeItem('rec');
    expect(spawned, isNotNull);
    expect((await items.allActive()).single.id, spawned);
  });

  test(
    'recurring rollover schedules the spawned occurrence reminder',
    () async {
      await items.upsert(
        Item(
          id: 'rec',
          title: 'Water plants',
          status: ItemStatus.nextAction,
          recurrence: Recurrence.weekly,
          deferUntil: DateTime(2026, 5, 14),
          createdAt: DateTime(2026, 5, 14),
          updatedAt: DateTime(2026, 5, 14),
        ),
      );
      final spawned = await completeItem('rec');
      // The whole point of routing through SaveItem: the next occurrence's
      // "Ready:" reminder is armed, so a recurring task notifies on every
      // occurrence, not just the first. (No-time defer → 09:00.)
      final ready = scheduler.scheduled
          .where((s) => s.id == notificationIdFor(spawned!, 2))
          .toList();
      expect(ready, hasLength(1));
      expect(ready.single.at, DateTime(2026, 5, 21, 9));
    },
  );

  test(
    'UndoComplete deletes the spawned instance and restores prior status',
    () async {
      final undo = UndoComplete(
        items: items,
        saveItem: saveItem,
      );
      await items.upsert(
        Item(
          id: 'rec',
          title: 'Water plants',
          status: ItemStatus.waiting,
          recurrence: Recurrence.weekly,
          dueAt: DateTime(2026, 5, 14),
          createdAt: DateTime(2026, 5, 14),
          updatedAt: DateTime(2026, 5, 14),
        ),
      );
      final spawned = await completeItem('rec');
      await undo('rec', spawnedRecurrenceId: spawned);

      final original = await items.getById('rec');
      expect(original?.status, ItemStatus.waiting);
      expect(original?.completedAt, isNull);
      final sid = spawned!;
      expect(await items.getById(sid), isNull);
      // Undo must also tear down the spawned occurrence's reminders, or they'd
      // fire for a row that no longer exists.
      // Only reminders that exist need a cancel (NotificationCanceller).
      expect(
        scheduler.scheduled.map((r) => r.id),
        contains(notificationIdFor(sid, 1)),
      );
      expect(scheduler.cancelled, contains(notificationIdFor(sid, 1)));
      for (final salt in [1, 2, 3]) {
        expect(scheduler.pending, isNot(contains(notificationIdFor(sid, salt))));
      }
    },
  );

  test(
    'UndoComplete re-arms reminders for the restored original item',
    () async {
      final undo = UndoComplete(
        items: items,
        saveItem: saveItem,
      );
      final due = DateTime(2026, 5, 20, 10);
      await items.upsert(
        Item(
          id: 'due',
          title: 'File taxes',
          status: ItemStatus.calendar,
          dueAt: due,
          createdAt: DateTime(2026, 5, 14),
          updatedAt: DateTime(2026, 5, 14),
        ),
      );

      await completeItem('due');
      scheduler.scheduled.clear();
      await undo('due');

      final original = await items.getById('due');
      expect(original?.status, ItemStatus.calendar);
      expect(original?.completedAt, isNull);
      final dueReminder = scheduler.scheduled.singleWhere(
        (s) => s.id == notificationIdFor('due', 1),
      );
      expect(dueReminder.at, due);
      expect(dueReminder.title, 'Due: File taxes');
    },
  );

  test(
    'overlapping completion through separate use cases creates one successor',
    () async {
      await items.upsert(
        Item(
          id: 'rec',
          title: 'Repeat',
          status: ItemStatus.nextAction,
          recurrence: Recurrence.weekly,
          deferUntil: clock.now(),
          createdAt: clock.now(),
          updatedAt: clock.now(),
        ),
      );
      final otherItems = ItemRepository(db, clock);
      final other = CompleteItem(
        items: otherItems,
        scheduler: scheduler,
        clock: clock,
        saveItem: SaveItem(
          items: otherItems,
          scheduler: scheduler,
          clock: clock,
        ),
      );
      final results = await Future.wait([completeItem('rec'), other('rec')]);
      expect(results.whereType<String>(), hasLength(1));
      expect(await items.allActive(), hasLength(1));
      expect(
        (await items.getById('rec'))!.previousStatus,
        ItemStatus.nextAction,
      );
      expect(scheduler.scheduled, hasLength(1));
    },
  );

  test(
    'completion and successor roll back together when persistence fails',
    () async {
      await items.upsert(
        Item(
          id: 'rec',
          title: 'Repeat',
          status: ItemStatus.nextAction,
          recurrence: Recurrence.weekly,
          deferUntil: clock.now(),
          createdAt: clock.now(),
          updatedAt: clock.now(),
        ),
      );
      await db.customStatement(
        '''CREATE TRIGGER fail_successor BEFORE INSERT ON items
      WHEN NEW.id != 'rec' BEGIN SELECT RAISE(ABORT, 'failed successor'); END''',
      );
      await expectLater(completeItem('rec'), throwsA(isA<Exception>()));
      expect((await items.getById('rec'))!.status, ItemStatus.nextAction);
      expect(await items.allActive(), hasLength(1));
      expect(scheduler.cancelled, isEmpty);
      await db.customStatement('DROP TRIGGER fail_successor');
      expect(await completeItem('rec'), isNotNull);
    },
  );

  test('completing an already-done recurring item is a no-op', () async {
    // Two reminders for the same item (Soon: + Due:) can both fire
    // while the app is dead; the journal drain replays the two Done
    // taps sequentially. Without the idempotency guard the second
    // call's `nextRecurrenceOf` would re-spawn a successor because
    // the rollover function only checks the rule, not the row state.
    await items.upsert(
      Item(
        id: 'rec',
        title: 'Water plants',
        status: ItemStatus.nextAction,
        recurrence: Recurrence.weekly,
        deferUntil: DateTime(2026, 5, 14),
        createdAt: DateTime(2026, 5, 14),
        updatedAt: DateTime(2026, 5, 14),
      ),
    );

    final firstSpawned = await completeItem('rec');
    final secondSpawned = await completeItem('rec');

    expect(firstSpawned, isNotNull);
    expect(
      secondSpawned,
      isNull,
      reason: 'second completion on an already-done row must not spawn',
    );
    final active = await items.allActive();
    expect(
      active,
      hasLength(1),
      reason: 'exactly one successor — not two siblings',
    );
    expect(active.single.id, firstSpawned);
  });

  test(
    'completing an already-done non-recurring item preserves completion',
    () async {
      await items.upsert(
        Item(
          id: 'i1',
          title: 'Once',
          status: ItemStatus.waiting,
          createdAt: DateTime(2026, 5, 14),
          updatedAt: DateTime(2026, 5, 14),
        ),
      );
      await completeItem('i1');
      final firstPass = await items.getById('i1');

      // Advance the clock so a re-stamp would be detectable.
      clock.advance(const Duration(hours: 3));
      await completeItem('i1');
      final secondPass = await items.getById('i1');

      expect(
        secondPass?.completedAt,
        firstPass?.completedAt,
        reason: 'idempotent: do not bump completedAt on a re-done row',
      );
      expect(
        secondPass?.previousStatus,
        firstPass?.previousStatus,
        reason: 'previousStatus must remain the status we completed *from*',
      );
    },
  );

  test(
    'ReopenItem restores status but leaves the recurrence instance',
    () async {
      final reopen = ReopenItem(items: items, saveItem: saveItem);
      await items.upsert(
        Item(
          id: 'rec',
          title: 'Water plants',
          status: ItemStatus.nextAction,
          recurrence: Recurrence.weekly,
          deferUntil: DateTime(2026, 5, 14),
          createdAt: DateTime(2026, 5, 14),
          updatedAt: DateTime(2026, 5, 14),
        ),
      );
      final spawned = await completeItem('rec');
      await reopen('rec');

      expect((await items.getById('rec'))?.status, ItemStatus.nextAction);
      expect(await items.getById(spawned!), isNotNull);
    },
  );

  test('ReopenItem re-arms reminders for future dated items', () async {
    final reopen = ReopenItem(items: items, saveItem: saveItem);
    await items.upsert(
      Item(
        id: 'defer',
        title: 'Call Alice',
        status: ItemStatus.nextAction,
        deferUntil: DateTime(2026, 5, 20),
        createdAt: DateTime(2026, 5, 14),
        updatedAt: DateTime(2026, 5, 14),
      ),
    );

    await completeItem('defer');
    scheduler.scheduled.clear();
    await reopen('defer');

    final original = await items.getById('defer');
    expect(original?.status, ItemStatus.nextAction);
    expect(original?.completedAt, isNull);
    final readyReminder = scheduler.scheduled.singleWhere(
      (s) => s.id == notificationIdFor('defer', 2),
    );
    expect(readyReminder.at, DateTime(2026, 5, 20, 9));
    expect(readyReminder.title, 'Ready: Call Alice');
  });

  test(
    'successor id is derived from the completed item, and completing again '
    'after a reopen keeps the existing successor',
    () async {
      final reopen = ReopenItem(items: items, saveItem: saveItem);
      await items.upsert(
        Item(
          id: 'rec',
          title: 'Water plants',
          status: ItemStatus.nextAction,
          recurrence: Recurrence.weekly,
          deferUntil: DateTime(2026, 5, 14),
          createdAt: DateTime(2026, 5, 14),
          updatedAt: DateTime(2026, 5, 14),
        ),
      );
      final spawned = await completeItem('rec');
      expect(spawned, recurrenceSuccessorId('rec'));
      final edited = (await items.getById(spawned!))!.copyWith(
        title: 'Water plants (balcony too)',
      );
      await items.upsert(edited);

      await reopen('rec');
      final again = await completeItem('rec');

      expect(again, isNull, reason: 'nothing new to undo');
      expect(await items.allActive(), hasLength(1));
      expect(
        (await items.getById(spawned))!.title,
        'Water plants (balcony too)',
      );
    },
  );

  test('a late daily task jumps past the missed days, a queued tap counts '
      'from the tap, and Undo restores the original', () async {
    final due = DateTime(2026, 5, 4, 8);
    final undo = UndoComplete(
      items: items,
      saveItem: saveItem,
    );
    await items.upsert(
      Item(
        id: 'pills',
        title: 'Pills',
        status: ItemStatus.calendar,
        dueAt: due,
        recurrence: Recurrence.daily,
        createdAt: DateTime(2026, 5),
        updatedAt: DateTime(2026, 5),
      ),
    );

    // Now is 14 May 12:00.
    for (final (at, next) in [
      (null, DateTime(2026, 5, 15, 8)),
      (DateTime(2026, 5, 12, 7), DateTime(2026, 5, 12, 8)),
    ]) {
      final spawned = await completeItem('pills', at: at);
      expect((await items.getById(spawned!))!.dueAt, next);

      await undo('pills', spawnedRecurrenceId: spawned);
      final open = (await items.allActive()).single;
      expect(open.id, 'pills');
      expect(open.dueAt, due);
      expect(open.recurrenceDoneCount, 0);
    }
  });

  test('a month-end series is stored with its day, and Undo then '
      'completing again gives the same occurrence', () async {
    clock.setTo(DateTime(2027, 1, 31, 10));
    final undo = UndoComplete(
      items: items,
      saveItem: saveItem,
    );
    await items.upsert(
      Item(
        id: 'rent',
        title: 'Rent',
        status: ItemStatus.calendar,
        dueAt: DateTime(2027, 1, 31, 9),
        deferUntil: DateTime(2027, 1, 31, 8),
        recurrence: Recurrence.monthly,
        createdAt: DateTime(2027),
        updatedAt: DateTime(2027),
      ),
    );

    final first = await completeItem('rent');
    await undo('rent', spawnedRecurrenceId: first);
    expect(await items.getById(first!), isNull);
    final february = (await items.getById((await completeItem('rent'))!))!;
    expect(february.id, first);
    expect(february.dueAt, DateTime(2027, 2, 28, 9));
    expect(february.deferUntil, DateTime(2027, 2, 28, 8));
    // Read back from the database.
    expect(february.recurrenceMonthDay, 31);

    clock.setTo(DateTime(2027, 2, 28, 10));
    final march = (await items.getById((await completeItem(february.id))!))!;
    expect(march.dueAt, DateTime(2027, 3, 31, 9));
    expect(march.deferUntil, DateTime(2027, 3, 31, 8));
  });

  test('the month day shares the monthly-weekday column, which older '
      'versions read as a plain day-of-month rule', () async {
    final now = DateTime(2027, 2, 28);
    // As written by this version, or carried by an older one.
    await db.into(db.items).insert(
      ItemsCompanion.insert(
        id: 'stored',
        title: 'Rent',
        status: const Value(ItemStatus.calendar),
        createdAt: now,
        updatedAt: now,
        dueAt: Value(now),
        recurrence: const Value(Recurrence.monthly),
        recurrenceMonthlyWeekday: const Value(3),
      ),
    );
    final stored = (await items.getById('stored'))!;
    expect(stored.recurrenceMonthDay, 31);
    expect(stored.recurrenceMonthlyWeekday, isNull);
    expect(stored.recurrenceRule!.monthlyMode, MonthlyMode.dayOfMonth);

    // An Nth-weekday rule keeps its weekday and has no month day.
    await items.upsert(
      stored.copyWith(recurrenceMonthlyWeek: -1, recurrenceMonthlyWeekday: 5),
    );
    final row = await (db.select(db.items)
          ..where((t) => t.id.equals('stored')))
        .getSingle();
    expect(row.recurrenceMonthlyWeekday, 5);
    final nth = (await items.getById('stored'))!;
    expect(nth.recurrenceMonthDay, isNull);
    expect(nth.recurrenceMonthlyWeekday, 5);

    // Written back as the column value an older version keeps.
    await items.upsert(
      nth.copyWith(clearRecurrenceMonthlyNth: true, recurrenceMonthDay: 30),
    );
    final again = await (db.select(db.items)
          ..where((t) => t.id.equals('stored')))
        .getSingle();
    expect(again.recurrenceMonthlyWeek, isNull);
    expect(again.recurrenceMonthlyWeekday, 2);
  });
}
