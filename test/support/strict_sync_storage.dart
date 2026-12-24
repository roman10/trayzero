import 'dart:typed_data';

import 'package:cleartray/core/sync_storage.dart';
import 'package:cleartray/infrastructure/sync/sync_paths.dart';

/// Memory storage that refuses paths the real adapters refuse (ADR 0020 §5),
/// so a reader that passes a foreign name on fails here as it would there.
final class StrictSyncStorage implements SyncStorage {
  final inner = MemorySyncStorage();

  @override
  Future<List<String>> list(String folder) {
    checkSyncPath(folder, allowRoot: true);
    return inner.list(folder);
  }

  @override
  Future<Uint8List?> read(String path) {
    checkSyncPath(path);
    return inner.read(path);
  }

  @override
  Future<void> write(String path, Uint8List bytes) {
    checkSyncPath(path);
    return inner.write(path, bytes);
  }

  @override
  Future<void> delete(String path) {
    checkSyncPath(path);
    return inner.delete(path);
  }
}
