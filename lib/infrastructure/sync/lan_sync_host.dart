import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:synchronized/synchronized.dart';

import '../../core/secret_store.dart';
import '../../core/sync_storage.dart';
import '../../domain/sync/constant_time.dart';
import '../../domain/sync/device_name.dart';
import '../../domain/sync/lan_pairing_code.dart';
import '../../domain/sync/sync_key.dart';
import '../../domain/sync/sync_traffic.dart';
import 'lan_sync_protocol.dart';
import 'lan_tls_identity.dart';
import 'sync_paths.dart';

final class LanSyncPeer {
  const LanSyncPeer({
    required this.id,
    required this.name,
    this.lastCompletedAt,
  });

  final String id;
  final String name;
  final DateTime? lastCompletedAt;
}

/// [traffic] is what the device that used the invitation has moved since
/// it paired, while that invitation is the current one.
typedef LanInvitationStatus = ({
  DateTime? expiresAt,
  LanSyncPeer? peer,
  SyncTraffic? traffic,
});

/// Serves one app-owned sync space. Local device sync reads and writes the
/// same underlying storage. The network never has access to arbitrary files.
final class LanSyncHost {
  LanSyncHost({
    required SyncStorage storage,
    required SecretStore secrets,
    required this.hostId,
    required Future<SyncKey> Function() syncKey,
    Future<String?> Function()? hostName,
    Future<String?> Function()? localAddress,
    void Function(String path)? onRemoteWrite,
    void Function()? onPeersChanged,
    DateTime Function()? now,
  }) : _storage = storage,
       _secrets = secrets,
       _syncKey = syncKey,
       _hostName = hostName,
       _localAddress = localAddress,
       _onRemoteWrite = onRemoteWrite,
       _onPeersChanged = onPeersChanged,
       _now = now ?? DateTime.now;

  static const invitationLifetime = Duration(minutes: 2);
  static const _maxConcurrentTransfers = 4;

  final SyncStorage _storage;
  final SecretStore _secrets;
  final String hostId;
  final Future<SyncKey> Function() _syncKey;
  final Future<String?> Function()? _hostName;
  final Future<String?> Function()? _localAddress;
  final void Function(String path)? _onRemoteWrite;

  /// A device was paired or removed, or finished a sync.
  final void Function()? _onPeersChanged;
  final DateTime Function() _now;
  final Lock _stateLock = Lock();
  final Random _random = Random.secure();

  /// One listener per address, all on the same port, the preferred address
  /// first. A desktop has a single one on every interface.
  List<HttpServer> _servers = [];
  LanTlsIdentity? _identity;
  _Invitation? _invitation;
  Map<String, _PeerCredential> _peers = {};
  int _transfers = 0;

  String get _identityKey => 'sync.lan.identity.$hostId';
  String get _peersKey => 'sync.lan.peers.$hostId';

  bool _live(HttpServer server) => _servers.contains(server);

  Future<int> start({InternetAddress? address, int port = 0}) =>
      _stateLock.synchronized(() async {
        if (_servers.firstOrNull case final running?) return running.port;
        final identity = await _loadIdentity();
        _servers = [
          await _bind(address ?? InternetAddress.anyIPv4, port, identity),
        ];
        return _servers.first.port;
      });

