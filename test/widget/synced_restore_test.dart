import 'package:cleartray/application/backup_service.dart';
import 'package:cleartray/core/backup_files.dart';
import 'package:cleartray/core/folder_backup.dart';
import 'package:cleartray/core/sync_location.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/sync/sync_store.dart';
import 'package:cleartray/features/settings/backup_io.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/backup_files_fake.dart';
import '../support/folder_backup_fake.dart';
import '../support/harness.dart';

/// Restoring on a device that syncs (ADR 0020 §9): the restored rows reach
/// every synced device and win there, so the person is told, and a backup
/// of what is here is saved first.
void main() {
  late TestEnv env;
  setUp(() async => env = await TestEnv.create(now: DateTime(2026, 12, 20)));
  tearDown(() => env.dispose());

  ItemRepository items() => ItemRepository(env.db, env.clock);

  /// A backup holding one item, after which the item was edited here.
  Future<String> backupThenEdit(ProviderContainer container) async {
    await items().upsert(anItem(id: 'x', title: 'In the backup'));
    final json = await container.read(backupServiceProvider).exportJson();
    await items().upsert(anItem(id: 'x', title: 'Edited since'));
    return json;
  }

  Future<void> turnSyncOn() => SyncStore(env.db).enable(
    deviceId: 'phone',
    spaceId: 'space',
    deviceName: 'Phone',
    location: const FolderLocation(handle: 'h', label: 'Sync'),
  );

  /// A button that restores [json], as the Backup screen does.
  Future<ProviderContainer> pump(
    WidgetTester tester,
    String Function() json, {
    List<Override> overrides = const [],
  }) async {
    await pumpApp(
      tester,
      Consumer(
        builder: (context, ref, _) => Scaffold(
          body: TextButton(
            onPressed: () => restoreBackupText(context, ref, json()),
            child: const Text('Restore'),
          ),
        ),
      ),
      env: env,
      extraOverrides: overrides,
    );
    return ProviderScope.containerOf(tester.element(find.text('Restore')));
  }

  /// Lets database work finish between frames.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<String?> title() async => (await items().getById('x'))?.title;

  const allDevices =
      'Sync is on, so this restore reaches all your synced devices: the '
      "backup's version of each item replaces theirs. A backup of this "
      'device is saved first.';

  testWidgets('without sync, says nothing of other devices and asks for no '
      'backup', (tester) async {
    final folders = MemoryFolderBackupFiles();
    late String json;
    final container = await pump(
      tester,
      () => json,
      overrides: [folderBackupFilesProvider.overrideWithValue(folders)],
    );
    json = await tester.runAsync(() => backupThenEdit(container)) ?? '';
    await tester.tap(find.text('Restore'));
    await settle(tester);
    expect(find.text('Import this backup?'), findsOne);
    expect(find.textContaining('synced devices'), findsNothing);
    await tester.tap(find.text('Import'));
    await settle(tester);
    expect(folders.snapshots, isEmpty);
    expect(await tester.runAsync(title), 'In the backup');
  });

  testWidgets('with sync on, says the restore reaches every synced device '
      'and backs up to the folder first', (tester) async {
    final folders = MemoryFolderBackupFiles();
    final preferences = MemoryFolderBackupPreferences()
      ..settings = const FolderBackupSettings(
        folder: BackupFolder(handle: 'b', label: 'Phone backups'),
        enabled: true,
      );
    late String json;
    final container = await pump(
      tester,
      () => json,
      overrides: [
        folderBackupFilesProvider.overrideWithValue(folders),
        folderBackupPreferencesProvider.overrideWithValue(preferences),
      ],
    );
    json = await tester.runAsync(() async {
          final json = await backupThenEdit(container);
          await turnSyncOn();
          return json;
        }) ??
        '';
    await tester.tap(find.text('Restore'));
    await settle(tester);
    expect(find.textContaining(allDevices), findsOne);
    expect(
      find.textContaining(
        'The backup goes to your backup folder “Phone backups”.',
      ),
      findsOne,
    );
    expect(folders.snapshots, isEmpty, reason: 'nothing before Import');

    await tester.tap(find.text('Import'));
    await settle(tester);
    // The backup holds what was here, then the restore went through.
    expect(folders.snapshots, hasLength(1));
    expect(folders.snapshots.single, contains('Edited since'));
    expect(await tester.runAsync(title), 'In the backup');
  });

  testWidgets('with sync on, a backup not saved stops the restore', (
    tester,
  ) async {
    final files = MemoryBackupFiles()..shareCompletes = false;
    late String json;
    final container = await pump(
      tester,
      () => json,
      overrides: [backupFilesProvider.overrideWithValue(files)],
    );
    json = await tester.runAsync(() async {
          final json = await backupThenEdit(container);
          await turnSyncOn();
          return json;
        }) ??
        '';
    await tester.tap(find.text('Restore'));
    await settle(tester);
    expect(find.textContaining('opens the share sheet'), findsOne);
    await tester.tap(find.text('Import'));
    await settle(tester);

    expect(files.shared, hasLength(1));
    expect(
      find.text("The backup wasn't saved, so nothing was changed."),
      findsOne,
    );
    expect(await tester.runAsync(title), 'Edited since');
  });
}
