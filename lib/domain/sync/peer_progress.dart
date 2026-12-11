import 'hlc.dart';
import 'sync_device.dart';

/// What the other devices' records say about how far they have read (ADR
/// 0020 §11): the basis for deciding what this device may stop keeping.
///
/// Only devices seen within [absentAfter] count. One that has been silent
/// longer stops holding things back and, if what it needs is gone when it
/// returns, starts again from a snapshot. A device that is in the space but
/// whose record cannot be read (not written yet, or damaged) holds
/// everything back until it can: nothing is known about how far it has read.
final class PeerProgress {
  PeerProgress({
    required Iterable<SyncDeviceRecord> records,
    required this.unknown,
    required DateTime now,
    this.absentAfter = defaultAbsentAfter,
  }) : records = List.unmodifiable(records),
       live = List.unmodifiable([
         for (final r in records)
           if (now.difference(r.lastSeen) < absentAfter) r,
       ]);

  /// How long a device can be silent before it stops holding anything back.
  static const defaultAbsentAfter = Duration(days: 90);

  /// The records of the other devices in the space.
  final List<SyncDeviceRecord> records;

  /// The other devices seen within [absentAfter].
  final List<SyncDeviceRecord> live;

  /// Devices in the space whose record is missing or unreadable.
  final Set<String> unknown;

  final Duration absentAfter;

  /// The deletes other devices have forgotten that a reader who has read
  /// [clocks] (its stamp of the last change read from each device) has not
  /// reached, as the newest stamp per device; empty when it is safe. Stamps
  /// of [self] are the reader's own. A reader that has read nothing yet has
  /// no data that could resurrect a row, so nothing is behind for it.
  Map<String, Hlc> forgottenBeyond(Map<String, Hlc> clocks, String self) {
    if (clocks.isEmpty) return const {};
    final beyond = <String, Hlc>{};
    for (final peer in records) {
      for (final MapEntry(key: node, value: stamp) in peer.forgotten.entries) {
        if (node == self) continue;
        final read = clocks[node];
        if (read != null && read.compareTo(stamp) >= 0) continue;
        final known = beyond[node];
        if (known == null || stamp > known) beyond[node] = stamp;
      }
    }
    return beyond;
  }

  /// Whether a device in the space has been silent too long to count.
  bool get hasAbsent => live.length < records.length;

  /// Whether some device's progress is unknown, so nothing can be
  /// concluded about what every device has.
  bool get blocked => unknown.isNotEmpty;

  /// Whether [applied], this device's last applied segment of each other
  /// device, reaches everything every device has said it published, and every
  /// device's progress is known: no change that exists in the space is still
  /// to be read.
  bool hasReadEverything(Map<String, int> applied) =>
      !blocked && records.every((r) => (applied[r.id] ?? 0) >= r.published);

  /// Whether a deleted row stamped [stamp] can be forgotten: every live
  /// device has read the delete, and this device has applied everything
  /// every device had published when it last wrote its record.
  ///
  /// The second condition keeps the forgetting safe. A change to the row made
  /// on another device before it read the delete is in a segment it had
  /// published by the time it said it had; once this device has applied that
  /// segment (where the change lost to the delete), nothing about the row
  /// can still arrive. A device given up on is not asked to have read the
  /// delete, but what it published before going is still in the space and
  /// may hold such a change, so that is read all the same. [applied] is this
  /// device's last applied segment of each other device.
  ///
  /// The device that wrote the delete needs no check of its own: everything
  /// it logged about the row before the delete is in earlier segments, which
  /// every reader applies first.
  ///
  /// A device given up on is told, by the record of the device that forgot,
  /// to start from a snapshot when it returns (`forgotten`); the caller
  /// makes sure a snapshot that knows the deletes exists before forgetting
  /// while one is in the space ([hasAbsent]).
  bool settles(Hlc stamp, Map<String, int> applied) {
    if (blocked) return false;
    for (final peer in records) {
      if (peer.id == stamp.node) continue;
      if ((applied[peer.id] ?? 0) < peer.published) return false;
      if (!live.contains(peer)) continue;
      final read = peer.appliedClocks[stamp.node];
      if (read == null || read < stamp) return false;
    }
    return true;
  }
}
