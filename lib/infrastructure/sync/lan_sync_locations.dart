import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:synchronized/synchronized.dart';

import '../../core/secret_store.dart';
import '../../core/sync_location.dart';
import '../../core/sync_storage.dart';
import '../../data/app_data_directory.dart';
import '../../domain/sync/lan_pairing_code.dart';
import '../../domain/sync/sync_key.dart';
import '../../domain/sync/sync_traffic.dart';
import 'io_sync_storage.dart';
import 'lan_bluetooth.dart';
import 'lan_discovery.dart';
import 'lan_routes.dart';
import 'lan_sync_transport.dart';
import 'sync_paths.dart';

final lanSyncLocationsProvider = Provider<LanSyncLocations>((ref) {
  throw UnimplementedError('Override at bootstrap');
});

/// Gives the existing sync engine the same storage operations for every
/// transport. Holds the host listener and the client address cache for the
/// lifetime of the app.
final class LanSyncLocations implements SyncLocations {
  LanSyncLocations({
    required SyncLocations folders,
    required SecretStore secrets,
    Future<Directory> Function() appDirectory = getAppDataDirectory,
    LanDiscovery discovery = const LanDiscovery(),
    LanBluetooth bluetooth = const LanBluetooth(),
    int preferredPort = defaultLanPort,
  }) : _preferredPort = preferredPort,
       _folders = folders,
       _secrets = secrets,
       _appDirectory = appDirectory,
       _discovery = discovery,
       _bluetooth = bluetooth;

  /// The port a host listens on when it is free, so a Wi-Fi address keeps
  /// working on networks that block Bonjour.
  static const defaultLanPort = 43871;

  /// [defaultLanPort], or 0 for any free port: tests must not meet a
  /// Trayzero that is running on the same machine.
  final int _preferredPort;
  final SyncLocations _folders;
  final SecretStore _secrets;
  final Future<Directory> Function() _appDirectory;
  final LanDiscovery _discovery;
  final _addresses = <String, _LanAddressCache>{};
  final _addressLock = Lock();
  final LanBluetooth _bluetooth;
  final _bluetoothHostingLock = Lock();
  final _listenerLock = Lock();
  bool _hostForeground = true;

  bool get canListen => _hostForeground;

  Future<void> setHostForeground(bool foreground) async {
    _hostForeground = foreground;
    if (!foreground) await _stop();
  }

  Future<bool> requestLocalNetwork() => Platform.isAndroid
      ? _discovery.requestLocalNetwork()
      : Future.value(true);
  final _bluetoothUsed = StreamController<String>.broadcast(sync: true);
  Stream<String> get bluetoothUsed => _bluetoothUsed.stream;

  Future<LanBluetoothState> bluetoothState({bool request = false}) =>
      _bluetooth.state(request: request);

  String _bluetoothKey(String hostId) => 'sync.lan.bluetooth.$hostId';

  Future<bool> bluetoothHosting(LanHostLocation location) async =>
      await _secrets.read(_bluetoothKey(location.hostId)) == 'on';

  Future<bool> setBluetoothHosting(LanHostLocation location, bool enabled) =>
      _bluetoothHostingLock.synchronized(() async {
        final active = _host;
        if (active == null || active.id != location.hostId) {
          throw const LanHostUnavailable();
        }
        if (enabled) {
          final ready = await _bluetooth.host(active.id, await active.port);
          if (!ready || !identical(_host, active)) return false;
          try {
            await _secrets.write(_bluetoothKey(active.id), 'on');
          } on Object {
            await _bluetooth.stopHost();
            rethrow;
          }
        } else {
          await _secrets.delete(_bluetoothKey(active.id));
          await _bluetooth.stopHost();
        }
        return true;
      });

  _HostedLanSync? _host;

  /// What this device has moved as a client since the last pairing, shown
  /// while the first sync runs.
  final clientTraffic = SyncTrafficMeter();

  @override
  Future<FolderLocation?> chooseFolder() => _folders.chooseFolder();

  @override
  SyncStorage open(SyncLocation location) => switch (location) {
    FolderLocation() => _folders.open(location),
    LanHostLocation(:final hostId) => IoSyncStorage(
      () => _hostDirectory(hostId),
    ),
    LanClientLocation() => _client(location),
  };

