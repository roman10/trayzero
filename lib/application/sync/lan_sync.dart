import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/id_generator.dart';
import '../../core/sync_location.dart';
import '../../data/sync/sync_space.dart';
import '../../data/sync/sync_store.dart';
import '../../domain/sync/device_name.dart';
import '../../domain/sync/lan_pairing_code.dart';
import '../../domain/sync/sync_problem.dart';
import '../../domain/sync/sync_traffic.dart';
import '../../infrastructure/sync/lan_bluetooth.dart';
import '../../infrastructure/sync/lan_sync_locations.dart';
import '../../infrastructure/sync/lan_sync_transport.dart';
import 'create_sync_space.dart';
import 'join_sync_space.dart';
import 'lan_sync_host.dart';
import 'sync_controller.dart';
import 'sync_keyring.dart';
import 'sync_providers.dart';

export '../../infrastructure/sync/lan_bluetooth.dart'
    show LanBluetoothOff, LanBluetoothPermission, LanBluetoothState;

export '../../infrastructure/sync/lan_sync_transport.dart'
    show
        LanAccessRevoked,
        LanHostUnavailable,
        LanIdentityMismatch,
        LanInvitationStatus,
        LanPairingExpired,
        LanSyncPeer;

final lanSyncProvider = Provider<LanSync>((ref) {
  return LanSync(
    store: ref.watch(syncStoreProvider),
    ids: ref.watch(idGeneratorProvider),
    locations: ref.watch(lanSyncLocationsProvider),
    hosting: ref.watch(lanSyncHostProvider),
    keyring: ref.watch(syncKeyringProvider),
    create: ref.watch(createSyncSpaceProvider),
    joinSpace: ref.watch(joinSyncSpaceProvider),
    refresh: () => ref.read(syncControllerProvider.notifier).syncNow(),
  );
});

/// Starts, joins and repairs a Wi-Fi sync connection. The sync space and its
/// merge policy belong to the same use cases as folder sync.
final class LanSync {
  LanSync({
    required SyncStore store,
    required IdGenerator ids,
    required LanSyncLocations locations,
    required LanSyncHosting hosting,
    required SyncKeyring keyring,
    required CreateSyncSpace create,
    required JoinSyncSpace joinSpace,
    required Future<void> Function() refresh,
  }) : _store = store,
       _ids = ids,
       _locations = locations,
       _hosting = hosting,
       _keyring = keyring,
       _create = create,
       _joinSpace = joinSpace,
       _refresh = refresh;

  final SyncStore _store;
  final IdGenerator _ids;
  final LanSyncLocations _locations;
  final LanSyncHosting _hosting;
  final SyncKeyring _keyring;
  final CreateSyncSpace _create;
  final JoinSyncSpace _joinSpace;
  final Future<void> Function() _refresh;
  bool _changing = false;

  Future<String> startHost(
    String deviceName, {
    bool bluetooth = false,
    bool phone = false,
  }) => _change(() async {
    await _requireOff();
    final name = _name(deviceName);
    await requestLocalNetwork();
    final address = await _locations.localAddress();
    if (address == null && !bluetooth) throw const LanHostUnavailable();
    final location = LanHostLocation(
      hostId: phone ? '$phoneLanHostPrefix${_ids.newId()}' : _ids.newId(),
    );
    try {
      // Check that the server can listen before making it the active setup.
      await _hosting.serve(location);
      if (bluetooth && !await _locations.setBluetoothHosting(location, true)) {
        throw const LanBluetoothOff();
      }
      await _create(location, deviceName: name);
    } on Object {
      await _discard(location);
      rethrow;
    }
    await _refresh();
    return _invite(location, address);
  });

  Future<void> requestLocalNetwork() async {
    if (!await _locations.requestLocalNetwork()) {
      throw const LanHostUnavailable();
    }
  }

  Future<String> pairingCode() async {
    await requestLocalNetwork();
    return _invite(await _hostLocation(), await _locations.localAddress());
  }

  Future<String> _invite(LanHostLocation location, String? address) async {
    final host = await _hosting.serve(location);
    final activeAddress = isPhoneLanHost(location.hostId)
        ? host.server.address
        : address;
    if (activeAddress == null &&
        !await _locations.isBluetoothListening(location)) {
      throw const LanHostUnavailable();
    }
    final endpoint = activeAddress == null
        ? null
        : Uri(scheme: 'https', host: activeAddress, port: host.port);
    return (await host.server.invite(endpoint)).encode();
  }

