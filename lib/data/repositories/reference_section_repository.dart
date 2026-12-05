import 'package:drift/drift.dart';

import '../db/database.dart';
import '../db/distinct_rows.dart';

typedef ReferenceMove = ({String? destination, Map<String, String?> previous});

class ReferenceSectionRepository {
  ReferenceSectionRepository(this.db);
  final AppDatabase db;

  Stream<Map<String, String>> watchSections() =>
      (db.select(db.referenceSections)
            ..orderBy([(s) => OrderingTerm.asc(s.id)]))
          .watch()
          .distinctRows()
          .map((rows) => {for (final row in rows) row.id: row.name});

  Stream<Map<String, String>> watchFilings() => db
      .select(db.referenceFilings)
      .watch()
      .distinctRows()
      .map((rows) => {for (final row in rows) row.itemId: row.sectionId});

  Future<String> create(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError.value(name);
    final id = trimmed.toLowerCase();
    await db
        .into(db.referenceSections)
        .insert(
          ReferenceSectionRow(id: id, name: trimmed),
          mode: InsertMode.insertOrIgnore,
        );
    return id;
  }

  Future<String> rename(String id, String name) => db.transaction(() async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError.value(name);
    final destination = trimmed.toLowerCase();
    final source = db.update(db.referenceSections)
      ..where((s) => s.id.equals(id));
    if (destination == id) {
      await source.write(ReferenceSectionsCompanion(name: Value(trimmed)));
    } else {
      // Backup section IDs are the lowercase names. Move every filing before
      // deleting the old key, and reject an occupied destination atomically.
      await db
          .into(db.referenceSections)
          .insert(ReferenceSectionRow(id: destination, name: trimmed));
      await (db.update(db.referenceFilings)
            ..where((f) => f.sectionId.equals(id)))
          .write(ReferenceFilingsCompanion(sectionId: Value(destination)));
      if (await remove(id) != 1) throw StateError('Section no longer exists');
    }
    return destination;
  });

  Future<int> remove(String id) =>
      (db.delete(db.referenceSections)..where((s) => s.id.equals(id))).go();

  /// Removes the section named [name] (see [create]) only while nothing is
  /// filed in it. Returns whether it was removed.
  Future<bool> removeIfEmpty(String name) => db.transaction(() async {
    final id = name.trim().toLowerCase();
    final filed =
        await (db.select(db.referenceFilings)
              ..where((f) => f.sectionId.equals(id))
              ..limit(1))
            .get();
    return filed.isEmpty && await remove(id) == 1;
  });

  Future<ReferenceMove> moveWithUndo(
    List<String> ids, {
    String? sectionId,
    String? newName,
  }) => db.transaction(() async {
    final destination = newName == null ? sectionId : await create(newName);
    final previous = <String, String?>{};
    for (final id in ids) {
      final current = await _sectionOf(id);
      if (current == destination) continue;
      previous[id] = current;
      await file(id, destination);
    }
    return (destination: destination, previous: previous);
  });

  Future<String?> _sectionOf(String id) async => (await (db.select(
    db.referenceFilings,
  )..where((f) => f.itemId.equals(id))).getSingleOrNull())?.sectionId;

  Future<void> undoMove(ReferenceMove move) => db.transaction(() async {
    for (final entry in move.previous.entries) {
      // A later edit to this item takes precedence over the snackbar.
      if (await _sectionOf(entry.key) == move.destination) {
        await file(entry.key, entry.value);
      }
    }
  });

  Future<void> file(String itemId, String? sectionId) async {
    if (sectionId == null) {
      await (db.delete(
        db.referenceFilings,
      )..where((f) => f.itemId.equals(itemId))).go();
    } else {
      await db
          .into(db.referenceFilings)
          .insertOnConflictUpdate(
            ReferenceFilingRow(itemId: itemId, sectionId: sectionId),
          );
    }
  }
}
