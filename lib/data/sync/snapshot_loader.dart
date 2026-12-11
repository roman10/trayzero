import 'package:drift/drift.dart';

import '../../domain/sync/hlc.dart';
import '../../domain/sync/sync_op.dart';
import '../../domain/sync/sync_segment.dart';
import '../../domain/sync/sync_snapshot.dart';
import '../db/database.dart';
import 'alias_moves.dart';
import 'op_applier.dart';
import 'row_state.dart';
import 'sync_changes.dart';
import 'synced_schema.dart';
import 'table_rows.dart';

/// A snapshot a device starts from (ADR 0020 §12).
///
/// The device takes it as the truth for everything it covers, because it can
/// no longer learn from the segments alone what the others deleted:
/// tombstones are forgotten once every live device has read them, and a
/// device that was away longer, or never saw the delete, would keep the row
/// for good. So the rows this device holds from segments the snapshot
/// covers, and the snapshot does not hold, are removed, and the device
/// reads on from the snapshot's positions. What it has changed since, and
/// not yet published (its own segments past what the snapshot covers),
/// stays.
final class SnapshotStart {
  const SnapshotStart(this.snapshot);

  final SyncSnapshot snapshot;

  /// Where reading the other devices' segments goes on: the snapshot's
  /// positions, even where this device had read further (those segments are
  /// read again, which changes nothing).
  Map<String, int> readFrom(String self) => {
    for (final MapEntry(:key, :value) in snapshot.covers.entries)
      if (key != self) key: value,
  };
}

/// Applies a [SnapshotStart] to this device's database. Runs inside the
/// caller's transaction, with capture paused.
///
/// The snapshot's ops are applied by the ordinary merge rules, field by
/// field, so whatever the device holds that is newer stays.
final class SnapshotLoader {
  SnapshotLoader(this._db, this._applier)
    : _schema = syncSchemaOf(_db),
      _aliases = AliasMoves(_db),
      _rows = TableRows(_db),
      _states = RowStates(_db);

  final AppDatabase _db;
  final OpApplier _applier;
  final SyncSchema _schema;
  final AliasMoves _aliases;
  final TableRows _rows;
  final RowStates _states;

  /// Applies [start] and returns this device's clock after reading it.
  Future<Hlc> call(
    SnapshotStart start, {
    required String self,
    required Hlc clock,
    required int nowMillis,
    required SyncChanges changes,
  }) async {
    final snapshot = start.snapshot;
    final gone = await _discardWhatItLacks(snapshot, self, changes);

    final ops = [...snapshot.ops]..sort((a, b) => a.hlc.compareTo(b.hlc));
    for (final op in ops) {
      await _applier(op, changes);
      if (op.hlc > clock) clock = Hlc.receive(clock, op.hlc, nowMillis);
    }
    // Rows the snapshot deletes: changes made here meanwhile lose to it.
    for (final op in snapshot.ops) {
      if (op.kind != SyncOpKind.delete) continue;
      if ((await _states.get(op.table, op.rowId))?.deleted ?? false) {
        gone.add((op.table, op.rowId));
      }
    }
    await _dropUnpublishedChangesTo(gone);
    await _moveOn(snapshot, self);
    return clock;
  }

