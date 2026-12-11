import '../../core/folder_backup.dart';
import '../../core/sync_location.dart';
import '../../data/sync/sync_space.dart';
import '../../data/sync/sync_store.dart';
import '../../domain/sync/sync_problem.dart';
import 'sync_keyring.dart';

/// What a folder the person chose holds.
sealed class SyncFolderContents {
  const SyncFolderContents();
}

/// No sync space yet: this device can start one there.
final class EmptySyncFolder extends SyncFolderContents {
  const EmptySyncFolder();
}

/// Space [spaceId]: this device can ask to join it.
final class SyncFolderInUse extends SyncFolderContents {
  const SyncFolderInUse(this.spaceId);
  final String spaceId;
}

/// Choosing and checking sync folders (ADR 0020 §8).
final class SyncFolders {
  SyncFolders({
    required SyncStore store,
    required SyncKeyring keyring,
    required SyncLocations locations,
    required FolderBackupPreferences backups,
  }) : _store = store,
       _keyring = keyring,
       _locations = locations,
       _backups = backups;

  final SyncStore _store;
  final SyncKeyring _keyring;
  final SyncLocations _locations;
  final FolderBackupPreferences _backups;

  /// Asks the person for a folder; null when they cancel.
  Future<FolderLocation?> choose() => _locations.chooseFolder();

  /// What [location] holds. Throws [NewerSyncFormat], [DamagedSyncFile] and
  /// [SyncLocationUnavailable].
  Future<SyncFolderContents> inspect(FolderLocation location) async {
    try {
      final manifest = await SyncSpace.manifest(_locations.open(location));
      return SyncFolderInUse(manifest.spaceId);
    } on NotASyncSpace {
      return const EmptySyncFolder();
    }
  }

  /// Points this device's sync at [location] again, after the folder moved
  /// or its grant lapsed. Throws [DifferentSyncSpace] when it holds another
  /// space, [NotASyncSpace] when none, [WrongSyncKey] when the space there
  /// does not open with this device's key, [MissingSyncKey], and what
  /// [inspect] throws.
  Future<void> relocate(FolderLocation location) async {
    final state = await _store.state();
    if (state == null) throw const MissingSyncKey();
    final key = await _keyring.read(state.spaceId);
    if (key == null) throw const MissingSyncKey();
    await SyncSpace.open(
      _locations.open(location),
      key,
      expectedId: state.spaceId,
    );
    final old = SyncLocation.decode(state.location);
    if (old is! FolderLocation || !await _store.updateLocation(old, location)) {
      throw const DifferentSyncSpace();
    }
    if (old.handle != location.handle &&
        _backups.load().folder?.handle != old.handle) {
      try {
        await _locations.release(old);
      } on Exception {
        // An unused grant lapses with the app's others.
      }
    }
  }

  /// Gives up [location]'s grant when the person chose it but did not go
  /// on, unless sync or folder backups use it.
  Future<void> discard(FolderLocation location) async {
    try {
      final state = await _store.state();
      if (state != null) {
        final held = SyncLocation.decode(state.location);
        if (held is FolderLocation && held.handle == location.handle) return;
      }
      if (_backups.load().folder?.handle == location.handle) return;
      await _locations.release(location);
    } on Object {
      // Keeping a grant is always safe; it lapses with the app's others.
    }
  }
}
