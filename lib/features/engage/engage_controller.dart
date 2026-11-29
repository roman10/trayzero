import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../application/providers.dart';
import '../../domain/effective_area.dart';
import '../../domain/entities/entities.dart';
import '../settings/settings_controller.dart';

/// Immutable filter selection for the Engage ("Do now") screen.
/// A `null` field means "no constraint on that dimension".
class EngageFilter {
  const EngageFilter({
    this.contextId,
    this.energy,
    this.maxTimeMinutes,
    this.tagId,
    this.area,
  });

  final String? contextId;

  /// Null includes all Areas. A null id inside the selection matches unassigned tasks.
  final ({String? id})? area;
  final Energy? energy;
  final int? maxTimeMinutes;

  /// One tag at a time (ADR 0010); null = any.
  final String? tagId;

  bool get isEmpty =>
      contextId == null &&
      energy == null &&
      maxTimeMinutes == null &&
      tagId == null &&
      area == null;

  EngageFilter withContext(String? id) => EngageFilter(
    contextId: id,
    energy: energy,
    maxTimeMinutes: maxTimeMinutes,
    tagId: tagId,
    area: area,
  );

  EngageFilter withEnergy(Energy? e) => EngageFilter(
    contextId: contextId,
    energy: e,
    maxTimeMinutes: maxTimeMinutes,
    tagId: tagId,
    area: area,
  );

  EngageFilter withMaxTime(int? minutes) => EngageFilter(
    contextId: contextId,
    energy: energy,
    maxTimeMinutes: minutes,
    tagId: tagId,
    area: area,
  );

  EngageFilter withTag(String? id) => EngageFilter(
    contextId: contextId,
    energy: energy,
    maxTimeMinutes: maxTimeMinutes,
    tagId: id,
    area: area,
  );

  EngageFilter withArea(({String? id})? selection) => EngageFilter(
    contextId: contextId,
    energy: energy,
    maxTimeMinutes: maxTimeMinutes,
    tagId: tagId,
    area: selection,
  );

  @override
  bool operator ==(Object other) =>
      other is EngageFilter &&
      other.contextId == contextId &&
      other.energy == energy &&
      other.maxTimeMinutes == maxTimeMinutes &&
      other.tagId == tagId &&
      other.area == area;

  @override
  int get hashCode =>
      Object.hash(contextId, energy, maxTimeMinutes, tagId, area);
}

/// Pure filter applied to the next-actions list. Kept free of Riverpod so it
/// is unit-testable in isolation. [itemTags] maps Item id → tag ids; it is
/// only read when a tag is selected. [projectAreas] supplies the project Area
/// for tasks without a direct assignment.
List<Item> applyEngageFilter(
  List<Item> items,
  EngageFilter f, {
  Map<String, List<String>> itemTags = const {},
  Map<String, String> projectAreas = const {},
}) {
  return items.where((i) {
    if (f.area != null && effectiveAreaId(i, projectAreas) != f.area?.id) {
      return false;
    }
    if (f.contextId != null && i.contextId != f.contextId) return false;
    if (f.tagId != null && !(itemTags[i.id]?.contains(f.tagId) ?? false)) {
      return false;
    }
    if (f.energy != null && i.energy != f.energy) return false;
    final maxTime = f.maxTimeMinutes;
    if (maxTime != null) {
      final t = i.timeEstimateMinutes;
      if (t == null || t > maxTime) return false;
    }
    return true;
  }).toList();
}

const _kEngageArea = 'engage_area_filter';

/// Stored in place of an Area id for "No area" (unassigned tasks).
const _kEngageNoArea = '__no_area__';

/// The Area filter is remembered across restarts; the other filters are
/// per-session. A null [_prefs] keeps everything in memory.
class EngageFilterController extends StateNotifier<EngageFilter> {
  EngageFilterController([this._prefs])
    : super(EngageFilter(area: _readArea(_prefs)));

  final SharedPreferences? _prefs;

  static ({String? id})? _readArea(SharedPreferences? prefs) {
    final saved = prefs?.getString(_kEngageArea);
    if (saved == null) return null;
    return (id: saved == _kEngageNoArea ? null : saved);
  }

  void setContext(String? id) => state = state.withContext(id);
  void setEnergy(Energy? e) => state = state.withEnergy(e);
  void setMaxTime(int? minutes) => state = state.withMaxTime(minutes);
  void setTag(String? id) => state = state.withTag(id);
  void setArea(({String? id})? selection) {
    state = state.withArea(selection);
    _saveArea(selection);
  }

