import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cleartray/core/secret_store.dart';
import 'package:cleartray/core/sync_storage.dart';
import 'package:cleartray/domain/sync/lan_pairing_code.dart';
import 'package:cleartray/domain/sync/sync_key.dart';
import 'package:cleartray/domain/sync/sync_traffic.dart';
import 'package:cleartray/infrastructure/sync/lan_probe.dart';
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

  HttpClient trustingClient() =>
      HttpClient()..badCertificateCallback = (_, _, _) => true;

  /// Pairs with a hand-written body, as another version might send it.
  Future<int> postPairing(
    LanPairingCode invitation,
    Map<String, Object?> extra,
  ) async {
    final client = trustingClient();
    try {
      final request = await client.postUrl(
        invitation.endpoint!.replace(path: '/v1/pair'),
      );
      request.headers.set('authorization', 'Bearer ${invitation.token}');
      request.write(
        jsonEncode({'host': invitation.hostId, 'name': 'Phone', ...extra}),
      );
      final response = await request.close();
      await response.drain<void>();
      return response.statusCode;
    } finally {
      client.close(force: true);
    }
  }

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

  test('pairing with an old credential replaces only its own peer', () async {
    final invitation = await invite();
    final old = await LanSyncClient.pair(invitation, deviceName: 'Phone');
    final other = await LanSyncClient.pair(await invite(), deviceName: 'Other');
    await connect(invitation, old.credential).reportSyncCompletion('Phone');

    final next = await invite();
    final paired = await LanSyncClient.pair(
      next,
      deviceName: 'Phone',
      replaces: old.credential,
    );
    final peers = await host.peers();
    expect(
      peers.map((peer) => peer.id),
      unorderedEquals([other.peerId, paired.peerId]),
    );
    expect(
      peers.singleWhere((peer) => peer.id == paired.peerId).lastCompletedAt,
      isNull,
    );
    await expectLater(
      connect(next, old.credential).list('blobs'),
      throwsA(isA<LanAccessRevoked>()),
    );
    expect((await host.invitationStatus(next.token)).traffic?.lastAt, isNull);
    expect(await connect(next, paired.credential).list('blobs'), isEmpty);
    expect(await connect(next, other.credential).list('blobs'), isEmpty);

    // The replacement is in the saved registry too.
    await host.close();
    host = newHost();
    expect(await host.peers(), hasLength(2));
  });

  test('a replaced credential cannot finish an upload', () async {
    final invitation = await invite();
    final old = await LanSyncClient.pair(invitation, deviceName: 'Phone');
    final client = trustingClient();
    addTearDown(() => client.close(force: true));
    final upload = await client.openUrl(
      'PUT',
      invitation.endpoint!.replace(
        path: '/v1/file',
        queryParameters: {'path': 'blobs/test'},
      ),
    );
    upload.headers.set('authorization', 'Bearer ${old.credential}');
    upload
      ..contentLength = 2
      ..add([1]);
    await upload.flush();
    await LanSyncClient.pair(
      await invite(),
      deviceName: 'Phone',
      replaces: old.credential,
    );
    upload.add([2]);
    expect((await upload.close()).statusCode, HttpStatus.unauthorized);
    expect(await local.read('blobs/test'), isNull);
  });

  test('pairing ignores a value that proves no existing peer', () async {
    final other = await LanSyncClient.pair(await invite(), deviceName: 'Other');
    final secret = other.credential.split('.').last;
    final wrongEnd = secret.endsWith('A') ? 'B' : 'A';
    final values = <Object?>[
      other.peerId,
      '${other.peerId}.',
      '${other.peerId}.${'A' * secret.length}',
      '${other.peerId}.${secret.substring(0, secret.length - 1)}$wrongEnd',
      '${'A' * other.peerId.length}.$secret',
      '',
      null,
      42,
      [other.credential],
      {'credential': other.credential},
    ];
    for (final value in values) {
      expect(
        await postPairing(await invite(), {'replaces': value}),
        HttpStatus.ok,
        reason: '$value',
      );
    }
    // A device running an older version sends no such field.
    expect(await postPairing(await invite(), {}), HttpStatus.ok);
    final peers = await host.peers();
    expect(peers, hasLength(values.length + 2));
    expect(peers.map((peer) => peer.id), contains(other.peerId));
  });

  test('an old credential replaces nothing without an invitation', () async {
    final invitation = await invite();
    final old = await LanSyncClient.pair(invitation, deviceName: 'Phone');
    await expectLater(
      LanSyncClient.pair(
        invitation,
        deviceName: 'Phone',
        replaces: old.credential,
      ),
      throwsA(isA<LanPairingExpired>()),
    );
    expect((await host.peers()).single.id, old.peerId);
  });

  test(
    'invalidates an offline endpoint and reconnects at a new port',
    () async {
      final invitation = await invite();
      final paired = await LanSyncClient.pair(invitation, deviceName: 'Phone');
      final endpoint = invitation.endpoint!;
      Uri? discovered;
      final routes = LanRoutes(
        wifi: () async => [endpoint],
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

  group('a probe', () {
    final never = Completer<void>().future;

    test('recognizes the host by its certificate alone', () async {
      final invitation = await invite();
      await Future.wait([
        for (var i = 0; i < 8; i++)
          probeLanHost(
            invitation.endpoint!,
            invitation.fingerprint,
            canceled: never,
          ),
      ]);
      // The host is undisturbed and the invitation unused.
      expect(await host.peers(), isEmpty);
      await LanSyncClient.pair(invitation, deviceName: 'Phone');
      expect(await host.peers(), hasLength(1));
    });

    test('reports another certificate as a wrong identity', () async {
      final invitation = await invite();
      await expectLater(
        probeLanHost(invitation.endpoint!, '0' * 64, canceled: never),
        throwsA(isA<LanIdentityMismatch>()),
      );
    });

    test('finds nothing at a closed port or a public address', () async {
      final unused = await ServerSocket.bind(ip, 0);
      final port = unused.port;
      await unused.close();
      for (final endpoint in [
        Uri(scheme: 'https', host: ip.address, port: port),
        Uri.parse('https://8.8.8.8:443'),
      ]) {
        await expectLater(
          probeLanHost(endpoint, '0' * 64, canceled: never),
          throwsA(isA<LanHostUnavailable>()),
        );
      }
    });

    group('at a server that never answers the handshake', () {
      late Uri endpoint;
      late Completer<void> accepted;
      late Completer<void> closed;

      setUp(() async {
        accepted = Completer<void>();
        closed = Completer<void>();
        final server = await ServerSocket.bind(ip, 0);
        addTearDown(server.close);
        server.listen((socket) {
          accepted.complete();
          socket.listen(
            (_) {},
            onDone: closed.complete,
            onError: (Object _) => closed.complete(),
          );
          addTearDown(socket.destroy);
        });
        endpoint = Uri(scheme: 'https', host: ip.address, port: server.port);
      });

      test('gives up in time and closes its socket', () async {
        final watch = Stopwatch()..start();
        await expectLater(
          probeLanHost(endpoint, '0' * 64, canceled: never),
          throwsA(isA<LanHostUnavailable>()),
        );
        expect(watch.elapsed, lessThan(const Duration(seconds: 6)));
        await closed.future.timeout(const Duration(seconds: 2));
      });

      test('closes its socket when another address wins', () async {
        final stop = Completer<void>();
        final probe = expectLater(
          probeLanHost(endpoint, '0' * 64, canceled: stop.future),
          throwsA(isA<LanHostUnavailable>()),
        );
        await accepted.future;
        stop.complete();
        await probe;
        await closed.future.timeout(const Duration(seconds: 2));
      });
    });
  });

  group('a phone host on two networks', () {
    final ip6 = InternetAddress.loopbackIPv6;

    /// Whether the host with [fingerprint] answers a TLS handshake there.
    Future<bool> answers(InternetAddress address, int port, String pin) async {
      try {
        final socket = await SecureSocket.connect(
          address,
          port,
          context: lanPinnedContext(),
          onBadCertificate: (certificate) => matchesLanPin(certificate, pin),
          timeout: const Duration(seconds: 2),
        );
        socket.destroy();
        return true;
      } on IOException {
        return false;
      }
    }

    Future<bool> hasIPv6() async {
      try {
        await (await ServerSocket.bind(ip6, 0)).close();
        return true;
      } on SocketException {
        markTestSkipped('No IPv6 loopback to stand in for a second network');
        return false;
      }
    }

    test('listens on each address on one port', () async {
      if (!await hasIPv6()) return;
      final port = await host.listenOn([ip, ip6]);
      final pin = (await host.invite(null)).fingerprint;
      expect(host.addresses, [ip.address, ip6.address]);
      expect(await answers(ip, port, pin), isTrue);
      expect(await answers(ip6, port, pin), isTrue);
    });

    test(
      'keeps the listener and its connections of a network that stays',
      () async {
        if (!await hasIPv6()) return;
        final port = await host.listenOn([ip, ip6]);
        final invitation = await host.invite(
          Uri(scheme: 'https', host: ip.address, port: port),
        );
        final open = await SecureSocket.connect(
          ip,
          port,
          context: lanPinnedContext(),
          onBadCertificate: (c) => matchesLanPin(c, invitation.fingerprint),
        );
        addTearDown(open.destroy);

        // The hotspot goes off: the Wi-Fi connection carries on.
        expect(await host.listenOn([ip]), port);
        expect(host.addresses, [ip.address]);
        expect(await answers(ip6, port, invitation.fingerprint), isFalse);
        final response = Completer<String>();
        open.listen((data) {
          if (!response.isCompleted) response.complete(utf8.decode(data));
        });
        open.write('GET /v1/nothing HTTP/1.1\r\nHost: x\r\n\r\n');
        expect(
          await response.future.timeout(const Duration(seconds: 2)),
          startsWith('HTTP/1.1 '),
        );

        // The hotspot comes back on the same port, and so does a new network.
        expect(await host.listenOn([ip, ip6]), port);
        expect(await host.listenOn([ip6]), port);
        expect(await answers(ip, port, invitation.fingerprint), isFalse);
        expect(await answers(ip6, port, invitation.fingerprint), isTrue);
      },
    );

    test('ends only an unused invitation when it moves', () async {
      final port = await host.listenOn([ip]);
      final endpoint = Uri(scheme: 'https', host: ip.address, port: port);
      final unused = await host.invite(endpoint);
      await host.dropUnusedInvitation();
      expect((await host.invitationStatus(unused.token)).expiresAt, isNull);

      final used = await host.invite(endpoint);
      await LanSyncClient.pair(used, deviceName: 'Phone');
      await host.dropUnusedInvitation();
      expect((await host.invitationStatus(used.token)).peer, isNotNull);
    });

    test('lists only addresses it still listens on', () async {
      // The listeners moved after the caller read their addresses.
      final port = await host.listenOn([ip]);
      final code = await host.invite(
        Uri(scheme: 'https', host: '192.168.1.20', port: port),
        alternates: [
          Uri(scheme: 'https', host: ip.address, port: port + 1),
          Uri(scheme: 'https', host: ip.address, port: port),
        ],
      );
      expect(code.endpoint, Uri(scheme: 'https', host: ip.address, port: port));
      expect(code.endpoints, hasLength(1));
      await expectLater(
        host.invite(Uri(scheme: 'https', host: '192.168.1.20', port: port)),
        throwsA(isA<LanHostUnavailable>()),
      );
    });
  });
}
