import 'package:flutter/foundation.dart';

import '../../domain/entities/entities.dart';

/// The rows of one list picked for a bulk action, and whether picking is on:
/// the Inbox everywhere, and the other lists on phones and tablets. Desktop
/// lists select through `ItemListSelection`.
///
/// The Inbox page owns one, so a selection survives the page changing
/// between its list and the desktop Clarify workbench as the window
/// resizes; the workbench at `/process` makes its own.
class ItemSelection extends ChangeNotifier {
  bool _active = false;
  final _ids = <String>{};

  /// Whether the rows show check circles and a click picks a row.
  bool get active => _active;

  /// The picked rows, in no order.
  Set<String> get ids => Set.unmodifiable(_ids);

  int get count => _ids.length;

  bool contains(String id) => _ids.contains(id);

  /// Starts picking, with [firstId] picked when given.
  void enter([String? firstId]) {
    _active = true;
    if (firstId != null) _ids.add(firstId);
    notifyListeners();
  }

  /// Starts picking with every row of [list] picked.
  void enterWith(List<Item> list) {
    _active = true;
    _ids
      ..clear()
      ..addAll(list.map((i) => i.id));
    notifyListeners();
  }

  void exit() {
    if (!_active && _ids.isEmpty) return;
    _active = false;
    _ids.clear();
    notifyListeners();
  }

  void toggle(String id) {
    if (!_ids.remove(id)) _ids.add(id);
    notifyListeners();
  }

  /// Picks every row of [list], or none when all are picked already.
  void toggleAll(List<Item> list) {
    if (allPicked(list)) {
      _ids.clear();
    } else {
      _ids
        ..clear()
        ..addAll(list.map((i) => i.id));
    }
    notifyListeners();
  }

  /// Whether every row of [list] is picked.
  bool allPicked(List<Item> list) => list.every((i) => _ids.contains(i.id));

  /// Drops picks for rows a filter now hides: only [list] shows.
  void keepOnly(List<Item> list) {
    final before = _ids.length;
    retain(list);
    if (_ids.length != before) notifyListeners();
  }

  /// Drops picks for rows that left the list, so the count and every bulk
  /// action stay in step with the list. Called while the list builds, so it
  /// does not notify.
  void retain(List<Item> list) {
    final ids = {for (final item in list) item.id};
    _ids.removeWhere((id) => !ids.contains(id));
  }

  /// The picked rows of [list], in its order.
  List<Item> pickedIn(List<Item> list) => [
    for (final item in list)
      if (_ids.contains(item.id)) item,
  ];
}
