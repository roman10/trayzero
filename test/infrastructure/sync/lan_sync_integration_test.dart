import 'dart:async';
import 'dart:io';

import 'package:cleartray/application/sync/create_sync_space.dart';
import 'package:cleartray/application/sync/lan_sync.dart';
import 'package:cleartray/application/sync/lan_sync_host.dart';
import 'package:cleartray/application/sync/sync_controller.dart';
import 'package:cleartray/application/sync/sync_providers.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/core/secret_store.dart';
import 'package:cleartray/core/sync_location.dart';
import 'package:cleartray/core/sync_storage.dart';
import 'package:cleartray/data/repositories/attachment_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/sync/lan_pairing_code.dart';
import 'package:cleartray/features/sync/lan_sync_widgets.dart';
import 'package:cleartray/features/sync/sync_screen.dart';
import 'package:cleartray/features/sync/sync_setup.dart';
import 'package:cleartray/infrastructure/sync/lan_bluetooth.dart';
import 'package:cleartray/infrastructure/sync/lan_sync_locations.dart';
import 'package:cleartray/infrastructure/sync/lan_tls_identity.dart';
import 'package:flutter/material.dart' show FilledButton;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/harness.dart' show TestEnv, pumpApp;
import '../../support/sync_sim.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = MethodChannel('app.cleartray/lan_discovery');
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

      await phone.lan.join(code, deviceName: 'My Android');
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
      await phone.device.sync();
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
      await tablet.lan.join(tabletCode, deviceName: 'My tablet');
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
      await mac.lan.join(code, deviceName: 'Mac');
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
      await phone.lan.join(code, deviceName: 'My Android');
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
        await phone.lan.join(code, deviceName: 'My Android');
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
        phone.lan.join(code, deviceName: 'My Android'),
        throwsA(isA<PlatformException>()),
      );
      expect(await phone.device.store.state(), isNull);
      expect(await mac.lan.peers(), isEmpty);
    }, _RealHttpOverrides());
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
              expect(call.arguments['hostId'], startsWith(phoneLanHostPrefix));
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
        await first.lan.join(initial, deviceName: 'Android phone');
        await second.lan.join(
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

final class _RealHttpOverrides extends HttpOverrides {}

final class _UnexpectedBluetooth extends LanBluetooth {
  @override
  Future<Uri> connect(String hostId) async {
    throw StateError('Wi-Fi-only host must not fall back to Bluetooth');
  }
}

final class _UnwritableSecrets extends MemorySecretStore {
  @override
  Future<void> write(String name, String value) async {
    throw PlatformException(code: 'keystore_write_failed');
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
}) async {
  final folder = await Directory.systemTemp.createTemp('trayzero_lan_$name');
  final storage = MemorySyncStorage();
  final locations = LanSyncLocations(
    folders: MemorySyncLocations({'shared': storage}),
    secrets: secrets ?? MemorySecretStore(),
    bluetooth: bluetooth,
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