  /// Listens on exactly [addresses] (never every interface, which on a phone
  /// would include mobile data), all on one port so that a single QR port
  /// and Bonjour record serve each network. Listeners on addresses that stay
  /// keep running with their connections. The port stays while any of them
  /// does; otherwise [preferredPort] is tried first. An address that can't
  /// have that port is left out: the host is still reached on the others,
  /// and the next call tries it again. Returns the port.
  Future<int> listenOn(
    List<InternetAddress> addresses, {
    int preferredPort = 0,
  }) => _stateLock.synchronized(() async {
    if (addresses.isEmpty) throw ArgumentError('No address to listen on');
    final identity = await _loadIdentity();
    final kept = {
      for (final server in _servers)
        if (addresses.contains(server.address)) server.address: server,
    };
    final previousPort = _servers.firstOrNull?.port;
    for (final server in _servers) {
      if (!kept.containsValue(server)) await server.close(force: true);
    }
    if (kept.isNotEmpty) {
      final port = kept.values.first.port;
      _servers = [
        for (final address in addresses)
          ?(kept[address] ?? await _tryBind(address, port, identity)),
      ];
      return port;
    }
    _servers = [];
    // A port every address can share: the preferred one, else the one used
    // so far. Ports the system chooses for the first address are tried a few
    // times before settling for fewer addresses.
    final candidates = [
      ...{if (preferredPort != 0) preferredPort, ?previousPort},
      0,
      0,
      0,
    ];
    for (final (index, candidate) in candidates.indexed) {
      final last = index == candidates.length - 1;
      final HttpServer first;
      try {
        first = await _bind(addresses.first, candidate, identity);
      } on SocketException {
        if (last) rethrow;
        continue;
      }
      final bound = [
        first,
        for (final address in addresses.skip(1))
          ?await _tryBind(address, first.port, identity),
      ];
      if (bound.length == addresses.length || last) {
        _servers = bound;
        return first.port;
      }
      for (final server in bound) {
        await server.close(force: true);
      }
    }
    throw StateError('No port to listen on');
  });

  /// The addresses listened on, the preferred one first. Empty on a desktop,
  /// which listens on every interface and finds its address another way.
  List<String> get addresses => [
    for (final server in _servers)
      if (server.address != InternetAddress.anyIPv4) server.address.address,
  ];

  Future<LanTlsIdentity> _loadIdentity() async {
    if (_identity case final identity?) return identity;
    final identity = await LanTlsIdentity.loadOrCreate(_secrets, _identityKey);
    _peers = await _loadPeers();
    return _identity = identity;
  }

  Future<HttpServer?> _tryBind(
    InternetAddress address,
    int port,
    LanTlsIdentity identity,
  ) async {
    try {
      return await _bind(address, port, identity);
    } on SocketException {
      return null;
    }
  }

  Future<HttpServer> _bind(
    InternetAddress address,
    int port,
    LanTlsIdentity identity,
  ) async {
    final server = await HttpServer.bindSecure(
      address,
      port,
      identity.securityContext,
    );
    server.idleTimeout = const Duration(seconds: 15);
    server.listen(
      (request) => unawaited(_serve(server, request)),
      onError: (Object _) {
        // A peer handshake or disconnect can fail without affecting
        // the listener. The peer will retry on its next sync.
      },
    );
    return server;
  }

  /// Ends an invitation that no one has used, when the addresses its code
  /// lists are no longer the ones listened on. The person is shown a new one.
  Future<void> dropUnusedInvitation() => _stateLock.synchronized(() {
    if (_invitation?.peerId == null) _invitation = null;
  });

  Future<LanPairingCode> invite(
    Uri? endpoint, {
    List<Uri> alternates = const [],
  }) => _stateLock.synchronized(() {
    final identity = _identity;
    final server = _servers.firstOrNull;
    if (identity == null ||
        server == null ||
        (endpoint != null && server.port != endpoint.port)) {
      throw const LanHostUnavailable();
    }
    // The listeners can have moved since the caller read their addresses.
    // A listener on every interface (desktops) answers any of them.
    final listening = addresses;
    final everywhere = _servers.length > listening.length;
    final endpoints = pairingEndpoints([
      for (final candidate in [?endpoint, ...alternates])
        if (candidate.port == server.port &&
            (everywhere || listening.contains(candidate.host)))
          candidate,
    ]);
    if (endpoint != null && endpoints.isEmpty) {
      throw const LanHostUnavailable();
    }
    final code = LanPairingCode(
      endpoint: endpoints.firstOrNull,
      alternates: endpoints.skip(1).toList(),
      fingerprint: identity.fingerprint,
      hostId: hostId,
      token: _newToken(32),
    );
    _invitation = _Invitation(code.token, _now().add(invitationLifetime));
    return code;
  });

  Future<LanInvitationStatus> invitationStatus(String token) =>
      _stateLock.synchronized(() {
        final invitation = _invitation;
        if (invitation == null || !_sameToken(invitation.token, token)) {
          return (expiresAt: null, peer: null, traffic: null);
        }
        final id = invitation.peerId;
        return (
          expiresAt: id == null ? invitation.expires : null,
          peer: id == null ? null : _peers[id]?.view(id),
          traffic: id == null ? null : invitation.traffic?.value,
        );
      });

