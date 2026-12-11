import 'dart:io';

// The prefix identifies Wi-Fi-only hosts without changing the QR or stored
// location format. Existing Macs generate unprefixed UUIDs.
const phoneLanHostPrefix = 'phone-';

bool isPhoneLanHost(String hostId) => hostId.startsWith(phoneLanHostPrefix);

/// A one-time invitation to a specific Trayzero host on the local network.
///
/// Separate from the folder sync key QR. The certificate pin authenticates
/// the first connection before the invitation token is sent.
final class LanPairingCode {
  LanPairingCode({
    required this.endpoint,
    required this.fingerprint,
    required this.hostId,
    required this.token,
  }) {
    if ((endpoint != null && !isLanSyncEndpoint(endpoint!)) ||
        !_fingerprint.hasMatch(fingerprint) ||
        !_hostId.hasMatch(hostId) ||
        !_token.hasMatch(token)) {
      throw const FormatException('Invalid local sync invitation');
    }
  }

  factory LanPairingCode.parse(String text) {
    // A genuine invitation fits easily in this bound.
    if (text.length > 1024) {
      throw const FormatException('Local sync invitation is too long');
    }
    final uri = Uri.parse(text);
    if (uri.scheme != 'trayzero-lan' ||
        uri.authority != 'pair' ||
        (uri.path != '/v1' && uri.path != '/v2') ||
        uri.hasFragment ||
        uri.queryParametersAll.length != (uri.path == '/v1' ? 4 : 3) ||
        uri.queryParametersAll.values.any((values) => values.length != 1)) {
      throw const FormatException('Not a Trayzero local sync invitation');
    }
    final fields = uri.queryParameters;
    return LanPairingCode(
      endpoint: uri.path == '/v1' ? Uri.parse(fields['endpoint'] ?? '') : null,
      fingerprint: fields['pin'] ?? '',
      hostId: fields['host'] ?? '',
      token: fields['token'] ?? '',
    );
  }

  static final _fingerprint = RegExp(r'^[0-9a-f]{64}$');
  static final _hostId = RegExp(r'^[A-Za-z0-9][A-Za-z0-9_-]{0,63}$');
  static final _token = RegExp(r'^[A-Za-z0-9_-]{43}$');

  final Uri? endpoint;
  final String fingerprint;
  final String hostId;
  final String token;

  /// A camera app can open this HTTPS link. The invitation stays in the
  /// fragment, which browsers omit from HTTP requests.
  static Uri appLink(String code) =>
      Uri(scheme: 'https', host: 'trayzero.app', path: '/pair', fragment: code);

  static bool isAppLink(Uri uri) =>
      uri.scheme == 'https' &&
      uri.authority == 'trayzero.app' &&
      uri.path == '/pair';

  static LanPairingCode fromAppLink(Uri uri) {
    if (!isAppLink(uri) || uri.hasQuery || !uri.hasFragment) {
      throw const FormatException('Invalid Trayzero pairing link');
    }
    return LanPairingCode.parse(uri.fragment);
  }

  /// Keep the in-app scanner compatible with Macs that show the older QR.
  static LanPairingCode fromQr(String text) {
    final uri = Uri.parse(text);
    return isAppLink(uri) ? fromAppLink(uri) : LanPairingCode.parse(text);
  }

  String encode() => Uri(
    scheme: 'trayzero-lan',
    host: 'pair',
    path: endpoint == null ? '/v2' : '/v1',
    queryParameters: {
      if (endpoint != null) 'endpoint': endpoint.toString(),
      'pin': fingerprint,
      'host': hostId,
      'token': token,
    },
  ).toString();
}

/// LAN sync connects only to literal private IPv4 addresses. Discovery can
/// supply a new address, but cannot change the pinned host identity.
bool isLanSyncEndpoint(Uri uri) {
  if (uri.scheme != 'https' ||
      !uri.hasAuthority ||
      uri.userInfo.isNotEmpty ||
      uri.port < 1 ||
      uri.port > 65535 ||
      (uri.path.isNotEmpty && uri.path != '/') ||
      uri.hasQuery ||
      uri.hasFragment) {
    return false;
  }
  final address = InternetAddress.tryParse(uri.host);
  if (address?.type != InternetAddressType.IPv4 ||
      address!.address != uri.host) {
    return false;
  }
  final [first, second, _, _] = address.rawAddress.toList();
  return first == 10 ||
      first == 172 && second >= 16 && second <= 31 ||
      first == 192 && second == 168 ||
      first == 169 && second == 254 ||
      uri.host == '127.0.0.1';
}
