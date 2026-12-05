import 'dart:typed_data';

/// Strict raw DEFLATE (RFC 1951) decoder for share links, after zlib's
/// `puff.c` reference decoder.
///
/// `dart:io`'s zlib (and `package:archive`) silently return partial output
/// for a truncated stream, which would turn a link cut short by a messenger
/// into a silently shortened list. This decoder instead returns null for
/// truncated input, invalid codes, bytes after the final block, and output
/// over [maxOutput] bytes, matching the browser's
/// `DecompressionStream('deflate-raw')` on the website.
Uint8List? rawInflate(List<int> input, {required int maxOutput}) {
  try {
    return _Inflater(input, maxOutput).run();
  } on _Invalid {
    return null;
  }
}

final class _Invalid implements Exception {
  const _Invalid();
}

const _invalid = _Invalid();

const _maxBits = 15;

const _lengthBase = [
  3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31, //
  35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258,
];
const _lengthExtra = [
  0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, //
  3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0,
];
const _distBase = [
  1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33, 49, 65, 97, 129, 193, //
  257, 385, 513, 769, 1025, 1537, 2049, 3073, 4097, 6145, 8193, 12289,
  16385, 24577,
];
const _distExtra = [
  0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, //
  7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13,
];
const _codeLengthOrder = [
  16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15,
];

/// Canonical Huffman code: how many codes of each length, and the symbols
/// ordered by code.
final class _Huffman {
  _Huffman(int symbols) : symbol = List.filled(symbols, 0);

  final count = List.filled(_maxBits + 1, 0);
  final List<int> symbol;

  /// Builds the code from per-symbol [lengths]. Returns 0 for a complete
  /// code, a positive number for an incomplete one, negative if
  /// over-subscribed.
  int build(List<int> lengths) {
    count.fillRange(0, count.length, 0);
    for (final len in lengths) {
      count[len]++;
    }
    if (count[0] == lengths.length) return 0;
    var left = 1;
    for (var len = 1; len <= _maxBits; len++) {
      left = (left << 1) - count[len];
      if (left < 0) return left;
    }
    final offsets = List.filled(_maxBits + 1, 0);
    for (var len = 1; len < _maxBits; len++) {
      offsets[len + 1] = offsets[len] + count[len];
    }
    for (var sym = 0; sym < lengths.length; sym++) {
      if (lengths[sym] != 0) symbol[offsets[lengths[sym]]++] = sym;
    }
    return left;
  }
}

final class _Inflater {
  _Inflater(this.input, this.maxOutput);

  final List<int> input;
  final int maxOutput;

  int _pos = 0;
  int _bitBuf = 0;
  int _bitCount = 0;
  Uint8List _out = Uint8List(1024);
  int _outLen = 0;

  Uint8List run() {
    bool last;
    do {
      last = _bits(1) == 1;
      switch (_bits(2)) {
        case 0:
          _stored();
        case 1:
          _fixed();
        case 2:
          _dynamic();
        default:
          throw _invalid;
      }
    } while (!last);
    // Only the final byte's padding bits may follow the last block.
    if (_pos != input.length) throw _invalid;
    return Uint8List.sublistView(_out, 0, _outLen);
  }

  int _bits(int need) {
    var value = _bitBuf;
    while (_bitCount < need) {
      if (_pos >= input.length) throw _invalid;
      value |= (input[_pos++] & 0xff) << _bitCount;
      _bitCount += 8;
    }
    _bitBuf = value >> need;
    _bitCount -= need;
    return value & ((1 << need) - 1);
  }

  void _emit(int byte) {
    if (_outLen >= maxOutput) throw _invalid;
    if (_outLen == _out.length) {
      final grown = Uint8List(_out.length * 2);
      grown.setRange(0, _outLen, _out);
      _out = grown;
    }
    _out[_outLen++] = byte;
  }

