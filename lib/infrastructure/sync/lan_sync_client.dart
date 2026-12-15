import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../../core/sync_storage.dart';
import '../../domain/sync/device_name.dart';
import '../../domain/sync/lan_pairing_code.dart';
import '../../domain/sync/sync_key.dart';
import '../../domain/sync/sync_traffic.dart';
import 'lan_pairing_connect.dart';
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

  static Future<LanPairingResult> pair(
    LanPairingCode code, {
    required String deviceName,
    Uri? endpoint,
    LanHttpSession? session,
  }) async {
    final data = await _request(
      endpoint ?? code.endpoint ?? (throw const LanHostUnavailable()),
      code.fingerprint,
      code.token,
      LanOperation.pair,
      body: utf8.encode(jsonEncode({'host': code.hostId, 'name': deviceName})),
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
final class LanSyncStorage implements SyncStorage, SyncCompletionReporter {
  const LanSyncStorage({
    required String fingerprint,
    required Future<String?> Function() credential,
    required LanStorageRequest route,
    SyncTrafficMeter? traffic,
    Future<void> Function(Uri)? rememberWifi,
  }) : _fingerprint = fingerprint,
       _credential = credential,
       _route = route,
       _traffic = traffic,
       _rememberWifi = rememberWifi;

  final String _fingerprint;
  final Future<String?> Function() _credential;
  final LanStorageRequest _route;
  final Future<void> Function(Uri)? _rememberWifi;

  /// Counts what this device moves, for the first sync's progress.
  final SyncTrafficMeter? _traffic;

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
    final credential = await _credential();
    if (credential == null) throw const LanAccessRevoked();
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
    return _client =
        HttpClient(context: SecurityContext(withTrustedRoots: false))
          ..connectionTimeout = lanConnectTimeout
          ..idleTimeout = const Duration(seconds: 8)
          ..findProxy = ((_) => 'DIRECT')
          ..badCertificateCallback = (certificate, _, _) {
            final matches =
                sha256.convert(certificate.der).toString() == _fingerprint;
            if (!matches) _identityRejected = true;
            return matches;
          };
  }

  void close() {
    _client?.close(force: true);
    _client = null;
  }
}

/// Use an empty trust store so every certificate must pass this pin check,
/// including otherwise publicly trusted certificates. The TLS handshake
/// completes before an Authorization header can be sent.
Future<Uint8List?> _request(
  Uri endpoint,
  String fingerprint,
  String credential,
  LanOperation operation, {
  String? path,
  Uint8List? body,
  required int responseLimit,
  LanHttpSession? session,
  Duration? timeout,
}) async {
  if (!isLanSyncEndpoint(endpoint)) throw const LanHostUnavailable();
  final active = session ?? LanHttpSession(fingerprint);
  final client = active.client;
  try {
    return await _exchange(
      client,
      endpoint,
      credential,
      operation,
      path: path,
      body: body,
      responseLimit: responseLimit,
      persistent: session != null,
    ).timeout(
      timeout ??
          (session == null ? lanRequestTimeout : const Duration(minutes: 5)),
    );
  } on IOException {
    active.close();
    if (active._identityRejected) throw const LanIdentityMismatch();
    throw const LanHostUnavailable();
  } on TimeoutException {
    active.close();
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
}) async {
  final target = endpoint.replace(
    path: operation.route,
    queryParameters: path == null ? null : {'path': path},
  );
  Future<HttpClientRequest> open() => client
      .openUrl(operation.method, target)
      .timeout(persistent ? const Duration(seconds: 12) : lanConnectTimeout);
  final request =
      Platform.isIOS && operation == LanOperation.pair && !persistent
      ? await openIosPairingConnection(open)
      : await open();
  request
    ..followRedirects = false
    ..persistentConnection = persistent;
  request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $credential');
  if (body != null) {
    request.contentLength = body.length;
    request.add(body);
  }
  final response = await request.close();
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
  );
}
