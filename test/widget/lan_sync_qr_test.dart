import 'dart:async';
import 'dart:math';

import 'package:cleartray/app/app_links.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/sync/lan_sync.dart';
import 'package:cleartray/application/sync/sync_controller.dart';
import 'package:cleartray/domain/sync/lan_pairing_code.dart';
import 'package:cleartray/domain/sync/sync_key.dart';
import 'package:cleartray/domain/sync/sync_traffic.dart';
import 'package:cleartray/features/sync/lan_sync_widgets.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

String _invitation({bool bluetoothOnly = false}) => LanPairingCode(
  endpoint: bluetoothOnly ? null : Uri.parse('https://192.168.1.20:8787'),
  fingerprint: 'a' * 64,
  hostId: 'mac',
  token: 'b' * 43,
).encode();

void main() {
  test('an HTTPS pairing QR round-trips the invitation in its fragment', () {
    final code = _invitation();
    final link = LanPairingCode.appLink(code);
    expect(link.removeFragment().toString(), 'https://trayzero.app/pair');
    expect(LanPairingCode.fromQr(link.toString()).encode(), code);
    expect(LanPairingCode.fromQr(code).encode(), code);
    final bluetooth = _invitation(bluetoothOnly: true);
    expect(
      LanPairingCode.fromAppLink(LanPairingCode.appLink(bluetooth)).encode(),
      bluetooth,
    );
    expect(
      () => LanPairingCode.fromQr(link.replace(host: 'example.com').toString()),
      throwsFormatException,
    );
    expect(
      () => LanPairingCode.fromAppLink(link.replace(query: 'unexpected=1')),
      throwsFormatException,
    );
  });

  testWidgets(
    'phones expose both nearby pairing roles',
    (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(container.read(lanSyncScannerProvider), isNotNull);
      expect(canHostLanSync, isTrue);
      expect(canHostLanBluetooth, isFalse);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );

  for (final coldStart in [true, false]) {
    testWidgets(
      'a pairing link opens confirmation (cold start: $coldStart)',
      (tester) async {
        final env = await TestEnv.create(
          prefsValues: {'onboarding_complete_v1': true},
        );
        addTearDown(env.dispose);
        var scans = 0;
        final container = ProviderContainer(
          overrides: env.overrides([
            lanSyncScannerProvider.overrideWithValue((_) async {
              scans++;
              return null;
            }),
          ]),
        );
        addTearDown(container.dispose);
        await tester.runAsync(
          () => container.read(syncControllerProvider.notifier).refresh(),
        );
        final link = LanPairingCode.appLink(
          _invitation(bluetoothOnly: coldStart),
        );
        final router = container.read(routerProvider);
        if (coldStart) openAppLink(container, link);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              routerConfig: router,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        );
        if (!coldStart) {
          await tester.pumpAndSettle();
          openAppLink(container, link);
        }
        for (var i = 0; i < 20; i++) {
          await tester.runAsync(() => Future<void>.delayed(Duration.zero));
          await tester.pump(const Duration(milliseconds: 100));
          if (find.text('Pair and sync').evaluate().isNotEmpty) break;
        }
        expect(find.text('Pair and sync'), findsOneWidget);
        // The setup screen keeps a busy indicator running under the dialog.
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pump();
        expect(scans, 0);
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Scan a QR code'));
        await tester.pumpAndSettle();
        expect(scans, 1);
      },
      variant: const TargetPlatformVariant({TargetPlatform.android}),
    );
  }

  testWidgets('an expired LAN code offers to open the scanner again', (
    tester,
  ) async {
    final env = await TestEnv.create();
    addTearDown(env.dispose);
    bool? scanAgain;
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            scanAgain = await showLanJoin(
              context,
              join: (_) async => throw const LanPairingExpired(),
            );
          },
          child: const Text('Connect'),
        ),
      ),
      env: env,
    );
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pair and sync'));
    await tester.pumpAndSettle();
    expect(find.text('Pairing code expired'), findsOneWidget);
    await tester.tap(find.text('Scan a new code'));
    await tester.pumpAndSettle();
    expect(scanAgain, isTrue);
  });

  for (final wifi in [true, false]) {
    testWidgets('Bluetooth permission fallback with Wi-Fi available: $wifi', (
      tester,
    ) async {
      final env = await TestEnv.create();
      addTearDown(env.dispose);
      await tester.binding.setSurfaceSize(const Size(375, 667));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      var attempts = 0;
      await pumpApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showLanJoin(
              context,
              invitation: _invitation(bluetoothOnly: !wifi),
              allowBluetooth: () async => fail('Unexpected permission request'),
              traffic: () => SyncTraffic(startedAt: DateTime.now()),
              join: (paired) async {
                if (++attempts == 1) throw const LanBluetoothPermission();
                paired();
                return true;
              },
            ),
            child: const Text('Connect'),
          ),
        ),
        env: env,
      );
      await tester.tap(find.text('Connect'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pair and sync'));
      await tester.pumpAndSettle();
      expect(find.text('Allow Nearby devices').hitTestable(), findsOneWidget);
      if (!wifi) {
        expect(find.text('Retry Wi-Fi'), findsNothing);
        return;
      }
      await tester.tap(find.text('Retry Wi-Fi'));
      await tester.pumpAndSettle();
      expect(attempts, 2);
      expect(find.text('Your lists are in sync'), findsOneWidget);
    });
  }

  testWidgets('a pairing state error leaves the dialog dismissible', (
    tester,
  ) async {
    final env = await TestEnv.create();
    addTearDown(env.dispose);
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showLanJoin(
            context,
            join: (_) async => throw StateError('Sync is already on'),
          ),
          child: const Text('Connect'),
        ),
      ),
      env: env,
    );
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pair and sync'));
    await tester.pumpAndSettle();
    expect(find.text('Couldn’t connect to the other device'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Connect').hitTestable(), findsOneWidget);
  });

  testWidgets('LAN scanner rejects a folder key and returns a LAN invitation', (
    tester,
  ) async {
    final env = await TestEnv.create();
    addTearDown(env.dispose);
    final invitation = _invitation();
    late ValueChanged<String> scan;
    String? popped;
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            popped = await Navigator.of(context).push<String>(
              MaterialPageRoute(
                builder: (_) => LanSyncScanScreen(
                  viewBuilder: (context, size, onText, onError) {
                    scan = onText;
                    return const ColoredBox(color: Colors.black);
                  },
                ),
              ),
            );
          },
          child: const Text('Open'),
        ),
      ),
      env: env,
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    scan(SyncKey.generate(Random(7)).text);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('isn’t a Trayzero Wi-Fi pairing code'),
      findsOne,
    );
    expect(popped, isNull);

    scan(LanPairingCode.appLink(invitation).toString());
    await tester.pumpAndSettle();
    expect(popped, invitation);
  });

  testWidgets('a camera frame after cancel leaves the previous page open', (
    tester,
  ) async {
    final env = await TestEnv.create();
    addTearDown(env.dispose);
    late ValueChanged<String> scan;
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => Navigator.of(context).push<String>(
                    MaterialPageRoute(
                      builder: (_) => LanSyncScanScreen(
                        viewBuilder: (context, size, onText, onError) {
                          scan = onText;
                          return const ColoredBox(color: Colors.black);
                        },
                      ),
                    ),
                  ),
                  child: const Text('Open scanner'),
                ),
              ),
            ),
          ),
          child: const Text('Sync setup'),
        ),
      ),
      env: env,
    );
    await tester.tap(find.text('Sync setup'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open scanner'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    scan(_invitation());
    await tester.pumpAndSettle();
    expect(find.text('Open scanner'), findsOneWidget);
  });

  testWidgets('new code refreshes the LAN invitation without exposing it', (
    tester,
  ) async {
    final env = await TestEnv.create();
    addTearDown(env.dispose);
    final semantics = tester.ensureSemantics();
    var refreshes = 0;
    final refreshed = Completer<String>();
    final canceled = <String>[];
    final first = _invitation();
    final next = _invitation(bluetoothOnly: true);
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showLanPairingCode(
            context,
            code: first,
            status: (code) async => (
              expiresAt: DateTime.now().add(const Duration(minutes: 2)),
              peer: null,
              traffic: null,
            ),
            refreshCode: () async {
              refreshes++;
              return refreshed.future;
            },
            cancelCode: (code) async => canceled.add(code),
          ),
          child: const Text('Open'),
        ),
      ),
      env: env,
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Trayzero device pairing QR code'), findsOne);
    expect(find.bySemanticsLabel(RegExp('trayzero-lan:')), findsNothing);
    final legacy = find.text('Show code for older Trayzero versions');
    await tester.ensureVisible(legacy);
    await tester.tap(legacy);
    await tester.pumpAndSettle();
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      true,
    );
    expect(find.textContaining('to scan this code'), findsOne);
    expect(refreshes, 0);
    await tester.tap(find.text('Refresh code'));
    await tester.pump();
    expect(refreshes, 1);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(canceled, [first]);
    refreshed.complete(next);
    await tester.pumpAndSettle();
    expect(canceled, [first, next]);
    semantics.dispose();
  });

  testWidgets('the joining device shows first sync steps and what moved', (
    tester,
  ) async {
    final env = await TestEnv.create();
    addTearDown(env.dispose);
    final synced = Completer<bool>();
    var traffic = SyncTraffic(startedAt: DateTime.now());
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showLanJoin(
            context,
            traffic: () => traffic,
            join: (onPaired) async {
              onPaired();
              return synced.future;
            },
          ),
          child: const Text('Connect'),
        ),
      ),
      env: env,
    );
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pair and sync'));
    await tester.pump();
    expect(find.text('Connected'), findsOne);
    expect(find.text('Receiving changes'), findsOne);
    expect(find.text('Sending your lists'), findsOne);

    traffic = SyncTraffic(
      startedAt: traffic.startedAt,
      received: 3,
      files: 1,
      lastAt: DateTime.now(),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('3 updates'), findsOne);
    expect(find.text('1 file'), findsOne);
    expect(find.textContaining('Nothing heard'), findsNothing);

    synced.complete(true);
    await tester.pumpAndSettle();
    expect(find.text('Your lists are in sync'), findsOne);
    expect(find.textContaining('Took 0:'), findsOne);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Your lists are in sync'), findsNothing);
  });

  testWidgets('a joining device whose sync hit an issue closes as before', (
    tester,
  ) async {
    final env = await TestEnv.create();
    addTearDown(env.dispose);
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showLanJoin(
            context,
            traffic: () => SyncTraffic(startedAt: DateTime.now()),
            join: (onPaired) async {
              onPaired();
              return false;
            },
          ),
          child: const Text('Connect'),
        ),
      ),
      env: env,
    );
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pair and sync'));
    await tester.pumpAndSettle();
    expect(find.text('Pair and sync'), findsNothing);
    expect(find.text('Your lists are in sync'), findsNothing);
  });

  testWidgets('the host shows served traffic and a hint when it stalls', (
    tester,
  ) async {
    final env = await TestEnv.create();
    addTearDown(env.dispose);
    final started = DateTime.now().subtract(const Duration(seconds: 40));
    DateTime? completed;
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showLanPairingCode(
            context,
            code: _invitation(),
            status: (code) async => (
              expiresAt: null,
              peer: LanSyncPeer(
                id: 'p',
                name: 'Pixel',
                lastCompletedAt: completed,
              ),
              traffic: SyncTraffic(
                startedAt: started,
                sent: 4,
                lastAt: started.add(const Duration(seconds: 5)),
              ),
            ),
            refreshCode: () async => _invitation(),
            cancelCode: (code) async {},
          ),
          child: const Text('Open'),
        ),
      ),
      env: env,
    );
    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Pixel paired'), findsOne);
    expect(find.text('Sending your lists'), findsOne);
    expect(find.text('4 updates'), findsOne);
    expect(find.textContaining('Nothing heard'), findsOne);

    completed = started.add(const Duration(seconds: 48));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Pixel finished its first sync'), findsOne);
    expect(find.text('Took 0:48'), findsOne);
    expect(find.textContaining('Nothing heard'), findsNothing);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
  });
}
