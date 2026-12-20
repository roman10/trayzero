import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/sync/hlc.dart';
import '../db/database.dart';

/// Merge state of one synced row (`sync_rows`): the stamp of its last insert
/// or delete, and the stamps of fields changed since.
final class RowState {
  const RowState({
    required this.hlc,
    required this.deleted,
    this.fieldClocks = const {},
  });

  final Hlc hlc;
  final bool deleted;
  final Map<String, Hlc> fieldClocks;

  /// When [column] last changed.
  Hlc clockOf(String column) => fieldClocks[column] ?? hlc;

  /// Whether a change to [column] stamped [stamp] wins. Equal stamps come
  /// from the same change, so re-applying it is harmless.
  bool accepts(String column, Hlc stamp) => !(clockOf(column) > stamp);

  /// The state after an insert stamped [stamp], later than [hlc], that
  /// carries every column: the row was made again (Undo, links saved
  /// again). Its stamp becomes the row's, and only fields changed after it
  /// keep clocks of their own; every other field took the insert's value.
  RowState insertedAgain(Hlc stamp) => RowState(
    hlc: stamp,
    deleted: false,
    fieldClocks: {
      for (final MapEntry(:key, :value) in fieldClocks.entries)
        if (value > stamp) key: value,
    },
  );

  RowState withFields(Iterable<String> columns, Hlc stamp) {
    if (!(stamp > hlc)) return this;
    return RowState(
      hlc: hlc,
      deleted: deleted,
      fieldClocks: {...fieldClocks, for (final c in columns) c: stamp},
    );
  }
}

/// Reads and writes `sync_rows`.
final class RowStates {
  RowStates(this._db);
  final AppDatabase _db;

  Future<RowState?> get(String table, String rowId) async {
    final row =
        await (_db.select(_db.syncRows)
              ..where((r) => r.entity.equals(table) & r.rowId.equals(rowId)))
            .getSingleOrNull();
    return row == null ? null : _read(row);
  }

  /// The state of every row of [table] that has one, by row id.
  Future<Map<String, RowState>> allOf(String table) async => {
    for (final row in await (_db.select(
      _db.syncRows,
    )..where((r) => r.entity.equals(table))).get())
      row.rowId: _read(row),
  };

  static RowState _read(SyncRowRow row) {
    final clocks = jsonDecode(row.fieldClocks) as Map<String, Object?>;
    return RowState(
      hlc: Hlc.parse(row.hlc),
      deleted: row.deleted,
      fieldClocks: {
        for (final MapEntry(:key, :value) in clocks.entries)
          key: Hlc.parse(value! as String),
      },
    );
  }

  Future<void> put(String table, String rowId, RowState state) => _db
      .into(_db.syncRows)
      .insertOnConflictUpdate(
        SyncRowsCompanion.insert(
          entity: table,
          rowId: rowId,
          hlc: state.hlc.toString(),
          deleted: state.deleted,
          fieldClocks: Value(
            jsonEncode({
              for (final MapEntry(:key, :value) in state.fieldClocks.entries)
                key: value.toString(),
            }),
          ),
        ),
      );
}
