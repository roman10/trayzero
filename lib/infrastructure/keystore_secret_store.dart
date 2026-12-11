import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/secret_store.dart';

/// [SecretStore] in the platform keystore: Keychain on iOS and macOS, the
/// Android Keystore, Credential Manager on Windows, libsecret on Linux.
///
/// Secrets stay on this device. On iOS they are kept out of backups and
/// other devices (`…ThisDeviceOnly`), and readable once the device has been
/// unlocked after starting; on macOS they are in the login keychain. A secret that does not open
/// (an Android app backup restored onto another phone, whose keystore
/// cannot unwrap it) reads as absent, so sync asks to join again rather
/// than failing; it is never wiped, because a passing keystore error would
/// then cost every device secret the app holds.
final class KeystoreSecretStore implements SecretStore {
  const KeystoreSecretStore();

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
    // The login keychain: the data protection keychain needs a
    // keychain-access-groups entitlement, which needs development signing.
    mOptions: MacOsOptions(usesDataProtectionKeychain: false),
  );

  @override
  Future<String?> read(String name) async {
    try {
      return await _storage.read(key: name);
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<void> write(String name, String value) =>
      _storage.write(key: name, value: value);

  @override
  Future<void> delete(String name) => _storage.delete(key: name);
}
