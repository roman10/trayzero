import 'dart:math';
import 'dart:typed_data';

import 'package:cleartray/domain/sync/sync_key.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final key = SyncKey.generate(Random(7));

  test('text form round-trips, grouped for reading aloud', () {
    final text = key.text;
    expect(text, startsWith('TZ1-'));
    expect(text.split('-').skip(1).every((g) => g.length <= 5), isTrue);
    expect(SyncKey.parse(text), key);
  });

  test('parsing forgives case, spacing and look-alike letters', () {
    final typed = key.text
        .toLowerCase()
        .replaceAll('-', ' ')
        .replaceAll('0', 'o')
        .replaceAll('1', 'l');
    expect(SyncKey.parse(typed), key);
  });

  test('a typo in any data character is caught by the checksum', () {
    final text = key.text;
    for (var i = 4; i < text.length - 2; i++) {
      if (text[i] == '-') continue;
      final typo = text.replaceRange(i, i + 1, text[i] == 'A' ? 'B' : 'A');
      expect(
        () => SyncKey.parse(typo),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'The sync key has a typo',
          ),
        ),
        reason: typo,
      );
    }
  });

  test('rejects text that is not a key', () {
    for (final bad in [
      '',
      'TZ1-',
      'hello',
      'TZ2-${key.text.substring(4)}',
      '${key.text}-AAAAA',
      key.text.substring(0, key.text.length - 5),
    ]) {
      expect(() => SyncKey.parse(bad), throwsFormatException, reason: bad);
    }
  });

  test('is 32 bytes and never prints itself', () {
    expect(() => SyncKey(Uint8List(31)), throwsArgumentError);
    expect(key.toString(), isNot(contains(key.text)));
  });
}
