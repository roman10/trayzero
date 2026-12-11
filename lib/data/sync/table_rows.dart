import 'package:drift/drift.dart';

import '../db/database.dart';
import 'synced_schema.dart';

/// Reads and writes synced rows by SQL name, with SQLite storage values, as
/// sync changes carry them. Writes go around the repositories on purpose:
/// sync copies stored rows; it does not make edits.
final class TableRows {
  TableRows(this._db);
  final AppDatabase _db;

  /// The row's [columns], or null when it does not exist.
  Future<Map<String, Object?>?> read(
    SyncedTable table,
    String rowId,
    List<String> columns,
  ) async {
    final row = await _db
        .customSelect(
          'SELECT ${columns.map(_quote).join(', ')} FROM ${_quote(table.name)} '
          'WHERE ${table.whereKeySql}',
          variables: _keyVariables(table, rowId),
        )
        .getSingleOrNull();
    return row?.data;
  }

  Future<bool> exists(SyncedTable table, String rowId) async =>
      await _db
          .customSelect(
            'SELECT 1 FROM ${_quote(table.name)} WHERE ${table.whereKeySql}',
            variables: _keyVariables(table, rowId),
          )
          .getSingleOrNull() !=
      null;

  Future<void> insert(SyncedTable table, Map<String, Object?> values) {
    final columns = values.keys.toList();
    return _db.customStatement(
      'INSERT INTO ${_quote(table.name)} (${columns.map(_quote).join(', ')}) '
      'VALUES (${List.filled(columns.length, '?').join(', ')})',
      [for (final c in columns) values[c]],
    );
  }

  Future<void> update(
    SyncedTable table,
    String rowId,
    Map<String, Object?> values,
  ) {
    final columns = values.keys.toList();
    return _db.customStatement(
      'UPDATE ${_quote(table.name)} '
      'SET ${columns.map((c) => '${_quote(c)} = ?').join(', ')} '
      'WHERE ${table.whereKeySql}',
      [for (final c in columns) values[c], ...table.keyOf(rowId).values],
    );
  }

  Future<void> delete(SyncedTable table, String rowId) => _db.customStatement(
    'DELETE FROM ${_quote(table.name)} WHERE ${table.whereKeySql}',
    table.keyOf(rowId).values.toList(),
  );

  List<Variable<Object>> _keyVariables(SyncedTable table, String rowId) => [
    for (final v in table.keyOf(rowId).values) Variable<String>(v),
  ];
}

String _quote(String name) => '"$name"';
