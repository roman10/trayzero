import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/db/distinct_rows.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/list_entrance.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  late AppDatabase db;
  late ItemRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = ItemRepository(db, FakeClock(DateTime(2026, 12, 5, 9)));
  });
  tearDown(() => db.close());

  test('an item write re-emits only the lists whose rows changed', () async {
    await repo.upsert(anItem(id: 'w', status: ItemStatus.waiting));
    await repo.upsert(anItem(id: 'i', status: ItemStatus.inbox));
    final waiting = <List<Item>>[];
    final inbox = <List<Item>>[];
    final counts = <int>[];
    final subs = [
      repo.watchByStatus(ItemStatus.waiting).listen(waiting.add),
      repo.watchInbox().listen(inbox.add),
      repo.watchInboxCount().listen(counts.add),
    ];
    await pumpEventQueue();
    expect([waiting.length, inbox.length, counts.length], [1, 1, 1]);

    // Editing the Inbox item leaves Waiting For and the count unchanged.
    final edited = (await repo.getById('i'))!.copyWith(title: 'Edited');
    await repo.upsert(edited);
    await pumpEventQueue();
    expect(waiting, hasLength(1));
    expect(counts, hasLength(1));
    expect(inbox, hasLength(2));
    expect(inbox.last.single.title, 'Edited');

    // A change to its own rows still reaches Waiting For.
    await repo.upsert(anItem(id: 'w2', status: ItemStatus.waiting));
    await pumpEventQueue();
    expect(waiting.last.map((i) => i.id), containsAll(['w', 'w2']));
    for (final s in subs) {
      await s.cancel();
    }
  });

  test('a new time zone re-emits unchanged rows, once', () async {
    await repo.upsert(
      anItem(id: 'w', status: ItemStatus.waiting).copyWith(
        dueAt: DateTime(2026, 12, 24, 15, 30),
      ),
    );
    final waiting = <List<Item>>[];
    final sub = repo.watchByStatus(ItemStatus.waiting).listen(waiting.add);
    await pumpEventQueue();

    rereadAllRows(db);
    await pumpEventQueue();
    expect(waiting, hasLength(2));
    expect(identical(waiting[0].single, waiting[1].single), isFalse);

    // De-duplication is back afterwards.
    await repo.upsert(anItem(id: 'i', status: ItemStatus.inbox));
    await pumpEventQueue();
    expect(waiting, hasLength(2));
    await sub.cancel();
  });

  test('list entrance animations are claimed once per launch', () {
    ListEntrance.reset();
    expect(ListEntrance.claim('inbox'), isTrue);
    expect(ListEntrance.claim('inbox'), isFalse);
    expect(ListEntrance.claim('do'), isTrue);
    ListEntrance.reset();
  });
}