  /// Clears the Area filter when its Area is not in [areas].
  void dropMissingArea(List<Area> areas) {
    final selected = state.area;
    if (selected == null) return;
    if (areas.isEmpty ||
        (selected.id != null && !areas.any((a) => a.id == selected.id))) {
      setArea(null);
    }
  }

  void clear() {
    state = const EngageFilter();
    _saveArea(null);
  }

  void _saveArea(({String? id})? selection) {
    final prefs = _prefs;
    if (prefs == null) return;
    if (selection == null) {
      prefs.remove(_kEngageArea);
    } else {
      prefs.setString(_kEngageArea, selection.id ?? _kEngageNoArea);
    }
  }
}

final engageFilterProvider =
    StateNotifierProvider<EngageFilterController, EngageFilter>((ref) {
      final controller = EngageFilterController(
        ref.watch(sharedPreferencesProvider),
      );
      // A deleted Area's saved filter clears itself.
      ref.listen(areasProvider, (_, next) {
        final areas = next.valueOrNull;
        if (areas != null) controller.dropMissingArea(areas);
      }, fireImmediately: true);
      return controller;
    });

/// The selected tag filter, or null when none is selected or the tag has
/// since been deleted (a deleted tag's filter clears itself).
final engageFilterTagProvider = Provider.autoDispose<Tag?>((ref) {
  final id = ref.watch(engageFilterProvider.select((f) => f.tagId));
  if (id == null) return null;
  final tags = ref.watch(tagsProvider).valueOrNull ?? const [];
  return tags.where((t) => t.id == id).firstOrNull;
});

/// Ignore filters whose context, Area or tag has since been deleted (a
/// restore can merge away a duplicate context, too).
final effectiveEngageFilterProvider = Provider.autoDispose<EngageFilter>((ref) {
  var filter = ref.watch(engageFilterProvider);
  if (filter.contextId != null) {
    final contexts = ref.watch(contextsProvider).valueOrNull;
    if (contexts?.any((c) => c.id == filter.contextId) == false) {
      filter = filter.withContext(null);
    }
  }
  if (filter.tagId != null) {
    final tags = ref.watch(tagsProvider).valueOrNull;
    if (tags?.any((t) => t.id == filter.tagId) == false) {
      filter = filter.withTag(null);
    }
  }
  if (filter.area != null) {
    final areas = ref.watch(areasProvider).valueOrNull;
    if (areas != null &&
        (areas.isEmpty ||
            (filter.area?.id != null &&
                !areas.any((a) => a.id == filter.area?.id)))) {
      filter = filter.withArea(null);
    }
  }
  return filter;
});

final filteredNextActionsProvider =
    Provider.autoDispose<AsyncValue<List<Item>>>((ref) {
      final actions = _filterActions(ref, ref.watch(nextActionsProvider));
      return ref.watch(actionPriorityModeProvider) ==
              ActionPriorityMode.highestFirst
          ? actions.whenData(highestPriorityFirst)
          : actions;
    });

final filteredUpcomingActionsProvider =
    Provider.autoDispose<AsyncValue<List<Item>>>(
      (ref) => _filterActions(ref, ref.watch(upcomingNextActionsProvider)),
    );

/// Queued steps the Do tab leaves out, counted only when they match the
/// active Do filters (the hint must not mention steps the filters would hide
/// anyway).
final hiddenQueuedStepCountProvider = Provider.autoDispose<int>(
  (ref) =>
      _filterActions(
        ref,
        ref.watch(hiddenQueuedStepsProvider),
      ).valueOrNull?.length ??
      0,
);

AsyncValue<List<Item>> _filterActions(Ref ref, AsyncValue<List<Item>> actions) {
  final filter = ref.watch(effectiveEngageFilterProvider);
  final itemTags = filter.tagId == null
      ? const <String, List<String>>{}
      : ref.watch(itemTagIdsProvider).valueOrNull ?? const {};
  final projectData = filter.area == null ? null : ref.watch(projectsProvider);
  if (projectData != null && !projectData.hasValue) {
    return projectData.whenData((_) => <Item>[]);
  }
  final projects = projectData?.valueOrNull ?? const <Project>[];
  final projectAreas = projectAreaIds(projects);
  return actions.whenData(
    (list) => applyEngageFilter(
      list,
      filter,
      itemTags: itemTags,
      projectAreas: projectAreas,
    ),
  );
}
