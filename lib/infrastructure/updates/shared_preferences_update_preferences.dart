import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_updates.dart';

class SharedPreferencesUpdatePreferences implements UpdatePreferences {
  SharedPreferencesUpdatePreferences(this._prefs);
  final SharedPreferences _prefs;

  static const automaticKey = 'update_checks_automatic';
  static const lastCheckKey = 'update_last_check_ms';
  static const skippedBuildKey = 'update_skipped_build';
  static const snoozedUntilKey = 'update_snoozed_until_ms';

  @override
  UpdatePreferencesState load() => UpdatePreferencesState(
    automatic: switch (_prefs.get(automaticKey)) {
      final bool on => on,
      _ => true,
    },
    lastCheck: _date(lastCheckKey),
    skippedBuild: switch (_prefs.get(skippedBuildKey)) {
      final int build => build,
      _ => null,
    },
    snoozedUntil: _date(snoozedUntilKey),
  );

  DateTime? _date(String key) => switch (_prefs.get(key)) {
    final int ms => DateTime.fromMillisecondsSinceEpoch(ms),
    _ => null,
  };

  @override
  Future<void> save(UpdatePreferencesState state) async {
    Future<bool> date(String key, DateTime? at) => at == null
        ? _prefs.remove(key)
        : _prefs.setInt(key, at.millisecondsSinceEpoch);
    await Future.wait([
      _prefs.setBool(automaticKey, state.automatic),
      date(lastCheckKey, state.lastCheck),
      date(snoozedUntilKey, state.snoozedUntil),
      if (state.skippedBuild == null)
        _prefs.remove(skippedBuildKey)
      else
        _prefs.setInt(skippedBuildKey, state.skippedBuild!),
    ]);
  }
}
