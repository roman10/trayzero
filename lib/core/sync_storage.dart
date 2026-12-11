import 'dart:typed_data';

/// Where a sync space's files live (ADR 0020): a folder the user chose, a
/// WebDAV server, or memory in tests. Paths are relative to the space's root
/// and use `/`.
///
/// Implementations must publish a write atomically: a reader sees either
/// the whole new file or none of it (write a temporary name, then rename).
abstract interface class SyncStorage {
  /// Names of the files and folders directly inside [folder] (`''` is the
  /// root). Empty when the folder does not exist.
  Future<List<String>> list(String folder);

  /// The file's bytes, or null when it does not exist.
  Future<Uint8List?> read(String path);

  /// Creates or replaces the file, creating its folders.
  Future<void> write(String path, Uint8List bytes);

  /// Removes the file; a missing file is not an error.
  Future<void> delete(String path);
}

/// A transport that can tell its host that this device finished a sync.
abstract interface class SyncCompletionReporter {
  Future<void> reportSyncCompletion(String deviceName);
}

/// A [SyncStorage] in memory: for tests and simulations.
final class MemorySyncStorage implements SyncStorage {
  final Map<String, Uint8List> files = {};

  @override
  Future<List<String>> list(String folder) async {
    final prefix = folder.isEmpty ? '' : '$folder/';
    return {
      for (final path in files.keys)
        if (path.startsWith(prefix))
          path.substring(prefix.length).split('/')[0],
    }.toList()..sort();
  }

  @override
  Future<Uint8List?> read(String path) async => files[path];

  @override
  Future<void> write(String path, Uint8List bytes) async =>
      files[path] = Uint8List.fromList(bytes);

  @override
  Future<void> delete(String path) async => files.remove(path);
}
