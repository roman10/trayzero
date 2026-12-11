import 'package:drift/drift.dart';

import '../../domain/sectioned_list.dart';
import '../db/database.dart';
import '../db/distinct_rows.dart';

/// A move of Items between sections, as [ListSectionRepository.undoMove]
/// takes it back: where they went, and where each was before.
typedef SectionMove = ({String? destination, Map<String, String?> previous});

/// The named sections of one [SectionedList] and the Items filed in them.
/// Section ids are the lowercase names (backups and sync rely on it), so a
/// name is unique within its list.
abstract class ListSectionRepository {
  ListSectionRepository._(this.db, this._sections, this._filings)
    : _id = _column(_sections, 'id'),
      _name = _column(_sections, 'name'),
      _itemId = _column(_filings, 'item_id'),
      _sectionId = _column(_filings, 'section_id');

  factory ListSectionRepository(AppDatabase db, SectionedList list) =>
      switch (list) {
        SectionedList.reference => ReferenceSectionRepository(db),
        SectionedList.someday => SomedaySectionRepository(db),
      };

  final AppDatabase db;
  final TableInfo<Table, Object?> _sections;
  final TableInfo<Table, Object?> _filings;
  final GeneratedColumn<String> _id;
  final GeneratedColumn<String> _name;
  final GeneratedColumn<String> _itemId;
  final GeneratedColumn<String> _sectionId;

  static GeneratedColumn<String> _column(TableInfo table, String name) =>
      table.columnsByName[name]! as GeneratedColumn<String>;

  /// Section id → name, ordered by id.
  Stream<Map<String, String>> watchSections() =>
      (db.selectOnly(_sections)
            ..addColumns([_id, _name])
            ..orderBy([OrderingTerm.asc(_id)]))
          .watch()
          .map(
            (rows) => {
              for (final row in rows) row.read(_id)!: row.read(_name)!,
            },
          )
          .distinctDeep();

  /// Item id → section id, for every filed Item.
  Stream<Map<String, String>> watchFilings() =>
      (db.selectOnly(_filings)..addColumns([_itemId, _sectionId]))
          .watch()
          .map(
            (rows) => {
              for (final row in rows) row.read(_itemId)!: row.read(_sectionId)!,
            },
          )
          .distinctDeep();

  Future<String> create(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError.value(name);
    final id = trimmed.toLowerCase();
    await db
        .into(_sections)
        .insert(
          _sectionValues(id: id, name: trimmed),
          mode: InsertMode.insertOrIgnore,
        );
    return id;
  }

  Future<String> rename(String id, String name) => db.transaction(() async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError.value(name);
    final destination = trimmed.toLowerCase();
    if (destination == id) {
      await (db.update(
        _sections,
      )..where((_) => _id.equals(id))).write(_sectionValues(name: trimmed));
    } else {
      // Backup section IDs are the lowercase names. Move every filing before
      // deleting the old key, and reject an occupied destination atomically.
      await db
          .into(_sections)
          .insert(_sectionValues(id: destination, name: trimmed));
      await (db.update(_filings)..where((_) => _sectionId.equals(id))).write(
        _filingValues(sectionId: destination),
      );
      if (await remove(id) != 1) throw StateError('Section no longer exists');
    }
    return destination;
  });

  /// Removes section [id]; what was filed there is then in no section.
  Future<int> remove(String id) =>
      (db.delete(_sections)..where((_) => _id.equals(id))).go();

  /// Removes the section named [name] (see [create]) only while nothing is
  /// filed in it. Returns whether it was removed.
  Future<bool> removeIfEmpty(String name) => db.transaction(() async {
    final id = name.trim().toLowerCase();
    final filed =
        await (db.selectOnly(_filings)
              ..addColumns([_itemId])
              ..where(_sectionId.equals(id))
              ..limit(1))
            .get();
    return filed.isEmpty && await remove(id) == 1;
  });

  /// Files [ids] in section [sectionId] (null for none), or in a new section
  /// named [newName], remembering where each was for [undoMove].
  Future<SectionMove> moveWithUndo(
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

  Future<String?> _sectionOf(String id) async =>
      (await (db.selectOnly(_filings)
                ..addColumns([_sectionId])
                ..where(_itemId.equals(id)))
              .getSingleOrNull())
          ?.read(_sectionId);

  Future<void> undoMove(SectionMove move) => db.transaction(() async {
    for (final entry in move.previous.entries) {
      // A later edit to this item takes precedence over the snackbar.
      if (await _sectionOf(entry.key) == move.destination) {
        await file(entry.key, entry.value);
      }
    }
  });

  Future<void> file(String itemId, String? sectionId) async {
    if (sectionId == null) {
      await (db.delete(_filings)..where((_) => _itemId.equals(itemId))).go();
    } else {
      await db
          .into(_filings)
          .insertOnConflictUpdate(
            _filingValues(itemId: itemId, sectionId: sectionId),
          );
    }
  }

  /// A section row of this list's table, or the columns to update.
  Insertable<Object?> _sectionValues({String? id, required String name});

  /// A filing row of this list's table, or the columns to update.
  Insertable<Object?> _filingValues({
    String? itemId,
    required String sectionId,
  });
}

/// Reference's sections, as the library files references.
class ReferenceSectionRepository extends ListSectionRepository {
  ReferenceSectionRepository(AppDatabase db)
    : super._(db, db.referenceSections, db.referenceFilings);

  @override
  Insertable<Object?> _sectionValues({String? id, required String name}) =>
      ReferenceSectionsCompanion(id: Value.absentIfNull(id), name: Value(name));

  @override
  Insertable<Object?> _filingValues({
    String? itemId,
    required String sectionId,
  }) => ReferenceFilingsCompanion(
    itemId: Value.absentIfNull(itemId),
    sectionId: Value(sectionId),
  );
}

/// Someday / Maybe's sections (ADR 0025).
class SomedaySectionRepository extends ListSectionRepository {
  SomedaySectionRepository(AppDatabase db)
    : super._(db, db.somedaySections, db.somedayFilings);

  @override
  Insertable<Object?> _sectionValues({String? id, required String name}) =>
      SomedaySectionsCompanion(id: Value.absentIfNull(id), name: Value(name));

  @override
  Insertable<Object?> _filingValues({
    String? itemId,
    required String sectionId,
  }) => SomedayFilingsCompanion(
    itemId: Value.absentIfNull(itemId),
    sectionId: Value(sectionId),
  );
}
