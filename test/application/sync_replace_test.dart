import 'dart:io';

import 'package:cleartray/application/sync/answer_join_request.dart';
import 'package:cleartray/application/sync/join_sync_space.dart';
import 'package:cleartray/application/sync/list_join_requests.dart';
import 'package:cleartray/application/sync/request_to_join.dart';
import 'package:cleartray/application/sync/safety_backup.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/sync/attachment_sync_store.dart';
import 'package:cleartray/data/sync/sync_space.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/sync/sync_problem.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/sync_sim.dart';

/// Joining a space with data of one's own, and giving that data up for the
/// space's (ADR 0020 §9, Replace this device's data).
void main() {
  late SimSpace space;
  setUp(() => space = SimSpace());
  tearDown(() => space.close());

  final day = DateTime.utc(2026, 12, 6, 9);
  final due = DateTime.utc(2026, 12, 8, 15);

  ItemRepository items(SimDevice d) => ItemRepository(d.db, d.clock);

  Item item(String id, String title, {DateTime? dueAt}) => Item(
    id: id,
    title: title,
    status: ItemStatus.nextAction,
    dueAt: dueAt,
    createdAt: day,
    updatedAt: day,
  );

  Future<List<String>> titles(SimDevice d) async => [
    for (final row
        in await d.db
            .customSelect('SELECT title FROM items ORDER BY title')
            .get())
      row.read<String>('title'),
  ];

  Future<List<String>> areaNames(SimDevice d) async => [
    for (final row
        in await d.db
            .customSelect('SELECT name FROM areas ORDER BY name')
            .get())
      row.read<String>('name'),
  ];

  /// Device `a` in a space with two items and an area, all published; and a
  /// device `b` that is not in it, with data of its own.
  Future<(SimDevice a, SimDevice b)> setUp2() async {
    final a = await space.device('a');
    await items(a).upsert(item('a1', 'From a, one', dueAt: due));
    await items(a).upsert(item('a2', 'From a, two'));
    await AreaRepository(
      a.db,
    ).upsert(const Area(id: 'area-a', name: 'Shared area'));
    await a.sync();
    final b = await space.device('b', enable: false);
    await items(b).upsert(item('b1', 'Only on b', dueAt: due));
    await AreaRepository(
      b.db,
    ).upsert(const Area(id: 'area-b', name: 'Only on b'));
    await b.db.customStatement(
      'INSERT INTO calendar_mirrors '
      '(calendar_id, event_id, item_id, is_current) '
      "VALUES ('cal', 'event-1', 'b1', 1)",
    );
    return (a, b);
  }

  test('merging keeps both sides, as joining always did', () async {
    final (a, b) = await setUp2();
    await space.enable(b);
    await space.settle();
    expect(await titles(b), ['From a, one', 'From a, two', 'Only on b']);
    expect(await titles(a), await titles(b));
  });

  group('replacing', () {
    test('backs up first, then holds exactly the space\'s data', () async {
      final (a, b) = await setUp2();
      b.notifications.pending[notificationIdFor('b1', 1)] = null;

      final seenByBackup = <List<String>>[];
      await space.enable(
        b,
        mode: JoinMode.replace(
          backUp: () async => seenByBackup.add(await titles(b)),
        ),
      );

      // The backup ran while the device still held its own data.
      expect(seenByBackup, [
        ['Only on b'],
      ]);
      expect(await titles(b), ['From a, one', 'From a, two']);
      expect(await areaNames(b), ['Shared area']);
      expect((await b.store.state())?.enabled, isTrue);
      // Nothing of what was given up is waiting to go to the space.
      expect(await b.store.hasLocalChanges(), isFalse);

      await space.settle();
      expect(await titles(a), ['From a, one', 'From a, two']);
      expect(await b.syncedContent(), await a.syncedContent());
    });

    test('keeps what belongs to the device, not the space', () async {
      SharedPreferences.setMockInitialValues({'today_enabled': true});
      final prefs = await SharedPreferences.getInstance();
      final (a, b) = await setUp2();
      // A photo of a's, with its file, that b will receive.
      File('${a.dataDir.path}/shared.jpg').writeAsBytesSync([1]);
      await a.db
          .into(a.db.attachments)
          .insert(
            AttachmentsCompanion.insert(
              id: 'att-shared',
              itemId: 'a1',
              kind: 'image',
              path: 'shared.jpg',
              createdAt: day,
            ),
          );
      await a.sync();
      // b's own: a device that was in the space before holds a1 again, and
      // a photo of b1 that the space does not have.
      await items(b).upsert(item('a1', 'Old a1'));
      for (final id in ['a1', 'b1']) {
        await b.db.customStatement(
          'INSERT INTO inbox_widget_receipts '
          "(item_id, token, successor_id, can_undo) VALUES ('$id', 't-$id', "
          'NULL, 1)',
        );
      }
      await b.db.customStatement(
        'INSERT INTO import_batches (id, fingerprint, mindwtr_receipt) VALUES '
        "('batch-1', 'fp', 'receipt')",
      );
      for (final name in ['gone.jpg', 'shared.jpg']) {
        File('${b.dataDir.path}/$name').writeAsBytesSync([2]);
      }
      for (final (id, itemId, path) in [
        ('att-gone', 'b1', 'gone.jpg'),
        ('att-shared', 'a1', 'shared.jpg'),
      ]) {
        await b.db
            .into(b.db.attachments)
            .insert(
              AttachmentsCompanion.insert(
                id: id,
                itemId: itemId,
                kind: 'image',
                path: path,
                createdAt: day,
              ),
            );
      }

      await space.enable(b, mode: JoinMode.replace(backUp: () async {}));

      Future<List<String>> column(String sql, String c) async => [
        for (final r in await b.db.customSelect(sql).get()) r.read<String>(c),
      ];
      expect(
        await column('SELECT event_id FROM calendar_mirrors', 'event_id'),
        ['event-1'],
      );
      // A receipt follows its item: kept for the one the space has too, gone
      // with the one it does not.
      expect(
        await column('SELECT item_id FROM inbox_widget_receipts', 'item_id'),
        ['a1'],
      );
      expect(await column('SELECT id FROM import_batches', 'id'), ['batch-1']);
      // Files are not touched here. The photo whose row is gone is queued
      // for deletion; so is the space's one, whose row arrives without a
      // file and is fetched again by the usual sync.
      expect(File('${b.dataDir.path}/gone.jpg').existsSync(), isTrue);
      expect(File('${b.dataDir.path}/shared.jpg').existsSync(), isTrue);
      expect(
        await AttachmentSyncStore(b.db).removedFiles(),
        unorderedEquals(['gone.jpg', 'shared.jpg']),
      );
      expect(await column('SELECT id FROM attachments', 'id'), ['att-shared']);
      expect(prefs.getBool('today_enabled'), isTrue);
    });

    test('data edited after the backup stops the replace', () async {
      final (_, b) = await setUp2();
      await expectLater(
        space.enable(
          b,
          mode: JoinMode.replace(
            // A notification action or widget writes while the share sheet
            // is open.
            backUp: () async => items(b).upsert(item('b2', 'Added later')),
          ),
        ),
        throwsA(isA<LocalDataChanged>()),
      );
      expect(await titles(b), ['Added later', 'Only on b']);
      expect(await b.store.state(), isNull);
      expect(b.secrets.values, isEmpty);
      // Backing up again, with nothing changing meanwhile, goes through.
      await space.enable(b, mode: JoinMode.replace(backUp: () async {}));
      expect(await titles(b), ['From a, one', 'From a, two']);
    });

    test('re-arms reminders to the space\'s items', () async {
      final (_, b) = await setUp2();
      final gone = notificationIdFor('b1', 1);
      final arrived = notificationIdFor('a1', 1);
      b.notifications.pending[gone] = null;

      await space.enable(b, mode: JoinMode.replace(backUp: () async {}));

      expect(b.notifications.pending.keys, contains(arrived));
      expect(b.notifications.pending.keys, isNot(contains(gone)));
    });

    test('also works by approval, once the key arrives', () async {
      final (a, b) = await setUp2();
      var backedUp = 0;
      final request = await b.requestToJoin(
        mode: JoinMode.replace(backUp: () async => backedUp++),
      );
      await request.poll();
      final pending = await ListJoinRequests(
        spaces: a.spaces,
        clock: a.clock,
      )();
      final approval = await AnswerJoinRequest(spaces: a.spaces)(
        pending.single,
      );
      await request.poll();
      final confirm = (await approval.poll()) as ConfirmCode;
      expect(backedUp, 0, reason: 'nothing happens before the key arrives');
      expect(await titles(b), ['Only on b']);

      expect(await approval.approve(confirm.code), isTrue);
      expect(await request.poll(), isA<JoinedSpaceNow>());
      expect(backedUp, 1);
      expect(await titles(b), ['From a, one', 'From a, two']);
    });

    test('a backup not saved on approval is asked for again', () async {
      final (a, b) = await setUp2();
      var attempts = 0;
      final request = await b.requestToJoin(
        mode: JoinMode.replace(
          backUp: () async {
            if (++attempts == 1) throw const BackupNotSaved();
          },
        ),
      );
      await request.poll();
      final pending = await ListJoinRequests(
        spaces: a.spaces,
        clock: a.clock,
      )();
      final approval = await AnswerJoinRequest(spaces: a.spaces)(
        pending.single,
      );
      await request.poll();
      final confirm = (await approval.poll()) as ConfirmCode;
      expect(await approval.approve(confirm.code), isTrue);

      await expectLater(request.poll(), throwsA(isA<BackupNotSaved>()));
      expect(await titles(b), ['Only on b']);
      expect(await b.store.state(), isNull);

      expect(await request.poll(), isA<JoinedSpaceNow>());
      expect(attempts, 2);
      expect(await titles(b), ['From a, one', 'From a, two']);
    });

    test('a backup that was not saved changes nothing', () async {
      final (_, b) = await setUp2();
      await expectLater(
        space.enable(
          b,
          mode: JoinMode.replace(
            backUp: () async => throw const BackupNotSaved(),
          ),
        ),
        throwsA(isA<BackupNotSaved>()),
      );

      expect(await titles(b), ['Only on b']);
      expect(await b.store.state(), isNull);
      expect(b.secrets.values, isEmpty);
      // The device can still join, either way.
      await space.enable(b, mode: JoinMode.replace(backUp: () async {}));
      expect(await titles(b), ['From a, one', 'From a, two']);
    });

    test('an interruption midway leaves the device as it was', () async {
      final (_, b) = await setUp2();
      // Loading the space's area fails after the device's rows are gone.
      await b.db.customStatement(
        'CREATE TRIGGER fail_load BEFORE INSERT ON areas '
        "WHEN NEW.name = 'Shared area' "
        "BEGIN SELECT RAISE(ABORT, 'interrupted'); END",
      );
      await expectLater(
        space.enable(b, mode: JoinMode.replace(backUp: () async {})),
        throwsA(predicate((e) => e.toString().contains('interrupted'))),
      );

      expect(await titles(b), ['Only on b']);
      expect(await areaNames(b), ['Only on b']);
      expect(await b.store.state(), isNull);
      expect(await b.store.hasLocalChanges(), isFalse);
      final rows = await b.db
          .customSelect('SELECT COUNT(*) AS n FROM calendar_mirrors')
          .getSingle();
      expect(rows.read<int>('n'), 1);
      expect(b.secrets.values, isEmpty);

      // Once whatever stopped it is gone, it goes through.
      await b.db.customStatement('DROP TRIGGER fail_load');
      await space.enable(b, mode: JoinMode.replace(backUp: () async {}));
      expect(await titles(b), ['From a, one', 'From a, two']);
    });

    test('a space with nothing in it yet is refused, nothing lost', () async {
      final a = await space.device('a'); // Created, never synced.
      final b = await space.device('b', enable: false);
      await items(b).upsert(item('b1', 'Only on b'));
      var backedUp = false;
      await expectLater(
        space.enable(
          b,
          mode: JoinMode.replace(backUp: () async => backedUp = true),
        ),
        throwsA(isA<NothingToReplaceWith>()),
      );
      expect(backedUp, isFalse);
      expect(await titles(b), ['Only on b']);
      expect(a, isNotNull);
    });

    test(
      'works from a snapshot when the space has pruned its segments',
      () async {
        space.snapshotEvery = 3;
        final a = await space.device('a');
        for (var i = 0; i < 6; i++) {
          await items(a).upsert(item('a$i', 'A $i'));
          await a.sync();
        }
        final c = await space.device('c');
        await space.settle();
        await space.settle();
        final dir = await SyncSpace.open(space.storage, space.key!);
        expect(await dir.snapshotNumbers('a'), isNotEmpty);
        expect(await dir.segmentSeqs('a'), isNot(contains(1)));
        final b = await space.device('b', enable: false);
        await items(b).upsert(item('b1', 'Only on b'));

        await space.enable(b, mode: JoinMode.replace(backUp: () async {}));
        await space.settle();
        expect(await titles(b), await titles(a));
        expect(await titles(b), isNot(contains('Only on b')));
        expect(await b.syncedContent(), await c.syncedContent());
      },
    );

    test('the device offers the choice only when it holds data', () async {
      await setUp2();
      final empty = await space.device('empty', enable: false);
      expect(await empty.store.holdsData(), isFalse);
      final b = await space.device('b2', enable: false);
      await items(b).upsert(item('b1', 'Mine'));
      expect(await b.store.holdsData(), isTrue);
    });
  });
}
