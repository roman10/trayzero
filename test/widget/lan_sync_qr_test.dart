import 'dart:async';
import 'dart:math';

import 'package:cleartray/app/app_links.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/sync/lan_sync.dart';
import 'package:cleartray/application/sync/merge_join_reports.dart';
import 'package:cleartray/application/sync/safety_backup.dart';
import 'package:cleartray/application/sync/sync_controller.dart';
import 'package:cleartray/application/sync/sync_providers.dart';
import 'package:cleartray/core/secret_store.dart';
import 'package:cleartray/core/sync_location.dart';
import 'package:cleartray/core/sync_storage.dart';
import 'package:cleartray/domain/sync/lan_pairing_code.dart';
import 'package:cleartray/domain/sync/sync_key.dart';
import 'package:cleartray/domain/sync/sync_traffic.dart';
import 'package:cleartray/features/sync/lan_sync_widgets.dart';
import 'package:cleartray/infrastructure/sync/lan_discovery.dart';
import 'package:cleartray/infrastructure/sync/lan_sync_locations.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';
import '../support/sync_sim.dart';

void _leaveAndReturn(WidgetTester tester) {
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
}

final class _AskingDiscovery extends LanDiscovery {
  const _AskingDiscovery();

  @override
  Future<LanAccess> access({bool request = false}) async =>
      request ? fail('Nothing was tapped yet') : LanAccess.denied;
}

