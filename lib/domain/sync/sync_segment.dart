import 'dart:convert';

import 'sync_op.dart';
import 'sync_problem.dart';

/// One published piece of a device's change log (ADR 0020).
///
/// A device numbers its segments 1, 2, 3, … and never changes one after
/// publishing it. [dependencies] records, for every other device, the last
/// of its segments this device had applied when it wrote this one. A reader
/// applies a segment only after those, so a change never arrives before a
/// row it refers to (causal delivery).
final class SyncSegment {
  SyncSegment({
    required this.device,
    required this.seq,
    required Map<String, int> dependencies,
    required List<SyncOp> ops,
  }) : dependencies = Map.unmodifiable(dependencies),
       ops = List.unmodifiable(ops) {
    if (device.isEmpty || seq < 1) {
      throw ArgumentError('A segment needs a device and a sequence from 1');
    }
    if (dependencies.containsKey(device)) {
      throw ArgumentError('A segment does not depend on its own device');
    }
    if (ops.any((op) => op.hlc.node != device)) {
      throw ArgumentError('A segment carries only its own device\'s changes');
    }
  }

  /// The log format this build writes and the newest it reads. A reader that
  /// meets a newer one stops syncing rather than misread it.
  static const formatVersion = 1;

  final String device;
  final int seq;
  final Map<String, int> dependencies;
  final List<SyncOp> ops;

  /// Whether [reader] holds every segment this one depends on: its own,
  /// and those of other devices among [applied] (last applied sequence by
  /// device).
  bool isReadyFor(String reader, Map<String, int> applied) => dependencies
      .entries
      .every((d) => d.key == reader || (applied[d.key] ?? 0) >= d.value);

  Map<String, Object?> toJson() => {
    'format': formatVersion,
    'device': device,
    'seq': seq,
    'deps': dependencies,
    'ops': [for (final op in ops) op.toJson()],
  };

  String encode() => jsonEncode(toJson());

  /// Reads [encode]'s form. Throws [NewerSyncFormat] for a newer format and
  /// [FormatException] for anything malformed; never returns part of a
  /// segment.
  static SyncSegment decode(String text) {
    final json = jsonDecode(text);
    if (json is! Map<String, Object?>) throw _bad('not an object');
    final format = json['format'];
    if (format is! int || format < 1) throw _bad('format');
    if (format > formatVersion) throw NewerSyncFormat(format);
    final device = json['device'];
    final seq = json['seq'];
    final deps = json['deps'];
    final ops = json['ops'];
    if (device is! String || seq is! int) throw _bad('device or seq');
    if (deps is! Map<String, Object?> || ops is! List<Object?>) {
      throw _bad('deps or ops');
    }
    try {
      return SyncSegment(
        device: device,
        seq: seq,
        dependencies: {
          for (final MapEntry(:key, :value) in deps.entries)
            key: value is int ? value : throw _bad('dependency'),
        },
        ops: [for (final op in ops) SyncOp.fromJson(op)],
      );
    } on ArgumentError catch (e) {
      throw _bad('${e.message}');
    }
  }

  static FormatException _bad(String what) =>
      FormatException('Malformed sync segment: $what');
}
