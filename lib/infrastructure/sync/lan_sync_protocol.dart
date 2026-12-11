import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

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

Future<Uint8List> readLanBody(
  Stream<List<int>> body, {
  required int limit,
  required int contentLength,
}) async {
  if (contentLength > limit) throw const LanBodyTooLarge();
  final bytes = BytesBuilder(copy: false);
  await for (final chunk in body.timeout(lanRequestTimeout)) {
    if (chunk.length > limit - bytes.length) throw const LanBodyTooLarge();
    bytes.add(chunk);
  }
  return bytes.takeBytes();
}

Object? decodeLanJson(Uint8List bytes) => jsonDecode(utf8.decode(bytes));

final class LanBodyTooLarge implements Exception {
  const LanBodyTooLarge();
}

final class LanHostUnavailable implements Exception {
  const LanHostUnavailable();
}

final class LanIdentityMismatch implements Exception {
  const LanIdentityMismatch();
}

final class LanAccessRevoked implements Exception {
  const LanAccessRevoked();
}

final class LanPairingExpired implements Exception {
  const LanPairingExpired();
}

final class LanProtocolError implements Exception {
  const LanProtocolError(this.statusCode);
  final int statusCode;
}
