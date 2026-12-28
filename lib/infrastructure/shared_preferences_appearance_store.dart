import 'package:shared_preferences/shared_preferences.dart';

import '../core/appearance_preferences.dart';

class SharedPreferencesAppearanceStore implements AppearancePreferencesStore {
  SharedPreferencesAppearanceStore(this._prefs);
  final SharedPreferences _prefs;

  // Preserve the existing light/dark/system setting, including old installs.
  static const _modeKey = 'theme_mode';
  static const _paletteKey = 'app_palette';
  static const _textSizeKey = 'text_size_percent';

  @override
  AppearancePreferences load() => AppearancePreferences(
    mode: AppearanceMode.fromId(_string(_modeKey)),
    palette: AppPalette.fromId(_string(_paletteKey)),
    textSize: _textSize(),
  );

  int _textSize() {
    final value = _prefs.get(_textSizeKey);
    return value is int && textSizePercents.contains(value)
        ? value
        : defaultTextSizePercent;
  }

  String? _string(String key) {
    final value = _prefs.get(key);
    return value is String ? value : null;
  }

  @override
  Future<void> saveMode(AppearanceMode mode) => _save(_modeKey, mode.id);

  @override
  Future<void> savePalette(AppPalette palette) =>
      _save(_paletteKey, palette.id);

  @override
  Future<void> saveTextSize(int percent) =>
      _check(_prefs.setInt(_textSizeKey, percent));

  Future<void> _save(String key, String value) =>
      _check(_prefs.setString(key, value));

  Future<void> _check(Future<bool> write) async {
    if (!await write) {
      throw StateError('Could not persist appearance');
    }
  }
}
