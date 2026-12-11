import 'package:cleartray/core/notification_intent.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sync_sim.dart';

void main() {
  late SimSpace space;
  setUp(() => space = SimSpace());
  tearDown(() => space.close());

  final day = DateTime.utc(2026, 12, 6, 9);
  final due = DateTime.utc(2026, 12, 8, 15);

  ItemRepository items(SimDevice d) => ItemRepository(d.db, d.clock);

  Item dated(String id) => Item(
    id: id,
    title: 'Dentist',
    status: ItemStatus.nextAction,
    dueAt: due,
    createdAt: day,
    updatedAt: day,
  );

  final dueId = notificationIdFor('i1', 1);

  test('reminders follow items another device added and changed', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    await items(a).upsert(dated('i1'));
    await space.settle();
    expect(b.notifications.pending.keys, contains(dueId));
    expect(b.notifications.scheduled.last.at.isAtSameMomentAs(due), isTrue);

    final later = due.add(const Duration(days: 1));
    await items(a).upsert(dated('i1').copyWith(dueAt: later, updatedAt: day));
    await space.settle();
    expect(b.notifications.scheduled.last.at.isAtSameMomentAs(later), isTrue);
  });

  test('reminders end when another device completes or deletes', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    await items(a).upsert(dated('i1'));
    await items(a).upsert(dated('i2'));
    await space.settle();
    final secondId = notificationIdFor('i2', 1);
    expect(b.notifications.pending.keys, containsAll([dueId, secondId]));

    await items(
      a,
    ).upsert(dated('i1').copyWith(status: ItemStatus.done, completedAt: day));
    await a.db.customStatement("DELETE FROM items WHERE id = 'i2'");
    await space.settle();
    expect(b.notifications.pending.keys, isNot(contains(dueId)));
    expect(b.notifications.pending.keys, isNot(contains(secondId)));
  });

  test(
    'an edit elsewhere to fields reminders ignore leaves them alone',
    () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await items(a).upsert(dated('i1'));
      await space.settle();
      final scheduled = b.notifications.scheduled.length;
      final cancelled = b.notifications.cancelled.length;

      await items(a).upsert(
        dated('i1').copyWith(priority: ActionPriority.high, sortOrder: 3),
      );
      await space.settle();
      expect((await items(b).getById('i1'))!.priority, ActionPriority.high);
      expect(b.notifications.scheduled, hasLength(scheduled));
      expect(b.notifications.cancelled, hasLength(cancelled));
      expect(b.notifications.pending.keys, contains(dueId));
    },
  );

  test('an undated item added elsewhere touches no reminder', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    await items(a).upsert(dated('i1').copyWith(clearDueAt: true));
    await space.settle();
    expect(await items(b).getById('i1'), isNotNull);
    expect(b.notifications.scheduled, isEmpty);
    expect(b.notifications.cancelled, isEmpty);
  });

  test(
    'a delete elsewhere cancels only the reminders scheduled here',
    () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await items(a).upsert(dated('i1'));
      await space.settle();
      expect(b.notifications.pending.keys, contains(dueId));

      await a.db.customStatement("DELETE FROM items WHERE id = 'i1'");
      await space.settle();
      expect(await items(b).getById('i1'), isNull);
      expect(b.notifications.cancelled, [dueId]);
      expect(b.notifications.pending, isEmpty);
    },
  );

  test('events imported from a calendar raise no reminder', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    await items(a).upsert(dated('cal-e1'));
    await space.settle();
    expect(b.notifications.scheduled, isEmpty);
  });

  test(
    'database watchers, which screens and widgets follow, see synced rows',
    () async {
      final a = await space.device('a');
      final b = await space.device('b');
      final seen = <List<String>>[];
      final subscription = b.db
          .select(b.db.items)
          .watch()
          .listen((rows) => seen.add([for (final r in rows) r.title]));
      addTearDown(subscription.cancel);
      await pumpEventQueue();
      await items(a).upsert(dated('i1'));
      await space.settle();
      await pumpEventQueue();
      expect(seen.last, ['Dentist']);
    },
  );

  test('a failing reminder update does not fail the sync', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    await items(a).upsert(dated('i1'));
    await a.sync();
    await items(b).upsert(dated('i2'));
    b.notifications.failing = true;
    final result = (await b.sync())!;
    expect(result.effectsFailed, isTrue);
    expect(result.published, 1);
    expect(await items(b).getById('i1'), isNotNull);

    b.notifications.failing = false;
    expect((await b.sync())!.changes.isEmpty, isTrue);
    await a.sync();
    expect(await items(a).getById('i2'), isNotNull);
  });

  group('a snooze set on this device', () {
    final past = DateTime.utc(2026, 12, 6, 8);
    final snoozedUntil = DateTime.utc(2026, 12, 6, 9, 30);

    Future<(SimDevice, SimDevice)> snoozed() async {
      final a = await space.device('a');
      final b = await space.device('b');
      await items(a).upsert(dated('i1').copyWith(dueAt: past));
      await space.settle();
      b.notifications.pending[dueId] = NotificationPayload(
        kind: NotificationKind.due,
        itemId: 'i1',
        title: 'Due: Dentist',
        body: '',
        snoozedUntil: snoozedUntil,
      ).encode();
      return (a, b);
    }

    String? snoozeOf(SimDevice d) => NotificationPayload.tryDecode(
      d.notifications.pending[dueId],
    )?.snoozedUntil?.toUtc().toIso8601String();

    test('stays when another device edits the item', () async {
      final (a, b) = await snoozed();
      await items(
        a,
      ).upsert(dated('i1').copyWith(dueAt: past, title: 'Dentist at 8'));
      await space.settle();
      expect(snoozeOf(b), snoozedUntil.toIso8601String());
    });

    test('gives way when another device moves the date ahead', () async {
      final (a, b) = await snoozed();
      await items(a).upsert(dated('i1'));
      await space.settle();
      expect(b.notifications.pending.keys, contains(dueId));
      expect(snoozeOf(b), isNull);
      expect(b.notifications.scheduled.last.at.isAtSameMomentAs(due), isTrue);
    });

    test('ends when another device completes the item', () async {
      final (a, b) = await snoozed();
      await items(a).upsert(
        dated(
          'i1',
        ).copyWith(dueAt: past, status: ItemStatus.done, completedAt: day),
      );
      await space.settle();
      expect(b.notifications.pending.keys, isNot(contains(dueId)));
    });
  });
}
