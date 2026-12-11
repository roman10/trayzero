import 'package:drift/drift.dart';

import '../../domain/entities/entities.dart';
import '../db/database.dart';
import '../mappers.dart';
import '../db/distinct_rows.dart';

class AreaRepository {
  AreaRepository(this._db);
  final AppDatabase _db;

  SimpleSelectStatement<$AreasTable, AreaRow> get _all =>
      _db.select(_db.areas)..orderBy([(t) => OrderingTerm.asc(t.name)]);

  /// One-shot [watchAll].
  Future<List<Area>> all() async =>
      [for (final r in await _all.get()) r.toEntity()];

  Stream<List<Area>> watchAll() {
    return _all
        .watch()
        .distinctRows()
        .map((rows) => rows.map((r) => r.toEntity()).toList());
  }

  Future<Area?> getById(String id) async {
    final row = await (_db.select(_db.areas)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row?.toEntity();
  }

  Future<void> upsert(Area area) =>
      _db.into(_db.areas).insertOnConflictUpdate(area.toCompanion());

  /// Bulk upsert in a single batched transaction. See
  /// [ItemRepository.upsertAll].
  Future<void> upsertAll(List<Area> rows) async {
    if (rows.isEmpty) return;
    await _db.batch((b) {
      b.insertAllOnConflictUpdate(
        _db.areas,
        rows.map((r) => r.toCompanion()).toList(),
      );
    });
  }

  Future<void> delete(String id) => _db.transaction(() async {
    await (_db.update(_db.projects)..where((t) => t.areaId.equals(id)))
        .write(const ProjectsCompanion(areaId: Value(null)));
    await (_db.delete(_db.areas)..where((t) => t.id.equals(id))).go();
  });
}
