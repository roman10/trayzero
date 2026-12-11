import 'dart:typed_data';

import 'package:cleartray/data/sync/sync_space.dart';
import 'package:cleartray/domain/sync/sync_key.dart';
import 'package:cleartray/domain/sync/sync_problem.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sync_sim.dart';

void main() {
  late SimSpace space;
  setUp(() => space = SimSpace());
  tearDown(() => space.close());

  test(
    'creating keeps the key in the keystore and joining with it works',
    () async {
      final a = await space.device('a');
      final state = (await a.store.state())!;
      expect(state.deviceName, 'a');
      expect(await a.keyring.read(state.spaceId), space.key);

      final b = await space.device('b');
      expect((await b.store.state())!.spaceId, state.spaceId);
    },
  );

  test('joining with a wrong key changes nothing', () async {
    await space.device('a');
    final b = await space.device('b', enable: false);
    await expectLater(
      b.enable(key: SyncKey(Uint8List(SyncKey.length))),
      throwsA(isA<WrongSyncKey>()),
    );
    expect(await b.store.state(), isNull);
    expect(b.secrets.values, isEmpty);
  });

  test('a create that fails leaves no space behind', () async {
    final a = await space.device('a', enable: false);
    a.secrets.failWrites = true;
    await expectLater(a.enable(), throwsA(isA<StateError>()));
    expect(space.storage.files, isEmpty);
    expect(await a.store.state(), isNull);
  });

  test('an unreadable stored key reads as missing', () async {
    final a = await space.device('a');
    a.secrets.values.updateAll((_, _) => 'garbage');
    await expectLater(a.sync(), throwsA(isA<MissingSyncKey>()));
  });

  test('a damaged own record is rewritten, not fatal', () async {
    final a = await space.device('a');
    await a.sync();
    space.storage.files[SyncSpace.devicePath('a')] = Uint8List(64);
    await a.sync();
    final opened = await SyncSpace.open(space.storage, space.key!);
    expect((await opened.readDevice('a'))!.name, 'a');
  });

  test('sync names what stops it', () async {
    final a = await space.device('a');
    a.secrets.values.clear();
    await expectLater(a.sync(), throwsA(isA<MissingSyncKey>()));

    final b = await space.device('b');
    space.storage.files.clear();
    await SyncSpace.create(space.storage, space.key!, spaceId: 'another');
    await expectLater(b.sync(), throwsA(isA<DifferentSyncSpace>()));
  });

  test('each device keeps a record others can read, rewritten only when it '
      'changes or grows old', () async {
    final a = await space.device('a');
    await space.device('b');
    await a.db.customStatement(
      "INSERT INTO areas (id, name) VALUES ('area', 'Home')",
    );
    await space.settle();
    final opened = await SyncSpace.open(space.storage, space.key!);
    final records = {for (final r in await opened.readDevices()) r.id: r};
    expect(records.keys, {'a', 'b'});
    expect(records['b']!.applied, {'a': 1});

    final path = SyncSpace.devicePath('a');
    final before = space.storage.files[path];
    a.clock.advance(const Duration(minutes: 5));
    await a.sync();
    expect(identical(space.storage.files[path], before), isTrue);

    a.clock.advance(const Duration(hours: 1));
    await a.sync();
    expect(identical(space.storage.files[path], before), isFalse);
  });
}
