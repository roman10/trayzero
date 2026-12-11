import 'dart:typed_data';

import 'package:cleartray/application/sync/device_identity.dart';
import 'package:cleartray/data/sync/sync_space.dart';
import 'package:cleartray/domain/sync/hlc.dart';
import 'package:cleartray/domain/sync/sync_op.dart';
import 'package:cleartray/domain/sync/sync_segment.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sync_sim.dart';

void main() {
  late SimSpace space;
  setUp(() => space = SimSpace());
  tearDown(() => space.close());

  Future<void> addArea(SimDevice device, String id, String name) => device.db
      .customStatement("INSERT INTO areas (id, name) VALUES ('$id', '$name')");

  Future<String> deviceId(SimDevice device) async =>
      (await device.store.state())!.deviceId;

  Future<Set<String>> areaNames(SimDevice device) async => {
    for (final row
        in await device.db.customSelect('SELECT name FROM areas').get())
      row.read<String>('name'),
  };

  test('a cloned device takes a new id, and nothing is lost', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    await addArea(a, 'home', 'Home');
    await space.settle();

    final clone = await space.copyOf(a, 'clone');
    await addArea(a, 'work', 'Work');
    await addArea(clone, 'garden', 'Garden');
    final first = await a.sync();
    final second = await clone.sync();
    expect(first!.identity, IdentityCheck.intact);
    expect(second!.identity, IdentityCheck.reidentified);
    expect(await deviceId(clone), isNot(await deviceId(a)));

    await space.settle();
    for (final device in [a, b, clone]) {
      expect(await areaNames(device), {'Home', 'Work', 'Garden'});
    }
    expect(await b.syncedContent(), await a.syncedContent());
    expect(await clone.syncedContent(), await a.syncedContent());
  });

  test('of two clones that published the same segment, the replaced one '
      'moves', () async {
    final a = await space.device('a');
    await addArea(a, 'home', 'Home');
    await a.sync();
    final clone = await space.copyOf(a, 'clone');

    // Both log segment 2 before either sees the other's.
    await addArea(a, 'work', 'Work');
    await addArea(clone, 'garden', 'Garden');
    await a.store.exchange(const [], 0);
    await clone.store.exchange(const [], 0);
    final opened = await SyncSpace.open(space.storage, space.key!);
    for (final seq in await a.store.unpublished()) {
      await opened.publish((await a.store.logged(seq))!);
      await a.store.markPublished([seq]);
    }
    for (final seq in await clone.store.unpublished()) {
      // Replaces a's segment 2.
      await opened.publish((await clone.store.logged(seq))!);
      await clone.store.markPublished([seq]);
    }

    expect((await a.sync())!.identity, IdentityCheck.reidentified);
    expect((await clone.sync())!.identity, IdentityCheck.intact);
    await space.settle();
    expect(await areaNames(a), {'Home', 'Work', 'Garden'});
    expect(await areaNames(clone), {'Home', 'Work', 'Garden'});
  });

  test(
    'a device restored from an older backup catches up as a new id',
    () async {
      final a = await space.device('a');
      final b = await space.device('b');
      await addArea(a, 'home', 'Home');
      await space.settle();
      final backup = await space.copyOf(a, 'restored');
      space.devices.remove(backup);

      await addArea(a, 'work', 'Work');
      await a.sync();
      // The phone is restored from the backup: the newer copy is gone.
      space.devices.remove(a);
      space.devices.add(backup);

      expect((await backup.sync())!.identity, IdentityCheck.reidentified);
      await addArea(backup, 'garden', 'Garden');
      await space.settle();
      expect(await areaNames(backup), {'Home', 'Work', 'Garden'});
      expect(await areaNames(b), {'Home', 'Work', 'Garden'});
      await a.close();
    },
  );

  test('its own segments gone from the space are published again', () async {
    final a = await space.device('a');
    await addArea(a, 'home', 'Home');
    await a.sync();
    final id = await deviceId(a);
    space.storage.files.removeWhere((path, _) => path.contains('/$id/log-'));

    expect((await a.sync())!.identity, IdentityCheck.republishing);
    expect(await deviceId(a), id);
    final b = await space.device('b');
    await space.settle();
    expect(await areaNames(b), {'Home'});
  });

  test('ordinary syncs keep the id', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    for (var i = 0; i < 3; i++) {
      await addArea(a, 'a$i', 'A$i');
      await addArea(b, 'b$i', 'B$i');
      await space.settle();
    }
    expect(await deviceId(a), 'a');
    expect(await deviceId(b), 'b');
  });

  Future<SyncSpace> opened() => SyncSpace.open(space.storage, space.key!);

  test('a segment it logged is not written over another copy\'s', () async {
    final a = await space.device('a');
    await addArea(a, 'home', 'Home');
    await a.sync();
    final clone = await space.copyOf(a, 'clone');
    await addArea(a, 'work', 'Work');
    await a.store.exchange(const [], 0); // Logged 2, not yet published.
    await addArea(clone, 'garden', 'Garden');
    await clone.sync(); // Publishes its own 2.

    expect((await a.sync())!.identity, IdentityCheck.reidentified);
    await space.settle();
    expect(await areaNames(a), {'Home', 'Work', 'Garden'});
    expect(await areaNames(clone), {'Home', 'Work', 'Garden'});
  });

  test('a sync cut short after writing a segment is not a clone', () async {
    final a = await space.device('a');
    await addArea(a, 'home', 'Home');
    await a.store.exchange(const [], 0);
    final segment = (await a.store.logged(
      (await a.store.unpublished()).single,
    ))!;
    await (await opened()).publish(segment); // Then the app was closed.

    final result = (await a.sync())!;
    expect(result.identity, IdentityCheck.intact);
    expect(result.published, 0);
    expect(await deviceId(a), 'a');
  });

  test('a missing or damaged segment is written again', () async {
    final a = await space.device('a');
    for (final name in ['One', 'Two', 'Three']) {
      await addArea(a, name, name);
      await a.sync();
    }
    space.storage.files.remove(SyncSpace.segmentPath('a', 2));
    space.storage.files[SyncSpace.segmentPath('a', 3)] = Uint8List(80);

    expect((await a.sync())!.identity, IdentityCheck.republishing);
    expect(await deviceId(a), 'a');
    final b = await space.device('b');
    await space.settle();
    expect(await areaNames(b), {'One', 'Two', 'Three'});
  });

  test('only an unbroken run of segments stays with the old id', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    for (final name in ['One', 'Two', 'Three']) {
      await addArea(a, name, name);
      await space.settle();
    }
    // A gap at 2, and a fourth segment another copy wrote.
    space.storage.files.remove(SyncSpace.segmentPath('a', 2));
    await (await opened()).publish(
      SyncSegment(
        device: 'a',
        seq: 4,
        dependencies: const {},
        ops: [
          SyncOp(
            table: 'areas',
            rowId: 'four',
            hlc: Hlc(
              DateTime.utc(2026, 12, 6, 10).millisecondsSinceEpoch,
              0,
              'a',
            ),
            kind: SyncOpKind.insert,
            fields: const {'id': 'four', 'name': 'Four'},
          ),
        ],
      ),
    );

    expect((await a.sync())!.identity, IdentityCheck.reidentified);
    final c = await space.device('c');
    await space.settle();
    expect(await areaNames(c), containsAll(['One', 'Two', 'Three']));
    expect(await c.syncedContent(), await a.syncedContent());
    expect(await b.syncedContent(), await a.syncedContent());
  });
}
