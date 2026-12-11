import 'dart:async';

import 'package:cleartray/application/sync/leave_sync_space.dart';
import 'package:cleartray/application/sync/sync_controller.dart';
import 'package:cleartray/core/folder_backup.dart';
import 'package:cleartray/core/sync_location.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/sync/device_name.dart';
import 'package:cleartray/application/sync/sync_history.dart';
import 'package:cleartray/infrastructure/shared_preferences_sync_history.dart';
import 'package:cleartray/infrastructure/sync/lan_sync_transport.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/folder_backup_fake.dart';
import '../support/sync_sim.dart';

void main() {
  late SimSpace space;
  final controllers = <SyncController>[];
  setUp(() => space = SimSpace());
  tearDown(() async {
    for (final c in controllers) {
      c.dispose();
    }
    controllers.clear();
    await space.close();
  });

  final changes = <SimDevice, StreamController<void>>{};
  final runs = <SimDevice, int>{};

  LeaveSyncSpace leaveOf(
    SimDevice d, [
    MemoryFolderBackupPreferences? backups,
  ]) => LeaveSyncSpace(
    store: d.store,
    keyring: d.keyring,
    locations: d.locations,
    backups: backups ?? MemoryFolderBackupPreferences(),
  );

  SyncController controllerOf(
    SimDevice d, {
    Duration pollEvery = const Duration(minutes: 5),
    SyncHistory? history,
    Future<void> Function(LanHostLocation)? prepareHost,
  }) {
    final local = changes[d] = StreamController<void>.broadcast();
    runs[d] = 0;
    final controller = SyncController(
      store: d.store,
      run: () {
        runs[d] = runs[d]! + 1;
        return d.runSync;
      },
      leave: leaveOf(d).call,
      clock: d.clock,
      localChanges: local.stream,
      pollEvery: pollEvery,
      history: history,
      prepareHost: prepareHost,
    );
    controllers.add(controller);
    return controller;
  }

  Future<void> addArea(SimDevice d, String name) async {
    await AreaRepository(d.db).upsert(Area(id: name, name: name));
    changes[d]?.add(null);
    await pumpEventQueue();
  }

  Future<List<String>> areaNames(SimDevice d) async => [
    for (final row
        in await d.db
            .customSelect('SELECT name FROM areas ORDER BY name')
            .get())
      row.read<String>('name'),
  ];

  Future<void> advance(SimDevice d, Duration by) async {
    d.clock.advance(by);
    await pumpEventQueue();
  }

  test('off, it does nothing', () async {
    final d = SimDevice('a', space.storage);
    addTearDown(d.close);
    final c = controllerOf(d);
    await c.resume();
    expect(c.state.loaded, isTrue);
    expect(c.state.membership, isNull);
    expect(c.state.lastSuccess, isNull);
    expect(runs[d], 0);
  });

  test('restores a completed sync time for the same membership', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final history = SharedPreferencesSyncHistory(preferences);
    final device = await space.device('a');
    final first = controllerOf(device, history: history);
    await first.syncNow();
    final completed = first.state.lastSuccess;
    expect(completed, isNotNull);

    final restarted = controllerOf(device, history: history);
    await restarted.refresh();
    expect(restarted.state.lastSuccess, completed);
    expect(history.lastSuccess('another-space', 'a'), isNull);

    await restarted.leave();
    expect(restarted.state.lastSuccess, isNull);
    expect(history.lastSuccess(first.state.membership!.spaceId, 'a'), isNull);
  });

  test('a phone host retries quickly after losing Wi-Fi, while open', () async {
    final device = await space.device('phone');
    const host = LanHostLocation(hostId: 'phone-host');
    expect(await device.store.updateLocation(SimDevice.location, host), isTrue);
    var attempts = 0;
    final controller = controllerOf(
      device,
      prepareHost: (_) async {
        attempts++;
        throw const LanHostUnavailable();
      },
    );

    await controller.resume();
    expect(controller.state.issue, SyncIssue.lanUnavailable);
    expect(attempts, 1);
    await advance(device, const Duration(seconds: 14));
    expect(attempts, 1);
    await advance(device, const Duration(seconds: 1));
    expect(attempts, 2);
    controller.pause();
    await advance(device, const Duration(minutes: 5));
    expect(attempts, 2);
  });

  test('edits go out once they settle', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    final ca = controllerOf(a);
    await ca.resume();
    expect(ca.state.membership?.deviceId, 'a');
    expect(ca.state.lastSuccess, isNotNull);

    await addArea(a, 'Home');
    expect(await a.store.hasLocalChanges(), isTrue);
    await advance(a, const Duration(seconds: 4));
    expect(runs[a], 1);
    await advance(a, const Duration(seconds: 1));
    expect(runs[a], 2);
    expect(await a.store.hasLocalChanges(), isFalse);
    await b.sync();
    expect(await areaNames(b), ['Home']);
  });

  group('renaming this device', () {
    Future<List<String>> namesSeenBy(SimDevice d) async => [
      for (final device in await d.spaces.open().then(
        (j) => j!.space.readDevices(),
      ))
        device.name,
    ]..sort();

    test('keeps the name and tells the space at the next sync', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      final ca = controllerOf(a);
      await ca.resume();
      await b.sync();
      expect(await namesSeenBy(b), ['a', 'b']);

      await ca.rename('  Work phone ');
      expect(ca.state.membership?.deviceName, 'Work phone');
      expect((await a.store.state())?.deviceName, 'Work phone');
      expect(await namesSeenBy(b), ['Work phone', 'b']);
    });

    test('cuts a long name and refuses a blank one', () async {
      final a = await space.device('a');
      final ca = controllerOf(a);
      await ca.resume();
      await ca.rename('x' * 100);
      expect(ca.state.membership?.deviceName, 'x' * syncDeviceNameMaxLength);
      expect(() => ca.rename('   '), throwsArgumentError);
      expect(ca.state.membership?.deviceName, 'x' * syncDeviceNameMaxLength);
    });

    test('is kept when the space cannot be reached, and sent later', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      final ca = controllerOf(a);
      await ca.resume();
      await b.sync();
      a.locations.folders.clear(); // The folder is gone for now.
      await ca.rename('Tablet');
      expect(ca.state.issue, SyncIssue.locationUnavailable);
      expect(ca.state.membership?.deviceName, 'Tablet');

      a.locations.folders[SimDevice.location.handle] = space.storage;
      await ca.syncNow();
      expect(await namesSeenBy(b), ['Tablet', 'b']);
    });

    test('is refused while sync is off', () async {
      final a = SimDevice('a', space.storage);
      addTearDown(a.close);
      final ca = controllerOf(a);
      await ca.resume();
      expect(() => ca.rename('Phone'), throwsStateError);
    });
  });

  test('applying other devices\' changes starts no run of its own', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    final cb = controllerOf(b, pollEvery: const Duration(hours: 1));
    await cb.resume();
    await addArea(a, 'Home');
    await a.sync();
    await cb.syncNow();
    changes[b]!.add(null); // What applying them notified.
    await pumpEventQueue();
    await advance(b, const Duration(minutes: 10));
    expect(runs[b], 2);

    // A later edit still waits to settle.
    await addArea(b, 'Work');
    await advance(b, const Duration(seconds: 4));
    expect(runs[b], 2);
    await advance(b, const Duration(seconds: 1));
    expect(runs[b], 3);
  });

  test('a request during a sync gets one more after it', () async {
    final a = await space.device('a');
    final c = controllerOf(a);
    final first = c.resume();
    final second = c.syncNow();
    final third = c.syncNow();
    await Future.wait([first, second, third]);
    expect(runs[a], 2);
    await c.syncNow();
    expect(runs[a], 3);
  });

  test('steady editing still goes out within a minute', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    final ca = controllerOf(a);
    await ca.resume();
    final started = ca.state.lastSuccess!;
    for (var i = 0; i < 16; i++) {
      await addArea(a, 'Area $i');
      await advance(a, const Duration(seconds: 4));
    }
    await pumpEventQueue();
    expect(ca.state.lastSuccess!.isAfter(started), isTrue);
    await b.sync();
    expect(await areaNames(b), isNotEmpty);
  });

  test('other devices\' changes arrive by polling, while in front', () async {
    final a = await space.device('a');
    final b = await space.device('b');
    final cb = controllerOf(b);
    await cb.resume();
    await addArea(a, 'Home');
    await a.sync();

    cb.pause();
    await advance(b, const Duration(minutes: 10));
    expect(await areaNames(b), isEmpty);

    await cb.resume();
    expect(await areaNames(b), ['Home']);
    await addArea(a, 'Work');
    await a.sync();
    await advance(b, const Duration(minutes: 5));
    await cb.syncNow();
    expect(await areaNames(b), containsAll(['Home', 'Work']));
  });

  test('a folder that is gone is reported, and clears once back', () async {
    final a = await space.device('a');
    final c = controllerOf(a);
    final folder = a.locations.folders.remove(SimDevice.location.handle)!;
    await c.resume();
    expect(c.state.issue, SyncIssue.locationUnavailable);
    a.locations.folders[SimDevice.location.handle] = folder;
    await c.syncNow();
    expect(c.state.issue, isNull);
  });

  test('a device restored without its key is told to join again', () async {
    final a = await space.device('a');
    a.secrets.values.clear();
    final c = controllerOf(a);
    await c.resume();
    expect(c.state.issue, SyncIssue.missingKey);
  });

  group('leaving', () {
    test('sends what is left, then stops and forgets the space', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      final spaceId = (await a.store.state())!.spaceId;
      final c = controllerOf(a);
      await c.resume();
      await addArea(a, 'Home');
      await c.leave();
      expect(c.state.membership, isNull);
      expect(await a.store.state(), isNull);
      expect(await a.keyring.read(spaceId), isNull);
      expect(a.locations.released, [isA<FolderLocation>()]);
      expect(await areaNames(a), ['Home']);
      await b.sync();
      expect(await areaNames(b), ['Home']);

      // Edits no longer go anywhere.
      await addArea(a, 'Work');
      expect(await a.store.hasLocalChanges(), isFalse);
      await advance(a, const Duration(minutes: 10));
      expect(runs[a], 2);
    });

    test('works when the folder is gone', () async {
      final a = await space.device('a');
      a.locations.folders.clear();
      final c = controllerOf(a);
      await c.resume();
      expect(c.state.issue, SyncIssue.locationUnavailable);
      await c.leave();
      expect(c.state.membership, isNull);
      expect(c.state.issue, isNull);
      expect(await a.store.state(), isNull);
    });

    test('keeps the folder grant folder backups still use', () async {
      final a = await space.device('a');
      final backups = MemoryFolderBackupPreferences()
        ..settings = FolderBackupSettings(
          folder: BackupFolder(
            handle: SimDevice.location.handle,
            label: 'Sync',
          ),
          enabled: true,
        );
      await leaveOf(a, backups)();
      expect(await a.store.state(), isNull);
      expect(a.locations.released, isEmpty);
    });
  });
}
