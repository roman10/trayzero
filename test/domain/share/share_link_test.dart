import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:cleartray/domain/share/share_link.dart';

/// Shared with the website's e2e test (website/tests/e2e/share.spec.ts):
/// both sides must decode this payload to [goldenText].
const goldenText =
    'Plan the trip:\n'
    '\t- Book flights @due(2026-12-20)\n'
    '\t\tWindow seat if possible\n'
    '\tPacking:\n'
    '\t\t- Pack bags @context(home)\n'
    '\t\t- Charge camera @done\n'
    '\t- Köp smörgåsar för 5 kr ☕ 東京 @phone\n';
const goldenPayload =
    'HY2xDoIwGAbn8hTfCAMJkujARHR0YXMu8NM2QNu0NfoiJi6Obi4uDK68iTE-h8HxcpdcNXCNIAnBKVtELMXWmB7doIQMHmV7pDjP8k26ytM8SyLGDkq35gRPPEB1sMZ7VQ8UsYo3vdKiiBhLsQBqLjzKxuhA5xBLM1LylzvJnSA0fCTHUbZG03Lez5OFH-fJifnuuUM3Tw5r9A7v6wXf2_PzeqC0cul_';

void main() {
  String? decode(String s) => decodeShareLink(Uri.parse(s));

  String rawPayload(List<int> bytes) =>
      base64Url.encode(bytes).replaceAll('=', '');

  String deflated(List<int> bytes) =>
      rawPayload(ZLibEncoder(raw: true).convert(bytes));

  group('round trip', () {
    for (final (name, text) in [
      ('ascii', 'Groceries:\n\t- Milk\n\t- Bread @due(2026-12-05)\n'),
      ('swedish', 'Inköp:\n\t- Smör, ägg och ål\n\t- Åka till Öland\n'),
      ('cjk', '旅行:\n\t- 予約する\n\t- 准备行李 @context(家)\n\t- 한국어 메모\n'),
      ('emoji', 'Party 🎉:\n\t- Cake 🎂 @due(2026-12-31)\n\t- 👨‍👩‍👧 family flag\n'),
      ('tabs and notes', 'P:\n\t- a\n\t\tnote\twith\ttabs\n\t\t\tdeeper\n'),
      ('single line', '- just one thing'),
    ]) {
      test(name, () {
        final link = buildShareLink(text)!;
        expect(link.scheme, 'https');
        expect(link.host, 'trayzero.app');
        expect(link.path, '/s');
        expect(link.fragment, startsWith('v1.'));
        expect(decodeShareLink(link), text);
        // The app's custom-scheme form carries the same fragment.
        expect(decodeShareLink(appShareLink(link.fragment)), text);
      });
    }

    test('payload is unpadded base64url', () {
      final link = buildShareLink('Trip:\n\t- ✈️ fly?/+\n')!;
      expect(link.fragment, matches(RegExp(r'^v1\.[A-Za-z0-9_-]+$')));
    });

    test('golden vector decodes the same on both sides', () {
      expect(decode('https://trayzero.app/s#v1.$goldenPayload'), goldenText);
      expect(decode('cleartray://share#v1.$goldenPayload'), goldenText);
      expect(decodeShareFragment('v1.$goldenPayload'), goldenText);
    });
  });

  group('size limit', () {
    test('a normal project fits', () {
      final text = [
        'Kitchen renovation:',
        for (var i = 0; i < 100; i++) '\t- Step $i: call the contractor',
      ].join('\n');
      final link = buildShareLink(text);
      expect(link, isNotNull);
      expect(link.toString().length, lessThanOrEqualTo(maxShareLinkLength));
    });

    test('text that cannot compress below the limit gives no link', () {
      // Random-ish text compresses poorly.
      var seed = 7;
      final noise = String.fromCharCodes([
        for (var i = 0; i < 6000; i++)
          0x21 + ((seed = (seed * 1103515245 + 12345) & 0x7fffffff) % 90),
      ]);
      expect(buildShareLink(noise), isNull);
    });

    test('empty text gives no link', () {
      expect(buildShareLink(''), isNull);
      expect(encodeSharePayload(''), isNull);
    });
  });

  group('rejects', () {
    final good = buildShareLink('P:\n\t- a\n')!.fragment;

    test('other hosts, paths and schemes', () {
      expect(decode('https://example.com/s#$good'), isNull);
      expect(decode('https://trayzero.app/x#$good'), isNull);
      expect(decode('http://trayzero.app/s#$good'), isNull);
      expect(decode('cleartray://today#$good'), isNull);
      expect(decode('mailto:a@b.c#$good'), isNull);
    });

    test('accepts www and the bare-path app form', () {
      expect(decode('https://www.trayzero.app/s#$good'), 'P:\n\t- a\n');
      expect(decode('cleartray:share#$good'), 'P:\n\t- a\n');
    });

    test('missing or empty fragment', () {
      expect(decode('https://trayzero.app/s'), isNull);
      expect(decode('https://trayzero.app/s#'), isNull);
      expect(decode('https://trayzero.app/s#v1.'), isNull);
    });

    test('unknown versions', () {
      final payload = good.substring(3);
      expect(decode('https://trayzero.app/s#v2.$payload'), isNull);
      expect(decode('https://trayzero.app/s#V1.$payload'), isNull);
      expect(decode('https://trayzero.app/s#$payload'), isNull);
    });

    test('bad base64', () {
      expect(decodeShareFragment('v1.abc+def/'), isNull);
      expect(decodeShareFragment('v1.abc='), isNull);
      expect(decodeShareFragment('v1.ab%20cd'), isNull);
      expect(decodeShareFragment('v1.abcde'), isNull); // length 1 mod 4
    });

    test('bad deflate', () {
      expect(decodeShareFragment('v1.${rawPayload([0xff, 0xff, 0xff])}'),
          isNull);
      expect(decodeShareFragment('v1.${rawPayload(utf8.encode('plain'))}'),
          isNull);
    });

    test('truncated deflate', () {
      final full = ZLibEncoder(raw: true).convert(
        utf8.encode('Groceries:\n${'\t- milk and bread\n' * 50}'),
      );
      expect(
        decodeShareFragment('v1.${rawPayload(full.sublist(0, full.length ~/ 2))}'),
        isNull,
      );
    });

    test('oversized decompressed output (zip bomb)', () {
      final bomb = List.filled(maxSharedTextBytes + 1, 0x61);
      final fragment = 'v1.${deflated(bomb)}';
      expect(fragment.length, lessThan(maxShareLinkLength));
      expect(decodeShareFragment(fragment), isNull);
      // Exactly at the limit is still accepted.
      expect(
        decodeShareFragment('v1.${deflated(bomb.sublist(1))}')?.length,
        maxSharedTextBytes,
      );
    });

    test('non-UTF-8', () {
      expect(decodeShareFragment('v1.${deflated([0x50, 0xc3, 0x28])}'), isNull);
      expect(decodeShareFragment('v1.${deflated([0xff, 0xfe])}'), isNull);
    });
  });
}
