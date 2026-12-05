import 'package:shared_preferences/shared_preferences.dart';

import '../core/clock.dart';

/// Decides when launch re-arms every item reminder ([RearmItemReminders]).
///
/// The pass schedules or cancels up to three reminders per dated item, and
/// on Android each of those calls rewrites the plugin's whole saved schedule
/// on the main thread: measured at about 21 s of halved frame rate per
/// launch with 300 reminders. Edits, completions, imports and restores
/// already reconcile their own items, so the full pass is only needed when
/// something that shapes every reminder changed (the app build, reminder
/// settings, time zone, language, permissions), plus a daily safety net
/// that restores alarms some phone makers wipe.
class LaunchItemRearmGate {
  LaunchItemRearmGate(this._prefs, this._clock);

  final SharedPreferences _prefs;
  final Clock _clock;

  static const lastRunKey = 'item_reminders_rearmed_at';
  static const conditionsKey = 'item_reminders_rearmed_conditions';
  static const interval = Duration(hours: 24);

  /// Whether the pass should run for the current [conditions].
  bool isDue(String conditions) {
    if (_prefs.getString(conditionsKey) != conditions) return true;
    final last = DateTime.tryParse(_prefs.getString(lastRunKey) ?? '');
    if (last == null) return true;
    final since = _clock.now().difference(last);
    // A clock set backwards must not postpone the pass indefinitely.
    return since >= interval || since.isNegative;
  }

  /// Records a completed pass. Not called when the pass fails, so the next
  /// launch retries.
  Future<void> record(String conditions) async {
    await _prefs.setString(conditionsKey, conditions);
    await _prefs.setString(lastRunKey, _clock.now().toIso8601String());
  }

  /// Runs [rearm] when due for [conditions], then records it.
  Future<bool> runIfDue(
    String conditions,
    Future<void> Function() rearm,
  ) async {
    if (!isDue(conditions)) return false;
    await rearm();
    await record(conditions);
    return true;
  }
}

/// Everything that changes which reminders every item should carry. A
/// change to any of them makes the next launch re-arm all items.
String launchItemRearmConditions({
  required String build,
  required int leadTimeMinutes,
  required int deferSurfaceMinutes,
  required String timeZone,
  required String locale,
  required String notificationPermission,
  required bool exactAlarms,
}) => [
  'build=$build',
  'lead=$leadTimeMinutes',
  'defer=$deferSurfaceMinutes',
  'tz=$timeZone',
  'locale=$locale',
  'permission=$notificationPermission',
  'exact=$exactAlarms',
].join(';');