  SyncStorage _client(LanClientLocation location) {
    final name = _addressKey(location);
    final cache = _addresses.putIfAbsent(name, _LanAddressCache.new);
    Future<String?> credential() => _secrets.read(_credentialName(location));
    final routes = _routes(
      location.hostId,
      location.fingerprint,
      wifi: () async => cache.recent ?? await _savedAddress(name),
      pairedWifi: location.endpoint,
      onWifi: (address) => cache.recent = address,
      wifiOverBluetooth: (relay, session) async => LanSyncClient.wifiEndpoint(
        relay: relay,
        fingerprint: location.fingerprint,
        credential: await credential() ?? (throw const LanAccessRevoked()),
        session: session,
      ),
    );
    return LanSyncStorage(
      fingerprint: location.fingerprint,
      credential: credential,
      route: routes.request,
      traffic: clientTraffic,
      rememberWifi: (address) => _rememberAddress(name, cache, address),
    );
  }

  /// A QR gives Wi-Fi a fresh candidate. Return the address that actually
  /// responded to the paired credential, which may come from discovery.
  Future<Uri?> verifyScannedClient(
    LanClientLocation location,
    Uri? endpoint,
    Future<void> Function(SyncStorage) verify,
  ) async {
    Uri? verifiedAddress;
    final routes = _routes(
      location.hostId,
      location.fingerprint,
      wifi: () async => endpoint,
      onWifi: (address) => verifiedAddress = address,
    );
    try {
      await verify(
        LanSyncStorage(
          fingerprint: location.fingerprint,
          credential: () => _secrets.read(_credentialName(location)),
          route: routes.request,
        ),
      );
      return verifiedAddress;
    } finally {
      routes.close();
    }
  }

  Future<void> rememberScannedAddress(LanClientLocation location) async {
    final address = location.endpoint;
    if (address == null) return;
    final name = _addressKey(location);
    final cache = _addresses[name] = _LanAddressCache()..recent = address;
    await _rememberAddress(name, cache, address);
  }

  static String _addressKey(LanClientLocation location) =>
      'sync.lan.address.${location.hostId}.${location.peerId}';

  Future<Uri?> _savedAddress(String name) async {
    try {
      final value = await _secrets.read(name);
      final endpoint = value == null ? null : Uri.tryParse(value);
      if (endpoint != null && isLanSyncEndpoint(endpoint)) return endpoint;
    } on Exception {
      // A cache failure must not prevent reconnection.
    }
    return null;
  }

  Future<void> _rememberAddress(
    String name,
    _LanAddressCache cache,
    Uri address,
  ) => _addressLock.synchronized(() async {
    // A Wi-Fi operation that started before QR repair or leave may finish later.
    if (!identical(_addresses[name], cache)) return;
    try {
      if (await _savedAddress(name) != address) {
        await _secrets.write(name, address.toString());
      }
    } on Exception {
      // Keep the working address in memory if persistence is unavailable.
    }
  });

  LanRoutes _routes(
    String hostId,
    String fingerprint, {
    required Future<Uri?> Function() wifi,
    Uri? pairedWifi,
    void Function(Uri)? onWifi,
    Future<Uri?> Function(Uri, LanHttpSession)? wifiOverBluetooth,
  }) => LanRoutes(
    wifi: wifi,
    pairedWifi: pairedWifi,
    rediscover: () => discoverEndpoint(hostId),
    bluetooth: isPhoneLanHost(hostId) ? null : () => _bluetooth.connect(hostId),
    fingerprint: fingerprint,
    disconnectBluetooth: _bluetooth.disconnect,
    onWifi: onWifi,
    wifiOverBluetooth: isPhoneLanHost(hostId) ? null : wifiOverBluetooth,
    onBluetooth: () {
      clientTraffic.touch(bluetooth: true);
      if (!_bluetoothUsed.isClosed) _bluetoothUsed.add(hostId);
    },
  );

  Future<(Uri?, LanPairingResult)> pair(
    LanPairingCode code,
    String name,
  ) async {
    final routes = _routes(
      code.hostId,
      code.fingerprint,
      wifi: () async => code.endpoint,
    );
    try {
      return await routes.request(
        (endpoint, session) async => (
          session == null ? endpoint : code.endpoint,
          await LanSyncClient.pair(
            code,
            endpoint: endpoint,
            deviceName: name,
            session: session,
          ),
        ),
      );
    } finally {
      routes.close();
    }
  }

  Future<void> rememberPeer(LanClientLocation location, String credential) =>
      _secrets.write(_credentialName(location), credential);

