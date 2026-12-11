import 'package:cleartray/infrastructure/sync/lan_routes.dart';
import 'package:cleartray/infrastructure/sync/lan_sync_transport.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final wifi = Uri.parse('https://192.168.0.2:43871');
  final discovered = Uri.parse('https://192.168.0.3:43871');
  final bluetooth = Uri.parse('https://127.0.0.1:1234');
  late List<Uri> requests;
  late int searches;
  late LanRoutes routes;

  setUp(() {
    requests = [];
    searches = 0;
    routes = LanRoutes(
      wifi: () async => wifi,
      rediscover: () async => discovered,
      bluetooth: () async {
        searches++;
        return bluetooth;
      },
      fingerprint: 'pin',
    );
    addTearDown(routes.close);
  });

  test('uses Wi-Fi while the paired Mac is reachable', () async {
    final result = await routes.request((endpoint, session) async {
      expect(session, isNull);
      return endpoint;
    });
    expect(result, wifi);
    expect(searches, 0);
  });

  test('tries rediscovery before selecting one Bluetooth session', () async {
    Future<Uri> request() => routes.request((endpoint, session) async {
      requests.add(endpoint);
      if (endpoint != bluetooth) throw const LanHostUnavailable();
      expect(session, isNotNull);
      return endpoint;
    });

    expect(await request(), bluetooth);
    expect(await request(), bluetooth);
    expect(requests, [wifi, discovered, bluetooth, bluetooth]);
    expect(searches, 1);
  });

  test('retries the cached address when Bonjour confirms it', () async {
    final sameAddress = LanRoutes(
      wifi: () async => wifi,
      rediscover: () async => wifi,
      bluetooth: () async => throw StateError('Wi-Fi should recover'),
      fingerprint: 'pin',
    );
    addTearDown(sameAddress.close);
    final result = await sameAddress.request((endpoint, session) async {
      requests.add(endpoint);
      if (requests.length == 1) throw const LanHostUnavailable();
      return endpoint;
    });
    expect(result, wifi);
    expect(requests, [wifi, wifi]);
  });

  test(
    'rediscovery can recover after the previous address changes owners',
    () async {
      expect(
        await routes.request((endpoint, session) async {
          requests.add(endpoint);
          if (endpoint == wifi) throw const LanIdentityMismatch();
          expect(session, isNull);
          return endpoint;
        }),
        discovered,
      );
      await routes.request((endpoint, _) async => requests.add(endpoint));
      expect(requests, [wifi, discovered, discovered]);
      expect(searches, 0);
    },
  );

  test(
    'a wrong identity never retries the same address or uses Bluetooth',
    () async {
      final sameAddress = LanRoutes(
        wifi: () async => wifi,
        rediscover: () async => wifi,
        bluetooth: () async => throw StateError('No Bluetooth after mismatch'),
        fingerprint: 'pin',
      );
      addTearDown(sameAddress.close);
      await expectLater(
        sameAddress.request((endpoint, _) async {
          requests.add(endpoint);
          throw const LanIdentityMismatch();
        }),
        throwsA(isA<LanIdentityMismatch>()),
      );
      expect(requests, [wifi]);
    },
  );

  test(
    'keeps the identity failure if the new endpoint cannot be reached',
    () async {
      await expectLater(
        routes.request((endpoint, _) async {
          requests.add(endpoint);
          if (endpoint == wifi) throw const LanIdentityMismatch();
          throw const LanHostUnavailable();
        }),
        throwsA(isA<LanIdentityMismatch>()),
      );
      expect(requests, [wifi, discovered]);
      expect(searches, 0);
    },
  );

  test('a revoked credential is never retried', () async {
    const error = LanAccessRevoked();
    await expectLater(
      routes.request((endpoint, _) async {
        requests.add(endpoint);
        throw error;
      }),
      throwsA(same(error)),
    );
    expect(requests, [wifi]);
    expect(searches, 0);
  });

  test(
    'a Bluetooth-supplied address still has to pass the Wi-Fi pin',
    () async {
      final verifiedWifi = <Uri>[];
      final recovering = LanRoutes(
        wifi: () async => wifi,
        rediscover: () async => null,
        bluetooth: () async => bluetooth,
        wifiOverBluetooth: (relay, _) async {
          expect(relay, bluetooth);
          return discovered;
        },
        onWifi: verifiedWifi.add,
        fingerprint: 'pin',
      );
      addTearDown(recovering.close);

      expect(
        await recovering.request((endpoint, session) async {
          requests.add(endpoint);
          if (endpoint == wifi) throw const LanHostUnavailable();
          if (endpoint == discovered) throw const LanIdentityMismatch();
          expect(session, isNotNull);
          return endpoint;
        }),
        bluetooth,
      );
      expect(requests, [wifi, discovered, bluetooth]);
      expect(verifiedWifi, isEmpty);
    },
  );
}
