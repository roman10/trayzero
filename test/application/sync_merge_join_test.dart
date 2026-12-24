import 'package:cleartray/application/sync/answer_join_request.dart';
import 'package:cleartray/application/sync/join_sync_space.dart';
import 'package:cleartray/application/sync/list_join_requests.dart';
import 'package:cleartray/application/sync/merge_join_reports.dart';
import 'package:cleartray/application/sync/request_to_join.dart';
import 'package:cleartray/application/sync/safety_backup.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/sync/sync_problem.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sync_sim.dart';

/// Joining with Merge (ADR 0020 §9): a backup first, on every way in, and
/// a count of what the first sync did to this device's items.
void main() {
  late SimSpace space;
  setUp(() => space = SimSpace());
  tearDown(() => space.close());

  final day = DateTime.utc(2026, 12, 6, 9);

  ItemRepository items(SimDevice d) => ItemRepository(d.db, d.clock);

  Item item(
    String id,
    String title, {
    ItemStatus status = ItemStatus.nextAction,
    String? contextId,
  }) => Item(
    id: id,
    title: title,
    status: status,
    contextId: contextId,
    createdAt: day,
    updatedAt: day,
  );

  Project project(String id, String title) => Project(
    id: id,
    title: title,
    status: ProjectStatus.active,
    createdAt: day,
    updatedAt: day,
  );

  GtdContext context(String id, String name) =>
      GtdContext(id: id, name: name, icon: 'label', color: 0xFF000000);

  Future<List<String>> titles(SimDevice d) async => [
    for (final row
        in await d.db
            .customSelect('SELECT title FROM items ORDER BY title')
            .get())
      row.read<String>('title'),
  ];

  /// Device `a` in a space with one item; device `b`, not in it, with one
  /// of its own.
  Future<(SimDevice a, SimDevice b)> twoDevices() async {
    final a = await space.device('a');
    await items(a).upsert(item('a1', 'From a'));
    await a.sync();
    final b = await space.device('b', enable: false);
    await items(b).upsert(item('b1', 'Only on b'));
    return (a, b);
  }

  /// Device `b` asks to join and `a` approves; returns `b`'s request,
  /// approved but not yet polled for the key.
  Future<JoinRequest> approved(SimDevice a, SimDevice b, JoinMode mode) async {
    final request = await b.requestToJoin(mode: mode);
    await request.poll();
    final pending = await ListJoinRequests(spaces: a.spaces, clock: a.clock)();
    final approval = await AnswerJoinRequest(spaces: a.spaces)(pending.single);
    await request.poll();
    final confirm = (await approval.poll()) as ConfirmCode;
    expect(await approval.approve(confirm.code), isTrue);
    return request;
  }

  group('backup before a Merge join', () {
    test('runs with the key, before sync is on, holding this device\'s '
        'data', () async {
      final (_, b) = await twoDevices();
      final seen = <String>[];
      await space.enable(
        b,
        mode: JoinMode.merge(
          backUp: () async => seen.add(
            'sync on: ${await b.store.state() != null}, '
            'holding: ${(await titles(b)).join(', ')}',
          ),
        ),
      );
      expect(seen, ['sync on: false, holding: Only on b']);
      expect((await b.store.state())?.enabled, isTrue);
      await space.settle();
      expect(await titles(b), ['From a', 'Only on b']);
    });

    test('is skipped when the device holds nothing of its own', () async {
      await twoDevices();
      final empty = await space.device('empty', enable: false);
      var backedUp = false;
      await space.enable(
        empty,
        mode: JoinMode.merge(backUp: () async => backedUp = true),
      );
      expect(backedUp, isFalse);
      expect((await empty.store.state())?.enabled, isTrue);
    });

    test('not saved: the join stops and nothing changes', () async {
      final (a, b) = await twoDevices();
      await expectLater(
        space.enable(
          b,
          mode: JoinMode.merge(
            backUp: () async => throw const BackupNotSaved(),
          ),
        ),
        throwsA(isA<BackupNotSaved>()),
      );
      expect(await b.store.state(), isNull);
      expect(b.secrets.values, isEmpty);
      expect(await b.store.hasLocalChanges(), isFalse);
      expect(await titles(b), ['Only on b']);
      await a.sync();
      expect(await titles(a), ['From a']);

      // Joining again with a backup goes through.
      await space.enable(b);
      await space.settle();
      expect(await titles(b), ['From a', 'Only on b']);
    });

    test('data edited while the backup is made stops the join', () async {
      final (_, b) = await twoDevices();
      await expectLater(
        space.enable(
          b,
          mode: JoinMode.merge(
            // A widget or notification action writes while the share sheet
            // is open: the edit is in neither the backup nor, for rows the
            // space holds, what joining keeps.
            backUp: () async => items(b).upsert(item('b2', 'Added later')),
          ),
        ),
        throwsA(isA<LocalDataChanged>()),
      );
      expect(await b.store.state(), isNull);
      expect(b.secrets.values, isEmpty);
      expect(await titles(b), ['Added later', 'Only on b']);
    });

    test('made ahead (nearby): kept for a retry while nothing changed, and '
        'an edit since it stops the join', () async {
      final (_, b) = await twoDevices();
      var asked = 0;
      Future<void> backUp() async => asked++;
      final first = await b.joinSyncSpace.backUpForMerge(backUp);
      expect(asked, 1);
      expect(
        await b.joinSyncSpace.backUpForMerge(backUp, earlier: first),
        same(first),
      );
      expect(asked, 1, reason: 'nothing changed since that backup');

      await items(b).upsert(item('b2', 'Added later'));
      await expectLater(
        space.enable(b, mode: JoinMode.mergeBackedUp(first)),
        throwsA(isA<LocalDataChanged>()),
      );
      expect(await b.store.state(), isNull);
      expect(b.secrets.values, isEmpty);

      final second = await b.joinSyncSpace.backUpForMerge(
        backUp,
        earlier: first,
      );
      expect(asked, 2, reason: 'the edit is not in the earlier backup');
      await space.enable(b, mode: JoinMode.mergeBackedUp(second));
      await space.settle();
      expect(await titles(b), ['Added later', 'From a', 'Only on b']);
    });

    test('made ahead with nothing of its own asks for none', () async {
      await twoDevices();
      final empty = await space.device('empty', enable: false);
      var asked = false;
      final backup = await empty.joinSyncSpace.backUpForMerge(
        () async => asked = true,
      );
      expect(asked, isFalse);
      await space.enable(empty, mode: JoinMode.mergeBackedUp(backup));
      expect((await empty.store.state())?.enabled, isTrue);
    });

    test('made ahead with nothing of its own, then data lands while it pairs: '
        'the join stops', () async {
      await twoDevices();
      final empty = await space.device('empty', enable: false);
      final backup = await empty.joinSyncSpace.backUpForMerge(() async {});
      // A widget or notification action writes during pairing; nothing of
      // it was backed up.
      await items(empty).upsert(item('e1', 'Added while pairing'));
      await expectLater(
        space.enable(empty, mode: JoinMode.mergeBackedUp(backup)),
        throwsA(isA<LocalDataChanged>()),
      );
      expect(await empty.store.state(), isNull);
    });

    test('by approval: once the key arrives, and asked again when it was '
        'not saved', () async {
      final (a, b) = await twoDevices();
      var attempts = 0;
      final request = await approved(
        a,
        b,
        JoinMode.merge(
          backUp: () async {
            if (++attempts == 1) throw const BackupNotSaved();
          },
        ),
      );
      expect(attempts, 0, reason: 'nothing happens before the key arrives');

      await expectLater(request.poll(), throwsA(isA<BackupNotSaved>()));
      expect(await b.store.state(), isNull);
      expect(await titles(b), ['Only on b']);

      expect(await request.poll(), isA<JoinedSpaceNow>());
      expect(attempts, 2);
      expect((await b.store.state())?.enabled, isTrue);
    });
  });

  group('what the first sync after a Merge join did', () {
    test('counts this device\'s items added, and those that now have the '
        'shared copy because they differed', () async {
      final phone = await space.device('phone');
      for (final id in ['same', 'edited', 'deleted', 'trashed-both']) {
        await items(phone).upsert(item(id, 'As backed up'));
      }
      await items(phone).upsert(
        item('trashed-both', 'As backed up', status: ItemStatus.trashed),
      );
      await ProjectRepository(phone.db).upsert(project('p-shared', 'Shared'));
      await phone.sync();
      phone.clock.advance(const Duration(days: 7));
      await items(phone).delete('deleted');
      await phone.sync();

      // A tablet that stopped syncing a week ago, then edited.
      final tablet = await space.device('tablet', enable: false);
      for (final id in ['same', 'edited', 'deleted']) {
        await items(tablet).upsert(item(id, 'As backed up'));
      }
      await items(tablet).upsert(
        item('trashed-both', 'Edited in Trash', status: ItemStatus.trashed),
      );
      await items(
        tablet,
      ).upsert(item('edited', 'Edited on the tablet while away'));
      await items(tablet).upsert(item('mine', 'Only on the tablet'));
      await items(
        tablet,
      ).upsert(item('mine-trashed', 'Thrown away', status: ItemStatus.trashed));
      final projects = ProjectRepository(tablet.db);
      await projects.upsert(project('p-shared', 'Renamed on the tablet'));
      await projects.upsert(project('p-mine', 'Tablet project'));

      tablet.clock.advance(const Duration(days: 7));
      await space.enable(tablet);
      expect(tablet.reports.take(), isNull, reason: 'before the first sync');
      await tablet.sync();

      // Added: `mine` and `p-mine` (not the one in the Trash). Now the
      // shared copy: `edited`, `deleted` and `p-shared`. Neither: `same`,
      // alike on both, and `trashed-both`, in the Trash on both.
      expect(tablet.reports.take(), const JoinCounts(added: 2, replaced: 3));
      expect(tablet.reports.take(), isNull, reason: 'taken once');
      expect((await items(tablet).getById('edited'))!.title, 'As backed up');

      // Only the first sync after joining counts.
      await tablet.sync();
      expect(tablet.reports.take(), isNull);
    });

    test('rows alike on both sides count as neither', () async {
      final a = await space.device('a', enable: false);
      final b = await space.device('b', enable: false);
      for (final d in [a, b]) {
        await items(d).upsert(item('x', 'From one backup'));
        await items(d).upsert(item('y', 'From one backup'));
      }
      await space.enable(a);
      await a.sync();
      b.clock.advance(const Duration(hours: 1));
      await space.enable(b);
      await b.sync();
      expect(b.reports.take(), const JoinCounts(added: 0, replaced: 0));
    });

    // ADR 0032: a day saved in two zones has two instants, and a version
    // before the day column sends none.
    for (final (name, change, replaced) in [
      (
        'the same day saved in another zone is no difference',
        (String due) => '$due = $due - 5 * 3600',
        0,
      ),
      (
        'a date written by an older version is no difference',
        (String due) => "${due.replaceAll('_at', '_date')} = ''",
        0,
      ),
      (
        'a date there and a moment here is one',
        (String due) => '${due.replaceAll('_at', '_date')} = NULL',
        2,
      ),
    ]) {
      test(name, () async {
        final a = await space.device('a', enable: false);
        final b = await space.device('b', enable: false);
        final may10 = DateTime(2026, 5, 10);
        for (final d in [a, b]) {
          await items(d).upsert(item('x', 'Due').copyWith(dueAt: may10));
          await items(d).upsert(
            item(
              'y',
              'Fair',
              status: ItemStatus.calendar,
            ).copyWith(dueAt: may10, isAllDay: true),
          );
          await ProjectRepository(
            d.db,
          ).upsert(project('p', 'Move').copyWith(dueAt: may10));
        }
        for (final table in ['items', 'projects']) {
          await a.db.customStatement('UPDATE $table SET ${change('due_at')}');
        }
        await space.enable(a);
        await a.sync();
        b.clock.advance(const Duration(hours: 1));
        await space.enable(b);
        await b.sync();
        // An all-day item is its day either way.
        expect(b.reports.take(), JoinCounts(added: 0, replaced: replaced));
      });
    }

    test('a context merged with its namesake is no difference', () async {
      final a = await space.device('a', enable: false);
      final b = await space.device('b', enable: false);
      // The same item, filed under a context of the same name that each
      // device made on its own.
      await ContextRepository(a.db).upsert(context('ctx-a', 'Errands'));
      await items(a).upsert(item('x', 'Shared', contextId: 'ctx-a'));
      await ContextRepository(b.db).upsert(context('ctx-b', 'Errands'));
      await items(b).upsert(item('x', 'Shared', contextId: 'ctx-b'));
      await space.enable(a);
      await a.sync();
      b.clock.advance(const Duration(hours: 1));
      await space.enable(b);
      await b.sync();
      expect(b.reports.take(), const JoinCounts(added: 0, replaced: 0));
      expect((await items(b).getById('x'))!.contextId, 'ctx-a');
    });

    test('reports what the first sync could see of the space', () async {
      final phone = await space.device('phone');
      final mac = await space.device('mac');
      await items(phone).upsert(item('p', 'Phone item'));
      await phone.sync();
      // The Mac's item has not reached the folder yet.
      await items(mac).upsert(item('m', 'Mac item'));

      final tablet = await space.device('tablet', enable: false);
      await items(tablet).upsert(item('p', 'Older phone item'));
      await items(tablet).upsert(item('m', 'Older Mac item'));
      tablet.clock.advance(const Duration(minutes: 1));
      await space.enable(tablet);
      await tablet.sync();
      // `p` now has the shared copy; `m` looked like the tablet's alone.
      expect(tablet.reports.take(), const JoinCounts(added: 1, replaced: 1));

      // Later syncs still take the space's copy, without a new report.
      await space.settle();
      expect(tablet.reports.take(), isNull);
      expect((await items(tablet).getById('m'))!.title, 'Mac item');
    });

    test('a device without data of its own has nothing to report', () async {
      await twoDevices();
      final empty = await space.device('empty', enable: false);
      await space.enable(empty);
      await empty.sync();
      expect(empty.reports.take(), const JoinCounts(added: 0, replaced: 0));
    });

    test('replacing does not count', () async {
      final (_, b) = await twoDevices();
      await space.enable(b, mode: const JoinMode.replace(backUp: noBackup));
      await b.sync();
      expect(b.reports.take(), isNull);
    });

    test('a failed first sync keeps the count for the next one', () async {
      final (a, b) = await twoDevices();
      await items(b).upsert(item('a1', 'Older a1'));
      b.clock.advance(const Duration(minutes: 1));
      await space.enable(b);
      // The first exchange fails and rolls back.
      await b.db.customStatement(
        'CREATE TRIGGER fail_apply BEFORE UPDATE ON items '
        "BEGIN SELECT RAISE(ABORT, 'interrupted'); END",
      );
      await expectLater(b.sync(), throwsA(anything));
      expect(b.reports.take(), isNull);
      await b.db.customStatement('DROP TRIGGER fail_apply');
      await b.sync();
      expect(b.reports.take(), const JoinCounts(added: 1, replaced: 1));
      expect(a, isNotNull);
    });
  });
}
