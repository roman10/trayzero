import 'dart:typed_data';

import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/data/sync/sync_space.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sync_sim.dart';

void main() {
  late SimSpace space;
  setUp(() => space = SimSpace());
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

  Future<int> tombstones(SimDevice d) async =>
      (await d.db
              .customSelect(
                'SELECT COUNT(*) AS n FROM sync_rows WHERE deleted = 1',
              )
              .getSingle())
          .read<int>('n');

  Future<void> expectConverged() async {
    final first = await space.devices.first.syncedContent();
    for (final d in space.devices.skip(1)) {
      expect(await d.syncedContent(), first, reason: '${d.name} differs');
    }
  }

  test('foreign files in the space neither stop sync nor get removed', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    final foreign = [
      'devices/a b/device.tzdev',
      'devices/a/log-0000000001 (conflicted copy).tzlog',
      'devices/a/snapshot-0000000001.tzsnap~',
      'blobs/photo (1).bin',
      'blobs/.syncthing.x.tmp',
    ];
    for (final path in foreign) {
      space.storage.files[path] = Uint8List.fromList([1, 2, 3]);
    }
    await items(a).upsert(item('i1', 'Shared'));
    await space.settle();
    await items(a).delete('i1');
    await space.settle();
    await space.settle();
    for (final d in [a, b]) {
      await d.sync();
    }

    expect(await tombstones(a), 0);
    expect(space.storage.files.keys, containsAll(foreign));
    await expectConverged();
  });

  group('deleted rows', () {
    test('are forgotten once every device has read the delete', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await items(a).upsert(item('i1', 'Gone soon'));
      await space.settle();
      await items(a).delete('i1');
      await space.settle();
      // The records say who read what only after one more round.
      await space.settle();
      for (final d in [a, b]) {
        await d.sync();
      }

      expect(await tombstones(a), 0);
      expect(await tombstones(b), 0);
      await expectConverged();
    });

    test('are kept while a device that may still change them lags', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await items(a).upsert(item('i1', 'Shared'));
      await space.settle();

      await items(a).delete('i1');
      await a.sync();
      await a.sync();
      // b has not read the delete.
      expect(await tombstones(a), 1);

      // b edits the row offline, then reads the delete.
      await items(b).upsert(item('i1', 'Edited on b'));
      await space.settle();
      await space.settle();
      expect(await items(a).getById('i1'), isNull);
      expect(await items(b).getById('i1'), isNull);
      expect(await b.db.select(b.db.syncParked).get(), isEmpty);
      expect(await a.db.select(a.db.syncParked).get(), isEmpty);
      await expectConverged();
    });

    test('are forgotten for a silent device after a snapshot knows them', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await items(a).upsert(item('i1', 'Shared'));
      await space.settle();
      await items(a).delete('i1');
      await a.sync();
      await a.sync();
      expect(await tombstones(a), 1);

      // b is away for months. a writes a snapshot that knows the delete,
      // then forgets it, and says so in its record.
      a.clock.advance(const Duration(days: 91));
      await a.sync();
      expect(await tombstones(a), 0);
      final dir = await SyncSpace.open(space.storage, space.key!);
      expect(await dir.snapshotNumbers('a'), isNotEmpty);
      expect((await dir.readDevice('a'))!.forgotten, isNotEmpty);

      // b returns whatever its clock says, sees that a forgot a delete it
      // has not read, and starts from the snapshot.
      await space.settle();
      expect(b.results.any((r) => r.adoptedSnapshot), isTrue);
      expect(await items(b).getById('i1'), isNull);
      expect(await tombstones(b), 0);
      await expectConverged();
    });

    test('are kept while a device in the space has no record', () async {
      final a = await space.device('a');
      await items(a).upsert(item('i1', 'Shared'));
      await a.sync();
      // A device that has not yet written its record.
      await space.storage.write('devices/ghost/other', Uint8List(0));
      await items(a).delete('i1');
      await a.sync();
      await a.sync();
      expect(await tombstones(a), 1);
    });
  });
}
