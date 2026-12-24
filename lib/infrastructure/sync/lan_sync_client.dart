import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import '../../core/sync_storage.dart';
import '../../domain/sync/device_name.dart';
import '../../domain/sync/lan_pairing_code.dart';
import '../../domain/sync/sync_key.dart';
import '../../domain/sync/sync_traffic.dart';
import 'lan_pairing_connect.dart';
import 'lan_probe.dart';
import 'lan_sync_protocol.dart';
import 'sync_paths.dart';

final class LanPairingResult {
  const LanPairingResult({
    required this.peerId,
    required this.credential,
    required this.syncKey,
    this.hostName,
  });

  final String peerId;
  final String credential;
  final SyncKey syncKey;
  final String? hostName;
}

abstract final class LanSyncClient {
  static Future<Uri?> wifiEndpoint({
    required Uri relay,
    required String fingerprint,
    required String credential,
    required LanHttpSession session,
  }) async {
    final data = await _request(
      relay,
      fingerprint,
      credential,
      LanOperation.wifiEndpoint,
      responseLimit: lanPairingBodyLimit,
      session: session,
      timeout: const Duration(seconds: 8),
    );
    if (data == null) return null;
    if (decodeLanJson(data) case {'endpoint': final String value}) {
      final endpoint = Uri.tryParse(value);
      if (endpoint != null && isLanSyncEndpoint(endpoint)) return endpoint;
    }
    return null;
  }

  static Future<void> revokeSelf({
    required Uri endpoint,
    required String fingerprint,
    required String credential,
    LanHttpSession? session,
  }) async {
    await _request(
      endpoint,
      fingerprint,
      credential,
      LanOperation.revoke,
      responseLimit: 0,
      session: session,
    );
  }

  /// [replaces] is a credential this host gave this device earlier and may
  /// still accept. The host removes its peer as it adds the new one.
  static Future<LanPairingResult> pair(
    LanPairingCode code, {
    required String deviceName,
    String? replaces,
    Uri? endpoint,
    LanHttpSession? session,
  }) async {
    final data = await _request(
      endpoint ?? code.endpoint ?? (throw const LanHostUnavailable()),
      code.fingerprint,
      code.token,
      LanOperation.pair,
      body: utf8.encode(
        jsonEncode({
          'host': code.hostId,
          'name': deviceName,
          'replaces': ?replaces,
        }),
      ),
      responseLimit: lanPairingBodyLimit,
      session: session,
    );
    final json = decodeLanJson(data!);
    if (json case {
      'peerId': final String peerId,
      'credential': final String credential,
      'syncKey': final String key,
    }) {
      return LanPairingResult(
        peerId: peerId,
        credential: credential,
        syncKey: SyncKey.parse(key),
        hostName: switch (json['hostName']) {
          final String name => cleanDeviceName(name),
          _ => null,
        },
      );
    }
    throw const FormatException('Invalid local sync pairing response');
  }
}

typedef LanStorageRequest =
    Future<T> Function<T>(
      Future<T> Function(Uri endpoint, LanHttpSession? session) send,
    );

/// A remote sync space, authenticated against the host fingerprint from
/// pairing on every connection. The endpoint may change as the Mac moves.
///
/// One is opened for each sync. Its Wi-Fi requests share keep-alive
/// connections ([LanWifiSession]) and the credential is read from the
/// keystore once.
final class LanSyncStorage implements SyncStorage, SyncCompletionReporter {
  LanSyncStorage({
    required String fingerprint,
    required Future<String?> Function() credential,
    required LanStorageRequest route,
    SyncTrafficMeter? traffic,
    Future<void> Function(Uri)? rememberWifi,
  }) : _fingerprint = fingerprint,
       _readCredential = credential,
       _route = route,
       _traffic = traffic,
       _rememberWifi = rememberWifi,
       _wifi = LanWifiSession(fingerprint);

  final String _fingerprint;
  final Future<String?> Function() _readCredential;
  final LanStorageRequest _route;
  final Future<void> Function(Uri)? _rememberWifi;
  final LanWifiSession _wifi;

  /// Kept for this storage's life, which is one sync: a device that pairs
  /// again or leaves opens another, or its host refuses the old one.
  String? _credential;

