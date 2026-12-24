import 'dart:math';

import 'package:drift/drift.dart';

import '../../domain/sync/sync_op.dart';
import '../../domain/sync/sync_segment.dart';
import '../../domain/entities/entities.dart';
import '../date_columns.dart';
import '../db/database.dart';
import 'alias_moves.dart';
import 'snapshot_loader.dart';
import 'sync_changes.dart';
import 'synced_schema.dart';

/// What the first sync after joining with Merge did to the Items and
/// Projects this device held (ADR 0020 §9), as far as that sync could see
/// the space.
final class JoinCounts {
  const JoinCounts({required this.added, required this.replaced});

  /// Held here and not in what the sync read of the space: they went to the
  /// other devices as they were.
  final int added;

  /// Held here and in the space, with a visible difference: this device now
  /// has the space's copy (or the space's delete). Rows that were alike
  /// count as neither.
  final int replaced;

  @override
  bool operator ==(Object other) =>
      other is JoinCounts && other.added == added && other.replaced == replaced;

  @override
  int get hashCode => Object.hash(added, replaced);

  @override
  String toString() => 'JoinCounts(added: $added, replaced: $replaced)';
}

/// Counts, inside one `SyncStore.exchange`, what applying the space did to
/// the Items and Projects held here: [before] reads, before anything is
/// applied, the ids held and the rows the incoming changes name; [applied]
/// notes the rows the space's changes wrote or removed, before repairs and
/// duplicate merges touch others; [after] compares.
///
/// Only Items and Projects count: what a person thinks of as their items.
/// An Item that only stands for its Project (status `project`) counts as
/// that Project, and one in the Trash counts only when it comes out of it
/// or goes in. A difference is one in a column a person can see: not
/// `updated_at`, not the device-local columns, and not a context or area
/// that merged with its namesake (`id_aliases`). A date is compared as it
/// reads here (ADR 0032), not by its two columns: one day saved in two zones
/// has two instants, and an older version sends no day.
///
/// Cost: the ids of every held Item and Project, and the rows the incoming
/// changes name, read twice, in chunks. Nothing when no tally is asked for.
final class JoinTally {
  JoinTally(this._db) : _schema = syncSchemaOf(_db);

  final AppDatabase _db;
  final SyncSchema _schema;

  static const _tables = ['items', 'projects'];
  static const _ignored = {'updated_at'};

  final _held = <String, Set<String>>{};
  final _before = <String, Map<String, Map<String, Object?>>>{};
  final _applied = <String, Set<String>>{};
  JoinCounts? _counts;

  /// Known once [after] ran.
  JoinCounts? get counts => _counts;

  Future<void> before(List<SyncSegment> incoming, SnapshotStart? start) async {
    final named = <String, Set<String>>{for (final t in _tables) t: {}};
    void name(SyncOp op) => named[op.table]?.add(op.rowId);
    for (final segment in incoming) {
      segment.ops.forEach(name);
    }
    start?.snapshot.ops.forEach(name);
    for (final table in _tables) {
      _held[table] = {
        for (final row
            in await _db
                .customSelect(
                  table == 'items'
                      ? 'SELECT id FROM items '
                            "WHERE status NOT IN ('trashed', 'project')"
                      : 'SELECT id FROM projects',
                )
                .get())
          row.read<String>('id'),
      };
      _before[table] = await _rows(table, named[table]!);
    }
  }

  void applied(SyncChanges changes) {
    for (final table in _tables) {
      _applied[table] = {
        ...?changes.written[table],
        ...?changes.removed[table],
      };
    }
  }

  Future<void> after() async {
    var added = 0;
    var replaced = 0;
    final aliases = AliasMoves(_db);
    for (final table in _tables) {
      final applied = _applied[table] ?? const <String>{};
      added += _held[table]!.where((id) => !applied.contains(id)).length;
      final before = _before[table]!;
      final ids = applied.where(before.containsKey).toSet();
      final rows = await _rows(table, ids);
      for (final id in ids) {
        final was = before[id]!;
        final row = rows[id];
        if (table == 'items' && was['status'] == 'project') continue;
        if (!_visible(table, was) && !_visible(table, row)) continue;
        if (row == null || await _differs(table, was, row, aliases)) {
          replaced++;
        }
      }
    }
    _counts = JoinCounts(added: added, replaced: replaced);
  }

