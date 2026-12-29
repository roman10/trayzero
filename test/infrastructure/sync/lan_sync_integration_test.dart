import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cleartray/application/sync/create_sync_space.dart';
import 'package:cleartray/application/sync/lan_sync.dart';
import 'package:cleartray/application/sync/lan_sync_host.dart';
import 'package:cleartray/application/sync/leave_sync_space.dart';
import 'package:cleartray/application/sync/sync_controller.dart';
import 'package:cleartray/application/sync/sync_providers.dart';
import 'package:cleartray/application/sync/merge_join_reports.dart';
import 'package:cleartray/application/sync/safety_backup.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/core/secret_store.dart';
import 'package:cleartray/core/sync_location.dart';
import 'package:cleartray/core/sync_storage.dart';
import 'package:cleartray/data/repositories/attachment_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/sync/lan_pairing_code.dart';
import 'package:cleartray/domain/sync/sync_problem.dart';
import 'package:cleartray/features/sync/lan_sync_widgets.dart';
import 'package:cleartray/features/sync/sync_screen.dart';
import 'package:cleartray/features/sync/sync_setup.dart';
import 'package:cleartray/infrastructure/sync/lan_bluetooth.dart';
import 'package:cleartray/infrastructure/sync/lan_discovery.dart';
import 'package:cleartray/infrastructure/sync/lan_sync_locations.dart';
import 'package:paired_store/transport.dart' hide LanDiscovery;
import 'package:material_ui/material_ui.dart' show FilledButton;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/folder_backup_fake.dart';
import '../../support/harness.dart' show TestEnv, pumpApp;
import '../../support/sync_sim.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = MethodChannel('paired_store');
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  testWidgets(
    'the join dialog survives setup being replaced during the first sync',
    (tester) async {
      messenger.setMockMethodCallHandler(
        channel,
        (call) async => call.method == 'localAddress' ? '127.0.0.1' : null,
      );
      final env = await TestEnv.create();
      addTearDown(env.dispose);
      late Completer<void> paired;
      late Completer<void> resume;
      late Completer<void> synced;
      late SyncController controller;
      late _LanDevice mac, phone;
      late String code;
      await tester.runAsync(() async {
        paired = Completer<void>();
        resume = Completer<void>();
        synced = Completer<void>();
        mac = await _device('mac');
        phone = await _device(
          'iphone',
          refresh: () async {
            await controller.refresh();
            paired.complete();
            await resume.future;
            await controller.syncNow();
            synced.complete();
          },
        );
        await mac.addItem('from-mac', 'Read this on the phone');
        code = await mac.lan.startHost('My Mac');
      });
      addTearDown(mac.close);
      addTearDown(phone.close);
      await pumpApp(
        tester,
        const SyncScreen(),
        env: env,
        extraOverrides: [
          joinedSpacesProvider.overrideWithValue(phone.device.spaces),
          lanSyncProvider.overrideWithValue(phone.lan),
          lanSyncScannerProvider.overrideWithValue((_) async => code),
          syncControllerProvider.overrideWith(
            (_) => controller = SyncController(
              store: phone.device.store,
              run: () => phone.device.runSync,
              leave: () async {},
              clock: phone.device.clock,
              localChanges: const Stream.empty(),
            ),
          ),
        ],
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Scan a QR code'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Pair and sync'),
      );
      // Run real sockets outside the widget clock. Let the overview replace
      // setup before the first sync returns, just as it does on a phone.
      await tester.runAsync(
        () => HttpOverrides.runWithHttpOverrides(() async {
          button.onPressed!();
          await paired.future.timeout(const Duration(seconds: 10));
        }, _RealHttpOverrides()),
      );
      await tester.pump();
      expect(find.byType(SyncSetup), findsNothing);
      await tester.runAsync(() async {
        resume.complete();
        await synced.future.timeout(const Duration(seconds: 10));
        expect(
          (await phone.items.getById('from-mac'))?.title,
          'Read this on the phone',
        );
      });
      await tester.pumpAndSettle();
      expect(find.text('Couldn’t connect to the other device'), findsNothing);
      expect(find.text('Your lists are in sync'), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Your lists are in sync'), findsNothing);
      // The device list probes the host on the widget clock, where real
      // sockets don't answer. Let that time out.
      await tester.pump(lanConnectTimeout);
    },
  );

  test('pairs over TLS, merges both devices and revokes access', () {
    return HttpOverrides.runWithHttpOverrides(() async {
      int? advertisedPort;
      var discoveryCalls = 0;
      messenger.setMockMethodCallHandler(channel, (call) async {
        switch (call.method) {
          case 'localAddress':
            return '127.0.0.1';
          case 'advertise':
            advertisedPort = call.arguments['port'] as int;
          case 'stop':
            advertisedPort = null;
          case 'resolve':
            discoveryCalls++;
            if (advertisedPort case final port?) {
              return {'host': '127.0.0.1', 'port': port};
            }
        }
        return null;
      });
      final mac = await _device('mac');
      final phoneSecrets = MemorySecretStore();
      final phone = await _device('android', secrets: phoneSecrets);
      addTearDown(mac.close);
      addTearDown(phone.close);

      await mac.addItem('mac-item', 'From the Mac');
      await phone.addItem('phone-item', 'From Android');
      await mac.addAttachment('mac-item', [3, 1, 4]);
      await phone.addAttachment('phone-item', [1, 5, 9]);
      final remoteWrite = mac.hosting.remoteChanges.first;
      final code = await mac.lan.startHost('My Mac');
      final invitation = await mac.lan.invitationStatus(code);
      expect(invitation.expiresAt, isNotNull);
      expect(invitation.peer, isNull);

      await phone.lan.backUpAndJoin(
        backUp: noBackup,
        code,
        deviceName: 'My Android',
      );
      final firstSync = await mac.lan.invitationStatus(code);
      expect(firstSync.expiresAt, isNull);
      expect(firstSync.peer?.name, 'My Android');
      expect(firstSync.peer?.lastCompletedAt, isNotNull);
      await remoteWrite.timeout(const Duration(seconds: 3));
      await mac.device.sync();

      expect((await phone.items.getById('mac-item'))?.title, 'From the Mac');
      expect((await mac.items.getById('phone-item'))?.title, 'From Android');
      expect(await phone.attachmentBytes('mac-item'), [3, 1, 4]);
      expect(await mac.attachmentBytes('phone-item'), [1, 5, 9]);

      final host = (await mac.device.store.state())!;
      final client = (await phone.device.store.state())!;
      final hostLocation =
          SyncLocation.decode(host.location) as LanHostLocation;
      final clientLocation =
          SyncLocation.decode(client.location) as LanClientLocation;
      expect(client.spaceId, host.spaceId);
      expect(clientLocation.hostName, 'My Mac');
      expect(client.location, isNot(contains(code)));

      // After relaunch the verified address can still work even when NSD
      // reports a stale port for this Mac.
      final livePort = advertisedPort;
      final unused = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      advertisedPort = unused.port;
      await unused.close();
      final restoredClient = LanSyncLocations(
        folders: MemorySyncLocations({}),
        secrets: phoneSecrets,
      );
      expect(
        await restoredClient.open(clientLocation).read('space.json'),
        isNotNull,
      );
      advertisedPort = livePort;

      await mac.locations.close();
      await phone.addItem('offline-item', 'Added while the Mac was away');
      await expectLater(
        phone.device.sync(),
        throwsA(isA<LanHostUnavailable>()),
      );

      // Simulate a restart on a different port. Discovery finds the host
      // again, using the persisted certificate and peer credential.
      final occupyingSocket = await ServerSocket.bind(
        InternetAddress.anyIPv4,
        clientLocation.endpoint!.port,
      );
      addTearDown(occupyingSocket.close);
      final restarted = await mac.hosting.serve(hostLocation);
      expect(restarted.port, isNot(clientLocation.endpoint!.port));
      expect(
        (await mac.lan.peers()).single.lastCompletedAt,
        firstSync.peer?.lastCompletedAt,
      );
      // The host hears of it at once, also when a sync brings no changes.
      final reported = mac.hosting.peersChanged.first;
      await phone.device.sync();
      await reported;
      await mac.device.sync();
      expect(
        (await mac.items.getById('offline-item'))?.title,
        'Added while the Mac was away',
      );

      final invitationAfterRestart = LanPairingCode.parse(
        await mac.lan.pairingCode(),
      );
      // A still-valid QR can carry an address the Mac no longer listens on.
      // Reconnect should keep the verified address for the following sync.
      final stale = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final staleCode = LanPairingCode(
        endpoint: invitationAfterRestart.endpoint!.replace(port: stale.port),
        fingerprint: invitationAfterRestart.fingerprint,
        hostId: invitationAfterRestart.hostId,
        token: invitationAfterRestart.token,
      );
      await stale.close();
      final callsBeforeReconnect = discoveryCalls;
      await phone.lan.reconnect(staleCode.encode());
      expect(discoveryCalls - callsBeforeReconnect, 1);
      final repaired = (await phone.device.store.state())!;
      final repairedLocation =
          SyncLocation.decode(repaired.location) as LanClientLocation;
      expect(repairedLocation.endpoint, invitationAfterRestart.endpoint);
      final peer = (await mac.lan.peers()).single;
      expect(peer.name, 'My Android');

      final tablet = await _device('tablet');
      addTearDown(tablet.close);
      final tabletCode = await mac.lan.pairingCode();
      await tablet.lan.backUpAndJoin(
        backUp: noBackup,
        tabletCode,
        deviceName: 'My tablet',
      );
      final tabletReport = (await mac.lan.invitationStatus(tabletCode)).peer;
      expect(tabletReport?.name, 'My tablet');
      expect(tabletReport?.lastCompletedAt, isNotNull);
      expect(
        (await mac.lan.peers()).map((peer) => peer.name),
        containsAll(['My Android', 'My tablet']),
      );
      expect(
        (await tablet.items.getById('offline-item'))?.title,
        'Added while the Mac was away',
      );

      await mac.lan.removePeer(peer.id);
      expect((await mac.lan.peers()).single.id, tabletReport?.id);
      expect(await tablet.device.sync(), isNotNull);
      await expectLater(phone.device.sync(), throwsA(isA<LanAccessRevoked>()));
      expect((await phone.items.getById('phone-item'))?.title, 'From Android');
    }, _RealHttpOverrides());
  });

  test('Mac catches up after an iPhone host resumes and removes a file', () {
    return HttpOverrides.runWithHttpOverrides(() async {
      int? port;
      messenger.setMockMethodCallHandler(channel, (call) async {
        switch (call.method) {
          case 'localAddress':
            return '127.0.0.1';
          case 'advertise':
            port = call.arguments['port'] as int;
          case 'stop':
            port = null;
          case 'resolve':
            if (port case final active?) {
              return {'host': '127.0.0.1', 'port': active};
            }
        }
        return null;
      });
      final phone = await _device('iphone');
      addTearDown(phone.close);
      final mac = await _device('mac', bluetooth: _UnexpectedBluetooth());
      addTearDown(mac.close);
      await phone.addItem('phone-item', 'From the phone');
      await phone.addAttachment('phone-item', [0, 17, 255]);
      await mac.addItem('mac-item', 'From the Mac');
      await mac.addAttachment('mac-item', [255, 45, 0]);
      final code = await phone.lan.startHost('iPhone', phone: true);
      await mac.lan.backUpAndJoin(backUp: noBackup, code, deviceName: 'Mac');
      await phone.device.sync();
      expect(await mac.attachmentBytes('phone-item'), [0, 17, 255]);
      expect(await phone.attachmentBytes('mac-item'), [255, 45, 0]);
      final removed = (await mac._attachments.getForItem('phone-item')).single;
      final peer = (await phone.lan.peers()).single;
      final location =
          SyncLocation.decode((await phone.device.store.state())!.location)
              as LanHostLocation;

      await phone.hosting.setForeground(false);
      await mac.addItem('offline', 'While iPhone slept');
      await expectLater(mac.device.sync(), throwsA(isA<LanHostUnavailable>()));
      await phone.device.db.customStatement(
        "DELETE FROM attachments WHERE id = 'phone-item-attachment'",
      );
      await phone.hosting.setForeground(true);
      await phone.hosting.prepare(location);
      await phone.device.sync();
      await mac.device.sync();
      await phone.device.sync();
      expect(
        (await phone.items.getById('offline'))?.title,
        'While iPhone slept',
      );
      expect(await mac._attachments.getForItem('phone-item'), isEmpty);
      expect(await mac.device.attachmentFiles.read(removed.path), isNull);
      expect(await mac.attachmentBytes('mac-item'), [255, 45, 0]);
      expect((await phone.lan.peers()).single.id, peer.id);

      await phone.lan.removePeer(peer.id);
      await expectLater(mac.device.sync(), throwsA(isA<LanAccessRevoked>()));
      expect((await mac.items.getById('phone-item'))?.title, 'From the phone');
    }, _RealHttpOverrides());
  });

  test('recovers Wi-Fi after moving with Bonjour blocked', () async {
    await HttpOverrides.runWithHttpOverrides(() async {
      var lookups = 0;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'resolve') lookups++;
        return call.method == 'localAddress' ? '127.0.0.1' : null;
      });
      final bluetooth = _LoopbackBluetooth();
      final phoneSecrets = MemorySecretStore();
      final mac = await _device('mac', bluetooth: bluetooth);
      final phone = await _device(
        'android',
        bluetooth: bluetooth,
        secrets: phoneSecrets,
      );
      addTearDown(mac.close);
      addTearDown(phone.close);
      final code = await mac.lan.startHost('My Mac', bluetooth: true);
      await phone.lan.backUpAndJoin(
        backUp: noBackup,
        code,
        deviceName: 'My Android',
      );
      final membership = (await phone.device.store.state())!;
      final paired =
          SyncLocation.decode(membership.location) as LanClientLocation;
      expect(bluetooth.connections, 0);

      await mac.locations.close();
      final oldPort = await ServerSocket.bind(
        InternetAddress.anyIPv4,
        paired.endpoint!.port,
      );
      oldPort.listen((socket) => socket.destroy());
      addTearDown(oldPort.close);
      final replacement = LanPairingCode.parse(await mac.lan.pairingCode());
      expect(replacement.endpoint, isNot(paired.endpoint));
      final bluetoothTransfers = <String>[];
      final subscription = phone.locations.bluetoothUsed.listen(
        bluetoothTransfers.add,
      );
      addTearDown(subscription.cancel);

      await phone.addItem('after-move', 'Added on Wi-Fi 2');
      expect(await phone.device.sync(), isNotNull);
      await mac.device.sync();
      expect(
        (await mac.items.getById('after-move'))?.title,
        'Added on Wi-Fi 2',
      );
      expect(lookups, greaterThan(0));
      expect(bluetooth.connections, 1);
      expect(bluetoothTransfers, isEmpty);
      expect((await mac.lan.peers()).single.id, paired.peerId);

      // A fresh client has only the original pairing and the saved address.
      // It should reach the same Mac even with Bluetooth denied.
      bluetooth.permissionDenied = true;
      final restoredClient = LanSyncLocations(
        folders: MemorySyncLocations({}),
        secrets: phoneSecrets,
        bluetooth: bluetooth,
      );
      addTearDown(restoredClient.close);
      final lookupsBeforeRestart = lookups;
      expect(await restoredClient.open(paired).read('space.json'), isNotNull);
      expect(lookups, lookupsBeforeRestart);
      expect(bluetooth.connections, 1);

      await mac.locations.close();
      final secondOldPort = await ServerSocket.bind(
        InternetAddress.anyIPv4,
        replacement.endpoint!.port,
      );
      secondOldPort.listen((socket) => socket.destroy());
      addTearDown(secondOldPort.close);
      final freshQr = await mac.lan.pairingCode();
      await expectLater(
        phone.device.sync(),
        throwsA(isA<LanBluetoothPermission>()),
      );
      await phone.lan.reconnect(freshQr);
      final repaired = (await phone.device.store.state())!;
      final repairedLocation =
          SyncLocation.decode(repaired.location) as LanClientLocation;
      expect(repairedLocation.endpoint, LanPairingCode.parse(freshQr).endpoint);
      expect(repairedLocation.peerId, paired.peerId);
      expect(repaired.spaceId, membership.spaceId);
      expect(bluetoothTransfers, isEmpty);
    }, _RealHttpOverrides());
  });

  test(
    'pairs without Wi-Fi and syncs the same encrypted space over fallback',
    () {
      return HttpOverrides.runWithHttpOverrides(() async {
        messenger.setMockMethodCallHandler(channel, (_) async => null);
        final bluetooth = _LoopbackBluetooth();
        final mac = await _device('mac', bluetooth: bluetooth);
        final phone = await _device('android', bluetooth: bluetooth);
        addTearDown(mac.close);
        addTearDown(phone.close);
        await mac.addItem('mac-item', 'From the Mac');
        await phone.addItem('phone-item', 'From Android');

        final code = await mac.lan.startHost('My Mac', bluetooth: true);
        expect(code, startsWith('trayzero-lan://pair/v2?'));
        final used = phone.locations.bluetoothUsed.first;
        await phone.lan.backUpAndJoin(
          backUp: noBackup,
          code,
          deviceName: 'My Android',
        );
        expect(await used, 'mac-host');
        await mac.device.sync();
        expect((await phone.items.getById('mac-item'))?.title, 'From the Mac');
        expect((await mac.items.getById('phone-item'))?.title, 'From Android');
        final member = (await phone.device.store.state())!;
        final location =
            SyncLocation.decode(member.location) as LanClientLocation;
        expect(location.endpoint, isNull);
        expect(
          (await mac.lan.invitationStatus(code)).peer?.lastCompletedAt,
          isNotNull,
        );

        final peer = (await mac.lan.peers()).single;
        await mac.lan.removePeer(peer.id);
        await expectLater(
          phone.device.sync(),
          throwsA(isA<LanAccessRevoked>()),
        );
        await mac.lan.setBluetoothHosting(false);
        expect(await mac.lan.bluetoothHosting(), isFalse);
        await expectLater(
          mac.lan.pairingCode(),
          throwsA(isA<LanHostUnavailable>()),
        );
      }, _RealHttpOverrides());
    },
  );

  test('a Wi-Fi only sync leaves Bluetooth alone', () {
    return HttpOverrides.runWithHttpOverrides(() async {
      messenger.setMockMethodCallHandler(
        channel,
        // A network that neither finds the Mac nor leads to it.
        (call) async => call.method == 'hasLocalNetwork' ? true : null,
      );
      final bluetooth = _LoopbackBluetooth();
      final mac = await _device('mac', bluetooth: bluetooth);
      final phone = await _device('android', bluetooth: bluetooth);
      addTearDown(mac.close);
      addTearDown(phone.close);
      await phone.lan.backUpAndJoin(
        backUp: noBackup,
        await mac.lan.startHost('My Mac', bluetooth: true),
        deviceName: 'My Android',
      );
      final events = <String>[];
      final subscriptions = [
        phone.locations.bluetoothUsed.listen((_) => events.add('bluetooth')),
        phone.locations.hostAnswered.listen((id) => events.add(id)),
      ];
      addTearDown(() => [for (final s in subscriptions) s.cancel()].wait);

      final connections = bluetooth.connections;
      await expectLater(
        phone.device.runSync(wifiOnly: true),
        throwsA(isA<LanHostUnavailable>()),
      );
      expect(bluetooth.connections, connections);
      expect(events, isEmpty);

      expect(await phone.device.sync(), isNotNull);
      expect(events.take(2), ['bluetooth', 'mac-host']);

      events.clear();
      bluetooth.ports.clear();
      await expectLater(
        phone.device.sync(),
        throwsA(isA<LanHostUnavailable>()),
      );
      expect(events, isEmpty);
    }, _RealHttpOverrides());
  });

  test('a failed credential save rolls back the paired device on the Mac', () {
    return HttpOverrides.runWithHttpOverrides(() async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        return call.method == 'localAddress' ? '127.0.0.1' : null;
      });
      final mac = await _device('mac');
      final phone = await _device('android', secrets: _UnwritableSecrets());
      addTearDown(mac.close);
      addTearDown(phone.close);

      final code = await mac.lan.startHost('My Mac');
      await expectLater(
        phone.lan.backUpAndJoin(
          backUp: noBackup,
          code,
          deviceName: 'My Android',
        ),
        throwsA(isA<PlatformException>()),
      );
      expect(await phone.device.store.state(), isNull);
      expect(await mac.lan.peers(), isEmpty);
    }, _RealHttpOverrides());
  });

  test('a phone with data of its own backs it up before it joins, and a '
      'backup not saved changes nothing', () {
    return HttpOverrides.runWithHttpOverrides(() async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        return call.method == 'localAddress' ? '127.0.0.1' : null;
      });
      final mac = await _device('mac');
      final phone = await _device('android');
      final empty = await _device('tablet');
      addTearDown(mac.close);
      addTearDown(phone.close);
      addTearDown(empty.close);
      await mac.addItem('shared', 'From the Mac');
      await phone.addItem('shared', 'Older, on the phone');
      await phone.addItem('phone-item', 'From Android');
      // Turned on later than the Mac's, so the Mac's copy is the shared one.
      phone.device.clock.advance(const Duration(minutes: 1));

      // Not saved: nothing changes here, and nothing reaches the Mac, so its
      // code is still unused.
      final code = await mac.lan.startHost('My Mac');
      var paired = false;
      await expectLater(
        phone.lan.backUpAndJoin(
          code,
          deviceName: 'My Android',
          backUp: () async => throw const BackupNotSaved(),
          onPaired: () => paired = true,
        ),
        throwsA(isA<BackupNotSaved>()),
      );
      expect(paired, isFalse);
      expect(await phone.device.store.state(), isNull);
      expect(await phone.device.store.hasLocalChanges(), isFalse);
      expect(
        (await phone.items.getById('shared'))?.title,
        'Older, on the phone',
      );
      expect(await mac.lan.peers(), isEmpty);
      final unused = await mac.lan.invitationStatus(code);
      expect(unused.expiresAt, isNotNull);
      expect(unused.peer, isNull);

      // Saved: taken while sync is still off here, then the same code pairs.
      final seen = <bool>[];
      await phone.lan.backUpAndJoin(
        code,
        deviceName: 'My Android',
        backUp: () async => seen.add(await phone.device.store.state() == null),
      );
      expect(seen, [true]);
      expect((await phone.items.getById('shared'))?.title, 'From the Mac');
      expect(
        phone.device.reports.take(),
        const JoinCounts(added: 1, replaced: 1),
      );
      expect((await mac.lan.peers()).map((peer) => peer.name), ['My Android']);

      // A device with nothing of its own is not asked.
      var asked = false;
      await empty.lan.backUpAndJoin(
        await mac.lan.pairingCode(),
        deviceName: 'Tablet',
        backUp: () async => asked = true,
      );
      expect(asked, isFalse);
    }, _RealHttpOverrides());
  });

  test('a join that fails after pairing leaves the host no device', () {
    return HttpOverrides.runWithHttpOverrides(() async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        return call.method == 'localAddress' ? '127.0.0.1' : null;
      });
      final mac = await _device('mac');
      final phone = await _device('android');
      addTearDown(mac.close);
      addTearDown(phone.close);
      await phone.addItem('phone-item', 'From Android');
      final code = await mac.lan.startHost('My Mac');
      final backup = await phone.lan.backUpBeforeJoin(noBackup);
      // Edited after the backup: the host has accepted this device by the
      // time sync would turn on here, and refuses it again.
      await phone.addItem('later', 'Added later');
      await expectLater(
        phone.lan.join(code, deviceName: 'My Android', backedUp: backup),
        throwsA(isA<LocalDataChanged>()),
      );
      expect(await phone.device.store.state(), isNull);
      expect(await mac.lan.peers(), isEmpty);
    }, _RealHttpOverrides());
  });

  group('a phone that leaves and pairs again', () {
    late _SwitchableSecrets secrets;
    late _LanDevice mac;
    late _LanDevice phone;

    Future<void> run(Future<void> Function() body) =>
        HttpOverrides.runWithHttpOverrides(() async {
          messenger.setMockMethodCallHandler(
            channel,
            (call) async => call.method == 'localAddress' ? '127.0.0.1' : null,
          );
          secrets = _SwitchableSecrets();
          mac = await _device('mac');
          phone = await _device('android', secrets: secrets);
          addTearDown(mac.close);
          addTearDown(phone.close);
          await phone.lan.backUpAndJoin(
            backUp: noBackup,
            await mac.lan.startHost('My Mac'),
            deviceName: 'My Android',
          );
          await body();
        }, _RealHttpOverrides());

    Future<LanClientLocation> client() async =>
        SyncLocation.decode((await phone.device.store.state())!.location)
            as LanClientLocation;

    Iterable<String> kept() =>
        secrets.values.keys.where((key) => key.contains('unrevoked'));

    /// What the Mac answers the credential in [values] with.
    Future<void> readWith(Map<String, String> values, LanClientLocation old) {
      final restored = LanSyncLocations(
        folders: MemorySyncLocations({}),
        secrets: MemorySecretStore()..values.addAll(values),
      );
      addTearDown(restored.close);
      return restored.open(old).list('blobs');
    }

    test('replaces its entry on a host it could not reach', () async {
      await run(() async {
        final old = await client();
        final oldSecrets = Map.of(secrets.values);
        await mac.locations.close();
        await phone.leave();
        expect(await phone.device.store.state(), isNull);
        expect(secrets.values.keys, [kept().single]);

        final superseded = await mac.lan.pairingCode();
        final code = await mac.lan.pairingCode();
        expect((await mac.lan.peers()).single.id, old.peerId);
        await expectLater(
          phone.lan.backUpAndJoin(
            backUp: noBackup,
            superseded,
            deviceName: 'My Android',
          ),
          throwsA(isA<LanPairingExpired>()),
        );
        expect(kept(), hasLength(1));

        await phone.lan.backUpAndJoin(
          backUp: noBackup,
          code,
          deviceName: 'My Android',
        );
        final peer = (await mac.lan.peers()).single;
        expect(peer.id, (await client()).peerId);
        expect(peer.id, isNot(old.peerId));
        expect(kept(), isEmpty);
        final current = LanClientLocation(
          hostId: old.hostId,
          peerId: old.peerId,
          fingerprint: old.fingerprint,
          endpoint: LanPairingCode.parse(code).endpoint,
        );
        await expectLater(
          readWith(oldSecrets, current),
          throwsA(isA<LanAccessRevoked>()),
        );
      });
    });

    test('keeps nothing once the host confirmed', () async {
      await run(() async {
        await phone.leave();
        expect(await mac.lan.peers(), isEmpty);
        expect(secrets.values, isEmpty);
      });
    });

    test('keeps nothing when the host had already removed it', () async {
      await run(() async {
        await mac.lan.removePeer((await client()).peerId);
        await phone.leave();
        expect(secrets.values, isEmpty);
      });
    });

    test('replaces a pairing whose setup and cleanup failed', () async {
      await run(() async {
        await phone.leave();
        final code = LanPairingCode.parse(await mac.lan.pairingCode());
        final (endpoint, peer) = await phone.locations.pair(code, 'Phone');
        await mac.locations.close();
        await phone.locations.discardUncommittedPeer(
          LanClientLocation(
            hostId: code.hostId,
            peerId: peer.peerId,
            fingerprint: code.fingerprint,
            endpoint: endpoint,
          ),
          peer.credential,
        );
        await phone.lan.backUpAndJoin(
          backUp: noBackup,
          await mac.lan.pairingCode(),
          deviceName: 'My Android',
        );
        expect((await mac.lan.peers()).single.name, 'My Android');
      });
    });

    test('can leave and join while secure storage fails', () async {
      await run(() async {
        await mac.locations.close();
        secrets.failWrites = true;
        await phone.leave();
        expect(await phone.device.store.state(), isNull);
        expect(secrets.values, isEmpty);

        // Without the old credential the Mac lists the phone twice.
        secrets.failWrites = false;
        await phone.lan.backUpAndJoin(
          backUp: noBackup,
          await mac.lan.pairingCode(),
          deviceName: 'My Android',
        );
        expect(await mac.lan.peers(), hasLength(2));
        await mac.locations.close();
        secrets.failAll = true;
        await phone.leave();
        expect(await phone.device.store.state(), isNull);
      });
    });

    test('sends nothing to another host that uses the same ID', () async {
      await run(() async {
        final old = await client();
        await mac.locations.close();
        await phone.leave();
        final identity = await LanTlsIdentity.loadOrCreate(
          MemorySecretStore(),
          'other-device',
          name: 'Trayzero Local Sync',
        );
        final other = await HttpServer.bindSecure(
          InternetAddress.loopbackIPv4,
          0,
          identity.securityContext,
        );
        addTearDown(() => other.close(force: true));
        final bodies = <Object?>[];
        other.listen((request) async {
          bodies.add(jsonDecode(await utf8.decodeStream(request)));
          request.response.statusCode = HttpStatus.unauthorized;
          await request.response.close();
        });
        await expectLater(
          phone.lan.backUpAndJoin(
            backUp: noBackup,
            LanPairingCode(
              endpoint: Uri(
                scheme: 'https',
                host: '127.0.0.1',
                port: other.port,
              ),
              fingerprint: identity.fingerprint,
              hostId: old.hostId,
              token: 'A' * 43,
            ).encode(),
            deviceName: 'My Android',
          ),
          throwsA(isA<LanPairingExpired>()),
        );
        expect(bodies, [
          {'host': old.hostId, 'name': 'My Android'},
        ]);
        expect(kept(), hasLength(1));
      });
    });
  });

  test(
    'three phones keep their pairings and catch up after hosting pauses',
    () {
      return HttpOverrides.runWithHttpOverrides(() async {
        int? advertisedPort;
        messenger.setMockMethodCallHandler(channel, (call) async {
          switch (call.method) {
            case 'localAddress':
              return '127.0.0.1';
            case 'advertise':
              expect(call.arguments['name'], startsWith('Trayzero-phone-'));
              advertisedPort = call.arguments['port'] as int;
            case 'stop':
              advertisedPort = null;
            case 'resolve':
              if (advertisedPort case final port?) {
                return {'host': '127.0.0.1', 'port': port};
              }
          }
          return null;
        });
        final host = await _device('ios');
        final first = await _device(
          'android',
          bluetooth: _UnexpectedBluetooth(),
        );
        final second = await _device(
          'other-ios',
          bluetooth: _UnexpectedBluetooth(),
        );
        addTearDown(host.close);
        addTearDown(first.close);
        addTearDown(second.close);

        final initial = await host.lan.startHost('Hosting iPhone', phone: true);
        await first.lan.backUpAndJoin(
          backUp: noBackup,
          initial,
          deviceName: 'Android phone',
        );
        await second.lan.backUpAndJoin(
          backUp: noBackup,
          await host.lan.pairingCode(),
          deviceName: 'Other iPhone',
        );
        final hostLocation =
            SyncLocation.decode((await host.device.store.state())!.location)
                as LanHostLocation;

        await host.hosting.setForeground(false);
        expect(advertisedPort, isNull);
        await expectLater(
          host.lan.pairingCode(),
          throwsA(isA<LanHostUnavailable>()),
        );
        await first.addItem('offline-android', 'Android offline edit');
        await second.addItem('offline-ios', 'iOS offline edit');
        await expectLater(
          first.device.sync(),
          throwsA(isA<LanHostUnavailable>()),
        );
        await expectLater(
          second.device.sync(),
          throwsA(isA<LanHostUnavailable>()),
        );

        final oldEndpoint = LanPairingCode.parse(initial).endpoint!;
        final otherIdentity = await LanTlsIdentity.loadOrCreate(
          MemorySecretStore(),
          'other-device',
          name: 'Trayzero Local Sync',
        );
        final otherDevice = await HttpServer.bindSecure(
          InternetAddress.loopbackIPv4,
          oldEndpoint.port,
          otherIdentity.securityContext,
        );
        var wrongHostRequests = 0;
        otherDevice.listen((request) async {
          wrongHostRequests++;
          await request.response.close();
        });
        addTearDown(() => otherDevice.close(force: true));
        await host.hosting.setForeground(true);
        await host.hosting.prepare(hostLocation);
        expect(advertisedPort, isNot(oldEndpoint.port));
        final restored = LanPairingCode.parse(await host.lan.pairingCode());
        expect(restored.fingerprint, LanPairingCode.parse(initial).fingerprint);
        expect(
          (await host.lan.peers()).map((peer) => peer.name),
          unorderedEquals(['Android phone', 'Other iPhone']),
        );

        await first.device.sync();
        await second.device.sync();
        await host.device.sync();
        await first.device.sync();
        expect(wrongHostRequests, 0);
        for (final device in [host, first, second]) {
          expect(
            (await device.items.getById('offline-android'))?.title,
            'Android offline edit',
          );
          expect(
            (await device.items.getById('offline-ios'))?.title,
            'iOS offline edit',
          );
        }
      }, _RealHttpOverrides());
    },
  );

  test('a phone pairs through whichever of the host’s networks it shares', () {
    return HttpOverrides.runWithHttpOverrides(() async {
      messenger.setMockMethodCallHandler(
        channel,
        (call) async => call.method == 'localAddress' ? '127.0.0.1' : null,
      );
      final host = await _device('android');
      final laptop = await _device('tablet', bluetooth: _UnexpectedBluetooth());
      addTearDown(host.close);
      addTearDown(laptop.close);
      final shown = LanPairingCode.parse(
        await host.lan.startHost('Android phone', phone: true),
      );
      // The host's Wi-Fi, which this device isn't on, then its hotspot.
      final code = LanPairingCode(
        endpoint: shown.endpoint!.replace(host: '10.255.255.1'),
        alternates: [shown.endpoint!],
        fingerprint: shown.fingerprint,
        hostId: shown.hostId,
        token: shown.token,
      );

      final watch = Stopwatch()..start();
      await laptop.lan.backUpAndJoin(
        backUp: noBackup,
        code.encode(),
        deviceName: 'Tablet',
      );
      expect(watch.elapsed, lessThan(lanConnectTimeout));
      final location =
          SyncLocation.decode((await laptop.device.store.state())!.location)
              as LanClientLocation;
      expect(location.endpoint, shown.endpoint);
      expect((await host.lan.peers()).single.name, 'Tablet');
    }, _RealHttpOverrides());
  });

  test('a phone host follows its networks without dropping a client', () {
    return HttpOverrides.runWithHttpOverrides(() async {
      try {
        await (await ServerSocket.bind(
          InternetAddress.loopbackIPv6,
          0,
        )).close();
      } on SocketException {
        markTestSkipped('No IPv6 loopback to stand in for a hotspot');
        return;
      }
      var advertisements = 0;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'advertise') advertisements++;
        return null;
      });
      final network = _SwitchingDiscovery(['127.0.0.1']);
      final host = await _device('android', discovery: network);
      final client = await _device('tablet', bluetooth: _UnexpectedBluetooth());
      addTearDown(host.close);
      addTearDown(client.close);
      await client.lan.backUpAndJoin(
        backUp: noBackup,
        await host.lan.startHost('Android phone', phone: true),
        deviceName: 'Tablet',
      );
      final location =
          SyncLocation.decode((await host.device.store.state())!.location)
              as LanHostLocation;
      final before = await host.hosting.serve(location);
      final unused = await host.lan.pairingCode();
      expect(advertisements, 1);

      // The hotspot comes on: the same listener stays, on the same port.
      network.addresses = ['127.0.0.1', '::1'];
      final after = await host.hosting.serve(location);
      expect(identical(after.server, before.server), isTrue);
      expect(after.port, before.port);
      expect(after.server.addresses, ['127.0.0.1', '::1']);
      expect(advertisements, 2);
      // The code on screen listed the old addresses.
      expect((await host.lan.invitationStatus(unused)).expiresAt, isNull);
      await client.addItem('from-tablet', 'Still in sync');
      await client.device.sync();
      await host.device.sync();
      expect((await host.items.getById('from-tablet'))?.title, 'Still in sync');
      await host.hosting.serve(location);
      expect(advertisements, 2); // Nothing moved.

      network.addresses = [];
      await expectLater(
        host.hosting.serve(location),
        throwsA(isA<LanNoWifi>()),
      );
      await expectLater(client.device.sync(), throwsA(isA<Exception>()));
    }, _RealHttpOverrides());
  });

  for (final hostName in ['ios', 'android']) {
    test('two phone peers converge after offline edits ($hostName host)', () {
      return HttpOverrides.runWithHttpOverrides(() async {
        final clientName = hostName == 'ios' ? 'android' : 'ios';
        messenger.setMockMethodCallHandler(
          channel,
          (call) async => call.method == 'localAddress' ? '127.0.0.1' : null,
        );
        final host = await _device(hostName);
        addTearDown(host.close);
        final client = await _device(
          clientName,
          bluetooth: _UnexpectedBluetooth(),
        );
        addTearDown(client.close);
        await host.addItem('original', 'Before pairing');
        await client.lan.backUpAndJoin(
          backUp: noBackup,
          await host.lan.startHost(hostName, phone: true),
          deviceName: clientName,
        );
        expect(
          (await client.items.getById('original'))?.title,
          'Before pairing',
        );
        final location =
            SyncLocation.decode((await host.device.store.state())!.location)
                as LanHostLocation;
        await host.hosting.setForeground(false);
        await host.addItem('host-item', 'Host offline');
        await client.addItem('client-item', 'Client offline');
        await expectLater(
          client.device.sync(),
          throwsA(isA<LanHostUnavailable>()),
        );
        await host.hosting.setForeground(true);
        await host.hosting.prepare(location);
        await client.lan.reconnect(await host.lan.pairingCode());
        for (var pass = 0; pass < 3; pass++) {
          await host.device.sync();
          await client.device.sync();
        }
        expect(
          (await host.items.getById('client-item'))?.title,
          'Client offline',
        );
        expect(
          (await client.items.getById('host-item'))?.title,
          'Host offline',
        );
        expect(
          await host.device.syncedContent(),
          await client.device.syncedContent(),
        );
        for (final peer in [host, client]) {
          expect(
            await peer.device.db.select(peer.device.db.items).get(),
            hasLength(3),
          );
        }
      }, _RealHttpOverrides());
    });
  }

  group('remembered addresses', () {
    const key = 'sync.lan.address.mac-host.peer';
    final fingerprint = 'a' * 64;
    final home = Uri.parse('https://192.168.1.2:43871');
    final office = Uri.parse('https://10.0.0.2:43871');
    late _CountingSecrets secrets;
    late LanSyncLocations locations;

    LanClientLocation at(Uri? endpoint) => LanClientLocation(
      hostId: 'mac-host',
      peerId: 'peer',
      fingerprint: fingerprint,
      endpoint: endpoint,
    );
    Future<List<String>> remember(Uri address) async {
      await locations.rememberScannedAddress(at(address));
      return secrets.values[key]!.split('\n');
    }

    setUp(() {
      messenger.setMockMethodCallHandler(channel, (_) async => null);
      secrets = _CountingSecrets();
      locations = LanSyncLocations(
        folders: MemorySyncLocations({}),
        secrets: secrets,
        preferredPort: 0,
      );
      addTearDown(locations.close);
    });

    test('keep home and the office, the last one used first', () async {
      secrets.values[key] = '$home'; // Saved by an earlier version.
      expect(await remember(office), ['$office', '$home']);
      expect(await remember(home), ['$home', '$office']);
      expect(secrets.writes, 2);
      expect(await remember(home), ['$home', '$office']);
      expect(secrets.writes, 2);
    });

    test('stop at four and skip what is not a local address', () async {
      final others = [
        for (var i = 1; i <= 4; i++) 'https://192.168.7.$i:43871',
      ];
      secrets.values[key] = ['https://8.8.8.8:1', '::', ...others].join('\n');
      expect(await remember(home), ['$home', ...others.take(3)]);
    });

    test('are forgotten on leaving', () async {
      await remember(home);
      await remember(office);
      await locations.release(at(office));
      expect(secrets.values, isEmpty);
    });

    test('are all tried, also an older one', () {
      return HttpOverrides.runWithHttpOverrides(() async {
        final mac = await _device('mac');
        final phone = await _device('android', secrets: secrets);
        addTearDown(mac.close);
        addTearDown(phone.close);
        messenger.setMockMethodCallHandler(
          channel,
          (call) async => call.method == 'localAddress' ? '127.0.0.1' : null,
        );
        await phone.lan.backUpAndJoin(
          backUp: noBackup,
          await mac.lan.startHost('My Mac'),
          deviceName: 'My Android',
        );
        final paired =
            SyncLocation.decode((await phone.device.store.state())!.location)
                as LanClientLocation;
        final name = 'sync.lan.address.${paired.hostId}.${paired.peerId}';
        expect(secrets.values[name], '${paired.endpoint}');

        final silent = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(silent.close);
        silent.listen((socket) => addTearDown(socket.destroy));
        final dead = paired.endpoint!.replace(port: silent.port);
        secrets.values[name] = '$dead\n${paired.endpoint}';
        final watch = Stopwatch()..start();
        final restored = LanSyncLocations(
          folders: MemorySyncLocations({}),
          secrets: secrets,
        );
        final storage = restored.open(
          LanClientLocation(
            hostId: paired.hostId,
            peerId: paired.peerId,
            fingerprint: paired.fingerprint,
            endpoint: null,
          ),
        );
        expect(await storage.read('space.json'), isNotNull);
        expect(watch.elapsed, lessThan(const Duration(seconds: 3)));
      }, _RealHttpOverrides());
    });
  });

  test('a Linux host pairs like a Mac, and is never tried over Bluetooth', () {
    return HttpOverrides.runWithHttpOverrides(() async {
      final bluetooth = _LoopbackBluetooth();
      final linux = await _device('linux');
      final phone = await _device('android', bluetooth: bluetooth);
      addTearDown(linux.close);
      addTearDown(phone.close);
      messenger.setMockMethodCallHandler(
        channel,
        (call) async => call.method == 'localAddress' ? '127.0.0.1' : null,
      );
      final code = await linux.lan.startHost('Ubuntu laptop', linux: true);
      final hostId = LanPairingCode.parse(code).hostId;
      expect(hostId, 'linux-linux-host');
      await phone.lan.backUpAndJoin(
        backUp: noBackup,
        code,
        deviceName: 'My Android',
      );
      expect((await linux.lan.peers()).single.name, 'My Android');

      await linux.locations.close();
      final location =
          SyncLocation.decode((await phone.device.store.state())!.location)
              as LanClientLocation;
      expect(location.hostName, 'Ubuntu laptop');
      await expectLater(
        phone.locations.open(location).read('space.json'),
        throwsA(isA<LanHostUnavailable>()),
      );
      expect(bluetooth.connections, 0);
    }, _RealHttpOverrides());
  });

  group('a phone whose Android keeps it off the local network', () {
    late _PhoneNetwork network;
    late _LanDevice mac;
    late _LanDevice phone;

    Future<void> run(
      Future<void> Function() body, {
      LanBluetooth bluetooth = const LanBluetooth(),
    }) => HttpOverrides.runWithHttpOverrides(() async {
      network = _PhoneNetwork();
      messenger.setMockMethodCallHandler(channel, network.handle);
      mac = await _device('mac', bluetooth: bluetooth);
      phone = await _device('android', bluetooth: bluetooth);
      addTearDown(mac.close);
      addTearDown(phone.close);
      await body();
    }, _RealHttpOverrides());

    Future<String> host({bool bluetooth = false}) =>
        mac.lan.startHost('My Mac', bluetooth: bluetooth);

    Matcher denied({required bool blocked}) => throwsA(
      isA<LanPermissionDenied>().having((e) => e.blocked, 'blocked', blocked),
    );

    test('pairs with the same code once the person allows access', () async {
      await run(() async {
        final code = await host();
        network.access = 'denied';
        await expectLater(
          phone.lan.backUpAndJoin(
            backUp: noBackup,
            code,
            deviceName: 'My Android',
          ),
          denied(blocked: false),
        );
        network.answer = 'blocked';
        await expectLater(
          phone.lan.backUpAndJoin(
            backUp: noBackup,
            code,
            deviceName: 'My Android',
          ),
          denied(blocked: true),
        );
        expect(network.prompts, 2);
        expect(await phone.device.store.state(), isNull);
        network.access = 'granted'; // In system settings.
        await phone.lan.backUpAndJoin(
          backUp: noBackup,
          code,
          deviceName: 'My Android',
        );
        expect(network.prompts, 2);
        expect(await phone.device.store.state(), isNotNull);
      });
    });

    test('never prompts for a sync that runs by itself', () async {
      await run(() async {
        await phone.lan.backUpAndJoin(
          backUp: noBackup,
          await host(),
          deviceName: 'My Android',
        );
        for (final (access, blocked) in [
          ('denied', false),
          ('blocked', true),
        ]) {
          network.access = access;
          await expectLater(phone.device.sync(), denied(blocked: blocked));
        }
        network
          ..access = 'granted'
          ..connected = false;
        await expectLater(phone.device.sync(), throwsA(isA<LanNoWifi>()));
        expect(network.prompts, 0);

        network
          ..connected = true
          ..access = 'denied'
          ..answer = 'granted';
        expect(await phone.lan.requestLocalNetwork(), LanAccess.granted);
        expect(network.prompts, 1);
        expect(await phone.device.sync(), isNotNull);
      });
    });

    test('syncs over Bluetooth without access or Wi-Fi', () async {
      await run(bluetooth: _LoopbackBluetooth(), () async {
        await phone.lan.backUpAndJoin(
          backUp: noBackup,
          await host(bluetooth: true),
          deviceName: 'My Android',
        );
        network.access = 'blocked';
        expect(await phone.device.sync(), isNotNull);
        network
          ..access = 'granted'
          ..connected = false;
        expect(await phone.device.sync(), isNotNull);

        await mac.lan.setBluetoothHosting(false);
        await expectLater(phone.device.sync(), throwsA(isA<LanNoWifi>()));
        network
          ..access = 'denied'
          ..connected = true;
        await expectLater(phone.device.sync(), denied(blocked: false));
      });
    });

    test('reconnecting reports what went wrong', () async {
      await run(() async {
        await phone.lan.backUpAndJoin(
          backUp: noBackup,
          await host(),
          deviceName: 'My Android',
        );
        final own = await mac.lan.pairingCode();
        final code = LanPairingCode.parse(own);
        await expectLater(
          phone.lan.reconnect(
            LanPairingCode(
              endpoint: code.endpoint,
              fingerprint: 'c' * 64,
              hostId: 'other-mac',
              token: code.token,
            ).encode(),
          ),
          throwsA(isA<LanWrongCode>()),
        );
        network.access = 'denied';
        await expectLater(phone.lan.reconnect(own), denied(blocked: false));
        expect(network.prompts, 1);
        network
          ..access = 'granted'
          ..connected = false;
        await expectLater(phone.lan.reconnect(own), throwsA(isA<LanNoWifi>()));

        network.connected = true;
        await mac.lan.removePeer((await mac.lan.peers()).single.id);
        await expectLater(
          phone.lan.reconnect(own),
          throwsA(isA<LanAccessRevoked>()),
        );
        await mac.locations.close();
        await expectLater(
          phone.lan.reconnect(own),
          throwsA(isA<LanHostUnavailable>()),
        );
      });
    });

    test('hosts only with access and Wi-Fi', () async {
      await run(() async {
        network.access = 'denied';
        await expectLater(
          phone.lan.startHost('My Android', phone: true),
          denied(blocked: false),
        );
        expect(await phone.device.store.state(), isNull);
        network.answer = 'granted';
        await phone.lan.startHost('My Android', phone: true);
        expect(network.prompts, 2);

        final location =
            SyncLocation.decode((await phone.device.store.state())!.location)
                as LanHostLocation;
        network.access = 'blocked';
        await expectLater(
          phone.hosting.prepare(location),
          denied(blocked: true),
        );
        network
          ..access = 'granted'
          ..connected = false;
        await expectLater(
          phone.hosting.prepare(location),
          throwsA(isA<LanNoWifi>()),
        );
        expect(await phone.locations.hasWifi(location), isFalse);
        network.connected = true;
        expect(await phone.locations.hasWifi(location), isTrue);
        await phone.hosting.prepare(location);
        expect(network.prompts, 2);
      });
    });
  });

  test('hosting retries publication and cleans up despite a Bonjour error', () {
    return HttpOverrides.runWithHttpOverrides(() async {
      var publications = 0;
      messenger.setMockMethodCallHandler(channel, (call) async {
        switch (call.method) {
          case 'localAddress':
            return '127.0.0.1';
          case 'advertise':
            if (++publications == 1) {
              throw PlatformException(code: 'lan_discovery_timeout');
            }
          case 'stop':
            throw PlatformException(code: 'lan_discovery_failed');
        }
        return null;
      });
      final secrets = MemorySecretStore();
      final mac = await _device('mac', secrets: secrets);
      addTearDown(mac.close);

      await mac.lan.startHost('My Mac');
      expect(publications, 2);
      await mac.lan.pairingCode();
      expect(publications, 2);

      final state = (await mac.device.store.state())!;
      final host = SyncLocation.decode(state.location) as LanHostLocation;
      final storageDirectory = Directory(
        '${mac.folder.path}/lan-sync/${host.hostId}',
      );
      expect(secrets.values, isNotEmpty);
      expect(await storageDirectory.exists(), isTrue);
      await mac.locations.release(host);
      expect(secrets.values, isEmpty);
      expect(await storageDirectory.exists(), isFalse);
    }, _RealHttpOverrides());
  });
}

