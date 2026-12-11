import '../../domain/sync/sync_device.dart';
import 'joined_space.dart';

/// A device in the space, as the Sync page lists it.
final class SyncDeviceView {
  const SyncDeviceView({required this.record, required this.isThisDevice});
  final SyncDeviceRecord record;
  final bool isThisDevice;
}

/// The devices in this device's space, this one first, then the most
/// recently seen. Empty when sync is off.
final class ListSyncDevices {
  const ListSyncDevices({required JoinedSpaces spaces}) : _spaces = spaces;
  final JoinedSpaces _spaces;

  Future<List<SyncDeviceView>> call() async {
    final joined = await _spaces.open();
    if (joined == null) return const [];
    final views = [
      for (final record in await joined.space.readDevices())
        SyncDeviceView(
          record: record,
          isThisDevice: record.id == joined.deviceId,
        ),
    ];
    return views..sort((a, b) {
      if (a.isThisDevice != b.isThisDevice) return a.isThisDevice ? -1 : 1;
      return b.record.lastSeen.compareTo(a.record.lastSeen);
    });
  }
}
