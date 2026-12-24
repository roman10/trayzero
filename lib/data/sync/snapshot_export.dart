import '../../domain/sync/hlc.dart';
import '../../domain/sync/sync_op.dart';
import '../db/database.dart';
import 'alias_moves.dart';
import 'row_state.dart';
import 'synced_schema.dart';
import 'table_rows.dart';

/// Writes the merged state of the database as [SyncOp]s that rebuild it
/// (ADR 0020 §12). Runs inside the caller's transaction.
///
/// A row is an insert with its values, stamped with the row's own clock,
/// followed by one update for each later stamp among its fields, so the
/// reader ends with the same field clocks as this device. A deleted row is a
/// delete. A row whose state says it exists but whose row is gone is a
/// delete too: a repair removed it after a merge, and it is gone on every
/// device.
///
/// Unless merging duplicates moved it. A link to a merged-away tag now sits
/// under the surviving tag's key, but every other device still holds the
/// change under the key it was sent with, and a device starting from the
/// snapshot must get that, to move the link itself as the others did. So it
/// is written under its original key.
///
/// Rows with no state were never sent and are left out; the device that has
/// them sends them in its own segments.
final class SnapshotExport {
  SnapshotExport(this._db)
    : _schema = syncSchemaOf(_db),
      _aliases = AliasMoves(_db),
      _rows = TableRows(_db),
      _states = RowStates(_db);

  final AppDatabase _db;
  final SyncSchema _schema;
  final AliasMoves _aliases;
  final TableRows _rows;
  final RowStates _states;

  static const _idColumn = '__row_id';

  Future<List<SyncOp>> call() async {
    final ops = <SyncOp>[];
    for (final table in _schema.tables.values) {
      await _table(table, ops);
    }
    return ops;
  }

  Future<void> _table(SyncedTable table, List<SyncOp> ops) async {
    final states = await _states.allOf(table.name);
    if (states.isEmpty) return;
    final columns = table.syncedColumns;
    final rows = await _db
        .customSelect(
          'SELECT ${table.rowIdSql('"${table.name}"')} AS "$_idColumn", '
          '${columns.map((c) => '"$c"').join(', ')} FROM "${table.name}"',
        )
        .get();
    final present = <String>{};
    for (final row in rows) {
      final id = row.read<String>(_idColumn);
      final state = states[id];
      if (state == null || state.deleted) continue;
      present.add(id);
      _row(table, id, state, row.data, ops);
    }
    for (final MapEntry(key: id, value: state) in states.entries) {
      if (present.contains(id)) continue;
      final moved = state.deleted ? null : await _movedRow(table, id);
      if (moved == null) {
        ops.add(
          SyncOp(
            table: table.name,
            rowId: id,
            hlc: state.hlc,
            kind: SyncOpKind.delete,
          ),
        );
      } else {
        _row(table, id, state, moved, ops);
      }
    }
  }

  /// An insert of the row with [values], and an update for each later stamp.
  void _row(
    SyncedTable table,
    String id,
    RowState state,
    Map<String, Object?> values,
    List<SyncOp> ops,
  ) {
    final columns = table.syncedColumns;
    ops.add(
      SyncOp(
        table: table.name,
        rowId: id,
        hlc: state.hlc,
        kind: SyncOpKind.insert,
        fields: {for (final c in columns) c: values[c]},
      ),
    );
    final later = <Hlc, List<String>>{};
    for (final MapEntry(key: column, value: stamp)
        in state.fieldClocks.entries) {
      if (columns.contains(column)) (later[stamp] ??= []).add(column);
    }
    for (final MapEntry(key: stamp, value: changed) in later.entries) {
      // A date's instant and day go together (ADR 0032), as in a segment.
      for (final column in [...changed]) {
        final partner = table.datePartners[column];
        if (partner != null && !changed.contains(partner)) changed.add(partner);
      }
      ops.add(
        SyncOp(
          table: table.name,
          rowId: id,
          hlc: stamp,
          kind: SyncOpKind.update,
          fields: {for (final c in changed) c: values[c]},
        ),
      );
    }
  }

  /// The row that [id] became when merging duplicates moved its key columns
  /// to the rows they merged into, with its key as it was sent; null when
  /// nothing moved or the moved row is not there.
  Future<Map<String, Object?>?> _movedRow(SyncedTable table, String id) async {
    final movedId = await _aliases.movedRowId(table, id);
    if (movedId == id) return null;
    final values = await _rows.read(table, movedId, table.syncedColumns);
    return values == null ? null : {...values, ...table.keyOf(id)};
  }
}