extension on LanSync {
  /// What the join dialog does: the backup first, then pairing.
  Future<void> backUpAndJoin(
    String qr, {
    required String deviceName,
    required Future<void> Function() backUp,
    void Function()? onPaired,
  }) async => join(
    qr,
    deviceName: deviceName,
    backedUp: await backUpBeforeJoin(backUp),
    onPaired: onPaired,
  );
}

/// This phone's side of the platform channel: what Android answers about the
/// local network, and whether it was made to ask.
final class _PhoneNetwork {
  String access = 'granted';
  bool connected = true;

  /// What the person answers a prompt with.
  String answer = 'denied';
  int prompts = 0;

  Future<Object?> handle(MethodCall call) async {
    switch (call.method) {
      case 'localAddress':
        return connected ? '127.0.0.1' : null;
      case 'hasLocalNetwork':
        return connected;
      case 'localNetworkAccess':
        return access;
      case 'requestLocalNetwork':
        if (access == 'denied') {
          prompts++;
          access = answer;
        }
        return access;
    }
    return null;
  }
}

final class _RealHttpOverrides extends HttpOverrides {}

/// A phone whose networks come and go; the rest goes to the channel.
final class _SwitchingDiscovery extends LanDiscovery {
  _SwitchingDiscovery(this.addresses);

