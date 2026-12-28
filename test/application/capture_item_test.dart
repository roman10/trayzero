import 'package:cleartray/application/capture_item.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late ItemRepository items;
  late CaptureItem capture;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final clock = FakeClock(DateTime(2026, 5, 14, 9));
    final ids = FixedIdGenerator(['cap-1']);
    items = ItemRepository(db, clock);
    capture = CaptureItem(items: items, clock: clock, ids: ids);
  });

  tearDown(() async => db.close());

  test('inserts an inbox item with the captured title', () async {
    final item = await capture(title: 'Read paper');
    expect(item.id, 'cap-1');
    expect(item.status, ItemStatus.inbox);
    expect(item.title, 'Read paper');
    expect(item.createdAt, DateTime(2026, 5, 14, 9));
    expect(item.updatedAt, DateTime(2026, 5, 14, 9));
    final inbox = await items.watchInbox().first;
    expect(inbox.single.title, 'Read paper');
  });

  test('persists optional notes', () async {
    final item = await capture(title: 't', notes: 'detail');
    expect(item.notes, 'detail');
  });

  test('keeps parsed fields on the Inbox Item, due on its day without a time',
      () async {
    final reconciled = <Item>[];
    final dated = CaptureItem(
      items: items,
      clock: FakeClock(DateTime(2026, 5, 14, 9)),
      ids: FixedIdGenerator(['cap-2']),
      reconcileReminders: (item) async => reconciled.add(item),
    );
    final item = await dated(
      title: 'Submit report',
      contextId: 'c-office',
      projectId: 'p-q3',
      dueAt: DateTime(2026, 5, 15),
    );
    // Capture is not Clarify: parsed details never skip the Inbox.
    expect(item.status, ItemStatus.inbox);
    expect(item.contextId, 'c-office');
    expect(item.projectId, 'p-q3');
    expect((item.dueAt, item.dueIsDate), (DateTime(2026, 5, 15), true));
    expect(item.deferUntil, isNull);
    expect(reconciled.single.id, 'cap-2');
    final saved = (await items.getById('cap-2'))!;
    expect((saved.dueAt, saved.dueIsDate), (DateTime(2026, 5, 15), true));
  });

  test('a date with a time is that moment, midnight included', () async {
    final timed = CaptureItem(
      items: items,
      clock: FakeClock(DateTime(2026, 5, 14, 9)),
      ids: FixedIdGenerator(['due', 'start', 'midnight', 'day']),
    );
    await timed(
      title: 'Pay rent',
      dueAt: DateTime(2026, 5, 15, 18),
      hasTime: true,
    );
    await timed(
      title: 'Call Bob',
      deferUntil: DateTime(2026, 5, 18, 9),
      hasTime: true,
    );
    await timed(
      title: 'Watch the launch',
      deferUntil: DateTime(2026, 5, 19),
      hasTime: true,
    );
    await timed(title: 'Water plants', deferUntil: DateTime(2026, 5, 19));

    final due = (await items.getById('due'))!;
    expect((due.dueAt, due.dueIsDate), (DateTime(2026, 5, 15, 18), false));
    expect(due.status, ItemStatus.inbox);
    final start = (await items.getById('start'))!;
    expect(
      (start.deferUntil, start.deferIsDate, start.dueAt),
      (DateTime(2026, 5, 18, 9), false, null),
    );
    final midnight = (await items.getById('midnight'))!;
    expect(
      (midnight.deferUntil, midnight.deferIsDate),
      (DateTime(2026, 5, 19), false),
    );
    expect((await items.getById('day'))!.deferIsDate, isTrue);
  });

  test('a failed reminder reconcile still returns the saved Item', () async {
    final dated = CaptureItem(
      items: items,
      clock: FakeClock(DateTime(2026, 5, 14, 9)),
      ids: FixedIdGenerator(['cap-3']),
      reconcileReminders: (_) async => throw StateError('no alarms'),
    );
    final item = await dated(
      title: 'Renew passport',
      deferUntil: DateTime(2026, 6, 1),
    );
    expect(item.deferUntil, DateTime(2026, 6, 1));
    expect(await items.getById('cap-3'), isNotNull);
  });
}