  Future<void> cancelInvitation(String token) => _stateLock.synchronized(() {
    final invitation = _invitation;
    if (invitation != null && _sameToken(invitation.token, token)) {
      _invitation = null;
    }
  });

  Future<List<LanSyncPeer>> peers() => _stateLock.synchronized(() async {
    final peers = _servers.isEmpty ? await _loadPeers() : _peers;
    return [for (final entry in peers.entries) entry.value.view(entry.key)];
  });

  Future<void> revoke(String peerId) => _stateLock.synchronized(() async {
    final peers = _servers.isEmpty ? await _loadPeers() : _peers;
    if (!peers.containsKey(peerId)) return;
    final updated = Map.of(peers)..remove(peerId);
    await _savePeers(updated);
  });

  Future<void> close() => _stateLock.synchronized(_close);

  /// Leaves the space and removes the host identity and remembered devices.
  Future<void> forget() => _stateLock.synchronized(() async {
    await _close();
    await Future.wait([
      _secrets.delete(_identityKey),
      _secrets.delete(_peersKey),
    ]);
    _peers = {};
  });

  Future<void> _close() async {
    final servers = _servers;
    _servers = [];
    _identity = null;
    _invitation = null;
    for (final server in servers) {
      await server.close(force: true);
    }
  }

  Future<void> _serve(HttpServer server, HttpRequest request) async {
    final response = request.response;
    // A client that asks keeps its connection across a sync's requests: on
    // Wi-Fi a new TLS connection costs far more than the request, and over
    // the Bluetooth relay (loopback) a new one opens a radio channel. Each
    // request is still authorized on its own, so a device removed meanwhile
    // is refused on its next one. Idle connections close after 15 seconds.
    response.persistentConnection = request.persistentConnection;
    try {
      final status = await _dispatch(server, request);
      if (response.statusCode != status) response.statusCode = status;
    } on LanBodyTooLarge {
      response.statusCode = HttpStatus.requestEntityTooLarge;
    } on FormatException {
      response.statusCode = HttpStatus.badRequest;
    } on TimeoutException {
      response.statusCode = HttpStatus.requestTimeout;
    } on Exception {
      // Keep local paths, storage failures and credentials out of responses.
      response.statusCode = HttpStatus.internalServerError;
    }
    try {
      await response.close();
    } on IOException {
      // A peer can go offline while a response is in flight.
    }
  }

