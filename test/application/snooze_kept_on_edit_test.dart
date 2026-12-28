import 'package:cleartray/application/providers.dart';
import 'package:cleartray/application/save_item.dart';
import 'package:cleartray/core/notification_intent.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

/// A Snooze belongs to the dates it delays: rewording the task keeps it, new
/// dates and completion drop it (ADR 0034).
void main() {
  late TestEnv env;
  late ItemRepository items;
  final now = DateTime(2027, 1, 4, 15, 2);
  final until = DateTime(2027, 1, 4, 15, 12);
  final id = notificationIdFor('call', 1);

  setUp(() async {
    env = await TestEnv.create(now: now);
    items = ItemRepository(env.db, env.clock);
    await items.upsert(
      anItem(
        id: 'call',
        title: 'Call the clinic',
        status: ItemStatus.nextAction,
        dueAt: DateTime(2027, 1, 4, 15),
      ),
    );
    env.scheduler.pending[id] = NotificationPayload(
      kind: NotificationKind.due,
      itemId: 'call',
      title: 'Due: Call the clinic',
      body: '',
      minutesOfDay: 15 * 60,
      snoozedUntil: until,
    ).encode();
  });
  tearDown(() => env.dispose());

  Future<void> save(Item Function(Item) edit) async {
    final c = env.container();
    await c.read(saveItemProvider).call(edit((await items.getById('call'))!));
  }

  test('new words are written into the kept Snooze', () async {
    await save((i) => i.copyWith(title: 'Call Dr. Ruiz', notes: 'Results'));
    final again = env.scheduler.scheduled.single;
    expect((again.id, again.at.toLocal()), (id, until));
    expect(again.title, 'Due: Call Dr. Ruiz');
    expect(again.body, 'Results');
    final payload = NotificationPayload.tryDecode(again.payload)!;
    expect(payload.snoozedUntil!.toLocal(), until);
    expect(payload.minutesOfDay, 15 * 60);
    expect(env.scheduler.cancelled, isNot(contains(id)));
  });

  test('a Snooze cancelled while the save runs does not come back', () async {
    final scheduler = _CancelledAfterFirstRead(id);
    scheduler.pending.addAll(env.scheduler.pending);
    final save = SaveItem(items: items, scheduler: scheduler, clock: env.clock);
    await save.call((await items.getById('call'))!.copyWith(notes: 'Results'));
    expect(scheduler.scheduled, isEmpty);
    expect(scheduler.pending, isNot(contains(id)));
  });

  test(
    'a new repeat reaches the Snooze, for a Done with the app closed',
    () async {
      await save((i) => i.copyWith(recurrence: Recurrence.daily));
      final payload = NotificationPayload.tryDecode(
        env.scheduler.scheduled.single.payload,
      )!;
      expect(payload.next!['r'], 'daily');
    },
  );

  test('a new date replaces the Snooze', () async {
    final due = DateTime(2027, 1, 6, 15);
    await save((i) => i.copyWith(dueAt: due));
    expect(env.scheduler.scheduled.firstWhere((s) => s.id == id).at, due);
    expect(
      NotificationPayload.tryDecode(env.scheduler.pending[id])!.snoozedUntil,
      isNull,
    );
  });

  test('finishing the task drops the Snooze', () async {
    await env.container().read(completeItemProvider).call('call');
    expect(env.scheduler.cancelled, contains(id));
    expect(env.scheduler.scheduled, isEmpty);
  });

  test('due reminders carry their time and whether they are a day', () async {
    await save((i) => i.copyWith(dueAt: DateTime(2027, 1, 6, 16, 5)));
    var p = NotificationPayload.tryDecode(env.scheduler.pending[id])!;
    expect((p.minutesOfDay, p.wholeDay), (16 * 60 + 5, false));
    await save(
      (i) => i.copyWith(dueAt: DateTime(2027, 1, 7), dueDateOnly: true),
    );
    p = NotificationPayload.tryDecode(env.scheduler.pending[id])!;
    expect((p.minutesOfDay, p.wholeDay), (9 * 60, true));
  });
}

/// The user cancels the Snooze right after the save first reads it.
class _CancelledAfterFirstRead extends FakeNotificationScheduler {
  _CancelledAfterFirstRead(this.id);

  final int id;

  @override
  Future<List<PendingNotification>> getPendingNotifications() async {
    final read = await super.getPendingNotifications();
    pending.remove(id);
    return read;
  }
}
