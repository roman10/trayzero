import 'dart:math';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../../core/sync_location.dart';
import '../../domain/sync/hlc.dart';
import '../../domain/sync/sync_op.dart';
import '../../domain/sync/sync_problem.dart';
import '../../domain/sync/sync_segment.dart';
import '../../domain/sync/sync_snapshot.dart';
import '../db/database.dart';
import '../mappers.dart';
import 'away_journal.dart';
import 'capture_triggers.dart';
import 'join_tally.dart';
import 'local_data_eraser.dart';
import 'op_applier.dart';
import 'outbox_drain.dart';
import 'reconcile.dart';
import 'row_state.dart';
import 'snapshot_export.dart';
import 'snapshot_loader.dart';
import 'sync_changes.dart';
import 'synced_schema.dart';
import 'table_rows.dart';

export 'join_tally.dart' show JoinCounts, JoinTally;
export 'snapshot_loader.dart' show SnapshotStart;

export 'sync_changes.dart';

/// A deleted row's state this device may forget.
typedef SettledDelete = ({String entity, String rowId, Hlc stamp});

/// The sync engine's hold on the database (ADR 0020): turning sync on,
/// logging local changes as segments, and applying other devices' segments.
/// Knows nothing of where segments are stored or how they travel.
final class SyncStore {
  SyncStore(this._db, {this.drainBatch = defaultDrainBatch});
  final AppDatabase _db;

  /// How many recorded changes go into one segment at most.
  final int drainBatch;

  /// A segment of this many changes is about a megabyte once sealed.
  static const defaultDrainBatch = 1000;

  Future<SyncStateRow?> state() => (_db.select(
    _db.syncState,
  )..where((s) => s.id.equals(1))).getSingleOrNull();

  /// Turns sync on as [deviceId] in [spaceId], and records every existing
  /// row so the first segment carries what this device already holds.
  /// Throws [StateError] when sync is already on, and [LocalDataChanged]
  /// when [expectedFingerprint] is given and no longer matches (see
  /// [contentFingerprint]): what was backed up must be what is recorded.
  ///
  /// Joining again the space this device left, the changes it made since
  /// leaving ([awayJournal]) go after the rows it holds, at the time they
  /// were made, so they win where they are newer than the space's copy
  /// (ADR 0020 §9). Any other space, or a new one, gives them up.
  Future<void> enable({
    required String deviceId,
    required String spaceId,
    required String deviceName,
    required SyncLocation location,
    String? expectedFingerprint,
  }) => _db.transaction(() async {
    if (expectedFingerprint != null &&
        await contentFingerprint() != expectedFingerprint) {
      throw const LocalDataChanged();
    }
    final away = await awayJournal();
    final journal = away?.spaceId == spaceId
        ? await (_db.select(
            _db.syncOutbox,
          )..orderBy([(o) => OrderingTerm.asc(o.seq)])).get()
        : const <SyncOutboxRow>[];
    await discardAwayJournal(_db);
    await _insertState(deviceId, spaceId, deviceName, location);
    await enqueueAllRows(_db);
    await _keepJournal(journal, deviceId);
  });

  /// The space this device left and when, while it keeps the changes made
  /// since (see `away_journal.dart`); null otherwise.
  Future<SyncAwayRow?> awayJournal() async {
    if (await state() != null) return null;
    return _db.select(_db.syncAway).getSingleOrNull();
  }