  List<String> addresses;

  @override
  Future<List<String>> localAddresses() async => addresses;
}

final class _UnexpectedBluetooth extends LanBluetooth {
  @override
  Future<Uri> connect(String hostId) async {
    throw StateError('Wi-Fi-only host must not fall back to Bluetooth');
  }
}

final class _CountingSecrets extends MemorySecretStore {
  int writes = 0;

  @override
  Future<void> write(String name, String value) {
    writes++;
    return super.write(name, value);
  }
}

final class _UnwritableSecrets extends MemorySecretStore {
  @override
  Future<void> write(String name, String value) async {
    throw PlatformException(code: 'keystore_write_failed');
  }
}

final class _SwitchableSecrets extends MemorySecretStore {
  bool failWrites = false;
  bool failAll = false;

  void _check(bool fail) {
    if (fail) throw PlatformException(code: 'keystore_failed');
  }

  @override
  Future<String?> read(String name) async {
    _check(failAll);
    return super.read(name);
  }

  @override
  Future<void> write(String name, String value) async {
    _check(failAll || failWrites);
    return super.write(name, value);
  }

  @override
  Future<void> delete(String name) async {
    _check(failAll);
    return super.delete(name);
  }
}

/// Replaces the OS byte relay with loopback. The real HTTPS pin, HTTP
/// protocol, database, and encrypted sync engine still run in this test.
final class _LoopbackBluetooth extends LanBluetooth {
  final ports = <String, int>{};
  var connections = 0;
  var permissionDenied = false;

