import '../../core/clock.dart';
import '../../core/id_generator.dart';
import '../../core/sync_location.dart';
import '../../data/sync/sync_space.dart';
import '../../data/sync/sync_store.dart';
import '../../domain/sync/sync_key.dart';
import '../../domain/sync/sync_problem.dart';
import 'apply_sync_effects.dart';
import 'merge_join_reports.dart';
import 'snapshot_starter.dart';
import 'sync_keyring.dart';

/// What joining does with the data this device already has (ADR 0020 §9).
sealed class JoinMode {
  const JoinMode();

  /// Keep it: this device's rows are added to the space's, and for rows
  /// the space already holds the space's copy wins (§9). [backUp] runs
  /// once the key is known to open the space, before sync is turned on, and
  /// only when this device holds data of its own: it must save that data
  /// and return only when that worked; if it throws, nothing is changed.
  const factory JoinMode.merge({required Future<void> Function() backUp}) =
      MergeLocalData;

  /// Merge, with the backup already saved by [JoinSyncSpace.backUpForMerge]:
  /// for a join that must not spend anything before the backup is saved (a
  /// nearby code, ADR 0020 §9). An edit since the backup stops the join with
  /// nothing changed.
  const factory JoinMode.mergeBackedUp(MergeBackup backup) = MergeBackedUp;

  /// Give it up for the space's data. [backUp] runs once the space has been
  /// read and everything is ready, and just before anything is removed: it
  /// must save this device's data and return only when that worked; if it
  /// throws, nothing is changed.
  const factory JoinMode.replace({required Future<void> Function() backUp}) =
      ReplaceLocalData;
}

final class MergeLocalData extends JoinMode {
  const MergeLocalData({required this.backUp});
  final Future<void> Function() backUp;
}

final class MergeBackedUp extends JoinMode {
  const MergeBackedUp(this.backup);
  final MergeBackup backup;
}

/// What a Merge join's backup saved: proof, checked when sync is turned on,
/// that the data here is still what was backed up. Only
/// [JoinSyncSpace.backUpForMerge] makes one.
final class MergeBackup {
  const MergeBackup._(this._fingerprint);

  /// Null when this device held no data of its own, so nothing was saved.
  final String? _fingerprint;
}

final class ReplaceLocalData extends JoinMode {
  const ReplaceLocalData({required this.backUp});
  final Future<void> Function() backUp;
}

/// Joins the sync space at a [SyncLocation] with its [SyncKey] (ADR 0020). The
/// key is checked against the space before anything is kept, so a wrong key
/// changes nothing.
///
/// With [MergeLocalData] the backup is made first when this device holds
/// data of its own ([backUpForMerge]; [MergeBackedUp] brings one made
/// earlier), then sync is turned on (the fingerprint check that
/// guards Replace also guards it), and this device's data merges with the
/// space's on the first sync; [MergeJoinReports] is told, so that sync
/// counts what it did here. With [ReplaceLocalData] the space is read first, the backup is
/// made, and then one transaction removes this device's synced data and
/// loads the space's (`SyncStore.enableReplacing`), so it either happens
/// whole or not at all; reminders are re-armed afterwards like after any
/// sync that changed items.
///
/// Throws `NotASyncSpace`, `WrongSyncKey` or `NewerSyncFormat`; whatever the
/// backup throws, and [LocalDataChanged]; and, when replacing,
/// [NothingToReplaceWith] and [SpaceNotReadyYet]; all before anything has
/// changed.
final class JoinSyncSpace {
  JoinSyncSpace({
    required SyncStore store,
    required SyncKeyring keyring,
    required SyncLocations locations,
    required IdGenerator ids,
    required Clock clock,
    required SnapshotStarter starter,
    required ApplySyncEffects effects,
    MergeJoinReports? reports,
  }) : _store = store,
       _locations = locations,
       _keyring = keyring,
       _ids = ids,
       _clock = clock,
       _starter = starter,
       _effects = effects,
       _reports = reports;

  final SyncStore _store;
  final SyncKeyring _keyring;
  final SyncLocations _locations;
  final IdGenerator _ids;
  final Clock _clock;
  final SnapshotStarter _starter;
  final ApplySyncEffects _effects;
  final MergeJoinReports? _reports;

  Future<void> call(
    SyncLocation location,
    SyncKey key, {
    required String deviceName,
    required JoinMode mode,
  }) async {
    if (await _store.state() != null) throw StateError('Sync is already on');
    final space = await SyncSpace.open(_locations.open(location), key);
    final deviceId = _ids.newId();
    switch (mode) {
      case MergeLocalData(:final backUp):
        final backup = await backUpForMerge(backUp);
        await _merge(space, key, location, deviceId, deviceName, backup);
      case MergeBackedUp(:final backup):
        await _merge(space, key, location, deviceId, deviceName, backup);
      case ReplaceLocalData(:final backUp):
        await _replace(space, key, location, deviceId, deviceName, backUp);
    }
  }

  /// Saves this device's data before a Merge join, which keeps the space's
  /// copy of every row it holds; a device without data of its own has nothing
  /// to lose and [backUp] is not called. [earlier] is returned instead of a
  /// new backup when nothing changed since it was saved, so trying a join
  /// again does not ask again. Throws what [backUp] throws, and
  /// [LocalDataChanged] when an edit landed while it ran; nothing is changed
  /// either way.
  Future<MergeBackup> backUpForMerge(
    Future<void> Function() backUp, {
    MergeBackup? earlier,
  }) async {
    // Nothing to back up, but still recorded: data that lands while the
    // device pairs must stop the join, as for a device with data.
    if (!await _store.holdsData()) {
      return MergeBackup._(await _store.contentFingerprint());
    }
    // Taken first, so an edit that lands while the backup is made (and would
    // be in neither the backup nor, for rows the space holds, the result)
    // makes a check fail rather than slip through.
    final fingerprint = await _store.contentFingerprint();
    if (earlier != null && earlier._fingerprint == fingerprint) return earlier;
    await backUp();
    if (await _store.contentFingerprint() != fingerprint) {
      throw const LocalDataChanged();
    }
    return MergeBackup._(fingerprint);
  }

  /// Whether [backup] still holds everything this device has, so a join can
  /// go on without another one.
  Future<bool> stillBackedUp(MergeBackup backup) async =>
      backup._fingerprint == await _store.contentFingerprint();

  Future<void> _merge(
    SyncSpace space,
    SyncKey key,
    SyncLocation location,
    String deviceId,
    String deviceName,
    MergeBackup backup,
  ) async {
    await _keyring.write(space.id, key);
    try {
      await _store.enable(
        deviceId: deviceId,
        spaceId: space.id,
        deviceName: deviceName,
        location: location,
        expectedFingerprint: backup._fingerprint,
      );
    } on Object {
      await _forgetKey(space.id);
      rethrow;
    }
    _reports?.joined();
  }

  /// Nothing was changed: the key of a space this device is not in goes.
  Future<void> _forgetKey(String spaceId) async {
    try {
      // Another way in finished meanwhile: the key is in use.
      if ((await _store.state())?.spaceId == spaceId) return;
      await _keyring.delete(spaceId);
    } on Object {
      // A key left behind opens nothing without the state that names it.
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
      listed: peers.listed,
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
      await _forgetKey(space.id);
      rethrow;
    }
    try {
      await _effects(changes);
    } on Object {
      // The data is in; the next launch re-arms every reminder.
    }
  }
}