  /// Removes the rows, and the states, that the snapshot does not hold and
  /// that this device did not make itself since. Returns the rows removed.
  ///
  /// A row with no state of its own is one that merging duplicates moved to
  /// another key (a link to a merged-away tag): its state is under the key it
  /// was sent with, and the snapshot holds it, or not, under that key. Either
  /// way it goes, and comes back from the snapshot if it is held.
  Future<Set<(String, String)>> _discardWhatItLacks(
    SyncSnapshot snapshot,
    String self,
    SyncChanges changes,
  ) async {
    final held = {for (final op in snapshot.ops) (op.table, op.rowId)};
    final mine = await _insertedHereSince(snapshot.covers[self] ?? 0);
    final discarded = <(String, String)>{};
    for (final table in _schema.tables.values) {
      final states = await _states.allOf(table.name);
      // A row's state stamp is the one of its insert or delete; later field
      // changes are stamped separately. Kept: what the snapshot holds, what this device inserted since (its
      // own segments are not read again), and rows whose state is newer than
      // anything the snapshot has read of the device that made them (an
      // insert on another device that the snapshot is behind on, which this
      // device read, and may have changed since).
      bool keeps(String id) {
        if (held.contains((table.name, id)) ||
            mine.contains((table.name, id))) {
          return true;
        }
        final stamp = states[id]?.hlc;
        if (stamp == null) return false;
        final read = snapshot.clocks[stamp.node] ?? Hlc.zero(stamp.node);
        return stamp.compareTo(read) > 0;
      }

      final ids = await _db
          .customSelect(
            'SELECT ${table.rowIdSql('"${table.name}"')} AS id '
            'FROM "${table.name}"',
          )
          .get();
      for (final row in ids) {
        final id = row.read<String>('id');
        if (keeps(id)) continue;
        await _rows.delete(table, id);
        changes.removedRow(table.name, id);
        discarded.add((table.name, id));
      }
      for (final id in states.keys) {
        if (keeps(id)) continue;
        await (_db.delete(
          _db.syncRows,
        )..where((r) => r.entity.equals(table.name) & r.rowId.equals(id))).go();
      }
    }
    // What was parked came from segments that will be read again.
    await _db.delete(_db.syncParked).go();
    await _db.delete(_db.syncPeers).go();
    return discarded;
  }

  /// The rows this device inserted in segments after [covered], under the
  /// key they sit under now. Read a few segments at a time.
  Future<Set<(String, String)>> _insertedHereSince(int covered) async {
    final mine = <(String, String)>{};
    await _eachSegment(_db.syncLog.seq.isBiggerThanValue(covered), (
      segment,
    ) async {
      for (final op in segment.ops) {
        if (op.kind != SyncOpKind.insert) continue;
        mine.add((op.table, op.rowId));
        final table = _schema[op.table];
        if (table != null) {
          mine.add((op.table, await _aliases.movedRowId(table, op.rowId)));
        }
      }
      return null;
    });
    return mine;
  }

  /// Calls [each] for the logged segments matching [where], a few at a time
  /// so they are not all in memory; a segment it returns is stored in place
  /// of the one read.
  Future<void> _eachSegment(
    Expression<bool> where,
    Future<SyncSegment?> Function(SyncSegment segment) each,
  ) async {
    const page = 20;
    var after = 0;
    while (true) {
      final rows =
          await (_db.select(_db.syncLog)
                ..where((l) => where & l.seq.isBiggerThanValue(after))
                ..orderBy([(l) => OrderingTerm.asc(l.seq)])
                ..limit(page))
              .get();
      if (rows.isEmpty) return;
      for (final row in rows) {
        final replaced = await each(SyncSegment.decode(row.payload));
        if (replaced != null) {
          await (_db.update(_db.syncLog)..where((l) => l.seq.equals(row.seq)))
              .write(SyncLogCompanion(payload: Value(replaced.encode())));
        }
      }
      after = rows.last.seq;
    }
  }

  /// Takes the changes to rows just removed out of this device's segments
  /// not yet published: they were logged before the snapshot told this
  /// device the rows are gone, they would lose anyway, and once the others
  /// have forgotten the delete they would only wait for rows that never
  /// come.
  Future<void> _dropUnpublishedChangesTo(Set<(String, String)> rows) async {
    if (rows.isEmpty) return;
    await _eachSegment(_db.syncLog.published.equals(false), (segment) async {
      final kept = [
        for (final op in segment.ops)
          if (!rows.contains((op.table, op.rowId))) op,
      ];
      if (kept.length == segment.ops.length) return null;
      return SyncSegment(
        device: segment.device,
        seq: segment.seq,
        dependencies: segment.dependencies,
        ops: kept,
      );
    });
  }

  /// Records that the snapshot's segments have been read.
  Future<void> _moveOn(SyncSnapshot snapshot, String self) async {
    for (final MapEntry(key: device, value: seq) in snapshot.covers.entries) {
      if (device == self) continue;
      await _db
          .into(_db.syncPeers)
          .insertOnConflictUpdate(
            SyncPeersCompanion.insert(
              deviceId: device,
              appliedSeq: seq,
              appliedHlc: snapshot.clocks[device] == null
                  ? const Value.absent()
                  : Value(snapshot.clocks[device]!.toString()),
            ),
          );
    }
  }
}