  /// Counts what this device moves, for the first sync's progress.
  final SyncTrafficMeter? _traffic;

  /// Ends the Wi-Fi connections now rather than when they have been idle
  /// for a while.
  void close() => _wifi.close();

  @override
  Future<List<String>> list(String folder) async {
    final data = await _withHost(
      LanOperation.list,
      folder,
      responseLimit: lanListingBodyLimit,
    );
    _traffic?.touch();
    final json = decodeLanJson(data!);
    if (json is! List ||
        !json.every(
          (name) => name is String && isSyncPath(name) && !name.contains('/'),
        )) {
      throw const FormatException('Invalid local sync directory listing');
    }
    return json.cast<String>();
  }

  @override
  Future<Uint8List?> read(String path) async {
    final bytes = await _withHost(
      LanOperation.read,
      path,
      responseLimit: lanFileBodyLimit,
    );
    if (bytes == null) {
      _traffic?.touch();
    } else {
      _traffic?.record(path, incoming: true);
    }
    return bytes;
  }

  @override
  Future<void> write(String path, Uint8List bytes) async {
    if (bytes.length > lanFileBodyLimit) throw const LanBodyTooLarge();
    await _withHost(LanOperation.write, path, body: bytes);
    _traffic?.record(path, incoming: false);
  }

  @override
  Future<void> delete(String path) async {
    await _withHost(LanOperation.delete, path);
    _traffic?.touch();
  }

  @override
  Future<void> reportSyncCompletion(String deviceName) async {
    await _withHost(
      LanOperation.completion,
      null,
      body: utf8.encode(jsonEncode({'name': deviceName})),
      rememberWifi: true,
    );
  }

  Future<Uint8List?> _withHost(
    LanOperation operation,
    String? path, {
    Uint8List? body,
    int responseLimit = 0,
    bool rememberWifi = false,
  }) async {
    if (path != null) {
      checkSyncPath(path, allowRoot: operation == LanOperation.list);
    }
    final cached = _credential;
    final credential =
        cached ??
        (_credential =
            await _readCredential() ?? (throw const LanAccessRevoked()));
    try {
      return await _exchangeWith(
        credential,
        operation,
        path,
        body: body,
        responseLimit: responseLimit,
        rememberWifi: rememberWifi,
      );
    } on LanAccessRevoked {
      if (cached == null) rethrow;
      // Pairing again during this sync replaces the credential the host
      // knows. Read it once more before telling the person access is gone.
      _credential = null;
      final current = await _readCredential();
      if (current == null || current == credential) rethrow;
      _credential = current;
      return _exchangeWith(
        current,
        operation,
        path,
        body: body,
        responseLimit: responseLimit,
        rememberWifi: rememberWifi,
      );
    }
  }

  Future<Uint8List?> _exchangeWith(
    String credential,
    LanOperation operation,
    String? path, {
    Uint8List? body,
    required int responseLimit,
    required bool rememberWifi,
  }) {
    return _route((endpoint, session) async {
      final data = await _request(
        endpoint,
        _fingerprint,
        credential,
        operation,
        path: path,
        body: body,
        responseLimit: responseLimit,
        session: session,
        wifi: session == null ? _wifi : null,
      );
      if (rememberWifi && session == null) {
        await _rememberWifi?.call(endpoint);
      }
      return data;
    });
  }
}

/// A small keep-alive pool for Bluetooth sync. An idle connection is closed
/// by HttpClient. The port can disappear when the other device moves away.
final class LanHttpSession {
  LanHttpSession(this._fingerprint);

  final String _fingerprint;
  HttpClient? _client;
  bool _identityRejected = false;

  HttpClient get client {
    if (_client case final client?) return client;
    _identityRejected = false;
    return _client = _pinnedClient(
      _fingerprint,
      onRejected: () => _identityRejected = true,
    );
  }

  void close() {
    _client?.close(force: true);
    _client = null;
  }
}

