import 'dart:typed_data';

import 'package:cleartray/application/sync/device_identity.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/tag_repository.dart';
import 'package:cleartray/data/sync/sync_space.dart';
import 'package:cleartray/data/sync/sync_store.dart';
import 'package:cleartray/domain/sync/sync_snapshot.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sync_sim.dart';

void main() {
  late SimSpace space;
  setUp(() {
    space = SimSpace()..snapshotEvery = 3;
  });
  tearDown(() => space.close());

  final day = DateTime(2026, 12, 6);
  Item item(String id, String title) => Item(
    id: id,
    title: title,
    status: ItemStatus.nextAction,
    createdAt: day,
    updatedAt: day,
  );
  ItemRepository items(SimDevice d) => ItemRepository(d.db, d.clock);

  Future<SyncSpace> opened() => SyncSpace.open(space.storage, space.key!);

  Future<void> expectConverged() async {
    final first = await space.devices.first.syncedContent();
    for (final d in space.devices.skip(1)) {
      expect(await d.syncedContent(), first, reason: '${d.name} differs');
    }
  }

  /// A device writes `count` items, one segment each.
  Future<void> write(SimDevice d, String prefix, int count) async {
    for (var i = 0; i < count; i++) {
      await items(d).upsert(item('$prefix$i', '$prefix $i'));
      await d.sync();
    }
  }

  /// Every device reads, records what it read, and housekeeps, a few times.
  Future<void> rounds([int count = 4]) async {
    for (var i = 0; i < count; i++) {
      await space.settle();
    }
  }

  Future<List<Map<String, Object?>>> rowStates(SimDevice d) async => [
    for (final row
        in await d.db
            .customSelect(
              'SELECT table_name, row_id, hlc, deleted, field_clocks '
              'FROM sync_rows ORDER BY table_name, row_id',
            )
            .get())
      row.data,
  ];

  group('writing and pruning', () {
    test('a snapshot is written, and segments everyone has read go', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await write(a, 'a', 5);
      await rounds();

      final dir = await opened();
      expect(await dir.snapshotNumbers('a'), isNotEmpty);
      expect(await dir.segmentSeqs('a'), isNot(contains(1)));
      final record = (await dir.readDevice('a'))!;
      expect(record.pruned, greaterThan(0));
      expect(record.snapshot, isNotNull);
      // The newest segment is always kept: it is where numbering goes on.
      expect(await dir.segmentSeqs('a'), isNotEmpty);
      final positions = await a.store.logPositions();
      expect(positions.first, record.pruned + 1);
      expect(positions.logged, greaterThanOrEqualTo(positions.first));
      expect(await items(b).allActive(), hasLength(5));
      await expectConverged();
    });

    test(
      'a device that has not read a segment keeps it in the space',
      () async {
        final a = await space.device('a');
        final b = await space.device('b');
        await write(a, 'a', 3);
        await b.sync();
        // b now stays away, though not for 90 days.
        for (var i = 0; i < 6; i++) {
          await write(a, 'x$i', 1);
          await a.sync();
        }

        // Only what b has read can go.
        final dir = await opened();
        expect(await dir.segmentSeqs('a'), contains(4));
        expect((await dir.readDevice('a'))!.pruned, lessThanOrEqualTo(3));
        await rounds();
        expect(await items(b).allActive(), hasLength(9));
      },
    );

    test('a device silent for 90 days stops holding segments back', () async {
      final a = await space.device('a');
      await space.device('b');
      await write(a, 'a', 4);
      await rounds();
      a.clock.advance(const Duration(days: 91));
      await write(a, 'later', 4);
      await a.sync();
      await a.sync();

      final dir = await opened();
      expect((await dir.readDevice('a'))!.pruned, greaterThan(4));
    });

    test('a device whose record is missing blocks every removal', () async {
      final a = await space.device('a');
      await space.storage.write('devices/ghost/other', Uint8List(0));
      await write(a, 'a', 5);
      await rounds();

      final dir = await opened();
      expect((await dir.readDevice('a'))!.pruned, 0);
    });
  });

  group('deleted rows', () {
    test(
      'are forgotten once a snapshot is there for a silent device',
      () async {
        final a = await space.device('a');
        await space.device('b');
        await write(a, 'a', 3);
        await items(a).delete('a0');
        await a.sync();
        await rounds();
        a.clock.advance(const Duration(days: 91));
        await a.sync();
        await a.sync();

        final tombstones = await a.db
            .customSelect('SELECT 1 FROM sync_rows WHERE deleted = 1')
            .get();
        expect(tombstones, isEmpty);
      },
    );
  });

  group('starting from a snapshot', () {
    test('a device that joins late starts from it and converges', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await write(a, 'a', 6);
      await write(b, 'b', 3);
      await rounds();
      await items(a).delete('a0');
      await items(
        b,
      ).upsert((await items(b).getById('b0'))!.copyWith(title: 'Edited on b'));
      await rounds();

      final c = await space.device('c', enable: false);
      await space.enable(c);
      final result = (await c.sync())!;
      expect(result.adoptedSnapshot, isTrue);
      await rounds();

      expect(await items(c).getById('a0'), isNull);
      expect((await items(c).getById('b0'))!.title, 'Edited on b');
      expect(await items(c).allActive(), hasLength(8));
      await expectConverged();
      // The state is rebuilt exactly, field clocks included.
      expect(
        (await rowStates(c)).where((r) => r['deleted'] == 0),
        (await rowStates(a)).where((r) => r['deleted'] == 0),
      );
    });

    test(
      'a device with data of its own joins by snapshot and merges',
      () async {
        final a = await space.device('a');
        await write(a, 'a', 6);
        await rounds();

        final c = await space.device('c', enable: false);
        await items(c).upsert(item('mine', 'Made before joining'));
        await space.enable(c);
        await rounds();

        expect((await items(a).getById('mine'))!.title, 'Made before joining');
        expect(await items(c).allActive(), hasLength(7));
        await expectConverged();
      },
    );

    test('a device that is behind by many segments skips them', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await write(a, 'a', 2);
      await rounds();
      // b leaves for a while (a sync's worth of segments, no pruning yet).
      await write(a, 'x', 8);
      await a.sync();
      await a.sync();

      final result = (await b.sync())!;
      expect(result.adoptedSnapshot, isTrue);
      await rounds();
      await expectConverged();
    });
  });

  group('a device away for longer than the others kept segments', () {
    test('drops what was deleted meanwhile, keeps what it made', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      final c = await space.device('c');
      await write(a, 'a', 3);
      await items(a).upsert(item('old', 'Deleted while c was away'));
      await rounds();
      expect(await items(c).getById('old'), isNotNull);

      // c goes away. c's own, unsent: a new item and an edit.
      await items(c).upsert(item('c-new', 'Made on c, away'));
      await items(
        c,
      ).upsert((await items(c).getById('a0'))!.copyWith(title: 'Edited on c'));

      await items(a).delete('old');
      for (final d in [a, b]) {
        d.clock.advance(const Duration(days: 91));
      }
      await write(a, 'n', 4);
      await write(b, 'm', 2);
      for (var i = 0; i < 4; i++) {
        await a.sync();
        await b.sync();
      }
      final dir = await opened();
      expect((await dir.readDevice('a'))!.pruned, greaterThan(0));
      // The delete's tombstone is gone from the others too.
      final tombstone = await a.db
          .customSelect(
            "SELECT 1 FROM sync_rows WHERE row_id = 'old' AND deleted = 1",
          )
          .get();
      expect(tombstone, isEmpty);

      // c's own clock is far behind the others': it cannot tell it was away,
      // but the others' records say they forgot deletes it has not read.
      final result = (await c.sync())!;
      expect(result.adoptedSnapshot, isTrue);
      await rounds();

      expect(await items(c).getById('old'), isNull);
      expect(await items(a).getById('c-new'), isNotNull);
      expect((await items(a).getById('a0'))!.title, 'Edited on c');
      expect(await c.db.select(c.db.syncParked).get(), isEmpty);
      await expectConverged();
    });
  });

  group('rows another device made, that the snapshot has not read', () {
    // The snapshot is older than a row a device has read from a peer and
    // changed since: a snapshot is the truth only for what it has read.
    for (final published in [false, true]) {
      test('keep this device\'s own ${published ? 'published' : 'unpublished'} '
          'edit', () async {
        final a = await space.device('a');
        final b = await space.device('b');
        final c = await space.device('c');
        await write(a, 'a', 2);
        await rounds();
        final snapshot = (await a.store.exportSnapshot(1))!;

        await items(b).upsert(item('x', 'Made on b'));
        await rounds();
        expect(await items(c).getById('x'), isNotNull);
        await items(
          c,
        ).upsert((await items(c).getById('x'))!.copyWith(title: 'Edited on c'));
        if (published) await c.sync();

        await c.store.exchange(
          const [],
          c.clock.now().millisecondsSinceEpoch,
          start: SnapshotStart(snapshot),
        );
        expect((await items(c).getById('x'))!.title, 'Edited on c');

        await rounds();
        for (final d in space.devices) {
          expect((await items(d).getById('x'))!.title, 'Edited on c');
        }
        await expectConverged();
      });
    }

    test(
      'are still dropped when the snapshot has read them and lacks them',
      () async {
        final a = await space.device('a');
        final b = await space.device('b');
        final c = await space.device('c');
        await items(b).upsert(item('x', 'Made on b'));
        await rounds();
        await items(b).delete('x');
        for (var i = 0; i < 3; i++) {
          await b.sync();
          await a.sync();
        }
        // c has not read the delete. a's snapshot has, and lacks the row.
        final snapshot = (await a.store.exportSnapshot(1))!;
        await items(
          c,
        ).upsert((await items(c).getById('x'))!.copyWith(title: 'Edited on c'));
        await c.store.exchange(
          const [],
          c.clock.now().millisecondsSinceEpoch,
          start: SnapshotStart(snapshot),
        );
        expect(await items(c).getById('x'), isNull);
        await rounds();
        expect(await items(a).getById('x'), isNull);
        await expectConverged();
      },
    );
  });

  group('links moved by merging duplicates', () {
    test('survive adoption by a device that joins from a snapshot', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await items(a).upsert(item('y', 'Post office'));
      await rounds();
      await TagRepository(b.db).upsert(
        const Tag(id: 't-b', name: 'Errands'),
        createdAt: day,
      );
      await TagRepository(b.db).replaceItemTags({
        'y': ['t-b'],
      });
      await b.sync();
      await TagRepository(a.db).upsert(
        const Tag(id: 't-a', name: 'errands'),
        createdAt: day,
      );
      await rounds(); // t-b merges into t-a; the link moves with it.
      await write(a, 'a', 4);
      await rounds();
      expect(await (await opened()).snapshotNumbers('a'), isNotEmpty);

      final c = await space.device('c', enable: false);
      await space.enable(c);
      expect((await c.sync())!.adoptedSnapshot, isTrue);
      await rounds();

      for (final d in space.devices) {
        expect(await TagRepository(d.db).allItemTagIds(), {
          'y': ['t-a'],
        }, reason: d.name);
      }
      await expectConverged();
    });
  });

  group('a link moved by a merge, newer than the snapshot', () {
    test(
      'is read again after the rebase and ends on the surviving tag',
      () async {
        final a = await space.device('a');
        final b = await space.device('b');
        final c = await space.device('c');
        await items(a).upsert(item('y', 'Post office'));
        await rounds();
        final snapshot = (await a.store.exportSnapshot(1))!;

        await TagRepository(b.db).upsert(
          const Tag(id: 't-b', name: 'Errands'),
          createdAt: day,
        );
        await TagRepository(b.db).replaceItemTags({
          'y': ['t-b'],
        });
        await b.sync();
        await TagRepository(a.db).upsert(
          const Tag(id: 't-a', name: 'errands'),
          createdAt: day,
        );
        await rounds(); // t-b merges into t-a on every device, link moved.
        expect(await TagRepository(c.db).allItemTagIds(), {
          'y': ['t-a'],
        });

        // c starts over from the older snapshot and reads what follows it, as
        // a sync does.
        final dir = await opened();
        final incoming = [
          for (final device in await dir.devices())
            if (device != 'c')
              ...await dir.segmentsAfter(device, snapshot.covers[device] ?? 0),
        ];
        await c.store.exchange(
          incoming,
          c.clock.now().millisecondsSinceEpoch,
          start: SnapshotStart(snapshot),
        );
        expect(await TagRepository(c.db).allItemTagIds(), {
          'y': ['t-a'],
        });
        await rounds();
        await expectConverged();
      },
    );
  });

  group('positions taken from a snapshot', () {
    test('leave a device\'s clock unset when the snapshot has none', () async {
      final a = await space.device('a');
      final c = await space.device('c');
      await write(a, 'a', 2);
      await rounds();
      final full = (await a.store.exportSnapshot(1))!;
      final bare = SyncSnapshot(
        device: full.device,
        n: full.n,
        covers: full.covers,
        clocks: const {},
        ops: full.ops,
      );
      await c.store.exchange(
        const [],
        c.clock.now().millisecondsSinceEpoch,
        start: SnapshotStart(bare),
      );
      expect(await c.store.appliedSeqs(), containsPair('a', full.covers['a']));
      expect(await c.store.appliedClocks(), isNot(contains('a')));
    });
  });

  group('a peer whose record cannot be read', () {
    test('does not let a device read on past what it removed', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      final c = await space.device('c');
      await items(a).upsert(item('x', 'Shared'));
      await rounds();
      expect(await items(c).getById('x'), isNotNull);

      // c is away. The others delete x, write on, and remove their segments.
      await items(a).delete('x');
      for (final d in [a, b]) {
        d.clock.advance(const Duration(days: 91));
      }
      await write(a, 'n', 6);
      for (var i = 0; i < 6; i++) {
        await a.sync();
        await b.sync();
      }
      final dir = await opened();
      expect((await dir.readDevice('a'))!.pruned, greaterThan(0));

      // The records of both are unreadable: nothing says what was removed.
      final saved = {
        for (final d in ['a', 'b'])
          'devices/$d/device.tzdev':
              space.storage.files['devices/$d/device.tzdev']!,
      };
      for (final path in saved.keys) {
        space.storage.files[path] = Uint8List.fromList([1, 2, 3]);
      }
      final waiting = (await c.sync())!;
      expect(waiting.adoptedSnapshot, isFalse);
      expect(waiting.awaitingSnapshot, isTrue);
      expect(await items(c).getById('x'), isNotNull, reason: 'not yet known');
      expect(await c.db.select(c.db.syncParked).get(), isEmpty);

      // Once they can be read, c starts over and the row goes.
      space.storage.files.addAll(saved);
      final result = (await c.sync())!;
      expect(result.adoptedSnapshot, isTrue);
      await rounds();
      expect(await items(c).getById('x'), isNull);
      await expectConverged();
    });
  });

  group('a restored copy of a device', () {
    test('starts over from a snapshot under a new id', () async {
      final a = await space.device('a');
      await space.device('b');
      await write(a, 'a', 2);
      await rounds();
      final copy = await space.copyOf(a, 'copy');
      space.devices.remove(copy); // Offline, like a phone being restored.
      addTearDown(copy.close);

      await write(a, 'n', 6);
      await rounds();
      expect((await (await opened()).readDevice('a'))!.pruned, greaterThan(2));

      await items(copy).upsert(item('on-copy', 'Made on the restored copy'));
      final result = (await copy.sync())!;
      expect(result.identity, IdentityCheck.reidentified);
      expect(result.adoptedSnapshot, isTrue);
      space.devices.add(copy);
      await rounds();

      expect(await items(copy).getById('n5'), isNotNull);
      expect(await items(a).getById('on-copy'), isNotNull);
      await expectConverged();
    });
  });
}