  @override
  Future<bool> host(String hostId, int port) async {
    ports[hostId] = port;
    return true;
  }

  @override
  Future<void> stopHost() async => ports.clear();

  @override
  Future<Uri> connect(String hostId) async {
    if (permissionDenied) throw const LanBluetoothPermission();
    connections++;
    final port = ports[hostId];
    if (port == null) throw const LanHostUnavailable();
    return Uri(scheme: 'https', host: '127.0.0.1', port: port);
  }
}

Future<_LanDevice> _device(
  String name, {
  SecretStore? secrets,
  Future<void> Function()? refresh,
  LanBluetooth bluetooth = const LanBluetooth(),
  LanDiscovery discovery = const LanDiscovery(),
}) async {
  final folder = await Directory.systemTemp.createTemp('trayzero_lan_$name');
  final storage = MemorySyncStorage();
  final locations = LanSyncLocations(
    folders: MemorySyncLocations({'shared': storage}),
    secrets: secrets ?? MemorySecretStore(),
    bluetooth: bluetooth,
    discovery: discovery,
    appDirectory: () async => folder,
    // A Trayzero hosting sync on this machine holds the default port.
    preferredPort: 0,
  );
  final device = SimDevice(name, storage, syncLocations: locations);
  final ids = FixedIdGenerator(['$name-host', '$name-space', name]);
  final hosting = LanSyncHosting(device.store, device.keyring, locations);
  final lan = LanSync(
    store: device.store,
    ids: ids,
    locations: locations,
    hosting: hosting,
    keyring: device.keyring,
    create: CreateSyncSpace(
      store: device.store,
      keyring: device.keyring,
      locations: locations,
      ids: ids,
    ),
    joinSpace: device.joinSyncSpace,
    refresh: refresh ?? () async => device.sync(),
  );
  return _LanDevice(folder, locations, device, hosting, lan);
}

