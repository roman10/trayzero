import 'dart:typed_data';

import 'package:cleartray/domain/sync/pairing.dart';
import 'package:flutter_test/flutter_test.dart';

Uint8List bytes(int seed) => Uint8List.fromList(List.filled(32, seed));

void main() {
  final request = PairingRequest(
    id: 'r1',
    deviceName: "Luca's Mac",
    platform: 'macos',
    created: DateTime.utc(2026, 12, 6, 9),
    publicKey: bytes(1),
    commitment: bytes(2),
  );
  final response = PairingResponse(
    responder: 'a',
    publicKey: bytes(3),
    nonce: bytes(4),
  );
  final reveal = PairingReveal(responder: 'a', nonce: bytes(5));

  test('messages round-trip and reject malformed input', () {
    expect(
      PairingRequest.fromJson(request.toJson()).toJson(),
      request.toJson(),
    );
    expect(
      PairingResponse.fromJson(response.toJson()).toJson(),
      response.toJson(),
    );
    expect(PairingReveal.fromJson(reveal.toJson()).toJson(), reveal.toJson());
    expect(
      () => PairingRequest.fromJson({...request.toJson(), 'publicKey': 'AA=='}),
      throwsFormatException,
    );
    expect(
      () => PairingRequest.fromJson({...request.toJson(), 'format': 2}),
      throwsFormatException,
    );
    expect(() => PairingReveal.fromJson('x'), throwsFormatException);
  });

  test('the code is six digits that change with every input', () {
    String code({Uint8List? requesterKey, Uint8List? nonce}) => pairingCode(
      pairingTranscript(
        spaceId: 's',
        request: PairingRequest(
          id: request.id,
          deviceName: request.deviceName,
          platform: request.platform,
          created: request.created,
          publicKey: requesterKey ?? request.publicKey,
          commitment: request.commitment,
        ),
        response: response,
        reveal: PairingReveal(responder: 'a', nonce: nonce ?? reveal.nonce),
      ),
    );
    expect(code(), matches(RegExp(r'^\d{3} \d{3}$')));
    expect(code(requesterKey: bytes(9)), isNot(code()));
    expect(code(nonce: bytes(9)), isNot(code()));
  });

  test('a commitment binds the nonce and all a member shows', () {
    final nonce = bytes(5);
    PairingRequest committed({String name = "Luca's Mac"}) => PairingRequest(
      id: 'r1',
      deviceName: name,
      platform: 'macos',
      created: request.created,
      publicKey: bytes(1),
      commitment: pairingCommitment(
        spaceId: 's',
        requestId: 'r1',
        deviceName: "Luca's Mac",
        platform: 'macos',
        created: request.created,
        publicKey: bytes(1),
        nonce: nonce,
      ),
    );
    expect(opensCommitment('s', committed(), nonce), isTrue);
    expect(opensCommitment('s', committed(), bytes(6)), isFalse);
    expect(opensCommitment('other', committed(), nonce), isFalse);
    expect(opensCommitment('s', committed(name: 'Evil'), nonce), isFalse);
  });

  test('a request is open for its lifetime, either side of the clock', () {
    final created = request.created;
    expect(request.isOpenAt(created.add(const Duration(minutes: 14))), isTrue);
    expect(request.isOpenAt(created.add(const Duration(minutes: 16))), isFalse);
    expect(
      request.isOpenAt(created.subtract(const Duration(minutes: 14))),
      isTrue,
    );
  });
}
