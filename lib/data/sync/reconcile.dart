import 'package:collection/collection.dart';
import 'package:drift/drift.dart';

import '../../core/search_text.dart';
import '../../domain/context_names.dart';
import '../../domain/entities/entities.dart';
import '../../domain/tags.dart';
import '../../domain/today_focus.dart';
import '../db/database.dart';
import '../mappers.dart';
import 'alias_moves.dart';
import 'row_state.dart';
import 'sync_changes.dart';
import 'synced_schema.dart';
import 'table_rows.dart';

/// Shows the merged state in the tables, whole (ADR 0020 §3).
///
/// Field-by-field merging can produce combinations no single device wrote:
/// an Item in a Project another device deleted, two `@home` contexts, an
/// Item whose section belongs to another Project. What the tables show is
/// derived from the merged rows alone, and what they do not show as merged
/// is kept in [RowState.withheld], so every device that holds the same
/// merged rows shows the same, whatever order the changes came in: a tag
/// link whose Item was deleted here returns when the Item does. Runs with
/// capture paused; only merging duplicates ([planDuplicateMerges]) writes
/// changes that sync.
final class Reconciler {
  Reconciler(this._db)
    : _schema = syncSchemaOf(_db),
      _rows = TableRows(_db),
      _states = RowStates(_db);

  final AppDatabase _db;
  final SyncSchema _schema;
  final TableRows _rows;
  final RowStates _states;

  /// Makes every table show what the merge holds:
  ///
  /// - a reference to a merged-away row shows the row it merged into, and a
  ///   link to one is shown under that key;
  /// - a reference to a row that is gone is empty, or its row is not shown,
  ///   as the [SyncReference] says;
  /// - an Item shows a section only of its Project, and Today focus only in
  ///   a status that can hold it (the parts of `enforceItemInvariants` a
  ///   merge can break; dates are left alone, ADR 0032).
  ///
  /// Parents first, so each table is settled by the ones before it. Looks
  /// only at rows with something withheld and rows that break a rule, and
  /// writes only what differs.
  Future<void> derive(SyncChanges changes) async {
    final view = _View(_db);
    for (final table in _schema.parentsFirst) {
      if (table.references.isEmpty) continue;
      final withheld = await _states.withheldOf(table.name);
      final ids = {
        ...withheld.keys,
        ...await _rowIds(table, _breaksARule(table)),
      };
      // Links to show under a key other than the one they were sent under.
      final moved = <String, Map<String, Object?>>{};
      for (final id in ids.toList()..sort()) {
        final state = withheld[id] ?? await _states.get(table.name, id);
        // Shown for another row, which decides about it below.
        if (state == null || state.deleted) continue;
        await _deriveRow(table, id, state, view, moved, changes);
      }
      if (table.hasCompositeKey) await _showMoved(table, moved, changes);
    }
  }

  Future<void> _deriveRow(
    SyncedTable table,
    String id,
    RowState state,
    _View view,
    Map<String, Map<String, Object?>> moved,
    SyncChanges changes,
  ) async {
    final hidden = state.isHidden(table);
    final row = hidden
        ? null
        : await _rows.read(table, id, table.syncedColumns);
    if (row == null && !hidden) return;
    final merged = {...?row, ...state.withheld};
    final shown = await view.of(table, merged);
    final shownId = shown == null ? null : table.rowIdOf(shown);

    if (shownId != id) {
      if (shown != null) moved[shownId!] = shown;
      if (row == null) return;
      await _states.put(table.name, id, state.withholding(merged));
      await remove(table, id);
      changes.removedRow(table.name, id);
      return;
    }
    if (row == null) {
      await _rows.insert(table, {...table.localInsertValues, ...shown!});
      changes.wrote(table.name, id);
    } else {
      final differing = {
        for (final MapEntry(:key, :value) in shown!.entries)
          if (row[key] != value) key: value,
      };
      if (differing.isNotEmpty) {
        await _rows.update(table, id, differing);
        changes.wrote(table.name, id);
      }
    }
    final withheld = {
      for (final MapEntry(:key, :value) in merged.entries)
        if (shown[key] != value) key: value,
    };
    if (!const MapEquality<String, Object?>().equals(
      withheld,
      state.withheld,
    )) {
      await _states.put(table.name, id, state.withholding(withheld));
    }
  }

  /// Shows exactly the [moved] links among those with no live state of
  /// their own.
  Future<void> _showMoved(
    SyncedTable table,
    Map<String, Map<String, Object?>> moved,
    SyncChanges changes,
  ) async {
    for (final MapEntry(key: id, value: row) in moved.entries) {
      if (await _rows.exists(table, id)) continue;
      await _rows.insert(table, {...table.localInsertValues, ...row});
      changes.wrote(table.name, id);
    }
    for (final id in await _rowIds(table, withoutLiveState(table))) {
      if (moved.containsKey(id)) continue;
      await remove(table, id);
      changes.removedRow(table.name, id);
    }
  }

