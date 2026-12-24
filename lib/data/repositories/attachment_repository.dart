import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../../core/clock.dart';
import '../../core/id_generator.dart';
import '../../domain/entities/entities.dart';
import '../app_data_directory.dart';
import '../db/database.dart';
import '../mappers.dart';
import '../db/distinct_rows.dart';

class AttachmentRepository {
  AttachmentRepository(this._db, this._clock, this._ids);
  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;

  Stream<List<Attachment>> watchForItem(String itemId) {
    final query = _db.select(_db.attachments)
      ..where((t) => t.itemId.equals(itemId))
      ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]);
    return query
        .watch()
        .distinctRows()
        .map((rows) => rows.map((r) => r.toEntity()).toList());
  }

  /// One grouped-count stream over the whole (small, sparse) attachments table,
  /// folded into per-item summaries. Cards do an O(1) map lookup instead of each
  /// opening its own stream. Re-emits whenever any attachment changes.
  Stream<Map<String, AttachmentSummary>> watchSummaries() {
    final count = _db.attachments.id.count();
    final query = _db.selectOnly(_db.attachments)
      ..addColumns([_db.attachments.itemId, _db.attachments.kind, count]);
    query.groupBy([_db.attachments.itemId, _db.attachments.kind]);
    return query.watch().map((rows) {
      final acc = <String, ({int images, int audio, int files})>{};
      for (final row in rows) {
        final itemId = row.read(_db.attachments.itemId);
        if (itemId == null) continue;
        final kind = row.read(_db.attachments.kind);
        final n = row.read(count) ?? 0;
        final cur = acc[itemId] ?? (images: 0, audio: 0, files: 0);
        acc[itemId] = switch (kind) {
          'image' => (images: cur.images + n, audio: cur.audio, files: cur.files),
          'audio' => (images: cur.images, audio: cur.audio + n, files: cur.files),
          _ => (images: cur.images, audio: cur.audio, files: cur.files + n),
        };
      }
      return {
        for (final e in acc.entries)
          e.key: AttachmentSummary(
            images: e.value.images,
            audio: e.value.audio,
            files: e.value.files,
          ),
      };
    });
  }

  Future<List<Attachment>> getForItem(String itemId) async {
    final rows = await (_db.select(_db.attachments)
          ..where((t) => t.itemId.equals(itemId)))
        .get();
    return rows.map((r) => r.toEntity()).toList();
  }

  Future<List<Attachment>> allForItems(Iterable<String> itemIds) async {
    final rows = await (_db.select(_db.attachments)
          ..where((t) => t.itemId.isIn(itemIds)))
        .get();
    return rows.map((r) => r.toEntity()).toList();
  }

  /// Writes [rows] with their files as they are now: the hashes device
  /// sync keeps are cleared, and taken again from the files at its next run.
  Future<void> upsertAll(List<Attachment> rows) async {
    if (rows.isEmpty) return;
    await _db.batch(
      (b) => b.insertAllOnConflictUpdate(
        _db.attachments,
        rows
            .map(
              (r) => r.toCompanion().copyWith(
                contentHash: const Value(null),
                fileExtension: const Value(null),
                localHash: const Value(null),
              ),
            )
            .toList(),
      ),
    );
  }

  Future<Attachment?> getById(String id) async {
    final row = await (_db.select(_db.attachments)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row?.toEntity();
  }

  /// Copies the source file into the app's data `attachments/` folder
  /// and inserts a row. Returns the persisted [Attachment].
  Future<Attachment> attach({
    required String itemId,
    required AttachmentKind kind,
    required File source,
    String? originalName,
  }) async {
    final dataDir = await getAppDataDirectory();
    final targetDir = Directory(p.join(dataDir.path, 'attachments', itemId));
    await targetDir.create(recursive: true);
    final ext = p.extension(source.path);
    final id = _ids.newId();
    final relativePath = p.join('attachments', itemId, '$id$ext');
    final absolutePath = p.join(dataDir.path, relativePath);
    final target = File(absolutePath);
    try {
      await source.copy(absolutePath);
      final attachment = Attachment(
        id: id,
        itemId: itemId,
        kind: kind,
        path: relativePath,
        name: originalName,
        sizeBytes: await target.length(),
        createdAt: _clock.now(),
      );
      await _db
          .into(_db.attachments)
          .insertOnConflictUpdate(attachment.toCompanion());
      return attachment;
    } catch (_) {
      if (await target.exists()) await target.delete();
      rethrow;
    }
  }

  /// Removes the attachment, and its file unless another attachment shares
  /// it (device sync stores equal files once, ADR 0020 §5).
  Future<void> delete(Attachment a) async {
    await (_db.delete(_db.attachments)..where((t) => t.id.equals(a.id))).go();
    await deleteFileOf(a);
  }

  /// Removes the attachment rows of [itemIds] and returns them, leaving the
  /// files alone, for use in a larger transaction. Pass the result to
  /// [deleteFileOf] once that commits.
  Future<List<Attachment>> deleteRowsForItems(Iterable<String> itemIds) async {
    final rows = await allForItems(itemIds);
    if (rows.isEmpty) return rows;
    await (_db.delete(
      _db.attachments,
    )..where((t) => t.itemId.isIn(itemIds))).go();
    return rows;
  }

  /// Deletes the file of [removed], an attachment whose row is gone, unless
  /// another attachment shares it.
  Future<void> deleteFileOf(Attachment removed) async {
    if (await pathInUse(removed.path)) return;
    final dataDir = await getAppDataDirectory();
    final f = File(p.join(dataDir.path, removed.path));
    if (await f.exists()) {
      await f.delete();
    }
  }

  /// Whether an attachment still stores its file at [path].
  Future<bool> pathInUse(String path) async {
    final row = await (_db.selectOnly(_db.attachments)
          ..addColumns([_db.attachments.id])
          ..where(_db.attachments.path.equals(path))
          ..limit(1))
        .getSingleOrNull();
    return row != null;
  }

  /// Resolve the relative [Attachment.path] back to an absolute filesystem
  /// path. UI / playback widgets need the absolute form.
  Future<String> absolutePathOf(Attachment a) async {
    final dataDir = await getAppDataDirectory();
    return p.join(dataDir.path, a.path);
  }
}
