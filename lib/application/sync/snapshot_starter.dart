import 'dart:math';

import '../../core/clock.dart';
import '../../data/sync/sync_space.dart';
import '../../data/sync/sync_store.dart';
import '../../domain/sync/hlc.dart';
import '../../domain/sync/peer_progress.dart';
import '../../domain/sync/snapshot_policy.dart';
import '../../domain/sync/sync_problem.dart';

/// Decides whether a sync starts from a snapshot, and reads it (ADR 0020
/// §12).
///
/// A device must when it can no longer learn what it needs from the segments
/// in the space: they were removed after it last read them, or other devices
/// have forgotten deletes it has not read (a device away for a long time),
/// so a row it holds could never be told to go. A new device in a space that
/// has pruned does too. It also does, as an optimization, when a snapshot
/// would save it reading many segments. Otherwise it reads segments.
///
/// The signal is what the others' records say (`pruned`, `forgotten`), not
/// the device's own idea of how long it was away, so differing clocks do not
/// matter.
final class SnapshotStarter {
  const SnapshotStarter({
    required Clock clock,
    this.every = SnapshotPolicy.defaultEvery,
  }) : _clock = clock;

  final Clock _clock;
  final int every;

  /// The snapshot to start from, or null to read segments. Throws what
  /// reading a snapshot throws, except [DamagedSyncFile]: a snapshot that
  /// does not open is skipped for the next best.
  ///
  /// [applied] and [clocks] are what this device has read of each other
  /// device, as a segment number and as the stamp of its last change.
  Future<({SnapshotStart? start, bool awaiting})> call(
    SyncSpace space, {
    required String deviceId,
    required PeerRecords peers,
    required Map<String, int> applied,
    required Map<String, Hlc> clocks,
  }) async {
    final progress = PeerProgress(
      records: peers.records,
      unknown: peers.unknown,
      now: _clock.now(),
    );
    final policy = SnapshotPolicy(
      self: deviceId,
      peers: progress,
      ownPruned: 0,
      ownSnapshot: null,
      every: every,
    );
    final unread = progress.forgottenBeyond(clocks, deviceId);
    // A device whose record cannot be read says nothing of what it removed.
    // Reading never goes on across a gap in a device's segments
    // (`SyncSpace.segmentsAfter`), so nothing is skipped; but the device
    // cannot catch up from segments either, and waits for its record or a
    // snapshot.
    final stale =
        policy.isStale(applied) ||
        unread.isNotEmpty ||
        await _hasGap(space, peers.unknown, applied);
    for (final candidate in policy.startingPoints()) {
      if (candidate.device == deviceId) continue;
      // Not a snapshot that is behind what this device has read elsewhere:
      // the rows it lacks may be ones this device rightly has.
      if (!stale && !policy.worthStartingFrom(candidate.info, applied)) {
        continue;
      }
      try {
        final snapshot = await space.snapshot(
          candidate.device,
          candidate.info.n,
        );
        if (snapshot == null) continue;
        // It must know every delete that was forgotten.
        final knows = unread.entries.every(
          (e) =>
              (snapshot.clocks[e.key] ?? Hlc.zero(e.key)).compareTo(e.value) >=
              0,
        );
        if (!knows) continue;
        if (!stale && _behind(snapshot.covers, applied, deviceId)) continue;
        return (start: SnapshotStart(snapshot), awaiting: false);
      } on DamagedSyncFile {
        continue;
      }
    }
    return (start: null, awaiting: stale);
  }

  /// Whether some device in [unknown] has removed segments this device has
  /// not read: the first one in the space is not the one after what it read.
  static Future<bool> _hasGap(
    SyncSpace space,
    Set<String> unknown,
    Map<String, int> applied,
  ) async {
    for (final device in unknown) {
      final present = await space.segmentSeqs(device);
      if (present.isEmpty) continue;
      if (present.reduce(min) > (applied[device] ?? 0) + 1) return true;
    }
    return false;
  }

  /// Whether [covers] is behind [applied] for some device.
  static bool _behind(
    Map<String, int> covers,
    Map<String, int> applied,
    String self,
  ) => applied.entries.any(
    (e) => e.key != self && (covers[e.key] ?? 0) < e.value,
  );
}
