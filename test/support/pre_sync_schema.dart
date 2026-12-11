import 'package:sqlite3/sqlite3.dart';

/// Rewinds a database created at the current schema to before the sync
/// engine (schema v26): drops its capture triggers, which name columns that
/// older-schema fixtures go on to drop, and its tables.
void dropSyncEngine(Database raw) {
  final triggers = raw.select(
    "SELECT name FROM sqlite_master WHERE type = 'trigger' "
    "AND name LIKE 'sync_capture_%'",
  );
  for (final row in triggers) {
    raw.execute('DROP TRIGGER "${row['name']}"');
  }
  for (final table in [
    'sync_state',
    'sync_outbox',
    'sync_rows',
    'sync_log',
    'sync_peers',
    'sync_parked',
    'id_aliases',
  ]) {
    raw.execute('DROP TABLE IF EXISTS $table');
  }
}
