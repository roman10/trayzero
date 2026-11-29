import '../data/repositories/item_repository.dart';
import '../domain/entities/entities.dart';
import 'save_item.dart';

/// Triages a surfaced item straight into Next Actions — the action offered
/// on a "Ready:" notification, where the deferred item has just become
/// available and the natural next move is to make it active work rather
/// than complete it.
///
/// Goes through [SaveItem] (not a raw status write) so the now-spent
/// "Ready:" reminder is reconciled away and the status/date invariant is
/// enforced. One-off items clear their defer. Repeating items retain their
/// elapsed anchor so activating a Ready item cannot silently end its series.
///
/// An item that also has a deadline (`dueAt`) is filed in Calendar instead:
/// a next action cannot carry a hard date, and this runs headless from a
/// notification button, so there is no sheet to ask the person whether to
/// drop it (compare `askAboutDeadlines`). Keeping the date and its Due:
/// reminder is the safe default; the item still becomes active work.
final class MoveItemToNextActions {
  MoveItemToNextActions({
    required ItemRepository items,
    required SaveItem saveItem,
  })  : _items = items,
        _saveItem = saveItem;

  final ItemRepository _items;
  final SaveItem _saveItem;

  Future<void> call(String id) async {
    final item = await _items.getById(id);
    if (item == null) return;
    await _saveItem(
      item.copyWith(
        status: item.dueAt == null
            ? ItemStatus.nextAction
            : ItemStatus.calendar,
        clearDeferUntil: item.recurrence == null,
      ),
    );
  }
}
