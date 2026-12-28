import '../db/database.dart';
import 'capture_triggers.dart';

/// The changes a device makes after leaving a sync space (ADR 0020 §9): kept
/// in `sync_outbox` while `sync_away` names the space it left, so joining
/// that space again with Merge sends them at the time they were made, and
/// they win where they are newer than the space's copy.
///
/// Kept this long after leaving, then given up: by then the other devices
/// have long moved on, and the device's data still merges as held before.
const awayJournalKeptFor = Duration(days: 180);

/// Gives up the changes kept since this device left a space, and stops
/// keeping them. Only while sync is off: with sync on, `sync_outbox` holds
/// changes waiting to sync. Runs inside the caller's transaction, if any.
Future<void> discardAwayJournal(AppDatabase db) => db.transaction(() async {
  final on = await db.customSelect(
    'SELECT EXISTS (SELECT 1 FROM sync_state) AS on_',
  ).getSingle();
  if (on.read<bool>('on_')) return;
  await db.delete(db.syncAway).go();
  await db.delete(db.syncOutbox).go();
});

/// [discardAwayJournal] once this device left its space more than
/// [awayJournalKeptFor] ago, by the capture clock. Only reads otherwise.
Future<void> expireAwayJournal(AppDatabase db) async {
  final away = await db.select(db.syncAway).getSingleOrNull();
  if (away == null) return;
  final now = await captureClockMillis(db);
  if (now - away.leftAt <= awayJournalKeptFor.inMilliseconds) return;
  await discardAwayJournal(db);
}
