import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'constant_time.dart';

/// Joining a sync space through its own folder (ADR 0020 §7): the new device
/// asks, a device already in the space answers, and both show a six-digit
/// code. When the person sees the same code on both and approves, the space
/// key is handed over sealed for the new device alone.
///
/// The folder carries every message, so whoever hosts it could swap in keys
/// of their own and sit in the middle. The code is what stops that: it
/// hashes both devices' public keys and random nonces. Each side's random
/// part is fixed before the side in the middle must commit to its own: the
/// asking device commits to its nonce before it sees an answer, and a
/// member keeps the request (with that commitment) before it picks its
/// nonce. So the two codes a party in the middle produces match only by
/// chance, one in a million, and each try needs the person to approve.
///
/// Messages, in order, each a file in `pairing/<request id>/`:
///
/// 1. [PairingRequest]: the new device's name, public key and nonce
///    commitment.
/// 2. [PairingResponse]: a member's public key and nonce, one file per
///    member that answers.
/// 3. [PairingReveal]: the new device picks one answer and reveals its nonce.
///    Both now show [pairingCode].
/// 4. The member, once approved, writes the sealed key (data layer), or
///    [PairingDecline].

/// How long a member offers to answer a request.
const pairingRequestLifetime = Duration(minutes: 15);

/// The protocol version in every message.
const pairingFormat = 1;

final class PairingRequest {
  PairingRequest({
    required this.id,
    required this.deviceName,
    required this.platform,
    required this.created,
    required Uint8List publicKey,
    required Uint8List commitment,
  }) : publicKey = _exact(publicKey, 32, 'publicKey'),
       commitment = _exact(commitment, 32, 'commitment');

  final String id;
  final String deviceName;
  final String platform;
  final DateTime created;
  final Uint8List publicKey;
  final Uint8List commitment;

  /// Whether a member should still answer it at [now]. Allows for clocks
  /// that disagree by up to the lifetime.
  bool isOpenAt(DateTime now) =>
      now.difference(created).abs() < pairingRequestLifetime;

  Map<String, Object?> toJson() => {
    'format': pairingFormat,
    'id': id,
    'name': deviceName,
    'platform': platform,
    'created': created.toUtc().millisecondsSinceEpoch,
    'publicKey': base64.encode(publicKey),
    'commitment': base64.encode(commitment),
  };

  static PairingRequest fromJson(Object? json) => _parse(() {
    if (json case {
      'format': pairingFormat,
      'id': final String id,
      'name': final String name,
      'platform': final String platform,
      'created': final int created,
      'publicKey': final String publicKey,
      'commitment': final String commitment,
    }) {
      return PairingRequest(
        id: id,
        deviceName: name,
        platform: platform,
        created: DateTime.fromMillisecondsSinceEpoch(created, isUtc: true),
        publicKey: base64.decode(publicKey),
        commitment: base64.decode(commitment),
      );
    }
    throw _bad;
  });
}

final class PairingResponse {
  PairingResponse({
    required this.responder,
    required Uint8List publicKey,
    required Uint8List nonce,
  }) : publicKey = _exact(publicKey, 32, 'publicKey'),
       nonce = _exact(nonce, 32, 'nonce');

  /// The answering member's device id.
  final String responder;
  final Uint8List publicKey;
  final Uint8List nonce;

  Map<String, Object?> toJson() => {
    'format': pairingFormat,
    'responder': responder,
    'publicKey': base64.encode(publicKey),
    'nonce': base64.encode(nonce),
  };

  static PairingResponse fromJson(Object? json) => _parse(() {
    if (json case {
      'format': pairingFormat,
      'responder': final String responder,
      'publicKey': final String publicKey,
      'nonce': final String nonce,
    }) {
      return PairingResponse(
        responder: responder,
        publicKey: base64.decode(publicKey),
        nonce: base64.decode(nonce),
      );
    }
    throw _bad;
  });
}

final class PairingReveal {
  PairingReveal({required this.responder, required Uint8List nonce})
    : nonce = _exact(nonce, 32, 'nonce');

  /// The member whose answer the new device took.
  final String responder;
  final Uint8List nonce;

