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
import '../../infrastructure/sync/lan_discovery.dart';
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

export '../../infrastructure/sync/lan_discovery.dart' show LanAccess;

export '../../infrastructure/sync/lan_sync_transport.dart'
    show
        LanAccessRevoked,
        LanHostUnavailable,
        LanIdentityMismatch,
        LanInvitationStatus,
        LanNoWifi,
        LanPairingExpired,
        LanPermissionDenied,
        LanSyncPeer,
        LanWifiProblem;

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
    bool linux = false,
  }) => _change(() async {
    await _requireOff();
    final name = _name(deviceName);
    await _requireAccess();
    final address = await _locations.localAddress();
    if (address == null && !bluetooth) {
      throw phone ? const LanNoWifi() : const LanHostUnavailable();
    }
    final prefix = phone
        ? phoneLanHostPrefix
        : linux
        ? linuxLanHostPrefix
        : '';
    final location = LanHostLocation(hostId: '$prefix${_ids.newId()}');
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

  /// Asks the person for local network access if the system needs their
  /// answer. Only for something they tapped.
  Future<LanAccess> requestLocalNetwork() =>
      _locations.localNetworkAccess(request: true);

  /// The current answer, without asking.
  Future<LanAccess> localNetworkAccess() => _locations.localNetworkAccess();

  Future<void> openWifiSettings() => _locations.openWifiSettings();

  Future<void> openBluetoothSettings() => _locations.openBluetoothSettings();

  Future<void> _requireAccess() async {
    final access = await requestLocalNetwork();
    if (access != LanAccess.granted) {
      throw LanPermissionDenied(blocked: access == LanAccess.blocked);
    }
  }

  Future<String> pairingCode() async {
    await _requireAccess();
    return _invite(await _hostLocation(), await _locations.localAddress());
  }

  Future<String> _invite(LanHostLocation location, String? address) async {
    final host = await _hosting.serve(location);
    // A phone host can be on Wi-Fi and share its hotspot: the code lists
    // both, so it works from either network. The host leaves out what no
    // other device would use (`pairingEndpoints`).
    final addresses = isPhoneLanHost(location.hostId)
        ? host.server.addresses
        : [?address];
    if (addresses.isEmpty && !await _locations.isBluetoothListening(location)) {
      throw const LanHostUnavailable();
    }
    final endpoints = [
      for (final address in addresses)
        if (Uri(scheme: 'https', host: address, port: host.port)
            case final endpoint when isLanSyncEndpoint(endpoint))
          endpoint,
    ];
    final code = await host.server.invite(
      endpoints.firstOrNull,
      alternates: endpoints.skip(1).toList(),
    );
    return code.encode();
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

  /// Saves this device's data before a nearby join, which merges (ADR 0020
  /// §9). Call it before [join], so a backup not saved stops the join before
  /// the host's one-use code is spent; see [JoinSyncSpace.backUpForMerge],
  /// [earlier] included.
  Future<MergeBackup> backUpBeforeJoin(
    Future<void> Function() backUp, {
    MergeBackup? earlier,
  }) => _joinSpace.backUpForMerge(backUp, earlier: earlier);

  Future<bool> stillBackedUp(MergeBackup backup) =>
      _joinSpace.stillBackedUp(backup);

  /// Pairs with the host in [qr] and joins its space with Merge, the only
  /// way a nearby device joins (ADR 0020 §9), keeping the data [backedUp]
  /// holds. An edit since that backup, or any other failure before sync is
  /// on, changes nothing here, and the host is asked to drop the pairing.
  Future<void> join(
    String qr, {
    required String deviceName,
    required MergeBackup backedUp,
    void Function()? onPaired,
  }) => _change(() async {
    await _requireOff();
    final name = _name(deviceName);
    final code = LanPairingCode.parse(qr);
    // A refusal still leaves Bluetooth. Connecting reports it otherwise.
    if (code.endpoint != null) await requestLocalNetwork();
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
      await _joinSpace(
        location,
        peer.syncKey,
        deviceName: name,
        mode: JoinMode.mergeBackedUp(backedUp),
      );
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
      throw const LanWrongCode();
    }
    // A refusal still leaves Bluetooth. Connecting reports it otherwise.
    if (code.endpoint != null) await requestLocalNetwork();
    final key = await _keyring.read(state.spaceId);
    if (key == null) throw const MissingSyncKey();
    final verified = await _locations.verifyScannedClient(
      current,
      code.endpoints,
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