  /// Puts the changes made away ([journal]) back after the rows held, so
  /// each folds into its row's held insert as an edit made later (§2):
  /// an insert held from before sync, then the columns edited, at their
  /// times. A row deleted away was never sent by this device under its new
  /// id, so the drain would not tell the space; it is marked as sent, and
  /// the delete goes out at its time.
  Future<void> _keepJournal(
    List<SyncOutboxRow> journal,
    String deviceId,
  ) async {
    if (journal.isEmpty) return;
    final schema = syncSchemaOf(_db);
    final rows = TableRows(_db);
    final states = RowStates(_db);
    for (final e in journal) {
      await _db
          .into(_db.syncOutbox)
          .insert(
            SyncOutboxCompanion.insert(
              entity: e.entity,
              rowId: e.rowId,
              kind: e.kind,
              changedColumns: Value(e.changedColumns),
              changedAt: Value(e.changedAt),
            ),
          );
    }
    final deleted = {
      for (final e in journal)
        if (e.kind == SyncOpKind.delete.name) (e.entity, e.rowId),
    };
    for (final (table, rowId) in deleted) {
      final synced = schema[table];
      if (synced == null) continue;
      if (await rows.read(synced, rowId, synced.keyColumns) != null) continue;
      if (await states.get(table, rowId) != null) continue;
      await states.put(
        table,
        rowId,
        RowState(hlc: Hlc.zero(deviceId), deleted: false),
      );
    }
  }

  /// A hash of everything this device holds in the synced tables, in a
  /// fixed order. Two reads return the same value exactly when no synced
  /// row changed in between, whatever its timestamps.
  Future<String> contentFingerprint() async {
    // One digest per row, then a digest of those: memory stays small.
    final digests = BytesBuilder(copy: false);
    final tables = syncSchemaOf(_db).tables.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    for (final table in tables) {
      digests.add(sha256.convert(utf8.encode(table.name)).bytes);
      final rows = await _db
          .customSelect(
            'SELECT * FROM "${table.name}" '
            'ORDER BY ${table.rowIdSql('"${table.name}"')}',
          )
          .get();
      for (final row in rows) {
        final values = row.data;
        digests.add(
          sha256.convert(
            utf8.encode(
              jsonEncode([
                for (final k in values.keys.toList()..sort())
                  [
                    k,
                    values[k] is List<int>
                        ? base64Encode(values[k]! as List<int>)
                        : values[k],
                  ],
              ]),
            ),
          ).bytes,
        );
      }
    }
    return sha256.convert(digests.takeBytes()).toString();
  }

  /// Turns sync on as [deviceId] in [spaceId] for a device that gives up
  /// what it holds (ADR 0020 §9): removes every synced row, then loads the
  /// space's state from [start] and [incoming], as a first sync does. Nothing
  /// of what was here is recorded for the space.
  ///
  /// All in one transaction: a failure or an interruption leaves this
  /// device exactly as it was, with sync off, and a commit leaves it joined
  /// with the space's data. There is no state in between, on disk or in
  /// memory. Returns what was removed and written, for device effects.
  Future<SyncChanges> enableReplacing({
    required String deviceId,
    required String spaceId,
    required String deviceName,
    required SyncLocation location,
    required List<SyncSegment> incoming,
    required SnapshotStart? start,
    required int nowMillis,
    String? expectedFingerprint,
  }) => _db.transaction(() async {
    // The data the person backed up must be the data that goes: an edit
    // made since (a notification action, a widget) is in neither.
    if (expectedFingerprint != null &&
        await contentFingerprint() != expectedFingerprint) {
      throw const LocalDataChanged();
    }
    // Nothing of what was here reaches the space, changes made since
    // leaving included.
    await discardAwayJournal(_db);
    await _insertState(deviceId, spaceId, deviceName, location);
    return exchange(incoming, nowMillis, start: start, eraseLocal: true);
  });

  Future<void> _insertState(
    String deviceId,
    String spaceId,
    String deviceName,
    SyncLocation location,
  ) async {
    if (await state() != null) throw StateError('Sync is already on');
    await _db
        .into(_db.syncState)
        .insert(
          SyncStateCompanion.insert(
            id: const Value(1),
            deviceId: deviceId,
            spaceId: spaceId,
            deviceName: deviceName,
            location: location.encode(),
            enabled: true,
            hlc: Hlc.zero(deviceId).toString(),
          ),
        );
  }

  /// Whether this device holds data of its own that joining a space would
  /// merge or replace: anything in a synced table but the contexts every
  /// install starts with (`LocalDataEraser.seeded`).
  Future<bool> holdsData() async {
    for (final table in syncSchemaOf(_db).tables.values) {
      if (LocalDataEraser.seeded.contains(table.name)) continue;
      final row = await _db
          .customSelect('SELECT EXISTS (SELECT 1 FROM "${table.name}") AS has')
          .getSingle();
      if (row.read<bool>('has')) return true;
    }
    return false;
  }

