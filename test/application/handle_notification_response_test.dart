import 'package:cleartray/application/handle_notification_response.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/core/notification_intent.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

/// End-to-end mapping from a raw OS notification interaction to its effect:
/// navigate, re-arm, or complete. The decision itself is unit-tested in
/// notification_intent_test; this locks the wiring against real
/// repositories + the fake scheduler.
void main() {
  late TestEnv env;
  setUp(() async => env = await TestEnv.create(
        now: DateTime(2026, 5, 19, 9),
        idQueue: ['spawn-1'],
      ));
  tearDown(() => env.dispose());

  ({HandleNotificationResponse handler, List<String> routes}) build() {
    final c = env.container();
    final routes = <String>[];
    return (
      handler: HandleNotificationResponse(
        scheduler: env.scheduler,
        completeItem: c.read(completeItemProvider),
        moveToNextActions: c.read(moveItemToNextActionsProvider),
        clock: env.clock,
        navigate: routes.add,
      ),
      routes: routes,
    );
  }

  NotificationActionEvent event(NotificationPayload p, {String? actionId}) =>
      (payload: p.encode(), actionId: actionId, id: 555);

  test('body tap navigates to the item', () async {
    final b = build();
    await b.handler.call(event(
      const NotificationPayload(
        kind: NotificationKind.due,
        itemId: 'i1',
        title: 'Due: Pay rent',
        body: '',
      ),
    ));
    expect(b.routes, ['/item/i1']);
  });

  test('Snooze re-arms the same OS id one day out with the same payload',
      () async {
    final b = build();
    await b.handler.call(event(
      const NotificationPayload(
        kind: NotificationKind.due,
        itemId: 'i1',
        title: 'Due: Pay rent',
        body: 'note',
      ),
      actionId: NotificationAction.snooze.id,
    ));
    final s = env.scheduler.scheduled.single;
    expect(s.id, 555);
    expect(s.at, DateTime(2026, 5, 20, 9));
    final back = NotificationPayload.tryDecode(s.payload)!;
    expect(back.title, 'Due: Pay rent');
    expect(back.kind, NotificationKind.due);
    expect(b.routes, isEmpty);
  });

  test('Done completes the item through the use case', () async {
    final c = env.container();
    final items = c.read(itemRepositoryProvider);
    await items.upsert(
      anItem(id: 'i1', title: 'Pay rent', status: ItemStatus.nextAction),
    );
    final handler = HandleNotificationResponse(
      scheduler: env.scheduler,
      completeItem: c.read(completeItemProvider),
      moveToNextActions: c.read(moveItemToNextActionsProvider),
      clock: env.clock,
      navigate: (_) {},
    );

    await handler.call(event(
      const NotificationPayload(
        kind: NotificationKind.due,
        itemId: 'i1',
        title: 'Due: Pay rent',
        body: '',
      ),
      actionId: NotificationAction.done.id,
    ));

    final done = await items.getById('i1');
    expect(done!.status, ItemStatus.done);
    expect(done.completedAt, isNotNull);
  });

  test(
    'Ready activation preserves a repeating action through completion and undo',
    () async {
      final c = env.container();
      final repo = c.read(itemRepositoryProvider);
      final anchor = DateTime(2026, 5, 19);
      await repo.upsert(
        anItem(
          id: 'rec',
          status: ItemStatus.nextAction,
          recurrence: Recurrence.weekly,
          recurrenceCount: 3,
          deferUntil: anchor,
        ),
      );
      final handler = HandleNotificationResponse(
        scheduler: env.scheduler,
        completeItem: c.read(completeItemProvider),
        moveToNextActions: c.read(moveItemToNextActionsProvider),
        clock: env.clock,
        navigate: (_) {},
      );
      await handler.call(
        event(
          const NotificationPayload(
            kind: NotificationKind.ready,
            itemId: 'rec',
            title: 'Ready',
            body: '',
          ),
          actionId: NotificationAction.moveToNextActions.id,
        ),
      );
      expect((await repo.getById('rec'))!.deferUntil, anchor);
      expect((await repo.watchNextActions().first).single.id, 'rec');
      final successor = await c.read(completeItemProvider).call('rec');
      expect(successor, isNotNull);
      final next = (await repo.allActive()).single;
      expect(next.deferUntil, DateTime(2026, 5, 26));
      expect(next.recurrenceCount, 3);
      expect(next.recurrenceDoneCount, 1);
      await c
          .read(undoCompleteProvider)
          .call('rec', spawnedRecurrenceId: successor);
      expect((await repo.allActive()).single.id, 'rec');
      expect((await repo.getById('rec'))!.deferUntil, anchor);
    },
  );

  test('Move to Next Actions triages a Ready item and clears its defer',
      () async {
    final c = env.container();
    final items = c.read(itemRepositoryProvider);
    await items.upsert(
      anItem(
        id: 'r1',
        title: 'Ship it',
        status: ItemStatus.someday,
        deferUntil: DateTime(2026, 5, 19, 8),
      ),
    );
    // The tapped Ready: notification is showing in the tray.
    env.scheduler.active = [(id: notificationIdFor('r1', 2), payload: null)];
    final handler = HandleNotificationResponse(
      scheduler: env.scheduler,
      completeItem: c.read(completeItemProvider),
      moveToNextActions: c.read(moveItemToNextActionsProvider),
      clock: env.clock,
      navigate: (_) {},
    );

    await handler.call(event(
      const NotificationPayload(
        kind: NotificationKind.ready,
        itemId: 'r1',
        title: 'Ready: Ship it',
        body: '',
      ),
      actionId: NotificationAction.moveToNextActions.id,
    ));

    final moved = await items.getById('r1');
    expect(moved!.status, ItemStatus.nextAction);
    expect(moved.deferUntil, isNull);
    // The now-spent Ready: reminder is reconciled away by SaveItem.
    expect(env.scheduler.cancelled, contains(notificationIdFor('r1', 2)));
  });

  for (final status in [
    ItemStatus.done,
    ItemStatus.trashed,
    ItemStatus.project,
  ]) {
    test('Move to Next Actions leaves a ${status.name} item alone', () async {
      final c = env.container();
      final items = c.read(itemRepositoryProvider);
      final done = status == ItemStatus.done;
      await items.upsert(
        anItem(
          id: 'x',
          title: 'Stale',
          status: status,
          completedAt: done ? DateTime(2026, 5, 18) : null,
        ),
      );
      await c.read(moveItemToNextActionsProvider).call('x');
      final after = await items.getById('x');
      expect(after!.status, status);
      expect(after.completedAt, done ? DateTime(2026, 5, 18) : isNull);
    });
  }

  group('Move to Next Actions on an item with a deadline', () {
    Future<void> tapMove(String id) {
      final c = env.container();
      return HandleNotificationResponse(
        scheduler: env.scheduler,
        completeItem: c.read(completeItemProvider),
        moveToNextActions: c.read(moveItemToNextActionsProvider),
        clock: env.clock,
        navigate: (_) {},
      ).call(event(
        NotificationPayload(
          kind: NotificationKind.ready,
          itemId: id,
          title: 'Ready',
          body: '',
        ),
        actionId: NotificationAction.moveToNextActions.id,
      ));
    }

    test('files it as a Next Action and keeps the date and Due: reminder',
        () async {
      final items = env.container().read(itemRepositoryProvider);
      final due = DateTime(2026, 5, 22, 17);
      await items.upsert(
        anItem(
          id: 'd1',
          status: ItemStatus.someday,
          dueAt: due,
          deferUntil: DateTime(2026, 5, 19, 8),
        ),
      );
      // The tapped Ready: notification is showing in the tray.
      env.scheduler.active = [(id: notificationIdFor('d1', 2), payload: null)];

      await tapMove('d1');

      final moved = await items.getById('d1');
      expect(moved!.status, ItemStatus.nextAction);
      expect(moved.dueAt, due);
      expect(moved.deferUntil, isNull);
      expect(
        env.scheduler.scheduled.map((s) => (s.id, s.at)),
        contains((notificationIdFor('d1', 1), due)),
      );
      expect(env.scheduler.cancelled, contains(notificationIdFor('d1', 2)));
      expect(
        env.scheduler.cancelled,
        isNot(contains(notificationIdFor('d1', 1))),
      );
    });

    test('keeps a past deadline so the item shows as overdue', () async {
      final items = env.container().read(itemRepositoryProvider);
      final due = DateTime(2026, 5, 18, 17);
      await items.upsert(
        anItem(
          id: 'd2',
          status: ItemStatus.waiting,
          dueAt: due,
          deferUntil: DateTime(2026, 5, 19, 8),
        ),
      );

      await tapMove('d2');

      final moved = await items.getById('d2');
      expect(moved!.status, ItemStatus.nextAction);
      expect(moved.dueAt, due);
    });

    test('keeps a repeating item\'s defer anchor as before', () async {
      final items = env.container().read(itemRepositoryProvider);
      final due = DateTime(2026, 5, 22, 17);
      final defer = DateTime(2026, 5, 19);
      await items.upsert(
        anItem(
          id: 'd3',
          status: ItemStatus.calendar,
          recurrence: Recurrence.weekly,
          dueAt: due,
          deferUntil: defer,
        ),
      );

      await tapMove('d3');

      final moved = await items.getById('d3');
      expect(moved!.status, ItemStatus.calendar);
      expect(moved.dueAt, due);
      expect(moved.deferUntil, defer);
      expect(moved.recurrence, Recurrence.weekly);
    });
  });

  test('an undecodable payload is a no-op', () async {
    final b = build();
    await b.handler.call((payload: 'garbage', actionId: null, id: 1));
    expect(b.routes, isEmpty);
    expect(env.scheduler.scheduled, isEmpty);
  });
}
