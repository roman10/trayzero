import 'package:cleartray/core/first_weekday.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the region decides the first day of the week', () {
    const expected = {
      'GB': DateTime.monday,
      'US': DateTime.sunday,
      'CA': DateTime.sunday,
      'DE': DateTime.monday,
      'PT': DateTime.sunday,
      'AU': DateTime.monday,
      'JP': DateTime.sunday,
      'CN': DateTime.monday,
      'EG': DateTime.saturday,
      'AE': DateTime.monday,
      'MV': DateTime.friday,
      'gb': DateTime.monday,
    };
    for (final MapEntry(:key, :value) in expected.entries) {
      expect(firstWeekdayOfRegion(key), value, reason: key);
    }
  });

  test('no country is no answer', () {
    expect(firstWeekdayOfRegion(null), null);
    expect(firstWeekdayOfRegion(''), null);
    // es-419, Latin American Spanish.
    expect(firstWeekdayOfRegion('419'), null);
  });
}
