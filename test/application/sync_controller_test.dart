import 'dart:async';
import 'dart:typed_data';

import 'package:cleartray/application/sync/leave_sync_space.dart';
import 'package:cleartray/application/sync/sync_controller.dart';
import 'package:cleartray/core/folder_backup.dart';
import 'package:cleartray/core/sync_location.dart';
import 'package:cleartray/core/sync_storage.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/sync/device_name.dart';
import 'package:cleartray/domain/sync/lan_pairing_code.dart';
import 'package:cleartray/application/sync/sync_history.dart';
import 'package:cleartray/infrastructure/shared_preferences_sync_history.dart';
import 'package:cleartray/infrastructure/sync/lan_bluetooth.dart';
import 'package:cleartray/infrastructure/sync/lan_discovery.dart';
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
    Future<bool> Function(SyncLocation)? hasWifi,
    Future<List<String>> Function()? localAddresses,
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
      hasWifi: hasWifi,
      localAddresses: localAddresses,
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
    unawaited(controller.pause());
    await advance(device, const Duration(minutes: 5));
    expect(attempts, 2);
  });

  test('sync starts by itself once the device is on Wi-Fi', () async {
    final device = await space.device('phone');
    const host = LanHostLocation(hostId: 'phone-host');
    expect(await device.store.updateLocation(SimDevice.location, host), isTrue);
    var connected = false;
    var attempts = 0;
    var checks = 0;
    final controller = controllerOf(
      device,
      prepareHost: (_) async {
        attempts++;
        if (!connected) throw const LanNoWifi();
        throw const LanPermissionDenied(blocked: true);
      },
      hasWifi: (location) async {
        expect(location, isA<LanHostLocation>());
        checks++;
        return connected;
      },
    );

    await controller.resume();
    expect(controller.state.issue, SyncIssue.lanNoWifi);
    await advance(device, const Duration(seconds: 3));
    await advance(device, const Duration(seconds: 3));
    expect((checks, attempts), (2, 1));
    connected = true;
    await advance(device, const Duration(seconds: 3));
    expect((checks, attempts), (3, 2));
    // Another cause is left to the person, not looked for.
    expect(controller.state.issue, SyncIssue.lanPermissionBlocked);
    await advance(device, const Duration(minutes: 1));
    expect((checks, attempts), (3, 2));

    connected = false;
    await controller.resume();
    expect(controller.state.issue, SyncIssue.lanNoWifi);
    unawaited(controller.pause());
    await advance(device, const Duration(minutes: 1));
    expect(checks, 3);
  });

  /// A device paired with [hostId], which [host] stands for.
  Future<(SimDevice, _Host)> paired({String hostId = 'mac'}) async {
    final host = _Host(space.storage);
    final device = SimDevice('client', space.storage, syncLocations: host);
    addTearDown(device.close);
    await device.enable();
    await device.store.updateLocation(
      SimDevice.location,
      LanClientLocation(
        hostId: hostId,
        peerId: 'peer',
        fingerprint: 'a' * 64,
        endpoint: null,
      ),
    );
    host.opened.clear();
    return (device, host);
  }

  group('a host that is not found', () {
    const quick = true, full = false;

    /// Seconds between this sync and the next ones, with how each looked.
    Future<List<(int, bool)>> nextLooks(
      SimDevice d,
      _Host host,
      int count,
    ) async {
      final looks = <(int, bool)>[];
      host.opened.clear();
      var waited = 0;
      while (looks.length < count && waited <= 300) {
        await advance(d, const Duration(seconds: 1));
        waited++;
        if (host.opened.isEmpty) continue;
        looks.add((waited, host.opened.single));
        host.opened.clear();
        waited = 0;
      }
      return looks;
    }

    test('is looked for soon, on Wi-Fi, then at the usual pace', () async {
      final (d, host) = await paired();
      host.failure = (_) => const LanHostUnavailable();
      final c = controllerOf(d);
      await c.resume();
      expect(host.opened, [full]);
      expect(await nextLooks(d, host, 5), [
        (15, quick),
        (30, quick),
        (60, quick),
        (300, full),
        (300, full),
      ]);

      for (final restart in [c.syncNow, c.resume]) {
        await restart();
        expect(await nextLooks(d, host, 2), [(15, quick), (30, quick)]);
      }

      host.failure = (_) => null;
      expect(await nextLooks(d, host, 2), [(60, quick), (300, full)]);
      host.failure = (_) => const LanHostUnavailable();
      expect(await nextLooks(d, host, 2), [(300, full), (15, quick)]);

      unawaited(c.pause());
      expect(await nextLooks(d, host, 1), isEmpty);
    });

    test('on a phone is looked for every 15 seconds', () async {
      final (d, host) = await paired(hostId: '${phoneLanHostPrefix}1');
      host.failure = (_) => const LanHostUnavailable();
      await controllerOf(d).resume();
      expect([
        for (final (after, _) in await nextLooks(d, host, 5)) after,
      ], everyElement(15));
    });

    test('keeps what Bluetooth needs until there is other news', () async {
      final (d, host) = await paired();
      host.failure = (wifiOnly) => wifiOnly
          ? const LanHostUnavailable()
          : const LanBluetoothPermission();
      final c = controllerOf(d);
      await c.resume();
      expect(c.state.issue, SyncIssue.lanBluetoothPermission);
      expect(await nextLooks(d, host, 1), [(15, quick)]);
      expect(c.state.issue, SyncIssue.lanBluetoothPermission);
      expect(c.state.running, isFalse);

      host.failure = (_) => const LanNoWifi();
      expect(await nextLooks(d, host, 1), [(30, quick)]);
      expect(c.state.issue, SyncIssue.lanNoWifi);
    });

    test('a request during a quick look gets a full sync', () async {
      final (d, host) = await paired();
      host.failure = (_) => const LanHostUnavailable();
      final c = controllerOf(d);
      await c.resume();
      expect(c.state.looking, isFalse);

      final gate = host.gate = Completer<void>();
      await advance(d, const Duration(seconds: 15));
      expect((c.state.looking, c.state.requested), (true, false));
      expect(c.state.issue, SyncIssue.lanUnavailable);
      // A look that takes long is not followed by another at once.
      await advance(d, const Duration(minutes: 1));

      final request = c.syncNow();
      expect((c.state.looking, c.state.requested), (true, true));
      gate.complete();
      await request;
      expect(host.opened, [full, quick, full]);
      expect((c.state.running, c.state.looking), (false, false));
      expect(await nextLooks(d, host, 1), [(15, quick)]);
      expect(c.state.requested, isFalse);
    });

    test('is being looked for until it answers', () async {
      final (d, host) = await paired();
      host.failure = (_) => const LanHostUnavailable();
      final c = controllerOf(d);
      await c.resume();
      final gate = host.gate = Completer<void>();
      final sync = c.resume();
      await pumpEventQueue();
      c.hostAnswered('another-host');
      expect(c.state.looking, isTrue);
      c.hostAnswered('mac');
      expect((c.state.running, c.state.looking), (true, false));
      gate.complete();
      await sync;
    });
  });

  group('the local network', () {
    /// Three seconds later the next read has been made.
    Future<void> tick(SimDevice d) => advance(d, const Duration(seconds: 3));

    Future<(SimDevice, SyncController, List<String?>, _Network)> hosting({
      Future<void>? Function()? preparing,
    }) async {
      final d = await space.device('phone');
      await d.store.updateLocation(
        SimDevice.location,
        const LanHostLocation(hostId: '${phoneLanHostPrefix}1'),
      );
      final network = _Network();
      final prepared = <String?>[];
      final c = controllerOf(
        d,
        localAddresses: network.read,
        hasWifi: (_) async => network.address != null,
        prepareHost: (_) async {
          prepared.add(network.address);
          await preparing?.call();
          if (network.address == null) throw const LanNoWifi();
          throw const LanPermissionDenied(blocked: true); // Goes no further.
        },
      );
      return (d, c, prepared, network);
    }

    test('a host moves to a new address and says when it has none', () async {
      final (d, c, prepared, network) = await hosting();
      await c.resume();
      await tick(d);
      expect(prepared, ['A']);

      network.address = 'B';
      await tick(d);
      await tick(d);
      expect(prepared, ['A', 'B']);

      network.address = null;
      await tick(d);
      expect(prepared, ['A', 'B']); // Perhaps only a brief drop.
      await tick(d);
      expect(c.state.issue, SyncIssue.lanNoWifi);
      await tick(d);
      await tick(d);
      expect(prepared, ['A', 'B', null]);

      network.address = 'B';
      await tick(d);
      expect(prepared, ['A', 'B', null, 'B']);
      await tick(d);
      expect(prepared, hasLength(4));
    });

    test('a host hosts on its own hotspot and says when it is off', () async {
      final (d, c, prepared, network) = await hosting();
      network.interfaces = [_mobileData];
      await c.resume();
      expect(prepared, [null]);
      expect(c.state.issue, SyncIssue.lanNoWifi);

      network.interfaces = [_mobileData, _hotspot];
      await tick(d);
      expect(prepared, [null, '10.120.4.1']);
      expect(c.state.issue, isNot(SyncIssue.lanNoWifi));

      network.interfaces = [_mobileData];
      await tick(d);
      await tick(d);
      expect(c.state.issue, SyncIssue.lanNoWifi);
      expect(prepared, [null, '10.120.4.1', null]);
    });

    test('a host on its hotspot adds Wi-Fi when it joins one', () async {
      final (d, c, prepared, network) = await hosting();
      network.interfaces = [_hotspot];
      await c.resume();
      await tick(d);
      expect(prepared, ['10.120.4.1']);

      network.interfaces = [_hotspot, _wifi];
      await tick(d);
      expect(prepared, ['10.120.4.1', '192.168.1.20 + 10.120.4.1']);

      network.interfaces = [_wifi, _hotspot];
      await tick(d);
      await tick(d);
      expect(prepared, hasLength(2)); // Listed in another order: no move.
    });

    test('a host on Wi-Fi follows its hotspot on and off', () async {
      final (d, c, prepared, network) = await hosting();
      network.interfaces = [_wifi, _mobileData];
      await c.resume();
      await tick(d);
      expect(prepared, ['192.168.1.20']);

      network.interfaces = [_wifi, _mobileData, _hotspot];
      await tick(d);
      expect(prepared, ['192.168.1.20', '192.168.1.20 + 10.120.4.1']);

      network.interfaces = [_wifi, _mobileData];
      await tick(d);
      expect(prepared, [
        '192.168.1.20',
        '192.168.1.20 + 10.120.4.1',
        '192.168.1.20',
      ]);
      await tick(d);
      await tick(d);
      expect(c.state.issue, isNot(SyncIssue.lanNoWifi));
      expect(prepared, hasLength(3));

      network.interfaces = [_mobileData, _hotspot];
      await tick(d);
      expect(prepared.last, '10.120.4.1'); // Wi-Fi left, the hotspot stays.

      network.interfaces = [_mobileData];
      await tick(d);
      await tick(d);
      expect(c.state.issue, SyncIssue.lanNoWifi);
      expect(prepared, hasLength(5));
      expect(prepared.last, isNull);
    });

    test('a failed read changes nothing', () async {
      final (d, c, prepared, network) = await hosting();
      network.unknown = true;
      await c.resume();
      await tick(d);
      network.unknown = false;
      await tick(d);
      network.unknown = true;
      await tick(d);
      await tick(d);
      network.unknown = false;
      await tick(d);
      expect(prepared, ['A']);

      network.unknown = true;
      await tick(d);
      network
        ..unknown = false
        ..address = 'B';
      await tick(d);
      expect(prepared, ['A', 'B']);
    });

    test('a change during a sync is followed by another', () async {
      final gate = Completer<void>();
      final (d, c, prepared, network) = await hosting(
        preparing: () => gate.future,
      );
      final sync = c.resume();
      await pumpEventQueue();
      network.address = 'B';
      await tick(d);
      await tick(d);
      expect(prepared, ['A']);
      gate.complete();
      await sync;
      expect(prepared, ['A', 'B']);
    });

    test(
      'is read once at a time, only in front and while sync is on',
      () async {
        final (d, c, _, network) = await hosting();
        await c.resume();
        final reads = network.reads;
        final gate = network.gate = Completer<void>();
        await tick(d);
        await tick(d);
        expect(network.reads, reads + 1);
        unawaited(c.pause());
        network.address = 'B';
        gate.complete();
        network.gate = null;
        await pumpEventQueue();
        await tick(d);
        expect(network.reads, reads + 1);

        await c.resume();
        await tick(d);
        expect(network.reads, reads + 3);
        await c.leave();
        await tick(d);
        await tick(d);
        expect(network.reads, reads + 3);
      },
    );

    test('a client looks again after it moved, not when it drops', () async {
      final (d, host) = await paired();
      host.failure = (_) => const LanHostUnavailable();
      final network = _Network();
      await controllerOf(d, localAddresses: network.read).resume();
      await advance(d, const Duration(seconds: 15)); // Uses up one quick look.
      expect(host.opened, [false, true]);

      network.address = null;
      await tick(d);
      await tick(d);
      expect(host.opened, hasLength(2));
      network.address = 'A'; // The same one, but back.
      await tick(d);
      expect(host.opened, [false, true, false]);
      await advance(d, const Duration(seconds: 14));
      expect(host.opened, hasLength(3));
      await advance(d, const Duration(seconds: 1));
      expect(host.opened, [false, true, false, true]);
    });

    test('is not read for a shared folder', () async {
      final d = await space.device('phone');
      final network = _Network();
      await controllerOf(d, localAddresses: network.read).resume();
      await tick(d);
      expect(network.reads, 0);
    });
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

  group('leaving the app', () {
    test('sends an edit that has not settled, then stays quiet', () async {
      final a = await space.device('a');
      final b = await space.device('b');
      final ca = controllerOf(a);
      await ca.resume();
      await addArea(a, 'Home');
      await advance(a, const Duration(seconds: 1));

      await ca.pause();
      expect(runs[a], 2);
      expect(await a.store.hasLocalChanges(), isFalse);
      await b.sync();
      expect(await areaNames(b), ['Home']);
      await advance(a, const Duration(minutes: 10));
      expect(runs[a], 2);
    });

    test('starts nothing without an edit', () async {
      final a = await space.device('a');
      final ca = controllerOf(a);
      await ca.resume();
      expect(ca.pause(), isNull);

      await ca.resume();
      changes[a]!.add(null); // What a sync's own writes notify.
      await pumpEventQueue();
      await ca.pause();
      expect(runs[a], 2);
    });

    test(
      'waits for a running sync, and sends an edit made during it',
      () async {
        final (d, host) = await paired();
        final c = controllerOf(d);
        await c.resume();
        final gate = host.gate = Completer<void>();
        final running = c.syncNow();
        await pumpEventQueue();
        await addArea(d, 'Home');
        var done = false;
        final left = c.pause()!.then((_) => done = true);
        await pumpEventQueue();
        expect(done, isFalse);
        gate.complete();
        await Future.wait([running, left]);
        expect(await d.store.hasLocalChanges(), isFalse);
        expect(c.state.running, isFalse);
      },
    );

    for (final settled in [false, true]) {
      test('during a sync, sends the edit after it on Wi-Fi only '
          '(${settled ? 'settled' : 'not settled'})', () async {
        final (d, host) = await paired();
        final c = controllerOf(d);
        await c.resume();
        host.opened.clear();
        final gate = host.gate = Completer<void>();
        final running = c.syncNow();
        await pumpEventQueue();
        await addArea(d, 'Home');
        // Asks for its sync while the app is still in front.
        if (settled) await advance(d, const Duration(seconds: 5));
        final left = c.pause()!;
        await pumpEventQueue();
        gate.complete();
        await Future.wait([running, left]);
        expect(host.opened, [false, true]);
      });
    }

    test('back in front during a sync, looks everywhere again', () async {
      final (d, host) = await paired();
      final c = controllerOf(d);
      await c.resume();
      host.opened.clear();
      final gate = host.gate = Completer<void>();
      final running = c.syncNow();
      await pumpEventQueue();
      await addArea(d, 'Home');
      final left = c.pause()!;
      await pumpEventQueue();
      final back = c.resume();
      gate.complete();
      await Future.wait([running, left, back]);
      expect(host.opened, [false, false]);
    });

    test('looks on Wi-Fi only and keeps a failure to itself', () async {
      final (d, host) = await paired();
      final c = controllerOf(d);
      await c.resume();
      host.opened.clear();
      for (final failure in [const LanHostUnavailable(), StateError('Cut')]) {
        host.failure = (_) => failure;
        await addArea(d, '$failure');
        await c.pause();
        expect(host.opened, [true]);
        expect(c.state.issue, isNull);
        expect(c.state.pendingLocalChanges, isTrue);

        host.failure = (_) => null;
        await c.resume();
        expect(await d.store.hasLocalChanges(), isFalse);
        host.opened.clear();
      }
    });

    test('a phone host keeps its edits for the next resume', () async {
      final d = await space.device('phone');
      await d.store.updateLocation(
        SimDevice.location,
        const LanHostLocation(hostId: '${phoneLanHostPrefix}1'),
      );
      final c = controllerOf(d);
      await c.resume();
      final before = runs[d];
      await addArea(d, 'Home');
      expect(c.pause(), isNull);
      await pumpEventQueue();
      expect(runs[d], before);
    });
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

    unawaited(cb.pause());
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

      // Edits no longer go anywhere: they are only kept, for joining this
      // space again (ADR 0020 §9).
      await addArea(a, 'Work');
      expect(await a.store.awayJournal(), isNotNull);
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

/// A paired host: [failure] says what a sync with it runs into.
final class _Host implements SyncLocations {
  _Host(this.storage);

  final SyncStorage storage;

  /// For each sync, whether it was to look on Wi-Fi only.
  final opened = <bool>[];
  Object? Function(bool wifiOnly) failure = (_) => null;

  /// Holds up every answer until it completes.
  Completer<void>? gate;

  @override
  SyncStorage open(SyncLocation location, {bool wifiOnly = false}) {
    opened.add(wifiOnly);
    return _HostStorage(this, wifiOnly);
  }

  @override
  Future<FolderLocation?> chooseFolder() async => null;

  @override
  Future<void> release(SyncLocation location) async {}
}

final class _HostStorage implements SyncStorage {
  _HostStorage(this.host, this.wifiOnly);

  final _Host host;
  final bool wifiOnly;

  Future<SyncStorage> _reach() async {
    await host.gate?.future;
    if (host.failure(wifiOnly) case final failure?) throw failure;
    return host.storage;
  }

  @override
  Future<List<String>> list(String folder) async =>
      (await _reach()).list(folder);

  @override
  Future<Uint8List?> read(String path) async => (await _reach()).read(path);

  @override
  Future<void> write(String path, Uint8List bytes) async =>
      (await _reach()).write(path, bytes);

  @override
  Future<void> delete(String path) async => (await _reach()).delete(path);
}

/// What the system says about this device's local addresses.
final class _Network {
  String? _address = 'A';
  bool unknown = false;
  int reads = 0;
  Completer<void>? gate;

  /// When set, the addresses are picked from these as on a phone.
  List<LocalInterfaceAddress>? interfaces;

  List<String> get addresses =>
      interfaces == null ? [?_address] : pickLocalAddresses(interfaces!);

  /// All of [addresses] in one, null for none.
  String? get address => addresses.isEmpty ? null : addresses.join(' + ');
  set address(String? value) => _address = value;

  Future<List<String>> read() async {
    reads++;
    await gate?.future;
    if (unknown) throw StateError('Not known');
    return addresses;
  }
}

const _wifi = LocalInterfaceAddress(
  address: '192.168.1.20',
  interface: 'wlan0',
  wifi: true,
);
const _hotspot = LocalInterfaceAddress(
  address: '10.120.4.1',
  interface: 'ap0',
  broadcast: true,
);
const _mobileData = LocalInterfaceAddress(
  address: '10.32.7.9',
  interface: 'rmnet_data0',
  excluded: true,
);
