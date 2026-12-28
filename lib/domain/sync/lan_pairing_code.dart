import 'package:paired_store/paired_store.dart' as paired;
import 'package:paired_store/paired_store.dart' show isPhoneLanHost;

export 'package:paired_store/paired_store.dart'
    show isPhoneLanHost, pairingEndpoints, phoneLanHostPrefix;

/// Starts the ID of a host on a Linux computer. Released versions take it for
/// a Mac's, which has no prefix, so it can't change once devices are paired.
const linuxLanHostPrefix = 'linux-';

/// Only a Mac can also be reached over Bluetooth.
bool isMacLanHost(String hostId) =>
    !isPhoneLanHost(hostId) && !hostId.startsWith(linuxLanHostPrefix);

/// Whether [uri] is a private address that a client may connect to.
bool isLanSyncEndpoint(Uri uri) => paired.isLanEndpoint(uri);

/// A one-time invitation to a specific Trayzero host on the local network.
///
/// Separate from the folder sync key QR. What a code contains and accepts is
/// in the library; here are the names that make it Trayzero's.
final class LanPairingCode extends paired.LanPairingCode {
  LanPairingCode({
    required super.endpoint,
    required super.fingerprint,
    required super.hostId,
    required super.token,
    super.alternates,
  });

  factory LanPairingCode.parse(String text) =>
      LanPairingCode.of(paired.LanPairingCode.parse(text, scheme: _scheme));

  factory LanPairingCode.of(paired.LanPairingCode code) => LanPairingCode(
    endpoint: code.endpoint,
    fingerprint: code.fingerprint,
    hostId: code.hostId,
    token: code.token,
    alternates: code.alternates,
  );

  /// Released apps and codes use it: it can't change.
  static const _scheme = 'trayzero-lan';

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

  @override
  String encode({String scheme = _scheme}) => super.encode(scheme: scheme);
}
