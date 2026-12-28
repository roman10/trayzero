import '../../domain/sync/hlc.dart';
import '../../domain/sync/sync_op.dart';
import '../db/database.dart';
import 'synced_schema.dart';

/// SQLite triggers that record every change to a synced table in
/// `sync_outbox` (ADR 0020). Every write path (repositories, restore,
/// importers, migrations, widgets) is covered without knowing about sync.
///
/// The triggers are generated from [SyncSchema], which follows the Drift
/// schema, and reinstalled whenever the generated SQL changes, so a column
/// added in a later schema version is captured without a hand-written
/// trigger. They record nothing until sync is turned on (or after leaving a
/// space, see `away_journal.dart`), and nothing while remote changes are
/// being applied. Each change is recorded with the time it was made
/// ([AppDatabase.captureClockSql]), which stamps it when it is sent.
const _prefix = 'sync_capture_';

/// While sync is on and not applying remote changes; and, with sync off,
/// while this device keeps the changes made since it left a space
/// (`sync_away`, ADR 0020 §9).
const _capturing =
    '(COALESCE((SELECT enabled = 1 AND applying = 0 FROM sync_state '
    'WHERE id = 1), EXISTS (SELECT 1 FROM sync_away)))';

/// SQL for SQLite's wall clock in Unix milliseconds. Plain SQLite, so it
/// works in every connection that writes the database, whatever opened it.
const wallClockMillisSql =
    "CAST(ROUND((julianday('now') - 2440587.5) * 86400000.0) AS INTEGER)";

/// Trigger name to `CREATE TRIGGER` statement, for every synced table.
/// [clockSql] is the SQL for the time a change is made.
Map<String, String> captureTriggerSql(
  SyncSchema schema, {
  String clockSql = wallClockMillisSql,
}) => {
  for (final table in schema.tables.values) ..._triggersFor(table, clockSql),
  if (schema.tables.containsKey('attachments'))
    '${_prefix}attachments_file_removed': _attachmentFileRemovedSql,
};

/// Not capture but its mirror image: an attachment row that applying another
/// device's changes removed (itself or by cascade) leaves its file behind,
/// which this device then deletes. Installed with the capture triggers.
const _attachmentFileRemovedSql =
    'CREATE TRIGGER ${_prefix}attachments_file_removed AFTER DELETE ON '
    'attachments WHEN OLD.path <> \'\' AND '
    '(SELECT applying = 1 FROM sync_state WHERE id = 1) BEGIN '
    'INSERT OR IGNORE INTO attachment_file_removals (path) '
    'VALUES (OLD.path); END';

Map<String, String> _triggersFor(SyncedTable t, String clockSql) {
  final name = '"${t.name}"';
  String log(String row, SyncOpKind kind, [String columns = 'NULL']) =>
      'INSERT INTO sync_outbox '
      '(table_name, row_id, kind, changed_columns, changed_at) '
      "VALUES ('${t.name}', ${t.rowIdSql(row)}, '${kind.name}', $columns, "
      '$clockSql);';
  final sameKey = t.keyColumns.map((c) => 'OLD."$c" IS NEW."$c"').join(' AND ');
  final values = [
    for (final c in t.syncedColumns)
      if (!t.keyColumns.contains(c)) c,
  ];
  return {
    '$_prefix${t.name}_insert':
        'CREATE TRIGGER $_prefix${t.name}_insert AFTER INSERT ON $name '
        'WHEN $_capturing BEGIN ${log('NEW', SyncOpKind.insert)} END',
    '$_prefix${t.name}_delete':
        'CREATE TRIGGER $_prefix${t.name}_delete AFTER DELETE ON $name '
        'WHEN $_capturing BEGIN ${log('OLD', SyncOpKind.delete)} END',
    // A changed key is a different row: the old one goes, the new one comes.
    '$_prefix${t.name}_rekey':
        'CREATE TRIGGER $_prefix${t.name}_rekey AFTER UPDATE ON $name '
        'WHEN $_capturing AND NOT ($sameKey) BEGIN '
        '${log('OLD', SyncOpKind.delete)} ${log('NEW', SyncOpKind.insert)} END',
    if (values.isNotEmpty)
      '$_prefix${t.name}_update':
          'CREATE TRIGGER $_prefix${t.name}_update AFTER UPDATE ON $name '
          'WHEN $_capturing AND $sameKey AND '
          '(${values.map((c) => 'OLD."$c" IS NOT NEW."$c"').join(' OR ')}) '
          'BEGIN ${log('NEW', SyncOpKind.update, _changedColumnsSql(values))} '
          'END',
  };
}

/// Comma-separated names of the [columns] that changed.
String _changedColumnsSql(List<String> columns) =>
    "rtrim(${columns.map((c) => "CASE WHEN OLD.\"$c\" IS NOT NEW.\"$c\" "
        "THEN '$c,' ELSE '' END").join(' || ')}, ',')";

/// Installs the capture triggers unless the installed ones already match.
/// Cheap when they do: one read of `sqlite_master`.
Future<void> installCaptureTriggers(AppDatabase db) async {
  final expected = captureTriggerSql(
    syncSchemaOf(db),
    clockSql: db.captureClockSql,
  );
  final rows = await db
      .customSelect(
        "SELECT name, sql FROM sqlite_master WHERE type = 'trigger' "
        "AND name LIKE '$_prefix%'",
      )
      .get();
  final installed = {
    for (final r in rows) r.read<String>('name'): r.read<String>('sql'),
  };
  final upToDate =
      installed.length == expected.length &&
      expected.entries.every((e) => installed[e.key] == e.value);
  if (upToDate) return;
  await db.transaction(() async {
    for (final name in installed.keys) {
      await db.customStatement('DROP TRIGGER IF EXISTS "$name"');
    }
    for (final sql in expected.values) {
      await db.customStatement(sql);
    }
  });
}

/// Removes the capture triggers, for a migration that rebuilds a table they
/// name; opening the database installs them again.
Future<void> dropCaptureTriggers(AppDatabase db) async {
  final rows = await db
      .customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'trigger' "
        "AND name LIKE '$_prefix%'",
      )
      .get();
  for (final r in rows) {
    await db.customStatement(
      'DROP TRIGGER IF EXISTS "${r.read<String>('name')}"',
    );
  }
}

/// The time by [AppDatabase.captureClockSql], in Unix milliseconds.
Future<int> captureClockMillis(AppDatabase db) async => (await db
        .customSelect('SELECT ${db.captureClockSql} AS now')
        .getSingle())
    .read<int>('now');

/// Records every existing synced row as inserted, so turning sync on sends
/// what the device already holds, as held from before sync
/// ([Hlc.heldBeforeSyncMillis]): a space it joins keeps its own copy of
/// every row it already holds or has deleted (ADR 0020 §9).
Future<void> enqueueAllRows(AppDatabase db) async {
  final held = Hlc.heldBeforeSyncMillis(await captureClockMillis(db));
  for (final t in syncSchemaOf(db).tables.values) {
    await db.customStatement(
      'INSERT INTO sync_outbox (table_name, row_id, kind, changed_at) '
      "SELECT '${t.name}', ${t.rowIdSql('"${t.name}"')}, "
      "'${SyncOpKind.insert.name}', $held FROM \"${t.name}\"",
    );
  }
}