  /// The host has already authorized the peer, even if saving its credential
  /// on this device was the step that failed.
  Future<void> discardUncommittedPeer(
    LanClientLocation location,
    String credential,
  ) => _releaseClient(location, uncommittedCredential: credential);

  static String _credentialName(LanClientLocation location) =>
      'sync-lan-client/${location.hostId}/${location.peerId}';

  Future<Uri?> discoverEndpoint(String hostId) async {
    try {
      final found = await _discovery.resolve(hostId);
      if (found != null) {
        return Uri(scheme: 'https', host: found.host, port: found.port);
      }
    } on PlatformException {
      // A scanned endpoint can still work on networks that block multicast.
    }
    return null;
  }

  Future<String?> localAddress() async {
    try {
      final address = await _discovery.localAddress();
      if (address != null) return address;
    } on PlatformException {
      // Surface the same actionable state if the network is unavailable.
    }
    return null;
  }

  Future<({LanSyncHost server, int port})> serve(
    LanHostLocation location, {
    required Future<SyncKey> Function() syncKey,
    Future<String?> Function()? hostName,
    required void Function(String path) onRemoteWrite,
  }) => _listenerLock.synchronized(() async {
    if (!_hostForeground) throw const LanHostUnavailable();
    final id = location.hostId;
    final phone = isPhoneLanHost(id);
    final address = phone ? await localAddress() : null;
    if (!_hostForeground || (phone && address == null)) {
      if (phone) await _stopListening(id);
      throw const LanHostUnavailable();
    }
    final previous = _host;
    if (phone && previous?.id == id && previous?.address != address) {
      await _stopListening(id);
    }
    if (_host case final active?) {
      if (id != active.id) throw StateError('Another sync space is hosted');
      final port = await active.port;
      await _advertise(active, port);
      await _resumeBluetooth(active, location, port);
      return (server: active.server, port: port);
    }
    final server = LanSyncHost(
      storage: open(location),
      secrets: _secrets,
      hostId: id,
      syncKey: syncKey,
      hostName: hostName,
      localAddress: phone ? null : localAddress,
      onRemoteWrite: onRemoteWrite,
    );
    final active = _HostedLanSync(
      id,
      server,
      address,
      _listen(server, address),
    );
    _host = active;
    try {
      final port = await active.port;
      await _advertise(active, port);
      await _resumeBluetooth(active, location, port);
      return (server: server, port: port);
    } on Object {
      if (identical(_host?.server, server)) _host = null;
      await server.close();
      rethrow;
    }
  });

  Future<bool> _resumeBluetooth(
    _HostedLanSync active,
    LanHostLocation location,
    int port,
  ) => _bluetoothHostingLock.synchronized(() async {
    if (isPhoneLanHost(location.hostId) ||
        !await bluetoothHosting(location) ||
        !identical(_host, active)) {
      return false;
    }
    return _bluetooth.host(active.id, port);
  });

  Future<bool> isBluetoothListening(LanHostLocation location) async {
    final active = _host;
    if (active == null || active.id != location.hostId) return false;
    return _resumeBluetooth(active, location, await active.port);
  }

  Future<LanInvitationStatus> invitationStatus(LanPairingCode code) async {
    final active = _host;
    if (active == null || active.id != code.hostId) {
      return (expiresAt: null, peer: null, traffic: null);
    }
    return active.server.invitationStatus(code.token);
  }

  Future<List<LanSyncPeer>> peers(LanHostLocation location) =>
      _withPeerRegistry(location, (server) => server.peers());

  Future<void> revokePeer(LanHostLocation location, String peerId) =>
      _withPeerRegistry(location, (server) => server.revoke(peerId));

  // Access to the saved device list does not require a Wi-Fi listener.
  Future<T> _withPeerRegistry<T>(
    LanHostLocation location,
    Future<T> Function(LanSyncHost server) use,
  ) => _listenerLock.synchronized(() {
    final active = _host;
    final server = active != null && active.id == location.hostId
        ? active.server
        : LanSyncHost(
            storage: open(location),
            secrets: _secrets,
            hostId: location.hostId,
            syncKey: () => throw const LanHostUnavailable(),
          );
    return use(server);
  });

  /// Dismisses a code for an existing listener without starting another one.
  Future<void> cancelInvitation(LanPairingCode code) async {
    final active = _host;
    if (active != null && active.id == code.hostId) {
      await active.server.cancelInvitation(code.token);
    }
  }

