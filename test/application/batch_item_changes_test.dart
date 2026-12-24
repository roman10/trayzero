import 'dart:io';

import 'package:cleartray/application/complete_item.dart';
import 'package:cleartray/application/delete_item.dart';
import 'package:cleartray/application/move_item_to_project.dart';
import 'package:cleartray/application/purge_trash.dart';
import 'package:cleartray/application/restore_trashed_item.dart';
import 'package:cleartray/application/save_item.dart';
import 'package:cleartray/application/trash_item.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/data/repositories/attachment_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/recurrence/successor_id.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

/// Fails the write of one item, or every bulk delete.
class _FlakyItems extends ItemRepository {
  _FlakyItems(super.db, super.clock);
  String? failOn;
  bool failDeletes = false;

  @override
  Future<void> upsert(Item item) async {
    if (item.id == failOn) throw StateError('write failed');
    await super.upsert(item);
  }

  @override
  Future<void> deleteAll(List<String> ids) async {
    await super.deleteAll(ids);
    if (failDeletes) throw StateError('delete failed');
  }
}

/// Runs [onSchedule] once, in the middle of scheduling a reminder.
class _InterruptingScheduler extends FakeNotificationScheduler {
  Future<void> Function()? onSchedule;

  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
    String channelId = 'cleartray_reminders',
    String channelName = 'Reminders',
    ScheduleRepeat repeat = ScheduleRepeat.once,
    String? payload,
    Duration? timeoutAfter,
  }) async {
    final interrupt = onSchedule;
    onSchedule = null;
    await interrupt?.call();
    await super.schedule(
      id: id,
      at: at,
      title: title,
      body: body,
      payload: payload,
      timeoutAfter: timeoutAfter,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TestEnv env;
  late _FlakyItems items;
  late _InterruptingScheduler scheduler;
  late SaveItem save;
  late CompleteItem complete;
  late UndoComplete undo;
  late TrashItem trash;
  late AttachmentRepository attachments;

  setUp(() async {
    env = await TestEnv.create(
      now: DateTime(2026, 5, 14, 9),
      idQueue: ['file'],
    );
    items = _FlakyItems(env.db, env.clock);
    scheduler = _InterruptingScheduler();
    save = SaveItem(items: items, scheduler: scheduler, clock: env.clock);
    complete = CompleteItem(
      items: items,
      scheduler: scheduler,
      clock: env.clock,
      saveItem: save,
    );
    undo = UndoComplete(items: items, saveItem: save);
    trash = TrashItem(items: items, scheduler: scheduler, clock: env.clock);
    attachments = AttachmentRepository(env.db, env.clock, env.ids);
  });
  tearDown(() => env.dispose());

  Future<ItemStatus> statusOf(String id) async =>
      (await items.getById(id))!.status;

  /// How often a watched item query emits while [body] runs.
  Future<int> emissionsDuring(Future<void> Function() body) async {
    var count = 0;
    final sub = env.db.select(env.db.items).watch().listen((_) => count++);
    await pumpEventQueue();
    final before = count;
    await body();
    await pumpEventQueue();
    await sub.cancel();
    return count - before;
  }

  test('completing a batch commits once and reads the schedule once', () async {
    for (final id in ['a', 'b', 'c']) {
      await items.upsert(anItem(id: id, status: ItemStatus.nextAction));
    }

    late List<WrittenCompletion> done;
    expect(
      await emissionsDuring(
        () async => done = await complete.writeMany(['a', 'b', 'c', 'nope']),
      ),
      1,
    );
    await complete.reconcileManyReminders(done);

    expect([for (final c in done) c.original.id], ['a', 'b', 'c']);
    expect(scheduler.snapshots, 1);
    expect(scheduler.cancelled, isEmpty);

    expect(
      await emissionsDuring(
        () => undo.writeMany({for (final c in done) c.original.id: null}),
      ),
      1,
    );
  });

  test('a failure completes none of the batch', () async {
    await items.upsert(anItem(id: 'a', status: ItemStatus.nextAction));
    await items.upsert(
      anItem(
        id: 'r',
        status: ItemStatus.nextAction,
        dueAt: DateTime(2026, 5, 14, 12),
        recurrence: Recurrence.daily,
      ),
    );
    items.failOn = recurrenceSuccessorId('r');

    await expectLater(complete.writeMany(['a', 'r']), throwsStateError);

    expect(await statusOf('a'), ItemStatus.nextAction);
    expect(await statusOf('r'), ItemStatus.nextAction);
  });

  test('Undo of a batch removes the next occurrences it created', () async {
    await items.upsert(anItem(id: 'a', status: ItemStatus.waiting));
    await items.upsert(
      anItem(
        id: 'r',
        status: ItemStatus.nextAction,
        dueAt: DateTime(2026, 5, 14, 12),
        recurrence: Recurrence.daily,
      ),
    );
    await save.reconcileStored(['r']);
    final next = recurrenceSuccessorId('r');

    final done = await complete.writeMany(['a', 'r']);
    await complete.reconcileManyReminders(done);
    expect(await items.getById(next), isNotNull);
    expect(scheduler.pending.keys, [notificationIdFor(next, 1)]);

    await undo.reconcileReminders(
      await undo.writeMany({
        for (final c in done) c.original.id: c.successor?.id,
      }),
    );
    expect(await items.getById(next), isNull);
    expect(await statusOf('a'), ItemStatus.waiting);
    expect(await statusOf('r'), ItemStatus.nextAction);
    expect(scheduler.pending.keys, [notificationIdFor('r', 1)]);
  });

  test('moving several into a project keeps their order at its end', () async {
    await ProjectRepository(env.db).upsert(
      Project(
        id: 'p',
        title: 'Garage',
        status: ProjectStatus.active,
        createdAt: env.clock.now(),
        updatedAt: env.clock.now(),
      ),
    );
    await save(anItem(id: 'first', status: ItemStatus.nextAction, projectId: 'p'));
    final loose = [
      for (final id in ['c', 'a', 'b'])
        anItem(id: id, status: ItemStatus.nextAction),
    ];
    for (final item in loose) {
      await items.upsert(item);
    }
    scheduler.snapshots = 0;

    expect(
      await emissionsDuring(
        () => MoveItemToProject(saveItem: save).many(loose, 'p'),
      ),
      1,
    );

    final steps = await items.getByIds(['first', 'c', 'a', 'b']);
    expect(
      [
        for (final id in ['first', 'c', 'a', 'b']) steps[id]!.projectSortOrder,
      ],
      [0, 1, 2, 3],
    );
    expect(scheduler.snapshots, 0, reason: 'no reminder depends on a project');
  });

  test('a failed batch save changes nothing', () async {
    final batch = [
      for (final id in ['a', 'b']) anItem(id: id, status: ItemStatus.inbox),
    ];
    for (final item in batch) {
      await items.upsert(item);
    }
    items.failOn = 'b';

    await expectLater(
      save.writeMany([
        for (final i in batch) i.copyWith(status: ItemStatus.someday),
      ]),
      throwsStateError,
    );

    expect(await statusOf('a'), ItemStatus.inbox);
  });

  test('undoing a batch save brings back the Today focus it dropped, and '
      'leaves focus changed since alone', () async {
    final focus = DateTime(2026, 5, 14, 8);
    final dropped = anItem(
      id: 'a',
      status: ItemStatus.nextAction,
    ).copyWith(focusedAt: focus);
    final kept = anItem(
      id: 'b',
      status: ItemStatus.nextAction,
    ).copyWith(focusedAt: focus);
    await items.upsert(dropped);
    await items.upsert(kept);
    await save.writeMany([
      dropped.copyWith(status: ItemStatus.someday),
      kept.copyWith(status: ItemStatus.waiting),
    ]);
    expect((await items.getById('a'))!.focusedAt, isNull);
    await items.setFocusedAt({'b': null});

    await save.restoreMany([dropped, kept]);

    expect((await items.getById('a'))!.focusedAt, focus);
    expect((await items.getById('b'))!.focusedAt, isNull);
    expect(await statusOf('b'), ItemStatus.nextAction);
  });

  test('a late pass settles on what the item is now', () async {
    await items.upsert(
      anItem(
        id: 'a',
        status: ItemStatus.nextAction,
        dueAt: DateTime(2026, 5, 20, 9),
      ),
    );
    // Completed while the pass is arming the reminder of the open item.
    scheduler.onSchedule = () async => complete.write('a');

    await save.reconcileStored(['a']);

    expect(scheduler.pending, isEmpty);
  });

  test('trashing and restoring a batch are one commit each', () async {
    final focus = DateTime(2026, 5, 14, 8);
    await items.upsert(
      anItem(
        id: 'a',
        status: ItemStatus.nextAction,
      ).copyWith(focusedAt: focus),
    );
    await items.upsert(anItem(id: 'b', status: ItemStatus.waiting));
    final restore = RestoreTrashedItem(items: items, saveItem: save);

    late List<Item> snapshots;
    expect(
      await emissionsDuring(
        () async => snapshots = await trash.writeMany(['a', 'b', 'a', 'nope']),
      ),
      1,
    );
    expect([for (final s in snapshots) s.id], ['a', 'b']);
    expect(
      await emissionsDuring(() async => restore.writeMany(snapshots)),
      1,
    );
    expect((await items.getById('a'))!.focusedAt, focus);
    expect(await statusOf('b'), ItemStatus.waiting);
    expect(await restore.writeMany(snapshots), isEmpty);
  });

  test('a purge that fails keeps the rows and their files', () async {
    final dir = await Directory.systemTemp.createTemp('batch_items_test');
    addTearDown(() => dir.delete(recursive: true));
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    messenger.setMockMethodCallHandler(channel, (_) async => dir.path);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await items.upsert(anItem(id: 'a'));
    await items.upsert(anItem(id: 'live'));
    final source = File('${dir.path}/source.txt')..writeAsStringSync('x');
    final attached = await attachments.attach(
      itemId: 'a',
      kind: AttachmentKind.file,
      source: source,
    );
    final file = File(await attachments.absolutePathOf(attached));
    await trash('a');
    final purge = PurgeTrash(
      items: items,
      deleteItem: DeleteItem(
        items: items,
        attachments: attachments,
        scheduler: scheduler,
      ),
    );

    items.failDeletes = true;
    await expectLater(purge(ids: ['a', 'live']), throwsStateError);
    expect(await statusOf('a'), ItemStatus.trashed);
    expect(await attachments.getForItem('a'), hasLength(1));
    expect(file.existsSync(), isTrue);

    items.failDeletes = false;
    await purge(ids: ['a', 'live']);
    expect(await items.getById('a'), isNull);
    expect(await items.getById('live'), isNotNull);
    expect(await attachments.getForItem('a'), isEmpty);
    expect(file.existsSync(), isFalse);
  });
}
