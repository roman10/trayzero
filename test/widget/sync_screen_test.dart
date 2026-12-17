import 'dart:math';

import 'package:cleartray/application/sync/sync_controller.dart';
import 'package:cleartray/application/sync/request_to_join.dart';
import 'package:cleartray/core/app_updates.dart';
import 'package:cleartray/core/folder_backup.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/core/backup_files.dart';
import 'package:cleartray/core/secret_store.dart';
import 'package:cleartray/core/sync_location.dart';
import 'package:cleartray/data/sync/sync_store.dart';
import 'package:cleartray/domain/sync/sync_key.dart';
import 'package:cleartray/features/sync/lan_sync_widgets.dart';
import 'package:cleartray/features/sync/sync_key_qr.dart';
import 'package:cleartray/features/sync/sync_key_scan_screen.dart';
import 'package:cleartray/features/sync/sync_screen.dart';
import 'package:cleartray/infrastructure/uuid_id_generator.dart';
import 'package:flutter/material.dart';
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
        idGeneratorProvider.overrideWithValue(const UuidIdGenerator()),
        ...overrides,
      ],
    );
    await settle(tester);
    return ProviderScope.containerOf(tester.element(find.byType(SyncScreen)));
  }

  testWidgets(
    'Linux starts shared-folder sync without LAN pairing',
    (tester) async {
      final container = await pumpScreen(tester);
      expect(find.text('Use a shared folder'), findsNothing);
      expect(find.byIcon(Icons.qr_code_scanner), findsNothing);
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
    },
    variant: TargetPlatformVariant.only(TargetPlatform.linux),
  );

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

  testWidgets('shows Wi-Fi repair even when Bluetooth permission is missing', (
    tester,
  ) async {
    var scans = 0;
    await pumpScreen(
      tester,
      size: const Size(360, 720),
      overrides: [
        syncControllerProvider.overrideWith((_) => _WaitingForMac(env)),
        lanSyncScannerProvider.overrideWithValue((_) async {
          scans++;
          return null;
        }),
      ],
    );

    expect(find.text('Waiting for My Mac'), findsOneWidget);
    expect(find.text('Retry Wi-Fi').hitTestable(), findsOneWidget);
    expect(find.text('Allow Nearby devices').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Reconnect by QR').hitTestable());
    await settle(tester);
    expect(scans, 1);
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

    testWidgets('asks first, and merges unless told otherwise', (tester) async {
      await pumpWithData(tester);
      await chooseFolderAndKey(tester);
      expect(find.textContaining('already has lists of its own'), findsOne);
      expect(find.text('Merge'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await settle(tester);
      expect(find.text('Join your devices'), findsOneWidget);
      expect(find.text('Replace this device\'s data?'), findsNothing);
      await typeKey(tester);

      expect(find.text('Stop syncing on this device'), findsOneWidget);
      expect(await phoneTitles(), ['From the laptop', 'From this phone']);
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

class _WaitingForMac extends SyncController {
  _WaitingForMac(TestEnv env)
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
        deviceName: 'My Android',
        location: LanClientLocation(
          hostId: 'mac',
          peerId: 'peer',
          fingerprint: 'pin',
          endpoint: null,
          hostName: 'My Mac',
        ),
      ),
      issue: SyncIssue.lanBluetoothPermission,
    );
  }

  @override
  Future<void> refresh() async {}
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
