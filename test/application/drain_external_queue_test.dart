import 'dart:async';

import 'package:cleartray/application/capture_item.dart';
import 'package:cleartray/application/complete_item.dart';
import 'package:cleartray/application/drain_external_queue.dart';
import 'package:cleartray/application/providers.dart'
    show drainExternalQueueProvider, itemRepositoryProvider;
import 'package:cleartray/application/save_item.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/home_widget_bridge.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import '../support/harness.dart' show TestEnv;

class _QueueBridge implements HomeWidgetBridge {
  final queues = <ExternalQueue>[];
  int reads = 0;
  final todaySnapshots = <TodayWidgetSnapshot>[];
  final rejected = <String>[];
  bool failAcknowledgment = false;
  Completer<void>? gate;

  @override
  Future<ExternalQueue> readQueue() async {
    reads++;
    await gate?.future;
    return queues.isEmpty ? const ExternalQueue() : queues.first;
  }

  @override
  Future<void> acknowledgeQueue({
    List<String> completionReceipts = const [],
    List<String> captureReceipts = const [],
    List<String> inboxActionReceipts = const [],
    List<String> todayActionReceipts = const [],
    List<String> rejectedTokens = const [],
  }) async {
    if (failAcknowledgment) {
      throw StateError('Failed to persist acknowledgment');
    }
    rejected.addAll(rejectedTokens);
    final queue = queues.first;
    final remaining = ExternalQueue(
      todayActions: queue.todayActions
          .where((entry) => !todayActionReceipts.contains(entry.receipt))
          .toList(),
      inboxActions: queue.inboxActions
          .where((entry) => !inboxActionReceipts.contains(entry.receipt))
          .toList(),
      completions: queue.completions
          .where((entry) => !completionReceipts.contains(entry.receipt))
          .toList(),
      captures: queue.captures
          .where((entry) => !captureReceipts.contains(entry.receipt))
          .toList(),
    );
    if (remaining.isEmpty) {
      queues.removeAt(0);
    } else {
      queues[0] = remaining;
    }
  }

