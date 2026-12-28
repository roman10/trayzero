import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paired_store/paired_store.dart' show SecretStore;

export 'package:paired_store/paired_store.dart' show SecretStore;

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
