import 'entities/entities.dart';
import 'import/import_plan.dart' show normalizeContextName;

/// Whether naming a context [name] would clash with another of [contexts].
/// Names compare as importers and restore match them: ignoring case, extra
/// spaces and a leading `@` ([normalizeContextName]). While [editing] an
/// existing context, a name that already clashed may stay, so a context
/// from an older pair (e.g. `@Home` beside `@home`) can still change its
/// icon or color, but it may not become exactly the other's name.
bool isContextNameTaken(
  String name,
  Iterable<GtdContext> contexts, {
  GtdContext? editing,
}) {
  final key = normalizeContextName(name);
  if (key.isEmpty) return false;
  final others = contexts.where((c) => c.id != editing?.id);
  if (editing != null && normalizeContextName(editing.name) == key) {
    return others.any((c) => c.name.trim() == name.trim());
  }
  return others.any((c) => normalizeContextName(c.name) == key);
}

/// How [planDuplicateContextMerge] picks the context that survives.
enum DuplicateSurvivor {
  /// The context on the most Items, then the lowest sort order, then the
  /// lowest id: keeps the context the user evidently uses. For a merge that
  /// one device decides alone (an upgrade, a restore).
  mostUsed,

  /// The lowest id. Depends on nothing but the ids, so every synced device
  /// picks the same survivor even before it has seen every change
  /// (ADR 0020).
  lowestId,
}

/// Which [contexts] to merge away, mapped to the id of the context each one
/// merges into.
///
/// Through 1.0.10 a restore onto a fresh install kept the seeded contexts
/// beside the backup's, so each name was listed twice. Only names that are
/// exactly equal once trimmed are merged: every context picker shows just
/// the name, so such contexts cannot be told apart and nothing the user
/// meant is lost. Names that differ only in case or a leading `@` stay
/// separate, because the user could have meant them as different contexts.
///
/// Which context in each group survives is set by [survivor]. The survivor
/// keeps its own name, icon and color.
Map<String, String> planDuplicateContextMerge(
  Iterable<GtdContext> contexts,
  Map<String, int> itemCounts, {
  DuplicateSurvivor survivor = DuplicateSurvivor.mostUsed,
}) {
  final groups = <String, List<GtdContext>>{};
  for (final c in contexts) {
    (groups[c.name.trim()] ??= []).add(c);
  }
  int uses(GtdContext c) => itemCounts[c.id] ?? 0;
  final merges = <String, String>{};
  for (final group in groups.values) {
    if (group.length < 2) continue;
    group.sort((a, b) {
      if (survivor == DuplicateSurvivor.lowestId) return a.id.compareTo(b.id);
      final byUse = uses(b).compareTo(uses(a));
      if (byUse != 0) return byUse;
      final bySort = a.sortOrder.compareTo(b.sortOrder);
      return bySort != 0 ? bySort : a.id.compareTo(b.id);
    });
    for (final c in group.skip(1)) {
      merges[c.id] = group.first.id;
    }
  }
  return merges;
}

/// The context a typed [name] already stands for, or null when it would be a
/// new one. An exact (trimmed) name wins, so an older pair such as `@Home`
/// beside `@home` resolves to the one typed; otherwise names compare as
/// [isContextNameTaken] compares them.
GtdContext? findContextByName(String name, Iterable<GtdContext> contexts) {
  final trimmed = name.trim();
  for (final c in contexts) {
    if (c.name.trim() == trimmed) return c;
  }
  final key = normalizeContextName(name);
  if (key.isEmpty) return null;
  for (final c in contexts) {
    if (normalizeContextName(c.name) == key) return c;
  }
  return null;
}
