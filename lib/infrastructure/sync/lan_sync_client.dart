import 'package:paired_store/transport.dart';

import '../../core/sync_storage.dart';
import '../../domain/sync/sync_key.dart';
import '../../domain/sync/sync_traffic.dart';

export 'package:paired_store/transport.dart' show LanPairingResult;

/// Trayzero hosts give each paired device the key of the sync space.
extension LanPairingSyncKey on LanPairingResult {
  /// Throws [FormatException] when the host sent something else.
  SyncKey get syncKey => SyncKey.parse(secret);
}

typedef LanSyncClient = LanClient;

/// A sync space on a nearby host.
final class LanSyncStorage extends LanStore implements SyncCompletionReporter {
  LanSyncStorage({
    required String fingerprint,
    required Future<String?> Function() credential,
    required LanRoute route,
    SyncTrafficMeter? traffic,
    Future<void> Function(Uri)? rememberWifi,
  }) : this.over(
         LanConnection(
           fingerprint: fingerprint,
           credential: credential,
           route: route,
           rememberWifi: rememberWifi,
         ),
         traffic: traffic,
       );

  LanSyncStorage.over(super.connection, {SyncTrafficMeter? super.traffic});

  @override
  Future<void> reportSyncCompletion(String deviceName) =>
      reportCompletion(deviceName);
}
