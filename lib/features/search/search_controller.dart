import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/search_text.dart';
import '../../domain/effective_area.dart';
import '../../domain/entities/entities.dart';

/// The status chips offered in the filter bar, in display order.
/// `done` is deliberately absent: completed items
/// are governed solely by [SearchFilter.includeCompleted], and `trashed` is
/// never searchable (excluded at the repository query layer).
const searchStatusChips = <ItemStatus>[
  ItemStatus.inbox,
  ItemStatus.nextAction,
  ItemStatus.waiting,
  ItemStatus.someday,
  ItemStatus.reference,
  ItemStatus.calendar,
];

/// The allow-set applied when no status chip is selected — i.e. an empty
/// [SearchFilter.statuses] means *all of these* (the no-op default), never
/// "match nothing". Original captures stay searchable alongside these lists.
const _activeSearchStatuses = {...searchStatusChips, ItemStatus.project};

/// Selects all contexts, items without a context, or one assigned context.
class SearchContextFilter {
  const SearchContextFilter.all() : id = null, isUnassigned = false;
  const SearchContextFilter.unassigned() : id = null, isUnassigned = true;
  const SearchContextFilter.assigned(String contextId)
    : id = contextId,
      isUnassigned = false;

  final String? id;
  final bool isUnassigned;

  bool get isAll => id == null && !isUnassigned;

  bool matches(String? contextId) => isAll || contextId == id;

  @override
  bool operator ==(Object other) =>
      other is SearchContextFilter &&
      other.id == id &&
      other.isUnassigned == isUnassigned;

  @override
  int get hashCode => Object.hash(id, isUnassigned);
}

/// Selects all Areas, tasks without an effective Area, or one Area. A task's
/// effective Area is its own, else its Project's (see `effectiveAreaId`).
class SearchAreaFilter {
  const SearchAreaFilter.all() : id = null, isUnassigned = false;
  const SearchAreaFilter.unassigned() : id = null, isUnassigned = true;
  const SearchAreaFilter.assigned(String areaId)
    : id = areaId,
      isUnassigned = false;

  final String? id;
  final bool isUnassigned;

  bool get isAll => id == null && !isUnassigned;

  bool matches(String? effectiveAreaId) => isAll || effectiveAreaId == id;

  @override
  bool operator ==(Object other) =>
      other is SearchAreaFilter &&
      other.id == id &&
      other.isUnassigned == isUnassigned;

  @override
  int get hashCode => Object.hash(id, isUnassigned);
}

/// Immutable, value-equal filter selection for the Search screen.
class SearchFilter {
  const SearchFilter({
    this.statuses = const {},
    this.includeCompleted = false,
    this.projectId,
    this.context = const SearchContextFilter.all(),
    this.area = const SearchAreaFilter.all(),
  });

  /// Multi-select status narrowing. **Empty means "all active statuses"**
  /// (the default and common case), not "match nothing".
  final Set<ItemStatus> statuses;

  /// When true, completed (`done`) items are also surfaced. `trashed` is
  /// never included regardless of this flag.
  final bool includeCompleted;

  /// `null` = any project.
  final String? projectId;

  final SearchContextFilter context;

  final SearchAreaFilter area;

  bool get isEmpty =>
      statuses.isEmpty &&
      !includeCompleted &&
      projectId == null &&
      context.isAll &&
      area.isAll;

  /// Number of active filter dimensions — drives the AppBar badge.
  int get activeCount =>
      (statuses.isEmpty ? 0 : 1) +
      (includeCompleted ? 1 : 0) +
      (projectId != null ? 1 : 0) +
      (context.isAll ? 0 : 1) +
      (area.isAll ? 0 : 1);

  SearchFilter withStatuses(Set<ItemStatus> s) => SearchFilter(
    statuses: s,
    includeCompleted: includeCompleted,
    projectId: projectId,
    context: context,
    area: area,
  );

  SearchFilter toggleStatus(ItemStatus s) {
    final next = {...statuses};
    if (!next.remove(s)) next.add(s);
    return withStatuses(next);
  }

  SearchFilter withIncludeCompleted(bool v) => SearchFilter(
    statuses: statuses,
    includeCompleted: v,
    projectId: projectId,
    context: context,
    area: area,
  );

  SearchFilter withProject(String? id) => SearchFilter(
    statuses: statuses,
    includeCompleted: includeCompleted,
    projectId: id,
    context: context,
    area: area,
  );

  SearchFilter withContext(SearchContextFilter selection) => SearchFilter(
    statuses: statuses,
    includeCompleted: includeCompleted,
    projectId: projectId,
    context: selection,
    area: area,
  );

  SearchFilter withArea(SearchAreaFilter selection) => SearchFilter(
    statuses: statuses,
    includeCompleted: includeCompleted,
    projectId: projectId,
    context: context,
    area: selection,
  );

