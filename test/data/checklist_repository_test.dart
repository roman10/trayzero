import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/checklist_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/checklist_text.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/recurrence/recurrence_policy.dart';
import 'package:cleartray/domain/recurrence/successor_id.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart' show anItem;

void main() {
  final now = DateTime(2026, 5, 14, 9);
  late AppDatabase db;
  late ItemRepository items;
  late ChecklistRepository lists;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    items = ItemRepository(db, FakeClock(now));
    lists = ChecklistRepository(db, FixedIdGenerator());
    await items.upsert(anItem(id: 'trip', title: 'Pack', deferUntil: now));
  });
  tearDown(() => db.close());

  List<ChecklistLine> lines(List<String> titles) => [
    for (final t in titles) (title: t, done: false),
  ];
  Future<List<String>> shown(String id) async => [
    for (final i in await lists.getForItem(id))
      '${i.done ? 'x' : '-'} ${i.title}',
  ];

  test('adds in order, at a place, and without blank titles', () async {
    final added = await lists.add('trip', lines(['One', '  ', ' Two  three ']));
    await lists.add('trip', lines(['Between']), afterId: added.first.id);
    await lists.add('trip', lines(['First']), atStart: true);
    expect(await shown('trip'), [
      '- First',
      '- One',
      '- Between',
      '- Two three',
    ]);
  });

  test('ticks, renames, reorders, removes and restores', () async {
    final [a, b, c] = await lists.add('trip', lines(['A', 'B', 'C']));
    await lists.setDone(b.id, true);
    await lists.rename(a.id, 'A2');
    await lists.rename(c.id, '   ');
    await lists.reorder('trip', [c.id, a.id]);
    expect(await shown('trip'), ['- C', '- A2', 'x B']);

    final before = await lists.getForItem('trip');
    await lists.remove([a.id]);
    expect(await shown('trip'), ['- C', 'x B']);
    await lists.restore([before[1]]);
    expect(await shown('trip'), ['- C', '- A2', 'x B']);
    await lists.clearDone('trip');
    expect(await shown('trip'), ['- C', '- A2', '- B']);
  });

  test('a change writes only the lines that moved', () async {
    final added = await lists.add('trip', lines(['A', 'B', 'C']));
    await lists.insertLine(
      const ChecklistItem(id: 'd', itemId: 'trip', title: 'D'),
      afterId: added.last.id,
    );
    expect((await lists.getForItem('trip')).map((i) => i.sortOrder), [
      0,
      1,
      2,
      3,
    ]);
    await lists.insertLine(
      const ChecklistItem(id: 'e', itemId: 'gone', title: 'E'),
    );
    await lists.restore([
      const ChecklistItem(id: 'f', itemId: 'gone', title: 'F'),
    ]);
    expect((await lists.allByItem()).keys, ['trip']);
  });

  test('goes with its item, and cards hear of it', () async {
    await lists.add('trip', lines(['A']));
    final seen = <int>[];
    final sub = lists.watchByItem().listen((m) => seen.add(m.length));
    await pumpEventQueue();
    await items.delete('trip');
    await pumpEventQueue();
    await sub.cancel();
    expect(seen, [1, 0]);
  });

  test('search finds a task by a line of its checklist', () async {
    await lists.add('trip', lines(['Crème solaire', '50% off']));
    expect((await items.search('creme')).single.id, 'trip');
    expect(await items.search('5%off'), isEmpty);
    expect((await items.search('50% o')).single.id, 'trip');

    final seen = <int>[];
    final sub = items.watchSearch('hut').listen((r) => seen.add(r.length));
    await pumpEventQueue();
    await lists.add('trip', lines(['Hut']));
    await pumpEventQueue();
    await sub.cancel();
    expect(seen, [0, 1]);
  });

  group('the next occurrence', () {
    Future<String> complete() async {
      await items.upsert(
        anItem(
          id: 'trip',
          title: 'Pack',
          status: ItemStatus.nextAction,
          deferUntil: now,
          recurrence: Recurrence.weekly,
        ),
      );
      final [a, _, _] = await lists.add('trip', lines(['A', 'B', 'C']));
      await lists.setDone(a.id, true);
      final next = recurrenceSuccessorId('trip');
      await items.completeWithSuccessor(
        'trip',
        now,
        (c) => nextRecurrenceOf(c, completedAt: now, newId: next),
      );
      return next;
    }

    test(
      'repeats the checklist unticked; the done one keeps its ticks',
      () async {
        final next = await complete();
        expect(await shown(next), ['- A', '- B', '- C']);
        expect(await shown('trip'), ['x A', '- B', '- C']);
        final ids = {
          for (final i in await lists.getForItem(next)) i.id,
          for (final i in await lists.getForItem('trip')) i.id,
        };
        expect(ids, hasLength(6));
      },
    );
  });
}
