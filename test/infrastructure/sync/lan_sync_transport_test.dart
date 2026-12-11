import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cleartray/core/secret_store.dart';
import 'package:cleartray/core/sync_storage.dart';
import 'package:cleartray/domain/sync/lan_pairing_code.dart';
import 'package:cleartray/domain/sync/sync_key.dart';
import 'package:cleartray/domain/sync/sync_traffic.dart';
import 'package:cleartray/infrastructure/sync/lan_routes.dart';
import 'package:cleartray/infrastructure/sync/lan_sync_protocol.dart'
    show LanProtocolError;
import 'package:cleartray/infrastructure/sync/lan_sync_transport.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final ip = InternetAddress.loopbackIPv4;
  final key = SyncKey.generate(Random(1));
  late LanSyncHost host;
  late MemorySyncStorage local;
  late MemorySecretStore secrets;
  late List<String> written;
  late DateTime now;

  LanSyncHost newHost() => LanSyncHost(
    storage: local,
    secrets: secrets,
    hostId: 'mac-test',
    syncKey: () async => key,
    now: () => now,
    onRemoteWrite: written.add,
  );

  Future<LanPairingCode> invite() async {
    final port = await host.start(address: ip);
    return host.invite(Uri(scheme: 'https', host: ip.address, port: port));
  }

  LanSyncStorage connect(LanPairingCode invitation, String credential) =>
      LanSyncStorage(
        route: <T>(send) => send(invitation.endpoint!, null),
        fingerprint: invitation.fingerprint,
        credential: () async => credential,
      );

  setUp(() {
    local = MemorySyncStorage();
    secrets = MemorySecretStore();
    written = [];
    now = DateTime.utc(2026);
    host = newHost();
  });

  tearDown(() async {
    await host.close();
  });

  test('round trips a pairing QR and rejects nonlocal endpoints', () async {
    final invitation = await invite();
    final decoded = LanPairingCode.parse(invitation.encode());
    expect(decoded.endpoint, invitation.endpoint);
    expect(decoded.fingerprint, invitation.fingerprint);
    expect(decoded.hostId, invitation.hostId);
    expect(decoded.token, invitation.token);

    for (final host in [
      '8.8.8.8',
      'cloud.example.org',
      '172.32.0.1',
      '127.1',
    ]) {
      expect(
        () => LanPairingCode(
          endpoint: Uri(scheme: 'https', host: host, port: 1234),
          fingerprint: invitation.fingerprint,
          hostId: invitation.hostId,
          token: invitation.token,
        ),
        throwsFormatException,
      );
    }
    expect(
      () => LanPairingCode.parse('${invitation.encode()}&host=another'),
      throwsFormatException,
    );
    expect(isLanSyncEndpoint(Uri.parse('https://169.254.8.1:8787')), isTrue);
  });

  test('pairs over pinned TLS and implements sync storage', () async {
    await local.write('space.json', Uint8List.fromList([1, 2, 3]));
    final invitation = await invite();
    final paired = await LanSyncClient.pair(invitation, deviceName: 'Phone');
    expect(paired.syncKey, key);
    expect((await host.peers()).single.id, paired.peerId);
    expect((await host.peers()).single.name, 'Phone');
    expect(
      secrets.values.values.every(
        (value) => !value.contains(paired.credential),
      ),
      isTrue,
    );

    final storage = connect(invitation, paired.credential);
    expect(await storage.read('space.json'), [1, 2, 3]);
    expect(await storage.read('blobs/missing'), isNull);
    expect(await storage.list('blobs'), isEmpty);
    await storage.write('blobs/test', Uint8List.fromList([4, 5]));
    expect(await local.read('blobs/test'), [4, 5]);
    expect(await storage.list('blobs'), ['test']);
    expect(written, ['blobs/test']);
    await storage.delete('blobs/test');
    await storage.delete('blobs/test');
    expect(await local.read('blobs/test'), isNull);
  });

  test(
    'host and client count the first sync traffic of the paired device',
    () async {
      await local.write(
        'devices/mac/log-0000000001.tzlog',
        Uint8List.fromList([1]),
      );
      final invitation = await invite();
      expect((await host.invitationStatus(invitation.token)).traffic, isNull);
      final paired = await LanSyncClient.pair(invitation, deviceName: 'Phone');
      final meter = SyncTrafficMeter(now: () => now);
      final storage = LanSyncStorage(
        route: <T>(send) => send(invitation.endpoint!, null),
        fingerprint: invitation.fingerprint,
        credential: () async => paired.credential,
        traffic: meter,
      );

      now = now.add(const Duration(seconds: 5));
      await storage.list('devices');
      expect(await storage.read('devices/mac/log-0000000001.tzlog'), [1]);
      expect(await storage.read('blobs/missing'), isNull);
      await storage.write('blobs/abc', Uint8List.fromList([2]));
      await storage.write(
        'devices/phone/log-0000000001.tzlog',
        Uint8List.fromList([3]),
      );
      await storage.write(
        'devices/phone/device.tzdev',
        Uint8List.fromList([4]),
      );

      final served = (await host.invitationStatus(invitation.token)).traffic!;
      expect((served.sent, served.received, served.files), (1, 1, 1));
      expect(served.lastAt, now);
      // Bluetooth reaches the host through a loopback proxy, like this test.
      expect(served.bluetooth, isTrue);
      final client = meter.value;
      expect((client.sent, client.received, client.files), (1, 1, 1));
      expect(client.lastAt, now);
    },
  );

  test('a mismatched pin sends no pairing credentials', () async {
    final invitation = await invite();
    final wrong = LanPairingCode(
      endpoint: invitation.endpoint,
      fingerprint: '0' * 64,
      hostId: invitation.hostId,
      token: invitation.token,
    );
    await expectLater(
      LanSyncClient.pair(wrong, deviceName: 'Phone'),
      throwsA(isA<LanIdentityMismatch>()),
    );
    expect(await host.peers(), isEmpty);
    await LanSyncClient.pair(invitation, deviceName: 'Phone');
    expect(await host.peers(), hasLength(1));
  });

  test('only one caller can redeem an invitation', () async {
    final invitation = await invite();
    Future<Object> attempt(String name) async {
      try {
        return await LanSyncClient.pair(invitation, deviceName: name);
      } on LanPairingExpired catch (error) {
        return error;
      }
    }

    final results = await Future.wait([attempt('Phone'), attempt('Other')]);
    expect(results.whereType<LanPairingResult>(), hasLength(1));
    expect(results.whereType<LanPairingExpired>(), hasLength(1));
    expect(await host.peers(), hasLength(1));
  });

  test('expired and superseded invitations fail', () async {
    final old = await invite();
    final next = await invite();
    await expectLater(
      LanSyncClient.pair(old, deviceName: 'Phone'),
      throwsA(isA<LanPairingExpired>()),
    );
    now = now.add(LanSyncHost.invitationLifetime);
    await expectLater(
      LanSyncClient.pair(next, deviceName: 'Phone'),
      throwsA(isA<LanPairingExpired>()),
    );
    expect(await host.peers(), isEmpty);
  });

  test(
    'canceling a matching invitation leaves paired peers authorized',
    () async {
      final old = await invite();
      final active = await invite();
      await host.cancelInvitation(old.token);
      expect((await host.invitationStatus(active.token)).expiresAt, isNotNull);
      await host.cancelInvitation(active.token);
      await expectLater(
        LanSyncClient.pair(active, deviceName: 'Phone'),
        throwsA(isA<LanPairingExpired>()),
      );

      final accepted = await invite();
      final paired = await LanSyncClient.pair(accepted, deviceName: 'Phone');
      await host.cancelInvitation(accepted.token);
      expect(await connect(accepted, paired.credential).list('blobs'), isEmpty);
      expect((await host.peers()).single.id, paired.peerId);
    },
  );

  test('pins and paired credentials survive restart and revocation', () async {
    final invitation = await invite();
    final paired = await LanSyncClient.pair(invitation, deviceName: 'Phone');
    final port = invitation.endpoint!.port;
    await host.close();
    host = newHost();
    await host.start(address: ip, port: port);

    final storage = connect(invitation, paired.credential);
    expect(await storage.list('blobs'), isEmpty);
    expect((await host.peers()).single.id, paired.peerId);
    await host.revoke(paired.peerId);
    await expectLater(storage.list('blobs'), throwsA(isA<LanAccessRevoked>()));
    expect(await host.peers(), isEmpty);
    await host.forget();
    expect(secrets.values, isEmpty);
  });

  test(
    'a joined peer can revoke itself without touching other peers',
    () async {
      final invitation = await invite();
      final phone = await LanSyncClient.pair(invitation, deviceName: 'Phone');
      final other = await LanSyncClient.pair(
        await invite(),
        deviceName: 'Other',
      );
      await LanSyncClient.revokeSelf(
        endpoint: invitation.endpoint!,
        fingerprint: invitation.fingerprint,
        credential: phone.credential,
      );
      expect((await host.peers()).single.id, other.peerId);
      await expectLater(
        connect(invitation, phone.credential).list('blobs'),
        throwsA(isA<LanAccessRevoked>()),
      );
    },
  );
  test(
    'invalidates an offline endpoint and reconnects at a new port',
    () async {
      final invitation = await invite();
      final paired = await LanSyncClient.pair(invitation, deviceName: 'Phone');
      final endpoint = invitation.endpoint!;
      Uri? discovered;
      final routes = LanRoutes(
        wifi: () async => endpoint,
        rediscover: () async => discovered,
        bluetooth: () async => throw const LanHostUnavailable(),
        fingerprint: invitation.fingerprint,
      );
      addTearDown(routes.close);
      final remote = LanSyncStorage(
        route: routes.request,
        fingerprint: invitation.fingerprint,
        credential: () async => paired.credential,
      );

      expect(await remote.list('blobs'), isEmpty);
      // Start on a different port using the same identity before the old host
      // closes, so the OS cannot assign the original port again.
      final replacement = newHost();
      addTearDown(replacement.close);
      final newPort = await replacement.start(address: ip);
      await host.close();
      await expectLater(
        remote.list('blobs'),
        throwsA(isA<LanHostUnavailable>()),
      );
      discovered = endpoint.replace(port: newPort);
      expect(await remote.list('blobs'), isEmpty);
    },
  );

  test('credentials are required and the space header is read-only', () async {
    await local.write('space.json', Uint8List.fromList([1]));
    final invitation = await invite();
    final paired = await LanSyncClient.pair(invitation, deviceName: 'Phone');
    final storage = connect(invitation, paired.credential);
    await expectLater(
      connect(invitation, 'fake').read('space.json'),
      throwsA(isA<LanAccessRevoked>()),
    );
    await expectLater(
      storage.delete('space.json'),
      throwsA(isA<LanProtocolError>()),
    );
    await expectLater(storage.read('../space.json'), throwsArgumentError);
    expect(await storage.read('space.json'), [1]);
  });
}
