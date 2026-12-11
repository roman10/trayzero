import 'dart:math';

import '../../core/id_generator.dart';
import '../../core/sync_location.dart';
import '../../data/sync/sync_space.dart';
import '../../data/sync/sync_store.dart';
import '../../domain/sync/sync_key.dart';
import 'sync_keyring.dart';

/// Starts a new sync space at a [SyncLocation] with this device as its first
/// member (ADR 0020): a fresh random key, kept in the keystore, and sync
/// turned on. Returns the key, to show for other devices to join with.
///
/// Throws `SyncSpaceExists` when the location already holds a space; join it
/// instead. Nothing stays behind when it fails: the new `space.json` is
/// removed again.
final class CreateSyncSpace {
  CreateSyncSpace({
    required SyncStore store,
    required SyncKeyring keyring,
    required SyncLocations locations,
    required IdGenerator ids,
    Random? random,
  }) : _store = store,
       _locations = locations,
       _keyring = keyring,
       _ids = ids,
       _random = random ?? Random.secure();

  final SyncStore _store;
  final SyncKeyring _keyring;
  final SyncLocations _locations;
  final IdGenerator _ids;
  final Random _random;

  Future<SyncKey> call(
    SyncLocation location, {
    required String deviceName,
  }) async {
    if (await _store.state() != null) throw StateError('Sync is already on');
    final key = SyncKey.generate(_random);
    final space = await SyncSpace.create(
      _locations.open(location),
      key,
      spaceId: _ids.newId(),
    );
    try {
      await _keyring.write(space.id, key);
      await _store.enable(
        deviceId: _ids.newId(),
        spaceId: space.id,
        deviceName: deviceName,
        location: location,
      );
    } catch (_) {
      await _keyring.delete(space.id);
      await space.remove();
      rethrow;
    }
    return key;
  }
}
