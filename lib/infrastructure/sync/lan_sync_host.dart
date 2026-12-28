import 'package:paired_store/paired_store.dart' hide LanPairingCode;

import '../../domain/sync/lan_pairing_code.dart';
import '../../domain/sync/sync_key.dart';
import '../../domain/sync/sync_traffic.dart';

typedef LanSyncPeer = LanPeer;

/// [traffic] is what the device that used the invitation has moved since
/// it paired, while that invitation is the current one.
typedef LanInvitationStatus = ({
  DateTime? expiresAt,
  LanSyncPeer? peer,
  SyncTraffic? traffic,
});

/// Serves one app-owned sync space. Local device sync reads and writes the
/// same underlying storage. The network never has access to arbitrary files.
final class LanSyncHost extends LanHost {
  LanSyncHost({
    required FileStore storage,
    required super.secrets,
    required super.hostId,
    required Future<SyncKey> Function() syncKey,
    super.hostName,
    super.localAddress,
    super.onRemoteWrite,
    super.onPeersChanged,
    super.now,
  }) : super(
         store: storage,
         certificateName: 'Trayzero Local Sync',
         secret: () async => (await syncKey()).text,
         allows: _allows,
         newTraffic: () => SyncTrafficMeter(now: now),
       );

  @override
  Future<LanPairingCode> invite(
    Uri? endpoint, {
    List<Uri> alternates = const [],
  }) async =>
      LanPairingCode.of(await super.invite(endpoint, alternates: alternates));

  Future<LanInvitationStatus> invitationStatus(String token) async {
    final state = await invitationState(token);
    return (
      expiresAt: state.expiresAt,
      peer: state.peer,
      traffic: (state.traffic as SyncTrafficMeter?)?.value,
    );
  }

  /// The files of a sync space (ADR 0020 §5), and nothing else.
  static bool _allows(String _, FileOperation operation, String path) {
    final segments = path.split('/');
    if (operation == FileOperation.list) {
      return switch (segments) {
        [''] || ['devices'] || ['blobs'] || ['pairing'] => true,
        ['devices' || 'pairing', _] => true,
        _ => false,
      };
    }
    return switch (segments) {
      ['space.json'] => operation == FileOperation.read,
      ['devices' || 'pairing', _, _] || ['blobs', _] => true,
      _ => false,
    };
  }
}
