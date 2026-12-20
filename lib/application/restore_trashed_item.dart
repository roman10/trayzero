import '../data/repositories/item_repository.dart';
import '../domain/entities/entities.dart';
import 'save_item.dart';

/// Undo for `TrashItem`: puts [snapshot] (the item as it was before it was
/// trashed) back and re-arms its reminders through [SaveItem].
///
/// Returns false, touching nothing, when the row is no longer trashed — it
/// was already restored, or purged — so a late or repeated Undo is harmless.
final class RestoreTrashedItem {
  RestoreTrashedItem({
    required ItemRepository items,
    required SaveItem saveItem,
  })  : _items = items,
        _saveItem = saveItem;

  final ItemRepository _items;
  final SaveItem _saveItem;

  Future<bool> call(Item snapshot) async {
    final restored = await writeMany([snapshot]);
    await reconcileReminders(restored);
    return restored.isNotEmpty;
  }

  /// Restores all of [snapshots] in one transaction, without their reminders.
  /// Returns the ids it restored, for [reconcileReminders] once this
  /// completes; the rest were no longer trashed.
  Future<List<String>> writeMany(List<Item> snapshots) =>
      _items.inTransaction(() async {
        final restored = <String>[];
        for (final snapshot in snapshots) {
          final row = await _items.getById(snapshot.id);
          if (row == null || row.status != ItemStatus.trashed) continue;
          await _saveItem.write(
            snapshot.copyWith(
              // Calendar sync may have removed the mirrored event while
              // trashed; keep its current bookkeeping rather than the
              // snapshot's.
              calendarEventId: row.calendarEventId,
              clearCalendarEventId: row.calendarEventId == null,
            ),
          );
          restored.add(snapshot.id);
        }
        // Trashing dropped Today focus (it cannot be held in trash); put it
        // back.
        await _items.setFocusedAt({
          for (final snapshot in snapshots)
            if (snapshot.focusedAt != null && restored.contains(snapshot.id))
              snapshot.id: snapshot.focusedAt,
        });
        return restored;
      });

  Future<void> reconcileReminders(List<String> restored) =>
      _saveItem.reconcileStored(restored);
}
