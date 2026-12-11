import 'dart:math';

import 'peer_progress.dart';
import 'sync_snapshot.dart';

/// A snapshot and the device that wrote it.
typedef SnapshotRef = ({String device, SnapshotInfo info});

/// When a device writes a snapshot, which one a device starts from, and how
/// much of its own log a device may remove (ADR 0020 §12). Pure: it reads
/// the device records ([PeerProgress]) and this device's own facts.
///
/// One invariant keeps every device able to start: **some snapshot covers
/// every segment that has been removed.** A device removes its own segments
/// only through what every present snapshot of a live writer covers and
/// every live device has read, and writes a snapshot only once it is not
/// behind what others removed.
final class SnapshotPolicy {
  SnapshotPolicy({
    required this.self,
    required this.peers,
    required this.ownPruned,
    required this.ownSnapshot,
    this.present,
    this.every = defaultEvery,
  });

  /// Segments the state may move on from the newest snapshot before another
  /// is written. A segment is about a day of one device's edits at most.
  static const defaultEvery = 50;

  final String self;
  final PeerProgress peers;

  /// The last of this device's own segments it has removed.
  final int ownPruned;

  /// The newest snapshot this device wrote, if any.
  final SnapshotInfo? ownSnapshot;

  /// The snapshot files known to be in the space, as (writer, number). Null
  /// when not checked, so a snapshot is trusted to be there.
  final Set<(String, int)>? present;
  final int every;

  /// The last segment of each device that has been removed from the space.
  Map<String, int> get pruned => {
    for (final r in peers.records)
      if (r.pruned > 0) r.id: r.pruned,
    if (ownPruned > 0) self: ownPruned,
  };

  /// Whether this device has read less than others have removed, so it can
  /// no longer continue from its own log and needs a snapshot.
  bool isStale(Map<String, int> applied) =>
      peers.records.any((r) => r.pruned > (applied[r.id] ?? 0));

  bool _covers(SnapshotInfo info) =>
      pruned.entries.every((e) => (info.covers[e.key] ?? 0) >= e.value);

  Iterable<SnapshotRef> get _snapshots sync* {
    for (final r in peers.records) {
      if (r.snapshot case final info?) yield (device: r.id, info: info);
    }
    if (ownSnapshot case final info?) yield (device: self, info: info);
  }

  bool _isPresent(SnapshotRef s) =>
      present == null || present!.contains((s.device, s.info.n));

  /// The snapshots a device can start from: those that cover every removed
  /// segment, most complete first.
  List<SnapshotRef> startingPoints() =>
      [
        for (final s in _snapshots)
          if (_covers(s.info)) s,
      ]..sort((a, b) {
        final byTotal = _total(b.info.covers).compareTo(_total(a.info.covers));
        return byTotal != 0 ? byTotal : a.device.compareTo(b.device);
      });

  /// Whether a device that has read [applied] should start from [snapshot]
  /// although it is not stale: it would otherwise read at least
  /// [every] segments the snapshot holds.
  bool worthStartingFrom(SnapshotInfo snapshot, Map<String, int> applied) =>
      _gain(snapshot.covers, applied, except: self) >= every;

  /// Whether to write a snapshot of the state that includes [covers] (the
  /// last segment of every device this device has read, its own included).
  bool shouldWrite(Map<String, int> covers) {
    final reference = startingPoints().where(_isPresent).firstOrNull;
    if (reference == null) {
      // Nothing to start from. Urgent once segments have been removed.
      return pruned.isNotEmpty || _total(covers) >= every;
    }
    // Behind the newest snapshot in some way: another device is ahead.
    final behind = reference.info.covers.entries.any(
      (e) => (covers[e.key] ?? 0) < e.value,
    );
    if (behind) return false;
    return _gain(covers, reference.info.covers) >= every;
  }

  /// How many of its own segments, up to the returned number, this device
  /// may remove from the space: those every live device has read and every
  /// snapshot of a live writer covers, keeping the newest. Zero when a
  /// device's progress is unknown or no snapshot is there.
  int removableThrough({required int published, required int logged}) {
    if (peers.blocked) return 0;
    final snapshots = [
      for (final s in _snapshots)
        if (_isPresent(s) && _writerIsLive(s.device)) s,
    ];
    if (snapshots.isEmpty) return 0;
    var through = min(published, logged - 1);
    for (final peer in peers.live) {
      through = min(through, peer.applied[self] ?? 0);
    }
    for (final s in snapshots) {
      through = min(through, s.info.covers[self] ?? 0);
    }
    return max(through, 0);
  }

  bool _writerIsLive(String device) =>
      device == self || peers.live.any((r) => r.id == device);

  static int _total(Map<String, int> covers) =>
      covers.values.fold(0, (a, b) => a + b);

  /// The segments [covers] holds beyond [base].
  static int _gain(
    Map<String, int> covers,
    Map<String, int> base, {
    String? except,
  }) => [
    for (final e in covers.entries)
      if (e.key != except) max(0, e.value - (base[e.key] ?? 0)),
  ].fold(0, (a, b) => a + b);
}