  bool _visible(String table, Map<String, Object?>? row) =>
      row != null && !(table == 'items' && row['status'] == 'trashed');

  Future<bool> _differs(
    String table,
    Map<String, Object?> was,
    Map<String, Object?> row,
    AliasMoves aliases,
  ) async {
    final synced = _schema[table]!;
    if (_dates(table, was) != _dates(table, row)) return true;
    for (final MapEntry(key: column, value: value) in was.entries) {
      final current = row[column];
      if (value == current || synced.datePartners.containsKey(column)) {
        continue;
      }
      // A reference to a row merged into its namesake is the same.
      final parent = synced.references
          .where((r) => r.column == column)
          .map((r) => r.parent)
          .firstOrNull;
      if (parent != null &&
          value is String &&
          await aliases.survivor(parent, value) == current) {
        continue;
      }
      return true;
    }
    return false;
  }

  /// The dates of a row as the app shows them here, each with whether it is a
  /// date or a moment.
  static ((DateTime?, bool), (DateTime?, bool), DateTime?) _dates(
    String table,
    Map<String, Object?> row,
  ) {
    StoredDate read(String instant, String day, {bool snapToDay = false}) {
      final seconds = row[instant] as int?;
      return readStoredDate(
        seconds == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(seconds * 1000),
        row[day] as String?,
        snapToDay: snapToDay,
      );
    }

    final epoch = DateTime.fromMillisecondsSinceEpoch(0);
    if (table == 'projects') {
      final due = read('due_at', 'due_date');
      final project = Project(
        id: '',
        title: '',
        status: ProjectStatus.active,
        dueAt: due.at,
        dueDateOnly: due.dateOnly,
        createdAt: epoch,
        updatedAt: epoch,
      );
      return ((due.at, project.dueIsDate), (null, false), null);
    }
    final status = ItemStatus.values.byName(row['status']! as String);
    final previous = row['previous_status'] as String?;
    final previousStatus = previous == null
        ? null
        : ItemStatus.values.byName(previous);
    final isAllDay = row['is_all_day'] == 1;
    final due = read(
      'due_at',
      'due_date',
      snapToDay: isAllDay && Item.isFromCalendar(status, previousStatus),
    );
    final defer = read('defer_until', 'defer_date');
    final item = Item(
      id: '',
      title: '',
      status: status,
      previousStatus: previousStatus,
      isAllDay: isAllDay,
      dueAt: due.at,
      dueDateOnly: due.dateOnly,
      deferUntil: defer.at,
      deferDateOnly: defer.dateOnly,
      createdAt: epoch,
      updatedAt: epoch,
    );
    return (
      (due.at, item.dueIsDate),
      (defer.at, item.deferIsDate),
      read('recurrence_until', 'recurrence_until_date', snapToDay: true).at,
    );
  }

  /// The compared columns of the rows [ids] of [table] that exist, by id.
  /// Chunked within SQLite's parameter limit on older devices.
  Future<Map<String, Map<String, Object?>>> _rows(
    String table,
    Set<String> ids,
  ) async {
    final synced = _schema[table]!;
    final columns = [
      for (final c in synced.syncedColumns)
        if (!_ignored.contains(c)) c,
    ];
    final list = ids.toList();
    final rows = <String, Map<String, Object?>>{};
    for (var i = 0; i < list.length; i += 500) {
      final chunk = list.sublist(i, min(i + 500, list.length));
      final result = await _db
          .customSelect(
            'SELECT ${columns.map((c) => '"$c"').join(', ')} FROM "$table" '
            'WHERE id IN (${List.filled(chunk.length, '?').join(', ')})',
            variables: [for (final id in chunk) Variable<String>(id)],
          )
          .get();
      for (final row in result) {
        final data = row.data;
        rows[data['id']! as String] = {
          for (final c in columns)
            if (c != 'id') c: data[c],
        };
      }
    }
    return rows;
  }
}
