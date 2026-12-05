import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cleartray/domain/share/raw_inflate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const cap = 1 << 20;

  List<int> deflate(List<int> bytes, {int level = 6}) =>
      ZLibEncoder(raw: true, level: level).convert(bytes);

  Uint8List text(int seed, int length) {
    // Mixed repetitive and noisy content exercises literals, matches and
    // dynamic Huffman tables.
    var s = seed;
    final words = ['milk', 'bread', 'Köp', '東京', '🎉', '\t- ', '\n', '@due'];
    final out = StringBuffer();
    while (out.length < length) {
      s = (s * 1103515245 + 12345) & 0x7fffffff;
      out.write(s % 5 == 0 ? String.fromCharCode(0x21 + s % 90) : words[s % 8]);
    }
    return utf8.encode(out.toString());
  }

  test('matches zlib at every compression level', () {
    for (var level = 0; level <= 9; level++) {
      for (final size in [1, 50, 3000, 70000]) {
        final input = text(level * 31 + size, size);
        expect(
          rawInflate(deflate(input, level: level), maxOutput: cap),
          input,
          reason: 'level $level, $size bytes',
        );
      }
    }
  });

  test('stored block with a fixed final block', () {
    // Hand-built: non-final stored block "ab", then a fixed block "c".
    final bytes = [
      0x00, 0x02, 0x00, 0xfd, 0xff, 0x61, 0x62, // stored, len 2
      0x4b, 0x06, 0x00, // final fixed block: 'c', end-of-block
    ];
    expect(utf8.decode(rawInflate(bytes, maxOutput: cap)!), 'abc');
  });

  test('empty stream', () {
    expect(rawInflate(deflate([]), maxOutput: cap), isEmpty);
  });

  test('rejects truncation at every cut point', () {
    final full = deflate(text(3, 2000));
    for (var cut = 0; cut < full.length; cut++) {
      expect(rawInflate(full.sublist(0, cut), maxOutput: cap), isNull,
          reason: 'cut at $cut of ${full.length}');
    }
  });

  test('rejects bytes after the final block', () {
    final full = deflate(utf8.encode('hello hello hello'));
    expect(rawInflate([...full, 0], maxOutput: cap), isNull);
  });

  test('rejects invalid block type and bad stored length', () {
    expect(rawInflate([0x07], maxOutput: cap), isNull); // BTYPE 11
    expect(
      rawInflate([0x01, 0x02, 0x00, 0x00, 0x00, 0x61, 0x62], maxOutput: cap),
      isNull,
    );
  });

  test('rejects a distance before the start of output', () {
    // Fixed block: length code 257 (3 bytes), distance code 0 (1) with no
    // prior output.
    expect(rawInflate([0x03, 0x02, 0x00], maxOutput: cap), isNull);
  });

  test('caps output', () {
    final input = Uint8List(5000);
    final compressed = deflate(input);
    expect(rawInflate(compressed, maxOutput: 5000), hasLength(5000));
    expect(rawInflate(compressed, maxOutput: 4999), isNull);
  });
}
