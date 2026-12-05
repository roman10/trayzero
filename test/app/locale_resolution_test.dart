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

    test('selects Polish for a device set to Polish (Poland)', () {
      expect(
        resolveAppLocale(const [Locale('pl', 'PL'), Locale('en')]),
        const Locale('pl'),
      );
    });
  });
}