  /// The name other devices list this one under. Reaches the space with the
  /// device's record at the next sync.
  Future<void> setDeviceName(String name) =>
      (_db.update(_db.syncState)..where((s) => s.id.equals(1))).write(
        SyncStateCompanion(deviceName: Value(name)),
      );

  /// Repairs a connection only if the membership still uses that location.
  Future<bool> updateLocation(SyncLocation old, SyncLocation location) async =>
      await (_db.update(_db.syncState)
            ..where((s) => s.id.equals(1) & s.location.equals(old.encode())))
          .write(SyncStateCompanion(location: Value(location.encode()))) ==
      1;

  /// Turns sync off and forgets the space: this device's log, what it
  /// applied from others, and every clock. The data itself stays. Joining
  /// again, here or elsewhere, starts as a new device.
  ///
  /// Changes this device made that never reached the space are kept, with
  /// the time each was made, and so is every change made from now on
  /// (`away_journal.dart`): waiting in the outbox, or logged in a segment
  /// not yet published, which becomes waiting changes again. Joining the
  /// same space again with Merge sends them (ADR 0020 §9). Rows held from
  /// before sync, not yet sent, are not changes and go.
  Future<void> leave() => _db.transaction(() async {
    final state = await this.state();
    if (state != null) await _keepUnsent(state.spaceId);
    await _db.delete(_db.syncState).go();
    await _db.delete(_db.syncRows).go();
    await _db.delete(_db.syncLog).go();
    await _db.delete(_db.syncPeers).go();
    await _db.delete(_db.syncParked).go();
    await _db.delete(_db.syncBlobCandidates).go();
  });

  /// Turns what this device logged but did not publish back into waiting
  /// changes, before what is waiting, and keeps them from now on as the
  /// changes made away from [spaceId].
  Future<void> _keepUnsent(String spaceId) async {
    final waiting = await (_db.select(
      _db.syncOutbox,
    )..orderBy([(o) => OrderingTerm.asc(o.seq)])).get();
    await _db.delete(_db.syncOutbox).go();
    for (final seq in await unpublished()) {
      for (final op in (await logged(seq))!.ops) {
        await _keepChange(
          op.table,
          op.rowId,
          op.kind,
          op.kind == SyncOpKind.update ? op.fields.keys.join(',') : null,
          op.hlc.millis,
        );
      }
    }
    for (final e in waiting) {
      await _keepChange(
        e.entity,
        e.rowId,
        SyncOpKind.values.byName(e.kind),
        e.changedColumns,
        e.changedAt,
      );
    }
    await _db
        .into(_db.syncAway)
        .insertOnConflictUpdate(
          SyncAwayCompanion.insert(
            id: const Value(1),
            spaceId: spaceId,
            leftAt: await captureClockMillis(_db),
          ),
        );
  }

  Future<void> _keepChange(
    String table,
    String rowId,
    SyncOpKind kind,
    String? columns,
    int? at,
  ) async {
    if (at != null && Hlc.isHeldBeforeSync(at)) return;
    await _db
        .into(_db.syncOutbox)
        .insert(
          SyncOutboxCompanion.insert(
            entity: table,
            rowId: rowId,
            kind: kind.name,
            changedColumns: Value(columns),
            changedAt: Value(at),
          ),
        );
  }

  /// Whether this device has changes not yet in the space: captured but
  /// not logged, or logged but not published.
  Future<bool> hasLocalChanges() async {
    final row = await _db
        .customSelect(
          'SELECT EXISTS (SELECT 1 FROM sync_outbox) '
          'OR EXISTS (SELECT 1 FROM sync_log WHERE published = 0) AS pending',
        )
        .getSingle();
    return row.read<bool>('pending');
  }

  /// Last applied segment of every other device.
  Future<Map<String, int>> appliedSeqs() async => {
    for (final p in await _db.select(_db.syncPeers).get())
      p.deviceId: p.appliedSeq,
  };

