import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../../core/sync_storage.dart';
import '../../domain/sync/pairing.dart';
import '../../domain/sync/sync_key.dart';
import '../../domain/sync/sync_problem.dart';

/// The pairing files of a sync space (ADR 0020 §7, protocol in
/// `domain/sync/pairing.dart`):
///
/// ```
/// pairing/<request id>/request.json             the new device
/// pairing/<request id>/response-<device>.json   each member that answers
/// pairing/<request id>/reveal.json              the new device's choice
/// pairing/<request id>/grant.json               the key, sealed (member)
/// pairing/<request id>/decline-<device>.json    or a refusal (member)
/// ```
///
/// These are the space's only plain files besides `space.json`: a device
/// that is asking has no key yet. They hold public keys, nonces and the
/// asking device's name, never data or the space key in the clear.
final class SpacePairing {
  SpacePairing(this._storage, {required this.spaceId, Random? random})
    : _random = random ?? Random.secure();

  final SyncStorage _storage;
  final String spaceId;
  final Random _random;

  static const _folder = 'pairing';
  static final _x25519 = X25519();

  /// Request folders older than this are removed by any member.
  static const staleAfter = Duration(days: 1);

  /// Asks to join, as device [deviceName] on [platform].
  Future<PairingRequester> request({
    required String requestId,
    required String deviceName,
    required String platform,
    required DateTime now,
  }) async {
    final keyPair = await _x25519.newKeyPair();
    final publicKey = await _publicBytes(keyPair);
    final nonce = _nonce();
    final request = PairingRequest(
      id: requestId,
      deviceName: deviceName,
      platform: platform,
      created: now,
      publicKey: publicKey,
      commitment: pairingCommitment(
        spaceId: spaceId,
        requestId: requestId,
        deviceName: deviceName,
        platform: platform,
        created: now,
        publicKey: publicKey,
        nonce: nonce,
      ),
    );
    await _writeJson(_path(requestId, 'request.json'), request.toJson());
    return PairingRequester._(this, request, keyPair, nonce);
  }

  /// Requests a member can still answer at [now], oldest first. Removes
  /// what withdrawn requests left behind (a request is always the first
  /// file written and the last removed), and requests over [staleAfter]
  /// old or as far in the future.
  Future<List<PairingRequest>> openRequests(DateTime now) async {
    final open = <PairingRequest>[];
    for (final id in await _storage.listSyncNames(_folder)) {
      final PairingRequest request;
      try {
        final json = await _readJson(_path(id, 'request.json'));
        if (json == null) {
          await _remove(id);
          continue;
        }
        request = PairingRequest.fromJson(json);
        if (request.id != id) continue;
      } on FormatException {
        continue;
      }
      if (now.difference(request.created).abs() > staleAfter) {
        await _remove(id);
      } else if (request.isOpenAt(now) && !await _isSettled(id)) {
        open.add(request);
      }
    }
    return open..sort((a, b) => a.created.compareTo(b.created));
  }

  /// Answers [request] as member [deviceId]. Throws [StateError] when the
  /// asking device already took this device's earlier answer: replacing it
  /// would break that exchange, so keep answering through its responder.
  Future<PairingResponder> respond(
    PairingRequest request, {
    required String deviceId,
  }) async {
    final reveal = await _readReveal(request.id);
    if (reveal?.responder == deviceId) {
      throw StateError('This device already answered the request');
    }
    final keyPair = await _x25519.newKeyPair();
    final response = PairingResponse(
      responder: deviceId,
      publicKey: await _publicBytes(keyPair),
      nonce: _nonce(),
    );
    await _writeJson(
      _path(request.id, 'response-$deviceId.json'),
      response.toJson(),
    );
    return PairingResponder._(this, request, response, keyPair);
  }

  /// Granted, or declined by the member the asking device chose.
  Future<bool> _isSettled(String id) async {
    if (await _storage.read(_path(id, 'grant.json')) != null) return true;
    final reveal = await _readReveal(id);
    return reveal != null &&
        await _storage.read(_path(id, _declineName(reveal.responder))) != null;
  }

  /// The reveal, or null when there is none or it is unreadable.
  Future<PairingReveal?> _readReveal(String id) async {
    try {
      final json = await _readJson(_path(id, 'reveal.json'));
      return json == null ? null : PairingReveal.fromJson(json);
    } on FormatException {
      return null;
    }
  }

  static String _declineName(String responder) => 'decline-$responder.json';

  Future<void> _remove(String id) async {
    for (final name in await _storage.listSyncNames('$_folder/$id')) {
      await _storage.delete(_path(id, name));
    }
  }

