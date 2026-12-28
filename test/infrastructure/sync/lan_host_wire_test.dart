import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cleartray/core/sync_storage.dart';
import 'package:cleartray/domain/sync/lan_pairing_code.dart';
import 'package:cleartray/domain/sync/sync_key.dart';
import 'package:cleartray/infrastructure/sync/lan_sync_transport.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/lan_released.dart';

/// What a host answers, byte for byte, to requests written by hand: devices
/// with other versions send these. The routes, statuses and bodies are
/// deliberate literals.
void main() {
  final ip = InternetAddress.loopbackIPv4;
  final released = ReleasedLan.load();
  late _Files files;
  late LanSyncHost host;
  late int port;
  late HttpClient client;
  late DateTime now;
  String? localAddress;

  setUp(() async {
    files = _Files();
    now = DateTime.utc(2027);
    localAddress = '192.168.1.8';
    host = LanSyncHost(
      storage: files,
      secrets: released.secrets(),
      hostId: released.hostId,
      syncKey: () async => SyncKey.parse(released.syncKey),
      hostName: () async => 'My Mac',
      localAddress: () async => localAddress,
      now: () => now,
    );
    port = await host.start(address: ip);
    client = HttpClient()..badCertificateCallback = (_, _, _) => true;
  });

  tearDown(() async {
    client.close(force: true);
    await host.close();
  });

  Uri at(String target) => Uri.parse('https://127.0.0.1:$port$target');

  Future<_Answer> send(
    String method,
    String target, {
    String? authorization = '',
    List<int>? body,
    bool chunked = false,
  }) async {
    final request = await client.openUrl(method, at(target));
    final header = authorization == ''
        ? 'Bearer ${released.credential}'
        : authorization;
    if (header != null) request.headers.set('authorization', header);
    if (body != null) {
      if (!chunked) request.contentLength = body.length;
      request.add(body);
    }
    final response = await request.close();
    final bytes = await response.fold(
      <int>[],
      (all, part) => all..addAll(part),
    );
    return _Answer(response, bytes);
  }

  Future<_Answer> pair(LanPairingCode code, Object? body) => send(
    'POST',
    '/v1/pair',
    authorization: 'Bearer ${code.token}',
    body: utf8.encode(body is String ? body : jsonEncode(body)),
  );

  Future<LanPairingCode> invite() =>
      host.invite(Uri(scheme: 'https', host: ip.address, port: port));

  Future<SecureSocket> connect() async {
    final socket = await SecureSocket.connect(
      ip,
      port,
      onBadCertificate: (_) => true,
    );
    addTearDown(socket.destroy);
    return socket;
  }

  test('pairing', () async {
    final code = await invite();
    final answer = await pair(code, {'host': 'released-mac', 'name': 'Phone'});
    expect(answer.status, 200);
    expect(answer.type, 'application/json; charset=utf-8');
    expect(answer.length, answer.bytes.length);
    final json = answer.json as Map<String, Object?>;
    expect(json.keys, ['peerId', 'credential', 'syncKey', 'hostName']);
    final id = json['peerId']! as String;
    expect(id, matches(RegExp(r'^[A-Za-z0-9_-]{22}$')));
    expect(
      json['credential'],
      matches(RegExp('^${RegExp.escape(id)}\\.[A-Za-z0-9_-]{43}\$')),
    );
    expect(json['syncKey'], released.syncKey);
    expect(json['hostName'], 'My Mac');
    // The new device joins the ones already there.
    expect((await host.peers()).map((peer) => peer.id), {
      released.peerId,
      released.otherPeerId,
      id,
    });
  });

  test('files', () async {
    final written = await send(
      'PUT',
      '/v1/file?path=blobs%2Fa',
      body: [0, 255],
    );
    expect((written.status, written.text), (204, ''));
    expect(files.files['blobs/a'], [0, 255]);

    final listed = await send('GET', '/v1/list?path=blobs');
    expect(listed.status, 200);
    expect(listed.type, 'application/json; charset=utf-8');
    expect(utf8.decode(listed.bytes), '["a"]');

    final read = await send('GET', '/v1/file?path=blobs%2Fa');
    expect(read.status, 200);
    expect(read.type, 'application/octet-stream');
    expect(read.length, 2);
    expect(read.bytes, [0, 255]);

    for (var i = 0; i < 2; i++) {
      final deleted = await send('DELETE', '/v1/file?path=blobs%2Fa');
      expect((deleted.status, deleted.text), (204, ''));
    }
    final missing = await send('GET', '/v1/file?path=blobs%2Fa');
    expect((missing.status, missing.text), (404, ''));
    expect(utf8.decode((await send('GET', '/v1/list?path=blobs')).bytes), '[]');
  });

  test('an empty file is a file', () async {
    expect(
      (await send('PUT', '/v1/file?path=blobs%2Fa', body: [])).status,
      204,
    );
    final read = await send('GET', '/v1/file?path=blobs%2Fa');
    expect((read.status, read.length, read.text), (200, 0, ''));
  });

  test('a finished sync', () async {
    Future<int> report(String body) async => (await send(
      'POST',
      '/v1/peer/completion',
      body: utf8.encode(body),
    )).status;

    expect(await report('{"name":"  Renamed  ","later":1}'), 204);
    final peer = (await host.peers()).first;
    expect((peer.name, peer.lastCompletedAt), ('Renamed', now));
    for (final body in ['{"name":" "}', '{"name":1}', '{}', '[]', '{', '']) {
      expect(await report(body), 400, reason: body);
    }
    expect((await host.peers()).first.name, 'Renamed');
  });

  test('a device that leaves', () async {
    final left = await send('DELETE', '/v1/peer');
    expect((left.status, left.text), (204, ''));
    expect((await send('GET', '/v1/list?path=blobs')).status, 401);
    expect((await host.peers()).single.id, released.otherPeerId);
  });

  test('the Wi-Fi address, asked over Bluetooth', () async {
    final answer = await send('GET', '/v1/peer/wifi-endpoint');
    expect(answer.status, 200);
    expect(answer.json, {'endpoint': 'https://192.168.1.8:$port'});
    expect((await send('GET', '/v1/peer/wifi-endpoint?a=b')).status, 404);
    for (final address in [null, '8.8.8.8', 'mac.local']) {
      localAddress = address;
      expect(
        (await send('GET', '/v1/peer/wifi-endpoint')).status,
        404,
        reason: '$address',
      );
    }
  });

  test('anything else is not found', () async {
    for (final (method, target) in [
      ('GET', '/'),
      ('GET', '/v2/list?path=blobs'),
      ('GET', '/v1/list/?path=blobs'),
      ('POST', '/v1/list?path=blobs'),
      ('HEAD', '/v1/file?path=blobs%2Fa'),
      ('GET', '/v1/pair'),
      ('GET', '/v1/peer'),
      ('GET', '/v1/peer/completion'),
    ]) {
      expect(
        (await send(method, target)).status,
        404,
        reason: '$method $target',
      );
    }
    expect(files.requests, isEmpty);
  });

  test('no valid credential, no access', () async {
    final token = (await invite()).token;
    final [id, secret] = released.credential.split('.');
    for (final authorization in [
      null,
      'Bearer',
      'Bearer ',
      'bearer ${released.credential}',
      'Basic ${released.credential}',
      'Bearer  ${released.credential}',
      'Bearer ${released.credential}x',
      'Bearer $id',
      'Bearer $id.${'A' * 43}',
      'Bearer ${released.otherPeerId}.$secret',
      // An invitation only pairs.
      'Bearer $token',
      'Bearer ${'A' * 5000}',
    ]) {
      for (final (method, target) in [
        ('GET', '/v1/list?path=blobs'),
        ('GET', '/v1/file?path=space.json'),
        ('PUT', '/v1/file?path=blobs%2Fa'),
        ('DELETE', '/v1/file?path=blobs%2Fa'),
        ('GET', '/v1/peer/wifi-endpoint'),
        ('POST', '/v1/peer/completion'),
        ('DELETE', '/v1/peer'),
      ]) {
        final answer = await send(method, target, authorization: authorization);
        expect(
          (answer.status, answer.text),
          (401, ''),
          reason: '$method $target with $authorization',
        );
      }
    }
    // A device's credential doesn't pair another one.
    expect(
      (await send('POST', '/v1/pair', body: utf8.encode('{}'))).status,
      401,
    );
    expect(files.requests, isEmpty);
    expect(await host.peers(), hasLength(2));
  });

  test('only the places of a sync space can be reached', () async {
    Future<int> ask(String method, String? path) async => (await send(
      method,
      '/v1/file${path == null ? '' : '?path=${Uri.encodeQueryComponent(path)}'}',
      body: method == 'PUT' ? [1] : null,
    )).status;
    Future<int> list(String? path) async => (await send(
      'GET',
      '/v1/list${path == null ? '' : '?path=${Uri.encodeQueryComponent(path)}'}',
    )).status;

    for (final path in [
      '',
      'devices',
      'blobs',
      'pairing',
      'devices/a',
      'pairing/a',
    ]) {
      expect(await list(path), 200, reason: 'list "$path"');
    }
    const outside = [
      '..',
      '../secret',
      'blobs/..',
      'blobs/../../secret',
      '/etc/passwd',
      r'blobs\a',
      'blobs//a',
      'blobs/a/',
      'blobs/.hidden',
      '.hidden/a',
      'blobs/a b',
      'blobs/a\u0000',
      'blobs/a\n',
      'blobs/é',
      'other',
      'other/a',
    ];
    for (final path in [
      null,
      'space.json',
      'blobs/a',
      'devices/a/b',
      ...outside,
    ]) {
      expect(await list(path), 400, reason: 'list "$path"');
    }
    const allowed = ['devices/a/b', 'pairing/a/b', 'blobs/a'];
    const notFiles = [
      '',
      'devices',
      'devices/a',
      'blobs',
      'blobs/a/b',
      'devices/a/b/c',
    ];
    for (final method in ['GET', 'PUT', 'DELETE']) {
      for (final path in [null, ...notFiles, ...outside]) {
        expect(await ask(method, path), 400, reason: '$method "$path"');
      }
    }
    expect(files.requests.where((it) => !it.startsWith('list')), isEmpty);
    for (final path in allowed) {
      expect(await ask('PUT', path), 204, reason: path);
      expect(await ask('GET', path), 200, reason: path);
      expect(await ask('DELETE', path), 204, reason: path);
    }
    files.files['space.json'] = Uint8List.fromList([1]);
    expect(await ask('GET', 'space.json'), 200);
    expect(await ask('PUT', 'space.json'), 400);
    expect(await ask('DELETE', 'space.json'), 400);
    expect(files.files['space.json'], [1]);

    for (final query in [
      'path=blobs&path=devices',
      'path=blobs&a=b',
      'Path=blobs',
    ]) {
      expect((await send('GET', '/v1/list?$query')).status, 400, reason: query);
    }
  });

  test('a bad pairing request leaves the invitation for a good one', () async {
    final code = await invite();
    for (final (body, status) in [
      ('', 400),
      ('{', 400),
      ('[]', 400),
      ('{"host":"released-mac"}', 400),
      ('{"host":"released-mac","name":"  "}', 400),
      ('{"host":"released-mac","name":7}', 400),
      ('{"host":"another","name":"Phone"}', 401),
    ]) {
      expect((await pair(code, body)).status, status, reason: body);
    }
    expect(await host.peers(), hasLength(2));
    final answer = await pair(code, {
      'host': 'released-mac',
      'name': ' ${'n' * 60} ',
      'later': true,
    });
    expect(answer.status, 200);
    expect((await host.peers()).last.name, 'n' * 40);
    expect(
      (await pair(code, {'host': 'released-mac', 'name': 'x'})).status,
      401,
    );
  });

  group('too much data', () {
    test('is refused in a pairing request', () async {
      final code = await invite();
      String body(int length) {
        const start = '{"host":"released-mac","name":"Phone","pad":"';
        return '$start${'x' * (length - start.length - 2)}"}';
      }

      expect((await pair(code, body(4097))).status, 413);
      final chunked = await send(
        'POST',
        '/v1/pair',
        authorization: 'Bearer ${code.token}',
        body: utf8.encode(body(4097)),
        chunked: true,
      );
      expect(chunked.status, 413);
      expect((await pair(code, body(4096))).status, 200);
    });

    // dart:io holds the refusal until the device has sent all it announced.
    // Clients check the size before they send.
    test('is refused in an upload', () async {
      const size = 128 * 1024 * 1024 + 1;
      final request = await client.putUrl(
        Uri.parse('https://127.0.0.1:$port/v1/file?path=blobs%2Fa'),
      );
      request.headers.set('authorization', 'Bearer ${released.credential}');
      request.contentLength = size;
      final part = Uint8List(1024 * 1024);
      await request.addStream(
        Stream.fromIterable([
          for (var i = 0; i < 128; i++) part,
          [0],
        ]),
      );
      expect((await request.close()).statusCode, 413);
      expect(files.requests, isEmpty);
    });
  });

  test('an upload cut short changes nothing', () async {
    files.files['blobs/a'] = Uint8List.fromList([1]);
    final socket = await connect();
    socket.write(
      'PUT /v1/file?path=blobs%2Fa HTTP/1.1\r\n'
      'Host: x\r\n'
      'Authorization: Bearer ${released.credential}\r\n'
      'Content-Length: 10\r\n\r\nhalf',
    );
    await socket.flush();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    socket.destroy();
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect((await send('GET', '/v1/file?path=blobs%2Fa')).bytes, [1]);
    expect(files.requests, ['read blobs/a']);
  });

  test('a storage failure tells the device nothing about it', () async {
    files.failure = const FileSystemException(
      'denied',
      '/Users/someone/secret',
    );
    for (final (method, target) in [
      ('GET', '/v1/list?path=blobs'),
      ('GET', '/v1/file?path=blobs%2Fa'),
      ('DELETE', '/v1/file?path=blobs%2Fa'),
    ]) {
      final answer = await send(method, target);
      expect((answer.status, answer.text), (500, ''), reason: target);
    }
    files.failure = null;
    expect((await send('GET', '/v1/list?path=blobs')).status, 200);
  });

  test('a fifth transfer at once is told to come back', () async {
    final hold = files.hold = Completer<void>();
    final waiting = [
      for (var i = 0; i < 4; i++) send('GET', '/v1/list?path=blobs'),
    ];
    while (files.requests.length < 4) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    expect((await send('GET', '/v1/list?path=blobs')).status, 503);
    hold.complete();
    expect(
      (await Future.wait(waiting)).map((it) => it.status),
      everyElement(200),
    );
    expect((await send('GET', '/v1/list?path=blobs')).status, 200);
  });

  group('a connection', () {
    String request({String? connection}) =>
        'GET /v1/list?path=blobs HTTP/1.1\r\n'
        'Host: x\r\n'
        'Authorization: Bearer ${released.credential}\r\n'
        '${connection == null ? '' : 'Connection: $connection\r\n'}\r\n';

    test('closes when the device asks, as 1.0.12 does on Wi-Fi', () async {
      final socket = await connect();
      socket.write(request(connection: 'close'));
      // Completes only once the host has closed it.
      final answer = await utf8.decoder
          .bind(socket)
          .join()
          .timeout(const Duration(seconds: 3));
      expect(answer, startsWith('HTTP/1.1 200 '));
      expect(answer.toLowerCase(), contains('connection: close'));
      expect(answer, endsWith('[]'));
    });

    test('otherwise stays for longer than a client keeps it idle', () async {
      final socket = await connect();
      final answers = StreamIterator(utf8.decoder.bind(socket));
      socket.write(request());
      expect(await answers.moveNext(), isTrue);
      expect(answers.current, startsWith('HTTP/1.1 200 '));
      await Future<void>.delayed(const Duration(seconds: 4));
      socket.write(request());
      expect(
        await answers.moveNext().timeout(const Duration(seconds: 3)),
        isTrue,
      );
      expect(answers.current, startsWith('HTTP/1.1 200 '));
    });
  });
}

final class _Answer {
  _Answer(HttpClientResponse response, this.bytes)
    : status = response.statusCode,
      type = response.headers.value('content-type'),
      length = response.contentLength;

  final int status;
  final String? type;
  final int length;
  final List<int> bytes;

  String get text => utf8.decode(bytes);
  Object? get json => jsonDecode(text);
}

final class _Files implements SyncStorage {
  final _inner = MemorySyncStorage();
  final requests = <String>[];
  Exception? failure;
  Completer<void>? hold;

  Map<String, Uint8List> get files => _inner.files;

  Future<T> _do<T>(String request, Future<T> Function() run) async {
    requests.add(request);
    await hold?.future;
    if (failure case final failure?) throw failure;
    return run();
  }

  @override
  Future<List<String>> list(String folder) =>
      _do('list $folder', () => _inner.list(folder));

  @override
  Future<Uint8List?> read(String path) =>
      _do('read $path', () => _inner.read(path));

  @override
  Future<void> write(String path, Uint8List bytes) =>
      _do('write $path', () => _inner.write(path, bytes));

  @override
  Future<void> delete(String path) =>
      _do('delete $path', () => _inner.delete(path));
}
