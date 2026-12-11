import 'dart:io';

import 'package:cleartray/core/app_updates.dart';
import 'package:cleartray/infrastructure/updates/appcast_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final fixture = File('test/fixtures/updates/appcast.xml').readAsStringSync();

  test('keeps only the items for the requested system', () {
    final windows = parseAppcast(fixture, UpdateOs.windows);
    expect(windows.map((r) => r.build), [80, 74]);
    expect(
      windows.first.downloadUrl.toString(),
      'https://github.com/roman10/trayzero/releases/download/v1.2.0/'
      'Trayzero-1.2.0-Setup.exe',
    );
    expect(windows.first.version, '1.2.0');
    expect(windows.first.critical, isFalse);
    expect(windows.first.releaseNotesUrl, isNull);

    final mac = parseAppcast(fixture, UpdateOs.macos).single;
    expect(mac.build, 80);
    expect(
      mac.releaseNotesUrl,
      Uri.parse('https://trayzero.app/releases/1.2.0'),
    );

    final linux = parseAppcast(fixture, UpdateOs.linux).single;
    expect(linux.downloadUrl.path, endsWith('.deb'));
  });

  test('reads critical updates and ignores unsafe notes links', () {
    final linux = parseAppcast(fixture, UpdateOs.linux).single;
    expect(linux.critical, isTrue);
    expect(linux.releaseNotesUrl, isNull);
    expect(parseAppcast(fixture, UpdateOs.windows)[1].critical, isTrue);
  });

  test('skips malformed items rather than failing', () {
    final builds = parseAppcast(fixture, UpdateOs.windows).map((r) => r.build);
    expect(builds, isNot(contains(90)));
    expect(builds, isNot(contains(91)));
    expect(builds, isNot(contains(92)));
  });

  test('an empty channel has no releases', () {
    const empty =
        '<?xml version="1.0" encoding="utf-8"?>'
        '<rss version="2.0" xmlns:sparkle="$sparkleNamespace">'
        '<channel><title>Trayzero</title></channel></rss>';
    expect(parseAppcast(empty, UpdateOs.windows), isEmpty);
  });

  test('an enclosure without sparkle:os is for macOS', () {
    const feed =
        '<rss version="2.0" xmlns:sparkle="$sparkleNamespace"><channel>'
        '<item><sparkle:version>5</sparkle:version>'
        '<sparkle:shortVersionString>1.0.0</sparkle:shortVersionString>'
        '<enclosure url="https://example.com/a.zip"/></item>'
        '</channel></rss>';
    expect(parseAppcast(feed, UpdateOs.macos).single.build, 5);
    expect(parseAppcast(feed, UpdateOs.windows), isEmpty);
  });

  test('a document that is not an appcast throws FormatException', () {
    expect(
      () => parseAppcast('<html><body>404</body></html>', UpdateOs.linux),
      throwsFormatException,
    );
    expect(
      () => parseAppcast('not xml at all <', UpdateOs.linux),
      throwsFormatException,
    );
  });
}
