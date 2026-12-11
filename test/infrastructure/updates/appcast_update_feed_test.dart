import 'dart:io';

import 'package:cleartray/core/app_updates.dart';
import 'package:cleartray/infrastructure/updates/appcast_update_feed.dart';
import 'package:cleartray/infrastructure/updates/shared_preferences_update_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final fixture = File('test/fixtures/updates/appcast.xml').readAsStringSync();

  group('AppcastUpdateFeed', () {
    test('fetches only the appcast, with no query or identifiers', () async {
      final requests = <http.Request>[];
      final feed = AppcastUpdateFeed(
        clientFactory: () => MockClient((request) async {
          requests.add(request);
          return http.Response(fixture, 200);
        }),
      );
      final releases = await feed.releases(UpdateOs.windows);
      expect(releases.map((r) => r.build), [80, 74]);
      final request = requests.single;
      expect(request.method, 'GET');
      expect(
        request.url.toString(),
        'https://trayzero.app/updates/appcast.xml',
      );
      expect(request.url.query, isEmpty);
      expect(request.headers.keys, isNot(contains('cookie')));
    });

    test('a failed response throws', () async {
      final feed = AppcastUpdateFeed(
        clientFactory: () =>
            MockClient((_) async => http.Response('gone', 404)),
      );
      expect(
        feed.releases(UpdateOs.linux),
        throwsA(isA<http.ClientException>()),
      );
    });
  });

  group('SharedPreferencesUpdatePreferences', () {
    test('automatic checks default to on and the rest round-trips', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = SharedPreferencesUpdatePreferences(prefs);
      expect(store.load().automatic, isTrue);
      expect(store.load().lastCheck, isNull);

      final at = DateTime(2026, 12, 10, 9);
      await store.save(
        UpdatePreferencesState(
          automatic: false,
          lastCheck: at,
          skippedBuild: 80,
          snoozedUntil: at.add(const Duration(days: 1)),
        ),
      );
      final loaded = SharedPreferencesUpdatePreferences(prefs).load();
      expect(loaded.automatic, isFalse);
      expect(loaded.lastCheck, at);
      expect(loaded.skippedBuild, 80);
      expect(loaded.snoozedUntil, at.add(const Duration(days: 1)));
    });
  });
}
