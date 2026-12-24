import 'dart:async';

import 'package:cleartray/infrastructure/sync/lan_bluetooth.dart';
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
      wifi: () async => [wifi],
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
      wifi: () async => [wifi],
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
        wifi: () async => [wifi],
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
        wifi: () async => [wifi],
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

  group('a device kept off Wi-Fi', () {
    const noAccess = LanPermissionDenied(blocked: false);
    LanRoutes blocked({
      Future<Uri> Function()? connect,
      LanWifiProblem? before = noAccess,
      LanWifiProblem? after,
      Future<Uri?> Function(Uri, LanHttpSession)? wifiOverBluetooth,
    }) {
      final routes = LanRoutes(
        wifi: () async => [wifi],
        rediscover: () async => discovered,
        bluetooth: connect,
        fingerprint: 'pin',
        wifiOverBluetooth: wifiOverBluetooth,
        wifiProblem: ({required dialed}) async => dialed ? after : before,
      );
      addTearDown(routes.close);
      return routes;
    }

    Future<Uri> send(LanRoutes routes, {bool reachable = false}) =>
        routes.request((endpoint, _) async {
          requests.add(endpoint);
          if (!reachable) throw const LanHostUnavailable();
          return endpoint;
        });

    test('is told why without dialing', () async {
      await expectLater(send(blocked()), throwsA(same(noAccess)));
      expect(requests, isEmpty);
    });

    test('still syncs over Bluetooth, and only there', () async {
      final routes = blocked(
        connect: () async => bluetooth,
        wifiOverBluetooth: (_, _) async => fail('Wi-Fi cannot be used'),
      );
      expect(await send(routes, reachable: true), bluetooth);
      expect(requests, [bluetooth]);
    });

    for (final error in const [
      LanHostUnavailable(),
      LanBluetoothPermission(),
      LanBluetoothOff(),
    ]) {
      test('hears about Wi-Fi rather than $error', () async {
        final routes = blocked(connect: () async => throw error);
        await expectLater(send(routes), throwsA(same(noAccess)));
      });
    }

    test('hears about Wi-Fi when the Bluetooth link drops', () async {
      final routes = blocked(connect: () async => bluetooth);
      await expectLater(send(routes), throwsA(same(noAccess)));
    });

    test('a cause found after dialing explains the failure', () async {
      final routes = blocked(before: null, after: const LanNoWifi());
      await expectLater(send(routes), throwsA(isA<LanNoWifi>()));
      expect(requests, [wifi, discovered]);
    });

    test('keeps the Bluetooth cause when Wi-Fi is fine', () async {
      final routes = blocked(
        before: null,
        connect: () async => throw const LanBluetoothOff(),
      );
      await expectLater(send(routes), throwsA(isA<LanBluetoothOff>()));
    });
  });

  group('racing Wi-Fi addresses', () {
    final home = Uri.parse('https://192.168.1.2:43871');
    final office = Uri.parse('https://10.0.0.2:43871');
    final bonjour = Uri.parse('https://10.0.0.3:43871');
    // Widget tests supply a fake clock and fail on timers left behind.
    late Map<Uri, Future<void> Function()> hosts;
    late List<Uri> probed;
    late List<Uri> canceled;
    late int discoveries;
    late Future<Uri?> Function() discover;

    Future<void> answers() async {}
    Future<void> unavailable() async => throw const LanHostUnavailable();
    Future<void> mismatch() async => throw const LanIdentityMismatch();
    Future<void> silent() => Future.delayed(
      const Duration(seconds: 4),
      () => throw const LanHostUnavailable(),
    );

    LanRoutes race({
      Future<Uri> Function()? connect,
      Future<Uri?> Function(Uri, LanHttpSession)? wifiOverBluetooth,
    }) {
      final routes = LanRoutes(
        wifi: () async => [home, office, home],
        rediscover: () {
          discoveries++;
          return discover();
        },
        probe: (endpoint, stop) async {
          probed.add(endpoint);
          var ended = false;
          unawaited(
            stop.then((_) {
              if (!ended) canceled.add(endpoint);
            }),
          );
          try {
            await hosts[endpoint]!();
          } finally {
            ended = true;
          }
        },
        bluetooth: connect,
        wifiOverBluetooth: wifiOverBluetooth,
        fingerprint: 'pin',
      );
      addTearDown(routes.close);
      return routes;
    }

    // A request must never be under way at two addresses.
    var active = 0;
    var overlapped = false;
    tearDown(() => expect(overlapped, isFalse));

    /// Sends one request, which fails at [failing], and returns its outcome.
    Future<Object> send(LanRoutes routes, {Set<Uri> failing = const {}}) =>
        routes
            .request<Object>((endpoint, _) async {
              if (++active > 1) overlapped = true;
              requests.add(endpoint);
              await Future<void>.delayed(const Duration(milliseconds: 10));
              active--;
              if (failing.contains(endpoint)) throw const LanHostUnavailable();
              return endpoint;
            })
            .then((value) => value, onError: (Object error) => error);

    setUp(() {
      hosts = {home: silent, office: silent, bonjour: silent};
      probed = [];
      canceled = [];
      discoveries = 0;
      discover = () async => bonjour;
      active = 0;
      overlapped = false;
    });

    testWidgets('a silent address does not delay one that answers', (
      tester,
    ) async {
      hosts[office] = answers;
      final result = send(race());
      await tester.pump(const Duration(milliseconds: 10));
      expect(await result, office);
      expect(probed, [home, office]);
      expect(requests, [office]);
      expect(canceled, [home]);
      expect(discoveries, 0);
      // The losing probe fails long after the race.
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('discovery joins after a head start', (tester) async {
      hosts[bonjour] = answers;
      final result = send(race());
      await tester.pump(const Duration(milliseconds: 299));
      expect(discoveries, 0);
      await tester.pump(const Duration(milliseconds: 1));
      expect(discoveries, 1);
      await tester.pump(const Duration(milliseconds: 10));
      expect(await result, bonjour);
      expect(canceled, [home, office]);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('discovery starts at once when every address has failed', (
      tester,
    ) async {
      hosts = {home: unavailable, office: mismatch, bonjour: answers};
      final result = send(race());
      await tester.pump(const Duration(milliseconds: 10));
      expect(await result, bonjour);
      expect(requests, [bonjour]);
    });

    testWidgets('a failed discovery leaves the known addresses in the race', (
      tester,
    ) async {
      discover = () async => throw StateError('no discovery');
      hosts[office] = () => Future.delayed(const Duration(seconds: 1));
      final result = send(race());
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump(const Duration(milliseconds: 10));
      expect(await result, office);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('an address discovery confirms gets one more chance', (
      tester,
    ) async {
      var access = false;
      hosts = {
        home: () => access ? answers() : unavailable(),
        office: unavailable,
      };
      discover = () async {
        access = true;
        return home;
      };
      final result = send(race());
      await tester.pump(const Duration(milliseconds: 10));
      expect(await result, home);
      expect(probed, [home, office, home]);
    });

    testWidgets('discovery cannot bring back a wrong identity', (tester) async {
      hosts = {home: mismatch, office: unavailable};
      discover = () async => home;
      expect(await send(race()), isA<LanIdentityMismatch>());
      expect(probed, [home, office]);
      expect(requests, isEmpty);
    });

    testWidgets('a wrong identity still asks over Bluetooth', (tester) async {
      hosts = {home: mismatch, office: unavailable, bonjour: unavailable};
      final result = send(
        race(
          connect: () async => bluetooth,
          wifiOverBluetooth: (_, _) async => discovered,
        ),
      );
      await tester.pump(const Duration(milliseconds: 10));
      expect(await result, discovered);
      expect(requests, [discovered]);
    });

    testWidgets('every address gets its chance when requests fail', (
      tester,
    ) async {
      hosts = {home: answers, office: answers, bonjour: answers};
      final result = send(race(), failing: {home, office, bonjour});
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      expect(await result, isA<LanHostUnavailable>());
      expect(requests, [home, office, bonjour]);
      expect(discoveries, 1);
    });

    testWidgets('keeps its address until that stops answering', (tester) async {
      hosts[home] = answers;
      final routes = race();
      Future<Object> next({Set<Uri> failing = const {}}) async {
        final result = send(routes, failing: failing);
        await tester.pump(const Duration(milliseconds: 10));
        await tester.pump(const Duration(milliseconds: 10));
        return result;
      }

      expect(await next(), home);
      expect(await next(), home);
      expect(probed, [home, office]);
      hosts[office] = answers;
      expect(await next(failing: {home}), office);
      expect(await next(), office);
      expect(probed, [home, office, office]);
      expect(requests, [home, home, home, office, office]);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('Bluetooth opens only after every probe has failed', (
      tester,
    ) async {
      var connections = 0;
      final result = send(
        race(
          connect: () async {
            connections++;
            return bluetooth;
          },
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 3800));
      expect(connections, 0); // Discovery's address is still being probed.
      await tester.pump(const Duration(milliseconds: 200));
      expect(connections, 1);
      await tester.pump(const Duration(milliseconds: 10));
      expect(await result, bluetooth);
    });
  });

  group('answeringFirst', () {
    final hotspot = Uri.parse('https://10.120.4.1:43871');

    test('puts the address that answers first in front', () async {
      final canceled = <Uri>[];
      final never = Completer<void>();
      final order = await answeringFirst([wifi, hotspot], (endpoint, cancel) {
        unawaited(cancel.then((_) => canceled.add(endpoint)));
        return endpoint == hotspot ? Future.value() : never.future;
      });
      expect(order, [hotspot, wifi]);
      await pumpEventQueue();
      expect(canceled, containsAll([wifi, hotspot])); // Nothing keeps going.
    });

    test('keeps the order when no address answers', () async {
      final order = await answeringFirst([
        wifi,
        hotspot,
      ], (_, _) async => throw const LanHostUnavailable());
      expect(order, [wifi, hotspot]);
    });

    test('doesn\'t wait for a slower address once one answered', () async {
      final slow = Completer<void>();
      final order = answeringFirst([wifi, hotspot], (endpoint, _) {
        return endpoint == wifi ? slow.future : Future.value();
      });
      expect(await order.timeout(const Duration(seconds: 1)), [hotspot, wifi]);
      slow.completeError(const LanHostUnavailable()); // Ignored.
    });

    test('asks nothing of a single address', () async {
      final order = await answeringFirst([wifi], (_, _) {
        fail('A single address needs no probe');
      });
      expect(order, [wifi]);
    });
  });
}
