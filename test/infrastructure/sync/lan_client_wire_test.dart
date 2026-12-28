import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cleartray/core/secret_store.dart';
import 'package:cleartray/domain/sync/lan_pairing_code.dart';
import 'package:cleartray/domain/sync/sync_key.dart';
import 'package:cleartray/infrastructure/sync/lan_discovery.dart';
import 'package:cleartray/infrastructure/sync/lan_sync_locations.dart';
import 'package:cleartray/infrastructure/sync/lan_sync_transport.dart';
import 'package:paired_store/paired_store.dart' show LanHost;
import 'package:paired_store/transport.dart' hide LanDiscovery;
import 'package:flutter_test/flutter_test.dart';

import '../../support/lan_released.dart';
import '../../support/sync_sim.dart';

/// What a client sends, and what it makes of each answer. The host here is
/// scripted, so it can answer as other versions or a broken one would. The
/// routes and bodies are deliberate literals.
void main() {
  final released = ReleasedLan.load();
  late _ScriptedHost host;
  late LanSyncStorage storage;
  late LanPairingCode code;

  setUp(() async {
    final identity = await LanTlsIdentity.loadOrCreate(
      released.secrets(),
      'sync.lan.identity.released-mac',
      name: 'Trayzero Local Sync',
    );
    host = await _ScriptedHost.start(identity.securityContext);
    storage = LanSyncStorage(
      fingerprint: released.fingerprint,
      credential: () async => released.credential,
      route: <T>(send) => send(host.endpoint, null),
    );
    code = LanPairingCode(
      endpoint: host.endpoint,
      fingerprint: released.fingerprint,
      hostId: released.hostId,
      token: LanPairingCode.parse(released.code).token,
    );
  });

  tearDown(() async {
    storage.close();
    await host.close();
  });

  String paired({Map<String, Object?> extra = const {}}) => jsonEncode({
    'peerId': released.peerId,
    'credential': released.credential,
    'syncKey': released.syncKey,
    ...extra,
  });

  group('sends', () {
    test('requests for files', () async {
      final bearer = 'Bearer ${released.credential}';
      host.answer(200, '["a"]');
      expect(await storage.list('devices/x'), ['a']);
      host.answer(200, '[]');
      await storage.list('');
      host.answer(200, 'data');
      expect(await storage.read('blobs/a'), utf8.encode('data'));
      host.answer(204);
      await storage.write('blobs/a', Uint8List.fromList([0, 255]));
      await storage.write('blobs/b', Uint8List(0));
      await storage.delete('blobs/a');
      await storage.reportSyncCompletion('My phone');
      expect(host.requests, [
        ('GET', '/v1/list?path=devices%2Fx', bearer, ''),
        ('GET', '/v1/list?path', bearer, ''),
        ('GET', '/v1/file?path=blobs%2Fa', bearer, ''),
        ('PUT', '/v1/file?path=blobs%2Fa', bearer, '\u0000\u00ff'),
        ('PUT', '/v1/file?path=blobs%2Fb', bearer, ''),
        ('DELETE', '/v1/file?path=blobs%2Fa', bearer, ''),
        ('POST', '/v1/peer/completion', bearer, '{"name":"My phone"}'),
      ]);
      // Hosts check an upload's size before reading it.
      expect(host.lengths[3], 2);
      expect(host.lengths[4], 0);
    });

    test('a pairing request', () async {
      host.answer(200, paired(extra: {'hostName': ' My Mac ', 'later': 1}));
      final result = await LanSyncClient.pair(code, deviceName: 'Phone');
      expect(result.peerId, released.peerId);
      expect(result.credential, released.credential);
      expect(result.syncKey, SyncKey.parse(released.syncKey));
      expect(result.hostName, 'My Mac');
      await LanSyncClient.pair(code, deviceName: 'Phone', replaces: 'old');
      expect(host.requests, [
        (
          'POST',
          '/v1/pair',
          'Bearer ${code.token}',
          '{"host":"released-mac","name":"Phone"}',
        ),
        (
          'POST',
          '/v1/pair',
          'Bearer ${code.token}',
          '{"host":"released-mac","name":"Phone","replaces":"old"}',
        ),
      ]);
    });

    test('its leave and its question for a Wi-Fi address', () async {
      host.answer(204);
      await LanSyncClient.revokeSelf(
        endpoint: host.endpoint,
        fingerprint: released.fingerprint,
        credential: released.credential,
      );
      final session = LanHttpSession(released.fingerprint);
      addTearDown(session.close);
      Future<Uri?> ask() => LanSyncClient.wifiEndpoint(
        relay: host.endpoint,
        fingerprint: released.fingerprint,
        credential: released.credential,
        session: session,
      );
      host.answer(200, '{"endpoint":"https://192.168.1.8:43871","later":1}');
      expect(await ask(), Uri.parse('https://192.168.1.8:43871'));
      expect(host.requests.map((it) => (it.$1, it.$2)), [
        ('DELETE', '/v1/peer'),
        ('GET', '/v1/peer/wifi-endpoint'),
      ]);

      // A host can't send the client elsewhere.
      for (final body in [
        '{"endpoint":"https://8.8.8.8:443"}',
        '{"endpoint":"http://192.168.1.8:80"}',
        '{"endpoint":7}',
        '{}',
      ]) {
        host.answer(200, body);
        expect(await ask(), isNull, reason: body);
      }
      host.answer(404); // As a version without this route.
      expect(await ask(), isNull);
    });
  });

  group('understands', () {
    final operations = <String, Future<Object?> Function()>{
      'list': () => storage.list('blobs'),
      'read': () => storage.read('blobs/a'),
      'write': () => storage.write('blobs/a', Uint8List.fromList([1])),
      'delete': () => storage.delete('blobs/a'),
      'completion': () => storage.reportSyncCompletion('Phone'),
    };

    test('a refused credential', () async {
      host.answer(401);
      for (final MapEntry(key: name, value: run) in operations.entries) {
        await expectLater(
          run(),
          throwsA(isA<LanAccessRevoked>()),
          reason: name,
        );
      }
      await expectLater(
        LanSyncClient.pair(code, deviceName: 'Phone'),
        throwsA(isA<LanPairingExpired>()),
      );
    });

    test('something missing', () async {
      host.answer(404);
      expect(await storage.read('blobs/a'), isNull);
      // A host too old to take reports.
      await storage.reportSyncCompletion('Phone');
      for (final name in ['list', 'write', 'delete']) {
        await expectLater(
          operations[name]!(),
          throwsA(
            isA<LanProtocolError>().having((e) => e.statusCode, 'status', 404),
          ),
          reason: name,
        );
      }
    });

    test('a request too large', () async {
      host.answer(413);
      for (final MapEntry(key: name, value: run) in operations.entries) {
        await expectLater(run(), throwsA(isA<LanBodyTooLarge>()), reason: name);
      }
    });

    test('any other status as an error, a redirect included', () async {
      for (final status in [201, 302, 400, 403, 500, 503]) {
        host.answer(status, '', {'location': '/v1/elsewhere'});
        for (final MapEntry(key: name, value: run) in operations.entries) {
          await expectLater(
            run(),
            throwsA(
              isA<LanProtocolError>().having(
                (e) => e.statusCode,
                'status',
                status,
              ),
            ),
            reason: '$name $status',
          );
        }
      }
      expect(
        host.requests.map((it) => it.$2),
        everyElement(isNot(contains('elsewhere'))),
      );
    });

    test('an error, and carries on with the next request', () async {
      host.answer(500, 'x' * 100000);
      await expectLater(
        storage.read('blobs/a'),
        throwsA(isA<LanProtocolError>()),
      );
      host.answer(200, 'fine');
      expect(await storage.read('blobs/a'), utf8.encode('fine'));
    });
  });

  group('refuses', () {
    test('a listing that names anything but plain files', () async {
      for (final body in [
        '["../secret"]',
        '["a/b"]',
        '[".hidden"]',
        '["a b"]',
        '[""]',
        '[1]',
        '{"a":1}',
        'null',
        '["a"',
        '',
      ]) {
        host.answer(200, body);
        await expectLater(
          storage.list('blobs'),
          throwsFormatException,
          reason: body,
        );
      }
    });

    test('a pairing answer that lacks something', () async {
      final locations = LanSyncLocations(
        folders: MemorySyncLocations({}),
        secrets: MemorySecretStore(),
        discovery: const _ReadyWifi(),
      );
      for (final body in [
        '',
        '[]',
        '{}',
        jsonEncode({'peerId': 'a', 'credential': 'b'}),
        paired(extra: {'syncKey': 'TZ1-WRONG'}),
        paired(extra: {'credential': 1}),
      ]) {
        host.answer(200, body);
        await expectLater(
          locations.pair(code, 'Phone'),
          throwsFormatException,
          reason: body,
        );
      }
      host.answer(200, paired(extra: {'hostName': 5}));
      final (address, result) = await locations.pair(code, 'Phone');
      expect(address, host.endpoint);
      expect(result.hostName, isNull);
    });

    test('more than it asked for', () async {
      host.answer(200, paired(extra: {'pad': 'x' * 4096}));
      await expectLater(
        LanSyncClient.pair(code, deviceName: 'Phone'),
        throwsA(isA<LanBodyTooLarge>()),
      );
      host.answer(200, '["${'a' * (8 * 1024 * 1024)}"]');
      await expectLater(storage.list('blobs'), throwsA(isA<LanBodyTooLarge>()));
    });

    test('an address outside the local network, before connecting', () async {
      for (final endpoint in ['https://8.8.8.8:443', 'http://127.0.0.1:80']) {
        final elsewhere = LanSyncStorage(
          fingerprint: released.fingerprint,
          credential: () async => released.credential,
          route: <T>(send) => send(Uri.parse(endpoint), null),
        );
        addTearDown(elsewhere.close);
        await expectLater(
          elsewhere.list('blobs'),
          throwsA(isA<LanHostUnavailable>()),
          reason: endpoint,
        );
      }
    });

    test('paths outside the space, before sending', () async {
      for (final path in ['', '..', '../a', '/a', 'a//b', '.a', 'a b']) {
        await expectLater(storage.read(path), throwsArgumentError);
        await expectLater(storage.delete(path), throwsArgumentError);
        await expectLater(
          storage.write(path, Uint8List(0)),
          throwsArgumentError,
        );
        if (path.isNotEmpty) {
          await expectLater(storage.list(path), throwsArgumentError);
        }
      }
      expect(host.requests, isEmpty);
    });

    test('to send without a credential', () async {
      final left = LanSyncStorage(
        fingerprint: released.fingerprint,
        credential: () async => null,
        route: <T>(send) => send(host.endpoint, null),
      );
      addTearDown(left.close);
      await expectLater(left.list('blobs'), throwsA(isA<LanAccessRevoked>()));
      expect(host.requests, isEmpty);
    });
  });

  test('the limits both sides rely on', () {
    expect(lanRequestTimeout, const Duration(seconds: 30));
    expect(lanConnectTimeout, const Duration(seconds: 4));
    expect(lanPairingBodyLimit, 4096);
    expect(lanListingBodyLimit, 8 * 1024 * 1024);
    expect(lanFileBodyLimit, 128 * 1024 * 1024);
    expect(LanWifiSession.idleTimeout, const Duration(seconds: 3));
    expect(LanHost.invitationLifetime, const Duration(minutes: 2));
  });
}

