import 'dart:math';

import 'package:cleartray/application/sync/sync_folders.dart';
import 'package:cleartray/core/folder_backup.dart';
import 'package:cleartray/core/sync_location.dart';
import 'package:cleartray/core/sync_storage.dart';
import 'package:cleartray/data/sync/sync_space.dart';
import 'package:cleartray/domain/sync/sync_key.dart';
import 'package:cleartray/domain/sync/sync_problem.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/folder_backup_fake.dart';
import '../support/sync_sim.dart';

void main() {
  late SimSpace space;
  setUp(() => space = SimSpace());
  tearDown(() => space.close());

  const moved = FolderLocation(handle: 'moved', label: 'Sync');
  const other = FolderLocation(handle: 'other', label: 'Other');

  SyncFolders foldersOf(SimDevice d, [MemoryFolderBackupPreferences? b]) =>
      SyncFolders(
        store: d.store,
        keyring: d.keyring,
        locations: d.locations,
        backups: b ?? MemoryFolderBackupPreferences(),
      );

  test('tells an empty folder from one in use', () async {
    final a = await space.device('a');
    a.locations.folders[other.handle] = MemorySyncStorage();
    final folders = foldersOf(a);
    expect(await folders.inspect(other), isA<EmptySyncFolder>());
    expect(
      await folders.inspect(SimDevice.location),
      isA<SyncFolderInUse>().having((f) => f.spaceId, 'spaceId', 'space'),
    );
  });

  test('a discarded folder keeps a grant sync or backups use', () async {
    final a = await space.device('a');
    final backups = MemoryFolderBackupPreferences()
      ..settings = const FolderBackupSettings(
        folder: BackupFolder(handle: 'backups', label: 'Backups'),
        enabled: true,
      );
    final folders = foldersOf(a, backups);
    await folders.discard(
      const FolderLocation(handle: 'shared', label: 'Renamed'),
    );
    await folders.discard(
      const FolderLocation(handle: 'backups', label: 'Backups'),
    );
    expect(a.locations.released, isEmpty);
    await folders.discard(other);
    expect(a.locations.released, [other]);
  });

  test('choosing the folder again checks it opens with the key', () async {
    final a = await space.device('a');
    final folders = foldersOf(a);

    // The same space, moved: taken, and the old grant given up.
    a.locations.folders[moved.handle] = space.storage;
    await folders.relocate(moved);
    expect((await a.store.state())!.location, moved.encode());
    expect(
      [for (final l in a.locations.released) (l as FolderLocation).handle],
      [SimDevice.location.handle],
    );

    // A folder with no space, or another one, is refused.
    final empty = a.locations.folders[other.handle] = MemorySyncStorage();
    await expectLater(folders.relocate(other), throwsA(isA<NotASyncSpace>()));
    await SyncSpace.create(
      empty,
      SyncKey.generate(Random(7)),
      spaceId: 'elsewhere',
    );
    await expectLater(
      folders.relocate(other),
      throwsA(isA<DifferentSyncSpace>()),
    );
    expect((await a.store.state())!.location, moved.encode());
  });
}
