import 'package:drift/drift.dart';

import '../../domain/sync/hlc.dart';
import '../../domain/sync/sync_op.dart';
import '../db/database.dart';
import 'alias_moves.dart';
import 'row_state.dart';
import 'synced_schema.dart';
import 'table_rows.dart';

/// Turns the changes the capture triggers recorded into stamped [SyncOp]s
/// and records their stamps as this device's merge state.
///
/// Several changes to one row since the last drain become one op with the
/// row's current values: an insert followed by edits is one insert, and a
/// row inserted again after a delete (Undo) is an insert that brings it back.
/// Takes at most [batch] recorded changes at a time, so a device with a lot
/// to send (sync just turned on over a large database) logs it as several
/// bounded segments instead of holding it all at once. A row whose changes
/// span two batches is sent twice, which is harmless: the second op repeats
/// what the first sent. Runs inside the caller's transaction.
final class OutboxDrain {
  OutboxDrain(this._db, {required this.batch})
    : _schema = syncSchemaOf(_db),
      _aliases = AliasMoves(_db),
      _rows = TableRows(_db),
      _states = RowStates(_db);

  final AppDatabase _db;
  final int batch;
  final SyncSchema _schema;
  final AliasMoves _aliases;
  final TableRows _rows;
  final RowStates _states;

  /// The ops for the next batch of recorded changes, in stamp order, this
  /// device's clock after them, and how many recorded changes the batch
  /// consumed (0 when there were none). The ops can be fewer: changes that
  /// cancel out, and rows gone that no device heard of, send nothing.
  Future<({List<SyncOp> ops, Hlc clock, int consumed})> call(
    Hlc clock,
    int nowMillis,
  ) async {
    final entries =
        await (_db.select(_db.syncOutbox)
              ..orderBy([(o) => OrderingTerm.asc(o.seq)])
              ..limit(batch))
            .get();
    if (entries.isEmpty) {
      return (ops: const <SyncOp>[], clock: clock, consumed: 0);
    }

    final pending = <(String, String), _Pending>{};
    for (final e in entries) {
      final key = (e.entity, e.rowId);
      final kind = SyncOpKind.values.byName(e.kind);
      final columns = e.changedColumns?.split(',') ?? const <String>[];
      pending[key] = (pending[key] ?? const _Pending.none()).then(
        kind,
        columns,
      );
    }

    var stamp = clock;
    final ops = <SyncOp>[];
    for (final MapEntry(key: (tableName, rowId), value: change)
        in pending.entries) {
      final table = _schema[tableName];
      if (table == null) continue;
      final state = await _states.get(tableName, rowId);
      final values = change.kind == SyncOpKind.delete
          ? null
          : await _rows.read(table, rowId, table.syncedColumns);
      if (values == null) {
        // Gone: tell other devices, unless they never heard of it. A link
        // that merging duplicates moved was sent under its original key.
        final sent = await _sentStates(table, rowId, state);
        for (final MapEntry(key: id, value: sentState) in sent.entries) {
          if (sentState.deleted) continue;
          stamp = Hlc.send(stamp, nowMillis);
          ops.add(_delete(tableName, id, stamp));
          await _states.put(tableName, id, RowState(hlc: stamp, deleted: true));
        }
        continue;
      }
      stamp = Hlc.send(stamp, nowMillis);
      // A row this device never sent goes whole, whatever changed.
      final whole =
          change.kind == SyncOpKind.insert || state == null || state.deleted;
      if (whole) {
        ops.add(
          SyncOp(
            table: tableName,
            rowId: rowId,
            hlc: stamp,
            kind: SyncOpKind.insert,
            fields: values,
          ),
        );
        await _states.put(
          tableName,
          rowId,
          RowState(hlc: stamp, deleted: false),
        );
        continue;
      }
      final changed = [
        for (final c in change.columns)
          if (values.containsKey(c)) c,
      ];
      if (changed.isEmpty) continue;
      ops.add(
        SyncOp(
          table: tableName,
          rowId: rowId,
          hlc: stamp,
          kind: SyncOpKind.update,
          fields: {for (final c in changed) c: values[c]},
        ),
      );
      await _states.put(tableName, rowId, state.withFields(changed, stamp));
    }
    await (_db.delete(
      _db.syncOutbox,
    )..where((o) => o.seq.isSmallerOrEqualValue(entries.last.seq))).go();
    return (ops: ops, clock: stamp, consumed: entries.length);
  }

  /// The merge states of what a gone row [rowId] was sent as: itself, or,
  /// for a link that merging duplicates moved, the keys it was sent under.
  Future<Map<String, RowState>> _sentStates(
    SyncedTable table,
    String rowId,
    RowState? state,
  ) async {
    if (state != null) return {rowId: state};
    final sent = <String, RowState>{};
    for (final id in await _aliases.movedFrom(table, rowId)) {
      final moved = await _states.get(table.name, id);
      if (moved != null) sent[id] = moved;
    }
    return sent;
  }

  static SyncOp _delete(String table, String rowId, Hlc stamp) =>
      SyncOp(table: table, rowId: rowId, hlc: stamp, kind: SyncOpKind.delete);
}

/// What one row's recorded changes add up to.
final class _Pending {
  const _Pending(this.kind, this.columns);
  const _Pending.none() : kind = null, columns = const {};

  final SyncOpKind? kind;
  final Set<String> columns;

  _Pending then(SyncOpKind next, List<String> changed) =>
      switch ((kind, next)) {
        (SyncOpKind.insert, SyncOpKind.update) => this,
        (SyncOpKind.update, SyncOpKind.update) => _Pending(next, {
          ...columns,
          ...changed,
        }),
        (_, SyncOpKind.update) => _Pending(next, changed.toSet()),
        (_, _) => _Pending(next, const {}),
      };
}