/// Keep-alive connections for the Wi-Fi requests of one [LanSyncStorage],
/// so a sync opens one TLS connection instead of one per file. Every new
/// connection passes the pin check before a request, and so a credential,
/// is sent on it; the host checks the credential on every request, so a
/// device it removed is refused on its next one.
///
/// The requests are one at a time (`LanRoutes` queues them). A failure, or a
/// request to another address, closes the connections: the next request
/// connects afresh. One that idles for [idleTimeout] closes by itself:
/// requests within a sync follow each other closely, a sync's storage isn't
/// reused by the next one, and a short idle limit also keeps a connection
/// from outliving a network move for long. It is well under the host's 15
/// seconds, so the host rarely closes a connection just as a request goes out.
final class LanWifiSession {
  LanWifiSession(this._fingerprint);

  static const idleTimeout = Duration(seconds: 3);

  final String _fingerprint;
  HttpClient? _client;
  Uri? _endpoint;
  bool _identityRejected = false;

  /// Local ports of connections that have carried a whole exchange, to tell
  /// a kept-alive connection from a new one.
  final _answered = <int>{};

  HttpClient _clientFor(Uri endpoint) {
    if (_endpoint != endpoint) close();
    _endpoint = endpoint;
    if (_client case final client?) return client;
    _identityRejected = false;
    return _client = _pinnedClient(
      _fingerprint,
      idleTimeout: idleTimeout,
      onRejected: () => _identityRejected = true,
    );
  }

  void close() {
    _client?.close(force: true);
    _client = null;
    _endpoint = null;
    _answered.clear();
  }

  /// Sends one request. One that fails on a kept-alive connection, as when
  /// the host closed it just then, is sent once more on a new connection if
  /// doing it twice is harmless (see [_repeatable]).
  Future<Uint8List?> _send(
    Uri endpoint,
    String credential,
    LanOperation operation, {
    required String? path,
    required Uint8List? body,
    required int responseLimit,
    required Duration timeout,
  }) async {
    for (var attempt = 1; ; attempt++) {
      final client = _clientFor(endpoint);
      int? port;
      var connected = false;
      try {
        // The limit is for silence, not for the whole transfer, as for a
        // request on its own connection.
        final data = await withIdleTimeout(
          timeout,
          (progress) => _exchange(
            client,
            endpoint,
            credential,
            operation,
            path: path,
            body: body,
            responseLimit: responseLimit,
            persistent: true,
            connectTimeout: lanConnectTimeout,
            opened: (connection) => port = connection?.localPort,
            progress: () {
              connected = true;
              progress();
            },
          ),
        );
        if (port case final port?) _answered.add(port);
        return data;
      } on IOException {
        final rejected = _identityRejected;
        final reused = port != null && _answered.contains(port);
        close();
        if (rejected) throw const LanIdentityMismatch();
        if (reused && attempt == 1 && _repeatable.contains(operation)) {
          continue;
        }
        throw const LanHostUnavailable();
      } on TimeoutException {
        close();
        final isFile =
            operation == LanOperation.read || operation == LanOperation.write;
        // Connected, then silent: the host is there, this file is not moving.
        if (connected && isFile) throw const LanTransferStalled();
        throw const LanHostUnavailable();
      } on Object {
        // An answer left unread can't carry the next request.
        close();
        rethrow;
      }
    }
  }

  /// Requests that leave the same result when the host gets them twice.
  /// Reads and listings change nothing; a write replaces the file with the
  /// same bytes (the host writes a temporary file and renames it); deleting
  /// a missing file is no error; a completion report or self-revocation sets
  /// what it set before. Pairing spends a one-use invitation and never uses
  /// a session.
  static const _repeatable = {
    LanOperation.list,
    LanOperation.read,
    LanOperation.write,
    LanOperation.delete,
    LanOperation.completion,
  };
}

/// With no trusted roots every certificate reaches the pin check, once for
/// each new connection.
HttpClient _pinnedClient(
  String fingerprint, {
  Duration idleTimeout = const Duration(seconds: 8),
  required void Function() onRejected,
}) => HttpClient(context: lanPinnedContext())
  ..connectionTimeout = lanConnectTimeout
  ..idleTimeout = idleTimeout
  ..findProxy = ((_) => 'DIRECT')
  ..badCertificateCallback = (certificate, _, _) {
    final matches = matchesLanPin(certificate, fingerprint);
    if (!matches) onRejected();
    return matches;
  };

