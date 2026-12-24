import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../../core/sync_storage.dart';

enum LanOperation {
  pair('POST', '/v1/pair', HttpStatus.ok),
  wifiEndpoint('GET', '/v1/peer/wifi-endpoint', HttpStatus.ok),
  completion('POST', '/v1/peer/completion', HttpStatus.noContent),
  revoke('DELETE', '/v1/peer', HttpStatus.noContent),
  list('GET', '/v1/list', HttpStatus.ok),
  read('GET', '/v1/file', HttpStatus.ok),
  write('PUT', '/v1/file', HttpStatus.noContent),
  delete('DELETE', '/v1/file', HttpStatus.noContent);

  const LanOperation(this.method, this.route, this.success);

  final String method;
  final String route;
  final int success;

  static LanOperation? match(HttpRequest request) {
    for (final operation in values) {
      if (operation.method == request.method &&
          operation.route == request.uri.path) {
        return operation;
      }
    }
    return null;
  }
}

const lanRequestTimeout = Duration(seconds: 30);
const lanConnectTimeout = Duration(seconds: 4);
const lanPairingBodyLimit = 4096;
const lanListingBodyLimit = 8 * 1024 * 1024;
// The current SyncStorage interface returns one complete object in memory.
const lanFileBodyLimit = 128 * 1024 * 1024;

/// Runs [run] and fails with [TimeoutException] when it goes [idle] without
/// calling `progress`: a slow transfer that keeps moving is not cut off,
/// a stalled one is. [run] is abandoned then; closing its connection ends it.
Future<T> withIdleTimeout<T>(
  Duration idle,
  Future<T> Function(void Function() progress) run,
) {
  final done = Completer<T>();
  Timer? timer;
  void arm() {
    timer?.cancel();
    timer = Timer(idle, () {
      if (!done.isCompleted) done.completeError(TimeoutException(null, idle));
    });
  }

  arm();
  run(arm).then(
    (value) {
      if (!done.isCompleted) done.complete(value);
    },
    onError: (Object error, StackTrace stack) {
      if (!done.isCompleted) done.completeError(error, stack);
    },
  );
  return done.future.whenComplete(() => timer?.cancel());
}

Future<Uint8List> readLanBody(
  Stream<List<int>> body, {
  required int limit,
  required int contentLength,
  void Function()? onChunk,
}) async {
  if (contentLength > limit) throw const LanBodyTooLarge();
  final bytes = BytesBuilder(copy: false);
  await for (final chunk in body.timeout(lanRequestTimeout)) {
    if (chunk.length > limit - bytes.length) throw const LanBodyTooLarge();
    bytes.add(chunk);
    onChunk?.call();
  }
  return bytes.takeBytes();
}

Object? decodeLanJson(Uint8List bytes) => jsonDecode(utf8.decode(bytes));

final class LanBodyTooLarge implements Exception {
  const LanBodyTooLarge();
}

/// A file transfer that was under way and then went quiet for longer than
/// the idle limit. The host answered, so this is not [LanHostUnavailable]:
/// other files may still go through.
final class LanTransferStalled implements Exception {
  const LanTransferStalled();
}

final class LanHostUnavailable implements SyncStorageGone {
  const LanHostUnavailable();
}

/// Something on this device that keeps it off the local network.
sealed class LanWifiProblem implements SyncStorageGone {
  const LanWifiProblem();
}

/// The system doesn't let Trayzero reach devices on the local network.
final class LanPermissionDenied extends LanWifiProblem {
  const LanPermissionDenied({required this.blocked});

  /// Whether only system settings can allow it now.
  final bool blocked;
}

/// This device is on no local network.
final class LanNoWifi extends LanWifiProblem {
  const LanNoWifi();
}

/// The scanned code belongs to another host than the paired one.
final class LanWrongCode implements Exception {
  const LanWrongCode();
}

final class LanIdentityMismatch implements SyncStorageGone {
  const LanIdentityMismatch();
}

final class LanAccessRevoked implements SyncStorageGone {
  const LanAccessRevoked();
}

final class LanPairingExpired implements Exception {
  const LanPairingExpired();
}

final class LanProtocolError implements Exception {
  const LanProtocolError(this.statusCode);
  final int statusCode;
}