  Future<int> _dispatch(HttpServer server, HttpRequest request) async {
    if (!_live(server)) return HttpStatus.serviceUnavailable;
    final remote = request.connectionInfo?.remoteAddress;
    if (remote == null ||
        !isLanSyncEndpoint(Uri(scheme: 'https', host: remote.address))) {
      return HttpStatus.forbidden;
    }
    final operation = LanOperation.match(request);
    if (operation == null) return HttpStatus.notFound;
    final credential = _bearerToken(request);
    if (credential == null) return HttpStatus.unauthorized;
    if (operation == LanOperation.pair) {
      return _pair(server, request, credential);
    }
    final peerId = _authorize(credential);
    if (peerId == null) return HttpStatus.unauthorized;
    if (operation == LanOperation.wifiEndpoint) {
      // The Mac's Bluetooth relay forwards to this listener over loopback.
      if (!remote.isLoopback || request.uri.hasQuery) {
        return HttpStatus.notFound;
      }
      final address = await _localAddress?.call();
      if (address == null || !_live(server)) {
        return HttpStatus.notFound;
      }
      if (_authorize(credential) != peerId) return HttpStatus.unauthorized;
      final endpoint = Uri(scheme: 'https', host: address, port: server.port);
      if (!isLanSyncEndpoint(endpoint)) return HttpStatus.notFound;
      _writeJson(request.response, {'endpoint': endpoint.toString()});
      return operation.success;
    }
    // Only the device that just paired is shown progress for.
    final invitation = _invitation;
    final traffic = invitation != null && invitation.peerId == peerId
        ? invitation.traffic
        : null;
    // Bluetooth proxies are loopback connections.
    final bluetooth = request.connectionInfo?.remoteAddress.isLoopback ?? false;
    traffic?.touch(bluetooth: bluetooth);
    if (operation == LanOperation.revoke) {
      await revoke(peerId);
      return operation.success;
    }
    if (operation == LanOperation.completion) {
      final body = await readLanBody(
        request,
        limit: lanPairingBodyLimit,
        contentLength: request.contentLength,
      );
      final json = decodeLanJson(body);
      final name = switch (json) {
        {'name': final String value} => cleanDeviceName(value),
        _ => null,
      };
      if (name == null) return HttpStatus.badRequest;
      return _stateLock.synchronized(() async {
        if (!_live(server) || _authorize(credential) != peerId) {
          return HttpStatus.unauthorized;
        }
        await _savePeers({
          ..._peers,
          peerId: _PeerCredential(name, _peers[peerId]!.digest, _now().toUtc()),
        });
        return operation.success;
      });
    }
    final query = request.uri.queryParametersAll;
    final paths = query['path'];
    if (query.length != 1 || paths == null || paths.length != 1) {
      return HttpStatus.badRequest;
    }
    final path = paths.single;
    if (!_allowedPath(operation, path)) return HttpStatus.badRequest;
    if (_transfers >= _maxConcurrentTransfers) {
      return HttpStatus.serviceUnavailable;
    }
    _transfers += 1;
    try {
      final status = await _transfer(
        server,
        request,
        credential,
        operation,
        path,
      );
      if (status == operation.success &&
          (operation == LanOperation.read || operation == LanOperation.write)) {
        // A read here sends the file to the peer; a write receives one.
        traffic?.record(
          path,
          incoming: operation == LanOperation.write,
          bluetooth: bluetooth,
        );
      }
      return status;
    } finally {
      _transfers -= 1;
    }
  }

  Future<int> _transfer(
    HttpServer server,
    HttpRequest request,
    String credential,
    LanOperation operation,
    String path,
  ) async {
    switch (operation) {
      case LanOperation.list:
        _writeJson(request.response, await _storage.list(path));
      case LanOperation.read:
        final bytes = await _storage.read(path);
        if (bytes == null) return HttpStatus.notFound;
        if (bytes.length > lanFileBodyLimit) {
          return HttpStatus.requestEntityTooLarge;
        }
        request.response.headers.contentType = ContentType.binary;
        request.response.contentLength = bytes.length;
        request.response.add(bytes);
      case LanOperation.write:
        final bytes = await readLanBody(
          request,
          limit: lanFileBodyLimit,
          contentLength: request.contentLength,
        );
        // The host can close or revoke the peer during an upload.
        if (!_live(server) || _authorize(credential) == null) {
          return HttpStatus.unauthorized;
        }
        await _storage.write(path, bytes);
        if (_live(server)) _onRemoteWrite?.call(path);
      case LanOperation.delete:
        await _storage.delete(path);
      case LanOperation.pair:
      case LanOperation.wifiEndpoint:
      case LanOperation.completion:
      case LanOperation.revoke:
        throw StateError('Unsupported local sync transfer');
    }
    return operation.success;
  }

  Future<int> _pair(
    HttpServer server,
    HttpRequest request,
    String token,
  ) async {
    // Reject unrelated requests before reading a body.
    if (!_validInvitation(token)) return HttpStatus.unauthorized;
    final body = await readLanBody(
      request,
      limit: lanPairingBodyLimit,
      contentLength: request.contentLength,
    );
    final Object? json = decodeLanJson(body);
    if (json case {'host': final String host, 'name': final String rawName}) {
      if (host != hostId) return HttpStatus.unauthorized;
      final name = cleanDeviceName(rawName);
      if (name == null) return HttpStatus.badRequest;
      return _stateLock.synchronized(() async {
        if (!_live(server) || !_validInvitation(token)) {
          return HttpStatus.unauthorized;
        }
        final key = await _syncKey();
        final hostName = await _hostName?.call();
        final id = _newToken(16);
        final credential = '$id.${_newToken(32)}';
        // A device that left while this host was away proves which entry was
        // its own. Anything else in this field must not fail the pairing.
        final replaced = switch (json['replaces']) {
          final String old => _authorize(old),
          _ => null,
        };
        await _savePeers({
          ...Map.of(_peers)..remove(replaced),
          id: _PeerCredential(name, _credentialDigest(credential)),
        });
        // The invitation can be reused after a storage failure but never
        // after another request has successfully exchanged it.
        _invitation!
          ..peerId = id
          ..traffic = SyncTrafficMeter(now: _now);
        _writeJson(request.response, {
          'peerId': id,
          'credential': credential,
          'syncKey': key.text,
          'hostName': ?hostName,
        });
        return LanOperation.pair.success;
      });
    }
    return HttpStatus.badRequest;
  }