  @override
  Future<void> init() async {}
  @override
  Future<void> publishInbox(InboxWidgetSnapshot snapshot) async {}
  @override
  Future<void> publishToday(TodayWidgetSnapshot snapshot) async {
    todaySnapshots.add(snapshot);
  }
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

class _SeqIds extends IdGenerator {
  int _n = 0;
  @override
  String newId() => 'new-${++_n}';
}

/// Widget completions and Siri captures queued outside the app (ADR 0009).
void main() {
  late AppDatabase db;
  late FakeClock clock;
  late ItemRepository items;
  late _QueueBridge bridge;
  late DrainExternalQueue drain;
  late Future<void> Function() publishToday;
  final created = DateTime(2026, 10, 20, 8);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    clock = FakeClock(DateTime(2026, 10, 26, 18));
    items = ItemRepository(db, clock);
    bridge = _QueueBridge();
    publishToday = () async {};
    final scheduler = FakeNotificationScheduler();
    final ids = _SeqIds();
    final save = SaveItem(items: items, scheduler: scheduler, clock: clock);
    drain = DrainExternalQueue(
      bridge: bridge,
      items: items,
      completeItem: CompleteItem(
        items: items,
        scheduler: scheduler,
        clock: clock,
        saveItem: save,
      ),
      captureItem: CaptureItem(items: items, clock: clock, ids: ids),
      publishTodayAfterCompletion: () => publishToday(),
    );
  });
  tearDown(() => db.close());

  Item item(String id, {ItemStatus status = ItemStatus.nextAction}) => Item(
    id: id,
    title: id,
    status: status,
    createdAt: created,
    updatedAt: created,
  );

  QueuedInboxAction action(
    String itemId,
    InboxWidgetAction kind, {
    String token = 'op',
  }) => (
    receipt: '$token-${kind.name}',
    id: itemId,
    at: clock.now(),
    token: token,
    action: kind,
  );

  test(
    'Today completion and Undo restore a focused recurring item on replay',
    () async {
      final task = item(
        'focus',
      ).copyWith(focusedAt: clock.now(), recurrence: Recurrence.daily);
      await items.upsert(task);
      bridge.queues.add(
        ExternalQueue(
          todayActions: [
            action('focus', InboxWidgetAction.complete),
            action('focus', InboxWidgetAction.undo),
          ],
        ),
      );
      bridge.failAcknowledgment = true;
      await drain();
      expect((await items.getById('focus'))!.status, ItemStatus.done);
      bridge.failAcknowledgment = false;
      await drain();
      final restored = (await items.getById('focus'))!;
      expect(restored.status, task.status);
      expect(restored.focusedAt, task.focusedAt);
      expect(
        await items.watchByStatus(ItemStatus.nextAction).first,
        hasLength(1),
      );
      expect(bridge.queues, isEmpty);
    },
  );

  test('draining a queued Today action keeps the widget turned off', () async {
    final env = await TestEnv.create(now: clock.now());
    addTearDown(env.dispose);
    final container = env.container([
      homeWidgetBridgeProvider.overrideWithValue(bridge),
    ]);
    final repo = container.read(itemRepositoryProvider);
    await repo.upsert(item('focus').copyWith(focusedAt: clock.now()));
    bridge.queues.add(
      ExternalQueue(todayActions: [action('focus', InboxWidgetAction.complete)]),
    );

    await container.read(drainExternalQueueProvider).call();

    expect((await repo.getById('focus'))!.status, ItemStatus.done);
    expect(bridge.todaySnapshots.single.off, isTrue);
    expect(bridge.todaySnapshots.single.items, isEmpty);
  });

  test('a stale Today tap cannot complete an unfocused item', () async {
    await items.upsert(item('other'));
    bridge.queues.add(
      ExternalQueue(
        todayActions: [action('other', InboxWidgetAction.complete)],
      ),
    );
    await drain();
    expect((await items.getById('other'))!.status, ItemStatus.nextAction);
    expect(bridge.rejected, ['op']);
  });

  test(
    'Inbox Done and Undo survive acknowledgment retries and remove exactly the spawned occurrence',
    () async {
      final recurring = item(
        'r',
        status: ItemStatus.inbox,
      ).copyWith(recurrence: Recurrence.daily, deferUntil: clock.now());
      await items.upsert(recurring);
      bridge.queues.add(
        ExternalQueue(
          inboxActions: [
            action('r', InboxWidgetAction.complete),
            action('r', InboxWidgetAction.undo),
          ],
        ),
      );
      bridge.failAcknowledgment = true;
      await drain();
      expect((await items.getById('r'))!.status, ItemStatus.done);
      expect(
        await items.watchByStatus(ItemStatus.nextAction).first,
        hasLength(1),
      );
      bridge.failAcknowledgment = false;
      await drain();
      expect((await items.getById('r'))!.status, ItemStatus.inbox);
      expect(await items.watchByStatus(ItemStatus.nextAction).first, isEmpty);
      expect(bridge.queues, isEmpty);
    },
  );

  test('cold Inbox complete, Undo and complete replay in tap order', () async {
    final recurring = item(
      'r',
      status: ItemStatus.inbox,
    ).copyWith(recurrence: Recurrence.daily, deferUntil: clock.now());
    await items.upsert(recurring);
    bridge.queues.add(
      ExternalQueue(
        inboxActions: [
          action('r', InboxWidgetAction.complete),
          action('r', InboxWidgetAction.undo),
          action('r', InboxWidgetAction.complete, token: 'second'),
        ],
      ),
    );

    await drain();

    expect((await items.getById('r'))!.status, ItemStatus.done);
    expect(await items.watchByStatus(ItemStatus.nextAction).first, hasLength(1));
    expect(bridge.rejected, isEmpty);
    expect(bridge.queues, isEmpty);
  });

  test(
    'stale Inbox Done leaves filed items untouched, stale Undo preserves a later completion',
    () async {
      await items.upsert(item('a', status: ItemStatus.reference));
      bridge.queues.add(
        ExternalQueue(inboxActions: [action('a', InboxWidgetAction.complete)]),
      );
      await drain();
      expect((await items.getById('a'))!.status, ItemStatus.reference);
      expect(bridge.rejected, ['op']);
      await items.upsert(item('a', status: ItemStatus.inbox));
      bridge.queues.add(
        ExternalQueue(inboxActions: [action('a', InboxWidgetAction.complete)]),
      );
      await drain();
      await items.reopen('a', clock.now());
      await items.markCompleted(
        'a',
        clock.now(),
      ); // Same second, different completion.
      bridge.queues.add(
        ExternalQueue(inboxActions: [action('a', InboxWidgetAction.undo)]),
      );
      await drain();
      expect((await items.getById('a'))!.status, ItemStatus.done);
    },
  );

  test(
    'Undo preserves a successor with new attachments but removes a merely mirrored occurrence',
    () async {
      for (final id in ['attached', 'mirrored']) {
        await items.upsert(
          item(
            id,
            status: ItemStatus.inbox,
          ).copyWith(recurrence: Recurrence.daily, deferUntil: clock.now()),
        );
        bridge.queues.add(
          ExternalQueue(inboxActions: [action(id, InboxWidgetAction.complete)]),
        );
        await drain();
        final successors = await items
            .watchByStatus(ItemStatus.nextAction)
            .first;
        final successor = successors.singleWhere((i) => i.title == id);
        await items.setCalendarEventId(successor.id, 'event');
        if (id == 'attached') {
          await db
              .into(db.attachments)
              .insert(
                AttachmentsCompanion.insert(
                  id: 'photo',
                  itemId: successor.id,
                  kind: 'image',
                  path: 'receipt.png',
                  createdAt: clock.now(),
                ),
              );
        }
        bridge.queues.add(
          ExternalQueue(inboxActions: [action(id, InboxWidgetAction.undo)]),
        );
        await drain();
        expect((await items.getById(id))!.status, ItemStatus.inbox);
        expect(
          await items.getById(successor.id),
          id == 'attached' ? isNotNull : isNull,
        );
      }
    },
  );

  test(
    'Inbox snapshot carries bounded, ordered titles and count-neutral edits',
    () async {
      for (var i = 0; i < 10; i++) {
        await items.upsert(
          item('i$i', status: ItemStatus.inbox).copyWith(sortOrder: i),
        );
      }
      final renamed = item(
        'i9',
        status: ItemStatus.inbox,
      ).copyWith(sortOrder: -1, title: 'Renamed');
      await items.upsert(renamed);
      final snapshot = await items.getInboxWidget();
      expect(snapshot.count, 10);
      expect(snapshot.items.length, InboxWidgetSnapshot.maxRows);
      expect(snapshot.items.first, (id: 'i9', title: 'Renamed'));
    },
  );

  test('completes at the tap time, not the drain time', () async {
    await items.upsert(item('a'));
    final tap = DateTime(2026, 10, 26, 9, 30);
    bridge.queues.add(
      ExternalQueue(completions: [(receipt: 'a1', id: 'a', at: tap)]),
    );
    await drain();
    final done = (await items.getById('a'))!;
    expect(done.status, ItemStatus.done);
    expect(done.completedAt, tap);
  });

  test('a tap time in the future is clamped to now', () async {
    await items.upsert(item('a'));
    bridge.queues.add(
      ExternalQueue(
        completions: [
          (
            receipt: 'a1',
            id: 'a',
            at: clock.now().add(const Duration(days: 1)),
          ),
        ],
      ),
    );
    await drain();
    expect((await items.getById('a'))!.completedAt, clock.now());
  });

  test(
    'skips deleted, done, and trashed Items without a second successor',
    () async {
      await items.upsert(
        item('r').copyWith(
          recurrence: Recurrence.daily,
          deferUntil: DateTime(2026, 10, 26),
        ),
      );
      await items.upsert(item('t', status: ItemStatus.trashed));
      final tap = DateTime(2026, 10, 26, 9);
      bridge.queues.add(
        ExternalQueue(
          completions: [
            (receipt: '1', id: 'gone', at: tap),
            (receipt: '2', id: 'r', at: tap),
            (
              receipt: '3',
              id: 'r',
              at: tap,
            ), // Duplicate tap / notification Done.
            (receipt: '4', id: 't', at: tap),
          ],
        ),
      );
      await drain();
      expect((await items.getById('r'))!.status, ItemStatus.done);
      expect((await items.getById('t'))!.status, ItemStatus.trashed);
      final open = await items.watchByStatus(ItemStatus.nextAction).first;
      expect(open, hasLength(1), reason: 'exactly one recurrence successor');
    },
  );

  test('captures land raw in the Inbox; long text keeps notes', () async {
    final long = 'x' * 130;
    bridge.queues.add(
      ExternalQueue(
        captures: [
          (receipt: '1', text: '  call mom tomorrow @phone  ', at: clock.now()),
          (receipt: '2', text: '   ', at: clock.now()),
          (receipt: '3', text: long, at: clock.now()),
        ],
      ),
    );
    await drain();
    final inbox = await items.watchInbox().first;
    expect(inbox, hasLength(2));
    final short = inbox.firstWhere((i) => i.notes == null);
    expect(short.title, 'call mom tomorrow @phone');
    expect(short.deferUntil, isNull, reason: 'not run through the parser');
    final split = inbox.firstWhere((i) => i.notes != null);
    expect(split.title, '${'x' * 117}…');
    expect(split.notes, long);
  });

  test('long-text title never splits an emoji surrogate pair', () async {
    // 116 ASCII units, then an emoji whose pair straddles the 117-unit cut.
    final text = '${'x' * 116}😀${'y' * 20}';
    bridge.queues.add(
      ExternalQueue(captures: [(receipt: '1', text: text, at: clock.now())]),
    );
    await drain();
    final item = (await items.watchInbox().first).single;
    expect(item.title, '${'x' * 116}…');
    expect(item.notes, text);
  });

  test(
    'keeps a failed completion queued and acknowledges successful actions',
    () async {
      await items.upsert(item('retry'));
      await items.upsert(item('works'));
      await db.customStatement("""
      CREATE TRIGGER reject_widget_completion BEFORE UPDATE ON items
      WHEN NEW.id = 'retry' AND NEW.status = 'done'
      BEGIN
        SELECT RAISE(ABORT, 'temporary completion failure');
      END
    """);
      final at = clock.now();
      bridge.queues.add(
        ExternalQueue(
          completions: [
            (receipt: 'retry1', id: 'retry', at: at),
            (receipt: 'works1', id: 'works', at: at),
          ],
          captures: [(receipt: 'capture1', text: 'milk', at: at)],
        ),
      );
      publishToday = () async {
        expect((await items.getById('works'))!.status, ItemStatus.done);
        expect(bridge.queues.first.completions, hasLength(2));
      };

      await drain();

      expect(bridge.queues.single.completions.map((entry) => entry.id), [
        'retry',
      ]);
      expect(bridge.queues.single.captures, isEmpty);
      expect((await items.getById('retry'))!.status, ItemStatus.nextAction);
      expect((await items.watchInbox().first).single.title, 'milk');

      await db.customStatement('DROP TRIGGER reject_widget_completion');
      publishToday = () async {};
      await drain();
      expect(bridge.queues, isEmpty);
      expect((await items.getById('retry'))!.status, ItemStatus.done);
    },
  );

  test(
    'newest capture stays first after import and a queued row can be completed',
    () async {
      final at = clock.now();
      final captures = [
        for (var i = 0; i < 12; i++)
          (receipt: 'r$i', text: 'Capture $i', at: at),
      ];
      bridge.queues.add(
        ExternalQueue(
          captures: captures,
          inboxActions: [
            action('widget-capture-r5', InboxWidgetAction.complete),
          ],
        ),
      );

      await drain();

      final snapshot = await items.getInboxWidget();
      expect(snapshot.count, 11);
      expect(snapshot.items.first.title, 'Capture 11');
      expect((await items.watchInbox().first).first.title, 'Capture 11');
      expect(
        (await items.getById('widget-capture-r5'))!.status,
        ItemStatus.done,
      );
      expect(bridge.rejected, isEmpty);
      expect(bridge.queues, isEmpty);
    },
  );

  test(
    'Inbox and widget use capture time and preserve ties for ordinary items',
    () async {
      final at = created;
      final old = at.subtract(const Duration(minutes: 1));
      for (final id in ['first', 'second']) {
        await items.upsert(item(id, status: ItemStatus.inbox));
      }
      bridge.queues.add(
        ExternalQueue(
          captures: [
            (receipt: 'older', text: 'Earlier widget capture', at: old),
            (receipt: 'latest', text: 'Latest widget capture', at: at),
          ],
        ),
      );

      await drain();

      final expected = [
        'widget-capture-latest',
        'first',
        'second',
        'widget-capture-older',
      ];
      expect((await items.watchInbox().first).map((i) => i.id), expected);
      expect((await items.getInboxWidget()).items.map((i) => i.id), expected);
      expect((await items.getById('widget-capture-older'))!.createdAt, old);
    },
  );

  test('does not duplicate captures when acknowledgment fails', () async {
    final at = clock.now();
    bridge.queues.add(
      ExternalQueue(
        captures: [
          (receipt: 'capture1', text: 'milk', at: at),
          (receipt: 'capture2', text: 'milk', at: at),
        ],
      ),
    );
    bridge.failAcknowledgment = true;
    await drain();
    final inbox = await items.watchInbox().first;
    expect(
      inbox,
      hasLength(2),
      reason: 'distinct taps may have identical text',
    );
    expect(bridge.queues.single.captures, hasLength(2));

    bridge.failAcknowledgment = false;
    await drain();
    final retried = await items.watchInbox().first;
    expect(retried.map((item) => item.id), inbox.map((item) => item.id));
    expect(
      retried.map((item) => item.createdAt),
      inbox.map((item) => item.createdAt),
    );
    expect(bridge.queues, isEmpty);
  });

  test('overlapping drains coalesce into one run plus one re-run', () async {
    bridge.gate = Completer<void>();
    final first = drain();
    final second = drain();
    final third = drain();
    bridge.gate!.complete();
    await Future.wait([first, second, third]);
    expect(bridge.reads, 2);
  });
}
