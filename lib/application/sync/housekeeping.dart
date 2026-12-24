import 'dart:math';

import '../../core/clock.dart';
import 'blob_pruner.dart';
import '../../data/sync/sync_space.dart';
import '../../data/sync/sync_store.dart';
import '../../domain/sync/peer_progress.dart';
import '../../domain/sync/snapshot_policy.dart';
import '../../domain/sync/sync_snapshot.dart';

/// Lets this device stop keeping what every device has finished with (ADR
/// 0020 §11, §12), so the sync bookkeeping and the space stay in proportion
/// to the data, not to its history. Run by [RunSync] now and then, after a
/// sync.
///
/// Every step is safe to skip or to repeat, and a failure part-way only
/// leaves work for the next run. Two phases, around writing the device's
/// record: [call] decides and drops what is only this device's own
/// bookkeeping; the record then tells the others what is about to go; and
/// [removeFiles] deletes this device's own files from the space. A reader
/// therefore never meets a missing file the record does not account for.
final class SyncHousekeeping {
  SyncHousekeeping({
    required SyncStore store,
    required Clock clock,
    required BlobPruner blobs,
    this.snapshotEvery = SnapshotPolicy.defaultEvery,
  }) : _store = store,
       _clock = clock,
       _blobs = blobs;

  final SyncStore _store;
  final Clock _clock;
  final BlobPruner _blobs;
  final int snapshotEvery;

  /// [peers] are the other devices' records, [ownSnapshot] the newest
  /// snapshot this device's record names. Returns the snapshot the record
  /// should name.
  Future<SnapshotInfo?> call(
    SyncSpace space,
    String deviceId, {
    required PeerRecords peers,
    required SnapshotInfo? ownSnapshot,
  }) async {
    final snapshots = await _presentSnapshots(space, deviceId, peers);
    final progress = PeerProgress(
      records: peers.records,
      unknown: peers.unknown,
      now: _clock.now(),
    );
    final positions = await _store.logPositions();
    var newest = ownSnapshot;
    SnapshotPolicy policy() => SnapshotPolicy(
      self: deviceId,
      peers: progress,
      ownPruned: _prunedBefore(positions.first),
      ownSnapshot: newest,
      present: snapshots,
      every: snapshotEvery,
    );

    final applied = await _store.appliedSeqs();
    newest = await _forgetDeletes(space, deviceId, progress, snapshots, newest);
    await _blobs(space, readEverything: progress.hasReadEverything(applied));
    if (!policy().isStale(applied) &&
        policy().shouldWrite({...applied, deviceId: positions.logged})) {
      newest = await _writeSnapshot(space, deviceId, snapshots) ?? newest;
    }

    final through = policy().removableThrough(
      published: positions.published,
      logged: positions.logged,
    );
    if (through >= max(positions.first, 1)) {
      await _store.dropLogThrough(through);
    }
    return newest;
  }

  /// Forgets the deleted rows every live device has read (§11). While a
  /// device that is not live is in the space, which will start from a
  /// snapshot when it returns, a snapshot that holds this device's whole
  /// state is written first, so the snapshot such a device finds knows every
  /// delete that is about to be forgotten. Returns the snapshot the record
  /// should name.
  Future<SnapshotInfo?> _forgetDeletes(
    SyncSpace space,
    String deviceId,
    PeerProgress progress,
    Set<(String, int)> present,
    SnapshotInfo? newest,
  ) async {
    final settled = await _store.settledDeletes(progress.settles);
    if (settled.isEmpty) return newest;
    if (progress.hasAbsent && !await _holdsEverything(deviceId, newest)) {
      final written = await _writeSnapshot(space, deviceId, present);
      if (written == null) return newest; // Changes wait to be logged.
      newest = written;
    }
    await _store.forget(settled);
    return newest;
  }

  /// Whether [snapshot] covers everything this device has read and logged.
  Future<bool> _holdsEverything(String deviceId, SnapshotInfo? snapshot) async {
    if (snapshot == null) return false;
    final applied = await _store.appliedSeqs();
    final logged = (await _store.logPositions()).logged;
    return applied.entries.every(
          (e) => (snapshot.covers[e.key] ?? 0) >= e.value,
        ) &&
        (snapshot.covers[deviceId] ?? 0) >= logged;
  }

  /// Deletes what this device's record says it has given up: segments before
  /// the first it still logs, and snapshots older than [recorded].
  Future<void> removeFiles(
    SyncSpace space,
    String deviceId, {
    required SnapshotInfo? recorded,
  }) async {
    final pruned = _prunedBefore((await _store.logPositions()).first);
    final present = await space.deviceFiles(deviceId);
    await space.removeSegments(deviceId, [
      for (final seq in present.segments)
        if (seq <= pruned) seq,
    ]);
    if (recorded != null) {
      for (final n in present.snapshots) {
        if (n < recorded.n) await space.removeSnapshot(deviceId, n);
      }
    }
  }

  /// The last segment removed, given the first still logged.
  static int _prunedBefore(int first) => first > 0 ? first - 1 : 0;

  /// Numbers the snapshot from a fresh listing, not the one from the start
  /// of the run: blob pruning can run in between, and a copy of this device
  /// that shares its ID (found only at the next sync start) may have written
  /// one meanwhile. A snapshot is written at most hourly, so this costs one
  /// request then. [present] gains the new snapshot.
  Future<SnapshotInfo?> _writeSnapshot(
    SyncSpace space,
    String deviceId,
    Set<(String, int)> present,
  ) async {
    final n = (await space.snapshotNumbers(deviceId)).fold(0, max) + 1;
    final snapshot = await _store.exportSnapshot(n);
    if (snapshot == null) return null;
    await space.publishSnapshot(snapshot);
    present.add((deviceId, n));
    return snapshot.info;
  }

  /// The snapshot files that exist, among those the records name.
  Future<Set<(String, int)>> _presentSnapshots(
    SyncSpace space,
    String deviceId,
    PeerRecords peers,
  ) async => {
    for (final device in [
      deviceId,
      for (final r in peers.records)
        if (r.snapshot != null) r.id,
    ])
      for (final n in await space.snapshotNumbers(device)) (device, n),
  };
}
