import 'dart:convert';

import 'package:drift/drift.dart' show Variable;

import 'package:cleartray/application/backup_service.dart';
import 'package:cleartray/application/sync/join_sync_space.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/core/sync_location.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/attachment_repository.dart';
import 'package:cleartray/data/repositories/checklist_repository.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/review_repository.dart';
import 'package:cleartray/data/repositories/tag_repository.dart';
import 'package:cleartray/data/sync/away_journal.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/recurrence/recurrence_policy.dart';
import 'package:cleartray/domain/recurrence/successor_id.dart';
import 'package:cleartray/domain/sync/hlc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/backup_files_fake.dart';
import '../support/sync_sim.dart';

/// A device that left its space and joins it again with Merge keeps the
/// changes it made that never reached the space, and those made since
/// leaving, where they are newer (ADR 0020 §9).
void main() {
  late SimSpace space;
  late SimDevice mac;
  late SimDevice phone;
  setUp(() => space = SimSpace());
  tearDown(() => space.close());

  final day = DateTime.utc(2026, 12, 6, 9);

  ItemRepository items(SimDevice d) => ItemRepository(d.db, d.clock);

  Item item(String id, String title, {Recurrence? recurrence}) => Item(
    id: id,
    title: title,
    status: ItemStatus.nextAction,
    recurrence: recurrence,
    dueAt: recurrence == null ? null : day,
    createdAt: day,
    updatedAt: day,
  );

  Future<void> rename(SimDevice d, String id, String title) async {
    final current = (await items(d).getById(id))!;
    await items(
      d,
    ).upsert(current.copyWith(title: title, updatedAt: d.clock.now()));
  }

  Future<void> complete(SimDevice d, String id) async {
    final now = d.clock.now();
    await items(d).completeWithSuccessor(
      id,
      now,
      (current) => nextRecurrenceOf(
        current,
        completedAt: now,
        newId: recurrenceSuccessorId(current.id),
      ),
    );
  }

  void advance(Duration by) {
    for (final d in space.devices) {
      d.clock.advance(by);
    }
  }

  Future<String?> titleOf(SimDevice d, String id) async =>
      (await items(d).getById(id))?.title;

  Future<int> outboxCount(SimDevice d) async =>
      (await d.db.select(d.db.syncOutbox).get()).length;

  /// The Mac and the phone in one space, both holding [seed].
  Future<void> paired(List<Item> seed) async {
    mac = await space.device('mac');
    for (final i in seed) {
      await items(mac).upsert(i);
    }
    await mac.sync();
    phone = await space.device('phone');
    await space.settle();
  }

  /// Joins the space again with [mode], as "Pair again" does after leaving.
  Future<void> rejoin({JoinMode mode = simMerge}) =>
      space.enable(phone, mode: mode);

  test('changes made offline and after leaving survive joining again with '
      'Merge', () async {
    final water = item('water', 'Water plants', recurrence: Recurrence.daily);
    await paired([
      water,
      item('call', 'Call mum'),
      item('milk', 'Buy milk'),
      item('bike', 'Fix bike'),
      item('old', 'Old idea'),
    ]);

    // The phone stops reaching the Mac. It completes the repeating item,
    // and a sync that cannot publish logs that in a segment.
    advance(const Duration(days: 1));
    await complete(phone, 'water');
    await phone.store.exchange(
      const [],
      phone.clock.now().millisecondsSinceEpoch,
    );
    expect(await phone.store.unpublished(), isNotEmpty);
    // Then edits that only wait in the outbox.
    advance(const Duration(hours: 1));
    await rename(phone, 'call', 'Call mum on Sunday');
    await rename(phone, 'milk', 'Buy oat milk');

    // Later, the Mac edits one of those and another item.
    advance(const Duration(hours: 2));
    await rename(mac, 'milk', 'Buy milk and eggs');
    await rename(mac, 'bike', 'Fix bike brakes');
    await mac.sync();

    // Days later the phone leaves the space ("Pair again"), and goes on.
    advance(const Duration(days: 2));
    await phone.store.leave();
    expect(await phone.store.awayJournal(), isNotNull);
    advance(const Duration(days: 1));
    await items(phone).delete('old');
    await items(phone).upsert(item('new', 'Made while away'));

    advance(const Duration(days: 10));
    await rejoin();
    expect(await phone.store.awayJournal(), isNull);
    await space.settle();

    for (final d in [mac, phone]) {
      final completed = (await items(d).getById('water'))!;
      expect(completed.status, ItemStatus.done, reason: d.name);
      final successor = (await items(
        d,
      ).getById(recurrenceSuccessorId('water')))!;
      expect(successor.status, ItemStatus.nextAction, reason: d.name);
      final open = await d.db
          .customSelect(
            "SELECT id FROM items WHERE title = 'Water plants' "
            "AND status <> 'done'",
          )
          .get();
      expect(open.map((r) => r.read<String>('id')), [successor.id]);
      // Made away and newer: kept.
      expect(await titleOf(d, 'call'), 'Call mum on Sunday', reason: d.name);
      // Made away but older than the Mac's edit: the Mac's wins.
      expect(await titleOf(d, 'milk'), 'Buy milk and eggs', reason: d.name);
      // Not touched away: the space's copy.
      expect(await titleOf(d, 'bike'), 'Fix bike brakes', reason: d.name);
      // Deleted and added away.
      expect(await titleOf(d, 'old'), isNull, reason: d.name);
      expect(await titleOf(d, 'new'), 'Made while away', reason: d.name);
    }
    expect(await phone.syncedContent(), await mac.syncedContent());
  });

  Future<List<String>> openTitled(SimDevice d, String title) async => [
    for (final r
        in await d.db
            .customSelect(
              "SELECT id FROM items WHERE title = ? AND status <> 'done' "
              'ORDER BY id',
              variables: [Variable.withString(title)],
            )
            .get())
      r.read<String>('id'),
  ];

  test('the same occurrence completed on both devices while apart leaves one '
      'next occurrence', () async {
    await paired([item('water', 'Water', recurrence: Recurrence.daily)]);
    await phone.store.leave();
    advance(const Duration(hours: 1));
    await complete(phone, 'water');
    advance(const Duration(hours: 1));
    await complete(mac, 'water');
    await mac.sync();

    await rejoin();
    await space.settle();
    final successor = recurrenceSuccessorId('water');
    for (final d in [mac, phone]) {
      expect((await items(d).getById('water'))!.status, ItemStatus.done);
      expect(await openTitled(d, 'Water'), [successor], reason: d.name);
    }
    expect(await phone.syncedContent(), await mac.syncedContent());
  });

  test('a completion undone while away stays undone', () async {
    await paired([item('water', 'Water', recurrence: Recurrence.daily)]);
    await phone.store.leave();
    advance(const Duration(hours: 1));
    await complete(phone, 'water');
    // Undo: the next occurrence goes, the item is open again.
    final successor = recurrenceSuccessorId('water');
    await items(phone).delete(successor);
    final done = (await items(phone).getById('water'))!;
    await items(phone).upsert(
      done.copyWith(
        status: ItemStatus.nextAction,
        clearCompletedAt: true,
        clearPreviousStatus: true,
      ),
    );

    await rejoin();
    await space.settle();
    for (final d in [mac, phone]) {
      expect(await items(d).getById(successor), isNull, reason: d.name);
      expect(await openTitled(d, 'Water'), ['water'], reason: d.name);
    }
  });

  test('a completion made away and a later rename on the other device both '
      'stand', () async {
    await paired([item('water', 'Water', recurrence: Recurrence.daily)]);
    await phone.store.leave();
    advance(const Duration(hours: 1));
    await complete(phone, 'water');
    advance(const Duration(hours: 1));
    await rename(mac, 'water', 'Water the plants');
    await mac.sync();

    await rejoin();
    await space.settle();
    for (final d in [mac, phone]) {
      final water = (await items(d).getById('water'))!;
      expect(water.status, ItemStatus.done, reason: d.name);
      expect(water.title, 'Water the plants', reason: d.name);
    }
  });

  test('leaving and joining again a second time keeps the second time\'s '
      'changes too', () async {
    await paired([item('a', 'A'), item('b', 'B')]);
    await phone.store.leave();
    advance(const Duration(hours: 1));
    await rename(phone, 'a', 'A, first time away');
    await rejoin();
    await space.settle();

    await phone.store.leave();
    advance(const Duration(hours: 1));
    await rename(phone, 'b', 'B, second time away');
    await rejoin();
    await space.settle();
    for (final d in [mac, phone]) {
      expect(await titleOf(d, 'a'), 'A, first time away', reason: d.name);
      expect(await titleOf(d, 'b'), 'B, second time away', reason: d.name);
    }
  });

  test(
    'opening the database gives up changes kept longer than 180 days',
    () async {
      await paired([item('a', 'A')]);
      await phone.store.leave();
      await rename(phone, 'a', 'Away');

      advance(const Duration(days: 1));
      final fresh = await space.copyOf(phone, 'phone reopened soon');
      expect(await fresh.store.awayJournal(), isNotNull);
      expect(await outboxCount(fresh), 1);

      advance(awayJournalKeptFor);
      final late = await space.copyOf(phone, 'phone reopened late');
      expect(await late.store.awayJournal(), isNull);
      expect(await outboxCount(late), 0);
    },
  );

  test('an edit made away loses to a newer one, and a row not touched away '
      'takes the space\'s copy', () async {
    await paired([item('a', 'A'), item('b', 'B')]);
    await phone.store.leave();
    advance(const Duration(hours: 1));
    await rename(phone, 'a', 'A from the phone');
    advance(const Duration(hours: 1));
    await rename(mac, 'a', 'A from the Mac');
    await rename(mac, 'b', 'B from the Mac');
    await mac.sync();

    advance(const Duration(hours: 1));
    await rejoin();
    await space.settle();
    for (final d in [mac, phone]) {
      expect(await titleOf(d, 'a'), 'A from the Mac', reason: d.name);
      expect(await titleOf(d, 'b'), 'B from the Mac', reason: d.name);
    }
  });

  test('joining with Replace gives the changes up', () async {
    await paired([item('a', 'A')]);
    await phone.store.leave();
    advance(const Duration(hours: 1));
    await rename(phone, 'a', 'A from the phone');

    await rejoin(mode: const JoinMode.replace(backUp: noBackup));
    await space.settle();
    expect(await phone.store.awayJournal(), isNull);
    for (final d in [mac, phone]) {
      expect(await titleOf(d, 'a'), 'A', reason: d.name);
    }
  });

  test('joining or creating another space gives the changes up', () async {
    await paired([item('a', 'A')]);
    await phone.store.leave();
    advance(const Duration(hours: 1));
    await rename(phone, 'a', 'A from the phone');
    expect(await outboxCount(phone), 1);

    await phone.store.enable(
      deviceId: 'phone-elsewhere',
      spaceId: 'another space',
      deviceName: 'Phone',
      location: const FolderLocation(handle: 'other', label: 'Other'),
    );
    expect(await phone.store.awayJournal(), isNull);
    final waiting = await phone.db.select(phone.db.syncOutbox).get();
    // Only what the phone holds, as held from before sync.
    expect(waiting, isNotEmpty);
    expect(
      waiting.every(
        (o) => o.kind == 'insert' && Hlc.isHeldBeforeSync(o.changedAt!),
      ),
      isTrue,
    );
    expect(await phone.db.select(phone.db.syncAway).get(), isEmpty);
  });

  test('restoring a backup while away gives the changes up', () async {
    await paired([item('a', 'A'), item('b', 'B')]);
    final backup = _backup(phone);
    final saved = jsonDecode(await backup.exportJson()) as Map<String, Object?>;

    await phone.store.leave();
    advance(const Duration(hours: 1));
    await rename(phone, 'b', 'B from the phone');
    await backup.import(saved);
    expect(await titleOf(phone, 'b'), 'B');
    expect(await phone.store.awayJournal(), isNull);
    expect(await outboxCount(phone), 0);

    // Restored values, old, do not go out as new on joining again.
    advance(const Duration(hours: 1));
    await rename(mac, 'a', 'A from the Mac');
    await mac.sync();
    await rejoin();
    await space.settle();
    for (final d in [mac, phone]) {
      expect(await titleOf(d, 'a'), 'A from the Mac', reason: d.name);
      expect(await titleOf(d, 'b'), 'B', reason: d.name);
    }
  });

  test('capture records while away, and stops once the changes are given '
      'up', () async {
    await paired([item('a', 'A')]);
    await rename(phone, 'a', 'Before leaving');
    await phone.store.leave();
    // What waited when the phone left is kept.
    expect(await outboxCount(phone), 1);
    await rename(phone, 'a', 'Away');
    expect(await outboxCount(phone), 2);

    await discardAwayJournal(phone.db);
    expect(await outboxCount(phone), 0);
    await rename(phone, 'a', 'Not recorded');
    expect(await outboxCount(phone), 0);
  });

  test('rows held from before sync that never went out are not kept as '
      'changes', () async {
    mac = await space.device('mac');
    phone = await space.device('phone', enable: false);
    await items(phone).upsert(item('p', 'On the phone'));
    await rejoin();
    // Left before its first sync: only held rows wait.
    await phone.store.leave();
    expect(await outboxCount(phone), 0);
    expect(await phone.store.awayJournal(), isNotNull);
  });

  test('changes kept longer than 180 days are given up', () async {
    await paired([item('a', 'A')]);
    await phone.store.leave();
    await rename(phone, 'a', 'Away');

    advance(awayJournalKeptFor - const Duration(minutes: 1));
    await expireAwayJournal(phone.db);
    expect(await phone.store.awayJournal(), isNotNull);
    expect(await outboxCount(phone), 1);

    advance(const Duration(minutes: 2));
    await expireAwayJournal(phone.db);
    expect(await phone.store.awayJournal(), isNull);
    expect(await outboxCount(phone), 0);
    await rename(phone, 'a', 'Not recorded');
    expect(await outboxCount(phone), 0);
  });

  test('the changes kept change neither what Merge backs up nor whether the '
      'device holds data', () async {
    await paired([item('a', 'A')]);
    await phone.store.leave();
    final fingerprint = await phone.store.contentFingerprint();
    // A change recorded, then undone: the data is as it was.
    await rename(phone, 'a', 'Away');
    await rename(phone, 'a', 'A');
    expect(await outboxCount(phone), 2);
    expect(await phone.store.contentFingerprint(), fingerprint);
    expect(await phone.store.holdsData(), isTrue);
  });
}

BackupService _backup(SimDevice d) => BackupService(
  database: d.db,
  attachments: AttachmentRepository(d.db, d.clock, FixedIdGenerator([])),
  reviews: ReviewRepository(d.db),
  files: MemoryBackupFiles(),
  items: ItemRepository(d.db, d.clock),
  projects: ProjectRepository(d.db),
  contexts: ContextRepository(d.db),
  tags: TagRepository(d.db),
  checklists: ChecklistRepository(d.db, FixedIdGenerator()),
  areas: AreaRepository(d.db),
  clock: d.clock,
);
