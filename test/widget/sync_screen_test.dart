import 'dart:math';

import 'package:cleartray/application/sync/sync_controller.dart';
import 'package:cleartray/application/sync/request_to_join.dart';
import 'package:cleartray/application/sync/lan_sync.dart';
import 'package:cleartray/application/sync/sync_providers.dart';
import 'package:cleartray/core/app_updates.dart';
import 'package:cleartray/core/folder_backup.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/core/backup_files.dart';
import 'package:cleartray/core/secret_store.dart';
import 'package:cleartray/core/sync_location.dart';
import 'package:cleartray/data/providers.dart';
import 'package:cleartray/data/sync/sync_store.dart';
import 'package:cleartray/domain/sync/lan_pairing_code.dart';
import 'package:cleartray/domain/sync/sync_key.dart';
import 'package:cleartray/features/settings/settings_screen.dart';
import 'package:cleartray/features/sync/lan_sync_widgets.dart';
import 'package:cleartray/features/sync/sync_key_qr.dart';
import 'package:cleartray/features/sync/sync_key_scan_screen.dart';
import 'package:cleartray/features/sync/sync_screen.dart';
import 'package:cleartray/infrastructure/sync/lan_bluetooth.dart';
import 'package:cleartray/infrastructure/sync/lan_sync_locations.dart';
import 'package:cleartray/infrastructure/uuid_id_generator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/backup_files_fake.dart';
import '../support/folder_backup_fake.dart';
import '../support/harness.dart';
import '../support/sync_sim.dart';

