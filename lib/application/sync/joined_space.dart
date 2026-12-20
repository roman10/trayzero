import '../../core/sync_location.dart';
import '../../core/sync_storage.dart';
import '../../data/sync/sync_space.dart';
import '../../data/sync/sync_store.dart';
import '../../domain/sync/sync_key.dart';
import '../../domain/sync/sync_problem.dart';
import 'sync_keyring.dart';

/// The sync space this device is in, opened with its stored key and
/// location.
final class JoinedSpace {
  const JoinedSpace({
    required this.deviceId,
    required this.deviceName,
    required this.key,
    required this.storage,
    required this.space,
  });

  final String deviceId;
  final String deviceName;
  final SyncKey key;
  final SyncStorage storage;
  final SyncSpace space;

  String get spaceId => space.id;
}

/// Opens the space this device joined, for every use case that works in
/// it.
final class JoinedSpaces {
  const JoinedSpaces({
    required SyncStore store,
    required SyncKeyring keyring,
    required SyncLocations locations,
  }) : _store = store,
       _keyring = keyring,
       _locations = locations;

  final SyncStore _store;
  final SyncKeyring _keyring;
  final SyncLocations _locations;

  /// Null when sync is off. Throws [MissingSyncKey], what `SyncSpace.open`
  /// throws, or [SyncLocationUnavailable].
  Future<JoinedSpace?> open({bool wifiOnly = false}) async {
    final state = await _store.state();
    if (state == null || !state.enabled) return null;
    final key = await _keyring.read(state.spaceId);
    if (key == null) throw const MissingSyncKey();
    final storage = _locations.open(
      _location(state.location),
      wifiOnly: wifiOnly,
    );
    final space = await SyncSpace.open(storage, key, expectedId: state.spaceId);
    return JoinedSpace(
      deviceId: state.deviceId,
      deviceName: state.deviceName,
      key: key,
      storage: storage,
      space: space,
    );
  }

  static SyncLocation _location(String stored) {
    try {
      return SyncLocation.decode(stored);
    } on FormatException {
      throw const SyncLocationUnavailable('The stored location is unreadable');
    }
  }
}
