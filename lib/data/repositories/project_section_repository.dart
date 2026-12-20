import 'package:drift/drift.dart';

import '../../domain/entities/entities.dart';
import '../db/database.dart';
import '../mappers.dart';
import '../db/distinct_rows.dart';

/// What deleting a section removed, so Undo can put it back.
typedef SectionRemoval = ({Section section, List<String> itemIds});

/// Sections inside Projects (ADR 0015).
class ProjectSectionRepository {
  ProjectSectionRepository(this._db);
  final AppDatabase _db;

  SimpleSelectStatement<$ProjectSectionsTable, ProjectSectionRow> _ofProject(
    String projectId,
  ) => _db.select(_db.projectSections)
    ..where((s) => s.projectId.equals(projectId))
    ..orderBy([
      (s) => OrderingTerm.asc(s.sortOrder),
      (s) => OrderingTerm.asc(s.id),
    ]);

  /// [projectId]'s sections in display order.
  Stream<List<Section>> watchForProject(String projectId) => _ofProject(
    projectId,
  ).watch().distinctRows().map((rows) => [for (final r in rows) r.toEntity()]);

  Future<List<Section>> getForProject(String projectId) async => [
    for (final r in await _ofProject(projectId).get()) r.toEntity(),
  ];

  /// One subscription for Do, including phased projects with no sections
  /// left (all their unsectioned actions are independent).
  Stream<Map<String, List<Section>>> watchPhases() {
    final p = _db.projects;
    final s = _db.projectSections;
    final query =
        _db.select(p).join([leftOuterJoin(s, s.projectId.equalsExp(p.id))])
          ..where(p.phased & p.sequential)
          ..orderBy([OrderingTerm.asc(s.sortOrder), OrderingTerm.asc(s.id)]);
    return query
        .watch()
        .map(
          (rows) => [
            for (final row in rows)
              (row.readTable(p).id, row.readTableOrNull(s)),
          ],
        )
        .distinctRows()
        .map((rows) {
          final phases = <String, List<Section>>{};
          for (final (id, section) in rows) {
            final sections = phases[id] ??= [];
            if (section != null) sections.add(section.toEntity());
          }
          return phases;
        });
  }

  /// Every section's title by id, for labelling Items outside their
  /// Project screen.
  Stream<Map<String, String>> watchTitles() => _db
      .select(_db.projectSections)
      .watch()
      .distinctRows()
      .map((rows) => {for (final r in rows) r.id: r.title});

  /// Every section, for backups and imports.
  Future<List<Section>> all() async => [
    for (final r in await _db.select(_db.projectSections).get()) r.toEntity(),
  ];

  /// Adds a section named [title] after [projectId]'s last one.
  Future<Section> create(
    String projectId,
    String title, {
    required String id,
  }) => _db.transaction(() async {
    final last = _db.projectSections.sortOrder.max();
    final top =
        (await (_db.selectOnly(_db.projectSections)
                  ..addColumns([last])
                  ..where(_db.projectSections.projectId.equals(projectId)))
                .getSingle())
            .read(last);
    final section = Section(
      id: id,
      projectId: projectId,
      title: _clean(title),
      sortOrder: top == null ? 0 : top + 1,
    );
    await _db.into(_db.projectSections).insert(section.toRow());
    return section;
  });

  Future<void> setOneAtATime(String id, bool value) async {
    final count =
        await (_db.update(_db.projectSections)..where((s) => s.id.equals(id)))
            .write(ProjectSectionsCompanion(oneAtATime: Value(value)));
    if (count != 1) throw StateError('Section no longer exists');
  }

  Future<void> rename(String id, String title) async {
    final count =
        await (_db.update(_db.projectSections)..where((s) => s.id.equals(id)))
            .write(ProjectSectionsCompanion(title: Value(_clean(title))));
    if (count != 1) throw StateError('Section no longer exists');
  }

  /// Renumbers one Project's sections to follow [orderedIds].
  Future<void> reorder(List<String> orderedIds) => _db.batch((b) {
    for (final (i, id) in orderedIds.indexed) {
      b.update(
        _db.projectSections,
        ProjectSectionsCompanion(sortOrder: Value(i)),
        where: (s) => s.id.equals(id),
      );
    }
  });

  /// Deletes the section; its Items, open or done, stay in the Project with
  /// no section. They are ungrouped here rather than by the foreign key so
  /// Item streams notice.
  Future<SectionRemoval?> delete(String id) => _db.transaction(() async {
    final row = await (_db.select(
      _db.projectSections,
    )..where((s) => s.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    final members = _db.selectOnly(_db.items)
      ..addColumns([_db.items.id])
      ..where(_db.items.sectionId.equals(id));
    final itemIds = await members.map((r) => r.read(_db.items.id)!).get();
    await (_db.update(_db.items)..where((t) => t.sectionId.equals(id))).write(
      const ItemsCompanion(sectionId: Value(null)),
    );
    await (_db.delete(_db.projectSections)..where((s) => s.id.equals(id))).go();
    return (section: row.toEntity(), itemIds: itemIds);
  });

  /// Undoes [delete]. Items moved to another section or Project meanwhile
  /// stay where the user put them; a deleted Project is not brought back.
  Future<void> restore(SectionRemoval removal) => _db.transaction(() async {
    final section = removal.section;
    final project = await (_db.select(
      _db.projects,
    )..where((p) => p.id.equals(section.projectId))).getSingleOrNull();
    if (project == null) return;
    await _db
        .into(_db.projectSections)
        .insert(section.toRow(), mode: InsertMode.insertOrIgnore);
    for (var start = 0; start < removal.itemIds.length; start += 500) {
      final chunk = removal.itemIds.skip(start).take(500);
      await (_db.update(_db.items)..where(
            (t) =>
                t.id.isIn(chunk) &
                t.sectionId.isNull() &
                t.projectId.equals(section.projectId),
          ))
          .write(ItemsCompanion(sectionId: Value(section.id)));
    }
  });

  /// Bulk upsert for restores and imports, writing every column.
  Future<void> upsertAll(List<Section> sections) async {
    if (sections.isEmpty) return;
    await _db.batch(
      (b) => b.insertAllOnConflictUpdate(_db.projectSections, [
        for (final s in sections) s.toRow(),
      ]),
    );
  }

  static String _clean(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) throw ArgumentError.value(title, 'title');
    return trimmed;
  }
}
