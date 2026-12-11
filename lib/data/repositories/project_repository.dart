import 'package:drift/drift.dart';

import '../../domain/assistant/assistant_limits.dart';
import '../../domain/entities/entities.dart';
import '../db/database.dart';
import '../mappers.dart';
import '../db/distinct_rows.dart';
import 'assistant_limits_repository.dart';

class ProjectRepository {
  ProjectRepository(this._db);
  final AppDatabase _db;

  SimpleSelectStatement<$ProjectsTable, ProjectRow> get _all =>
      _db.select(_db.projects)..orderBy([
        (t) => OrderingTerm.asc(t.status),
        (t) => OrderingTerm.desc(t.updatedAt),
      ]);

  /// One-shot [watchAll].
  Future<List<Project>> all() async =>
      [for (final r in await _all.get()) r.toEntity()];

  Stream<List<Project>> watchAll() {
    return _all
        .watch()
        .distinctRows()
        .map((rows) => rows.map((r) => r.toEntity()).toList());
  }

  Stream<List<Project>> watchByStatus(ProjectStatus status) {
    final query = _db.select(_db.projects)
      ..where((t) => t.status.equals(status.name))
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    return query
        .watch()
        .distinctRows()
        .map((rows) => rows.map((r) => r.toEntity()).toList());
  }

  /// How many Projects have [status]: the length of [watchByStatus] without
  /// reading a row.
  Stream<int> watchCountByStatus(ProjectStatus status) {
    final count = _db.projects.id.count();
    final query = _db.selectOnly(_db.projects)
      ..addColumns([count])
      ..where(_db.projects.status.equals(status.name));
    return query.map((row) => row.read(count) ?? 0).watchSingle().distinct();
  }

  Future<Project?> getById(String id) async {
    final row =
        await (_db.select(_db.projects)..where((t) => t.id.equals(id)))
            .getSingleOrNull();
    return row?.toEntity();
  }

  /// Inserts or saves an ordinary edit of [project]. An existing row keeps
  /// its stored `lastReviewedAt`: an edit screen's copy may predate a review
  /// mark made meanwhile, so only [markReviewed] writes it.
  Future<void> upsert(Project project) async {
    final companion = project.toCompanion();
    await _db.into(_db.projects).insert(
      companion,
      onConflict: DoUpdate(
        (_) => companion.copyWith(lastReviewedAt: const Value.absent()),
      ),
    );
  }

  /// Change only lifecycle status; a stale review card cannot overwrite edits
  /// to the Project's outcome or recreate a Project that has been deleted.
  Future<void> changeStatus(String id, ProjectStatus status, DateTime now) async {
    final count = await (_db.update(_db.projects)..where((t) => t.id.equals(id)))
        .write(ProjectsCompanion(status: Value(status), updatedAt: Value(now)));
    if (count != 1) throw StateError('Project no longer exists');
  }

  /// Save an inline outcome without overwriting a newer metadata or status edit.
  Future<void> updateOutcome(String id, String? outcome, DateTime now) async {
    final count = await (_db.update(_db.projects)..where((t) => t.id.equals(id)))
        .write(ProjectsCompanion(outcome: Value(outcome), updatedAt: Value(now)));
    if (count != 1) throw StateError('Project no longer exists');
  }

  /// Save the fields from Edit project without rewriting the inline outcome.
  Future<void> updateDetails(
    String id, {
    required String title,
    required String? areaId,
    required DateTime? dueAt,
    required DateTime now,
  }) async {
    // The edit sheet may predate an Area deletion; clear it as the task save
    // does instead of writing a dangling reference.
    final count = await _db.transaction(() async {
      var safeAreaId = areaId;
      if (safeAreaId != null) {
        final area = await (_db.select(_db.areas)
              ..where((t) => t.id.equals(safeAreaId!)))
            .getSingleOrNull();
        if (area == null) safeAreaId = null;
      }
      return (_db.update(_db.projects)..where((t) => t.id.equals(id))).write(
        ProjectsCompanion(
          title: Value(title),
          areaId: Value(safeAreaId),
          dueAt: Value(dueAt),
          updatedAt: Value(now),
        ),
      );
    });
    if (count != 1) throw StateError('Project no longer exists');
  }

  /// Switch between parallel and sequential mode without rewriting any
  /// other field. Item statuses never change: the mode is a read-time rule.
  Future<void> setSequential(String id, bool sequential, DateTime now) async {
    final count = await (_db.update(_db.projects)..where((t) => t.id.equals(id)))
        .write(
          ProjectsCompanion(
            sequential: Value(sequential),
            updatedAt: Value(now),
          ),
        );
    if (count != 1) throw StateError('Project no longer exists');
  }

  /// Records a Weekly Review pass. Does not stamp `updatedAt`, so marking a
  /// Project reviewed never reorders the Projects list.
  Future<void> markReviewed(String id, DateTime now) async {
    final count = await (_db.update(_db.projects)..where((t) => t.id.equals(id)))
        .write(ProjectsCompanion(lastReviewedAt: Value(now)));
    if (count != 1) throw StateError('Project no longer exists');
  }

  /// Bulk upsert in a single batched transaction, writing every column
  /// (a restore replaces rows wholesale). See [ItemRepository.upsertAll].
  Future<void> upsertAll(List<Project> rows) async {
    if (rows.isEmpty) return;
    await _db.batch((b) {
      b.insertAllOnConflictUpdate(
        _db.projects,
        rows.map((r) => r.toCompanion()).toList(),
      );
    });
  }

  Future<void> delete(String id) async {
    await _db.transaction(() async {
      await _keepHiddenArea(id);
      // The Project's sections go with it; their Items keep no section.
      await (_db.update(_db.items)..where((t) => t.projectId.equals(id))).write(
        const ItemsCompanion(projectId: Value(null), sectionId: Value(null)),
      );
      await (_db.delete(
        _db.projectSections,
      )..where((s) => s.projectId.equals(id))).go();
      await (_db.delete(_db.projects)..where((t) => t.id.equals(id))).go();
    });
  }

  /// Items in a Project whose Area is hidden from AI assistants are hidden
  /// with it (ADR 0023 §6). Those with no Area of their own take the
  /// Project's, so deleting the Project does not show them to assistants.
  Future<void> _keepHiddenArea(String id) async {
    final areaId = (await getById(id))?.areaId;
    if (areaId == null) return;
    final area = await (_db.select(
      _db.areas,
    )..where((t) => t.id.equals(areaId))).getSingleOrNull();
    if (area == null) return;
    final limits = await AssistantLimitsRepository(_db).get();
    if (!isAreaHidden(area.toEntity(), limits.hiddenAreas)) return;
    await (_db.update(
      _db.items,
    )..where((t) => t.projectId.equals(id) & t.areaId.isNull())).write(
      ItemsCompanion(areaId: Value(areaId)),
    );
  }
}
