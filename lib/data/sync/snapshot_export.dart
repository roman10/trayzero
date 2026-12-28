import '../../domain/sync/hlc.dart';
import '../../domain/sync/sync_op.dart';
import '../db/database.dart';
import 'row_state.dart';
import 'synced_schema.dart';

/// Writes the merged state of the database as [SyncOp]s that rebuild it
/// (ADR 0020 §12). Runs inside the caller's transaction.
///
/// A row is an insert with its merged values, stamped with the row's own
/// clock, followed by one update for each later stamp among its fields, so
/// the reader ends with the same field clocks as this device. Merged values,
/// not those the tables show ([RowState.withheld]): a reference to a row that
/// is gone, or a link to a merged-away tag under the key it was sent with,
/// goes as it is, and the reader derives what to show as this device did. A
/// deleted row is a delete, followed by the edits stamped after it.
///
/// A live state with neither a row nor withheld values is from before merged
/// values were kept (schema v40): a repair removed the row then, and it is
/// sent as a delete.
///
/// Rows with no state were never sent and are left out; the device that has
/// them sends them in its own segments.
final class SnapshotExport {
  SnapshotExport(this._db)
    : _schema = syncSchemaOf(_db),
      _states = RowStates(_db);

  final AppDatabase _db;
  final SyncSchema _schema;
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
      _row(table, id, state, {...row.data, ...state.withheld}, ops);
    }
    for (final MapEntry(key: id, value: state) in states.entries) {
      if (present.contains(id)) continue;
      if (state.isHidden(table)) {
        _row(table, id, state, state.withheld, ops);
        continue;
      }
      ops.add(
        SyncOp(
          table: table.name,
          rowId: id,
          hlc: state.hlc,
          kind: SyncOpKind.delete,
        ),
      );
      if (state.deleted) _edits(table, id, state, state.withheld, ops);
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
        fields: {
          for (final c in columns)
            if (values.containsKey(c)) c: values[c],
        },
      ),
    );
    _edits(table, id, state, values, ops);
  }

  /// An update of the row for each stamp later than its insert or delete.
  void _edits(
    SyncedTable table,
    String id,
    RowState state,
    Map<String, Object?> values,
    List<SyncOp> ops,
  ) {
    final columns = table.syncedColumns;
    final later = <Hlc, List<String>>{};
    for (final MapEntry(key: column, value: stamp)
        in state.fieldClocks.entries) {
      if (columns.contains(column) && values.containsKey(column)) {
        (later[stamp] ??= []).add(column);
      }
    }
    for (final MapEntry(key: stamp, value: changed) in later.entries) {
      // A date's instant and day go together (ADR 0032), as in a segment.
      for (final column in [...changed]) {
        final partner = table.datePartners[column];
        if (partner != null &&
            values.containsKey(partner) &&
            !changed.contains(partner)) {
          changed.add(partner);
        }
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
}