  /// The key that seals the grant: only the two devices that agreed on
  /// [transcript] can derive it. Throws [DamagedSyncFile] for a public key
  /// of low order, which would make the shared secret zero and the key
  /// derivable from public data.
  Future<SecretKey> _grantKey(
    SimpleKeyPair own,
    Uint8List remotePublicKey,
    Uint8List transcript, {
    required String source,
  }) async {
    final shared = await _x25519.sharedSecretKey(
      keyPair: own,
      remotePublicKey: SimplePublicKey(
        remotePublicKey,
        type: KeyPairType.x25519,
      ),
    );
    if ((await shared.extractBytes()).every((b) => b == 0)) {
      throw DamagedSyncFile(source);
    }
    return Hkdf(hmac: Hmac.sha256(), outputLength: 32).deriveKey(
      secretKey: shared,
      nonce: transcript,
      info: utf8.encode('trayzero-pair-grant/v1'),
    );
  }

  static final _aead = Xchacha20.poly1305Aead();

  static String _path(String id, String name) => '$_folder/$id/$name';

  Uint8List _nonce() =>
      Uint8List.fromList(List.generate(32, (_) => _random.nextInt(256)));

  static Future<Uint8List> _publicBytes(SimpleKeyPair keyPair) async =>
      Uint8List.fromList((await keyPair.extractPublicKey()).bytes);

  Future<void> _writeJson(String path, Map<String, Object?> json) =>
      _storage.write(path, utf8.encode(jsonEncode(json)));

  /// Null when the file does not exist; [FormatException] when it is not
  /// JSON.
  Future<Object?> _readJson(String path) async {
    final bytes = await _storage.read(path);
    return bytes == null ? null : jsonDecode(utf8.decode(bytes));
  }

  /// Reads a message the protocol needs; a malformed one ends the pairing.
  Future<T?> _readMessage<T>(String path, T Function(Object?) parse) async {
    try {
      final json = await _readJson(path);
      return json == null ? null : parse(json);
    } on FormatException {
      throw DamagedSyncFile(path);
    }
  }
}

/// What the asking device has seen so far.
sealed class RequesterStep {
  const RequesterStep();
}

/// No member has answered yet.
final class AwaitingAnswer extends RequesterStep {
  const AwaitingAnswer();
}

/// A member answered: show [code] and wait for the person to approve there.
final class ShowPairingCode extends RequesterStep {
  const ShowPairingCode(this.code, {required this.responder});
  final String code;
  final String responder;
}

/// The member approved: here is the space's key.
final class PairingGranted extends RequesterStep {
  const PairingGranted(this.key);
  final SyncKey key;
}

/// The member declined.
final class PairingDeclined extends RequesterStep {
  const PairingDeclined();
}

/// The asking device's side of one request.
final class PairingRequester {
  PairingRequester._(this._pairing, this.request, this._keyPair, this._nonce);

  final SpacePairing _pairing;
  final PairingRequest request;
  final SimpleKeyPair _keyPair;
  final Uint8List _nonce;

  PairingResponse? _chosen;
  Uint8List? _transcript;
  Future<RequesterStep>? _polling;

  String _path(String name) => SpacePairing._path(request.id, name);

  /// Looks for the next message; call again until granted or declined. A
  /// call while one runs gets that one's result, so an answer is chosen and
  /// revealed once. Throws [DamagedSyncFile] when the chosen member's
  /// messages are malformed or the grant does not open, which ends the
  /// pairing.
  Future<RequesterStep> poll() =>
      _polling ??= _poll().whenComplete(() => _polling = null);

  Future<RequesterStep> _poll() async {
    final chosen = _chosen ?? await _choose();
    if (chosen == null) return const AwaitingAnswer();
    final transcript = _transcript!;

    final decline = await _pairing._readMessage(
      _path(SpacePairing._declineName(chosen.responder)),
      PairingDecline.fromJson,
    );
    if (decline != null && decline.responder == chosen.responder) {
      return const PairingDeclined();
    }
    final grant = await _pairing._readMessage(
      _path('grant.json'),
      (json) => json,
    );
    if (grant == null) {
      return ShowPairingCode(
        pairingCode(transcript),
        responder: chosen.responder,
      );
    }
    return PairingGranted(await _openGrant(grant, chosen, transcript));
  }

  /// Takes the first readable answer, by file name, and reveals the nonce
  /// for it. Answers that are gone or malformed are passed over.
  Future<PairingResponse?> _choose() async {
    final answers = [
      for (final name in await _pairing._storage.listSyncNames(
        '${SpacePairing._folder}/${request.id}',
      ))
        if (name.startsWith('response-')) name,
    ]..sort();
    PairingResponse? response;
    for (final name in answers) {
      try {
        final json = await _pairing._readJson(_path(name));
        if (json == null) continue;
        final candidate = PairingResponse.fromJson(json);
        if (name != 'response-${candidate.responder}.json') continue;
        response = candidate;
        break;
      } on FormatException {
        continue;
      }
    }
    if (response == null) return null;
    final reveal = PairingReveal(responder: response.responder, nonce: _nonce);
    await _pairing._writeJson(_path('reveal.json'), reveal.toJson());
    _transcript = pairingTranscript(
      spaceId: _pairing.spaceId,
      request: request,
      response: response,
      reveal: reveal,
    );
    return _chosen = response;
  }

