import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../application/current_time.dart';
import '../../application/providers.dart';
import '../../core/due_status.dart';
import '../../domain/effective_area.dart';
import '../../domain/entities/entities.dart';
import '../common/added_by_filter.dart';
import '../settings/settings_controller.dart';
import 'day_line_controller.dart';

/// Immutable filter selection for the Engage ("Do now") screen.
/// A `null` field means "no constraint on that dimension".
class EngageFilter {
  const EngageFilter({
    this.contextId,
    this.energy,
    this.maxTimeMinutes,
    this.tagId,
    this.area,
    this.addedBy = AddedByFilter.anyone,
    this.fitNextEvent = false,
    this.fitMinutes,
  });

  final String? contextId;

  /// Null includes all Areas. A null id inside the selection matches unassigned tasks.
  final ({String? id})? area;
  final Energy? energy;
  final int? maxTimeMinutes;

  /// One tag at a time (ADR 0010); null = any.
  final String? tagId;

  /// Whose next actions show. Late ones and those due today always do.
  final AddedByFilter addedBy;

  /// "Show what fits" on desktop's day line: only what fits before the next
  /// timed Calendar item today. The person's choice; it clears itself when
  /// the time filter changes or the filters are reset.
  final bool fitNextEvent;

  /// The window [fitNextEvent] resolves to right now, in minutes. Filled in
  /// by [effectiveEngageFilterProvider]; never set by a person. Null while
  /// [fitNextEvent] is off or no window is left.
  final int? fitMinutes;

  bool get isEmpty => contextId == null && isEmptyButContext;

  /// No filter is set but, perhaps, the context (see
  /// [EngageFilterController.clearKeepingContext]).
  bool get isEmptyButContext =>
      energy == null &&
      maxTimeMinutes == null &&
      tagId == null &&
      area == null &&
      addedBy.isAnyone &&
      !fitNextEvent;

  EngageFilter _copy({
    String? Function()? contextId,
    Energy? Function()? energy,
    int? Function()? maxTimeMinutes,
    String? Function()? tagId,
    ({String? id})? Function()? area,
    AddedByFilter? addedBy,
    bool? fitNextEvent,
    int? Function()? fitMinutes,
  }) => EngageFilter(
    contextId: contextId != null ? contextId() : this.contextId,
    energy: energy != null ? energy() : this.energy,
    maxTimeMinutes: maxTimeMinutes != null
        ? maxTimeMinutes()
        : this.maxTimeMinutes,
    tagId: tagId != null ? tagId() : this.tagId,
    area: area != null ? area() : this.area,
    addedBy: addedBy ?? this.addedBy,
    fitNextEvent: fitNextEvent ?? this.fitNextEvent,
    fitMinutes: fitMinutes != null ? fitMinutes() : this.fitMinutes,
  );

  EngageFilter withContext(String? id) => _copy(contextId: () => id);

  EngageFilter withEnergy(Energy? e) => _copy(energy: () => e);

  /// A time choice replaces "show what fits".
  EngageFilter withMaxTime(int? minutes) => _copy(
    maxTimeMinutes: () => minutes,
    fitNextEvent: false,
    fitMinutes: () => null,
  );

  EngageFilter withTag(String? id) => _copy(tagId: () => id);

  EngageFilter withArea(({String? id})? selection) =>
      _copy(area: () => selection);

  EngageFilter withAddedBy(AddedByFilter choice) => _copy(addedBy: choice);

  /// "Show what fits" replaces the time choice.
  EngageFilter withFitNextEvent(bool on) => _copy(
    fitNextEvent: on,
    fitMinutes: () => null,
    maxTimeMinutes: on ? () => null : null,
  );

  EngageFilter withFitMinutes(int? minutes) => _copy(fitMinutes: () => minutes);

  @override
  bool operator ==(Object other) =>
      other is EngageFilter &&
      other.contextId == contextId &&
      other.energy == energy &&
      other.maxTimeMinutes == maxTimeMinutes &&
      other.tagId == tagId &&
      other.area == area &&
      other.addedBy == addedBy &&
      other.fitNextEvent == fitNextEvent &&
      other.fitMinutes == fitMinutes;

  @override
  int get hashCode => Object.hash(
    contextId,
    energy,
    maxTimeMinutes,
    tagId,
    area,
    addedBy,
    fitNextEvent,
    fitMinutes,
  );
}