  @override
  bool operator ==(Object other) =>
      other is SearchFilter &&
      setEquals(other.statuses, statuses) &&
      other.includeCompleted == includeCompleted &&
      other.projectId == projectId &&
      other.context == context &&
      other.area == area;

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(statuses),
    includeCompleted,
    projectId,
    context,
    area,
  );
}

/// Pure filter applied to raw search results. Riverpod-free so it is
/// unit-testable in isolation (mirrors `applyEngageFilter`).
///
/// Rules:
///  - `trashed` is always dropped (belt-and-braces; also excluded at the
///    repository query layer).
///  - `done` is surfaced *only* when [SearchFilter.includeCompleted] is
///    true — orthogonal to the status set.
///  - Any other status must be in the effective allow-set: the selected
///    [SearchFilter.statuses], or all active statuses when none selected.
///  - A selected project, context and Area each constrain the results. The
///    Area is the effective one; [projectAreas] maps Project id to Area id.
///  - In an unfiltered search, a matching Project represents its capture.
///  - Dimensions combine with AND.
List<Item> applySearchFilter(
  List<Item> items,
  SearchFilter f, {
  Map<String, String> projectAreas = const {},
  Set<String> matchingProjectIds = const {},
}) {
  final allowed = f.statuses.isEmpty ? _activeSearchStatuses : f.statuses;

  return items.where((i) {
    if (i.status == ItemStatus.trashed) return false;
    if (f.isEmpty &&
        i.status == ItemStatus.project &&
        matchingProjectIds.contains(i.projectId)) {
      return false;
    }

    if (i.status == ItemStatus.done) {
      if (!f.includeCompleted) return false;
    } else if (!allowed.contains(i.status)) {
      return false;
    }

    if (f.projectId != null && i.projectId != f.projectId) return false;
    if (!f.context.matches(i.contextId)) return false;
    return f.area.matches(effectiveAreaId(i, projectAreas));
  }).toList();
}

class SearchFilterController extends StateNotifier<SearchFilter> {
  SearchFilterController() : super(const SearchFilter());

  void toggleStatus(ItemStatus s) => state = state.toggleStatus(s);
  void setIncludeCompleted(bool v) => state = state.withIncludeCompleted(v);
  void setProject(String? id) => state = state.withProject(id);
  void setContext(SearchContextFilter selection) =>
      state = state.withContext(selection);
  void setArea(SearchAreaFilter selection) =>
      state = state.withArea(selection);
  void clear() => state = const SearchFilter();
}

/// The query string driving search, fed by the AppBar text field.
final searchQueryProvider = StateProvider.autoDispose<String>((ref) => '');

/// The effective query: null shows the typing hint, while an empty string
/// browses a selected project or context.
final effectiveSearchQueryProvider = Provider.autoDispose<String?>((ref) {
  final q = ref.watch(searchQueryProvider).trim();
  if (isSearchableQuery(q)) return q;
  final canBrowse = ref.watch(
    effectiveSearchFilterProvider.select(
      (filter) =>
          filter.projectId != null ||
          !filter.context.isAll ||
          !filter.area.isAll,
    ),
  );
  return q.isEmpty && canBrowse ? '' : null;
});

/// Raw DB results for a text query or a filter-only project or context search.
/// Trashed rows are already excluded by the repo.
///
/// Watched (not one-shot) so a mutation made while the search screen is
/// still mounted — e.g. deleting, editing, or completing an item via the
/// detail screen pushed on top of a result — is reflected on return
/// instead of showing a stale cached list.
final searchResultsProvider = StreamProvider.autoDispose<List<Item>>((ref) {
  final q = ref.watch(effectiveSearchQueryProvider);
  if (q == null) return Stream.value(const []);
  final items = ref.watch(itemRepositoryProvider);
  if (q.isEmpty) {
    final projectId = ref.watch(effectiveSearchFilterProvider.select((f) => f.projectId));
    final contextId = projectId == null
        ? ref.watch(effectiveSearchFilterProvider.select((f) => f.context.id))
        : null;
    // Browsing by Area alone spans every context; the Area is applied after.
    final anyContext =
        projectId == null &&
        ref.watch(
          effectiveSearchFilterProvider.select((f) => f.context.isAll && !f.area.isAll),
        );
    return items.watchSearchScope(
      projectId: projectId,
      contextId: contextId,
      anyContext: anyContext,
    );
  }
  // A query also matches tag names (ADR 0010). Selected as a joined string so
  // the query re-subscribes only when the set of matching tags changes, not
  // on every tag-list emission.
  final tagIds = ref.watch(
    tagsProvider.select(
      (tags) => tagIdsMatchingQuery(tags.valueOrNull ?? const [], q).join(' '),
    ),
  );
  // Each keystroke rebuilds this provider; wait out quick typing before
  // starting a full-table text scan. Results stay on screen meanwhile
  // (`skipLoadingOnReload`), and a newer keystroke cancels this one.
  return _afterTypingPause(
    () => items.watchSearch(
      q,
      tagIds: tagIds.isEmpty ? const [] : tagIds.split(' '),
    ),
  );
});

