import 'package:cleartray/application/closed_app_reminders.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/core/home_widget_bridge.dart';
import 'package:cleartray/core/notification_intent.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/recurrence/successor_id.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

class _Bridge implements HomeWidgetBridge {
  ExternalQueue queue = const ExternalQueue();
  final rejected = <String>[];

  @override
  Future<ExternalQueue> readQueue() async => queue;

  @override
  Future<void> acknowledgeQueue({
    List<String> completionReceipts = const [],
    List<String> captureReceipts = const [],
    List<String> inboxActionReceipts = const [],
    List<String> todayActionReceipts = const [],
    List<String> rejectedTokens = const [],
  }) async {
    rejected.addAll(rejectedTokens);
    queue = ExternalQueue(
      todayActions: [
        for (final a in queue.todayActions)
          if (!todayActionReceipts.contains(a.receipt)) a,
      ],
      inboxActions: [
        for (final a in queue.inboxActions)
          if (!inboxActionReceipts.contains(a.receipt)) a,
      ],
    );
  }

  @override
  Future<void> init() async {}
  @override
  Future<void> publishInbox(InboxWidgetSnapshot snapshot) async {}
  @override
  Future<void> publishToday(TodayWidgetSnapshot snapshot) async {}
  @override
  Future<void> publishNextActions(NextActionsWidgetSnapshot snapshot) async {}
  @override
  Future<void> publishWidgetTextSize(WidgetTextSize size) async {}
  @override
  Future<void> publishWidgetClock(bool enabled) async {}
  @override
  Future<void> publishWidgetColors(String json) async {}
  @override
  Stream<Uri> get widgetTaps => const Stream.empty();
  @override
  Stream<void> get queueChanged => const Stream.empty();
  @override
  Future<void> checkPendingLaunch() async {}
}

