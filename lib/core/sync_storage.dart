import 'dart:typed_data';

import 'package:paired_store/paired_store.dart';

/// Where a sync space's files live (ADR 0020): a folder the user chose, a
/// nearby device, or memory in tests. The Wi-Fi library defines it, since a
/// host serves one to other devices.
typedef SyncStorage = FileStore;

/// An error that means the whole location is out of reach (folder gone,
/// host away or revoked), as opposed to one file failing. A loop over many
/// files stops on it instead of trying every file.
typedef SyncStorageGone = FileStoreGone;

/// One segment of a sync path: plain names only (ADR 0020 §5).
final syncPathSegment = storePathSegment;

extension SyncStorageListing on SyncStorage {
  /// [SyncStorage.list] without the names that cannot be sync paths: copies
  /// left by folder tools (spaces, brackets, `~`) and other foreign files.
  /// Readers and pruners never see them, and never touch them.
  Future<List<String>> listSyncNames(String folder) async => [
    for (final name in await list(folder))
      if (syncPathSegment.hasMatch(name)) name,
  ];
}

/// A transport that can tell its host that this device finished a sync.
abstract interface class SyncCompletionReporter {
  Future<void> reportSyncCompletion(String deviceName);
}

/// A [SyncStorage] in memory: for tests and simulations.
class MemorySyncStorage implements SyncStorage {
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
