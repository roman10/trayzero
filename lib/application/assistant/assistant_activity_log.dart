import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:synchronized/synchronized.dart';

import '../../core/clock.dart';
import '../../data/repositories/assistant_activity_repository.dart';
import '../../domain/assistant/assistant_activity.dart';
import '../../domain/assistant/assistant_client.dart';

/// Logs what assistants read, and keeps the log small (ADR 0023 §7). Writes
/// are logged where they are made, by `AssistantWrites`.
///
/// An assistant may page through hundreds of calls, so alike reads within
/// [together] share one entry, and an entry is saved again at most once per
/// [saveEvery]. Nothing here delays or fails a tool call.
final class AssistantActivityLog {
  AssistantActivityLog({
    required AssistantActivityRepository activity,
    required Clock clock,
    this.saveEvery = const Duration(seconds: 5),
  }) : _activity = activity,
       _clock = clock;

  final AssistantActivityRepository _activity;
  final Clock _clock;
  final Duration saveEvery;

  static const keep = Duration(days: 30);
  static const maxEntries = 2000;

  /// Reads of the same thing this close together are one entry.
  static const together = Duration(minutes: 10);

  /// An app's different reads within [together] that get an entry each;
  /// further ones share an entry per tool.
  static const maxDifferent = 30;

  /// The arguments that say what a read looked at. Pages are not among them.
  static const _asked = [
    'view',
    'query',
    'status',
    'context',
    'area',
    'project',
    'id',
  ];
  static const _maxAsked = 200;

  final _recent = <_Reads>[];
  final _saving = Lock();
  Timer? _timer;
  DateTime? _purgedAt;
  var _written = 0;

  /// Logs a call to the read tool [tool].
  void read(AssistantClientKey key, String tool, Map<String, Object?> args) {
    final now = _clock.now();
    final asked = {
      for (final name in _asked)
        if (args[name] case final String value when value.trim().isNotEmpty)
          name: assistantLine(value, max: _maxAsked),
    };
    // Reading many items one by one is one thing done.
    final id = asked.remove('id');
    _recent.removeWhere((r) => !r.dirty && now.difference(r.at) >= together);
    final own = _recent.where(
      (r) => r.key == key && now.difference(r.at) < together,
    );
    bool same(_Reads r, Map<String, String>? asked) =>
        r.tool == tool &&
        (asked == null
            ? r.asked == null
            : r.asked != null && _sameMap(r.asked!, asked));
    var reads = own.where((r) => same(r, asked)).firstOrNull;
    if (reads == null && own.length >= maxDifferent) {
      reads = own.where((r) => same(r, null)).firstOrNull;
      if (reads == null) _recent.add(reads = _Reads(key, tool, null));
    } else if (reads == null) {
      _recent.add(reads = _Reads(key, tool, asked));
    }
    if (reads.calls == 0) {
      reads.id = id;
    } else if (reads.id != id) {
      reads.id = null;
    }
    reads
      ..calls += 1
      ..at = now
      ..dirty = true;
    if (reads.row == null && !reads.saving) {
      reads.saving = true;
      unawaited(flush());
    } else {
      _timer ??= Timer(saveEvery, () => unawaited(flush()));
    }
  }

  static bool _sameMap(Map<String, String> a, Map<String, String> b) =>
      a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

  /// Saves the reads not saved yet.
  Future<void> flush() {
    _timer?.cancel();
    _timer = null;
    return _saving.synchronized(() async {
      for (final reads in _recent.where((r) => r.dirty).toList()) {
        reads.dirty = false;
        try {
          await _save(reads);
        } catch (e) {
          debugPrint('[assistant] activity FAILED: $e');
        }
      }
      await _purgeNowAndThen();
    });
  }

  Future<void> _save(_Reads reads) async {
    final detail = AssistantActivityDetail(
      asked: {...?reads.asked, 'id': ?reads.id},
    );
    final row = reads.row;
    if (row == null) {
      reads.row = await _activity.add(
        reads.key,
        reads.tool,
        at: reads.at,
        state: AssistantActivityState.read,
        detail: detail,
        calls: reads.calls,
      );
    } else {
      await _activity.setCalls(
        row,
        calls: reads.calls,
        at: reads.at,
        detail: detail,
      );
    }
  }

  Future<void> _purgeNowAndThen() async {
    final last = _purgedAt;
    if (last == null ||
        _clock.now().difference(last) >= const Duration(hours: 1)) {
      await purge();
    }
  }

  /// Counts an entry added elsewhere towards the next [purge].
  Future<void> wrote() async {
    if (++_written >= 100) await purge();
    await _purgeNowAndThen();
  }

  /// Deletes what is older than [keep] or beyond [maxEntries].
  Future<void> purge() async {
    final now = _clock.now();
    _purgedAt = now;
    _written = 0;
    try {
      await _activity.purge(before: now.subtract(keep), maxEntries: maxEntries);
    } catch (e) {
      debugPrint('[assistant] activity purge FAILED: $e');
    }
  }

  /// Deletes everything, with its Undo.
  Future<void> clear() {
    _recent.clear();
    return _saving.synchronized(_activity.clear);
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}

/// Alike reads by one app, sharing an entry.
final class _Reads {
  _Reads(this.key, this.tool, this.asked);

  final AssistantClientKey key;
  final String tool;

  /// Null for reads of one tool thrown together.
  final Map<String, String>? asked;

  /// The one Item or Project read; null once there were several.
  String? id;
  var calls = 0;
  late DateTime at;
  var dirty = false;

  /// Its first save was asked for.
  var saving = false;
  int? row;
}
