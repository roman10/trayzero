import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/sync_location.dart';
import '../../domain/sync/stale_devices.dart';
import '../../infrastructure/sync/lan_sync_locations.dart';
import '../current_time.dart';
import 'lan_sync_host.dart';
import 'sync_controller.dart';
import 'sync_providers.dart';

export '../../domain/sync/stale_devices.dart' show DeviceContact;

/// The other devices this one syncs with and when each last did; empty while
/// sync is off. Read once, then again only after a sync here and when a
/// paired device reports one.
///
/// A host asks its registry of paired devices: only those still paired are in
/// it, and their times are by this device's own clock. Nothing links them to
/// the device records in the space, which also hold devices removed since. A
/// shared folder has only those records. A device paired to a host learns
/// nothing of the others here: the host is the one to say.
final syncDeviceContactsProvider =
    FutureProvider.autoDispose<List<DeviceContact>>((ref) async {
      if (!syncPreviewEnabled) return const [];
      // The time of the last sync is here to read again after each.
      final (location: stored, at: _) = ref.watch(
        syncControllerProvider.select(
          (s) => (location: s.membership?.location.encode(), at: s.lastSuccess),
        ),
      );
      if (stored == null) return const [];
      switch (SyncLocation.decode(stored)) {
        case final LanHostLocation location:
          final changes = ref
              .watch(lanSyncHostProvider)
              .peersChanged
              .listen((_) => ref.invalidateSelf());
          ref.onDispose(() => unawaited(changes.cancel()));
          final peers = await ref
              .watch(lanSyncLocationsProvider)
              .peers(location);
          return [
            for (final peer in peers)
              if (peer.lastCompletedAt case final at?)
                (id: peer.id, name: peer.name, lastSynced: at),
          ];
        case FolderLocation():
          final joined = await ref.watch(joinedSpacesProvider).open();
          if (joined == null) return const [];
          final others = await joined.space.peerRecords(
            except: joined.deviceId,
          );
          return [
            for (final record in others.records)
              (id: record.id, name: record.name, lastSynced: record.lastSeen),
          ];
        case LanClientLocation():
          return const [];
      }
    });

/// The devices whose changes may be missing here (see [staleDevices]); moves
/// on with the day.
final staleSyncDevicesProvider = Provider.autoDispose<List<DeviceContact>>((
  ref,
) {
  final contacts = ref.watch(syncDeviceContactsProvider).valueOrNull;
  if (contacts == null || contacts.isEmpty) return const [];
  return staleDevices(contacts, ref.watch(currentTimeProvider));
});
