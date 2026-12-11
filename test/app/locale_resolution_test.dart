import 'package:cleartray/app/locale_resolution.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('resolveAppLocale', () {
    test('falls back to English when no preferred locale is supported', () {
      expect(resolveAppLocale(const [Locale('sv')]), const Locale('en'));
    });

    test('selects German when the first preferred locale is unsupported', () {
      expect(
        resolveAppLocale(const [Locale('sv'), Locale('de')]),
        const Locale('de'),
      );
    });

    test('skips Polish and uses the next supported device language', () {
      expect(
        resolveAppLocale(const [Locale('pl', 'PL'), Locale('de')]),
        const Locale('de'),
      );
      expect(resolveAppLocale(const [Locale('pl', 'PL')]), const Locale('en'));
    });
  });

  test('a saved Polish override falls back to the device language', () {
    expect(localeFromTag('pl'), isNull);
  });
}
