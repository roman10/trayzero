import 'package:drift/drift.dart';

import '../../core/search_text.dart';
import '../../domain/context_names.dart';
import '../../domain/item_invariants.dart';
import '../../domain/tags.dart';
import '../db/database.dart';
import '../mappers.dart';
import 'sync_changes.dart';
import 'synced_schema.dart';

/// Keeps the database whole after remote changes are applied (ADR 0020).
///
/// Field-by-field merging can produce combinations no single device wrote:
/// an Item in a Project another device deleted, two `@home` contexts, an
/// Item whose section belongs to another Project. Everything here is
/// decided from the merged rows alone, so every device that holds the same rows reaches
/// the same result. Repairs run with capture paused; only [mergeDuplicates]
/// writes changes that sync.
final class Reconciler {
  Reconciler(this._db) : _schema = syncSchemaOf(_db);

  final AppDatabase _db;
  final SyncSchema _schema;

  static const _maxPasses = 16;

  /// Points references to merged-away rows at the row they merged into.
  /// A reference that would duplicate an existing link is left for
  /// [repairReferences] to remove.
  Future<void> resolveAliases(SyncChanges changes, {String? parent}) async {
    for (var pass = 0; pass < _maxPasses; pass++) {
      var moved = 0;
      for (final (table, ref) in _references(parent: parent)) {
        final from =
            'SELECT from_id FROM id_aliases '
            "WHERE table_name = '${ref.parent}'";
        final where = '"${ref.column}" IN ($from)';
        final ids = await _rowIds(table, where);
        if (ids.isEmpty) continue;
        moved += await _db.customUpdate(
          'UPDATE OR IGNORE "${table.name}" SET "${ref.column}" = '
          '(SELECT to_id FROM id_aliases WHERE table_name = '
          "'${ref.parent}' AND from_id = \"${table.name}\".\"${ref.column}\") "
          'WHERE $where',
        );
        for (final id in ids) {
          changes.wrote(table.name, id);
        }
      }
      if (moved == 0) return;
    }
  }

  /// Before a remote delete removes a merged-away row, moves its references
  /// to the row it merged into, so a cascade does not drop them.
  Future<void> beforeDelete(
    String table,
    String rowId,
    SyncChanges changes,
  ) async {
    final alias = await _db
        .customSelect(
          'SELECT 1 FROM id_aliases WHERE table_name = ? AND from_id = ?',
          variables: [Variable<String>(table), Variable<String>(rowId)],
        )
        .getSingleOrNull();
    if (alias != null) await resolveAliases(changes, parent: table);
  }

  /// Clears or removes references to rows that no longer exist, as the
  /// declared [SyncReference]s say.
  Future<void> repairReferences(SyncChanges changes) async {
    for (var pass = 0; pass < _maxPasses; pass++) {
      var repaired = 0;
      for (final (table, ref) in _references()) {
        final parentKey = _schema[ref.parent]!.keyColumns.single;
        final where =
            '"${ref.column}" IS NOT NULL AND "${ref.column}" NOT IN '
            '(SELECT "$parentKey" FROM "${ref.parent}")';
        final ids = await _rowIds(table, where);
        if (ids.isEmpty) continue;
        repaired += ids.length;
        switch (ref.onMissing) {
          case OnMissingParent.setNull:
            final cleared = [ref.column, ...ref.alsoClear];
            await _db.customUpdate(
              'UPDATE "${table.name}" SET '
              '${cleared.map((c) => '"$c" = NULL').join(', ')} WHERE $where',
            );
            for (final id in ids) {
              changes.wrote(table.name, id);
            }
          case OnMissingParent.delete:
            await _db.customUpdate('DELETE FROM "${table.name}" WHERE $where');
            for (final id in ids) {
              changes.removedRow(table.name, id);
            }
        }
      }
      if (repaired == 0) return;
    }
  }

  /// Clears an Item's section when the section belongs to another Project:
  /// one device moved the Item to another Project while another filed it in
  /// a section of the old one. Saving an edit does the same (ADR 0015).
  Future<void> repairItemSections(SyncChanges changes) async {
    const where =
        'section_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM project_sections s '
        'WHERE s.id = items.section_id AND s.project_id IS items.project_id)';
    final ids = await _db
        .customSelect('SELECT id FROM items WHERE $where')
        .get();
    if (ids.isEmpty) return;
    await _db.customUpdate('UPDATE items SET section_id = NULL WHERE $where');
    for (final row in ids) {
      changes.wrote('items', row.read<String>('id'));
    }
  }

  /// Applies the Item invariants to merged Items and refreshes their search
  /// text, writing only what differs. Dates are left alone: an all-day
  /// Item's day is read as its local midnight wherever it is (ADR 0032), so
  /// no zone's midnight is written here.
  Future<void> normalizeItems(Iterable<String> ids) async {
    final all = ids.toList();
    for (var i = 0; i < all.length; i += 500) {
      final chunk = all.sublist(i, i + 500 > all.length ? all.length : i + 500);
      final rows = await (_db.select(
        _db.items,
      )..where((t) => t.id.isIn(chunk))).get();
      for (final row in rows) {
        final item = row.toEntity();
        final fixed = enforceItemInvariants(item);
        final search = searchTextFor(item.title, item.notes);
        final update = ItemsCompanion(
          focusedAt: fixed.focusedAt == item.focusedAt
              ? const Value.absent()
              : Value(fixed.focusedAt),
          sectionId: fixed.sectionId == item.sectionId
              ? const Value.absent()
              : Value(fixed.sectionId),
          searchText: search == row.searchText
              ? const Value.absent()
              : Value(search),
        );
        if (update.toColumns(false).isEmpty) continue;
        await (_db.update(
          _db.items,
        )..where((t) => t.id.equals(row.id))).write(update);
      }
    }
  }

  /// Merges contexts and tags that two devices created separately under the
  /// same name, keeping the lowest id and leaving a forwarding address in
  /// `id_aliases`. Returns the merges as (table, from, to); the caller
  /// records the aliases and deletes the merged-away rows with capture on.
  Future<List<(String, String, String)>> planDuplicateMerges() async {
    final contexts = await _db.select(_db.contexts).get();
    final tags = await _db.select(_db.tags).get();
    return [
      for (final MapEntry(key: from, value: to) in planDuplicateContextMerge(
        contexts.map((r) => r.toEntity()),
        const {},
        survivor: DuplicateSurvivor.lowestId,
      ).entries)
        ('contexts', from, to),
      for (final MapEntry(key: from, value: to) in planDuplicateTagMerge(
        tags.map((r) => r.toEntity()),
      ).entries)
        ('tags', from, to),
    ];
  }

  Iterable<(SyncedTable, SyncReference)> _references({String? parent}) sync* {
    for (final table in _schema.tables.values) {
      for (final ref in table.references) {
        if (parent == null || ref.parent == parent) yield (table, ref);
      }
    }
  }

  Future<List<String>> _rowIds(SyncedTable table, String where) async {
    final rows = await _db
        .customSelect(
          'SELECT ${table.rowIdSql('"${table.name}"')} AS row_id '
          'FROM "${table.name}" WHERE $where',
        )
        .get();
    return [for (final r in rows) r.read<String>('row_id')];
  }
}