/// How long a text query must stay unchanged before it is searched.
const searchTypingPause = Duration(milliseconds: 150);

Stream<T> _afterTypingPause<T>(Stream<T> Function() open) async* {
  await Future<void>.delayed(searchTypingPause);
  yield* open();
}

/// Ids of [tags] whose name contains [query], folded like item search text
/// (case- and accent-insensitive).
List<String> tagIdsMatchingQuery(List<Tag> tags, String query) {
  final needle = normalizeForSearch(query.trim());
  if (needle.isEmpty) return const [];
  return [
    for (final t in tags)
      if (normalizeForSearch(t.name).contains(needle)) t.id,
  ];
}

/// Projects whose title contains [query], folded like item search text
/// (case- and accent-insensitive). Active Projects come first, then on hold,
/// someday, done and dropped, each kept in [projects] order.
List<Project> projectsMatchingQuery(List<Project> projects, String query) {
  final needle = normalizeForSearch(query.trim());
  if (needle.isEmpty) return const [];
  final matches = [
    for (final p in projects)
      if (normalizeForSearch(p.title).contains(needle)) p,
  ];
  return [
    for (final status in ProjectStatus.values)
      ...matches.where((p) => p.status == status),
  ];
}

/// Projects named by the text query, listed above the item results so a
/// Project can be found and opened from Search. Browsing by filters alone
/// lists none, nor does a search scoped to one Project. Of the other filters
/// only the Area applies, since a Project has one; the status and context
/// filters describe items and leave this list alone.
final searchProjectResultsProvider = Provider.autoDispose<List<Project>>((
  ref,
) {
  final query = ref.watch(effectiveSearchQueryProvider);
  if (query == null || query.isEmpty) return const [];
  final filter = ref.watch(effectiveSearchFilterProvider);
  if (filter.projectId != null) return const [];
  final projects = ref.watch(projectsProvider).valueOrNull ?? const <Project>[];
  return [
    for (final p in projectsMatchingQuery(projects, query))
      if (filter.area.matches(p.areaId)) p,
  ];
});

/// Filter state. Deliberately **not** autoDispose: filters are sticky
/// across navigation within a session (the badge/clear affordance keeps
/// their presence obvious and resettable).
final searchFilterProvider =
    StateNotifierProvider<SearchFilterController, SearchFilter>(
        (ref) => SearchFilterController());

/// The selection as applied: a context or Area that has since been deleted or
/// merged away (a restore or upgrade can merge duplicate contexts) counts as
/// "all", like Do's `effectiveEngageFilterProvider`, instead of listing nothing.
final effectiveSearchFilterProvider = Provider.autoDispose<SearchFilter>((ref) {
  final filter = ref.watch(searchFilterProvider);
  var context = filter.context;
  var area = filter.area;
  final contextId = context.id;
  if (contextId != null) {
    final contexts = ref.watch(contextsProvider).valueOrNull;
    if (contexts != null && !contexts.any((c) => c.id == contextId)) {
      context = const SearchContextFilter.all();
    }
  }
  final areaId = area.id;
  if (areaId != null) {
    final areas = ref.watch(areasProvider).valueOrNull;
    if (areas != null && !areas.any((a) => a.id == areaId)) {
      area = const SearchAreaFilter.all();
    }
  }
  return context == filter.context && area == filter.area
      ? filter
      : filter.withContext(context).withArea(area);
});

/// Read model the screen watches: raw results with the active filter
/// applied. Re-derives synchronously when *either* the results or the
/// filter change, so toggling a chip re-filters with no DB round-trip and
/// no need to retype.
final filteredSearchResultsProvider =
    Provider.autoDispose<AsyncValue<List<Item>>>((ref) {
  final results = ref.watch(searchResultsProvider);
  final filter = ref.watch(effectiveSearchFilterProvider);
  if (filter.area.isAll) {
    final matchingProjectIds = filter.isEmpty
        ? {for (final p in ref.watch(searchProjectResultsProvider)) p.id}
        : const <String>{};
    return results.whenData(
      (list) => applySearchFilter(
        list,
        filter,
        matchingProjectIds: matchingProjectIds,
      ),
    );
  }
  final projects = ref.watch(projectsProvider);
  if (!projects.hasValue) return const AsyncValue.loading();
  final projectAreas = projectAreaIds(projects.requireValue);
  return results.whenData(
    (list) => applySearchFilter(list, filter, projectAreas: projectAreas),
  );
});
