import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:basic_utils/basic_utils.dart';
import 'package:crypto/crypto.dart';

import '../../core/secret_store.dart';

/// Persistent self-signed TLS identity. The QR and client pin identify the
/// exact certificate, without using the system trust store or DNS names.
final class LanTlsIdentity {
  LanTlsIdentity._(this.certificate, this.privateKey);

  final String certificate;
  final String privateKey;

  String get fingerprint =>
      sha256.convert(CryptoUtils.getBytesFromPEMString(certificate)).toString();

  SecurityContext get securityContext => SecurityContext()
    ..minimumTlsProtocolVersion = TlsProtocolVersion.tls1_2
    ..useCertificateChainBytes(ascii.encode(certificate))
    ..usePrivateKeyBytes(ascii.encode(privateKey));

  static Future<LanTlsIdentity> loadOrCreate(
    SecretStore secrets,
    String key,
  ) async {
    final stored = await secrets.read(key);
    if (stored != null) {
      final identity = jsonDecode(stored) as List<Object?>;
      return LanTlsIdentity._(identity[0] as String, identity[1] as String);
    }

    final identity = await Isolate.run(_generate);
    await secrets.write(
      key,
      jsonEncode([identity.certificate, identity.privateKey]),
    );
    return identity;
  }

  static LanTlsIdentity _generate() {
    final pair = CryptoUtils.generateEcKeyPair();
    final privateKey = pair.privateKey as ECPrivateKey;
    final publicKey = pair.publicKey as ECPublicKey;
    final csr = X509Utils.generateEccCsrPem(
      {'CN': 'Trayzero Local Sync'},
      privateKey,
      publicKey,
    );
    final certificate = X509Utils.generateSelfSignedCertificate(
      privateKey,
      csr,
      3650,
      notBefore: DateTime.now().toUtc().subtract(const Duration(days: 1)),
    );
    return LanTlsIdentity._(
      certificate,
      CryptoUtils.encodeEcPrivateKeyToPem(privateKey),
    );
  }
}
