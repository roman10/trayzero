import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cleartray/core/sync_storage.dart';
import 'package:cleartray/data/sync/space_pairing.dart';
import 'package:cleartray/domain/sync/pairing.dart';
import 'package:cleartray/domain/sync/sync_key.dart';
import 'package:cleartray/domain/sync/sync_problem.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 6, 9);
  final key = SyncKey.generate(Random(1));
  late MemorySyncStorage storage;
  late SpacePairing pairing;
  setUp(() {
    storage = MemorySyncStorage();
    pairing = SpacePairing(storage, spaceId: 's1', random: Random(2));
  });

  Future<PairingRequester> ask() => pairing.request(
    requestId: 'r1',
    deviceName: 'Mac',
    platform: 'macos',
    now: now,
  );

  Future<PairingResponder> answer(String deviceId) async => pairing.respond(
    (await pairing.openRequests(now)).single,
    deviceId: deviceId,
  );

  /// Approves with the code [responder] shows now.
  Future<bool> approveShown(PairingResponder responder) async =>
      responder.approve(
        key,
        code: ((await responder.poll()) as ConfirmPairingCode).code,
      );

  String path(String name) => 'pairing/r1/$name';

  Map<String, Object?> readJson(String name) =>
      jsonDecode(utf8.decode(storage.files[path(name)]!))
          as Map<String, Object?>;

  void writeJson(String name, Map<String, Object?> json) =>
      storage.files[path(name)] = utf8.encode(jsonEncode(json));

  test(
    'both sides show the same code, and approval hands over the key',
    () async {
      final requester = await ask();
      expect(await requester.poll(), isA<AwaitingAnswer>());
      final responder = await answer('a');
      expect(await responder.poll(), isA<AwaitingReveal>());

      final shown = (await requester.poll()) as ShowPairingCode;
      final confirm = (await responder.poll()) as ConfirmPairingCode;
      expect(shown.code, confirm.code);
      expect(shown.responder, 'a');

      await approveShown(responder);
      expect(((await requester.poll()) as PairingGranted).key, key);
      expect(await pairing.openRequests(now), isEmpty);

      await requester.finish();
      expect(
        storage.files.keys.where((p) => p.startsWith('pairing/')),
        isEmpty,
      );
    },
  );

  test('the key is never in the folder in the clear', () async {
    final requester = await ask();
    final responder = await answer('a');
    await requester.poll();
    await responder.poll();
    await approveShown(responder);
    bool holds(List<int> haystack, List<int> needle) {
      for (var i = 0; i + needle.length <= haystack.length; i++) {
        var match = true;
        for (var j = 0; j < needle.length && match; j++) {
          match = haystack[i + j] == needle[j];
        }
        if (match) return true;
      }
      return false;
    }

    for (final file in storage.files.values) {
      expect(holds(file, key.bytes), isFalse);
      expect(holds(file, utf8.encode(base64.encode(key.bytes))), isFalse);
      expect(holds(file, utf8.encode(key.text)), isFalse);
    }
  });

  test('an altered request is caught by the commitment', () async {
    for (final change in [
      {'publicKey': base64.encode(List.filled(32, 7))},
      {'name': 'Somebody else'},
    ]) {
      storage.files.clear();
      final requester = await ask();
      writeJson('request.json', {...readJson('request.json'), ...change});
      final responder = await answer('a');
      await requester.poll();
      await expectLater(
        responder.poll(),
        throwsA(isA<DamagedSyncFile>()),
        reason: '$change',
      );
    }
  });

  test(
    'a host in the middle gets two different codes and cannot fix that',
    () async {
      // The host shows each device its own folder and pairs with both.
      final toMember = MemorySyncStorage();
      final host = SpacePairing(toMember, spaceId: 's1', random: Random(9));
      final member = SpacePairing(toMember, spaceId: 's1', random: Random(3));

      final requester = await ask();
      final hostAsMember = await pairing.respond(
        (await pairing.openRequests(now)).single,
        deviceId: 'h',
      );
      final hostAsRequester = await host.request(
        requestId: 'r1',
        deviceName: 'Mac',
        platform: 'macos',
        now: now,
      );
      final responder = await member.respond(
        (await member.openRequests(now)).single,
        deviceId: 'a',
      );
      final requesterCode = ((await requester.poll()) as ShowPairingCode).code;
      await hostAsRequester.poll();
      final memberCode = ((await responder.poll()) as ConfirmPairingCode).code;
      expect(requesterCode, isNot(memberCode));
      expect(await hostAsMember.poll(), isA<ConfirmPairingCode>());

      // To make the codes match the host would need another nonce, but the
      // member holds the commitment it already saw.
      final reveal =
          jsonDecode(utf8.decode(toMember.files['pairing/r1/reveal.json']!))
              as Map<String, Object?>;
      toMember.files['pairing/r1/reveal.json'] = utf8.encode(
        jsonEncode({...reveal, 'nonce': base64.encode(List.filled(32, 1))}),
      );
      await expectLater(responder.poll(), throwsA(isA<DamagedSyncFile>()));
    },
  );

  test('a swapped answer key gives different codes', () async {
    final requester = await ask();
    final responder = await answer('a');
    writeJson('response-a.json', {
      ...readJson('response-a.json'),
      'publicKey': base64.encode(List.filled(32, 7)),
    });
    final shown = (await requester.poll()) as ShowPairingCode;
    final confirm = (await responder.poll()) as ConfirmPairingCode;
    expect(shown.code, isNot(confirm.code));

    // Even if the person approves anyway, the grant does not open there.
    await approveShown(responder);
    await expectLater(requester.poll(), throwsA(isA<DamagedSyncFile>()));
  });

  test('an altered grant does not open', () async {
    final requester = await ask();
    final responder = await answer('a');
    await requester.poll();
    await responder.poll();
    await approveShown(responder);
    final grant = readJson('grant.json');
    final sealed = base64.decode(grant['sealed']! as String)..[0] ^= 1;
    writeJson('grant.json', {...grant, 'sealed': base64.encode(sealed)});
    await expectLater(requester.poll(), throwsA(isA<DamagedSyncFile>()));
  });

  test('a decline ends it, and the request is no longer offered', () async {
    final requester = await ask();
    final responder = await answer('a');
    await requester.poll();
    await responder.decline();
    expect(await requester.poll(), isA<PairingDeclined>());
    expect(await pairing.openRequests(now), isEmpty);
  });

  test('a decline by a member that was not chosen changes nothing', () async {
    final requester = await ask();
    final chosen = await answer('a');
    final other = await answer('b');
    await requester.poll();
    await other.decline();
    expect(await requester.poll(), isA<ShowPairingCode>());
    expect(await pairing.openRequests(now), hasLength(1));
    expect(await chosen.poll(), isA<ConfirmPairingCode>());
  });

  test('a member cannot replace an answer that was taken', () async {
    final requester = await ask();
    await answer('a');
    await requester.poll();
    await expectLater(answer('a'), throwsStateError);
  });

  test('overlapping polls choose and reveal once', () async {
    final requester = await ask();
    await answer('a');
    await answer('b');
    final steps = await Future.wait([requester.poll(), requester.poll()]);
    expect(steps.map((s) => (s as ShowPairingCode).responder), ['a', 'a']);
  });

  test('a malformed answer is passed over', () async {
    final requester = await ask();
    writeJson('response-0.json', {'format': 1});
    await answer('a');
    expect((await requester.poll() as ShowPairingCode).responder, 'a');
  });

  test('two members answer: one is chosen, the other steps back', () async {
    final requester = await ask();
    final first = await answer('a');
    final second = await answer('b');
    expect((await requester.poll() as ShowPairingCode).responder, 'a');
    expect(await first.poll(), isA<ConfirmPairingCode>());
    expect(await second.poll(), isA<AnsweredElsewhere>());
  });

  test('a withdrawn request is reported to the member and swept up', () async {
    final requester = await ask();
    final responder = await answer('a');
    await requester.poll();
    final code = ((await responder.poll()) as ConfirmPairingCode).code;
    await requester.finish();
    expect(await responder.poll(), isA<RequestWithdrawn>());
    expect(await responder.approve(key, code: code), isFalse);
    // What a member still wrote is removed by the next look at requests.
    await pairing.openRequests(now);
    expect(storage.files, isEmpty);
  });

  test('old requests are not offered, and stale ones are removed', () async {
    await ask();
    expect(
      await pairing.openRequests(now.add(pairingRequestLifetime)),
      isEmpty,
    );
    expect(storage.files, isNotEmpty);
    await pairing.openRequests(now.add(const Duration(days: 2)));
    expect(storage.files, isEmpty);

    // A request dated far ahead is stale too.
    await pairing.request(
      requestId: 'r2',
      deviceName: 'Mac',
      platform: 'macos',
      now: now.add(const Duration(days: 3)),
    );
    expect(await pairing.openRequests(now), isEmpty);
    expect(storage.files, isEmpty);
  });

  test('an answer key of low order is refused', () async {
    final requester = await ask();
    await answer('a');
    // The all-zero point makes every shared secret zero.
    writeJson('response-a.json', {
      ...readJson('response-a.json'),
      'publicKey': base64.encode(List.filled(32, 0)),
    });
    await requester.poll();
    writeJson('grant.json', {
      'format': 1,
      'responder': 'a',
      'nonce': base64.encode(List.filled(24, 0)),
      'sealed': base64.encode(List.filled(48, 0)),
    });
    await expectLater(requester.poll(), throwsA(isA<DamagedSyncFile>()));
  });

  test('approving before a code was shown is refused', () async {
    await ask();
    final responder = await answer('a');
    expect(await responder.approve(key, code: '000 000'), isFalse);
    expect(storage.files.keys, isNot(contains('pairing/r1/grant.json')));
  });

  test('approving a code that is no longer shown is refused', () async {
    final requester = await ask();
    final a = await answer('a');
    final b = await answer('b');
    await requester.poll(); // Takes one of the answers.
    final chosen = await a.poll() is ConfirmPairingCode ? a : b;
    final other = identical(chosen, a) ? b : a;
    final code = ((await chosen.poll()) as ConfirmPairingCode).code;
    expect(await other.poll(), isA<AnsweredElsewhere>());
    expect(await other.approve(key, code: code), isFalse);
    expect(await chosen.approve(key, code: '000 000'), isFalse);
    expect(storage.files.keys, isNot(contains('pairing/r1/grant.json')));
    expect(await chosen.approve(key, code: code), isTrue);
  });

  test('an unreadable request is skipped', () async {
    storage.files['pairing/bad/request.json'] = Uint8List.fromList([1, 2]);
    await ask();
    expect((await pairing.openRequests(now)).single.id, 'r1');
  });
}
