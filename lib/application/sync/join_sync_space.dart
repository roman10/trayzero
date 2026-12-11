import '../../core/clock.dart';
import '../../core/id_generator.dart';
import '../../core/sync_location.dart';
import '../../data/sync/sync_space.dart';
import '../../data/sync/sync_store.dart';
import '../../domain/sync/sync_key.dart';
import '../../domain/sync/sync_problem.dart';
import 'apply_sync_effects.dart';
import 'snapshot_starter.dart';
import 'sync_keyring.dart';

/// What joining does with the data this device already has (ADR 0020 §9).
sealed class JoinMode {
  const JoinMode();

  /// Keep it: this device's rows are added to the space's, and rows with
  /// the same ids merge.
  const factory JoinMode.merge() = MergeLocalData;

  /// Give it up for the space's data. [backUp] runs once the space has been
  /// read and everything is ready, and just before anything is removed: it
  /// must save this device's data and return only when that worked; if it
  /// throws, nothing is changed.
  const factory JoinMode.replace({required Future<void> Function() backUp}) =
      ReplaceLocalData;
}

final class MergeLocalData extends JoinMode {
  const MergeLocalData();
}

final class ReplaceLocalData extends JoinMode {
  const ReplaceLocalData({required this.backUp});
  final Future<void> Function() backUp;
}

/// Joins the sync space at a [SyncLocation] with its [SyncKey] (ADR 0020). The
/// key is checked against the space before anything is kept, so a wrong key
/// changes nothing.
///
/// With [MergeLocalData] this device's data merges with the space's on the
/// first sync. With [ReplaceLocalData] the space is read first, the backup is
/// made, and then one transaction removes this device's synced data and
/// loads the space's (`SyncStore.enableReplacing`), so it either happens
/// whole or not at all; reminders are re-armed afterwards like after any
/// sync that changed items.
///
/// Throws `NotASyncSpace`, `WrongSyncKey` or `NewerSyncFormat`; and, when
/// replacing, [NothingToReplaceWith], [SpaceNotReadyYet] and whatever the
/// backup throws, all before anything has changed.
final class JoinSyncSpace {
  JoinSyncSpace({
    required SyncStore store,
    required SyncKeyring keyring,
    required SyncLocations locations,
    required IdGenerator ids,
    required Clock clock,
    required SnapshotStarter starter,
    required ApplySyncEffects effects,
  }) : _store = store,
       _locations = locations,
       _keyring = keyring,
       _ids = ids,
       _clock = clock,
       _starter = starter,
       _effects = effects;

  final SyncStore _store;
  final SyncKeyring _keyring;
  final SyncLocations _locations;
  final IdGenerator _ids;
  final Clock _clock;
  final SnapshotStarter _starter;
  final ApplySyncEffects _effects;

  Future<void> call(
    SyncLocation location,
    SyncKey key, {
    required String deviceName,
    JoinMode mode = const JoinMode.merge(),
  }) async {
    if (await _store.state() != null) throw StateError('Sync is already on');
    final space = await SyncSpace.open(_locations.open(location), key);
    final deviceId = _ids.newId();
    switch (mode) {
      case MergeLocalData():
        await _keyring.write(space.id, key);
        await _store.enable(
          deviceId: deviceId,
          spaceId: space.id,
          deviceName: deviceName,
          location: location,
        );
      case ReplaceLocalData(:final backUp):
        await _replace(space, key, location, deviceId, deviceName, backUp);
    }
  }

  Future<void> _replace(
    SyncSpace space,
    SyncKey key,
    SyncLocation location,
    String deviceId,
    String deviceName,
    Future<void> Function() backUp,
  ) async {
    // Everything that can fail comes before anything is removed: reading the
    // space, then the backup, as late as possible so it holds what is there
    // when the removal starts.
    final peers = await space.peerRecords(except: deviceId);
    final starting = await _starter(
      space,
      deviceId: deviceId,
      peers: peers,
      applied: const {},
      clocks: const {},
    );
    final start = starting.start;
    // A new device that needs a snapshot nobody has written yet cannot see
    // the whole space.
    if (start == null && starting.awaiting) throw const SpaceNotReadyYet();
    final incoming = await space.segmentsOfOthers(
      deviceId,
      start?.readFrom(deviceId) ?? const {},
    );
    final empty =
        (start?.snapshot.ops.isEmpty ?? true) &&
        incoming.every((segment) => segment.ops.isEmpty);
    if (empty) throw const NothingToReplaceWith();

    // Taken first, so an edit that lands while the backup is made makes the
    // check fail rather than slip through.
    final fingerprint = await _store.contentFingerprint();
    await backUp();

    await _keyring.write(space.id, key);
    final SyncChanges changes;
    try {
      changes = await _store.enableReplacing(
        deviceId: deviceId,
        spaceId: space.id,
        deviceName: deviceName,
        location: location,
        incoming: incoming,
        start: start,
        nowMillis: _clock.now().millisecondsSinceEpoch,
        expectedFingerprint: fingerprint,
      );
    } on Object {
      // Nothing was changed: the key of a space this device is not in goes.
      try {
        await _keyring.delete(space.id);
      } on Object {
        // A key left behind opens nothing without the state that names it.
      }
      rethrow;
    }
    try {
      await _effects(changes);
    } on Object {
      // The data is in; the next launch re-arms every reminder.
    }
  }
}