  /// The stamp of the last change applied from each other device's log.
  Future<Map<String, Hlc>> appliedClocks() async => {
    for (final p in await _db.select(_db.syncPeers).get())
      if (p.appliedHlc != null) p.deviceId: Hlc.parse(p.appliedHlc!),
  };

  /// Applies [incoming] segments from other devices, as many as are ready
  /// (each after its device's previous one and the segments it depends on),
  /// then reconciles and logs the result. With [start], a snapshot is
  /// applied first and [incoming] are the segments after it. With
  /// [eraseLocal], everything this device holds in the synced tables is
  /// removed first, unrecorded (see [LocalDataEraser]); only for a device
  /// joining to replace its data.
  ///
  /// With [tally], what applying did to the Items and Projects held here is
  /// counted into it (the first sync after joining with Merge, §9).
  ///
  /// One transaction. Local changes are logged first, so a remote value
  /// never overwrites an edit that has not been stamped yet.
  Future<SyncChanges> exchange(
    List<SyncSegment> incoming,
    int nowMillis, {
    SnapshotStart? start,
    bool eraseLocal = false,
    JoinTally? tally,
  }) =>
      _db.transaction(() async {
        if (!((await this.state())?.enabled ?? false)) {
          throw StateError('Sync is off');
        }
        final logged = await _logLocalChanges(nowMillis);
        // Read after logging: logging moved the clock on.
        final state = (await this.state())!;

        final changes = SyncChanges();
        await _noteItemsBefore(incoming, start, changes);
        await tally?.before(incoming, start);
        final reconciler = Reconciler(_db);
        final applier = OpApplier(
          _db,
          remove: reconciler.remove,
        );
        final clock = await _pausingCapture(() async {
          await _db.customStatement('PRAGMA defer_foreign_keys = ON');
          var clock = Hlc.parse(state.hlc);
          final eraser = eraseLocal ? LocalDataEraser(_db) : null;
          if (eraser != null) await eraser(changes);
          if (start != null) {
            clock = await SnapshotLoader(_db, applier, reconciler)(
              start,
              self: state.deviceId,
              clock: clock,
              nowMillis: nowMillis,
              changes: changes,
            );
          }
          clock = await _applyReady(
            incoming,
            state,
            applier,
            changes,
            nowMillis,
            clock,
          );
          final retried = await _retryParked(applier, changes);
          // What the space's changes did, before repairs and merges.
          tally?.applied(changes);
          // Also after changes that wrote no row but moved what the merge
          // holds, and after local ones (a row made again here may show
          // what others added to it).
          if (logged || retried || start != null || incoming.isNotEmpty) {
            await _derive(reconciler, changes);
          }
          await eraser?.restoreReceipts();
          return clock;
        });
        await _setClock(clock);
        if (changes.isEmpty) {
          await tally?.after();
          return changes;
        }

        await _mergeDuplicates(reconciler, changes);
        await _logLocalChanges(nowMillis);
        await tally?.after();
        _db.notifyUpdates({
          for (final table in _db.allTables)
            if (_touched(changes).contains(table.actualTableName))
              TableUpdate.onTable(table),
        });
        return changes;
      });

  /// Records in [changes] the items the incoming changes name as this
  /// device holds them now, before anything is applied (see
  /// [SyncChanges.itemsBefore]). Read in chunks within SQLite's parameter
  /// limit on older devices.
  Future<void> _noteItemsBefore(
    List<SyncSegment> incoming,
    SnapshotStart? start,
    SyncChanges changes,
  ) async {
    final table = _db.items.actualTableName;
    final ids = <String>{
      for (final segment in incoming)
        for (final op in segment.ops)
          if (op.table == table) op.rowId,
      for (final op in start?.snapshot.ops ?? const <SyncOp>[])
        if (op.table == table) op.rowId,
    }.toList();
    for (var i = 0; i < ids.length; i += 500) {
      final chunk = ids.sublist(i, min(i + 500, ids.length));
      for (final id in chunk) {
        changes.itemsBefore[id] = null;
      }
      final rows = await (_db.select(
        _db.items,
      )..where((t) => t.id.isIn(chunk))).get();
      for (final row in rows) {
        changes.itemsBefore[row.id] = row.toEntity();
      }
    }
  }

