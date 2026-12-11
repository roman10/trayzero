import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Small secrets kept in the platform keystore (Keychain, Android Keystore,
/// desktop secret services): sync keys and, later, server passwords. Never
/// in the database, backups or logs.
abstract interface class SecretStore {
  Future<String?> read(String name);
  Future<void> write(String name, String value);
  Future<void> delete(String name);
}

/// A [SecretStore] in memory: for tests.
class MemorySecretStore implements SecretStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String name) async => values[name];

  @override
  Future<void> write(String name, String value) async => values[name] = value;

  @override
  Future<void> delete(String name) async => values.remove(name);
}

final secretStoreProvider = Provider<SecretStore>(
  (ref) => throw UnimplementedError('Override at bootstrap'),
);
