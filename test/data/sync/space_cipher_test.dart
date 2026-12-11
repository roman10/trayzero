import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cleartray/data/sync/attachment_files.dart';
import 'package:cleartray/data/sync/space_cipher.dart';
import 'package:cleartray/domain/sync/sync_key.dart';
import 'package:cleartray/domain/sync/sync_problem.dart';
import 'package:crypto/crypto.dart';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';

Uint8List _hex(String hex) => Uint8List.fromList([
  for (var i = 0; i < hex.length; i += 2)
    int.parse(hex.substring(i, i + 2), radix: 16),
]);

/// Counts the work sent off the calling isolate, and runs it on a real one.
final class _CountingRunner {
  var calls = 0;

  Future<R> call<R>(FutureOr<R> Function() work) {
    calls++;
    return runOnIsolate(work);
  }
}

void main() {
  final key = SyncKey(Uint8List.fromList(List.generate(32, (i) => i)));
  final otherKey = SyncKey(Uint8List.fromList(List.generate(32, (i) => 99)));
  const spaceId = 'golden-space';
  final large = Uint8List.fromList(
    List.generate(200000, (i) => (i * 31 + 7) & 0xff),
  );

  late _CountingRunner runner;
  setUp(() => runner = _CountingRunner());

  SpaceCipher cipher([SyncKey? k]) =>
      SpaceCipher(k ?? key, spaceId: spaceId, background: runner.call);

  // Sealed by the cipher as it was before sealing moved off the UI
  // isolate: files already in spaces must keep opening.
  final goldenSmall = _hex(
    '545a53015f6a165c66db18ca5964997d7ebfa036110dcb9fcac4fbef88c02ef1'
    'b41b5d50cc6e8d8a690f695c7187c52a9a7278b2c1d270b4a2636ccdd5c46fa2'
    'e79a',
  );
  // The nonce and tag the earlier cipher gave [large] at `blobs/x`.
  final goldenLargeNonce = _hex(
    'f5a3623da3a84d339539d36842fde8dc99c6395d401e5934',
  );
  final goldenLargeTag = _hex('28c00d9646c3213cd76f1503cfd9a180');

  /// [plain] sealed at [path] by hand, in the documented layout.
  Future<Uint8List> referenceSeal(
    Uint8List plain,
    String path,
    List<int> nonce,
  ) async {
    final box = await Xchacha20.poly1305Aead().encrypt(
      plain,
      secretKey: SecretKey(key.bytes),
      nonce: nonce,
      aad: utf8.encode('trayzero-sync/$spaceId/$path'),
    );
    return Uint8List.fromList([
      0x54, 0x5A, 0x53, 1, //
      ...box.nonce, ...box.cipherText, ...box.mac.bytes,
    ]);
  }

  group('files sealed before', () {
    test('a small one opens inline', () async {
      final plain = await cipher().open(goldenSmall, 'segments/a/1');
      expect(utf8.decode(plain), 'Trayzero golden vector');
      expect(runner.calls, 0);
    });

    test('a small one opens on an isolate too', () async {
      final background = SpaceCipher(
        key,
        spaceId: spaceId,
        background: runner.call,
        inlineLimit: 0,
      );
      final plain = await background.open(goldenSmall, 'segments/a/1');
      expect(utf8.decode(plain), 'Trayzero golden vector');
      expect(runner.calls, 1);
    });

    test('a large one opens on an isolate', () async {
      final sealed = await referenceSeal(large, 'blobs/x', goldenLargeNonce);
      // The hand-made file is the one the earlier cipher wrote.
      expect(sealed.length, 200044);
      expect(Uint8List.sublistView(sealed, sealed.length - 16), goldenLargeTag);

      expect(await cipher().open(sealed, 'blobs/x'), large);
      expect(runner.calls, 1);
    });
  });

  test('sealed files keep the layout and round-trip on both paths', () async {
    for (final plain in [utf8.encode('small'), large]) {
      final c = cipher();
      final sealed = await c.seal(Uint8List.fromList(plain), 'blobs/y');
      expect(sealed.sublist(0, 4), [0x54, 0x5A, 0x53, 1]);
      expect(sealed.length, 4 + 24 + plain.length + 16);
      // The same bytes a hand seal with its nonce gives.
      final nonce = sealed.sublist(4, 28);
      expect(
        await referenceSeal(Uint8List.fromList(plain), 'blobs/y', nonce),
        sealed,
      );
      expect(await c.open(sealed, 'blobs/y'), plain);
    }
    // The large payload, sealed and opened: two isolate hops.
    expect(runner.calls, 2);
  });

  test('another key, path or space does not open, on either path', () async {
    for (final plain in [utf8.encode('small'), large]) {
      final sealed = await cipher().seal(Uint8List.fromList(plain), 'p');
      await expectLater(
        cipher(otherKey).open(sealed, 'p'),
        throwsA(isA<DamagedSyncFile>().having((e) => e.path, 'path', 'p')),
      );
      await expectLater(
        cipher().open(sealed, 'q'),
        throwsA(isA<DamagedSyncFile>()),
      );
      await expectLater(
        SpaceCipher(key, spaceId: 'other').open(sealed, 'p'),
        throwsA(isA<DamagedSyncFile>()),
      );
    }
  });

  test('a newer format asks for an update, a short file is damaged', () async {
    final sealed = await cipher().seal(large, 'p');
    sealed[3] = 2;
    await expectLater(
      cipher().open(sealed, 'p'),
      throwsA(isA<NewerSyncFormat>().having((e) => e.format, 'format', 2)),
    );
    await expectLater(
      cipher().open(Uint8List.sublistView(sealed, 0, 30), 'p'),
      throwsA(isA<DamagedSyncFile>()),
    );
    expect(runner.calls, 1); // Only the seal: checks run before any hop.
  });

  test('content seals and opens only with its hash', () async {
    final hash = sha256.convert(large).toString();
    final wrong = sha256.convert(utf8.encode('other')).toString();
    final c = cipher();
    expect(await c.sealContent(large, 'b', wrong), isNull);
    final sealed = (await c.sealContent(large, 'b', hash))!;
    expect(await c.openContent(sealed, 'b', hash), large);
    await expectLater(
      c.openContent(sealed, 'b', wrong),
      throwsA(isA<DamagedSyncFile>().having((e) => e.path, 'path', 'b')),
    );
    expect(runner.calls, 4);
  });

  group('attachment files', () {
    late Directory dir;
    setUp(() async => dir = await Directory.systemTemp.createTemp('tz_hash'));
    tearDown(() => dir.delete(recursive: true));

    test('hash large files on an isolate, small ones inline', () async {
      final files = AttachmentFiles(
        root: () async => dir,
        background: runner.call,
      );
      File('${dir.path}/small.txt').writeAsBytesSync(utf8.encode('hi'));
      File('${dir.path}/large.bin').writeAsBytesSync(large);

      final small = await files.hash('small.txt');
      expect(small!.hash, sha256.convert(utf8.encode('hi')).toString());
      expect(small.size, 2);
      expect(runner.calls, 0);

      final big = await files.hash('large.bin');
      expect(big!.hash, sha256.convert(large).toString());
      expect(big.size, large.length);
      expect(runner.calls, 1);

      expect(await files.hash('missing.bin'), isNull);
    });
  });
}
