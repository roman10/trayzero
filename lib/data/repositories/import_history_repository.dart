import 'package:drift/drift.dart';

import '../../domain/import/import_plan.dart';
import '../db/database.dart';
import 'import_history.dart';

/// Successful imports on this device. Each batch is separate so undoing a
/// repeated import leaves the earlier import's warning intact.
class ImportHistoryRepository {
  ImportHistoryRepository(this._db);
  final AppDatabase _db;

  Future<bool> contains(String fingerprint) async =>
      await (_db.select(_db.importBatches)
            ..where((t) => t.fingerprint.equals(fingerprint))
            ..limit(1))
          .getSingleOrNull() !=
      null;

  /// Records batch [id]. [receipt] is an encoded [ImportHistory]; it is
  /// stored in the `mindwtr_receipt` SQL column, which predates other
  /// sources keeping one and keeps its name to avoid a schema change.
  Future<void> record(String id, String fingerprint, {String? receipt}) async {
    await _db
        .into(_db.importBatches)
        .insert(
          ImportBatchesCompanion.insert(
            id: id,
            fingerprint: fingerprint,
            receipt: Value(receipt),
          ),
        );
  }

  /// The newest batch from [source] that still has a receipt. Undoing it
  /// removes the row, so the import before it becomes the latest.
  Future<ImportBatchRow?> latestWithReceipt(ImportSourceApp source) async {
    // Read only each receipt's head to find its source; receipts can be big.
    final heads = await _db
        .customSelect(
          'SELECT id, substr(mindwtr_receipt, 1, ${ImportHistory.headLength}) '
          'AS head FROM import_batches WHERE mindwtr_receipt IS NOT NULL '
          'ORDER BY rowid DESC',
          readsFrom: {_db.importBatches},
        )
        .get();
    for (final row in heads) {
      if (ImportHistory.sourceOf(row.read<String>('head')) != source) continue;
      final id = row.read<String>('id');
      return (_db.select(
        _db.importBatches,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
    }
    return null;
  }

  Future<bool> isLatestWithReceipt(String id, ImportSourceApp source) async =>
      (await latestWithReceipt(source))?.id == id;

  Future<void> remove(String id) async {
    await (_db.delete(_db.importBatches)..where((t) => t.id.equals(id))).go();
  }
}