final class _LanDevice {
  const _LanDevice(
    this.folder,
    this.locations,
    this.device,
    this.hosting,
    this.lan,
  );

  final Directory folder;
  final LanSyncLocations locations;
  final SimDevice device;
  final LanSyncHosting hosting;
  final LanSync lan;

  ItemRepository get items => ItemRepository(device.db, device.clock);
  AttachmentRepository get _attachments =>
      AttachmentRepository(device.db, device.clock, FixedIdGenerator([]));

  Future<void> leave() => LeaveSyncSpace(
    store: device.store,
    keyring: device.keyring,
    locations: locations,
    backups: MemoryFolderBackupPreferences(),
  )();

  Future<void> addItem(String id, String title) => items.upsert(
    Item(
      id: id,
      title: title,
      status: ItemStatus.nextAction,
      createdAt: device.clock.now(),
      updatedAt: device.clock.now(),
    ),
  );

  Future<void> addAttachment(String itemId, List<int> bytes) async {
    final file = File('${device.dataDir.path}/attachments/$itemId.bin');
    await file.parent.create();
    await file.writeAsBytes(bytes);
    await _attachments.upsertAll([
      Attachment(
        id: '$itemId-attachment',
        itemId: itemId,
        kind: AttachmentKind.file,
        path: 'attachments/$itemId.bin',
        createdAt: device.clock.now(),
      ),
    ]);
  }

  Future<List<int>?> attachmentBytes(String itemId) async {
    final attachment = (await _attachments.getForItem(itemId)).single;
    return device.attachmentFiles.read(attachment.path);
  }

  Future<void> close() async {
    final state = await device.store.state();
    if (state != null) {
      await locations.release(SyncLocation.decode(state.location));
    }
    hosting.dispose();
    await device.close();
    await folder.delete(recursive: true);
  }
}