String _invitation({bool bluetoothOnly = false, bool phoneHost = false}) =>
    LanPairingCode(
      endpoint: bluetoothOnly ? null : Uri.parse('https://192.168.1.20:8787'),
      fingerprint: 'a' * 64,
      hostId: phoneHost ? '${phoneLanHostPrefix}1' : 'mac',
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
            secretStoreProvider.overrideWithValue(MemorySecretStore()),
            syncLocationsProvider.overrideWithValue(MemorySyncLocations({})),
            lanSyncLocationsProvider.overrideWithValue(
              LanSyncLocations(
                folders: MemorySyncLocations({}),
                secrets: MemorySecretStore(),
                discovery: const _AskingDiscovery(),
              ),
            ),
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
        // A Bluetooth-only code never needs the local network.
        expect(
          find.textContaining('Trayzero uses this to reach your Mac'),
          coldStart ? findsNothing : findsOneWidget,
        );
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Scan a QR code'));
        await tester.pumpAndSettle();
        expect(scans, 1);
      },
      variant: const TargetPlatformVariant({TargetPlatform.android}),
    );
  }

  testWidgets(
    'a pairing link is not offered again after leaving a space',
    (tester) async {
      final env = await TestEnv.create(
        prefsValues: {'onboarding_complete_v1': true},
      );
      addTearDown(env.dispose);
      const folder = FolderLocation(handle: 'f', label: 'Folder');
      final container = ProviderContainer(
        overrides: env.overrides([
          lanSyncScannerProvider.overrideWithValue((_) async => null),
          secretStoreProvider.overrideWithValue(MemorySecretStore()),
          syncLocationsProvider.overrideWithValue(
            MemorySyncLocations({'f': MemorySyncStorage()}),
          ),
          lanSyncLocationsProvider.overrideWithValue(
            LanSyncLocations(
              folders: MemorySyncLocations({'f': MemorySyncStorage()}),
              secrets: MemorySecretStore(),
            ),
          ),
        ]),
      );
      addTearDown(container.dispose);
      final controller = container.read(syncControllerProvider.notifier);
      await tester.runAsync(controller.refresh);
      openAppLink(
        container,
        LanPairingCode.appLink(_invitation(bluetoothOnly: true)),
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: container.read(routerProvider),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      Future<void> settle() async {
        for (var i = 0; i < 10; i++) {
          await tester.runAsync(() => Future<void>.delayed(Duration.zero));
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await settle();
      expect(find.text('Pair and sync'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Another way in, then out again: setup is built anew.
      await tester.runAsync(() async {
        await container.read(createSyncSpaceProvider)(
          folder,
          deviceName: 'Phone',
        );
        await controller.refresh();
      });
      await settle();
      expect(find.text('Scan a QR code'), findsNothing);
      await tester.runAsync(controller.leave);
      await settle();
      expect(find.text('Scan a QR code'), findsOneWidget);
      expect(find.text('Pair and sync'), findsNothing);
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );

  testWidgets('the Merge help says changes made since leaving are kept', (
    tester,
  ) async {
    final env = await TestEnv.create();
    addTearDown(env.dispose);
    const note =
        'Changes made here since this device stopped syncing are kept where '
        "they're newer.";
    for (final away in [false, true]) {
      await pumpApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showLanJoin(
              context,
              awayNote: away ? note : null,
              join: (_) async => true,
            ),
            child: const Text('Connect'),
          ),
        ),
        env: env,
      );
      await tester.tap(find.text('Connect'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining(note),
        away ? findsOneWidget : findsNothing,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    }
  });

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
      expect(find.text('Allow access').hitTestable(), findsOneWidget);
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

  group('pairing without local network access', () {
    late LanAccess access;
    late int attempts;
    late int settings;
    late bool? scanAgain;

    Future<void> open(WidgetTester tester, {bool phoneHost = false}) async {
      final env = await TestEnv.create();
      addTearDown(env.dispose);
      attempts = settings = 0;
      scanAgain = null;
      await pumpApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => scanAgain = await showLanJoin(
              context,
              invitation: _invitation(phoneHost: phoneHost),
              access: () async => access,
              openSettings: () => settings++,
              traffic: () => SyncTraffic(startedAt: DateTime.now()),
              join: (paired) async {
                attempts++;
                if (access != LanAccess.granted) {
                  throw LanPermissionDenied(
                    blocked: access == LanAccess.blocked,
                  );
                }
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
    }

    testWidgets('says what will be asked, then keeps the invitation', (
      tester,
    ) async {
      access = LanAccess.denied;
      await open(tester, phoneHost: true);
      final hint = find.text(
        'Android will ask about nearby devices. Trayzero uses this to reach '
        'the other device over Wi-Fi.',
      );
      expect(hint, findsOneWidget);
      expect(attempts, 0);
      await tester.tap(find.text('Pair and sync'));
      await tester.pumpAndSettle();
      expect(find.text('Allow access to sync'), findsOneWidget);
      expect(hint, findsOneWidget);
      expect(find.text('Scan a new code'), findsNothing);

      access = LanAccess.blocked; // Refused again.
      await tester.tap(find.text('Allow access'));
      await tester.pumpAndSettle();
      expect(
        find.text('Turn on Nearby devices for Trayzero in Settings.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Open settings'));
      await tester.pumpAndSettle();
      expect((settings, attempts), (1, 2));

      // Back without allowing it: nothing happens.
      _leaveAndReturn(tester);
      await tester.pumpAndSettle();
      expect(attempts, 2);
      access = LanAccess.granted;
      _leaveAndReturn(tester);
      await tester.pumpAndSettle();
      expect(attempts, 3);
      expect(find.text('Your lists are in sync'), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(scanAgain, isFalse);
    });

    testWidgets('says nothing about it when access is there', (tester) async {
      access = LanAccess.granted;
      await open(tester);
      expect(find.textContaining('nearby devices'), findsNothing);
    });
  });

  testWidgets('pairing without Wi-Fi offers its settings and a retry', (
    tester,
  ) async {
    final env = await TestEnv.create();
    addTearDown(env.dispose);
    var settings = 0;
    var attempts = 0;
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showLanJoin(
            context,
            invitation: _invitation(),
            access: () async => LanAccess.granted,
            openWifiSettings: () => settings++,
            join: (_) async {
              attempts++;
              throw const LanNoWifi();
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
    expect(find.text('Connect to Wi-Fi to sync'), findsOneWidget);
    await tester.tap(find.text('Open Wi-Fi settings'));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect((settings, attempts), (1, 2));
  });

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

  testWidgets('a code that ends early is replaced without a tap', (
    tester,
  ) async {
    final env = await TestEnv.create();
    addTearDown(env.dispose);
    final first = _invitation(phoneHost: true);
    final next = LanPairingCode(
      endpoint: Uri.parse('https://192.168.1.20:8787'),
      alternates: [Uri.parse('https://10.120.4.1:8787')],
      fingerprint: 'a' * 64,
      hostId: '${phoneLanHostPrefix}1',
      token: 'c' * 43,
    ).encode();
    final ended = <String>{};
    var refreshes = 0;
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showLanPairingCode(
            context,
            code: first,
            status: (code) async => (
              expiresAt: ended.contains(code)
                  ? null
                  : DateTime.now().add(const Duration(minutes: 2)),
              peer: null,
              traffic: null,
            ),
            refreshCode: () async {
              refreshes++;
              return next;
            },
            cancelCode: (code) async {},
          ),
          child: const Text('Open'),
        ),
      ),
      env: env,
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Scan with your mobile device'), findsOne);

    // The phone turned its hotspot on: the code it showed no longer fits.
    ended.add(first);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(refreshes, 1);
    expect(find.text('Pairing code expired'), findsNothing);
    expect(find.text('Scan with your mobile device'), findsOne);

    // Only once per code: a host that keeps failing isn't asked again and
    // again.
    ended.add(next);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(refreshes, 2);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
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

  testWidgets('a device with data says where the backup goes, then what '
      'joining did', (tester) async {
    final env = await TestEnv.create();
    addTearDown(env.dispose);
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showLanJoin(
            context,
            backupNote: 'The backup goes to your backup folder “Backups”.',
            traffic: () => SyncTraffic(startedAt: DateTime.now()),
            outcome: () => (
              counts: const JoinCounts(added: 3, replaced: 0),
              backup: const BackupInFolder('Backups'),
            ),
            join: (onPaired) async {
              onPaired();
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
    expect(
      find.textContaining('A backup of this device is saved first.'),
      findsOne,
    );
    expect(
      find.text('The backup goes to your backup folder “Backups”.'),
      findsOne,
    );
    await tester.tap(find.text('Pair and sync'));
    await tester.pumpAndSettle();
    expect(find.text('Your lists are in sync'), findsOne);
    expect(
      find.text(
        "3 items from this device were added to your other devices' lists.",
      ),
      findsOne,
    );
    // Nothing differed: that line is left out.
    expect(find.textContaining('their copy'), findsNothing);
    expect(
      find.textContaining(
        'A backup from before joining is in your backup folder “Backups”',
      ),
      findsOne,
    );
  });

  testWidgets('the backup comes before connecting, and one not saved can '
      'be tried again with the same code', (tester) async {
    final env = await TestEnv.create();
    addTearDown(env.dispose);
    final steps = <String>[];
    Completer<void>? saving;
    var saved = false;
    bool? scanAgain;
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => scanAgain = await showLanJoin(
            context,
            backupNote: 'Trayzero opens the share sheet.',
            backUp: () async {
              steps.add('backup');
              saving = Completer<void>();
              await saving!.future;
              if (!saved) throw const BackupNotSaved();
            },
            join: (onPaired) async {
              steps.add('join');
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
    await tester.pump();
    // While the share sheet is up: not "Connecting", nothing sent yet.
    expect(find.text('Saving a backup first…'), findsOne);
    expect(find.text('Trayzero opens the share sheet.'), findsOne);
    expect(find.text('Connecting to the other device…'), findsNothing);
    expect(steps, ['backup']);

    saving!.complete();
    await tester.pumpAndSettle();
    expect(steps, ['backup'], reason: 'nothing reaches the host');
    expect(
      find.text("The backup wasn't saved, so nothing was changed."),
      findsOne,
    );
    expect(find.text('Couldn’t connect to the other device'), findsNothing);
    expect(find.text('Scan a new code'), findsNothing);

    saved = true;
    await tester.tap(find.text('Try again'));
    await tester.pump();
    saving!.complete();
    await tester.pumpAndSettle();
    expect(steps, ['backup', 'backup', 'join']);
    expect(scanAgain, isFalse);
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
