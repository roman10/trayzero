/// Pure helpers for lists the user orders by dragging: a project's steps and
/// Today (ADR 0021).
library;

import '../../domain/entities/entities.dart';

/// Applies a `ReorderableListView` move to an id list. `newIndex` is the
/// destination index after the item at `oldIndex` is removed — matching the
/// `onReorderItem` callback contract introduced in Flutter 3.42 (the older
/// `onReorder` shifted `newIndex` by one when moving downward; that is now
/// the framework's job). Pure so it is unit-testable without a widget tree.
List<String> reorderedActionIds(List<String> ids, int oldIndex, int newIndex) {
  final next = [...ids];
  next.insert(newIndex, next.removeAt(oldIndex));
  return next;
}

/// Reorders [live] (DB order) to follow [pendingIds]. Ids in [pendingIds]
/// come first in that order; any live item not in it (e.g. just added
/// elsewhere) keeps its DB position at the end. Pure — the caller decides
/// when the pending override is no longer needed.
List<Item> applyManualOrder(List<Item> live, List<String>? pendingIds) {
  if (pendingIds == null) return live;
  final byId = {for (final i in live) i.id: i};
  final ordered = <Item>[];
  for (final id in pendingIds) {
    final it = byId.remove(id);
    if (it != null) ordered.add(it);
  }
  ordered.addAll(live.where((i) => byId.containsKey(i.id)));
  return ordered;
}
