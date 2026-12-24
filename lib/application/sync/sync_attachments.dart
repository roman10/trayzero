import 'package:path/path.dart' as p;

import '../../core/sync_storage.dart';
import '../../data/sync/attachment_files.dart';
import '../../data/sync/attachment_sync_store.dart';
import '../../data/sync/sync_space.dart';
import '../../domain/sync/sync_problem.dart';

/// Carries attachment files between devices (ADR 0020 §5). Rows travel in
/// the log like any other; files travel as blobs named by a keyed hash of
/// their content, stored once however many attachments share them.
///
/// Every device that has a file hashes it (the hash is synced) and uploads
/// its blob; every device missing a file, or holding older content than
/// the row names, downloads it as soon as the blob is there, so backups made
/// on any device are complete. A blob not there yet is tried again at the
/// next sync; one that does not open is removed, so a device holding the
/// file writes it again. Files of attachments a sync removed are deleted.
final class SyncAttachments {
  SyncAttachments({
    required AttachmentSyncStore store,
    required AttachmentFiles files,
  }) : _store = store,
       _files = files;

  final AttachmentSyncStore _store;
  final AttachmentFiles _files;

  /// Files larger than this stay on the device that has them: each is held
  /// in memory whole while it is sealed.
  static const maxFileBytes = 64 * 1024 * 1024;

  /// Hashes files not yet hashed, before this device's changes are logged,
  /// so the hashes go out with them.
  Future<void> hashNew() async {
    for (final a in await _store.unhashed()) {
      final file = await _files.hash(a.path);
      if (file == null) continue;
      final ext = p.extension(a.path);
      await _store.setHash(
        a.id,
        path: a.path,
        contentHash: file.hash,
        fileExtension: ext.isEmpty ? null : ext,
      );
    }
  }

  /// Uploads the blobs [space] lacks of files this device has. Returns how
  /// many it wrote. Lists the space's blobs only when this device holds a
  /// file it could upload. A file that fails does not stop the others;
  /// throws [SyncFilesFailed] after them, unless the location itself is
  /// gone, which stops at once.
  Future<int> upload(SyncSpace space) async {
    final held = [
      for (final a in await _store.hashed())
        if (a.localHash == a.contentHash) a,
    ];
    if (held.isEmpty) return 0;
    final present = await space.blobNames();
    var written = 0;
    var failed = 0;
    for (final a in held) {
      try {
        final hash = a.contentHash!;
        if (present.contains(space.blobName(hash))) continue;
        final file = await _files.hash(a.path);
        if (file == null || file.hash != hash || file.size > maxFileBytes) {
          continue; // Gone or changed here, or too large to carry.
        }
        final bytes = await _files.read(a.path);
        // Hashed again as it is sealed: the file may have changed since.
        if (bytes == null || !await space.putBlob(hash, bytes)) continue;
        present.add(space.blobName(hash));
        written++;
      } on SyncStorageGone {
        rethrow;
      } on Object {
        failed++; // Tried again at the next sync.
      }
    }
    if (failed > 0) throw SyncFilesFailed(failed);
    return written;
  }

  /// Downloads the files this device lacks. Returns how many are still
  /// missing. A file that fails does not stop the others; see [upload].
  Future<int> download(SyncSpace space) async {
    final stored = <String, String>{}; // Hash to path, once per sync.
    var missing = 0;
    var failed = 0;
    for (final a in await _store.hashed()) {
      try {
        final hash = a.contentHash!;
        if (a.localHash == hash && await _files.exists(a.path)) continue;
        var path = stored[hash];
        if (path == null) {
          try {
            final bytes = await space.blob(hash);
            if (bytes == null) {
              missing++;
              continue;
            }
            path = stored[hash] = await _files.store(
              hash,
              a.fileExtension,
              bytes,
            );
          } on DamagedSyncFile {
            await space.removeBlob(hash);
            missing++;
            continue;
          } on ArgumentError {
            continue; // Not a hash: nothing to fetch.
          }
        }
        await _store.setPath(a.id, hash, path);
        // The file it held before, with older content, unless still in use.
        if (a.path.isNotEmpty &&
            a.path != path &&
            !await _store.pathInUse(a.path)) {
          await _files.delete(a.path);
        }
      } on SyncStorageGone {
        rethrow;
      } on Object {
        failed++;
        missing++;
      }
    }
    if (failed > 0) throw SyncFilesFailed(failed);
    return missing;
  }

  /// Deletes the files of attachments a sync removed. Runs in the same
  /// sync as the apply that recorded them, so none is added meanwhile.
  Future<void> removeFiles() async {
    for (final path in await _store.removedFiles()) {
      await _files.delete(path);
    }
    await _store.clearRemovals();
  }
}

/// [SyncAttachments.upload] or [SyncAttachments.download] finished the other
/// files but [count] failed; they are tried again at the next sync.
final class SyncFilesFailed implements Exception {
  const SyncFilesFailed(this.count);
  final int count;

  @override
  String toString() => '$count attachment files failed';
}
