import '../core/clock.dart';
import '../data/repositories/item_repository.dart';
import '../domain/entities/entities.dart';

/// Commits Items to Today, or removes them (ADR 0007). Returns each Item's
/// previous stamp so callers can offer Undo through [restore].
final class SetTodayFocus {
  SetTodayFocus({required this.items, required this.clock});
  final ItemRepository items;
  final Clock clock;

  Future<Map<String, DateTime?>> call(
    Iterable<Item> targets, {
    required bool focused,
  }) async {
    final now = clock.now();
    final previous = {for (final i in targets) i.id: i.focusedAt};
    // A fresh star joins the end of Today (ADR 0021); removing one keeps its
    // place unread, so Undo puts it back where it was.
    await items.setFocusedAt({
      for (final id in previous.keys) id: focused ? now : null,
    }, resetRank: focused);
    return previous;
  }

  Future<void> restore(Map<String, DateTime?> previous) =>
      items.setFocusedAt(previous);

  /// Saves the user's manual Today order (ADR 0021): [orderedIds] is the
  /// whole Today list, first to last.
  Future<void> reorder(List<String> orderedIds) =>
      items.setFocusRanks(orderedIds);
}
