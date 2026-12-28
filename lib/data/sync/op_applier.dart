import 'dart:convert';

import '../../domain/sync/sync_op.dart';
import '../date_columns.dart' show fromOlderVersion;
import '../db/database.dart';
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
/// - a row or value the tables do not show ([RowState.withheld]) merges like
///   any other, and `Reconciler.derive` then decides what they show;
/// - a change this app version cannot store is parked (see [SyncParked]).
///
/// Runs inside the caller's transaction, with capture paused.
final class OpApplier {
  OpApplier(this._db, {required this.remove})
    : _schema = syncSchemaOf(_db),
      _rows = TableRows(_db),
      _states = RowStates(_db),
      _dateTimesAsText = _db.typeMapping.storeDateTimesAsText;

  final AppDatabase _db;
  final SyncSchema _schema;
  final TableRows _rows;
  final RowStates _states;
  final bool _dateTimesAsText;

  /// Removes a row a remote delete names, keeping what the merge holds of
  /// the rows that refer to it (`Reconciler.remove`).
  final Future<void> Function(SyncedTable table, String rowId) remove;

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
    // A date's instant without its day comes from a version before the day
    // column (ADR 0032): its day is read from the instant, as that version
    // reads it, until this device saves the row again.
    for (final MapEntry(key: instant, value: day) in table.datePairs.entries) {
      if (storable.containsKey(instant) && !op.fields.containsKey(day)) {
        storable[day] = storable[instant] == null ? null : fromOlderVersion;
      }
    }

    final state = await _states.get(op.table, op.rowId);
    final exists = await _rows.exists(table, op.rowId);
    // Held though its table does not show it (see [RowState.withheld]).
    final held = exists || (state?.isHidden(table) ?? false);
    switch (op.kind) {
      case SyncOpKind.delete:
        // A newer insert (the row brought back) or delete already won.
        if (state != null && !(op.hlc > state.hlc)) return;
        await _states.put(
          op.table,
          op.rowId,
          state == null
              ? RowState(hlc: op.hlc, deleted: true)
              : state.deletedAt(op.hlc, {
                  if (exists)
                    ...?await _rows.read(table, op.rowId, table.syncedColumns),
                  ...state.withheld,
                }),
        );
        // A link with no live state of its own is there for one sent under
        // another key, which this does not delete (`Reconciler.derive`).
        final forAnother =
            table.hasCompositeKey && (state == null || state.deleted);
        if (exists && !forAnother) {
          await remove(table, op.rowId);
          changes.removedRow(op.table, op.rowId);
        }
      case SyncOpKind.insert:
        if (state != null && state.deleted && !(op.hlc > state.hlc)) return;
        if (!held) {
          final missingRequired = table.columns.values.any(
            (c) =>
                c.requiredDuringInsert &&
                !table.localColumns.contains(c.name) &&
                !storable.containsKey(c.name),
          );
          if (missingRequired) return _park(op);
          // Edits made after this insert may have come before it, while the
          // row was deleted here.
          final inserted = state != null && state.deleted
              ? state.broughtBack(op.hlc)
              : RowState(hlc: op.hlc, deleted: false);
          await _rows.insert(table, {
            ...table.localInsertValues,
            ...storable,
            ...inserted.withheld,
          });
          await _states.put(op.table, op.rowId, inserted.withholding(const {}));
          changes.wrote(op.table, op.rowId);
        } else {
          // A row held without a live state (a link shown for one sent
          // under another key) takes the insert's stamp, even if no field
          // of it wins. So does one held with an older stamp: it was made
          // again elsewhere (Undo, links saved again), and a delete older
          // than that must not remove it here while devices that saw the
          // delete first bring it back. Only an insert that carries every
          // column, as this version and every later one send it, so no
          // field's clock moves past a value it did not bring.
          final current = state == null || state.deleted
              ? RowState(hlc: op.hlc, deleted: false)
              : op.hlc > state.hlc &&
                    table.syncedColumns.every(op.fields.containsKey)
              ? state.insertedAgain(op.hlc)
              : state;
          if (current != state) {
            await _states.put(op.table, op.rowId, current);
          }
          await _merge(table, op, storable, current, changes);
        }
        if (unreadable.isNotEmpty) await _parkFields(op, unreadable);
      case SyncOpKind.update:
        if (state != null && state.deleted) {
          // Lost to the delete, unless an insert stamped between the two is
          // still to come.
          if (!(op.hlc > state.hlc)) return;
          final later = _winning(table, op, storable, state);
          if (later.isEmpty) return;
          await _states.put(
            op.table,
            op.rowId,
            state.withFields(later.keys, op.hlc).withholding({
              ...state.withheld,
              ...later,
            }),
          );
          return;
        }
        if (!held) {
          // Never received: wait for its insert. Held no more since before
          // merged values were kept (schema v40): nothing to update.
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

  static Map<String, Object?> _winning(
    SyncedTable table,
    SyncOp op,
    Map<String, Object?> storable,
    RowState state,
  ) => {
    for (final MapEntry(:key, :value) in storable.entries)
      if (!table.keyColumns.contains(key) && state.accepts(key, op.hlc))
        key: value,
  };

  Future<void> _merge(
    SyncedTable table,
    SyncOp op,
    Map<String, Object?> storable,
    RowState state,
    SyncChanges changes,
  ) async {
    final winning = _winning(table, op, storable, state);
    if (winning.isEmpty) return;
    final merged = state.withFields(winning.keys, op.hlc);
    if (state.isHidden(table)) {
      await _states.put(
        op.table,
        op.rowId,
        merged.withholding({...state.withheld, ...winning}),
      );
      return;
    }
    await _rows.update(table, op.rowId, winning);
    await _states.put(op.table, op.rowId, merged.showing(winning.keys));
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