  Future<bool> bluetoothHosting() async =>
      _locations.bluetoothHosting(await _hostLocation());

  Future<bool> setBluetoothHosting(bool enabled) async {
    final location = await _hostLocation();
    await _hosting.serve(location);
    return _locations.setBluetoothHosting(location, enabled);
  }

  Future<LanBluetoothState> bluetoothState({bool request = false}) =>
      _locations.bluetoothState(request: request);

  Future<void> join(
    String qr, {
    required String deviceName,
    void Function()? onPaired,
  }) => _change(() async {
    await _requireOff();
    final name = _name(deviceName);
    final code = LanPairingCode.parse(qr);
    if (code.endpoint != null &&
        !await _locations.requestLocalNetwork() &&
        isPhoneLanHost(code.hostId)) {
      throw const LanHostUnavailable();
    }
    _locations.clientTraffic.reset();
    final (endpoint, peer) = await _locations.pair(code, name);
    _locations.clientTraffic.touch();
    final location = LanClientLocation(
      hostId: code.hostId,
      peerId: peer.peerId,
      fingerprint: code.fingerprint,
      endpoint: endpoint,
      hostName: peer.hostName,
    );
    try {
      await _locations.rememberPeer(location, peer.credential);
      await _joinSpace(location, peer.syncKey, deviceName: name);
    } on Object {
      try {
        await _locations.discardUncommittedPeer(location, peer.credential);
      } on Object {
        // A cleanup failure must not hide the original setup error.
      }
      rethrow;
    }
    onPaired?.call();
    await _refresh();
  });

  /// What this device has moved since it last joined, for the first sync's
  /// progress.
  SyncTraffic get joinTraffic => _locations.clientTraffic.value;

  Future<void> reconnect(String qr) => _change(() async {
    final state = await _store.state();
    if (state == null) throw StateError('Sync is off');
    final current = SyncLocation.decode(state.location);
    if (current is! LanClientLocation) {
      throw StateError('No LAN host is paired');
    }
    final code = LanPairingCode.parse(qr);
    if (code.hostId != current.hostId ||
        code.fingerprint != current.fingerprint) {
      throw const DifferentSyncSpace();
    }
    if (code.endpoint != null &&
        !await _locations.requestLocalNetwork() &&
        isPhoneLanHost(code.hostId)) {
      throw const LanHostUnavailable();
    }
    final key = await _keyring.read(state.spaceId);
    if (key == null) throw const MissingSyncKey();
    final verified = await _locations.verifyScannedClient(
      current,
      code.endpoint,
      (storage) async {
        await SyncSpace.open(storage, key, expectedId: state.spaceId);
      },
    );
    final updated = verified == null
        ? current
        : LanClientLocation(
            hostId: current.hostId,
            peerId: current.peerId,
            fingerprint: current.fingerprint,
            endpoint: verified,
            hostName: current.hostName,
          );
    if (!await _store.updateLocation(current, updated)) {
      throw StateError('Sync changed while reconnecting');
    }
    if (verified != null) await _locations.rememberScannedAddress(updated);
    await _refresh();
  });

  Future<LanInvitationStatus> invitationStatus(String qr) =>
      _locations.invitationStatus(LanPairingCode.parse(qr));

  Future<void> cancelPairingCode(String qr) =>
      _locations.cancelInvitation(LanPairingCode.parse(qr));

  Future<List<LanSyncPeer>> peers() async =>
      _locations.peers(await _hostLocation());

  Future<void> removePeer(String peerId) async =>
      _locations.revokePeer(await _hostLocation(), peerId);

  Future<LanHostLocation> _hostLocation() async {
    final state = await _store.state();
    if (state != null) {
      final location = SyncLocation.decode(state.location);
      if (location is LanHostLocation) return location;
    }
    throw StateError('No sync space is hosted on this device');
  }

  Future<void> _requireOff() async {
    if (await _store.state() != null) throw StateError('Sync is already on');
  }

  static String _name(String name) =>
      cleanDeviceName(name) ?? (throw ArgumentError('Blank device name'));

  Future<T> _change<T>(Future<T> Function() action) async {
    if (_changing) throw StateError('Sync setup is already changing');
    _changing = true;
    try {
      return await action();
    } finally {
      _changing = false;
    }
  }

  Future<void> _discard(SyncLocation location) async {
    try {
      await _locations.release(location);
    } on Object {
      // The original setup error is the one the user can act on.
    }
  }
}