/// A home-screen widget tap while the app is not running (ADR 0031): Android
/// settles the reminders in a background engine, and the next launch drains
/// the widget queue and reconciles them. The fake scheduler stands in for
/// the OS, which both share.
void main() {
  // Monday 18 May 2026: "Take meds" is due at 10:00 with its Soon at 09:00,
  // and ticked at 08:30.
  final due = DateTime(2026, 5, 18, 10);
  final tap = DateTime(2026, 5, 18, 8, 30);
  final successorId = recurrenceSuccessorId('meds');
  int idOf(String item, int salt) => notificationIdFor(item, salt);

  late TestEnv env;
  late ProviderContainer c;
  late ItemRepository items;
  late _Bridge bridge;

  setUp(() async {
    env = await TestEnv.create(now: DateTime(2026, 5, 18, 8));
    bridge = _Bridge();
    c = env.container([homeWidgetBridgeProvider.overrideWithValue(bridge)]);
    items = c.read(itemRepositoryProvider);
  });

  tearDown(() => env.dispose());

  Future<void> save(Item item) => c.read(saveItemProvider).call(item);

  Item meds({Recurrence? recurrence = Recurrence.daily}) => anItem(
    id: 'meds',
    title: 'Take meds',
    notes: 'Two tablets',
    status: ItemStatus.nextAction,
    dueAt: due,
    recurrence: recurrence,
  ).copyWith(focusedAt: DateTime(2026, 5, 18, 7));

  Set<int> pendingFor(String itemId) => {
    for (final salt in [1, 2, 3])
      if (env.scheduler.pending.containsKey(idOf(itemId, salt)))
        idOf(itemId, salt),
  };

  DateTime? pendingAt(int id) => env.scheduler.pending.containsKey(id)
      ? env.scheduler.scheduled.lastWhere((s) => s.id == id).at
      : null;

  /// What the background engine does for a widget tap.
  Future<void> settle(String itemId, {bool undo = false, DateTime? at}) =>
      settleWidgetTapReminders(
        WidgetTap(itemId: itemId, undo: undo, at: at ?? tap),
        scheduler: env.scheduler,
      );

  QueuedInboxAction todayAction(
    InboxWidgetAction kind, {
    String token = 'op',
    String id = 'meds',
  }) => (
    receipt: '$token-${kind.name}',
    id: id,
    token: token,
    at: tap,
    action: kind,
  );

  Future<void> drain() async {
    env.clock.setTo(DateTime(2026, 5, 18, 8, 45));
    await c.read(drainExternalQueueProvider).call();
  }

  test('a tap survives its wire form', () {
    final sent = WidgetTap(itemId: 'meds', undo: true, at: tap);
    final read = WidgetTap.tryDecode(sent.encode())!;
    expect(read.itemId, 'meds');
    expect(read.undo, isTrue);
    expect(read.at, tap);
    // As Android writes them (WidgetTapQueueTest).
    final done = WidgetTap.tryDecode('{"id":"meds","kind":"done","at":1000}')!;
    expect(done.undo, isFalse);
    expect(done.at, DateTime.fromMillisecondsSinceEpoch(1000));
    expect(
      WidgetTap.tryDecode('{"id":"meds","kind":"undo","at":2000}')!.undo,
      isTrue,
    );
    expect(WidgetTap.tryDecode('{"id":"x","kind":"skip","at":1}'), isNull);
    expect(WidgetTap.tryDecode('nope'), isNull);
  });

  test('a completion cancels the item\'s reminders and sets the next '
      'occurrence\'s from its pending Due', () async {
    await save(meds());
    expect(pendingFor('meds'), {idOf('meds', 1), idOf('meds', 3)});

    await settle('meds');

    expect(pendingFor('meds'), isEmpty);
    // Delivered ones too: cancel removes a showing notification by id.
    expect(
      env.scheduler.cancelled,
      containsAll([idOf('meds', 1), idOf('meds', 2), idOf('meds', 3)]),
    );
    expect(
      env.scheduler.cancelled,
      containsAll([
        for (final s in [1, 2, 3]) legacyNotificationIdFor('meds', s),
      ]),
    );
    expect(pendingAt(idOf(successorId, 1)), DateTime(2026, 5, 19, 10));
    expect(pendingAt(idOf(successorId, 3)), DateTime(2026, 5, 19, 9));
  });

  test('a due day without a time moves to the next morning', () async {
    await save(
      meds().copyWith(dueAt: DateTime(2026, 5, 18), dueDateOnly: true),
    );
    expect(pendingAt(idOf('meds', 1)), DateTime(2026, 5, 18, 9));
    await settle('meds');
    expect(pendingFor(successorId), {idOf(successorId, 1)});
    expect(pendingAt(idOf(successorId, 1)), DateTime(2026, 5, 19, 9));
  });

  test('a one-off item only loses its reminders', () async {
    await save(meds(recurrence: null));
    await settle('meds');
    expect(env.scheduler.pending, isEmpty);
  });

  test('with no pending Due or Soon left, the next reminders wait for the '
      'app', () async {
    await save(meds());
    // Both have fired: nothing pending carries the next occurrence.
    env.scheduler.pending.clear();
    await settle('meds');
    expect(env.scheduler.pending, isEmpty);
  });

  test('a request of the item under another id is cancelled too', () async {
    await save(meds());
    env.scheduler.pending[4242] = const NotificationPayload(
      kind: NotificationKind.due,
      itemId: 'meds',
      title: 'Due: Take meds',
      body: '',
    ).encode();
    await settle('meds');
    expect(env.scheduler.pending.containsKey(4242), isFalse);
  });

  test('Undo cancels the next occurrence\'s reminders', () async {
    await save(meds());
    await settle('meds');
    await settle('meds', undo: true);
    expect(pendingFor(successorId), isEmpty);
  });

  test(
    'the drain completes and keeps the next occurrence\'s reminders',
    () async {
      await save(meds());
      await settle('meds');
      bridge.queue = ExternalQueue(
        todayActions: [todayAction(InboxWidgetAction.complete)],
      );

      await drain();

      expect((await items.getById('meds'))!.status, ItemStatus.done);
      expect(pendingFor('meds'), isEmpty);
      expect(await items.getById(successorId), isNotNull);
      expect(pendingAt(idOf(successorId, 1)), DateTime(2026, 5, 19, 10));
      expect(pendingAt(idOf(successorId, 3)), DateTime(2026, 5, 19, 9));
    },
  );

  test('after tap and Undo, the drain brings the item\'s reminders back and '
      'leaves none for an occurrence that does not exist', () async {
    await save(meds());
    await settle('meds');
    await settle('meds', undo: true);
    bridge.queue = ExternalQueue(
      todayActions: [
        todayAction(InboxWidgetAction.complete),
        todayAction(InboxWidgetAction.undo),
      ],
    );

    await drain();

    expect((await items.getById('meds'))!.status, ItemStatus.nextAction);
    expect(await items.getById(successorId), isNull);
    expect(pendingFor('meds'), {idOf('meds', 1), idOf('meds', 3)});
    expect(pendingAt(idOf('meds', 1)), due);
    expect(pendingFor(successorId), isEmpty);
  });

  test('a rejected tap gets its reminders back at the drain', () async {
    await save(
      anItem(
        id: 'call',
        title: 'Call',
        status: ItemStatus.inbox,
        dueAt: due,
        recurrence: Recurrence.daily,
      ),
    );
    await settle('call');
    expect(pendingFor('call'), isEmpty);
    final next = recurrenceSuccessorId('call');
    expect(pendingFor(next), isNotEmpty);
    // Filed elsewhere before the app drained the Inbox widget tap.
    await items.upsert(
      (await items.getById('call'))!.copyWith(status: ItemStatus.nextAction),
    );
    bridge.queue = ExternalQueue(
      inboxActions: [todayAction(InboxWidgetAction.complete, id: 'call')],
    );

    await drain();

    expect(bridge.rejected, ['op']);
    expect((await items.getById('call'))!.status, ItemStatus.nextAction);
    expect(pendingFor('call'), {idOf('call', 1), idOf('call', 3)});
    // No occurrence was created, so none of its reminders stay.
    expect(await items.getById(next), isNull);
    expect(pendingFor(next), isEmpty);
  });

  test(
    'an Inbox widget completion of a dated item clears it the same way',
    () async {
      await save(
        anItem(id: 'call', title: 'Call', status: ItemStatus.inbox, dueAt: due),
      );
      await settle('call');
      expect(pendingFor('call'), isEmpty);
      bridge.queue = ExternalQueue(
        inboxActions: [
          todayAction(InboxWidgetAction.complete, id: 'call'),
          todayAction(InboxWidgetAction.undo, id: 'call'),
        ],
      );
      await drain();
      expect((await items.getById('call'))!.status, ItemStatus.inbox);
      expect(pendingFor('call'), {idOf('call', 1), idOf('call', 3)});
    },
  );
}
