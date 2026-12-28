import 'package:drift/drift.dart';

import '../../domain/sync/sync_op.dart';
import '../db/database.dart';
import '../db/migrate_date_only_values.dart' show itemDatePairs, projectDatePairs;

/// What sync does with rows that refer to a row that is gone.
enum OnMissingParent { setNull, delete }

/// A column that holds another synced row's id. Declared for every
/// reference, with or without a SQLite foreign key, because sync repairs
/// references the same way on every device (ADR 0020): a merge can leave
/// an Item in a Project another device deleted.
final class SyncReference {
  const SyncReference(
    this.column,
    this.parent, {
    this.onMissing = OnMissingParent.setNull,
  });

  final String column;

  /// The parent table; its key is a single column.
  final String parent;
  final OnMissingParent onMissing;
}

/// One synced table, by SQL names.
final class SyncedTable {
  SyncedTable._({
    required this.name,
    required this.keyColumns,
    required this.columns,
    required this.localColumns,
    required this.localInsertValues,
    required this.references,
    required this.datePairs,
    required this.governs,
  });

  final String name;

  /// Primary key columns, in [SyncOp.rowId] order.
  final List<String> keyColumns;

  /// Every column, synced or not, by SQL name.
  final Map<String, GeneratedColumn<Object>> columns;

  /// Columns that stay on this device: never sent, never overwritten.
  final Set<String> localColumns;

  /// Values for local columns without a default when a remote insert creates
  /// the row.
  final Map<String, Object?> localInsertValues;
  final List<SyncReference> references;

  /// Each date's instant column and its day column (ADR 0032). The two always
  /// travel together: an op that carries one carries the other, so an op
  /// that carries only the instant came from a version before the day
  /// column (`OpApplier` marks its day [fromOlderVersion]).
  final Map<String, String> datePairs;

  /// Columns that only mean something under the value of another, by that
  /// other column: an Item's focus under its status, its section under its
  /// Project. A person who changes the governing column has settled the
  /// others as they saw them, so `OutboxDrain` sends those too where the
  /// merged value was withheld (ADR 0020 §3).
  final Map<String, List<String>> governs;

  /// [datePairs] both ways: each column of a pair to the other.
  late final Map<String, String> datePartners = {
    for (final MapEntry(:key, :value) in datePairs.entries) ...{
      key: value,
      value: key,
    },
  };

  /// The columns a [SyncOp] carries, in table order.
  late final List<String> syncedColumns = [
    for (final c in columns.keys)
      if (!localColumns.contains(c)) c,
  ];

  bool get hasCompositeKey => keyColumns.length > 1;

  /// The id of the row with the key column [values].
  String rowIdOf(Map<String, Object?> values) =>
      keyColumns.map((c) => values[c]! as String).join(SyncOp.rowIdSeparator);

  /// The key column values of [rowId], by column.
  Map<String, String> keyOf(String rowId) {
    final parts = rowId.split(SyncOp.rowIdSeparator);
    if (parts.length != keyColumns.length) {
      throw FormatException('Row id does not match the key of $name', rowId);
    }
    return {for (var i = 0; i < parts.length; i++) keyColumns[i]: parts[i]};
  }

  /// SQL for this row's id from a trigger's `OLD` or `NEW` row.
  String rowIdSql(String row) => keyColumns
      .map((c) => '$row."$c"')
      .join(' || char(${SyncOp.rowIdSeparator.codeUnitAt(0)}) || ');

  /// SQL condition matching the row with the given key, with one `?` per key
  /// column in [keyColumns] order.
  String get whereKeySql => keyColumns.map((c) => '"$c" = ?').join(' AND ');
}

/// Which tables and columns sync, and how their references are kept whole
/// (ADR 0020). Built from the Drift schema, so a column added to a synced
/// table syncs without further changes; a new table must be declared here
/// as synced or device-local, or opening sync fails.
final class SyncSchema {
  SyncSchema._(this.tables);

  /// Builds the schema for [db], checking the declarations against it.
  factory SyncSchema.of(GeneratedDatabase db) {
    final byName = {for (final t in db.allTables) t.actualTableName: t};
    final undeclared = byName.keys.toSet()
      ..removeAll(_synced.keys)
      ..removeAll(_deviceLocalTables);
    if (undeclared.isNotEmpty) {
      throw StateError('Declare whether these tables sync: $undeclared');
    }
    final tables = <String, SyncedTable>{};
    for (final MapEntry(key: name, value: decl) in _synced.entries) {
      final info = byName[name];
      if (info == null) throw StateError('No table $name');
      final columns = {for (final c in info.$columns) c.name: c};
      final keys = [for (final c in info.$primaryKey) c.name];
      if (!_sameElements(keys, decl.keys)) {
        throw StateError('Key of $name is $keys, declared ${decl.keys}');
      }
      final mentioned = {
        ...decl.local,
        ...decl.localInsertValues.keys,
        ...decl.datePairs.keys,
        ...decl.datePairs.values,
        ...decl.governs.keys,
        for (final governed in decl.governs.values) ...governed,
        for (final r in decl.references) r.column,
      };
      final unknown = mentioned.difference(columns.keys.toSet());
      if (unknown.isNotEmpty) throw StateError('No columns $unknown in $name');
      tables[name] = SyncedTable._(
        name: name,
        keyColumns: decl.keys,
        columns: columns,
        localColumns: decl.local,
        localInsertValues: decl.localInsertValues,
        references: decl.references,
        datePairs: decl.datePairs,
        governs: decl.governs,
      );
    }
    for (final table in tables.values) {
      for (final r in table.references) {
        final parent = tables[r.parent];
        if (parent == null || parent.hasCompositeKey) {
          throw StateError('${table.name}.${r.column}: bad parent ${r.parent}');
        }
      }
    }
    return SyncSchema._(Map.unmodifiable(tables));
  }

