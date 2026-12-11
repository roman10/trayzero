import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'constant_time.dart';

/// The secret that encrypts every file of a sync space (ADR 0020): 256
/// random bits, created with the space and carried to each joining device
/// by QR code or as text.
///
/// The text form is `TZ1-` followed by Crockford base32 in groups of five:
/// the key and a two-byte checksum, so a mistyped key is caught before it
/// is tried. Parsing ignores case, spaces and dashes, and reads the letters
/// people confuse with digits (O, I, L) as those digits.
final class SyncKey {
  SyncKey(Uint8List bytes) : bytes = Uint8List.fromList(bytes) {
    if (bytes.length != length) {
      throw ArgumentError('A sync key is $length bytes');
    }
  }

  /// A new random key from [random], which must be cryptographically secure
  /// outside tests.
  factory SyncKey.generate(Random random) => SyncKey(
    Uint8List.fromList(List.generate(length, (_) => random.nextInt(256))),
  );

  /// Reads [text]; throws [FormatException] when it is not a whole, intact
  /// key.
  factory SyncKey.parse(String text) {
    final compact = text
        .toUpperCase()
        .replaceAll(RegExp(r'[\s-]'), '')
        .replaceAll('O', '0')
        .replaceAll(RegExp('[IL]'), '1');
    if (!compact.startsWith(_prefix)) {
      throw const FormatException('Not a Trayzero sync key');
    }
    final payload = _decodeBase32(compact.substring(_prefix.length));
    if (payload == null || payload.length != length + _checksumLength) {
      throw const FormatException('Not a Trayzero sync key');
    }
    final key = Uint8List.sublistView(payload, 0, length);
    final checksum = Uint8List.sublistView(payload, length);
    if (!constantTimeEquals(_checksum(key), checksum)) {
      throw const FormatException('The sync key has a typo');
    }
    return SyncKey(key);
  }

  static const length = 32;
  static const _checksumLength = 2;
  static const _prefix = 'TZ1';
  static const _alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

  final Uint8List bytes;

  /// The form to show, share and type.
  String get text {
    final encoded = _encodeBase32(
      Uint8List.fromList([...bytes, ..._checksum(bytes)]),
    );
    final groups = [
      for (var i = 0; i < encoded.length; i += 5)
        encoded.substring(i, min(i + 5, encoded.length)),
    ];
    return '$_prefix-${groups.join('-')}';
  }

  static Uint8List _checksum(List<int> key) =>
      Uint8List.fromList(sha256.convert(key).bytes.sublist(0, _checksumLength));

  static String _encodeBase32(Uint8List data) {
    final out = StringBuffer();
    var buffer = 0;
    var bits = 0;
    for (final byte in data) {
      buffer = (buffer << 8) | byte;
      bits += 8;
      while (bits >= 5) {
        bits -= 5;
        out.write(_alphabet[(buffer >> bits) & 31]);
      }
      buffer &= (1 << bits) - 1;
    }
    if (bits > 0) out.write(_alphabet[(buffer << (5 - bits)) & 31]);
    return out.toString();
  }

  static Uint8List? _decodeBase32(String text) {
    final out = <int>[];
    var buffer = 0;
    var bits = 0;
    for (final char in text.split('')) {
      final value = _alphabet.indexOf(char);
      if (value < 0) return null;
      buffer = (buffer << 5) | value;
      bits += 5;
      if (bits >= 8) {
        bits -= 8;
        out.add((buffer >> bits) & 0xFF);
      }
      buffer &= (1 << bits) - 1;
    }
    // Padding bits must be zero, so one text maps to one key.
    if (buffer != 0) return null;
    return Uint8List.fromList(out);
  }

  @override
  bool operator ==(Object other) =>
      other is SyncKey && constantTimeEquals(bytes, other.bytes);

  @override
  int get hashCode => Object.hashAll(bytes);

  /// Never the key itself, so it does not end up in logs.
  @override
  String toString() => 'SyncKey(…)';
}