/// The body as Latin-1: one character per byte.
typedef _Request = (String method, String target, String? auth, String body);

final class _ReadyWifi extends LanDiscovery {
  const _ReadyWifi();

  @override
  Future<LanAccess> access({bool request = false}) async => LanAccess.granted;

  @override
  Future<bool?> hasLocalNetwork() async => true;
}

final class _ScriptedHost {
  _ScriptedHost._(this._server) {
    _server.listen((request) async {
      final body = await request.fold(
        <int>[],
        (all, part) => all..addAll(part),
      );
      lengths.add(request.contentLength);
      requests.add((
        request.method,
        request.uri.toString(),
        request.headers.value('authorization'),
        latin1.decode(body),
      ));
      try {
        final response = request.response..statusCode = _status;
        _headers.forEach(response.headers.set);
        if (_status != 204) {
          final bytes = utf8.encode(_body);
          response
            ..contentLength = bytes.length
            ..add(bytes);
        }
        await response.close();
      } on IOException {
        // The client stopped reading, as it should with too much data.
      }
    }, onError: (Object _) {});
  }

  static Future<_ScriptedHost> start(SecurityContext context) async =>
      _ScriptedHost._(
        await HttpServer.bindSecure(InternetAddress.loopbackIPv4, 0, context),
      );

  final HttpServer _server;
  final requests = <_Request>[];
  final lengths = <int>[];
  int _status = 200;
  String _body = '';
  Map<String, String> _headers = const {};

  Uri get endpoint =>
      Uri(scheme: 'https', host: '127.0.0.1', port: _server.port);

  /// Answers every request like this from now on.
  void answer(
    int status, [
    String body = '',
    Map<String, String> headers = const {},
  ]) {
    _status = status;
    _body = body;
    _headers = headers;
  }

  Future<void> close() => _server.close(force: true);
}