  /// The tables [changes] wrote, and those referring to them: SQLite's own
  /// foreign-key actions (a section's items losing it on delete) change
  /// them without a record, and their watchers must still hear of it.
  Set<String> _touched(SyncChanges changes) {
    final touched = {...changes.tables};
    for (final table in syncSchemaOf(_db).tables.values) {
      if (table.references.any((r) => changes.tables.contains(r.parent))) {
        touched.add(table.name);
      }
    }
    return touched;
  }

  /// Applies every segment that is ready, in rounds, and returns this
  /// device's clock after reading them.
  Future<Hlc> _applyReady(
    List<SyncSegment> incoming,
    SyncStateRow state,
    OpApplier applier,
    SyncChanges changes,
    int nowMillis,
    Hlc clock,
  ) async {
    final applied = await appliedSeqs();
    final queue = _queueByDevice(incoming, applied, state.deviceId);
    while (true) {
      final ready = [
        for (final segments in queue.values)
          if (segments.isNotEmpty &&
              segments.first.seq == (applied[segments.first.device] ?? 0) + 1 &&
              segments.first.isReadyFor(state.deviceId, applied))
            segments.removeAt(0),
      ];
      if (ready.isEmpty) return clock;
      final ops = [for (final s in ready) ...s.ops]
        ..sort((a, b) => a.hlc.compareTo(b.hlc));
      for (final op in ops) {
        await applier(op, changes);
        if (op.hlc > clock) clock = Hlc.receive(clock, op.hlc, nowMillis);
      }
      for (final s in ready) {
        applied[s.device] = s.seq;
        await _db
            .into(_db.syncPeers)
            .insertOnConflictUpdate(
              SyncPeersCompanion.insert(
                deviceId: s.device,
                appliedSeq: s.seq,
                appliedHlc: s.ops.isEmpty
                    ? const Value.absent()
                    : Value(
                        s.ops
                            .map((op) => op.hlc)
                            .reduce((a, b) => a > b ? a : b)
                            .toString(),
                      ),
              ),
            );
      }
    }
  }

  /// Merges contexts and tags created twice under one name. The forwarding
  /// addresses and the deletes sync; moving references does not, because
  /// every device moves them the same way from the addresses.
  Future<void> _mergeDuplicates(
    Reconciler reconciler,
    SyncChanges changes,
  ) async {
    final merges = await reconciler.planDuplicateMerges();
    if (merges.isEmpty) return;
    for (final (table, from, to) in merges) {
      await _db
          .into(_db.idAliases)
          .insertOnConflictUpdate(
            IdAliasesCompanion.insert(entity: table, fromId: from, toId: to),
          );
    }
    // Moves the references, so deleting the rows takes nothing with them.
    await _pausingCapture(() => _derive(reconciler, changes));
    for (final (table, from, _) in merges) {
      await _db.customStatement('DELETE FROM "$table" WHERE id = ?', [from]);
      changes.removedRow(table, from);
    }
  }

  /// The numbers of this device's segments not yet published, oldest
  /// first. Read one at a time with [logged]: after a first drain there can
  /// be many, and each is a megabyte.
  Future<List<int>> unpublished() async {
    final rows =
        await (_db.selectOnly(_db.syncLog)
              ..addColumns([_db.syncLog.seq])
              ..where(_db.syncLog.published.equals(false))
              ..orderBy([OrderingTerm.asc(_db.syncLog.seq)]))
            .get();
    return [for (final r in rows) r.read(_db.syncLog.seq)!];
  }

  /// The first and last segment this device still logs, and the last it
  /// published: 0 when there is none. Segments before [first] were removed
  /// (see [dropLogThrough]).
  Future<({int first, int logged, int published})> logPositions() async {
    final lastSeq = _db.syncLog.seq.max();
    final firstSeq = _db.syncLog.seq.min();
    Future<int> of(Expression<int> aggregate, {bool publishedOnly = false}) async {
      final query = _db.selectOnly(_db.syncLog)..addColumns([aggregate]);
      if (publishedOnly) query.where(_db.syncLog.published.equals(true));
      return await query.map((r) => r.read(aggregate)).getSingle() ?? 0;
    }

    return (
      first: await of(firstSeq),
      logged: await of(lastSeq),
      published: await of(lastSeq, publishedOnly: true),
    );
  }

