import 'dart:convert';

import 'hlc.dart';
import 'sync_op.dart';
import 'sync_problem.dart';

/// What a device says about a snapshot it published, in its record: enough to
/// tell, without opening the file, whether the snapshot still covers what the
/// space has pruned (ADR 0020 §12).
final class SnapshotInfo {
  SnapshotInfo({required this.n, required Map<String, int> covers})
    : covers = Map.unmodifiable(covers);

  /// The snapshot's number among its writer's, from 1.
  final int n;

  /// The last segment of each device the snapshot's state includes.
  final Map<String, int> covers;

  Map<String, Object?> toJson() => {'n': n, 'covers': covers};

  /// Reads [toJson]'s form; throws [FormatException] when malformed.
  static SnapshotInfo fromJson(Object? json) {
    if (json is Map<String, Object?> &&
        json['n'] is int &&
        json['covers'] is Map<String, Object?>) {
      return SnapshotInfo(
        n: json['n']! as int,
        covers: {
          for (final MapEntry(:key, :value)
              in (json['covers']! as Map<String, Object?>).entries)
            key: value is int ? value : throw _bad,
        },
      );
    }
    throw _bad;
  }

  static const _bad = FormatException('Malformed sync snapshot info');
}

/// A device's merged state at one moment, so a device that is new, or has
/// been away too long for the segments it needs to still be there, can start
/// from it (ADR 0020 §12).
///
/// The state is a list of [SyncOp]s that rebuild it by the ordinary merge
/// rules: for every row an insert with the row's values and one update per
/// later field stamp, for every deleted row a delete, and the changes the
/// writer had not been able to store yet. Applying them is idempotent, so a
/// device that already holds some of the state merges it field by field.
final class SyncSnapshot {
  SyncSnapshot({
    required this.device,
    required this.n,
    required Map<String, int> covers,
    required Map<String, Hlc> clocks,
    required List<SyncOp> ops,
  }) : covers = Map.unmodifiable(covers),
       clocks = Map.unmodifiable(clocks),
       ops = List.unmodifiable(ops) {
    if (device.isEmpty || n < 1) {
      throw ArgumentError('A snapshot needs a device and a number from 1');
    }
  }

  /// The snapshot format this build writes and the newest it reads.
  static const formatVersion = 1;

  /// The device that wrote it.
  final String device;
  final int n;

  /// The last segment of each device (the writer's own included) whose
  /// changes the state includes. A reader goes on from the segment after.
  final Map<String, int> covers;

  /// The stamp of the last change in each of those segments, for the
  /// reader's record of how far it has read.
  final Map<String, Hlc> clocks;
  final List<SyncOp> ops;

  SnapshotInfo get info => SnapshotInfo(n: n, covers: covers);

  Map<String, Object?> toJson() => {
    'format': formatVersion,
    'device': device,
    'n': n,
    'covers': covers,
    'clocks': {
      for (final MapEntry(:key, :value) in clocks.entries)
        key: value.toString(),
    },
    'ops': [for (final op in ops) op.toJson()],
  };

  String encode() => jsonEncode(toJson());

  /// Reads [encode]'s form. Throws [NewerSyncFormat] for a newer format and
  /// [FormatException] for anything malformed; never returns part of a
  /// snapshot.
  static SyncSnapshot decode(String text) {
    final json = jsonDecode(text);
    if (json is! Map<String, Object?>) throw _bad('not an object');
    final format = json['format'];
    if (format is! int || format < 1) throw _bad('format');
    if (format > formatVersion) throw NewerSyncFormat(format);
    final device = json['device'];
    final n = json['n'];
    final covers = json['covers'];
    final clocks = json['clocks'];
    final ops = json['ops'];
    if (device is! String || n is! int) throw _bad('device or number');
    if (covers is! Map<String, Object?> ||
        clocks is! Map<String, Object?> ||
        ops is! List<Object?>) {
      throw _bad('covers, clocks or ops');
    }
    try {
      return SyncSnapshot(
        device: device,
        n: n,
        covers: {
          for (final MapEntry(:key, :value) in covers.entries)
            key: value is int ? value : throw _bad('cover'),
        },
        clocks: {
          for (final MapEntry(:key, :value) in clocks.entries)
            key: value is String ? Hlc.parse(value) : throw _bad('clock'),
        },
        ops: [for (final op in ops) SyncOp.fromJson(op)],
      );
    } on ArgumentError catch (e) {
      throw _bad('${e.message}');
    }
  }

  static FormatException _bad(String what) =>
      FormatException('Malformed sync snapshot: $what');
}