  final Map<String, SyncedTable> tables;

  /// [tables], each after the tables it refers to.
  late final List<SyncedTable> parentsFirst = () {
    final ordered = <SyncedTable>{};
    void add(SyncedTable table) {
      if (ordered.contains(table)) return;
      for (final r in table.references) {
        if (r.parent != table.name) add(tables[r.parent]!);
      }
      ordered.add(table);
    }

    tables.values.forEach(add);
    return List<SyncedTable>.unmodifiable(ordered);
  }();

  SyncedTable? operator [](String name) => tables[name];

  /// Tables that never sync: device calendar ownership, import history
  /// (Undo applies to the device that imported), widget receipts, AI
  /// assistant grants, limits and activity, and the sync engine's own bookkeeping.
  static const _deviceLocalTables = {
    'calendar_mirrors',
    'import_batches',
    'inbox_widget_receipts',
    'sync_state',
    'sync_outbox',
    'sync_rows',
    'sync_log',
    'sync_peers',
    'sync_parked',
    'sync_blob_candidates',
    'sync_away',
    'attachment_file_removals',
    // AI assistant grants (ADR 0023 §3): an approval is for this computer's
    // apps only. So are the limits on them and the log of what they did
    // (§6, §7).
    'assistant_clients',
    'assistant_hidden_areas',
    'assistant_settings',
    'assistant_activity',
    'assistant_undo_steps',
  };

  static const _synced = <String, _Declaration>{
    'items': _Declaration(
      keys: ['id'],
      // A device calendar's event id, and text derived from title and notes.
      local: {'calendar_event_id', 'search_text'},
      datePairs: itemDatePairs,
      governs: {
        'status': ['focused_at'],
        'project_id': ['section_id'],
      },
      references: [
        SyncReference('project_id', 'projects'),
        SyncReference('section_id', 'project_sections'),
        SyncReference('context_id', 'contexts'),
        SyncReference('area_id', 'areas'),
      ],
    ),
    'projects': _Declaration(
      keys: ['id'],
      datePairs: projectDatePairs,
      references: [
        SyncReference('area_id', 'areas'),
        SyncReference('default_context_id', 'contexts'),
      ],
    ),
    'project_sections': _Declaration(
      keys: ['id'],
      references: [
        SyncReference(
          'project_id',
          'projects',
          onMissing: OnMissingParent.delete,
        ),
      ],
    ),
    'contexts': _Declaration(keys: ['id']),
    'areas': _Declaration(keys: ['id']),
    'attachments': _Declaration(
      keys: ['id'],
      // Where this device keeps the file (empty until it has it), and the
      // hash of what is there.
      local: {'path', 'local_hash'},
      localInsertValues: {'path': ''},
      references: [
        SyncReference('item_id', 'items', onMissing: OnMissingParent.delete),
      ],
    ),
    'reviews': _Declaration(keys: ['id']),
    'tags': _Declaration(keys: ['id']),
    'item_tags': _Declaration(
      keys: ['item_id', 'tag_id'],
      references: [
        SyncReference('item_id', 'items', onMissing: OnMissingParent.delete),
        SyncReference('tag_id', 'tags', onMissing: OnMissingParent.delete),
      ],
    ),
    'checklist_items': _Declaration(
      keys: ['id'],
      // Derived from the title; refreshed on apply.
      local: {'search_text'},
      references: [
        SyncReference('item_id', 'items', onMissing: OnMissingParent.delete),
      ],
    ),
    'reference_sections': _Declaration(keys: ['id']),
    'reference_filings': _Declaration(
      keys: ['item_id'],
      references: [
        SyncReference('item_id', 'items', onMissing: OnMissingParent.delete),
        SyncReference(
          'section_id',
          'reference_sections',
          onMissing: OnMissingParent.delete,
        ),
      ],
    ),
    // Someday / Maybe's own sections (ADR 0025), kept like Reference's.
    'someday_sections': _Declaration(keys: ['id']),
    'someday_filings': _Declaration(
      keys: ['item_id'],
      references: [
        SyncReference('item_id', 'items', onMissing: OnMissingParent.delete),
        SyncReference(
          'section_id',
          'someday_sections',
          onMissing: OnMissingParent.delete,
        ),
      ],
    ),
    'id_aliases': _Declaration(keys: ['table_name', 'from_id']),
  };

  static bool _sameElements(List<String> a, List<String> b) =>
      a.length == b.length && a.toSet().containsAll(b);
}

final class _Declaration {
  const _Declaration({
    required this.keys,
    this.local = const {},
    this.localInsertValues = const {},
    this.references = const [],
    this.datePairs = const {},
    this.governs = const {},
  });

  final List<String> keys;
  final Set<String> local;
  final Map<String, Object?> localInsertValues;
  final List<SyncReference> references;
  final Map<String, String> datePairs;
  final Map<String, List<String>> governs;
}

/// Builds [SyncSchema] once per database.
final _schemas = Expando<SyncSchema>('syncSchema');

SyncSchema syncSchemaOf(AppDatabase db) => _schemas[db] ??= SyncSchema.of(db);