/// Every certificate must pass the session's pin check. The TLS handshake
/// completes before an Authorization header can be sent. [session] is the
/// Bluetooth relay; [wifi], when given, keeps Wi-Fi connections between
/// requests, and otherwise each Wi-Fi request has its own connection.
Future<Uint8List?> _request(
  Uri endpoint,
  String fingerprint,
  String credential,
  LanOperation operation, {
  String? path,
  Uint8List? body,
  required int responseLimit,
  LanHttpSession? session,
  LanWifiSession? wifi,
  Duration? timeout,
}) async {
  if (!isLanSyncEndpoint(endpoint)) throw const LanHostUnavailable();
  if (session == null && wifi != null) {
    return wifi._send(
      endpoint,
      credential,
      operation,
      path: path,
      body: body,
      responseLimit: responseLimit,
      timeout: timeout ?? lanRequestTimeout,
    );
  }
  final active = session ?? LanHttpSession(fingerprint);
  final client = active.client;
  var connected = false;
  try {
    // The limit is for silence, not for the whole transfer: a big file on a
    // slow link keeps going while bytes move.
    return await withIdleTimeout(
      timeout ??
          (session == null ? lanRequestTimeout : const Duration(minutes: 5)),
      (progress) => _exchange(
        client,
        endpoint,
        credential,
        operation,
        path: path,
        body: body,
        responseLimit: responseLimit,
        persistent: session != null,
        connectTimeout: session != null
            ? const Duration(seconds: 12)
            : lanConnectTimeout,
        iosPairing: session == null,
        progress: () {
          connected = true;
          progress();
        },
      ),
    );
  } on IOException {
    active.close();
    if (active._identityRejected) throw const LanIdentityMismatch();
    throw const LanHostUnavailable();
  } on TimeoutException {
    active.close();
    final isFile =
        operation == LanOperation.read || operation == LanOperation.write;
    // Connected, then silent: the host is there, this file is not moving.
    if (connected && isFile) throw const LanTransferStalled();
    throw const LanHostUnavailable();
  } finally {
    if (session == null) active.close();
  }
}

Future<Uint8List?> _exchange(
  HttpClient client,
  Uri endpoint,
  String credential,
  LanOperation operation, {
  required String? path,
  required Uint8List? body,
  required int responseLimit,
  required bool persistent,
  required Duration connectTimeout,
  bool iosPairing = false,
  void Function(HttpConnectionInfo?)? opened,
  void Function()? progress,
}) async {
  final tick = progress ?? () {};
  final target = endpoint.replace(
    path: operation.route,
    queryParameters: path == null ? null : {'path': path},
  );
  Future<HttpClientRequest> open() =>
      client.openUrl(operation.method, target).timeout(connectTimeout);
  final request = Platform.isIOS && operation == LanOperation.pair && iosPairing
      ? await openIosPairingConnection(open)
      : await open();
  opened?.call(request.connectionInfo);
  tick();
  request
    ..followRedirects = false
    ..persistentConnection = persistent;
  request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $credential');
  if (body != null) {
    request.contentLength = body.length;
    // In pieces, flushed one by one, so the sender's progress shows.
    for (var at = 0; at < body.length; at += _uploadChunk) {
      request.add(
        Uint8List.sublistView(body, at, min(at + _uploadChunk, body.length)),
      );
      await request.flush();
      tick();
    }
  }
  final response = await request.close();
  tick();
  if (response.statusCode == HttpStatus.unauthorized) {
    if (operation == LanOperation.pair) throw const LanPairingExpired();
    throw const LanAccessRevoked();
  }
  if (response.statusCode == HttpStatus.notFound &&
      (operation == LanOperation.read ||
          operation == LanOperation.completion ||
          operation == LanOperation.wifiEndpoint)) {
    await response.drain<void>();
    return null;
  }
  if (response.statusCode == HttpStatus.requestEntityTooLarge) {
    throw const LanBodyTooLarge();
  }
  if (response.statusCode != operation.success) {
    throw LanProtocolError(response.statusCode);
  }
  return readLanBody(
    response,
    limit: responseLimit,
    contentLength: response.contentLength,
    onChunk: tick,
  );
}

const _uploadChunk = 64 * 1024;