  /// Forgets this device's logged segments up to [seq], which the space no
  /// longer needs (ADR 0020 §12). Never the newest: its number is where the
  /// next segment continues, and what the space is checked against.
  Future<void> dropLogThrough(int seq) => (_db.delete(_db.syncLog)..where(
    (l) =>
        l.seq.isSmallerOrEqualValue(seq) &
        l.seq.isSmallerThan(
          subqueryExpression<int>(
            _db.selectOnly(_db.syncLog)..addColumns([_db.syncLog.seq.max()]),
          ),
        ),
  )).go();

  /// A snapshot numbered [n] of everything this device holds, or null while
  /// it has changes not yet in the space (a snapshot must not include what
  /// no segment carries). One transaction, so the positions it records are
  /// exactly those of the state it writes.
  Future<SyncSnapshot?> exportSnapshot(int n) => _db.transaction(() async {
    final state = await this.state();
    if (state == null || !state.enabled || await hasLocalChanges()) {
      return null;
    }
    final covers = await appliedSeqs();
    final clocks = await appliedClocks();
    final logged = (await logPositions()).logged;
    if (logged > 0) {
      covers[state.deviceId] = logged;
      // The stamp of the last change this device sent, as peers record it.
      // Newest first, one at a time: only the last non-empty one is read.
      for (var skip = 0; skip < logged; skip++) {
        final row =
            await (_db.select(_db.syncLog)
                  ..orderBy([(l) => OrderingTerm.desc(l.seq)])
                  ..limit(1, offset: skip))
                .getSingleOrNull();
        if (row == null) break;
        final ops = SyncSegment.decode(row.payload).ops;
        if (ops.isEmpty) continue;
        clocks[state.deviceId] = ops
            .map((op) => op.hlc)
            .reduce((a, b) => a > b ? a : b);
        break;
      }
    }
    final ops = await SnapshotExport(_db)();
    // What this device could not store yet is part of what it knows.
    for (final p in await _db.select(_db.syncParked).get()) {
      ops.add(SyncOp.fromJson(jsonDecode(p.payload)));
    }
    return SyncSnapshot(
      device: state.deviceId,
      n: n,
      covers: covers,
      clocks: clocks,
      ops: ops,
    );
  });

  /// This device's segment [seq] as logged, or null.
  Future<SyncSegment?> logged(int seq) async {
    final row = await (_db.select(
      _db.syncLog,
    )..where((l) => l.seq.equals(seq))).getSingleOrNull();
    return row == null ? null : SyncSegment.decode(row.payload);
  }

  /// Every segment this device logged, in order.
  Future<List<SyncSegment>> loggedSegments() async => [
    for (final row in await (_db.select(
      _db.syncLog,
    )..orderBy([(l) => OrderingTerm.asc(l.seq)])).get())
      SyncSegment.decode(row.payload),
  ];

  /// Marks published segments [seqs] for publishing again: their files went
  /// missing from the space.
  Future<void> republish(Iterable<int> seqs) =>
      (_db.update(_db.syncLog)..where((l) => l.seq.isIn(seqs))).write(
        const SyncLogCompanion(published: Value(false)),
      );

