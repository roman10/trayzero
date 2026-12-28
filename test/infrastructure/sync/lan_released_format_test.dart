import 'dart:convert';
import 'dart:io';

import 'package:cleartray/core/secret_store.dart';
import 'package:cleartray/core/sync_location.dart';
import 'package:cleartray/core/sync_storage.dart';
import 'package:cleartray/domain/sync/lan_pairing_code.dart';
import 'package:cleartray/domain/sync/sync_key.dart';
import 'package:cleartray/infrastructure/sync/lan_bluetooth.dart';
import 'package:cleartray/infrastructure/sync/lan_discovery.dart';
import 'package:cleartray/infrastructure/sync/lan_sync_locations.dart';
import 'package:cleartray/infrastructure/sync/lan_sync_transport.dart';
import 'package:paired_store/transport.dart' hide LanDiscovery;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/lan_released.dart';
import '../../support/sync_sim.dart';

/// Devices in use saved these names and formats, and show these codes.
/// Changing one makes people pair again or strands their data. The literals
/// are deliberate: do not replace them with the code's own constants.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final mockHttp = HttpOverrides.current;
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = MethodChannel('paired_store');
  final ip = InternetAddress.loopbackIPv4;
  final released = ReleasedLan.load();
  final key = SyncKey.parse(released.syncKey);

  setUp(() {
    HttpOverrides.global = _RealHttpOverrides();
    messenger.setMockMethodCallHandler(channel, (_) async => null);
  });
  tearDown(() {
    HttpOverrides.global = mockHttp;
    messenger.setMockMethodCallHandler(channel, null);
  });

  LanSyncHost newHost(SecretStore secrets, [MemorySyncStorage? files]) {
    final host = LanSyncHost(
      storage: files ?? MemorySyncStorage(),
      secrets: secrets,
      hostId: released.hostId,
      syncKey: () async => key,
      now: () => DateTime.utc(2027, 1, 2, 3, 4, 5),
    );
    addTearDown(host.close);
    return host;
  }

  Future<LanSyncLocations> newLocations(
    SecretStore secrets, [
    Directory? folder,
  ]) async {
    final directory =
        folder ?? await Directory.systemTemp.createTemp('lan_released');
    addTearDown(() => directory.delete(recursive: true));
    final locations = LanSyncLocations(
      folders: MemorySyncLocations({}),
      secrets: secrets,
      appDirectory: () async => directory,
      preferredPort: 0,
    );
    addTearDown(locations.close);
    return locations;
  }

  Uri at(int port) => Uri(scheme: 'https', host: ip.address, port: port);

  LanSyncStorage connect(int port, String credential) {
    final storage = LanSyncStorage(
      fingerprint: released.fingerprint,
      credential: () async => credential,
      route: <T>(send) => send(at(port), null),
    );
    addTearDown(storage.close);
    return storage;
  }

  group('codes', () {
    test('a released pairing code reads and writes the same', () {
      final code = LanPairingCode.parse(released.code);
      expect(code.endpoint, Uri.parse('https://127.0.0.1:62129'));
      expect(code.fingerprint, released.fingerprint);
      expect(code.hostId, 'released-mac');
      expect(code.token, '36sORb3AldhPRk_t0XK1cX4PkYQiSNknV3orGjdhEAU');
      expect(code.encode(), released.code);
    });

    test('a released link for camera apps reads and writes the same', () {
      expect(
        LanPairingCode.appLink(released.code).toString(),
        released.appLink,
      );
      expect(LanPairingCode.fromQr(released.appLink).encode(), released.code);
    });

    test('a released code without an address reads and writes the same', () {
      final code = LanPairingCode.parse(released.bluetoothOnlyCode);
      expect(code.endpoint, isNull);
      expect(code.endpoints, isEmpty);
      expect(code.encode(), released.bluetoothOnlyCode);
    });

    test('a code for two networks keeps its form', () {
      const text =
          'trayzero-lan://pair/v1?endpoint=https%3A%2F%2F192.168.1.20%3A43871'
          '&alt=10.120.4.1%2C172.20.10.1'
          '&pin=abababababababababababababababababababababababababababababababab'
          '&host=phone-0f2c&token=TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT';
      expect(LanPairingCode.parse(text).encode(), text);
      expect(LanPairingCode.parse(text).endpoints.map((it) => it.host), [
        '192.168.1.20',
        '10.120.4.1',
        '172.20.10.1',
      ]);
    });

    test('phone hosts are told apart by the start of their ID', () {
      expect(isPhoneLanHost('phone-0f2c'), isTrue);
      expect(isPhoneLanHost(released.hostId), isFalse);
    });
  });

  test('saved locations read and write the same', () {
    final host = SyncLocation.decode(released.hostLocation) as LanHostLocation;
    expect(host.hostId, released.hostId);
    expect(host.encode(), released.hostLocation);

    final client =
        SyncLocation.decode(released.clientLocation) as LanClientLocation;
    expect(client.peerId, released.peerId);
    expect(client.fingerprint, released.fingerprint);
    expect(client.encode(), released.clientLocation);
  });

  test('the Bluetooth service of a host keeps its ID', () {
    expect(LanBluetooth.serviceId(released.hostId), released.bluetoothService);
  });

  test('a host listens on the same port where it can', () {
    expect(LanSyncLocations.defaultLanPort, 43871);
  });

  group('a host saved by a released version', () {
    test('keeps its certificate', () async {
      final secrets = released.secrets();
      final host = newHost(secrets);
      final port = await host.start(address: ip);
      expect((await host.invite(at(port))).fingerprint, released.fingerprint);
      expect(secrets.values, released.savedSecrets, reason: 'nothing resaved');
    });

    test('lists its devices, running or not', () async {
      final host = newHost(released.secrets());
      for (final running in [false, true]) {
        if (running) await host.start(address: ip);
        final peers = {for (final peer in await host.peers()) peer.id: peer};
        expect(peers.keys, {released.peerId, released.otherPeerId});
        expect(peers[released.peerId]!.name, 'Synced phone');
        expect(
          peers[released.peerId]!.lastCompletedAt,
          DateTime.utc(2026, 12, 15, 8, 30),
        );
        expect(peers[released.otherPeerId]!.name, 'New tablet');
        expect(peers[released.otherPeerId]!.lastCompletedAt, isNull);
      }
    });

    test('lets both devices in and saves in the same form', () async {
      final secrets = released.secrets();
      final host = newHost(secrets);
      final port = await host.start(address: ip);
      await connect(port, released.credential).list('');
      await connect(
        port,
        released.otherCredential,
      ).reportSyncCompletion('Renamed tablet');

      expect(secrets.values.keys, released.savedSecrets.keys);
      final name = 'sync.lan.peers.${released.hostId}';
      final before = jsonDecode(released.savedSecrets[name]!) as Map;
      final digest = (before[released.otherPeerId] as List)[1];
      expect(jsonDecode(secrets.values[name]!), {
        released.peerId: before[released.peerId],
        released.otherPeerId: [
          'Renamed tablet',
          digest,
          '2027-01-02T03:04:05.000Z',
        ],
      });
    });

    test('is wholly forgotten', () async {
      final secrets = released.secrets();
      await newHost(secrets).forget();
      expect(secrets.values, isEmpty);
    });
  });

  test(
    'a new host saves its certificate and key as released ones do',
    () async {
      final secrets = MemorySecretStore();
      final identity = await LanTlsIdentity.loadOrCreate(
        secrets,
        'identity',
        name: 'Trayzero Local Sync',
      );
      final saved = jsonDecode(secrets.values['identity']!) as List<Object?>;
      expect(saved, [identity.certificate, identity.privateKey]);
      expect(saved[0], startsWith('-----BEGIN CERTIFICATE-----'));
      expect(saved[1], startsWith('-----BEGIN EC PRIVATE KEY-----'));
      final old =
          jsonDecode(
                released.savedSecrets['sync.lan.identity.${released.hostId}']!,
              )
              as List<Object?>;
      expect(old, hasLength(2));
      expect(old[1], startsWith('-----BEGIN EC PRIVATE KEY-----'));
      final again = await LanTlsIdentity.loadOrCreate(
        secrets,
        'identity',
        name: 'Trayzero Local Sync',
      );
      expect(again.fingerprint, identity.fingerprint);
    },
  );

  test('a new certificate has the released name', () async {
    final secrets = MemorySecretStore();
    await newHost(secrets).start(address: InternetAddress.loopbackIPv4);
    final [pem as String, _] =
        jsonDecode(secrets.values['sync.lan.identity.${released.hostId}']!)
            as List<Object?>;
    final der = base64Decode(pem.replaceAll(RegExp(r'-----[^-]+-----|\s'), ''));
    expect(latin1.decode(der), contains('Trayzero Local Sync'));
  });

  group('names in the keystore and on disk', () {
    final client =
        SyncLocation.decode(released.clientLocation) as LanClientLocation;
    final credentialName = 'sync-lan-client/released-mac/${released.peerId}';
    final addressName = 'sync.lan.address.released-mac.${released.peerId}';
    final unrevokedName =
        'sync-lan-unrevoked/released-mac/${released.fingerprint}';

    test('a client uses its saved credential and address', () async {
      final files = MemorySyncStorage()
        ..files['space.json'] = Uint8List.fromList([7]);
      final host = newHost(released.secrets(), files);
      final port = await host.start(address: ip);
      final secrets = MemorySecretStore()
        ..values.addAll({
          credentialName: released.credential,
          addressName: at(port).toString(),
        });
      // The location's own address is long out of date.
      final storage = (await newLocations(secrets)).open(client);
      addTearDown((storage as LanSyncStorage).close);
      expect(await storage.read('space.json'), [7]);
    });

    test('a client saves under the same names', () async {
      final secrets = MemorySecretStore();
      final locations = await newLocations(secrets);
      await locations.rememberPeer(client, released.credential);
      await locations.rememberScannedAddress(client);
      expect(secrets.values, {
        credentialName: released.credential,
        addressName: 'https://127.0.0.1:62129',
      });
    });

    test(
      'a client that leaves an absent host keeps what replaces it',
      () async {
        final closed = await ServerSocket.bind(ip, 0);
        final port = closed.port;
        await closed.close();
        final secrets = MemorySecretStore()
          ..values.addAll({
            credentialName: released.credential,
            addressName: at(port).toString(),
          });
        await (await newLocations(secrets)).release(
          LanClientLocation(
            hostId: client.hostId,
            peerId: client.peerId,
            fingerprint: client.fingerprint,
            endpoint: at(port),
          ),
        );
        expect(secrets.values, {unrevokedName: released.credential});
      },
    );

    test('a host serves the folder and settings it had', () async {
      final folder = await Directory.systemTemp.createTemp('lan_released');
      final space = Directory('${folder.path}/lan-sync/released-mac');
      await space.create(recursive: true);
      await File('${space.path}/space.json').writeAsBytes([5, 6]);
      final secrets = released.secrets()
        ..values['sync.lan.bluetooth.released-mac'] = 'on';
      final locations = await newLocations(secrets, folder);
      const location = LanHostLocation(hostId: 'released-mac');
      expect(await locations.bluetoothHosting(location), isTrue);

      final served = await locations.serve(
        location,
        syncKey: () async => key,
        onRemoteWrite: (_) {},
      );
      final storage = connect(served.port, released.credential);
      expect(await storage.read('space.json'), [5, 6]);
      await storage.write('blobs/new', Uint8List.fromList([8]));
      expect(await File('${space.path}/blobs/new').readAsBytes(), [8]);

      await locations.release(location);
      expect(secrets.values, isEmpty);
      expect(await space.exists(), isFalse);
    });
  });

  group('discovery', () {
    test('asks the platform by these names', () async {
      final calls = <String>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add('${call.method} ${jsonEncode(call.arguments)}');
        return switch (call.method) {
          'resolve' => {'host': '192.168.1.8', 'port': 43871},
          'localNetworkAccess' => 'denied',
          'requestLocalNetwork' => 'blocked',
          'hasLocalNetwork' => true,
          'localAddresses' => <Object?>[],
          _ => null,
        };
      });
      const discovery = LanDiscovery();
      await discovery.advertise('released-mac', 43871);
      expect(await discovery.resolve('released-mac'), (
        host: '192.168.1.8',
        port: 43871,
      ));
      expect(await discovery.access(), LanAccess.denied);
      expect(await discovery.access(request: true), LanAccess.blocked);
      expect(await discovery.hasLocalNetwork(), isTrue);
      expect(await discovery.localAddresses(), isEmpty);
      await discovery.openWifiSettings();
      await discovery.openBluetoothSettings();
      await discovery.stop();
      expect(calls, [
        'advertise {"type":"_trayzero-sync._tcp","name":"Trayzero-released-mac",'
            '"port":43871}',
        'resolve {"type":"_trayzero-sync._tcp","name":"Trayzero-released-mac"}',
        'localNetworkAccess null',
        'requestLocalNetwork null',
        'hasLocalNetwork null',
        'localAddresses null',
        'openWifiSettings null',
        'openBluetoothSettings null',
        'stop null',
      ]);
    });

    // The names themselves are in the calls above.
    test('lists the released Bonjour service for Apple systems', () {
      const service = '_trayzero-sync._tcp';
      for (final path in ['ios/Runner/Info.plist', 'macos/Runner/Info.plist']) {
        expect(
          File(path).readAsStringSync(),
          contains('<string>$service</string>'),
          reason: '$path: Apple systems block services not listed',
        );
      }
    });
  });
}

final class _RealHttpOverrides extends HttpOverrides {}
