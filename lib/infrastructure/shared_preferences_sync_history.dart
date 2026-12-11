import 'package:shared_preferences/shared_preferences.dart';

import '../application/sync/sync_history.dart';

final class SharedPreferencesSyncHistory implements SyncHistory {
  const SharedPreferencesSyncHistory(this._preferences);

  final SharedPreferences _preferences;
  static const _key = 'device_sync_last_success';

  @override
  DateTime? lastSuccess(String spaceId, String deviceId) {
    final fields = _preferences.getStringList(_key);
    if (fields == null ||
        fields.length != 3 ||
        fields[0] != spaceId ||
        fields[1] != deviceId) {
      return null;
    }
    return DateTime.tryParse(fields[2]);
  }

  @override
  Future<void> record(String spaceId, String deviceId, DateTime time) async {
    await _preferences.setStringList(_key, [
      spaceId,
      deviceId,
      time.toUtc().toIso8601String(),
    ]);
  }

  @override
  Future<void> clear() async {
    await _preferences.remove(_key);
  }
}
