import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers that item reminders did not fit the platform's limit (see
/// `LimitedNotificationScheduler`), and when the earliest of them fires, so
/// a later launch or resume can schedule them once there is room.
///
/// Persisted: the app is often closed between the two.
class ReminderOverflow {
  ReminderOverflow(this._prefs);

  final SharedPreferences _prefs;
  final Set<_PassRecord> _passes = {};

  static const earliestKey = 'item_reminders_earliest_left_out';

  /// Fire time of the earliest reminder left out, or null when all fit.
  DateTime? get earliest =>
      DateTime.tryParse(_prefs.getString(earliestKey) ?? '');

  /// Records a reminder that was not scheduled, or gave up its place.
  Future<void> leftOut(DateTime at) async {
    for (final pass in _passes) {
      pass.earliest = _min(pass.earliest, at);
    }
    final known = earliest;
    if (known == null || at.isBefore(known)) await _save(at);
  }

  /// Runs a [pass] that schedules every item's reminders again. Afterwards
  /// only what that pass left out counts. When it fails, or the app is
  /// killed during it, the earlier record stays and the next one retries.
  Future<void> duringFullPass(Future<void> Function() pass) async {
    final record = _PassRecord();
    _passes.add(record);
    try {
      await pass();
      await _save(record.earliest);
    } finally {
      _passes.remove(record);
    }
  }

  Future<void> _save(DateTime? at) async {
    try {
      if (at == null) {
        await _prefs.remove(earliestKey);
      } else {
        await _prefs.setString(earliestKey, at.toUtc().toIso8601String());
      }
    } catch (e) {
      // Reminders are best effort and must not fail the save behind them.
      debugPrint('[notif] could not record left-out reminders: $e');
    }
  }

  static DateTime _min(DateTime? a, DateTime b) =>
      a == null || b.isBefore(a) ? b : a;
}

class _PassRecord {
  DateTime? earliest;
}

/// Item reminders that did not fit the platform's limit. Null where there is
/// none: only iOS limits pending requests, and `main()` sets it there.
final reminderOverflowProvider = Provider<ReminderOverflow?>((_) => null);
