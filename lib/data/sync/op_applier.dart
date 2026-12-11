import 'dart:convert';

import '../../domain/sync/sync_op.dart';
import '../db/database.dart';
import 'alias_moves.dart';
import 'column_values.dart';
import 'row_state.dart';
import 'sync_changes.dart';
import 'synced_schema.dart';
import 'table_rows.dart';

/// Applies one remote [SyncOp] to this device's database (ADR 0020):
///
/// - a field takes the remote value when its stamp is not older than the
///   field's last change (last writer wins, per field);
/// - a delete wins over edits; only a later insert brings the row back;
/// - a change this app version cannot store is parked (see [SyncParked]).
///
/// Runs inside the caller's transaction, with capture paused.
final class OpApplier {
  OpApplier(this._db, {required this.beforeDelete})
    : _schema = syncSchemaOf(_db),
      _rows = TableRows(_db),
      _aliases = AliasMoves(_db),
      _states = RowStates(_db),
      _dateTimesAsText = _db.typeMapping.storeDateTimesAsText;

  final AppDatabase _db;
  final SyncSchema _schema;
  final TableRows _rows;
  final AliasMoves _aliases;
  final RowStates _states;
  final bool _dateTimesAsText;

  /// Runs before a remote delete removes a row, so references to it can be
  /// moved first (a merged-away tag's links).
  final Future<void> Function(String table, String rowId) beforeDelete;

  Future<void> call(SyncOp op, SyncChanges changes) async {
    final table = _schema[op.table];
    if (table == null) return _park(op);

    // Split off fields this version cannot store.
    final storable = <String, Object?>{};
    final unreadable = <String>[];
    for (final MapEntry(key: column, value: value) in op.fields.entries) {
      if (table.localColumns.contains(column)) continue;
      final info = table.columns[column];
      if (info != null &&
          canStore(info, value, dateTimesAsText: _dateTimesAsText)) {
        storable[column] = value;
      } else {
        unreadable.add(column);
      }
    }

    final state = await _states.get(op.table, op.rowId);
    final exists = await _rows.exists(table, op.rowId);
    switch (op.kind) {
      case SyncOpKind.delete:
        // A newer insert (the row brought back) or delete already won.
        if (state != null && !(op.hlc > state.hlc)) return;
        await _states.put(
          op.table,
          op.rowId,
          RowState(hlc: op.hlc, deleted: true),
        );
        if (exists) {
          await beforeDelete(op.table, op.rowId);
          await _rows.delete(table, op.rowId);
          changes.removedRow(op.table, op.rowId);
        }
        // Merging duplicates may have moved the row to another key (a link
        // to a merged-away tag): it is the same row.
        final moved = await _aliases.movedRowId(table, op.rowId);
        if (moved != op.rowId && await _rows.exists(table, moved)) {
          await _rows.delete(table, moved);
          changes.removedRow(op.table, moved);
        }
      case SyncOpKind.insert:
        if (state != null && state.deleted && !(op.hlc > state.hlc)) return;
        if (!exists) {
          final missingRequired = table.columns.values.any(
            (c) =>
                c.requiredDuringInsert &&
                !table.localColumns.contains(c.name) &&
                !storable.containsKey(c.name),
          );
          if (missingRequired) return _park(op);
          await _rows.insert(table, {...table.localInsertValues, ...storable});
          await _states.put(
            op.table,
            op.rowId,
            RowState(hlc: op.hlc, deleted: false),
          );
          changes.wrote(op.table, op.rowId);
        } else {
          final current = state == null || state.deleted
              ? RowState(hlc: op.hlc, deleted: false)
              : state;
          // A row held without a state (moved by a merge, or restored)
          // takes the insert's stamp, even if no field of it wins.
          if (current != state) {
            await _states.put(op.table, op.rowId, current);
          }
          await _merge(table, op, storable, current, changes);
        }
        if (unreadable.isNotEmpty) await _parkFields(op, unreadable);
      case SyncOpKind.update:
        if (state != null && state.deleted) return;
        if (!exists) {
          // Never received: wait for its insert. Removed here by a cascade
          // or repair: nothing to update.
          if (state == null) await _park(op);
          return;
        }
        await _merge(
          table,
          op,
          storable,
          state ?? RowState(hlc: op.hlc, deleted: false),
          changes,
        );
        if (unreadable.isNotEmpty) await _parkFields(op, unreadable);
    }
  }

  Future<void> _merge(
    SyncedTable table,
    SyncOp op,
    Map<String, Object?> storable,
    RowState state,
    SyncChanges changes,
  ) async {
    final winning = {
      for (final MapEntry(:key, :value) in storable.entries)
        if (!table.keyColumns.contains(key) && state.accepts(key, op.hlc))
          key: value,
    };
    if (winning.isEmpty) return;
    await _rows.update(table, op.rowId, winning);
    await _states.put(
      op.table,
      op.rowId,
      state.withFields(winning.keys, op.hlc),
    );
    changes.wrote(op.table, op.rowId);
  }

  Future<void> _parkFields(SyncOp op, List<String> columns) async {
    final parked = op.only(columns);
    if (parked != null) await _park(parked);
  }

  Future<void> _park(SyncOp op) => _db
      .into(_db.syncParked)
      .insert(SyncParkedCompanion.insert(payload: jsonEncode(op.toJson())));
}
