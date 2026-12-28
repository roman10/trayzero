import 'dart:math';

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
/// A change is stamped with the time it was made, which the trigger
/// recorded, not the time of the drain: an edit made offline on Monday and
/// sent on Wednesday loses to one made elsewhere on Tuesday. Stamps still
/// never go back: each is later than everything this device issued or read
/// before ([Hlc.send]), which every recorded change came after, since a
/// sync logs local changes before it applies remote ones.
///
/// Several changes to one row since the last drain become as few ops as
/// their times allow, with the row's current values: an insert followed by
/// edits is an insert stamped when the row was made plus an update of the
/// columns edited later, stamped when each was last edited; a row inserted
/// again after a delete (Undo) is an insert that brings it back. Takes at
/// most [batch] recorded changes at a time, so a device with a lot to send
/// (sync just turned on over a large database) logs it as several bounded
/// segments instead of holding it all at once. A row whose changes span two
/// batches is sent twice, which is harmless: the second op repeats what the
/// first sent. Runs inside the caller's transaction.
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
      // Never later than now: a clock set back since must not stamp a
      // change ahead of this device's time. A change recorded before the
      // time was (an older schema) counts as made now.
      final at = min(e.changedAt ?? nowMillis, nowMillis);
      pending[key] = (pending[key] ?? const _Pending.none()).then(
        kind,
        columns,
        at,
      );
    }

    final planned = <_Planned>[];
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
          planned.add(_Planned(tableName, id, SyncOpKind.delete, change.last));
        }
        continue;
      }
      // A row this device never sent goes whole, whatever changed.
      final whole =
          change.kind == SyncOpKind.insert || state == null || state.deleted;
      final inserted = change.kind == SyncOpKind.insert
          ? change.at
          : change.last;
      if (whole) {
        planned.add(
          _Planned(tableName, rowId, SyncOpKind.insert, inserted, values),
        );
      }
      // Columns edited after the insert, or since the row was last sent,
      // grouped by when they were last edited.
      final byTime = <int, List<String>>{};
      for (final MapEntry(key: column, value: at) in change.columns.entries) {
        if (!values.containsKey(column)) continue;
        if (whole && at <= inserted) continue;
        (byTime[at] ??= []).add(column);
      }
      // Whoever changed the governing column saw the others as shown here.
      final withheld = state?.withheld ?? const <String, Object?>{};
      if (!whole && withheld.isNotEmpty) {
        for (final columns in byTime.values) {
          for (final column in [...columns]) {
            for (final governed in table.governs[column] ?? const <String>[]) {
              if (withheld.containsKey(governed) &&
                  !change.columns.containsKey(governed)) {
                columns.add(governed);
              }
            }
          }
        }
      }
      // A date's instant and day go together (ADR 0032), so a reader knows
      // an instant sent alone came from an older version.
      for (final columns in byTime.values) {
        for (final column in [...columns]) {
          final partner = table.datePartners[column];
          if (partner != null &&
              values.containsKey(partner) &&
              !columns.contains(partner)) {
            columns.add(partner);
          }
        }
      }
      for (final MapEntry(key: at, value: columns) in byTime.entries) {
        planned.add(
          _Planned(tableName, rowId, SyncOpKind.update, at, {
            for (final c in columns) c: values[c],
          }),
        );
      }
    }

    // In time order; a row's insert keeps its place before its updates,
    // which are never earlier.
    final order = List.generate(planned.length, (i) => i)
      ..sort((a, b) {
        final byTime = planned[a].at.compareTo(planned[b].at);
        return byTime != 0 ? byTime : a.compareTo(b);
      });
    var stamp = clock;
    final ops = <SyncOp>[];
    for (final i in order) {
      final p = planned[i];
      stamp = Hlc.send(stamp, p.at);
      ops.add(
        SyncOp(
          table: p.table,
          rowId: p.rowId,
          hlc: stamp,
          kind: p.kind,
          fields: p.fields,
        ),
      );
      await _states.put(p.table, p.rowId, switch (p.kind) {
        SyncOpKind.delete => RowState(hlc: stamp, deleted: true),
        SyncOpKind.insert => RowState(hlc: stamp, deleted: false),
        SyncOpKind.update => (await _states.get(
          p.table,
          p.rowId,
        ))!.withFields(p.fields.keys, stamp).showing(p.fields.keys),
      });
    }
    await (_db.delete(
      _db.syncOutbox,
    )..where((o) => o.seq.isSmallerOrEqualValue(entries.last.seq))).go();
    return (ops: ops, clock: stamp, consumed: entries.length);
  }

  /// The merge states of what a gone row [rowId] was sent as: itself, and,
  /// for a link shown for ones that merging duplicates moved, the keys those
  /// were sent under.
  Future<Map<String, RowState>> _sentStates(
    SyncedTable table,
    String rowId,
    RowState? state,
  ) async {
    final sent = <String, RowState>{rowId: ?state};
    for (final id in await _aliases.movedFrom(table, rowId)) {
      final moved = await _states.get(table.name, id);
      if (moved != null) sent[id] = moved;
    }
    return sent;
  }
}

/// One op to stamp: what it does, to which row, and when it was made.
final class _Planned {
  const _Planned(
    this.table,
    this.rowId,
    this.kind,
    this.at, [
    this.fields = const {},
  ]);

  final String table;
  final String rowId;
  final SyncOpKind kind;
  final int at;
  final Map<String, Object?> fields;
}

/// What one row's recorded changes add up to, and when they were made.
final class _Pending {
  const _Pending(this.kind, this.at, this.columns);
  const _Pending.none() : kind = null, at = 0, columns = const {};

  final SyncOpKind? kind;

  /// When the row's insert or delete was made, or its last update.
  final int at;

  /// The columns updated (after the insert, for an insert), and when each
  /// was last updated.
  final Map<String, int> columns;

  /// When the last of these changes was made.
  int get last => columns.values.fold(at, max);

  _Pending then(SyncOpKind next, List<String> changed, int at) =>
      switch ((kind, next)) {
        (SyncOpKind.insert, SyncOpKind.update) => _Pending(kind, this.at, {
          ...columns,
          for (final c in changed) c: at,
        }),
        (SyncOpKind.update, SyncOpKind.update) => _Pending(next, at, {
          ...columns,
          for (final c in changed) c: at,
        }),
        (_, SyncOpKind.update) => _Pending(next, at, {
          for (final c in changed) c: at,
        }),
        (_, _) => _Pending(next, at, const {}),
      };
}
