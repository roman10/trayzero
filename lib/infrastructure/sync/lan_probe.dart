import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';

import '../../domain/sync/lan_pairing_code.dart';
import 'lan_sync_protocol.dart';

/// With no trusted roots every certificate reaches the pin check, including
/// otherwise publicly trusted ones.
SecurityContext lanPinnedContext() => SecurityContext(withTrustedRoots: false);

bool matchesLanPin(X509Certificate certificate, String fingerprint) =>
    sha256.convert(certificate.der).toString() == fingerprint;

/// Checks that the host with [fingerprint] answers at [endpoint]. It only
/// completes a TLS handshake and sends no data, so several addresses can be
/// asked at once. Closes its socket when it ends or [canceled] completes.
Future<void> probeLanHost(
  Uri endpoint,
  String fingerprint, {
  required Future<void> canceled,
}) async {
  if (!isLanSyncEndpoint(endpoint)) throw const LanHostUnavailable();
  var ended = false;
  var identityRejected = false;
  void Function() closeSocket = () {};

  Future<void> handshake() async {
    final connecting = await RawSocket.startConnect(
      InternetAddress(endpoint.host),
      endpoint.port,
    );
    closeSocket = connecting.cancel;
    if (ended) closeSocket();
    final socket = await connecting.socket;
    closeSocket = () => unawaited(socket.close());
    if (ended) return closeSocket();
    final secured = await RawSecureSocket.secure(
      socket,
      context: lanPinnedContext(),
      onBadCertificate: (certificate) {
        final matches = matchesLanPin(certificate, fingerprint);
        if (!matches) identityRejected = true;
        return matches;
      },
    );
    // The secured socket now owns the connection.
    closeSocket = () => unawaited(secured.close());
    // The callback runs only for certificates that TLS itself didn't accept.
    final certificate = secured.peerCertificate;
    if (certificate == null || !matchesLanPin(certificate, fingerprint)) {
      throw const LanIdentityMismatch();
    }
  }

  try {
    // A handshake that loses here may still fail later. Future.any ignores it.
    await Future.any([
      handshake(),
      canceled.then((_) => throw const LanHostUnavailable()),
    ]).timeout(lanConnectTimeout);
  } on IOException {
    if (identityRejected) throw const LanIdentityMismatch();
    throw const LanHostUnavailable();
  } on TimeoutException {
    throw const LanHostUnavailable();
  } finally {
    ended = true;
    closeSocket();
  }
}