  bool _validInvitation(String token) {
    final current = _invitation;
    return current != null &&
        current.peerId == null &&
        _now().isBefore(current.expires) &&
        _sameToken(current.token, token);
  }

  static bool _sameToken(String expected, String supplied) =>
      constantTimeEquals(ascii.encode(expected), utf8.encode(supplied));

  String? _authorize(String credential) {
    final separator = credential.indexOf('.');
    if (separator != 22 || credential.length != 66) return null;
    final id = credential.substring(0, separator);
    final peer = _peers[id];
    if (peer == null ||
        !constantTimeEquals(
          ascii.encode(peer.digest),
          ascii.encode(_credentialDigest(credential)),
        )) {
      return null;
    }
    return id;
  }

  String _newToken(int bytes) => base64Url
      .encode(List.generate(bytes, (_) => _random.nextInt(256)))
      .replaceAll('=', '');

  Future<Map<String, _PeerCredential>> _loadPeers() async {
    final data = await _secrets.read(_peersKey);
    if (data == null) return {};
    final rows = jsonDecode(data) as Map<String, Object?>;
    return rows.map((id, json) {
      final fields = json as List<Object?>;
      return MapEntry(
        id,
        _PeerCredential(
          fields[0] as String,
          fields[1] as String,
          fields.length < 3 ? null : DateTime.tryParse(fields[2] as String),
        ),
      );
    });
  }

  Future<void> _savePeers(Map<String, _PeerCredential> updated) async {
    await _secrets.write(
      _peersKey,
      jsonEncode({
        for (final entry in updated.entries)
          entry.key: [
            entry.value.name,
            entry.value.digest,
            if (entry.value.lastCompletedAt case final at?)
              at.toUtc().toIso8601String(),
          ],
      }),
    );
    _peers = updated;
    _onPeersChanged?.call();
  }

  static String _credentialDigest(String value) =>
      sha256.convert(utf8.encode(value)).toString();

  static String? _bearerToken(HttpRequest request) {
    final header = request.headers[HttpHeaders.authorizationHeader];
    if (header == null || header.length != 1) return null;
    final value = header.single;
    if (!value.startsWith('Bearer ') || value.length > 100) return null;
    return value.substring(7);
  }

  static bool _allowedPath(LanOperation operation, String path) {
    if (!isSyncPath(path, allowRoot: operation == LanOperation.list)) {
      return false;
    }
    final segments = path.split('/');
    if (operation == LanOperation.list) {
      return switch (segments) {
        [''] || ['devices'] || ['blobs'] || ['pairing'] => true,
        ['devices' || 'pairing', _] => true,
        _ => false,
      };
    }
    return switch (segments) {
      ['space.json'] => operation == LanOperation.read,
      ['devices' || 'pairing', _, _] || ['blobs', _] => true,
      _ => false,
    };
  }

  static void _writeJson(HttpResponse response, Object value) {
    final data = utf8.encode(jsonEncode(value));
    response.headers.contentType = ContentType.json;
    response.contentLength = data.length;
    response.add(data);
  }
}

final class _PeerCredential {
  const _PeerCredential(this.name, this.digest, [this.lastCompletedAt]);

  final String name;
  final String digest;
  final DateTime? lastCompletedAt;

  LanSyncPeer view(String id) =>
      LanSyncPeer(id: id, name: name, lastCompletedAt: lastCompletedAt);
}

final class _Invitation {
  _Invitation(this.token, this.expires);

  final String token;
  final DateTime expires;
  String? peerId;

  /// Counts what the paired device moves, from when it paired.
  SyncTrafficMeter? traffic;
}