  /// Removes a row from its table. First withholds what the rows referring
  /// to it hold merged, which SQLite's foreign-key actions would drop.
  Future<void> remove(SyncedTable table, String rowId) async {
    for (final child in _schema.tables.values) {
      for (final ref in child.references) {
        if (ref.parent != table.name) continue;
        final ids = await _rowIds(child, '"${ref.column}" = ?', [rowId]);
        for (final id in ids) {
          final state = await _states.get(child.name, id);
          final live = state != null && !state.deleted;
          switch (ref.onMissing) {
            case OnMissingParent.setNull:
              if (live && !state.withheld.containsKey(ref.column)) {
                await _states.put(
                  child.name,
                  id,
                  state.withholding({...state.withheld, ref.column: rowId}),
                );
              }
              await _rows.update(child, id, {ref.column: null});
            case OnMissingParent.delete:
              if (live) {
                final row = await _rows.read(child, id, child.syncedColumns);
                await _states.put(
                  child.name,
                  id,
                  state.withholding({...?row, ...state.withheld}),
                );
              }
              await remove(child, id);
          }
        }
      }
    }
    await _rows.delete(table, rowId);
  }

  /// SQL for the rows of [table] that show what [derive] does not allow.
  static String _breaksARule(SyncedTable table) => [
    for (final ref in table.references) ...[
      '"${ref.column}" IN (SELECT from_id FROM id_aliases '
          "WHERE table_name = '${ref.parent}')",
      '("${ref.column}" IS NOT NULL AND "${ref.column}" NOT IN '
          '(SELECT id FROM "${ref.parent}"))',
    ],
    if (table.name == 'items') ...[
      '(section_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM '
          'project_sections s WHERE s.id = items.section_id '
          'AND s.project_id IS items.project_id))',
      '(focused_at IS NOT NULL AND status IN '
          "(${_unfocusable.map((s) => "'$s'").join(', ')}))",
    ],
  ].join(' OR ');

  static final _unfocusable = {
    for (final s in ItemStatus.values)
      if (!canHoldFocus(s)) s.name,
  };

  /// Recomputes the search text of merged Items, writing only what differs.
  Future<void> refreshSearchText(Iterable<String> ids) async {
    final all = ids.toList();
    for (var i = 0; i < all.length; i += 500) {
      final chunk = all.sublist(i, i + 500 > all.length ? all.length : i + 500);
      final rows = await (_db.select(
        _db.items,
      )..where((t) => t.id.isIn(chunk))).get();
      for (final row in rows) {
        final search = searchTextFor(row.title, row.notes);
        if (search == row.searchText) continue;
        await (_db.update(_db.items)..where((t) => t.id.equals(row.id))).write(
          ItemsCompanion(searchText: Value(search)),
        );
      }
    }
  }

  /// Refreshes the search text of merged checklist lines, which does not
  /// sync.
  Future<void> normalizeChecklists(Iterable<String> ids) async {
    final all = ids.toList();
    for (var i = 0; i < all.length; i += 500) {
      final rows = await (_db.select(
        _db.checklistItems,
      )..where((t) => t.id.isIn(all.skip(i).take(500)))).get();
      for (final row in rows) {
        final search = normalizeForSearch(row.title);
        if (search == row.searchText) continue;
        await (_db.update(_db.checklistItems)
              ..where((t) => t.id.equals(row.id)))
            .write(ChecklistItemsCompanion(searchText: Value(search)));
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

  Future<List<String>> _rowIds(
    SyncedTable table,
    String where, [
    List<String> arguments = const [],
  ]) async {
    final rows = await _db
        .customSelect(
          'SELECT ${table.rowIdSql('"${table.name}"')} AS row_id '
          'FROM "${table.name}" WHERE $where',
          variables: [for (final a in arguments) Variable<String>(a)],
        )
        .get();
    return [for (final r in rows) r.read<String>('row_id')];
  }
}

/// What a merged row shows, given the rows its table refers to. Remembers
/// what it looked up, so it is good for one [Reconciler.derive] only, which
/// settles a table before the ones that refer to it.
final class _View {
  _View(this._db) : _aliases = AliasMoves(_db);

  final AppDatabase _db;
  final AliasMoves _aliases;
  final _found = <(String, String), String?>{};
  final _sectionProjects = <String, String?>{};

  /// The row [merged] of [table] as shown, or null when it is not.
  Future<Map<String, Object?>?> of(
    SyncedTable table,
    Map<String, Object?> merged,
  ) async {
    final shown = {...merged};
    for (final ref in table.references) {
      final id = merged[ref.column];
      if (id is! String) continue;
      final parent = await _parent(ref.parent, id);
      if (parent == null && ref.onMissing == OnMissingParent.delete) {
        return null;
      }
      shown[ref.column] = parent;
    }
    if (table.name == 'items') {
      final section = shown['section_id'];
      if (section is String &&
          await _projectOf(section) != shown['project_id']) {
        shown['section_id'] = null;
      }
      if (Reconciler._unfocusable.contains(shown['status'])) {
        shown['focused_at'] = null;
      }
    }
    return shown;
  }

  /// The row that [id] of [table] is now, or null when it is gone.
  Future<String?> _parent(String table, String id) async {
    final key = (table, id);
    if (_found.containsKey(key)) return _found[key];
    final survivor = await _aliases.survivor(table, id);
    final row = await _db
        .customSelect(
          'SELECT 1 FROM "$table" WHERE id = ?',
          variables: [Variable<String>(survivor)],
        )
        .getSingleOrNull();
    return _found[key] = row == null ? null : survivor;
  }

  Future<String?> _projectOf(String section) async {
    if (_sectionProjects.containsKey(section)) {
      return _sectionProjects[section];
    }
    final row = await _db
        .customSelect(
          'SELECT project_id FROM project_sections WHERE id = ?',
          variables: [Variable<String>(section)],
        )
        .getSingleOrNull();
    return _sectionProjects[section] = row?.read<String>('project_id');
  }
}