  Future<int> _listen(LanSyncHost server, String? hostAddress) async {
    final address = hostAddress == null ? null : InternetAddress(hostAddress);
    // Keep the endpoint useful on networks that block Bonjour. If another
    // process owns the port, Bonjour and the pairing QR carry the new port.
    try {
      return await server.start(address: address, port: _preferredPort);
    } on SocketException {
      return server.start(address: address);
    }
  }

  Future<void> _advertise(_HostedLanSync active, int port) async {
    if (!identical(_host, active)) return;
    final pending = active.advertisement ??= _discovery.advertise(
      active.id,
      port,
    );
    try {
      await pending;
    } on PlatformException {
      // Retry the next time the host is used. An initial permission prompt
      // or a network transition can outlast Bonjour's publication timeout.
      if (identical(active.advertisement, pending)) {
        active.advertisement = null;
      }
      // A QR can still connect by address when discovery is unavailable.
    }
  }

  Future<Directory> _hostDirectory(String id, {bool create = true}) async {
    checkSyncPath(id);
    if (id.contains('/')) throw ArgumentError('Invalid host ID');
    final folder = Directory(
      p.join((await _appDirectory()).path, 'lan-sync', id),
    );
    return create ? folder.create(recursive: true) : folder;
  }

  @override
  Future<void> release(SyncLocation location) async {
    switch (location) {
      case FolderLocation():
        await _folders.release(location);
      case LanClientLocation():
        await _releaseClient(location);
      case LanHostLocation(:final hostId):
        final server = await _stop(hostId);
        await _secrets.delete(_bluetoothKey(hostId));
        // Hosting creates a new identity every time. An old cache can never
        // be mistaken for another space even if cleanup fails.
        await (server ??
                LanSyncHost(
                  storage: open(location),
                  secrets: _secrets,
                  hostId: hostId,
                  syncKey: () => throw StateError('Sync is off'),
                ))
            .forget();
        final folder = await _hostDirectory(hostId, create: false);
        if (await folder.exists()) await folder.delete(recursive: true);
    }
  }

  Future<void> _releaseClient(
    LanClientLocation location, {
    String? uncommittedCredential,
  }) async {
    final addressKey = _addressKey(location);
    final cached = _addresses.remove(addressKey)?.recent;
    final name = _credentialName(location);
    try {
      final credential = uncommittedCredential ?? await _secrets.read(name);
      if (credential != null) {
        final routes = _routes(
          location.hostId,
          location.fingerprint,
          wifi: () async => cached ?? await _savedAddress(addressKey),
          pairedWifi: location.endpoint,
        );
        try {
          await routes.request(
            (endpoint, session) => LanSyncClient.revokeSelf(
              endpoint: endpoint,
              fingerprint: location.fingerprint,
              credential: credential,
              session: session,
            ),
          );
        } finally {
          routes.close();
        }
      }
    } on Exception {
      // An offline client can still leave. The host can revoke its peer.
    } finally {
      await _bluetooth.disconnect();
      await _secrets.delete(name);
      await _addressLock.synchronized(() async {
        try {
          await _secrets.delete(addressKey);
        } on Exception {
          // An unused per-peer cache cannot prevent leaving the space.
        }
      });
    }
  }

  Future<LanSyncHost?> _stop([String? hostId]) =>
      _listenerLock.synchronized(() => _stopListening(hostId));

  Future<LanSyncHost?> _stopListening(String? hostId) async {
    final active = _host;
    if (active == null || (hostId != null && active.id != hostId)) return null;
    _host = null;
    try {
      await active.port;
    } on Object {
      // The listener may have failed during startup.
    }
    try {
      await active.server.close();
    } finally {
      await _bluetoothHostingLock.synchronized(_bluetooth.stopHost);
      try {
        await _discovery.stop();
      } on PlatformException {
        // The listener is closed even if the advertisement couldn't be removed.
      }
    }
    return active.server;
  }

  /// Stops listening without forgetting the space or its paired devices.
  Future<void> close() async {
    await _stop();
    await _bluetooth.disconnect();
  }

  void dispose() {
    unawaited(_bluetoothUsed.close());
    unawaited(close().catchError((Object _) {}));
  }
}

final class _LanAddressCache {
  Uri? recent;
}

final class _HostedLanSync {
  _HostedLanSync(this.id, this.server, this.address, this.port);

  final String id;
  final LanSyncHost server;
  final String? address;
  final Future<int> port;
  Future<void>? advertisement;
}
