import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paired_store/paired_store.dart'
    show LanHosting, LanPairing, LanRelay, LanStores;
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
import 'lan_sync_transport.dart';
import 'sync_paths.dart';

final lanSyncLocationsProvider = Provider<LanSyncLocations>((ref) {
  throw UnimplementedError('Override at bootstrap');
});

/// Gives the existing sync engine the same storage operations for every
/// transport. The library connects devices over Wi-Fi; here is what is
/// Trayzero's: where a host's files are, Bluetooth, and what the screens show.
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

  /// [preferredPort] is 0 for any free port in tests, which must not meet a
  /// Trayzero that is running on the same machine.
  late final _lan = LanStores(
    secrets: _secrets,
    discovery: _discovery,
    preferredPort: _preferredPort,
    relay: _BluetoothRelay(this),
    onRelay: (hostId) {
      clientTraffic.touch(bluetooth: true);
      if (!_bluetoothUsed.isClosed) _bluetoothUsed.add(hostId);
    },
    onAnswered: (hostId) {
      if (!_hostAnswered.isClosed) _hostAnswered.add(hostId);
    },
  );
  final int _preferredPort;
  final SyncLocations _folders;
  final SecretStore _secrets;
  final Future<Directory> Function() _appDirectory;
  final LanDiscovery _discovery;
  final LanBluetooth _bluetooth;
  final _bluetoothHostingLock = Lock();

  bool get canListen => _lan.canListen;

  Future<void> setHostForeground(bool foreground) =>
      _lan.setHostForeground(foreground);

  /// Local network access. Only with [request], after the person asked for
  /// something that needs it, may the system show a prompt.
  Future<LanAccess> localNetworkAccess({bool request = false}) =>
      _lan.localNetworkAccess(request: request);

  Future<void> openWifiSettings() => _discovery.openWifiSettings();

  Future<void> openBluetoothSettings() => _discovery.openBluetoothSettings();

  /// Whether [location] can use Wi-Fi now, checked without connecting.
  Future<bool> hasWifi(SyncLocation location) async => switch (location) {
    LanHostLocation() => await _lan.hasWifiAddress(),
    LanClientLocation() => await _lan.hasWifi(),
    FolderLocation() => true,
  };

  /// This device's local addresses (Wi-Fi, its own hotspot), empty without
  /// any. Unlike [localAddresses] it throws when the system can't tell.
  Future<List<String>> readLocalAddresses() => _lan.readLocalAddresses();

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
        final active = _lan.hosting;
        if (active == null || active.hostId != location.hostId) {
          throw const LanHostUnavailable();
        }
        if (enabled) {
          final ready = await _bluetooth.host(active.hostId, await active.port);
          if (!ready || !identical(_lan.hosting, active)) return false;
          try {
            await _secrets.write(_bluetoothKey(active.hostId), 'on');
          } on Object {
            await _bluetooth.stopHost();
            rethrow;
          }
        } else {
          await _secrets.delete(_bluetoothKey(active.hostId));
          await _bluetooth.stopHost();
        }
        return true;
      });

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

  SyncStorage _client(LanClientLocation location, {required bool wifiOnly}) =>
      LanSyncStorage.over(
        _lan.connect(_pairing(location), wifiOnly: wifiOnly),
        traffic: clientTraffic,
      );

  static LanPairing _pairing(LanClientLocation location) => LanPairing(
    hostId: location.hostId,
    peerId: location.peerId,
    fingerprint: location.fingerprint,
    endpoint: location.endpoint,
  );

  /// A QR gives Wi-Fi a fresh candidate. Return the address that actually
  /// responded to the paired credential, which may come from discovery.
  Future<Uri?> verifyScannedClient(
    LanClientLocation location,
    List<Uri> endpoints,
    Future<void> Function(SyncStorage) verify,
  ) => _lan.verify(_pairing(location), endpoints, (connection) async {
    final storage = LanSyncStorage.over(connection);
    try {
      await verify(storage);
    } finally {
      storage.close();
    }
  });

  Future<void> rememberScannedAddress(LanClientLocation location) =>
      _lan.rememberAddress(_pairing(location));

  Future<(Uri?, LanPairingResult)> pair(
    LanPairingCode code,
    String name,
  ) async {
    final (address, paired) = await _lan.pair(code, name);
    paired.syncKey; // Throws now if the host didn't send a sync key.
    return (address, paired);
  }

  Future<void> rememberPeer(LanClientLocation location, String credential) =>
      _lan.rememberPeer(_pairing(location), credential);

  /// The host has already authorized the peer, even if saving its credential
  /// on this device was the step that failed.
  Future<void> discardUncommittedPeer(
    LanClientLocation location,
    String credential,
  ) => _lan.discardPeer(_pairing(location), credential);

  Future<Uri?> discoverEndpoint(String hostId) => _lan.discoverEndpoint(hostId);

  Future<String?> localAddress() => _lan.localAddress();

  /// Where a phone host listens, the preferred address first.
  Future<List<String>> localAddresses() => _lan.localAddresses();

  Future<({LanSyncHost server, int port})> serve(
    LanHostLocation location, {
    required Future<SyncKey> Function() syncKey,
    Future<String?> Function()? hostName,
    required void Function(String path) onRemoteWrite,
    void Function()? onPeersChanged,
  }) async {
    final (:host, :port) = await _lan.serve(
      location.hostId,
      () => LanSyncHost(
        storage: open(location),
        secrets: _secrets,
        hostId: location.hostId,
        syncKey: syncKey,
        hostName: hostName,
        localAddress: isPhoneLanHost(location.hostId) ? null : localAddress,
        onRemoteWrite: onRemoteWrite,
        onPeersChanged: onPeersChanged,
      ),
    );
    return (server: host, port: port);
  }

  Future<bool> _resumeBluetooth(LanHosting active) =>
      _bluetoothHostingLock.synchronized(() async {
        final location = LanHostLocation(hostId: active.hostId);
        if (isPhoneLanHost(active.hostId) ||
            !await bluetoothHosting(location) ||
            !identical(_lan.hosting, active)) {
          return false;
        }
        return _bluetooth.host(active.hostId, await active.port);
      });

  /// What is being served for [hostId], if it is.
  LanHosting? _hosting(String hostId) => switch (_lan.hosting) {
    final active? when active.hostId == hostId => active,
    _ => null,
  };

  Future<bool> isBluetoothListening(LanHostLocation location) async {
    final active = _hosting(location.hostId);
    return active != null && await _resumeBluetooth(active);
  }

  Future<LanInvitationStatus> invitationStatus(LanPairingCode code) async {
    final active = _hosting(code.hostId);
    if (active == null) return (expiresAt: null, peer: null, traffic: null);
    return (active.host as LanSyncHost).invitationStatus(code.token);
  }

  Future<List<LanSyncPeer>> peers(LanHostLocation location) =>
      _withPeerRegistry(location, (server) => server.peers());

  Future<void> revokePeer(LanHostLocation location, String peerId) =>
      _withPeerRegistry(location, (server) => server.revoke(peerId));

  // Access to the saved device list does not require a Wi-Fi listener.
  Future<T> _withPeerRegistry<T>(
    LanHostLocation location,
    Future<T> Function(LanSyncHost server) use,
  ) => _lan.withHost(location.hostId, () => _unservedHost(location), use);

  LanSyncHost _unservedHost(LanHostLocation location) => LanSyncHost(
    storage: open(location),
    secrets: _secrets,
    hostId: location.hostId,
    syncKey: () => throw const LanHostUnavailable(),
  );

  /// Dismisses a code for an existing listener without starting another one.
  Future<void> cancelInvitation(LanPairingCode code) async =>
      _hosting(code.hostId)?.host.cancelInvitation(code.token);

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
        await _lan.leave(_pairing(location));
      case LanHostLocation(:final hostId):
        final server = await _lan.stopHosting(hostId);
        await _secrets.delete(_bluetoothKey(hostId));
        // Hosting creates a new identity every time. An old cache can never
        // be mistaken for another space even if cleanup fails.
        await (server ?? _unservedHost(location)).forget();
        final folder = await _hostDirectory(hostId, create: false);
        if (await folder.exists()) await folder.delete(recursive: true);
    }
  }

  /// Stops listening without forgetting the space or its paired devices.
  Future<void> close() => _lan.close();

  void dispose() {
    unawaited(_bluetoothUsed.close());
    unawaited(_hostAnswered.close());
    unawaited(close().catchError((Object _) {}));
  }
}

/// Bluetooth for when Wi-Fi fails. Only Macs offer it.
final class _BluetoothRelay implements LanRelay {
  const _BluetoothRelay(this._locations);

  final LanSyncLocations _locations;
  LanBluetooth get _bluetooth => _locations._bluetooth;

  @override
  bool reaches(String hostId) => isMacLanHost(hostId);

  @override
  Future<Uri> connect(String hostId) => _bluetooth.connect(hostId);

  @override
  Future<void> disconnect() => _bluetooth.disconnect();

  @override
  Future<void> hostServed(LanHosting hosting) =>
      _locations._resumeBluetooth(hosting);

  @override
  Future<void> hostStopped() =>
      _locations._bluetoothHostingLock.synchronized(_bluetooth.stopHost);
}
