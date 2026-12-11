import '../db/database.dart';
import 'sync_changes.dart';
import 'synced_schema.dart';

/// Removes everything this device holds in the synced tables, and what sync
/// knew about it, so the space's data can be loaded in its place (ADR 0020
/// §9, Replace this device's data).
///
/// Only the synced tables go. Device-local data stays: the calendar mirror
/// table, import history, attachment files on disk (rows removed here are
/// recorded for cleanup by the usual trigger, and files the space has are
/// fetched again), and everything outside the database. Widget receipts
/// refer to items with a cascading foreign key, so deleting the items would
/// drop them: [call] sets them aside and [restoreReceipts] puts back those
/// whose item exists after the space's data is loaded. (They are the only
/// device-local table with a foreign key into a synced one.)
///
/// Runs inside the caller's transaction with capture paused, so nothing
/// removed here is logged as this device's delete: the space must not learn
/// of it.
final class LocalDataEraser {
  LocalDataEraser(this._db) : _schema = syncSchemaOf(_db);

  final AppDatabase _db;
  final SyncSchema _schema;
  List<InboxWidgetReceiptRow> _receipts = const [];

  /// Whether the device holds data a person made: anything in a synced table
  /// other than contexts, which a new install is seeded with. What
  /// [SyncStore.holdsData] offers the choice on.
  static const seeded = {'contexts', 'id_aliases'};

  Future<void> call(SyncChanges changes) async {
    _receipts = await _db.select(_db.inboxWidgetReceipts).get();
    for (final table in _schema.tables.values) {
      final ids = await _db
          .customSelect(
            'SELECT ${table.rowIdSql('"${table.name}"')} AS id '
            'FROM "${table.name}"',
          )
          .get();
      if (ids.isEmpty) continue;
      await _db.customStatement('DELETE FROM "${table.name}"');
      for (final row in ids) {
        changes.removedRow(table.name, row.read<String>('id'));
      }
    }
    // What sync remembered of those rows, and of the space it left.
    await _db.delete(_db.syncRows).go();
    await _db.delete(_db.syncParked).go();
    await _db.delete(_db.syncPeers).go();
    await _db.delete(_db.syncOutbox).go();
    await _db.delete(_db.syncLog).go();
    await _db.delete(_db.syncBlobCandidates).go();
  }

  /// Puts back the receipts set aside by [call] whose item is still there.
  Future<void> restoreReceipts() async {
    if (_receipts.isEmpty) return;
    final present = {
      for (final r in await _db.customSelect('SELECT id FROM items').get())
        r.read<String>('id'),
    };
    await _db.batch(
      (b) => b.insertAllOnConflictUpdate(_db.inboxWidgetReceipts, [
        for (final r in _receipts)
          if (present.contains(r.itemId)) r,
      ]),
    );
    _receipts = const [];
  }
}
