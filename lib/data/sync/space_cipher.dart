import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';

import '../../domain/sync/sync_key.dart';
import '../../domain/sync/sync_problem.dart';

/// Runs [work] off the UI isolate: [runOnIsolate] in the app; tests may
/// count the calls.
typedef BackgroundRunner = Future<R> Function<R>(FutureOr<R> Function() work);

/// Runs [work] on a new isolate. Errors it throws are rethrown here as the
/// same objects.
Future<R> runOnIsolate<R>(FutureOr<R> Function() work) => Isolate.run(work);

/// Encrypts and authenticates every file of a sync space (ADR 0020) with
/// XChaCha20-Poly1305 and the space's [SyncKey].
///
/// A sealed file is `TZS` + format byte, a random 24-byte nonce, the
/// ciphertext and the 16-byte tag. The space id and the file's path are
/// authenticated with it, so a file copied to another name or another space
/// does not open: a stale segment cannot stand in for a newer one.
///
/// The cipher is pure Dart (tens of milliseconds a megabyte, more on
/// phones), so payloads of [inlineLimit] bytes or more, such as photos, are
/// sealed and opened on a background isolate; smaller ones (segments,
/// device records) stay inline, where starting an isolate would cost more
/// than it saves.
final class SpaceCipher {
  SpaceCipher(
    SyncKey key, {
    required this.spaceId,
    BackgroundRunner background = runOnIsolate,
    this.inlineLimit = defaultInlineLimit,
  }) : _key = Uint8List.fromList(key.bytes),
       _background = background,
       // A key of its own for naming, derived from the space key.
       _names = crypto.Hmac(
         crypto.sha256,
         crypto.Hmac(
           crypto.sha256,
           key.bytes,
         ).convert(utf8.encode('trayzero-blob-names/v1')).bytes,
       );

  /// Payloads smaller than this are sealed and opened inline.
  static const defaultInlineLimit = 64 * 1024;

  final String spaceId;
  final int inlineLimit;
  final Uint8List _key;
  final BackgroundRunner _background;
  final crypto.Hmac _names;

  /// The file name of the blob holding content with SHA-256 [contentHash]:
  /// keyed, so whoever hosts the folder cannot test it for a file they know.
  String blobName(String contentHash) => _names
      .convert(utf8.encode('trayzero-blob/v1\n$spaceId\n$contentHash'))
      .toString();

  static const _magic = [0x54, 0x5A, 0x53]; // "TZS"
  static const _format = 1;
  static const _header = 4 + _nonceLength;
  static const _nonceLength = 24;
  static const _macLength = 16;

  Future<Uint8List> seal(Uint8List plain, String path) async {
    final sealed = await _run(
      plain.length,
      _sealTask(_key, plain, _aad(path), null),
    );
    return sealed!; // Null only when a content hash was given.
  }

  /// Seals [plain] when its SHA-256 (hex) is [contentHash], hashing it in
  /// the same step; null, sealing nothing, when it is not.
  Future<Uint8List?> sealContent(
    Uint8List plain,
    String path,
    String contentHash,
  ) => _run(plain.length, _sealTask(_key, plain, _aad(path), contentHash));

  /// Throws [DamagedSyncFile] when [sealed] is not a file this key sealed
  /// at [path] (damaged, truncated, altered, moved, or of another key), and
  /// [NewerSyncFormat] when a newer app sealed it.
  Future<Uint8List> open(Uint8List sealed, String path) async {
    _check(sealed, path);
    return _run(sealed.length, _openTask(_key, sealed, path, _aad(path), null));
  }

  /// [open], also throwing [DamagedSyncFile] when the content's SHA-256
  /// (hex) is not [contentHash]: checked in the same step.
  Future<Uint8List> openContent(
    Uint8List sealed,
    String path,
    String contentHash,
  ) async {
    _check(sealed, path);
    return _run(
      sealed.length,
      _openTask(_key, sealed, path, _aad(path), contentHash),
    );
  }

  Future<R> _run<R>(int size, Future<R> Function() task) =>
      size < inlineLimit ? task() : _background(task);

  Uint8List _aad(String path) => utf8.encode('trayzero-sync/$spaceId/$path');

  static void _check(Uint8List sealed, String path) {
    if (sealed.length < _header + _macLength || !_startsWithMagic(sealed)) {
      throw DamagedSyncFile(path);
    }
    if (sealed[3] > _format) throw NewerSyncFormat(sealed[3]);
  }

  static bool _startsWithMagic(Uint8List bytes) {
    for (var i = 0; i < _magic.length; i++) {
      if (bytes[i] != _magic[i]) return false;
    }
    return true;
  }

  // The tasks are built in static functions, so a closure sent to an
  // isolate holds only its arguments, never the cipher.

  static Future<Uint8List?> Function() _sealTask(
    Uint8List key,
    Uint8List plain,
    Uint8List aad,
    String? contentHash,
  ) => () async {
    if (contentHash != null &&
        crypto.sha256.convert(plain).toString() != contentHash) {
      return null;
    }
    final box = await Xchacha20.poly1305Aead().encrypt(
      plain,
      secretKey: SecretKey(key),
      aad: aad,
    );
    final cipherText = box.cipherText;
    return Uint8List(_header + cipherText.length + _macLength)
      ..setAll(0, _magic)
      ..[3] = _format
      ..setAll(4, box.nonce)
      ..setAll(_header, cipherText)
      ..setAll(_header + cipherText.length, box.mac.bytes);
  };

  static Future<Uint8List> Function() _openTask(
    Uint8List key,
    Uint8List sealed,
    String path,
    Uint8List aad,
    String? contentHash,
  ) => () async {
    final box = SecretBox(
      Uint8List.sublistView(sealed, _header, sealed.length - _macLength),
      nonce: Uint8List.sublistView(sealed, 4, _header),
      mac: Mac(Uint8List.sublistView(sealed, sealed.length - _macLength)),
    );
    final List<int> plain;
    try {
      plain = await Xchacha20.poly1305Aead().decrypt(
        box,
        secretKey: SecretKey(key),
        aad: aad,
      );
    } on SecretBoxAuthenticationError {
      throw DamagedSyncFile(path);
    }
    final bytes = Uint8List.fromList(plain);
    if (contentHash != null &&
        crypto.sha256.convert(bytes).toString() != contentHash) {
      throw DamagedSyncFile(path);
    }
    return bytes;
  };
}
