import '../../core/secret_store.dart';
import '../../domain/sync/sync_key.dart';
import '../../domain/sync/sync_problem.dart';

/// Sync keys in the platform keystore, one per space (ADR 0020).
final class SyncKeyring {
  const SyncKeyring(this._secrets);
  final SecretStore _secrets;

  static String _name(String spaceId) => 'sync-key/$spaceId';

  /// The space's key, or null when the keystore has none. Throws
  /// [MissingSyncKey] when the stored key is unreadable: the person must
  /// enter it again either way.
  Future<SyncKey?> read(String spaceId) async {
    final text = await _secrets.read(_name(spaceId));
    if (text == null) return null;
    try {
      return SyncKey.parse(text);
    } on FormatException {
      throw const MissingSyncKey();
    }
  }

  Future<void> write(String spaceId, SyncKey key) =>
      _secrets.write(_name(spaceId), key.text);

  Future<void> delete(String spaceId) => _secrets.delete(_name(spaceId));
}