  /// Gives this device the new id [deviceId] after another copy of its
  /// database wrote under the old one (ADR 0020 §6): a restored backup or a
  /// cloned device.
  ///
  /// The old id becomes a peer, read from the start like any other device,
  /// so whatever was written under it, by this copy or the other, is
  /// applied here (again, harmlessly, for what this copy wrote). Logged
  /// segments the space holds intact ([intact], an unbroken run from the
  /// first) stay the old id's; the rest are stamped again under the new id,
  /// in order, and published as its first segments, after the old id's
  /// intact ones.
  ///
  /// Stamping again keeps each change's clock time and changes only its
  /// node, which breaks ties between equal times. A moved change could so
  /// win a tie it lost before: only for two devices editing one field in
  /// the same millisecond with equal counters, accepted.
  Future<void> reidentify({
    required String deviceId,
    required Set<int> intact,
  }) => _db.transaction(() async {
    final state = (await this.state())!;
    final oldId = state.deviceId;
    if (deviceId == oldId) throw ArgumentError('The id must change');
    final segments = await loggedSegments();
    await _db.delete(_db.syncLog).go();
    final lastIntact = intact.isEmpty ? 0 : intact.reduce(max);
    var seq = 0;
    for (final segment in segments) {
      if (intact.contains(segment.seq)) continue;
      final moved = SyncSegment(
        device: deviceId,
        seq: ++seq,
        dependencies: {
          ...segment.dependencies,
          if (lastIntact > 0) oldId: lastIntact,
        },
        ops: [
          for (final op in segment.ops)
            SyncOp(
              table: op.table,
              rowId: op.rowId,
              hlc: Hlc(op.hlc.millis, op.hlc.counter, deviceId),
              kind: op.kind,
              fields: op.fields,
            ),
        ],
      );
      await _db
          .into(_db.syncLog)
          .insert(
            SyncLogCompanion.insert(seq: Value(seq), payload: moved.encode()),
          );
    }
    await _db
        .into(_db.syncPeers)
        .insertOnConflictUpdate(
          SyncPeersCompanion.insert(deviceId: oldId, appliedSeq: 0),
        );
    final clock = Hlc.parse(state.hlc);
    await (_db.update(_db.syncState)..where((s) => s.id.equals(1))).write(
      SyncStateCompanion(
        deviceId: Value(deviceId),
        hlc: Value(Hlc(clock.millis, clock.counter, deviceId).toString()),
      ),
    );
  });

  Future<void> markPublished(Iterable<int> seqs) =>
      (_db.update(_db.syncLog)..where((l) => l.seq.isIn(seqs))).write(
        const SyncLogCompanion(published: Value(true)),
      );

  /// Logs the recorded local changes as segments of at most [drainBatch]
  /// changes each. Returns whether there were any.
  Future<bool> _logLocalChanges(int nowMillis) async {
    var any = false;
    while (true) {
      final state = await this.state();
      if (state == null || !state.enabled) return any;
      final drained = await OutboxDrain(
        _db,
        batch: drainBatch,
      )(Hlc.parse(state.hlc), nowMillis);
      if (drained.consumed == 0) return any;
      any = true;
      await _setClock(drained.clock);
      if (drained.ops.isEmpty) continue;
      final last =
          await (_db.selectOnly(_db.syncLog)
                ..addColumns([_db.syncLog.seq.max()]))
              .map((r) => r.read(_db.syncLog.seq.max()))
              .getSingle();
      final segment = SyncSegment(
        device: state.deviceId,
        seq: (last ?? 0) + 1,
        dependencies: await appliedSeqs(),
        ops: drained.ops,
      );
      await _db
          .into(_db.syncLog)
          .insert(
            SyncLogCompanion.insert(
              seq: Value(segment.seq),
              payload: segment.encode(),
            ),
          );
    }
  }

  Future<void> _derive(Reconciler reconciler, SyncChanges changes) async {
    await reconciler.derive(changes);
    await reconciler.refreshSearchText(changes.written['items'] ?? const {});
    await reconciler.normalizeChecklists(
      changes.written['checklist_items'] ?? const {},
    );
  }

  /// Returns whether there were any parked changes to try.
  Future<bool> _retryParked(OpApplier applier, SyncChanges changes) async {
    final parked = await _db.select(_db.syncParked).get();
    if (parked.isEmpty) return false;
    await _db.delete(_db.syncParked).go();
    final ops = [for (final p in parked) SyncOp.fromJson(jsonDecode(p.payload))]
      ..sort((a, b) => a.hlc.compareTo(b.hlc));
    for (final op in ops) {
      await applier(op, changes);
    }
    return true;
  }

