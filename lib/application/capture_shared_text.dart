import '../core/clock.dart';
import '../core/id_generator.dart';
import '../data/repositories/item_repository.dart';
import '../domain/entities/entities.dart';

/// Saves text shared into Trayzero as one Inbox item, as-is: the first 120
/// characters become the title and longer text is kept whole in the notes.
/// Used by the share listener and by the shared-project preview's "Add as 1
/// Inbox item" (ADR 0017).
final class CaptureSharedText {
  CaptureSharedText({
    required ItemRepository items,
    required Clock clock,
    required IdGenerator ids,
  }) : _items = items,
       _clock = clock,
       _ids = ids;

  final ItemRepository _items;
  final Clock _clock;
  final IdGenerator _ids;

  /// Returns false when [shared] is blank and nothing was saved.
  Future<bool> call(String shared, {String? receipt}) async {
    final text = shared.trim();
    if (text.isEmpty) return false;
    // A share can be replayed if iOS closes the app before it acknowledges it.
    final id = receipt == null ? _ids.newId() : 'shared-text-$receipt';
    if (receipt != null && await _items.getById(id) != null) return true;
    final now = _clock.now();
    await _items.upsert(
      Item(
        id: id,
        title: sharedTextTitle(text),
        notes: text.length > 120 ? text : null,
        status: ItemStatus.inbox,
        createdAt: now,
        updatedAt: now,
      ),
    );
    return true;
  }
}

/// Leave room for the ellipsis without splitting a UTF-16 surrogate pair.
/// SQLite would otherwise replace the orphaned surrogate with U+FFFD.
String sharedTextTitle(String text) {
  if (text.length <= 120) return text;
  var end = 117;
  final unit = text.codeUnitAt(end - 1);
  if (unit >= 0xD800 && unit <= 0xDBFF) end--;
  return '${text.substring(0, end)}…';
}
