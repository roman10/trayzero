import 'package:drift/drift.dart';

import '../db/database.dart';

/// An attachment as device sync sees it (ADR 0020 §5).
typedef SyncedAttachment = ({
  String id,
  String path,
  String? contentHash,
  String? fileExtension,
  String? localHash,
});

/// The attachment rows device sync reads and fills in: content hashes for
/// files this device has, local paths for files it received, and the files
/// a sync removed.
final class AttachmentSyncStore {
  AttachmentSyncStore(this._db);
  final AppDatabase _db;

  /// Attachments whose file this device holds but has not hashed.
  Future<List<SyncedAttachment>> unhashed() =>
      _select((a) => a.contentHash.isNull() & a.path.equals('').not());

  /// Attachments with a hash: the files sync carries.
  Future<List<SyncedAttachment>> hashed() =>
      _select((a) => a.contentHash.isNotNull());

  /// Records the content of the file at [path], while the row still points
  /// there and has no hash. The hash is synced, so other devices learn it.
  Future<void> setHash(
    String id, {
    required String path,
    required String contentHash,
    required String? fileExtension,
  }) =>
      (_db.update(_db.attachments)..where(
            (a) =>
                a.id.equals(id) & a.path.equals(path) & a.contentHash.isNull(),
          ))
          .write(
            AttachmentsCompanion(
              contentHash: Value(contentHash),
              fileExtension: Value(fileExtension),
              localHash: Value(contentHash),
            ),
          );

  /// Where this device stored the file of attachment [id], with content
  /// [contentHash]. Device-local, so nothing is captured. Only while the
  /// row still has that hash.
  Future<void> setPath(String id, String contentHash, String path) =>
      (_db.update(_db.attachments)
            ..where((a) => a.id.equals(id) & a.contentHash.equals(contentHash)))
          .write(
            AttachmentsCompanion(
              path: Value(path),
              localHash: Value(contentHash),
            ),
          );

  /// Whether an attachment stores its file at [path].
  Future<bool> pathInUse(String path) async =>
      await (_db.selectOnly(_db.attachments)
            ..addColumns([_db.attachments.id])
            ..where(_db.attachments.path.equals(path))
            ..limit(1))
          .getSingleOrNull() !=
      null;

  /// Files of attachments a sync removed, minus any still in use.
  Future<List<String>> removedFiles() async {
    final rows = await _db
        .customSelect(
          'SELECT path FROM attachment_file_removals r WHERE NOT EXISTS '
          '(SELECT 1 FROM attachments a WHERE a.path = r.path)',
        )
        .get();
    return [for (final r in rows) r.read<String>('path')];
  }

  /// Forgets removals once their files are gone, and those still in use.
  Future<void> clearRemovals() => _db.delete(_db.attachmentFileRemovals).go();

  /// The content hashes attachments name: the files that are still wanted.
  Future<Set<String>> contentHashes() async {
    final rows = await (_db.selectOnly(_db.attachments)
          ..addColumns([_db.attachments.contentHash])
          ..where(_db.attachments.contentHash.isNotNull()))
        .get();
    return {for (final r in rows) r.read(_db.attachments.contentHash)!};
  }

  /// Whether changes wait that this version cannot apply yet. One may name
  /// an attachment file, so nothing is judged unused meanwhile.
  Future<bool> hasParkedChanges() async =>
      await (_db.selectOnly(_db.syncParked)
            ..addColumns([_db.syncParked.id])
            ..limit(1))
          .getSingleOrNull() !=
      null;

  /// Blobs seen unreferenced, and since when (ADR 0020 §13).
  Future<Map<String, DateTime>> blobCandidates() async => {
    for (final c in await _db.select(_db.syncBlobCandidates).get())
      c.blobName: c.since,
  };

  /// Replaces the blobs seen unreferenced with [candidates].
  Future<void> setBlobCandidates(Map<String, DateTime> candidates) =>
      _db.transaction(() async {
        await _db.delete(_db.syncBlobCandidates).go();
        for (final MapEntry(key: name, value: since) in candidates.entries) {
          await _db
              .into(_db.syncBlobCandidates)
              .insert(
                SyncBlobCandidatesCompanion.insert(blobName: name, since: since),
              );
        }
      });

  Future<List<SyncedAttachment>> _select(
    Expression<bool> Function($AttachmentsTable a) where,
  ) async {
    final rows = await (_db.select(_db.attachments)..where(where)).get();
    return [
      for (final r in rows)
        (
          id: r.id,
          path: r.path,
          contentHash: r.contentHash,
          fileExtension: r.fileExtension,
          localHash: r.localHash,
        ),
    ];
  }
}