  Future<SyncKey> _openGrant(
    Object grant,
    PairingResponse chosen,
    Uint8List transcript,
  ) async {
    final path = _path('grant.json');
    if (grant case {
      'format': pairingFormat,
      'responder': final String responder,
      'nonce': final String nonce,
      'sealed': final String sealed,
    } when responder == chosen.responder) {
      try {
        final bytes = base64.decode(sealed);
        if (bytes.length < 16) throw DamagedSyncFile(path);
        final key = await _pairing._grantKey(
          _keyPair,
          chosen.publicKey,
          transcript,
          source: _path('response-${chosen.responder}.json'),
        );
        final plain = await SpacePairing._aead.decrypt(
          SecretBox(
            bytes.sublist(0, bytes.length - 16),
            nonce: base64.decode(nonce),
            mac: Mac(bytes.sublist(bytes.length - 16)),
          ),
          secretKey: key,
          aad: transcript,
        );
        return SyncKey(Uint8List.fromList(plain));
      } on FormatException {
        throw DamagedSyncFile(path);
      } on SecretBoxAuthenticationError {
        throw DamagedSyncFile(path);
      } on ArgumentError {
        throw DamagedSyncFile(path);
      }
    }
    throw DamagedSyncFile(path);
  }

  /// Removes the request's files: once joined, declined, or given up.
  Future<void> finish() => _pairing._remove(request.id);
}

/// What the answering member has seen so far.
sealed class ResponderStep {
  const ResponderStep();
}

/// The asking device has not picked an answer yet.
final class AwaitingReveal extends ResponderStep {
  const AwaitingReveal();
}

/// Show [code]; approve when the person says it matches the other device.
final class ConfirmPairingCode extends ResponderStep {
  const ConfirmPairingCode(this.code);
  final String code;
}

/// The asking device took another member's answer.
final class AnsweredElsewhere extends ResponderStep {
  const AnsweredElsewhere();
}

/// The asking device gave up, or the request was settled.
final class RequestWithdrawn extends ResponderStep {
  const RequestWithdrawn();
}

/// A member's side of answering one request.
final class PairingResponder {
  PairingResponder._(
    this._pairing,
    this.request,
    this._response,
    this._keyPair,
  );

  final SpacePairing _pairing;
  final PairingRequest request;
  final PairingResponse _response;
  final SimpleKeyPair _keyPair;

  Uint8List? _transcript;

  String _path(String name) => SpacePairing._path(request.id, name);

  /// Throws [DamagedSyncFile] when the reveal does not match the request's
  /// commitment: someone altered the exchange.
  Future<ResponderStep> poll() async {
    if (await _pairing._storage.read(_path('request.json')) == null) {
      return const RequestWithdrawn();
    }
    final reveal = await _pairing._readMessage(
      _path('reveal.json'),
      PairingReveal.fromJson,
    );
    if (reveal == null) return const AwaitingReveal();
    if (reveal.responder != _response.responder) {
      return const AnsweredElsewhere();
    }
    if (!opensCommitment(_pairing.spaceId, request, reveal.nonce)) {
      throw DamagedSyncFile(_path('reveal.json'));
    }
    final transcript = _transcript = pairingTranscript(
      spaceId: _pairing.spaceId,
      request: request,
      response: _response,
      reveal: reveal,
    );
    return ConfirmPairingCode(pairingCode(transcript));
  }

  /// Hands [key] to the asking device, sealed for it alone, once the person
  /// confirmed [code] matches. False, writing nothing, unless the exchange
  /// still shows [code] for this member.
  Future<bool> approve(SyncKey key, {required String code}) async {
    // Looked at again now, not trusted from an earlier poll: another member
    // may have answered, or the request been withdrawn, since the code was
    // shown. Only the member the new device chose may write the grant.
    final step = await poll();
    if (step is! ConfirmPairingCode || step.code != code) return false;
    final transcript = _transcript!;
    final box = await SpacePairing._aead.encrypt(
      key.bytes,
      secretKey: await _pairing._grantKey(
        _keyPair,
        request.publicKey,
        transcript,
        source: _path('request.json'),
      ),
      aad: transcript,
    );
    await _pairing._writeJson(_path('grant.json'), {
      'format': pairingFormat,
      'responder': _response.responder,
      'nonce': base64.encode(box.nonce),
      'sealed': base64.encode([...box.cipherText, ...box.mac.bytes]),
    });
    return true;
  }

  Future<void> decline() => _pairing._writeJson(
    _path(SpacePairing._declineName(_response.responder)),
    PairingDecline(responder: _response.responder).toJson(),
  );
}
