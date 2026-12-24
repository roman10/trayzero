import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cleartray/core/sync_storage.dart';
import 'package:crypto/crypto.dart';
import 'package:cleartray/data/sync/sync_space.dart';
import 'package:cleartray/domain/sync/hlc.dart';
import 'package:cleartray/domain/sync/sync_device.dart';
import 'package:cleartray/domain/sync/sync_key.dart';
import 'package:cleartray/domain/sync/sync_op.dart';
import 'package:cleartray/domain/sync/sync_problem.dart';
import 'package:cleartray/domain/sync/sync_segment.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/strict_sync_storage.dart';

void main() {
  late MemorySyncStorage storage;
  final key = SyncKey.generate(Random(1));
  final otherKey = SyncKey.generate(Random(2));
  setUp(() => storage = MemorySyncStorage());

  SyncSegment segment(int seq, String title) => SyncSegment(
    device: 'a',
    seq: seq,
    dependencies: const {},
    ops: [
      SyncOp(
        table: 'items',
        rowId: 'i1',
        hlc: Hlc(seq, 0, 'a'),
        kind: SyncOpKind.update,
        fields: {'title': title},
      ),
    ],
  );

  test(
    'a created space opens with its key and keeps segments sealed',
    () async {
      final created = await SyncSpace.create(storage, key, spaceId: 's1');
      await created.publish(segment(1, 'Secret plans'));

      final opened = await SyncSpace.open(storage, key, expectedId: 's1');
      expect(opened.id, 's1');
      expect(
        (await opened.segmentsAfter('a', 0)).single.ops.single.fields['title'],
        'Secret plans',
      );
      final raw = storage.files[SyncSpace.segmentPath('a', 1)]!;
      expect(utf8.decode(raw, allowMalformed: true), isNot(contains('Secret')));
    },
  );

  test('opening reports what is wrong', () async {
    await expectLater(
      SyncSpace.open(storage, key),
      throwsA(isA<NotASyncSpace>()),
    );
    await SyncSpace.create(storage, key, spaceId: 's1');
    await expectLater(
      SyncSpace.create(storage, key, spaceId: 's2'),
      throwsA(isA<SyncSpaceExists>()),
    );
    await expectLater(
      SyncSpace.open(storage, otherKey),
      throwsA(isA<WrongSyncKey>()),
    );
    await expectLater(
      SyncSpace.open(storage, key, expectedId: 's9'),
      throwsA(isA<DifferentSyncSpace>()),
    );

    final json = jsonDecode(utf8.decode(storage.files['space.json']!)) as Map;
    storage.files['space.json'] = utf8.encode(
      jsonEncode({...json, 'trayzero_sync': SyncSpace.formatVersion + 1}),
    );
    await expectLater(
      SyncSpace.open(storage, key),
      throwsA(isA<NewerSyncFormat>()),
    );
    storage.files['space.json'] = utf8.encode('{not json');
    await expectLater(
      SyncSpace.open(storage, key),
      throwsA(isA<DamagedSyncFile>()),
    );
  });

  test('an altered, truncated or moved file does not open', () async {
    final space = await SyncSpace.create(storage, key, spaceId: 's1');
    await space.publish(segment(1, 'one'));
    await space.publish(segment(2, 'two'));
    final first = SyncSpace.segmentPath('a', 1);
    final second = SyncSpace.segmentPath('a', 2);
    final original = Uint8List.fromList(storage.files[second]!);

    // An older segment copied over a newer one.
    storage.files[second] = storage.files[first]!;
    await expectLater(
      space.segmentsAfter('a', 1),
      throwsA(isA<DamagedSyncFile>()),
    );
    // A flipped bit, and a cut-off write.
    storage.files[second] = Uint8List.fromList(original)..[40] ^= 1;
    await expectLater(
      space.segmentsAfter('a', 1),
      throwsA(isA<DamagedSyncFile>()),
    );
    storage.files[second] = Uint8List.sublistView(original, 0, 30);
    await expectLater(
      space.segmentsAfter('a', 1),
      throwsA(isA<DamagedSyncFile>()),
    );
  });

  test('a file sealed by a newer format asks for an update', () async {
    final space = await SyncSpace.create(storage, key, spaceId: 's1');
    await space.publish(segment(1, 'one'));
    final path = SyncSpace.segmentPath('a', 1);
    storage.files[path] = Uint8List.fromList(storage.files[path]!)..[3] = 2;
    await expectLater(
      space.segmentsAfter('a', 0),
      throwsA(isA<NewerSyncFormat>()),
    );
  });

  test('reads segments up to the first one still missing', () async {
    final space = await SyncSpace.create(storage, key, spaceId: 's1');
    for (final seq in [1, 2, 4]) {
      await space.publish(segment(seq, '$seq'));
    }
    expect((await space.segmentsAfter('a', 0)).map((s) => s.seq), [1, 2]);
    expect(await space.segmentsAfter('a', 2), isEmpty);
  });

  test('a device record without progress fields reads with none', () {
    final record = SyncDeviceRecord.fromJson({
      'id': 'a',
      'name': 'Old build',
      'platform': 'ios',
      'lastSeen': 0,
      'applied': {'b': 2},
    });
    expect(record.published, 0);
    expect(record.appliedClocks, isEmpty);
  });

  test('device records round-trip, sealed', () async {
    final space = await SyncSpace.create(storage, key, spaceId: 's1');
    final record = SyncDeviceRecord(
      id: 'a',
      name: "Luca's iPhone",
      platform: 'ios',
      lastSeen: DateTime.utc(2026, 12, 6, 9),
      applied: {'b': 3},
      appliedClocks: {'b': const Hlc(1000, 2, 'b')},
      published: 5,
    );
    await space.writeDevice(record);

    final read = (await space.readDevices()).single;
    expect(read.toJson(), record.toJson());
    expect(read.published, 5);
    expect(read.appliedClocks['b'], const Hlc(1000, 2, 'b'));
    expect(
      utf8.decode(
        storage.files[SyncSpace.devicePath('a')]!,
        allowMalformed: true,
      ),
      isNot(contains('iPhone')),
    );
  });

  test('names a folder tool leaves behind are ignored everywhere', () async {
    final strict = StrictSyncStorage();
    final space = await SyncSpace.create(strict, key, spaceId: 's1');
    await space.publish(segment(1, 'Kept'));
    final photo = Uint8List.fromList([1, 2, 3]);
    final blobHash = sha256.convert(photo).toString();
    expect(await space.putBlob(blobHash, photo), isTrue);
    final blob = space.blobName(blobHash);
    final foreign = {
      'devices/a b': 'x',
      'devices/a (conflicted copy)/device.tzdev': 'x',
      'devices/~tmp': 'x',
      'devices/a/log-0000000002 (1).tzlog': 'x',
      'devices/a/snapshot-0000000001.tzsnap~': 'x',
      'devices/a/log-0000000009.sync-conflict-20260101-AAAA.tzlog': 'x',
      'blobs/photo (1).bin': 'x',
      'blobs/$blob.sync-conflict-20260101-AAAA': 'x',
      'blobs/.syncthing.abc.tmp': 'x',
    };
    for (final MapEntry(:key, :value) in foreign.entries) {
      strict.inner.files[key] = Uint8List.fromList(utf8.encode(value));
    }

    expect(await space.devices(), ['a']);
    expect(await space.segmentSeqs('a'), {1});
    expect(await space.snapshotNumbers('a'), isEmpty);
    expect(await space.blobNames(), {blob});
    expect((await space.peerRecords(except: 'z')).unknown, {'a'});
    expect(await space.readDevices(), isEmpty);
    expect(strict.inner.files.keys.toSet().containsAll(foreign.keys), isTrue);
  });

  test(
    'a record that passes the name rule but is no record is damaged',
    () async {
      final space = await SyncSpace.create(storage, key, spaceId: 's1');
      storage.files[SyncSpace.devicePath('a')] = Uint8List(0);
      await expectLater(space.readDevice('a'), throwsA(isA<DamagedSyncFile>()));
      expect((await space.peerRecords(except: 'z')).unknown, {'a'});
      expect(await space.readDevices(), isEmpty);
    },
  );
}
