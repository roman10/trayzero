import '../data/repositories/item_repository.dart';
import '../domain/entities/entities.dart';
import 'save_item.dart';

/// Triages a surfaced item straight into Next Actions — the action offered
/// on a "Ready:" notification, where the deferred item has just become
/// available and the natural next move is to make it active work rather
/// than complete it.
///
/// Keeps the deadline and reconciles the spent Ready reminder. A Calendar
/// item retains its scheduled status. A repeating item retains its elapsed
/// start anchor so activating it cannot end the series.
final class MoveItemToNextActions {
  MoveItemToNextActions({
    required ItemRepository items,
    required SaveItem saveItem,
  }) : _items = items,
       _saveItem = saveItem;

  final ItemRepository _items;
  final SaveItem _saveItem;

  Future<void> call(String id) async {
    final item = await _items.getById(id);
    if (item == null) return;
    // A notification can outlive the item's state: never reopen a finished or
    // trashed item, and a project is not a next action.
    if (item.completedAt != null ||
        item.status == ItemStatus.done ||
        item.status == ItemStatus.trashed ||
        item.status == ItemStatus.project) {
      return;
    }
    await _saveItem(
      item.copyWith(
        status: item.status == ItemStatus.calendar
            ? ItemStatus.calendar
            : ItemStatus.nextAction,
        clearDeferUntil: item.recurrence == null,
      ),
    );
  }
}