  /// The deleted rows [settles] accepts, given the last segment applied
  /// from each other device (see `PeerProgress.settles`): the ones this
  /// device may stop remembering. Live rows keep their state, because
  /// their field clocks decide later edits. So does a deleted row holding
  /// an edit stamped after its delete ([RowState.withheld]) until that edit
  /// is settled too: a device that has not read it can still make the row
  /// again with a stamp between the two, and the edit then counts.
  Future<List<SettledDelete>> settledDeletes(
    bool Function(Hlc stamp, Map<String, int> applied) settles,
  ) async {
    final applied = await appliedSeqs();
    final deleted = await (_db.select(
      _db.syncRows,
    )..where((r) => r.deleted.equals(true))).get();
    return [
      for (final r in deleted)
        if (RowStates.read(r) case final state
            when [
              state.hlc,
              ...state.fieldClocks.values,
            ].every((stamp) => settles(stamp, applied)))
          (entity: r.entity, rowId: r.rowId, stamp: state.hlc),
    ];
  }

  /// Forgets [rows] (from [settledDeletes]) and remembers the newest stamp
  /// forgotten for each device, in the same transaction. A row deleted
  /// again meanwhile, with another stamp, is left.
  Future<void> forget(List<SettledDelete> rows) => _db.transaction(() async {
    final newest = await forgotten();
    for (final r in rows) {
      final dropped =
          await (_db.delete(_db.syncRows)..where(
                (t) =>
                    t.entity.equals(r.entity) &
                    t.rowId.equals(r.rowId) &
                    t.deleted.equals(true) &
                    t.hlc.equals(r.stamp.toString()),
              ))
              .go();
      if (dropped == 0) continue;
      final known = newest[r.stamp.node];
      if (known == null || r.stamp > known) newest[r.stamp.node] = r.stamp;
    }
    await (_db.update(_db.syncState)..where((s) => s.id.equals(1))).write(
      SyncStateCompanion(
        forgotten: Value(
          jsonEncode({
            for (final MapEntry(:key, :value) in newest.entries)
              key: value.toString(),
          }),
        ),
      ),
    );
  });

  /// The newest stamp, for each device, among the deleted rows this device
  /// has forgotten.
  Future<Map<String, Hlc>> forgotten() async {
    final text = (await state())?.forgotten;
    if (text == null) return {};
    return {
      for (final MapEntry(:key, :value)
          in (jsonDecode(text) as Map<String, Object?>).entries)
        key: Hlc.parse(value! as String),
    };
  }

  /// Moves this device's clock on to [clock]; never back, or later stamps
  /// could lose to changes this device already made.
  Future<void> _setClock(Hlc clock) async {
    final current = Hlc.parse((await state())!.hlc);
    if (!(clock > current)) return;
    await (_db.update(_db.syncState)..where((s) => s.id.equals(1))).write(
      SyncStateCompanion(hlc: Value(clock.toString())),
    );
  }

  /// Runs [body] with the capture triggers silent: what it writes is the
  /// result of other devices' changes, not a change of this device's own.
  /// Only valid inside a transaction, which rolls the flag back on failure.
  Future<T> _pausingCapture<T>(Future<T> Function() body) async {
    await _setApplying(true);
    final result = await body();
    await _setApplying(false);
    return result;
  }

  Future<void> _setApplying(bool applying) =>
      (_db.update(_db.syncState)..where((s) => s.id.equals(1))).write(
        SyncStateCompanion(applying: Value(applying)),
      );

  static Map<String, List<SyncSegment>> _queueByDevice(
    List<SyncSegment> incoming,
    Map<String, int> applied,
    String self,
  ) {
    final bySeq = <String, Map<int, SyncSegment>>{};
    for (final s in incoming) {
      if (s.device == self || s.seq <= (applied[s.device] ?? 0)) continue;
      (bySeq[s.device] ??= {})[s.seq] = s;
    }
    return {
      for (final MapEntry(key: device, value: segments) in bySeq.entries)
        device: segments.values.toList()
          ..sort((a, b) => a.seq.compareTo(b.seq)),
    };
  }
}
