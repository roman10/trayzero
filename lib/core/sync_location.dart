import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sync_storage.dart';

/// Where this device reaches its sync space (ADR 0020 §8). Kept on the
/// device only: another device may reach the same space another way.
sealed class SyncLocation {
  const SyncLocation();

  /// What to show the person, e.g. the folder's name.
  String get label;

  String encode() => jsonEncode(switch (this) {
    FolderLocation(:final handle, :final label) => {
      'kind': 'folder',
      'handle': handle,
      'label': label,
    },
    LanHostLocation(:final hostId) => {'kind': 'lanHost', 'hostId': hostId},
    LanClientLocation(
      :final hostId,
      :final peerId,
      :final fingerprint,
      :final endpoint,
      :final hostName,
    ) =>
      {
        'kind': 'lanClient',
        'hostId': hostId,
        'peerId': peerId,
        'fingerprint': fingerprint,
        'endpoint': ?endpoint?.toString(),
        'hostName': ?hostName,
      },
  });

  /// Reads [encode]'s form; throws [FormatException] for anything else.
  static SyncLocation decode(String text) {
    final json = jsonDecode(text);
    if (json is Map<String, Object?>) {
      if (json case {
        'kind': 'folder',
        'handle': final String handle,
        'label': final String label,
      }) {
        return FolderLocation(handle: handle, label: label);
      }
      if (json case {'kind': 'lanHost', 'hostId': final String hostId}) {
        return LanHostLocation(hostId: hostId);
      }
      if (json case {
        'kind': 'lanClient',
        'hostId': final String hostId,
        'peerId': final String peerId,
        'fingerprint': final String fingerprint,
      }) {
        return LanClientLocation(
          hostId: hostId,
          peerId: peerId,
          fingerprint: fingerprint,
          endpoint: switch (json['endpoint']) {
            final String endpoint => Uri.parse(endpoint),
            null => null,
            _ => throw const FormatException('Invalid local sync endpoint'),
          },
          hostName: switch (json['hostName']) {
            final String name => name,
            _ => null,
          },
        );
      }
    }
    throw const FormatException('Unknown sync location');
  }
}

/// A folder the person chose, kept in step by Syncthing, Nextcloud, iCloud
/// Drive or the like. [handle] is the platform's lasting grant to it (an
/// Android tree URI, an Apple bookmark, a desktop path): opaque, never a
/// path to build on.
final class FolderLocation extends SyncLocation {
  const FolderLocation({required this.handle, required this.label});

  final String handle;

  @override
  final String label;
}

/// A space served by this Mac, in Trayzero's private application data.
final class LanHostLocation extends SyncLocation {
  const LanHostLocation({required this.hostId});

  final String hostId;

  @override
  String get label => hostId;
}

/// A space reached through a paired Mac. Its peer credential is in the
/// keystore. The last scanned endpoint is a fallback for Bonjour discovery.
final class LanClientLocation extends SyncLocation {
  const LanClientLocation({
    required this.hostId,
    required this.peerId,
    required this.fingerprint,
    required this.endpoint,
    this.hostName,
  });

  final String hostId;
  final String peerId;
  final String fingerprint;
  final Uri? endpoint;
  final String? hostName;

  @override
  String get label => hostName ?? endpoint?.host ?? hostId;
}

/// Thrown when a location can no longer be reached as it was granted: the
/// folder was moved, deleted or its permission revoked. Choose it again.
final class SyncLocationUnavailable implements SyncStorageGone {
  const SyncLocationUnavailable(this.detail);
  final String detail;

  @override
  String toString() => 'Sync location unavailable: $detail';
}

/// The platform's ways to reach sync spaces.
abstract interface class SyncLocations {
  /// Asks the person for a folder; null when they cancel.
  Future<FolderLocation?> chooseFolder();

  /// The files at [location]. Operations throw [SyncLocationUnavailable]
  /// when the grant no longer works. With [wifiOnly] a nearby host is not
  /// looked for over Bluetooth.
  SyncStorage open(SyncLocation location, {bool wifiOnly = false});

  /// Gives up the lasting grant, once the device leaves the space. Folder
  /// backups may use the same folder through the same grant: the caller
  /// keeps a grant that is still in use.
  Future<void> release(SyncLocation location);
}

final syncLocationsProvider = Provider<SyncLocations>(
  (ref) => throw UnimplementedError('Override at bootstrap'),
);
