import 'package:drift/drift.dart';

import '../../core/id_generator.dart';
import '../../core/search_text.dart';
import '../../domain/checklist_text.dart';
import '../../domain/entities/entities.dart';
import '../db/database.dart';
import '../db/distinct_rows.dart';

/// The checklists inside Items (ADR 0037). Like tags, writes are targeted and
/// never stamp `items.updatedAt`: ticking a line is not an edit of the task.
class ChecklistRepository {
  ChecklistRepository(this._db, this._ids);
  final AppDatabase _db;
  final IdGenerator _ids;

  SimpleSelectStatement<$ChecklistItemsTable, ChecklistItemRow> _ordered() =>
      _db.select(_db.checklistItems)..orderBy([
        (t) => OrderingTerm.asc(t.itemId),
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.id),
      ]);

  static ChecklistItem _entity(ChecklistItemRow r) => ChecklistItem(
    id: r.id,
    itemId: r.itemId,
    title: r.title,
    done: r.done,
    sortOrder: r.sortOrder,
  );

  static ChecklistItemRow _row(ChecklistItem i) => ChecklistItemRow(
    id: i.id,
    itemId: i.itemId,
    title: i.title,
    done: i.done,
    sortOrder: i.sortOrder,
    searchText: normalizeForSearch(i.title),
  );

  static Map<String, Checklist> _group(List<ChecklistItemRow> rows) {
    final out = <String, List<ChecklistItem>>{};
    for (final r in rows) {
      (out[r.itemId] ??= []).add(_entity(r));
    }
    return out.map((id, items) => MapEntry(id, Checklist(items)));
  }

  /// Every checklist, by Item id. Items without one are absent.
  Stream<Map<String, Checklist>> watchByItem() =>
      _ordered().watch().distinctRows().map(_group);

  Future<Map<String, Checklist>> allByItem() async =>
      _group(await _ordered().get());

  Future<Checklist> getForItem(String itemId) async => Checklist([
    for (final r
        in await (_ordered()..where((t) => t.itemId.equals(itemId))).get())
      _entity(r),
  ]);

  /// Adds [lines] to [itemId]'s checklist after the line [afterId], first
  /// with [atStart], or else at the end. Lines without a title are left out.
  Future<List<ChecklistItem>> add(
    String itemId,
    Iterable<ChecklistLine> lines, {
    String? afterId,
    bool atStart = false,
  }) => _db.transaction(() async {
    final current = await getForItem(itemId);
    final after = current.indexWhere((i) => i.id == afterId);
    final at = atStart ? 0 : (after < 0 ? current.length : after + 1);
    final added = [
      for (final line in lines)
        if (cleanChecklistTitle(line.title) case final title
            when title.isNotEmpty)
          ChecklistItem(
            id: _ids.newId(),
            itemId: itemId,
            title: title,
            done: line.done,
          ),
    ];
    await _write(current, [...current.take(at), ...added, ...current.skip(at)]);
    return added;
  });

  /// Stores [line], a new one, after the line [afterId], or first without
  /// it. Does nothing when its Item is gone.
  Future<void> insertLine(ChecklistItem line, {String? afterId}) =>
      _db.transaction(() async {
        final parent = await (_db.select(
          _db.items,
        )..where((t) => t.id.equals(line.itemId))).getSingleOrNull();
        if (parent == null) return;
        final current = await getForItem(line.itemId);
        final after = current.indexWhere((i) => i.id == afterId);
        // The line above can be gone since: then the end is nearest.
        final at = afterId == null
            ? 0
            : after < 0
            ? current.length
            : after + 1;
        await _write(current, [...current.take(at), line, ...current.skip(at)]);
      });

  Future<void> setDone(String id, bool done) =>
      (_db.update(_db.checklistItems)..where((t) => t.id.equals(id))).write(
        ChecklistItemsCompanion(done: Value(done)),
      );

  /// Empties every box of [itemId]'s checklist.
  Future<void> clearDone(String itemId) =>
      (_db.update(_db.checklistItems)
            ..where((t) => t.itemId.equals(itemId) & t.done))
          .write(const ChecklistItemsCompanion(done: Value(false)));

  /// Renames the line; a blank [title] changes nothing.
  Future<void> rename(String id, String title) async {
    final clean = cleanChecklistTitle(title);
    if (clean.isEmpty) return;
    await (_db.update(_db.checklistItems)..where((t) => t.id.equals(id))).write(
      ChecklistItemsCompanion(
        title: Value(clean),
        searchText: Value(normalizeForSearch(clean)),
      ),
    );
  }

  /// Puts [itemId]'s lines in the order of [orderedIds]. Lines not named (a
  /// sync added one meanwhile) follow in their own order.
  Future<void> reorder(String itemId, List<String> orderedIds) =>
      _db.transaction(() async {
        final current = await getForItem(itemId);
        final byId = {for (final i in current) i.id: i};
        await _write(current, [
          for (final id in orderedIds) ?byId.remove(id),
          ...byId.values,
        ]);
      });

  Future<void> remove(Iterable<String> ids) =>
      (_db.delete(_db.checklistItems)..where((t) => t.id.isIn(ids))).go();

  /// Undoes [remove]: puts back those of [items] that are gone, at their old
  /// positions. Does nothing for an Item deleted meanwhile.
  Future<void> restore(Iterable<ChecklistItem> items) =>
      _db.transaction(() async {
        for (final item in items) {
          final parent = await (_db.select(
            _db.items,
          )..where((t) => t.id.equals(item.itemId))).getSingleOrNull();
          if (parent == null) continue;
          await _db
              .into(_db.checklistItems)
              .insert(_row(item), mode: InsertMode.insertOrIgnore);
        }
      });

  /// Gives each Item in [byItem] exactly that checklist, in list order.
  /// Items not in the map keep theirs.
  Future<void> replaceAll(Map<String, List<ChecklistItem>> byItem) async {
    if (byItem.isEmpty) return;
    await _db.batch((b) {
      for (final MapEntry(key: itemId, value: items) in byItem.entries) {
        final ids = [for (final i in items) i.id];
        b
          ..deleteWhere(
            _db.checklistItems,
            (t) => t.itemId.equals(itemId) & t.id.isNotIn(ids),
          )
          ..insertAllOnConflictUpdate(_db.checklistItems, [
            for (final (index, i) in items.indexed)
              _row(i.copyWith(sortOrder: index)),
          ]);
      }
    });
  }

  /// Saves [next] as the order of a checklist that was [current], writing
  /// only new lines and changed positions: every write syncs.
  Future<void> _write(List<ChecklistItem> current, List<ChecklistItem> next) {
    final known = {for (final i in current) i.id: i.sortOrder};
    return _db.batch((b) {
      for (final (index, item) in next.indexed) {
        if (!known.containsKey(item.id)) {
          b.insert(_db.checklistItems, _row(item.copyWith(sortOrder: index)));
        } else if (known[item.id] != index) {
          b.update(
            _db.checklistItems,
            ChecklistItemsCompanion(sortOrder: Value(index)),
            where: (t) => t.id.equals(item.id),
          );
        }
      }
    });
  }
}
