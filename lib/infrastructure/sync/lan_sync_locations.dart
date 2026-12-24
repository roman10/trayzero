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
import 'lan_probe.dart';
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

  /// Local network access. Only with [request], after the person asked for
  /// something that needs it, may the system show a prompt.
  Future<LanAccess> localNetworkAccess({bool request = false}) =>
      _discovery.access(request: request);

  Future<void> openWifiSettings() => _discovery.openWifiSettings();

  Future<void> openBluetoothSettings() => _discovery.openBluetoothSettings();

  Future<LanWifiProblem?> _accessProblem() async =>
      switch (await _discovery.access()) {
        LanAccess.granted => null,
        LanAccess.denied => const LanPermissionDenied(blocked: false),
        LanAccess.blocked => const LanPermissionDenied(blocked: true),
      };

  Future<LanWifiProblem?> _clientProblem({required bool dialed}) async {
    if (await _accessProblem() case final problem?) return problem;
    final connected =
        await _discovery.hasLocalNetwork() ??
        // An address list that misses some networks (an iPhone's hotspot)
        // explains a failure but must not prevent the attempt.
        (!dialed || await _hasWifiAddress());
    return connected ? null : const LanNoWifi();
  }

  Future<bool> _hasWifiAddress() async {
    try {
      return await _discovery.localAddress() != null;
    } on Exception {
      return true; // Not known.
    }
  }

  /// Whether [location] can use Wi-Fi now, checked without connecting.
  Future<bool> hasWifi(SyncLocation location) async => switch (location) {
    LanHostLocation() => await _hasWifiAddress(),
    LanClientLocation() => await _clientProblem(dialed: true) is! LanNoWifi,
    FolderLocation() => true,
  };

  /// This device's local addresses (Wi-Fi, its own hotspot), empty without
  /// any. Unlike [localAddresses] it throws when the system can't tell.
  Future<List<String>> readLocalAddresses() => _discovery.localAddresses();

  final _bluetoothUsed = StreamController<String>.broadcast(sync: true);
  Stream<String> get bluetoothUsed => _bluetoothUsed.stream;

  /// The ID of a paired host each time it answers, on Wi-Fi or Bluetooth.
  /// [bluetoothUsed] comes earlier: before the host is asked over Bluetooth.
  Stream<String> get hostAnswered => _hostAnswered.stream;
  final _hostAnswered = StreamController<String>.broadcast(sync: true);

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
  SyncStorage open(SyncLocation location, {bool wifiOnly = false}) =>
      switch (location) {
        FolderLocation() => _folders.open(location),
        LanHostLocation(:final hostId) => IoSyncStorage(
          () => _hostDirectory(hostId),
        ),
        LanClientLocation() => _client(location, wifiOnly: wifiOnly),
      };

  SyncStorage _client(LanClientLocation location, {required bool wifiOnly}) {
    final name = _addressKey(location);
    final cache = _addresses.putIfAbsent(name, _LanAddressCache.new);
    Future<String?> credential() => _secrets.read(_credentialName(location));
    final routes = _routes(
      location.hostId,
      location.fingerprint,
      wifiOnly: wifiOnly,
      wifi: () => _knownAddresses(location, cache.recent),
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
      route: <T>(send) async {
        final answer = await routes.request<T>(send);
        if (!_hostAnswered.isClosed) _hostAnswered.add(location.hostId);
        return answer;
      },
      traffic: clientTraffic,
      rememberWifi: (address) => _rememberAddress(name, cache, address),
    );
  }

  /// A QR gives Wi-Fi a fresh candidate. Return the address that actually
  /// responded to the paired credential, which may come from discovery.
  Future<Uri?> verifyScannedClient(
    LanClientLocation location,
    List<Uri> endpoints,
    Future<void> Function(SyncStorage) verify,
  ) async {
    Uri? verifiedAddress;
    final routes = _routes(
      location.hostId,
      location.fingerprint,
      checkWifi: endpoints.isNotEmpty,
      wifi: () async => endpoints,
      onWifi: (address) => verifiedAddress = address,
    );
    final storage = LanSyncStorage(
      fingerprint: location.fingerprint,
      credential: () => _secrets.read(_credentialName(location)),
      route: routes.request,
    );
    try {
      await verify(storage);
      return verifiedAddress;
    } finally {
      storage.close();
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

  static const _maxSavedAddresses = 4;

  static String _addressKey(LanClientLocation location) =>
      'sync.lan.address.${location.hostId}.${location.peerId}';

  Future<List<Uri>> _knownAddresses(
    LanClientLocation location,
    Uri? recent,
  ) async => [
    ?recent,
    ...await _savedAddresses(_addressKey(location)),
    ?location.endpoint,
  ];

  /// One address per line, the last one that worked first. Earlier versions
  /// saved a single address.
  Future<List<Uri>> _savedAddresses(String name) async {
    try {
      final value = await _secrets.read(name);
      return [
        for (final line in (value ?? '').split('\n'))
          if (Uri.tryParse(line) case final endpoint?
              when isLanSyncEndpoint(endpoint))
            endpoint,
      ];
    } on Exception {
      // A cache failure must not prevent reconnection.
      return [];
    }
  }

  Future<void> _rememberAddress(
    String name,
    _LanAddressCache cache,
    Uri address,
  ) => _addressLock.synchronized(() async {
    // A Wi-Fi operation that started before QR repair or leave may finish later.
    if (!identical(_addresses[name], cache)) return;
    try {
      final saved = await _savedAddresses(name);
      if (saved.firstOrNull == address) return;
      // Someone moving between networks gets back to each one without
      // discovery, which some networks block.
      final addresses = {address, ...saved}.take(_maxSavedAddresses);
      await _secrets.write(name, addresses.join('\n'));
    } on Exception {
      // Keep the working address in memory if persistence is unavailable.
    }
  });

  LanRoutes _routes(
    String hostId,
    String fingerprint, {
    required Future<Iterable<Uri>> Function() wifi,
    bool race = true,
    void Function(Uri)? onWifi,
    Future<Uri?> Function(Uri, LanHttpSession)? wifiOverBluetooth,
    // A code without an address comes from a host that has only Bluetooth.
    bool checkWifi = true,
    bool wifiOnly = false,
  }) => LanRoutes(
    wifiProblem: checkWifi ? _clientProblem : null,
    wifi: wifi,
    rediscover: () => discoverEndpoint(hostId),
    probe: race
        ? (endpoint, canceled) =>
              probeLanHost(endpoint, fingerprint, canceled: canceled)
        : null,
    bluetooth: wifiOnly || isPhoneLanHost(hostId)
        ? null
        : () => _bluetooth.connect(hostId),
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
    final unrevoked = _unrevokedName(code.hostId, code.fingerprint);
    final replaces = await _unrevokedCredential(unrevoked);
    final routes = _routes(
      code.hostId,
      code.fingerprint,
      checkWifi: code.endpoint != null,
      // Whichever of the host's networks this device shares answers the
      // probe first and gets the invitation; the others don't hold it up.
      wifi: () => answeringFirst(
        code.endpoints,
        (endpoint, canceled) =>
            probeLanHost(endpoint, code.fingerprint, canceled: canceled),
      ),
      // The request retries the scanned address while iOS asks for local
      // network access. A probe would fail at once and skip that.
      race: false,
    );
    try {
      final paired = await routes.request(
        (endpoint, session) async => (
          session == null ? endpoint : code.endpoint,
          await LanSyncClient.pair(
            code,
            endpoint: endpoint,
            deviceName: name,
            replaces: replaces,
            session: session,
          ),
        ),
      );
      if (replaces != null) await _forgetUnrevoked(unrevoked);
      return paired;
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

  /// Where the credential of a peer its host may still list is kept after
  /// leaving. The fingerprint keeps a code that only borrows the host's ID
  /// from receiving it.
  static String _unrevokedName(String hostId, String fingerprint) =>
      'sync-lan-unrevoked/$hostId/$fingerprint';

  Future<String?> _unrevokedCredential(String name) async {
    try {
      return await _secrets.read(name);
    } on Exception {
      return null; // Pairing still works; the host keeps the old entry.
    }
  }

  Future<void> _keepUnrevoked(String name, String credential) async {
    try {
      await _secrets.write(name, credential);
    } on Exception {
      // The host can still revoke the peer by hand.
    }
  }

  Future<void> _forgetUnrevoked(String name) async {
    try {
      await _secrets.delete(name);
    } on Exception {
      // The host no longer accepts it and ignores it in a later pairing.
    }
  }

  Future<Uri?> discoverEndpoint(String hostId) async {
    try {
      final found = await _discovery.resolve(hostId);
      if (found != null) {
        return Uri(scheme: 'https', host: found.host, port: found.port);
      }
    } on PlatformException {
      // A scanned endpoint can still work on networks that block multicast.
      // Missing access is reported by [_clientProblem] if nothing answers.
    }
    return null;
  }

  Future<String?> localAddress() async => (await localAddresses()).firstOrNull;

  /// Where a phone host listens, the preferred address first.
  Future<List<String>> localAddresses() async {
    try {
      return await _discovery.localAddresses();
    } on PlatformException {
      // Surface the same actionable state if the network is unavailable.
      return const [];
    }
  }

  Future<({LanSyncHost server, int port})> serve(
    LanHostLocation location, {
    required Future<SyncKey> Function() syncKey,
    Future<String?> Function()? hostName,
    required void Function(String path) onRemoteWrite,
    void Function()? onPeersChanged,
  }) => _listenerLock.synchronized(() async {
    if (!_hostForeground) throw const LanHostUnavailable();
    final id = location.hostId;
    final phone = isPhoneLanHost(id);
    final addresses = phone ? await localAddresses() : const <String>[];
    final problem = phone
        ? await _accessProblem() ??
              (addresses.isEmpty ? const LanNoWifi() : null)
        : null;
    if (!_hostForeground || problem != null) {
      if (phone) await _stopListening(id);
      throw _hostForeground ? problem! : const LanHostUnavailable();
    }
    if (_host case final active?) {
      if (id != active.id) throw StateError('Another sync space is hosted');
      if (phone) await _moveListeners(active, addresses);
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
      onPeersChanged: onPeersChanged,
    );
    final active = _HostedLanSync(id, server, _listen(server, addresses));
    _host = active;
    try {
      final port = await active.port;
      active.addresses = server.addresses;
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

  Future<int> _listen(LanSyncHost server, List<String> addresses) async {
    // A phone listens only on its local networks, each on the same port.
    if (addresses.isNotEmpty) {
      return server.listenOn([
        for (final address in addresses) InternetAddress(address),
      ], preferredPort: _preferredPort);
    }
    // Keep the endpoint useful on networks that block Bonjour. If another
    // process owns the port, Bonjour and the pairing QR carry the new port.
    try {
      return await server.start(port: _preferredPort);
    } on SocketException {
      return server.start();
    }
  }

  /// Follows a phone host onto the networks it has now, keeping the
  /// listeners (and the syncs on them) of networks that stayed. A change is
  /// announced again, so Bonjour reaches a hotspot that just started, and
  /// ends a code that no one has used: it lists the old addresses.
  Future<void> _moveListeners(
    _HostedLanSync active,
    List<String> addresses,
  ) async {
    final int port;
    try {
      port = await active.port;
      if (_sameAddresses(active.addresses, addresses)) return;
      final moved = await _listen(active.server, addresses);
      active.port = Future.value(moved);
    } on Object {
      await _stopListening(active.id);
      rethrow;
    }
    final listening = active.server.addresses;
    if (_sameAddresses(active.addresses, listening) &&
        port == await active.port) {
      return; // An address that couldn't be had is tried again next time.
    }
    active.addresses = listening;
    await active.server.dropUnusedInvitation();
    if (active.advertisement != null) {
      active.advertisement = null;
      try {
        await _discovery.stop();
      } on PlatformException {
        // Announcing again replaces the old record.
      }
    }
  }

  /// The same networks, whichever comes first: a new order alone keeps the
  /// listeners and any code on screen, which still lists working addresses.
  static bool _sameAddresses(List<String> a, List<String> b) =>
      a.length == b.length && a.toSet().containsAll(b);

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
        // Kept first, so it survives the app being closed while an absent
        // host is tried.
        final unrevoked = _unrevokedName(location.hostId, location.fingerprint);
        await _keepUnrevoked(unrevoked, credential);
        final routes = _routes(
          location.hostId,
          location.fingerprint,
          wifi: () => _knownAddresses(location, cached),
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
        } on LanAccessRevoked {
          // The host has already removed this peer.
        } finally {
          routes.close();
        }
        await _forgetUnrevoked(unrevoked);
      }
    } on Exception {
      // An offline client can still leave. The host can revoke its peer, or
      // pairing again replaces it.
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
    unawaited(_hostAnswered.close());
    unawaited(close().catchError((Object _) {}));
  }
}

final class _LanAddressCache {
  Uri? recent;
}

final class _HostedLanSync {
  _HostedLanSync(this.id, this.server, this.port);

  final String id;
  final LanSyncHost server;

  /// Where a phone host listens, the preferred address first; empty on a
  /// desktop, which listens on every interface.
  List<String> addresses = const [];
  Future<int> port;
  Future<void>? advertisement;
}
