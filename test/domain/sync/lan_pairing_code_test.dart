import 'package:cleartray/domain/sync/lan_pairing_code.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paired_store/paired_store.dart' as paired;

final _pin = 'ab' * 32;
final _token = 'T' * 43;
const _host = 'phone-0f2c';

Uri _at(String host) => Uri(scheme: 'https', host: host, port: 43871);

LanPairingCode _code({List<Uri> alternates = const []}) => LanPairingCode(
  endpoint: _at('192.168.1.20'),
  fingerprint: _pin,
  hostId: _host,
  token: _token,
  alternates: alternates,
);

/// A v1 code as written by hand, with [extra] query text appended.
String _v1(String extra) =>
    'trayzero-lan://pair/v1?endpoint=https%3A%2F%2F192.168.1.20%3A43871'
    '&pin=$_pin&host=$_host&token=$_token$extra';

void main() {
  test('round trips the hotspot address beside the Wi-Fi one', () {
    final code = _code(alternates: [_at('10.120.4.1')]);
    final text = code.encode();
    expect(Uri.parse(text).queryParameters['alt'], '10.120.4.1');

    final decoded = LanPairingCode.parse(text);
    expect(decoded.endpoint, _at('192.168.1.20'));
    expect(decoded.alternates, [_at('10.120.4.1')]);
    expect(decoded.endpoints, [_at('192.168.1.20'), _at('10.120.4.1')]);
    expect(decoded.fingerprint, _pin);
    expect(decoded.hostId, _host);
    expect(decoded.token, _token);
    expect(
      LanPairingCode.fromQr(LanPairingCode.appLink(text).toString()).endpoints,
      decoded.endpoints,
    );
  });

  test('stays as before with one address, so older versions read it', () {
    final text = _code().encode();
    expect(Uri.parse(text).queryParameters.keys, [
      'endpoint',
      'pin',
      'host',
      'token',
    ]);
    expect(LanPairingCode.parse(text).endpoints, [_at('192.168.1.20')]);
    expect(LanPairingCode.parse(_v1('')).alternates, isEmpty);
  });

  group('pairingEndpoints', () {
    LanPairingCode codeFor(List<Uri> endpoints) {
      final listed = pairingEndpoints(endpoints);
      return LanPairingCode(
        endpoint: listed.first,
        alternates: listed.skip(1).toList(),
        fingerprint: _pin,
        hostId: _host,
        token: _token,
      );
    }

    test('leaves out a USB link, so older versions read the code', () {
      // An iPhone host charging from a Mac lists its USB link as `en*`.
      final code = codeFor([_at('192.168.1.20'), _at('169.254.12.7')]);
      expect(code.endpoints, [_at('192.168.1.20')]);
      expect(Uri.parse(code.encode()).queryParameters.keys, [
        'endpoint',
        'pin',
        'host',
        'token',
      ]);
    });

    test('keeps the hotspot beside Wi-Fi, past a link-local address', () {
      final code = codeFor([
        _at('192.168.1.20'),
        _at('169.254.12.7'),
        _at('172.20.10.1'),
      ]);
      expect(code.endpoints, [_at('192.168.1.20'), _at('172.20.10.1')]);
      expect(Uri.parse(code.encode()).queryParameters['alt'], '172.20.10.1');
    });

    test('uses a link-local address when the host has nothing else', () {
      expect(codeFor([_at('169.254.12.7'), _at('169.254.3.3')]).endpoints, [
        _at('169.254.12.7'),
      ]);
      expect(pairingEndpoints([]), isEmpty);
    });

    test('lists at most what a code can carry', () {
      expect(
        pairingEndpoints([for (var i = 1; i <= 6; i++) _at('10.0.0.$i')]),
        hasLength(1 + paired.LanPairingCode.maxAlternates),
      );
    });
  });

  test('reads a v1 code with more than it knows', () {
    final decoded = LanPairingCode.parse(_v1('&alt=10.120.4.1&later=1'));
    // What an older reading takes from it is unchanged.
    expect(decoded.endpoint, _at('192.168.1.20'));
    expect(decoded.token, _token);
    expect(decoded.alternates, [_at('10.120.4.1')]);
  });

  test('skips an extra address it couldn\'t reach the host at', () {
    final decoded = LanPairingCode.parse(
      _v1(
        '&alt=8.8.8.8,172.20.10.1,cloud.example.org,,192.168.1.20,'
        '172.20.10.1,127.1',
      ),
    );
    expect(decoded.endpoint, _at('192.168.1.20'));
    expect(decoded.alternates, [_at('172.20.10.1')]);
  });

  test('keeps a few extra addresses at most', () {
    final decoded = LanPairingCode.parse(
      _v1('&alt=10.0.0.1,10.0.0.2,10.0.0.3,10.0.0.4'),
    );
    expect(decoded.alternates, hasLength(paired.LanPairingCode.maxAlternates));
  });

  test('ignores extra addresses without a main one', () {
    final decoded = LanPairingCode.parse(
      'trayzero-lan://pair/v2?pin=$_pin&host=mac-1&token=$_token'
      '&alt=10.120.4.1',
    );
    expect(decoded.endpoints, isEmpty);
  });

  test('still rejects what isn\'t an invitation', () {
    for (final text in [
      _v1('&host=another'), // A field twice.
      _v1('').replaceFirst('&token=$_token', ''),
      _v1('&alt=10.0.0.1&alt=10.0.0.2'),
      _v1('#fragment'),
      _v1('').replaceFirst('/v1', '/v3'),
    ]) {
      expect(() => LanPairingCode.parse(text), throwsFormatException);
    }
  });

  test('is never made with an extra address it can\'t use', () {
    for (final alternates in [
      [_at('8.8.8.8')],
      [Uri(scheme: 'https', host: '10.120.4.1', port: 1234)], // Other port.
      [_at('192.168.1.20')], // The main address.
      [for (var i = 1; i <= 4; i++) _at('10.0.0.$i')],
    ]) {
      expect(() => _code(alternates: alternates), throwsFormatException);
    }
    expect(
      () => LanPairingCode(
        endpoint: null,
        fingerprint: _pin,
        hostId: 'mac-1',
        token: _token,
        alternates: [_at('10.120.4.1')],
      ),
      throwsFormatException,
    );
  });
}
