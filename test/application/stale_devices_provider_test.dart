import 'dart:convert';

import 'package:cleartray/application/sync/stale_devices.dart';
import 'package:cleartray/application/sync/sync_controller.dart';
import 'package:cleartray/application/sync/sync_providers.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/secret_store.dart';
import 'package:cleartray/core/sync_location.dart';
import 'package:cleartray/core/sync_storage.dart';
import 'package:cleartray/infrastructure/sync/lan_sync_locations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart' show TestEnv;
import '../support/sync_sim.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'a host asks its paired devices, not the records in the space',
    () async {
      final env = await TestEnv.create(now: DateTime(2026, 12, 19, 9));
      addTearDown(env.dispose);
      const location = LanHostLocation(hostId: 'mac');
      final secrets = MemorySecretStore();
      await secrets.write(
        'sync.lan.peers.mac',
        jsonEncode({
          'phone': [
            'Android phone',
            'digest',
            DateTime(2026, 12, 9, 15, 58).toUtc().toIso8601String(),
          ],
          // Paired, but it has never reported a sync.
          'tablet': ['Tablet', 'digest'],
        }),
      );
      final locations = LanSyncLocations(
        folders: MemorySyncLocations({}),
        secrets: secrets,
      );
      final container = env.container([
        secretStoreProvider.overrideWithValue(secrets),
        lanSyncLocationsProvider.overrideWithValue(locations),
      ]);
      container.listen(staleSyncDevicesProvider, (_, _) {});
      expect(await container.read(syncDeviceContactsProvider.future), isEmpty);

      await container
          .read(syncStoreProvider)
          .enable(
            deviceId: 'mac',
            spaceId: 'space',
            deviceName: 'Mac',
            location: location,
          );
      await container.read(syncControllerProvider.notifier).refresh();
      final contacts = await container.read(syncDeviceContactsProvider.future);
      expect(contacts.map((d) => d.name), ['Android phone']);
      expect(container.read(staleSyncDevicesProvider).single.id, 'phone');

      // Unpaired: gone for good.
      await locations.revokePeer(location, 'phone');
      container.invalidate(syncDeviceContactsProvider);
      await container.read(syncDeviceContactsProvider.future);
      expect(container.read(staleSyncDevicesProvider), isEmpty);
    },
  );

  test('a shared folder: read again after a sync, and as days pass', () async {
    final storage = MemorySyncStorage();
    final mac = SimDevice('mac', storage);
    final phone = SimDevice('phone', storage);
    addTearDown(mac.close);
    addTearDown(phone.close);
    await phone.enable(key: await mac.enable());
    await mac.sync();
    await phone.sync();

    late SyncController controller;
    final container = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(mac.clock),
        joinedSpacesProvider.overrideWithValue(mac.spaces),
        syncControllerProvider.overrideWith(
          (_) => controller = SyncController(
            store: mac.store,
            run: () => mac.runSync,
            leave: () async {},
            clock: mac.clock,
            localChanges: const Stream.empty(),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(staleSyncDevicesProvider, (_, _) {});
    List<String> stale() => [
      for (final d in container.read(staleSyncDevicesProvider)) d.name,
    ];

    await controller.syncNow();
    final contacts = await container.read(syncDeviceContactsProvider.future);
    expect(contacts.map((d) => d.name), ['phone']);
    expect(stale(), isEmpty);

    // No sync needed here to notice the days.
    mac.clock.advance(const Duration(days: 2));
    expect(stale(), isEmpty);
    mac.clock.advance(const Duration(days: 1));
    expect(stale(), ['phone']);

    phone.clock.advance(const Duration(days: 3));
    await phone.sync();
    expect(stale(), ['phone'], reason: 'not read yet');
    await controller.syncNow();
    expect(stale(), ['phone'], reason: 'kept while it is read again');
    await container.read(syncDeviceContactsProvider.future);
    expect(stale(), isEmpty);
  });
}
