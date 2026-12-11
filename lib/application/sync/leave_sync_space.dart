import '../../core/folder_backup.dart';
import '../../core/sync_location.dart';
import '../../data/sync/sync_store.dart';
import 'sync_keyring.dart';

/// Takes this device out of its sync space (ADR 0020): sync stops, the key
/// is forgotten, and the folder grant is given up unless folder backups
/// still use it. The device's data stays, and so do the files it wrote in
/// the space, which other devices have already read.
final class LeaveSyncSpace {
  LeaveSyncSpace({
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

  Future<void> call() async {
    final state = await _store.state();
    if (state == null) return;
    await _store.leave();
    // The device is out once the state is gone; what follows only tidies.
    try {
      await _keyring.delete(state.spaceId);
    } on Exception {
      // A key left behind opens nothing without the state that names it.
    }
    final location = SyncLocation.decode(state.location);
    if (location is FolderLocation &&
        _backups.load().folder?.handle == location.handle) {
      return;
    }
    try {
      await _locations.release(location);
    } on Exception {
      // The grant lapses with the app's other unused ones.
    }
  }
}