  Map<String, Object?> toJson() => {
    'format': pairingFormat,
    'responder': responder,
    'nonce': base64.encode(nonce),
  };

  static PairingReveal fromJson(Object? json) => _parse(() {
    if (json case {
      'format': pairingFormat,
      'responder': final String responder,
      'nonce': final String nonce,
    }) {
      return PairingReveal(responder: responder, nonce: base64.decode(nonce));
    }
    throw _bad;
  });
}

final class PairingDecline {
  const PairingDecline({required this.responder});
  final String responder;

  Map<String, Object?> toJson() => {
    'format': pairingFormat,
    'responder': responder,
  };

  static PairingDecline fromJson(Object? json) => _parse(() {
    if (json case {
      'format': pairingFormat,
      'responder': final String responder,
    }) {
      return PairingDecline(responder: responder);
    }
    throw _bad;
  });
}

/// What the new device publishes first, binding its nonce and everything a
/// member will show about it (name, platform) before it sees any answer.
Uint8List pairingCommitment({
  required String spaceId,
  required String requestId,
  required String deviceName,
  required String platform,
  required DateTime created,
  required Uint8List publicKey,
  required Uint8List nonce,
}) => _hash('trayzero-pair-commit/v1', [
  ..._requestParts(
    spaceId,
    requestId,
    deviceName,
    platform,
    created,
    publicKey,
  ),
  nonce,
]);

/// Whether [nonce] is the one [request] committed to in space [spaceId].
bool opensCommitment(String spaceId, PairingRequest request, Uint8List nonce) =>
    constantTimeEquals(
      pairingCommitment(
        spaceId: spaceId,
        requestId: request.id,
        deviceName: request.deviceName,
        platform: request.platform,
        created: request.created,
        publicKey: request.publicKey,
        nonce: nonce,
      ),
      request.commitment,
    );

/// Everything both devices agreed on. The code, the key that seals the
/// grant, and the grant's authentication all derive from it.
Uint8List pairingTranscript({
  required String spaceId,
  required PairingRequest request,
  required PairingResponse response,
  required PairingReveal reveal,
}) => _hash('trayzero-pair/v1', [
  ..._requestParts(
    spaceId,
    request.id,
    request.deviceName,
    request.platform,
    request.created,
    request.publicKey,
  ),
  utf8.encode(response.responder),
  response.publicKey,
  reveal.nonce,
  response.nonce,
]);

List<List<int>> _requestParts(
  String spaceId,
  String requestId,
  String deviceName,
  String platform,
  DateTime created,
  Uint8List publicKey,
) => [
  utf8.encode(spaceId),
  utf8.encode(requestId),
  utf8.encode(deviceName),
  utf8.encode(platform),
  utf8.encode('${created.toUtc().millisecondsSinceEpoch}'),
  publicKey,
];

/// The six digits both devices show, grouped `123 456`.
String pairingCode(Uint8List transcript) {
  final digest = _hash('trayzero-pair-code/v1', [transcript]);
  final value = ByteData.sublistView(digest).getUint32(0) % 1000000;
  final digits = value.toString().padLeft(6, '0');
  return '${digits.substring(0, 3)} ${digits.substring(3)}';
}

/// SHA-256 of [label] and length-prefixed [parts], so no two different
/// inputs run together into the same bytes.
Uint8List _hash(String label, List<List<int>> parts) {
  final bytes = BytesBuilder(copy: false)..add(utf8.encode(label));
  for (final part in parts) {
    bytes
      ..add((ByteData(4)..setUint32(0, part.length)).buffer.asUint8List())
      ..add(part);
  }
  return Uint8List.fromList(sha256.convert(bytes.toBytes()).bytes);
}

Uint8List _exact(Uint8List bytes, int length, String name) {
  if (bytes.length != length) {
    throw ArgumentError.value(bytes.length, name, 'Must be $length bytes');
  }
  return Uint8List.fromList(bytes);
}

/// Runs [read], turning every malformed input into one [FormatException].
T _parse<T>(T Function() read) {
  try {
    return read();
  } on ArgumentError {
    throw _bad;
  }
}

const _bad = FormatException('Malformed pairing message');
