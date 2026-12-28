import 'dart:collection';

/// One line of an Item's checklist (ADR 0037): a title and a tick, nothing
/// else. Something that needs its own date, context or person is an action,
/// and a checklist of those is a Project.
final class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.itemId,
    required this.title,
    this.done = false,
    this.sortOrder = 0,
  });

  final String id;
  final String itemId;
  final String title;
  final bool done;

  /// Position in the Item's checklist, ascending.
  final int sortOrder;

  ChecklistItem copyWith({String? title, bool? done, int? sortOrder}) =>
      ChecklistItem(
        id: id,
        itemId: itemId,
        title: title ?? this.title,
        done: done ?? this.done,
        sortOrder: sortOrder ?? this.sortOrder,
      );

  @override
  bool operator ==(Object other) =>
      other is ChecklistItem &&
      other.id == id &&
      other.itemId == itemId &&
      other.title == title &&
      other.done == done &&
      other.sortOrder == sortOrder;

  @override
  int get hashCode => Object.hash(id, itemId, title, done, sortOrder);
}

/// An Item's whole checklist, in order. Compares by content, so a card only
/// rebuilds when its own checklist changes.
final class Checklist extends ListBase<ChecklistItem> {
  Checklist(Iterable<ChecklistItem> items) : _items = List.unmodifiable(items);

  static final empty = Checklist(const []);

  final List<ChecklistItem> _items;

  int get doneCount => _items.where((i) => i.done).length;
  bool get allDone => _items.isNotEmpty && doneCount == _items.length;

  @override
  int get length => _items.length;
  @override
  set length(int _) => throw UnsupportedError('A Checklist is read-only');
  @override
  ChecklistItem operator [](int index) => _items[index];
  @override
  void operator []=(int _, ChecklistItem _) =>
      throw UnsupportedError('A Checklist is read-only');

  @override
  bool operator ==(Object other) {
    if (other is! Checklist || other.length != length) return false;
    for (var i = 0; i < length; i++) {
      if (other[i] != this[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(_items);
}