/// Pure filter applied to the next-actions list. Kept free of Riverpod so it
/// is unit-testable in isolation. [itemTags] maps Item id → tag ids; it is
/// only read when a tag is selected. [projectAreas] supplies the project Area
/// for tasks without a direct assignment. [now] keeps next actions that are
/// late or due today listed whoever added them.
List<Item> applyEngageFilter(
  List<Item> items,
  EngageFilter f, {
  Map<String, List<String>> itemTags = const {},
  Map<String, String> projectAreas = const {},
  DateTime? now,
}) {
  bool dueByToday(Item i) =>
      now != null &&
      i.dueAt != null &&
      dueStatusOf(i.dueAt!, now).phase != DuePhase.upcoming;
  return items.where((i) {
    if (f.area != null && effectiveAreaId(i, projectAreas) != f.area?.id) {
      return false;
    }
    if (f.contextId != null && i.contextId != f.contextId) return false;
    if (f.tagId != null && !(itemTags[i.id]?.contains(f.tagId) ?? false)) {
      return false;
    }
    if (f.energy != null && i.energy != f.energy) return false;
    if (!f.addedBy.matches(i.addedBy) && !dueByToday(i)) return false;
    // Items without an estimate never "fit" a time limit, whether the limit
    // is a "< 15m" choice or the window before the next Calendar item.
    for (final limit in [f.maxTimeMinutes, f.fitMinutes]) {
      if (limit == null) continue;
      final t = i.timeEstimateMinutes;
      if (t == null || t > limit) return false;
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

  /// Turns "show what fits before the next Calendar item" on or off. Turning
  /// it on clears the time choice.
  void setFitNextEvent(bool on) => state = state.withFitNextEvent(on);
  void setTag(String? id) => state = state.withTag(id);
  void setArea(({String? id})? selection) {
    state = state.withArea(selection);
    _saveArea(selection);
  }

  void setAddedBy(AddedByFilter choice) => state = state.withAddedBy(choice);

  /// Turns the "Added by" filter off once the page has nothing from
  /// [assistants] left for it to tell apart, so it does not come back on when
  /// their items do.
  void dropMissingAssistant(List<String> assistants) {
    final choice = state.addedBy.within(assistants);
    if (choice != state.addedBy) setAddedBy(choice);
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

  /// Clears every filter but the context. Beside the desktop sidebar the
  /// context is the page the person chose there, not a filter on it.
  void clearKeepingContext() {
    state = EngageFilter(contextId: state.contextId);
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
      // So does "Added by" once its assistants' next actions are gone, also
      // while another page is open. Next actions are only followed while the
      // filter is on.
      ProviderSubscription<AsyncValue<List<String>>>? assistants;
      final stop = controller.addListener((filter) {
        if (filter.addedBy.isAnyone) {
          assistants?.close();
          assistants = null;
          return;
        }
        assistants ??= ref.listen(engageAssistantsProvider, (_, next) {
          final names = next.valueOrNull;
          if (names == null) return;
          // The list can change while widgets build, when providers must not.
          Future.microtask(() {
            if (controller.mounted) controller.dropMissingAssistant(names);
          });
        });
      }, fireImmediately: false);
      ref.onDispose(stop);
      return controller;
    });

/// The AI assistants that added a next action the Do page lists, before its
/// filters: available or upcoming. The Calendar items above them do not
/// count, as no filter hides those. Empty hides the "Added by" filter.
final engageAssistantsProvider = Provider.autoDispose<AsyncValue<List<String>>>(
  (ref) {
    final available = ref.watch(nextActionsProvider);
    final upcoming = ref.watch(upcomingNextActionsProvider);
    return available.when(
      skipLoadingOnReload: true,
      data: (now) => upcoming.whenData(
        (later) => assistantsIn([
          for (final item in now) item.addedBy,
          for (final item in later) item.addedBy,
        ]),
      ),
      loading: () => const AsyncLoading(),
      error: AsyncError.new,
    );
  },
);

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
  if (!filter.addedBy.isAnyone) {
    final assistants = ref.watch(engageAssistantsProvider).valueOrNull;
    if (assistants != null) {
      filter = filter.withAddedBy(filter.addedBy.within(assistants));
    }
  }
  if (filter.fitNextEvent) {
    final window = ref.watch(dayHorizonProvider.select((h) => h.fitMinutes));
    // No window left (the event started, or none is left today): the
    // filter has nothing to fit, so it shows everything again, and the
    // choice is dropped so it cannot switch itself back on for a later event.
    if (window == null) {
      final notifier = ref.read(engageFilterProvider.notifier);
      Future.microtask(() {
        if (notifier.mounted) notifier.setFitNextEvent(false);
      });
    }
    filter = window == null
        ? filter.withFitNextEvent(false)
        : filter.withFitMinutes(window);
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
  final now = filter.addedBy.isAnyone ? null : ref.watch(currentTimeProvider);
  return actions.whenData(
    (list) => applyEngageFilter(
      list,
      filter,
      itemTags: itemTags,
      projectAreas: projectAreas,
      now: now,
    ),
  );
}