/// The Sync page on one device ("this phone", the test app), with others
/// simulated on the same in-memory folder.
void main() {
  late TestEnv env;
  late SimSpace space;
  late MemorySecretStore secrets;
  late MemorySyncLocations locations;

  setUp(() async {
    env = await TestEnv.create(now: DateTime.utc(2026, 12, 6, 9));
    space = SimSpace();
    secrets = MemorySecretStore();
    locations = MemorySyncLocations({SimDevice.location.handle: space.storage})
      ..chosen = SimDevice.location;
  });
  tearDown(() async {
    await space.close();
    await env.dispose();
  });

  /// Lets database and crypto work finish between frames. Bounded pumps:
  /// a busy button's spinner never settles.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Scrolls the page until [finder] is on screen, not only built.
  Future<void> reveal(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(finder);
    await tester.pump();
  }

  Future<void> openFolderOptions(WidgetTester tester) async {
    final sharedFolder = find.text('Use a shared folder');
    if (find.text('Choose sync folder').evaluate().isEmpty) {
      await reveal(tester, sharedFolder);
      await tester.tap(sharedFolder);
      await settle(tester);
    }
    await reveal(tester, find.text('Choose sync folder'));
  }

  Future<ProviderContainer> pumpScreen(
    WidgetTester tester, {
    Size size = const Size(800, 2400),
    List<Override> overrides = const [],
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpApp(
      tester,
      const SyncScreen(),
      env: env,
      extraOverrides: [
        secretStoreProvider.overrideWithValue(secrets),
        syncLocationsProvider.overrideWithValue(locations),
        lanSyncLocationsProvider.overrideWithValue(
          LanSyncLocations(
            folders: locations,
            secrets: secrets,
            bluetooth: const _NoBluetooth(),
          ),
        ),
        idGeneratorProvider.overrideWithValue(const UuidIdGenerator()),
        ...overrides,
      ],
    );
    await settle(tester);
    return ProviderScope.containerOf(tester.element(find.byType(SyncScreen)));
  }

  testWidgets('Linux offers hosting and still starts shared-folder sync', (
    tester,
  ) async {
    final container = await pumpScreen(tester);
    expect(find.text('Pair a mobile device'), findsOneWidget);
    expect(find.textContaining('allow TCP port 43871'), findsOneWidget);
    expect(find.textContaining('Mac'), findsNothing);
    expect(find.textContaining('Bluetooth'), findsNothing);
    expect(find.text('Use a shared folder'), findsNothing);
    expect(find.byIcon(Icons.qr_code_scanner), findsNothing);
    final name = find.text("This device's name");
    await reveal(tester, name);
    await tester.tap(name);
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'Ubuntu laptop');
    await tester.tap(find.text('Choose sync folder'));
    await settle(tester);
    await tester.tap(find.text('Start syncing'));
    await settle(tester);
    expect(find.byType(SyncKeyQr), findsOneWidget);
    await tester.tap(find.text('Done'));
    await settle(tester);
    expect(
      container.read(syncControllerProvider).membership?.deviceName,
      'Ubuntu laptop',
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('starts a sync in an empty folder and offers the key', (
    tester,
  ) async {
    final container = await pumpScreen(tester);
    expect(find.text('Use a shared folder'), findsOneWidget);
    final name = find.text("This device's name");
    await reveal(tester, name);
    await tester.tap(name);
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'Work phone');

    await openFolderOptions(tester);
    await tester.tap(find.text('Choose sync folder'));
    await settle(tester);
    expect(find.text('Start syncing here?'), findsOneWidget);
    await tester.tap(find.text('Start syncing'));
    await settle(tester);

    expect(find.textContaining('Save your sync key'), findsOneWidget);
    expect(find.textContaining('TZ1-'), findsOneWidget);
    expect(find.byType(SyncKeyQr), findsOneWidget);
    await tester.tap(find.text('Done'));
    await settle(tester);

    final status = container.read(syncControllerProvider);
    expect(status.membership?.deviceName, 'Work phone');
    expect(find.text('Stop syncing on this device'), findsOneWidget);
  });

  testWidgets(
    'Wi-Fi pairing and folder setup fit a small phone with large text',
    (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final container = await pumpScreen(
        tester,
        size: const Size(360, 640),
        overrides: [
          lanSyncScannerProvider.overrideWithValue((_) async => 'pairing-code'),
        ],
      );
      expect(find.text('Sync nearby'), findsOneWidget);
      expect(find.text('Show a QR code'), findsOneWidget);
      expect(find.text('Bluetooth fallback'), findsNothing);
      expect(find.text('Choose sync folder'), findsNothing);
      await reveal(tester, find.text('Scan a QR code'));

      await tester.tap(find.text('Scan a QR code'));
      await settle(tester);
      expect(find.text('Pair and sync'), findsOneWidget);
      expect(
        find.textContaining('Keep the lists on both devices'),
        findsOneWidget,
      );

      await tester.tap(find.text('Cancel'));
      await settle(tester);
      expect(container.read(syncControllerProvider).membership, isNull);
      await openFolderOptions(tester);
      expect(find.text('Choose sync folder').hitTestable(), findsOneWidget);
    },
  );

  group('a paired phone that cannot sync', () {
    const channel = MethodChannel('paired_store');
    late List<String> calls;
    late _Client controller;
    String access = 'denied';

    setUp(() {
      calls = [];
      access = 'denied';
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call.method);
            return call.method == 'requestLocalNetwork' ? access : null;
          });
    });
    tearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    Future<void> pumpIssue(
      WidgetTester tester,
      SyncIssue issue, {
      SyncLocation location = _Client.mac,
      LanSyncScanner? scan,
      Size size = const Size(360, 720),
    }) async {
      controller = _Client(env, issue, location);
      await pumpScreen(
        tester,
        size: size,
        overrides: [
          syncControllerProvider.overrideWith((_) => controller),
          lanSyncScannerProvider.overrideWithValue(scan ?? (_) async => null),
        ],
      );
    }

    for (final (hostId, name) in [
      ('linux-host', 'Linux computer'),
      ('host', 'Mac'),
    ]) {
      testWidgets('a host without a name is called "$name"', (tester) async {
        await pumpIssue(
          tester,
          SyncIssue.lanUnavailable,
          location: LanClientLocation(
            hostId: hostId,
            peerId: 'peer',
            fingerprint: 'a' * 64,
            endpoint: null,
          ),
        );
        expect(find.text('Can’t find $name'), findsOneWidget);
      });
    }

    Iterable<String> buttons(WidgetTester tester) => [
      for (final type in [FilledButton, TextButton])
        for (final text in tester.widgetList<Text>(
          find.descendant(
            of: find.descendant(
              of: find.byType(Card).first,
              matching: find.byType(type),
            ),
            matching: find.byType(Text),
          ),
        ))
          text.data!,
    ];

    Future<void> tap(WidgetTester tester, String label) async {
      await tester.tap(find.text(label).hitTestable());
      await settle(tester);
    }

    testWidgets('asks for access, then syncs by itself', (tester) async {
      await pumpIssue(tester, SyncIssue.lanPermission);
      expect(find.text('Allow access to sync with My Mac'), findsOneWidget);
      expect(
        find.text(
          'Android needs your OK before Trayzero can reach My Mac over Wi-Fi.',
        ),
        findsOneWidget,
      );
      expect(
        find.text('Your changes are saved on this device.'),
        findsOneWidget,
      );
      expect(find.textContaining('Last synced'), findsOneWidget);
      expect(buttons(tester), ['Allow access']);
      expect(calls, isEmpty);

      controller.next = SyncIssue.lanPermissionBlocked;
      access = 'blocked';
      await tap(tester, 'Allow access');
      expect(calls, ['requestLocalNetwork']);
      expect(
        find.text('Turn on Nearby devices for Trayzero in Settings.'),
        findsOneWidget,
      );
      expect(buttons(tester), ['Open settings']);
      await tap(tester, 'Open settings');
      expect(env.systemSettings.openCount, 1);

      // main() resumes the controller when the person comes back.
      controller.next = null;
      await controller.resume();
      await settle(tester);
      expect(find.text('Lists synced with My Mac'), findsOneWidget);
      expect(controller.syncs, 2);
    });

    testWidgets('without Wi-Fi it opens the Wi-Fi settings', (tester) async {
      await pumpIssue(tester, SyncIssue.lanNoWifi);
      expect(find.text('Connect to Wi-Fi to sync'), findsOneWidget);
      expect(
        find.textContaining('Use the same Wi-Fi as My Mac.'),
        findsOneWidget,
      );
      expect(buttons(tester), ['Open Wi-Fi settings']);
      await tap(tester, 'Open Wi-Fi settings');
      expect(calls, ['openWifiSettings']);
    });

    testWidgets(
      'an iPhone has no button for Wi-Fi settings',
      (tester) async {
        await pumpIssue(tester, SyncIssue.lanNoWifi);
        expect(buttons(tester), ['Try again']);
        expect(find.textContaining('Android needs'), findsNothing);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );

    testWidgets('a host that does not answer', (tester) async {
      var scans = 0;
      await pumpIssue(
        tester,
        SyncIssue.lanUnavailable,
        scan: (_) async {
          scans++;
          return null;
        },
      );
      expect(find.text('Can’t find My Mac'), findsOneWidget);
      expect(buttons(tester), ['Try again', 'Reconnect with a QR code']);
      await tap(tester, 'Try again');
      expect(controller.syncs, 1);
      await tap(tester, 'Reconnect with a QR code');
      expect(scans, 1);
    });

    testWidgets('looking for it again by itself leaves the card as it was', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpIssue(tester, SyncIssue.lanBluetoothPermission);
      final height = tester.getSize(find.byType(Card).first).height;
      const actions = ['Try again', 'Allow access', 'Reconnect with a QR code'];
      FilledButton tryAgain() => tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Try again'),
      );

      controller.show(running: true);
      await tester.pump();
      expect(find.text('Looking for My Mac…'), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
      expect(find.text('Can’t find My Mac'), findsNothing);
      expect(find.textContaining('This device keeps looking'), findsOneWidget);
      expect(find.textContaining('allow Bluetooth access'), findsOneWidget);
      expect(
        find.text('Your changes are saved on this device.'),
        findsOneWidget,
      );
      expect(find.textContaining('Last synced'), findsOneWidget);
      expect(buttons(tester), actions);
      expect(tryAgain().enabled, isTrue);
      expect(tester.getSize(find.byType(Card).first).height, height);
      // A screen reader is not told about each attempt.
      expect(
        find.bySemanticsLabel(RegExp('Can’t find My Mac')),
        findsOneWidget,
      );

      controller.show(running: true, requested: true);
      await tester.pump();
      expect(
        find.bySemanticsLabel(RegExp('Looking for My Mac…')),
        findsOneWidget,
      );
      expect(buttons(tester), actions);
      expect(tryAgain().enabled, isFalse);
      expect(tester.getSize(find.byType(Card).first).height, height);

      // The host answered.
      controller.show(running: true, looking: false);
      await tester.pump();
      expect(find.text('Syncing…'), findsOneWidget);
      expect(buttons(tester), isEmpty);
      expect(find.textContaining('This device keeps looking'), findsNothing);
      semantics.dispose();
    });

    testWidgets('Bluetooth can be allowed beside repairing Wi-Fi', (
      tester,
    ) async {
      await pumpIssue(tester, SyncIssue.lanBluetoothPermission);
      expect(find.text('Can’t find My Mac'), findsOneWidget);
      expect(find.textContaining('allow Bluetooth access'), findsOneWidget);
      expect(buttons(tester), [
        'Try again',
        'Allow access',
        'Reconnect with a QR code',
      ]);
    });

    testWidgets('Bluetooth that is off can be turned on', (tester) async {
      await pumpIssue(tester, SyncIssue.lanBluetoothOff);
      expect(find.textContaining('turn on Bluetooth'), findsOneWidget);
      await tap(tester, 'Open Bluetooth settings');
      expect(calls, ['openBluetoothSettings']);
    });

    testWidgets('removed on the host', (tester) async {
      await pumpIssue(tester, SyncIssue.lanAccessRevoked);
      expect(find.text('This phone was disconnected'), findsOneWidget);
      expect(
        find.text(
          'It was removed on My Mac. Your lists are still on this phone.',
        ),
        findsOneWidget,
      );
      expect(buttons(tester), ['Pair again']);
    });

    testWidgets('a removed tablet is not called a phone', (tester) async {
      await pumpIssue(
        tester,
        SyncIssue.lanAccessRevoked,
        size: const Size(800, 1200),
      );
      expect(find.text('This device was disconnected'), findsOneWidget);
      expect(find.textContaining('this phone'), findsNothing);
    });

    testWidgets('a hosting phone names its own causes', (tester) async {
      const host = LanHostLocation(hostId: '${phoneLanHostPrefix}1');
      await pumpIssue(tester, SyncIssue.lanPermission, location: host);
      expect(find.text('Allow access to sync'), findsOneWidget);
      expect(buttons(tester), ['Allow access']);
      controller.next = SyncIssue.lanNoWifi;
      await tap(tester, 'Allow access');
      expect(find.textContaining('this device’s hotspot'), findsOneWidget);
      expect(buttons(tester), ['Open Wi-Fi settings']);
    });

    testWidgets(
      'starting to host says what is missing and goes on from there',
      (tester) async {
        await pumpScreen(tester);
        await tap(tester, 'Show a QR code');
        expect(
          find.textContaining(
            'Android needs your OK before your other devices',
          ),
          findsOneWidget,
        );
        access = 'blocked';
        await tap(tester, 'Allow access');
        expect(
          calls.where((call) => call == 'requestLocalNetwork'),
          hasLength(2),
        );
        await tap(tester, 'Open settings');
        expect(env.systemSettings.openCount, 1);

        access = 'granted'; // But there is no Wi-Fi or hotspot address.
        await tap(tester, 'Show a QR code');
        expect(
          find.textContaining('Connect to Wi-Fi, or turn on this device’s'),
          findsOneWidget,
        );
        await tap(tester, 'Open Wi-Fi settings');
        expect(calls.last, 'openWifiSettings');
      },
    );

    testWidgets('back from settings, hosting goes on by itself', (
      tester,
    ) async {
      access = 'blocked';
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call.method);
            return switch (call.method) {
              'requestLocalNetwork' || 'localNetworkAccess' => access,
              _ => null,
            };
          });
      void leaveAndReturn() {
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

      int requests() =>
          calls.where((call) => call == 'requestLocalNetwork').length;
      await pumpScreen(tester);
      await tap(tester, 'Show a QR code');
      const blocked = 'Turn on Nearby devices for Trayzero in Settings.';
      expect(find.text(blocked), findsOneWidget);

      // Coming back for another reason, a pairing link say, starts nothing.
      access = 'granted';
      leaveAndReturn();
      await settle(tester);
      expect(find.text(blocked), findsOneWidget);
      expect(requests(), 1);
      access = 'blocked';

      await tap(tester, 'Open settings');
      expect(requests(), 1);

      // Back without turning it on: nothing is asked or tried.
      leaveAndReturn();
      await settle(tester);
      expect(find.text(blocked), findsOneWidget);
      expect(requests(), 1);

      access = 'granted'; // But there is no Wi-Fi address.
      leaveAndReturn();
      await settle(tester);
      expect(requests(), 2);
      expect(find.text(blocked), findsNothing);
      expect(
        find.text(
          'Connect to Wi-Fi, or turn on this device’s hotspot and join it from the other device.',
        ),
        findsOneWidget,
      );
    });

    for (final (issue, row) in [
      (SyncIssue.lanPermission, 'Needs access'),
      (SyncIssue.lanPermissionBlocked, 'Needs access'),
      (SyncIssue.lanNoWifi, 'Waiting for My Mac'),
    ]) {
      testWidgets('Settings sums up $issue', (tester) async {
        tester.view.physicalSize = const Size(400, 4000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await pumpApp(
          tester,
          const SettingsScreen(),
          env: env,
          extraOverrides: [
            syncControllerProvider.overrideWith(
              (_) => _Client(env, issue, _Client.mac),
            ),
          ],
        );
        await settle(tester);
        expect(find.text(row), findsOneWidget);
      });
    }

    testWidgets('Settings keeps its summary while looking again', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 4000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      controller = _Client(env, SyncIssue.lanUnavailable, _Client.mac);
      await pumpApp(
        tester,
        const SettingsScreen(),
        env: env,
        extraOverrides: [
          syncControllerProvider.overrideWith((_) => controller),
        ],
      );
      await settle(tester);
      controller.show(running: true);
      await tester.pump();
      expect(find.text('Waiting for My Mac'), findsOneWidget);
      controller.show(running: true, looking: false);
      await tester.pump();
      expect(find.text('Syncing…'), findsOneWidget);
    });

    for (final (hostId, cause) in [
      ('other', 'That code is from another device'),
      ('mac', 'This phone was disconnected'),
    ]) {
      testWidgets('a scan to reconnect says: $cause', (tester) async {
        await tester.runAsync(
          () => SyncStore(env.db).enable(
            deviceId: 'device',
            spaceId: 'space',
            deviceName: 'My Android',
            location: _Client.mac,
          ),
        );
        final code = LanPairingCode(
          endpoint: null,
          fingerprint: _Client.mac.fingerprint,
          hostId: hostId,
          token: 'b' * 43,
        ).encode();
        await pumpIssue(
          tester,
          SyncIssue.lanUnavailable,
          scan: (_) async => code,
        );
        if (hostId == 'mac') {
          // This phone's key is there, but its credential is gone.
          await tester.runAsync(
            () =>
                ProviderScope.containerOf(
                      tester.element(find.byType(SyncScreen)),
                    )
                    .read(syncKeyringProvider)
                    .write('space', SyncKey.generate(Random(1))),
          );
        }
        await tap(tester, 'Reconnect with a QR code');
        expect(find.text(cause), findsOneWidget);
        expect(controller.syncs, 0);
        controller.show(running: true);
        await tester.pump();
        expect(find.text(cause), findsOneWidget);

        // A sync that runs by itself and fails as before leaves it there.
        await controller.syncNow();
        await settle(tester);
        expect(find.text(cause), findsOneWidget);
        controller.next = null;
        await controller.syncNow();
        await settle(tester);
        expect(find.text(cause), findsNothing);
      });
    }

    testWidgets('fits a small phone at twice the text size', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final issue in [
        SyncIssue.lanPermission,
        SyncIssue.lanBluetoothPermission,
      ]) {
        await pumpIssue(tester, issue, size: const Size(320, 568));
        await tester.pumpWidget(const SizedBox());
      }
    });
  });

  testWidgets('a newer format on another device offers Check for updates', (
    tester,
  ) async {
    var checks = 0;
    await pumpScreen(
      tester,
      overrides: [
        syncControllerProvider.overrideWith((_) => _NewerFormat(env)),
        updateOsProvider.overrideWithValue(UpdateOs.windows),
        updateFeedProvider.overrideWithValue(_CountingFeed(() => checks++)),
      ],
    );
    expect(
      find.text(
        'Another device uses a newer Trayzero. Update Trayzero on this '
        'device first.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('sync_check_updates')));
    await settle(tester);
    expect(checks, 1);
    expect(find.text('You’re up to date'), findsOneWidget);
  });

  testWidgets('phones show no update check for a newer format', (tester) async {
    await pumpScreen(
      tester,
      overrides: [
        syncControllerProvider.overrideWith((_) => _NewerFormat(env)),
        updateOsProvider.overrideWithValue(null),
      ],
    );
    expect(find.byKey(const ValueKey('sync_check_updates')), findsNothing);
  });

  testWidgets('joins with the sync key', (tester) async {
    final other = await space.device('laptop');
    addTearDown(other.close);
    final container = await pumpScreen(tester);

    await openFolderOptions(tester);
    await tester.tap(find.text('Choose sync folder'));
    await settle(tester);
    expect(find.text('Join your devices'), findsOneWidget);
    await tester.tap(find.text('Use a sync key instead'));
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(TextField, 'Sync key'),
      space.key!.text,
    );
    await tester.tap(find.text('Join'));
    await settle(tester);

    expect(container.read(syncControllerProvider).membership, isNotNull);
    expect(find.text('Stop syncing on this device'), findsOneWidget);
  });

  testWidgets('joins by scanning the key as a QR code', (tester) async {
    final other = await space.device('laptop');
    addTearDown(other.close);
    final container = await pumpScreen(
      tester,
      overrides: [
        syncKeyScannerProvider.overrideWithValue((_) async => space.key),
      ],
    );

    await openFolderOptions(tester);
    await tester.tap(find.text('Choose sync folder'));
    await settle(tester);
    await tester.tap(find.text('Use a sync key instead'));
    await settle(tester);
    await tester.tap(find.text('Scan QR code'));
    await settle(tester);

    expect(container.read(syncControllerProvider).membership, isNotNull);
    expect(find.text('Stop syncing on this device'), findsOneWidget);
  });

  testWidgets('a scan that finds no key leaves the dialog as it was', (
    tester,
  ) async {
    final other = await space.device('laptop');
    addTearDown(other.close);
    final container = await pumpScreen(
      tester,
      overrides: [syncKeyScannerProvider.overrideWithValue((_) async => null)],
    );
    await openFolderOptions(tester);
    await tester.tap(find.text('Choose sync folder'));
    await settle(tester);
    await tester.tap(find.text('Use a sync key instead'));
    await settle(tester);
    await tester.tap(find.text('Scan QR code'));
    await settle(tester);
    expect(find.widgetWithText(TextField, 'Sync key'), findsOneWidget);
    expect(container.read(syncControllerProvider).membership, isNull);
  });

  testWidgets('a scanned key of another space is refused like a typed one', (
    tester,
  ) async {
    final other = await space.device('laptop');
    addTearDown(other.close);
    final wrong = SyncKey.generate(Random(3));
    await pumpScreen(
      tester,
      overrides: [syncKeyScannerProvider.overrideWithValue((_) async => wrong)],
    );
    await openFolderOptions(tester);
    await tester.tap(find.text('Choose sync folder'));
    await settle(tester);
    await tester.tap(find.text('Use a sync key instead'));
    await settle(tester);
    await tester.tap(find.text('Scan QR code'));
    await settle(tester);
    expect(find.textContaining("doesn't open the sync"), findsOneWidget);
  });

  testWidgets('without a camera the key is typed', (tester) async {
    final other = await space.device('laptop');
    addTearDown(other.close);
    await pumpScreen(
      tester,
      overrides: [syncKeyScannerProvider.overrideWithValue(null)],
    );
    await openFolderOptions(tester);
    await tester.tap(find.text('Choose sync folder'));
    await settle(tester);
    await tester.tap(find.text('Use a sync key instead'));
    await settle(tester);
    expect(find.text('Scan QR code'), findsNothing);
    expect(find.widgetWithText(TextField, 'Sync key'), findsOneWidget);
  });

  group('a device that holds data of its own', () {
    late SimDevice laptop;

    /// This phone holds an item; the laptop's space holds another.
    Future<ProviderContainer> pumpWithData(
      WidgetTester tester, {
      List<Override> overrides = const [],
      Size size = const Size(800, 2400),
    }) async {
      laptop = await space.device('laptop');
      addTearDown(laptop.close);
      await ItemRepository(laptop.db, laptop.clock).upsert(
        Item(
          id: 'laptop-item',
          title: 'From the laptop',
          status: ItemStatus.nextAction,
          createdAt: DateTime.utc(2026, 12, 1),
          updatedAt: DateTime.utc(2026, 12, 1),
        ),
      );
      await tester.runAsync(laptop.sync);
      await ItemRepository(env.db, env.clock).upsert(
        Item(
          id: 'phone-item',
          title: 'From this phone',
          status: ItemStatus.nextAction,
          createdAt: DateTime.utc(2026, 12, 1),
          updatedAt: DateTime.utc(2026, 12, 1),
        ),
      );
      return pumpScreen(tester, overrides: overrides, size: size);
    }

    Future<List<String>> phoneTitles() async => [
      for (final row
          in await env.db
              .customSelect('SELECT title FROM items ORDER BY title')
              .get())
        row.read<String>('title'),
    ];

    Future<void> chooseFolderAndKey(WidgetTester tester) async {
      await openFolderOptions(tester);
      await tester.tap(find.text('Choose sync folder'));
      await settle(tester);
    }

    Future<void> typeKey(WidgetTester tester) async {
      await tester.tap(find.text('Use a sync key instead'));
      await settle(tester);
      await tester.enterText(
        find.widgetWithText(TextField, 'Sync key'),
        space.key!.text,
      );
      await tester.tap(find.text('Join'));
      await settle(tester);
    }

    testWidgets('asks first, and merges unless told otherwise, after a '
        'backup; then says what joining did', (tester) async {
      final folders = MemoryFolderBackupFiles();
      final preferences = MemoryFolderBackupPreferences()
        ..settings = const FolderBackupSettings(
          folder: BackupFolder(handle: 'h', label: 'Phone backups'),
          enabled: true,
        );
      await pumpWithData(
        tester,
        overrides: [
          folderBackupFilesProvider.overrideWithValue(folders),
          folderBackupPreferencesProvider.overrideWithValue(preferences),
        ],
      );
      // An item both have, changed on the phone while it was not syncing.
      await ItemRepository(env.db, env.clock).upsert(
        Item(
          id: 'laptop-item',
          title: 'Edited on this phone',
          status: ItemStatus.nextAction,
          createdAt: DateTime.utc(2026, 12, 1),
          updatedAt: DateTime.utc(2026, 12, 1),
        ),
      );
      await chooseFolderAndKey(tester);
      expect(find.textContaining('already has lists of its own'), findsOne);
      expect(find.text('Merge'), findsOneWidget);
      expect(
        find.textContaining('stay separate. A backup is saved first.'),
        findsOne,
      );
      expect(
        find.text('The backup goes to your backup folder “Phone backups”.'),
        findsOne,
      );
      await tester.tap(find.text('Next'));
      await settle(tester);
      expect(find.text('Join your devices'), findsOneWidget);
      expect(find.text('Replace this device\'s data?'), findsNothing);
      expect(folders.snapshots, isEmpty, reason: 'nothing before the key');
      await typeKey(tester);
      await settle(tester);

      expect(folders.snapshots, hasLength(1));
      expect(folders.snapshots.single, contains('Edited on this phone'));
      expect(find.text('This device now syncs with your others.'), findsOne);
      expect(
        find.text(
          "1 item from this device was added to your other devices' lists.",
        ),
        findsOne,
      );
      expect(
        find.text(
          '1 item here was different on your other devices, so it now has '
          'their copy.',
        ),
        findsOne,
      );
      expect(
        find.textContaining(
          'A backup from before joining is in your backup folder '
          '“Phone backups”',
        ),
        findsOne,
      );
      expect(await phoneTitles(), ['From the laptop', 'From this phone']);

      await tester.tap(find.text('Done'));
      await settle(tester);
      expect(find.text('Stop syncing on this device'), findsOneWidget);
    });

    testWidgets('a Merge backup not saved stops the join; saved, it goes on', (
      tester,
    ) async {
      final files = MemoryBackupFiles()..shareCompletes = false;
      final container = await pumpWithData(
        tester,
        overrides: [backupFilesProvider.overrideWithValue(files)],
      );
      await chooseFolderAndKey(tester);
      expect(find.textContaining('opens the share sheet'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await settle(tester);
      await typeKey(tester);

      expect(
        find.text("The backup wasn't saved, so nothing was changed."),
        findsOne,
      );
      expect(await phoneTitles(), ['From this phone']);
      expect(container.read(syncControllerProvider).membership, isNull);

      files.shareCompletes = true;
      await tester.tap(find.text('Join'));
      await settle(tester);
      expect(find.text('Is the backup saved?'), findsOneWidget);
      expect(
        find.text(
          'The share sheet cannot tell whether the file was kept. Only '
          'continue if you saved the backup and can open it again.',
        ),
        findsOne,
      );
      await tester.tap(find.text("Yes, it's saved"));
      await settle(tester);
      await settle(tester);
      expect(files.shared, hasLength(2));
      expect(await phoneTitles(), ['From the laptop', 'From this phone']);
      expect(
        find.text(
          "1 item from this device was added to your other devices' lists.",
        ),
        findsOne,
      );
      expect(find.textContaining('now has their copy'), findsNothing);
      expect(
        find.textContaining('Keep the backup you saved before joining'),
        findsOne,
      );
    });

    testWidgets('a new pairing code goes on with the backup already saved', (
      tester,
    ) async {
      final files = MemoryBackupFiles()..shareCompletes = true;
      final container = await pumpWithData(
        tester,
        overrides: [
          backupFilesProvider.overrideWithValue(files),
          // No code this device can use, so each join fails after the backup.
          lanSyncScannerProvider.overrideWithValue((_) async => 'expired'),
        ],
      );
      Future<void> tap(String text) async {
        await tester.ensureVisible(find.text(text));
        await tester.tap(find.text(text));
        await settle(tester);
      }

      await tap('Scan a QR code');
      expect(find.textContaining('opens the share sheet'), findsOne);
      await tap('Pair and sync');
      await tap("Yes, it's saved");
      expect(files.shared, hasLength(1));

      await tap('Scan a new code');
      expect(find.textContaining('opens the share sheet'), findsNothing);
      expect(find.textContaining('is still up to date'), findsOne);
      await tap('Pair and sync');
      expect(find.text('Is the backup saved?'), findsNothing);
      expect(files.shared, hasLength(1));

      // Anything new here is not in that backup: it is asked for again.
      await tester.runAsync(
        () => container
            .read(itemRepositoryProvider)
            .upsert(anItem(id: 'late', title: 'Added meanwhile')),
      );
      await tap('Scan a new code');
      expect(find.textContaining('opens the share sheet'), findsOne);
      await tap('Pair and sync');
      await tap("Yes, it's saved");
      expect(files.shared, hasLength(2));
    });

    testWidgets('replacing is confirmed, backed up to the folder, and told', (
      tester,
    ) async {
      final folders = MemoryFolderBackupFiles();
      final preferences = MemoryFolderBackupPreferences()
        ..settings = const FolderBackupSettings(
          folder: BackupFolder(handle: 'h', label: 'Phone backups'),
          enabled: true,
        );
      await pumpWithData(
        tester,
        overrides: [
          folderBackupFilesProvider.overrideWithValue(folders),
          folderBackupPreferencesProvider.overrideWithValue(preferences),
        ],
      );
      await chooseFolderAndKey(tester);
      await tester.tap(find.text("Replace this device's data"));
      await tester.pump();
      await tester.tap(find.text('Next'));
      await settle(tester);

      expect(find.text("Replace this device's data?"), findsOneWidget);
      expect(find.textContaining('“Phone backups”'), findsOneWidget);
      // Cancelling changes nothing and keeps the choice.
      await tester.tap(find.text('Cancel'));
      await settle(tester);
      expect(find.textContaining('already has lists of its own'), findsOne);
      expect(folders.snapshots, isEmpty);

      await tester.tap(find.text('Next'));
      await settle(tester);
      await tester.tap(find.text('Back up and replace'));
      await settle(tester);
      await typeKey(tester);

      expect(folders.snapshots, hasLength(1));
      expect(folders.snapshots.single, contains('From this phone'));
      expect(await phoneTitles(), ['From the laptop']);
      expect(
        find.textContaining('backed up in your backup folder “Phone backups”'),
        findsOneWidget,
      );
      await tester.tap(find.text('Done'));
      await settle(tester);
      expect(find.text('Stop syncing on this device'), findsOneWidget);
    });

    testWidgets('a share sheet closed without saving changes nothing', (
      tester,
    ) async {
      final files = MemoryBackupFiles()..shareCompletes = false;
      final container = await pumpWithData(
        tester,
        overrides: [backupFilesProvider.overrideWithValue(files)],
      );
      await chooseFolderAndKey(tester);
      await tester.tap(find.text("Replace this device's data"));
      await tester.pump();
      await tester.tap(find.text('Next'));
      await settle(tester);
      expect(find.textContaining('opens the share sheet'), findsOneWidget);
      await tester.tap(find.text('Back up and replace'));
      await settle(tester);
      await typeKey(tester);

      expect(
        find.text("The backup wasn't saved, so nothing was changed."),
        findsOne,
      );
      expect(await phoneTitles(), ['From this phone']);
      expect(container.read(syncControllerProvider).membership, isNull);

      // Saving it this time goes through.
      files.shareCompletes = true;
      await tester.tap(find.text('Join'));
      await settle(tester);
      await tester.tap(find.text("Yes, it's saved"));
      await settle(tester);
      expect(files.shared, hasLength(2));
      expect(await phoneTitles(), ['From the laptop']);
      expect(find.textContaining('Keep the backup you just saved'), findsOne);
    });

    testWidgets('a shared backup the person did not keep changes nothing', (
      tester,
    ) async {
      // The share sheet reports success for any target, even one that
      // discards the file: only the person knows.
      final files = MemoryBackupFiles()..shareCompletes = true;
      final container = await pumpWithData(
        tester,
        overrides: [backupFilesProvider.overrideWithValue(files)],
      );
      await chooseFolderAndKey(tester);
      await tester.tap(find.text("Replace this device's data"));
      await tester.pump();
      await tester.tap(find.text('Next'));
      await settle(tester);
      await tester.tap(find.text('Back up and replace'));
      await settle(tester);
      await typeKey(tester);

      expect(find.text('Is the backup saved?'), findsOneWidget);
      await tester.tap(find.text('Not saved'));
      await settle(tester);

      expect(
        find.text("The backup wasn't saved, so nothing was changed."),
        findsOne,
      );
      expect(await phoneTitles(), ['From this phone']);
      expect(container.read(syncControllerProvider).membership, isNull);
    });

    testWidgets('fits a small phone at twice the text size', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpWithData(
        tester,
        size: const Size(360, 640),
        overrides: [
          backupFilesProvider.overrideWithValue(
            MemoryBackupFiles()..shareCompletes = true,
          ),
        ],
      );
      await openFolderOptions(tester);
      await tester.tap(find.text('Choose sync folder'));
      await settle(tester);
      await reveal(tester, find.text("Replace this device's data"));
      await tester.tap(find.text("Replace this device's data"));
      await tester.pump();
      await reveal(tester, find.text('Next'));
      await tester.tap(find.text('Next'));
      await settle(tester);
      expect(find.text("Replace this device's data?"), findsOneWidget);
      await tester.tap(find.text('Back up and replace'));
      await settle(tester);
      await reveal(tester, find.text('Use a sync key instead'));
      await tester.tap(find.text('Use a sync key instead'));
      await settle(tester);
      await tester.enterText(
        find.widgetWithText(TextField, 'Sync key'),
        space.key!.text,
      );
      await tester.tap(find.text('Join'));
      await settle(tester);
      // Overflows fail the test on their own.
      expect(find.text('Is the backup saved?'), findsOneWidget);
      await tester.tap(find.text("Yes, it's saved"));
      await settle(tester);
      await reveal(tester, find.textContaining('Keep the backup'));
    });
  });

  testWidgets('a typo in the key is caught before trying it', (tester) async {
    final other = await space.device('laptop');
    addTearDown(other.close);
    await pumpScreen(tester);
    await openFolderOptions(tester);
    await tester.tap(find.text('Choose sync folder'));
    await settle(tester);
    await tester.tap(find.text('Use a sync key instead'));
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(TextField, 'Sync key'),
      'TZ1-NOTAKEY',
    );
    await tester.tap(find.text('Join'));
    await settle(tester);
    expect(find.textContaining("isn't a Trayzero sync key"), findsOneWidget);
  });

  testWidgets('approves another device after comparing codes', (tester) async {
    await pumpScreen(tester);
    await openFolderOptions(tester);
    await tester.tap(find.text('Choose sync folder'));
    await settle(tester);
    await tester.tap(find.text('Start syncing'));
    await settle(tester);
    await tester.tap(find.text('Done'));
    await settle(tester);

    final newcomer = SimDevice('tablet', space.storage);
    addTearDown(newcomer.close);
    late JoinRequest request;
    await tester.runAsync(() async => request = await newcomer.requestToJoin());
    await tester.pump(const Duration(seconds: 6)); // The page looks again.
    await settle(tester);
    expect(find.text('“tablet” wants to join'), findsOneWidget);

    await tester.tap(find.text('Review'));
    await settle(tester);
    expect(find.text('Approve'), findsNothing); // No code to compare yet.
    late JoinProgress progress;
    await tester.runAsync(() async => progress = await request.poll());
    final code = (progress as ConfirmCodeOnMember).code;
    await tester.pump(const Duration(seconds: 3));
    await settle(tester);
    expect(find.text(code), findsOneWidget);

    await tester.tap(find.text('Approve'));
    await settle(tester);
    expect(find.text('“tablet” can now sync.'), findsOneWidget);
    await tester.runAsync(() async => progress = await request.poll());
    expect(progress, isA<JoinedSpaceNow>());
    await tester.tap(find.text('Done'));
    await settle(tester);
  });

  testWidgets('renames this device', (tester) async {
    final container = await pumpScreen(tester);
    await openFolderOptions(tester);
    await tester.tap(find.text('Choose sync folder'));
    await settle(tester);
    await tester.tap(find.text('Start syncing'));
    await settle(tester);
    await tester.tap(find.text('Done'));
    await settle(tester);

    await tester.tap(find.text("This device's name"));
    await settle(tester);
    expect(find.text('Rename this device'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    expect(
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Save')),
      isA<FilledButton>().having((b) => b.onPressed, 'onPressed', isNull),
    );
    await tester.enterText(find.byType(TextField), ' Kitchen tablet ');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await settle(tester);

    expect(
      container.read(syncControllerProvider).membership?.deviceName,
      'Kitchen tablet',
    );
    expect(find.text('Kitchen tablet'), findsWidgets);
    expect(find.text('Rename this device'), findsNothing);
  });

  testWidgets('stops syncing on this device', (tester) async {
    final container = await pumpScreen(tester);
    await openFolderOptions(tester);
    await tester.tap(find.text('Choose sync folder'));
    await settle(tester);
    await tester.tap(find.text('Start syncing'));
    await settle(tester);
    await tester.tap(find.text('Done'));
    await settle(tester);

    await tester.tap(find.text('Stop syncing on this device'));
    await settle(tester);
    await tester.tap(find.text('Stop syncing'));
    await settle(tester);
    expect(container.read(syncControllerProvider).membership, isNull);
    expect(find.text('Use a shared folder'), findsOneWidget);
    expect(locations.released, [isA<FolderLocation>()]);
  });

  testWidgets('fits a small phone at twice the text size', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final other = await space.device('laptop');
    addTearDown(other.close);
    await tester.runAsync(other.sync);
    await pumpScreen(tester, size: const Size(360, 640));
    await openFolderOptions(tester);
    await tester.tap(find.text('Choose sync folder'));
    await settle(tester);
    await reveal(tester, find.text('Use a sync key instead'));
    await tester.tap(find.text('Use a sync key instead'));
    await settle(tester);
    expect(find.text('Scan QR code'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Sync key'),
      space.key!.text,
    );
    await tester.tap(find.text('Join'));
    await settle(tester);
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);
    await reveal(tester, find.text("This device's name"));
    await tester.tap(find.text("This device's name"));
    await settle(tester);
    expect(find.text('Rename this device'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    await reveal(tester, find.text('Show sync key'));
    await tester.tap(find.text('Show sync key'));
    await settle(tester);
    expect(find.textContaining('TZ1-'), findsOneWidget);
    // Overflows fail the test on their own.
  });
}

/// A phone paired with a Mac. Each sync ends with [next].
class _Client extends SyncController {
  _Client(TestEnv env, SyncIssue issue, SyncLocation location)
    : next = issue,
      super(
        store: SyncStore(env.db),
        run: () => throw StateError('No sync scheduled in this test'),
        leave: () async {},
        clock: env.clock,
        localChanges: const Stream.empty(),
      ) {
    state = SyncStatus(
      loaded: true,
      membership: SyncMembership(
        spaceId: 'space',
        deviceId: 'device',
        deviceName: 'My Android',
        location: location,
      ),
      issue: issue,
      pendingLocalChanges: true,
      lastSuccess: DateTime.utc(2026, 12, 5),
    );
  }

  static const mac = LanClientLocation(
    hostId: 'mac',
    peerId: 'peer',
    fingerprint:
        'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
    endpoint: null,
    hostName: 'My Mac',
  );

  SyncIssue? next;
  int syncs = 0;

  void show({required bool running, bool requested = false, bool? looking}) =>
      state = state.copyWith(
        running: running,
        requested: requested,
        looking: looking ?? running,
      );

  @override
  Future<void> resume() => syncNow();

  @override
  Future<void> refresh() async {}

  @override
  Future<void> syncNow() async {
    syncs++;
    state = state.copyWith(running: true);
    await Future<void>.value();
    state = state.copyWith(running: false, issue: () => next);
  }
}

class _NoBluetooth extends LanBluetooth {
  const _NoBluetooth();

  @override
  Future<Uri> connect(String hostId) async => throw const LanHostUnavailable();
}

class _NewerFormat extends SyncController {
  _NewerFormat(TestEnv env)
    : super(
        store: SyncStore(env.db),
        run: () => throw StateError('No sync scheduled in this test'),
        leave: () async {},
        clock: env.clock,
        localChanges: const Stream.empty(),
      ) {
    state = const SyncStatus(
      loaded: true,
      membership: SyncMembership(
        spaceId: 'space',
        deviceId: 'device',
        deviceName: 'My PC',
        location: FolderLocation(handle: 'folder', label: 'Sync'),
      ),
      issue: SyncIssue.newerFormat,
    );
  }

  @override
  Future<void> refresh() async {}
}

class _CountingFeed implements UpdateFeed {
  _CountingFeed(this.onCheck);
  final void Function() onCheck;

  @override
  Future<List<AppRelease>> releases(UpdateOs os) async {
    onCheck();
    return const [];
  }
}
