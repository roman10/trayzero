import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cleartray/features/settings/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _container(Map<String, Object> prefs) async {
  SharedPreferences.setMockInitialValues(prefs);
  final sp = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(sp)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('haptics default on for mobile and honour the stored pref', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect((await _container({})).read(hapticsEnabledProvider), isTrue);
    final off = await _container({'haptics_enabled': false});
    expect(off.read(hapticsEnabledProvider), isFalse);
  });

  for (final platform in [
    TargetPlatform.macOS,
    TargetPlatform.windows,
    TargetPlatform.linux,
  ]) {
    test('haptics are always off on ${platform.name}', () async {
      debugDefaultTargetPlatformOverride = platform;
      final container = await _container({'haptics_enabled': true});
      expect(container.read(hapticsEnabledProvider), isFalse);
      await container.read(hapticsEnabledProvider.notifier).set(true);
      expect(container.read(hapticsEnabledProvider), isFalse);
    });
  }
}
