import 'package:drift/drift.dart';

import '../../domain/sync/sync_op.dart';
import '../db/database.dart';
import 'synced_schema.dart';

/// Where merging duplicates moved a row's key (ADR 0020 §3). A link to a
/// merged-away tag is re-pointed at the surviving tag, so it sits under a key
/// other than the one it was sent with, while the row's sync state, and every
/// other device's copy of the change, keep the original.
final class AliasMoves {
  AliasMoves(this._db);
  final AppDatabase _db;

  /// The row id [rowId] of [table] has now: the same, unless a key column
  /// refers to a row merged into another.
  Future<String> movedRowId(SyncedTable table, String rowId) async {
    if (!table.hasCompositeKey) return rowId;
    final key = table.keyOf(rowId);
    final moved = {...key};
    for (final reference in table.references) {
      final value = key[reference.column];
      if (value != null) {
        moved[reference.column] = await survivor(reference.parent, value);
      }
    }
    return table.keyColumns.map((c) => moved[c]!).join(SyncOp.rowIdSeparator);
  }

  /// The row [id] of [table] was merged into, if it was.
  Future<String> survivor(String table, String id) async {
    var current = id;
    for (var hop = 0; hop < 16; hop++) {
      final next = await _db
          .customSelect(
            'SELECT to_id FROM id_aliases WHERE table_name = ? AND from_id = ?',
            variables: [Variable<String>(table), Variable<String>(current)],
          )
          .getSingleOrNull();
      if (next == null) return current;
      current = next.read<String>('to_id');
    }
    return current;
  }

  /// The row ids that moved to [rowId] of [table] when duplicates merged,
  /// other than [rowId] itself: the keys it may have been sent under.
  Future<List<String>> movedFrom(SyncedTable table, String rowId) async {
    if (!table.hasCompositeKey) return const [];
    final key = table.keyOf(rowId);
    // For each key column, the values that lead to the current one.
    final options = <String, List<String>>{};
    for (final column in table.keyColumns) {
      final values = [key[column]!];
      final parent = table.references
          .where((r) => r.column == column)
          .map((r) => r.parent)
          .firstOrNull;
      if (parent != null) {
        final aliases = await _db
            .customSelect(
              'SELECT from_id FROM id_aliases WHERE table_name = ?',
              variables: [Variable<String>(parent)],
            )
            .get();
        for (final a in aliases) {
          final from = a.read<String>('from_id');
          if (await survivor(parent, from) == key[column]) values.add(from);
        }
      }
      options[column] = values;
    }
    var ids = <List<String>>[[]];
    for (final column in table.keyColumns) {
      ids = [
        for (final prefix in ids)
          for (final value in options[column]!) [...prefix, value],
      ];
    }
    return [
      for (final parts in ids)
        if (parts.join(SyncOp.rowIdSeparator) != rowId)
          parts.join(SyncOp.rowIdSeparator),
    ];
  }
}
