import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/sync/hlc.dart';
import '../db/database.dart';
import 'synced_schema.dart';

/// Merge state of one synced row (`sync_rows`): the stamp of its last insert
/// or delete, and the stamps of fields changed since.
final class RowState {
  const RowState({
    required this.hlc,
    required this.deleted,
    this.fieldClocks = const {},
    this.withheld = const {},
  });

  final Hlc hlc;
  final bool deleted;
  final Map<String, Hlc> fieldClocks;

  /// Merged values the row's table does not show, by column (ADR 0020 §3).
  /// The merge always decides on these, and `Reconciler` derives what the
  /// table shows from them, so nothing a repair hides is lost:
  ///
  /// - a live row shown with other values: the columns that differ;
  /// - a live row not shown ([isHidden]): all of it, key included;
  /// - a deleted row: the edits stamped after its delete, for an insert
  ///   that may still bring it back.
  final Map<String, Object?> withheld;

  /// Whether this live row is not in its table, because the row it belongs
  /// to is gone or because it is shown under a merged key.
  bool isHidden(SyncedTable table) =>
      !deleted && withheld.containsKey(table.keyColumns.first);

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
    fieldClocks: _clocksAfter(stamp),
    withheld: withheld,
  );

  /// The state after a delete stamped [stamp], of a row whose merged values
  /// are [merged]. Edits made later are kept: the delete wins over them,
  /// but an insert between the two would not.
  RowState deletedAt(Hlc stamp, Map<String, Object?> merged) {
    final later = _clocksAfter(stamp)
      ..removeWhere((column, _) => !merged.containsKey(column));
    return RowState(
      hlc: stamp,
      deleted: true,
      fieldClocks: later,
      withheld: {for (final c in later.keys) c: merged[c]},
    );
  }

  /// For a deleted row, the state after an insert stamped [stamp] brings it
  /// back; [withheld] then holds the edits made after that insert.
  RowState broughtBack(Hlc stamp) {
    final later = _clocksAfter(stamp);
    return RowState(
      hlc: stamp,
      deleted: false,
      fieldClocks: later,
      withheld: {for (final c in later.keys) c: withheld[c]},
    );
  }

  Map<String, Hlc> _clocksAfter(Hlc stamp) => {
    for (final MapEntry(:key, :value) in fieldClocks.entries)
      if (value > stamp) key: value,
  };

  RowState withholding(Map<String, Object?> values) => RowState(
    hlc: hlc,
    deleted: deleted,
    fieldClocks: fieldClocks,
    withheld: values,
  );

  /// The state once the table shows the merged value of [columns].
  RowState showing(Iterable<String> columns) => withheld.isEmpty
      ? this
      : withholding({...withheld}..removeWhere((c, _) => columns.contains(c)));

  RowState withFields(Iterable<String> columns, Hlc stamp) {
    if (!(stamp > hlc)) return this;
    return RowState(
      hlc: hlc,
      deleted: deleted,
      fieldClocks: {...fieldClocks, for (final c in columns) c: stamp},
      withheld: withheld,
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
    return row == null ? null : read(row);
  }

  /// The state of every row of [table] that has one, by row id.
  Future<Map<String, RowState>> allOf(String table) async => {
    for (final row in await (_db.select(
      _db.syncRows,
    )..where((r) => r.entity.equals(table))).get())
      row.rowId: read(row),
  };

  /// The live rows of [table] with something withheld, by row id.
  Future<Map<String, RowState>> withheldOf(String table) async => {
    for (final row
        in await (_db.select(_db.syncRows)..where(
              (r) =>
                  r.entity.equals(table) &
                  r.deleted.equals(false) &
                  r.withheld.isNotNull(),
            ))
            .get())
      row.rowId: read(row),
  };

  /// The state stored in [row].
  static RowState read(SyncRowRow row) {
    final clocks = jsonDecode(row.fieldClocks) as Map<String, Object?>;
    return RowState(
      hlc: Hlc.parse(row.hlc),
      deleted: row.deleted,
      fieldClocks: {
        for (final MapEntry(:key, :value) in clocks.entries)
          key: Hlc.parse(value! as String),
      },
      withheld: row.withheld == null
          ? const {}
          : jsonDecode(row.withheld!) as Map<String, Object?>,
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
          withheld: Value(
            state.withheld.isEmpty ? null : jsonEncode(state.withheld),
          ),
        ),
      );
}
