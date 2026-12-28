import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/sync/sync_op.dart';
import '../db/database.dart';
import 'synced_schema.dart';

/// Where merging duplicates moved a row's key (ADR 0020 §3). A link to a
/// merged-away tag is shown as one to the surviving tag, so it sits under a
/// key other than the one it was sent with, while the row's sync state, and
/// every other device's copy of the change, keep the original.
final class AliasMoves {
  AliasMoves(this._db);
  final AppDatabase _db;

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

/// SQL for the rows of [table] no live state of their own accounts for: a
/// link is there for one sent under another key.
String withoutLiveState(SyncedTable table) =>
    'NOT EXISTS (SELECT 1 FROM sync_rows s '
    "WHERE s.table_name = '${table.name}' AND s.deleted = 0 "
    'AND s.row_id = ${table.rowIdSql('"${table.name}"')})';

/// v39 -> v40: links that merging duplicates moved before merged values were
/// kept (`RowState.withheld`) get theirs, under the key they were sent with.
/// Does nothing while sync is off, when there are no states.
Future<void> withholdMovedLinks(AppDatabase db) async {
  final states = await db
      .customSelect('SELECT EXISTS (SELECT 1 FROM sync_rows) AS has')
      .getSingle();
  if (!states.read<bool>('has')) return;
  final aliases = AliasMoves(db);
  for (final table in syncSchemaOf(db).tables.values) {
    if (!table.hasCompositeKey || table.references.isEmpty) continue;
    final rows = await db
        .customSelect(
          'SELECT ${table.rowIdSql('"${table.name}"')} AS "__row_id", '
          '${table.syncedColumns.map((c) => '"$c"').join(', ')} '
          'FROM "${table.name}" WHERE ${withoutLiveState(table)}',
        )
        .get();
    for (final row in rows) {
      final id = row.read<String>('__row_id');
      for (final from in await aliases.movedFrom(table, id)) {
        final merged = {
          for (final c in table.syncedColumns) c: row.data[c],
          ...table.keyOf(from),
        };
        await db.customStatement(
          'UPDATE sync_rows SET withheld = ? '
          'WHERE table_name = ? AND row_id = ? AND deleted = 0',
          [jsonEncode(merged), table.name, from],
        );
      }
    }
  }
}