  void _stored() {
    _bitBuf = 0;
    _bitCount = 0;
    if (_pos + 4 > input.length) throw _invalid;
    final len = input[_pos] | (input[_pos + 1] << 8);
    final nlen = input[_pos + 2] | (input[_pos + 3] << 8);
    _pos += 4;
    if (len != (~nlen & 0xffff)) throw _invalid;
    if (_pos + len > input.length) throw _invalid;
    for (var i = 0; i < len; i++) {
      _emit(input[_pos++] & 0xff);
    }
  }

  int _decode(_Huffman h) {
    var code = 0;
    var first = 0;
    var index = 0;
    for (var len = 1; len <= _maxBits; len++) {
      code |= _bits(1);
      final count = h.count[len];
      if (code - count < first) return h.symbol[index + (code - first)];
      index += count;
      first = (first + count) << 1;
      code <<= 1;
    }
    throw _invalid;
  }

  void _codes(_Huffman lengthCode, _Huffman distCode) {
    while (true) {
      var symbol = _decode(lengthCode);
      if (symbol < 256) {
        _emit(symbol);
      } else if (symbol == 256) {
        return;
      } else {
        symbol -= 257;
        if (symbol >= 29) throw _invalid;
        final len = _lengthBase[symbol] + _bits(_lengthExtra[symbol]);
        final distSymbol = _decode(distCode);
        if (distSymbol >= 30) throw _invalid;
        final dist = _distBase[distSymbol] + _bits(_distExtra[distSymbol]);
        if (dist > _outLen) throw _invalid;
        for (var i = 0; i < len; i++) {
          _emit(_out[_outLen - dist]);
        }
      }
    }
  }

  static final (_Huffman, _Huffman) _fixedCodes = () {
    final lengths = [
      for (var s = 0; s < 288; s++)
        s < 144 ? 8 : s < 256 ? 9 : s < 280 ? 7 : 8,
    ];
    final lengthCode = _Huffman(288)..build(lengths);
    final distCode = _Huffman(30)..build(List.filled(30, 5));
    return (lengthCode, distCode);
  }();

  void _fixed() => _codes(_fixedCodes.$1, _fixedCodes.$2);

  void _dynamic() {
    final nlen = _bits(5) + 257;
    final ndist = _bits(5) + 1;
    final ncode = _bits(4) + 4;
    if (nlen > 286 || ndist > 30) throw _invalid;

    final codeLengths = List.filled(19, 0);
    for (var i = 0; i < ncode; i++) {
      codeLengths[_codeLengthOrder[i]] = _bits(3);
    }
    final lenCodeCode = _Huffman(19);
    if (lenCodeCode.build(codeLengths) != 0) throw _invalid;

    final lengths = List.filled(nlen + ndist, 0);
    var index = 0;
    while (index < nlen + ndist) {
      final symbol = _decode(lenCodeCode);
      if (symbol < 16) {
        lengths[index++] = symbol;
        continue;
      }
      var len = 0;
      final int repeat;
      if (symbol == 16) {
        if (index == 0) throw _invalid;
        len = lengths[index - 1];
        repeat = 3 + _bits(2);
      } else if (symbol == 17) {
        repeat = 3 + _bits(3);
      } else {
        repeat = 11 + _bits(7);
      }
      if (index + repeat > nlen + ndist) throw _invalid;
      lengths.fillRange(index, index + repeat, len);
      index += repeat;
    }
    if (lengths[256] == 0) throw _invalid;

    // Incomplete codes are only allowed for a single length code.
    final lengthCode = _Huffman(nlen);
    final lengthErr = lengthCode.build(lengths.sublist(0, nlen));
    if (lengthErr < 0 ||
        (lengthErr > 0 && nlen - lengthCode.count[0] != 1)) {
      throw _invalid;
    }
    final distCode = _Huffman(ndist);
    final distErr = distCode.build(lengths.sublist(nlen));
    if (distErr < 0 || (distErr > 0 && ndist - distCode.count[0] != 1)) {
      throw _invalid;
    }
    _codes(lengthCode, distCode);
  }
}
