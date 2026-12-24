import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/sync_location.dart';
import '../../data/sync/sync_store.dart';
import '../../domain/sync/sync_problem.dart';
import '../../infrastructure/sync/lan_sync_locations.dart';
import '../../infrastructure/sync/lan_sync_transport.dart';
import 'sync_keyring.dart';
import 'sync_providers.dart';

final lanSyncHostProvider = Provider<LanSyncHosting>((ref) {
  final hosting = LanSyncHosting(
    ref.watch(syncStoreProvider),
    ref.watch(syncKeyringProvider),
    ref.watch(lanSyncLocationsProvider),
  );
  ref.onDispose(hosting.dispose);
  return hosting;
});

/// Keeps the listener tied to the selected space and reports remote changes
/// to the same controller that handles edits made on the hosting device.
final class LanSyncHosting {
  LanSyncHosting(this._store, this._keyring, this._locations);

  final SyncStore _store;
  final SyncKeyring _keyring;
  final LanSyncLocations _locations;
  final _remoteChanges = StreamController<void>.broadcast();
  final _peersChanged = StreamController<void>.broadcast();

  Stream<void> get remoteChanges => _remoteChanges.stream;

  /// Paired devices changed: one was added or removed, or finished a sync.
  Stream<void> get peersChanged => _peersChanged.stream;

  Future<void> setForeground(bool foreground) =>
      _locations.setHostForeground(foreground);

  Future<void> prepare(LanHostLocation location) async {
    if (_locations.canListen) await serve(location);
  }

  Future<({LanSyncHost server, int port})> serve(LanHostLocation location) =>
      _locations.serve(
        location,
        syncKey: () async {
          final state = await _store.state();
          if (state == null) throw const MissingSyncKey();
          final hosted = SyncLocation.decode(state.location);
          if (hosted is! LanHostLocation || hosted.hostId != location.hostId) {
            throw const MissingSyncKey();
          }
          return await _keyring.read(state.spaceId) ??
              (throw const MissingSyncKey());
        },
        hostName: () async => (await _store.state())?.deviceName,
        onRemoteWrite: (path) {
          if (!_remoteChanges.isClosed &&
              (path.endsWith('.tzlog') || path.startsWith('blobs/'))) {
            _remoteChanges.add(null);
          }
        },
        onPeersChanged: () {
          if (!_peersChanged.isClosed) _peersChanged.add(null);
        },
      );

  void dispose() {
    unawaited(_remoteChanges.close());
    unawaited(_peersChanged.close());
  }
}
