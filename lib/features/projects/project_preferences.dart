import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../settings/settings_controller.dart' show sharedPreferencesProvider;
import 'projects_controller.dart';

const _kOpenSections = 'projects_open_sections_v1';
const _kRecentPicks = 'project_picker_recent_v1';
const _kSortOrder = 'projects_sort_order_v1';
const _kFoldedAreas = 'projects_folded_areas_v1';
const _kSidebarFoldedAreas = 'sidebar_folded_areas_v1';

/// How many projects the picker's Recent group holds.
const projectPickerRecentLimit = 3;

/// The Projects page's history sections (On hold, Someday, Completed and
/// Dropped) the user has unfolded. Each is folded to one row until then;
/// the choice is kept across launches. Active and Area sections never fold.
class ProjectSectionFolds extends StateNotifier<Set<ProjectSectionKind>> {
  ProjectSectionFolds(this._prefs) : super(_read(_prefs));

  final SharedPreferences _prefs;

  static Set<ProjectSectionKind> _read(SharedPreferences prefs) {
    final names = prefs.getStringList(_kOpenSections) ?? const <String>[];
    return {
      for (final kind in ProjectSectionKind.values)
        if (kind.folds && names.contains(kind.name)) kind,
    };
  }

  /// Unfolds [kind] when [open], folds it otherwise.
  Future<void> setOpen(ProjectSectionKind kind, bool open) async {
    if (!kind.folds || state.contains(kind) == open) return;
    state = open ? {...state, kind} : ({...state}..remove(kind));
    await _prefs.setStringList(_kOpenSections, [
      for (final kind in ProjectSectionKind.values)
        if (state.contains(kind)) kind.name,
    ]);
  }
}

final projectSectionFoldsProvider =
    StateNotifierProvider<ProjectSectionFolds, Set<ProjectSectionKind>>(
      (ref) => ProjectSectionFolds(ref.watch(sharedPreferencesProvider)),
    );

/// How projects are ordered within their sections: by name unless the user
/// chose "Recently changed". Kept across launches.
class ProjectSortOrderPreference extends StateNotifier<ProjectSortOrder> {
  ProjectSortOrderPreference(this._prefs) : super(_read(_prefs));

  final SharedPreferences _prefs;

  static ProjectSortOrder _read(SharedPreferences prefs) {
    final name = prefs.getString(_kSortOrder);
    return ProjectSortOrder.values.firstWhere(
      (order) => order.name == name,
      orElse: () => ProjectSortOrder.name,
    );
  }

  Future<void> set(ProjectSortOrder order) async {
    if (state == order) return;
    state = order;
    await _prefs.setString(_kSortOrder, order.name);
  }
}

final projectSortOrderProvider =
    StateNotifierProvider<ProjectSortOrderPreference, ProjectSortOrder>(
      (ref) => ProjectSortOrderPreference(ref.watch(sharedPreferencesProvider)),
    );

/// The Area and Unfiled headings the user has folded on the Projects page,
/// by [ProjectSection.areaFoldKey]. Each is open until then; the choice is
/// kept across launches. A key may name an area since deleted; it is
/// harmless, as no section has it.
class ProjectAreaFolds extends StateNotifier<Set<String>> {
  ProjectAreaFolds(this._prefs)
    : super({...?_prefs.getStringList(_kFoldedAreas)});

  final SharedPreferences _prefs;

  /// Folds the heading saved under [key] when [folded], unfolds it
  /// otherwise.
  Future<void> setFolded(String key, bool folded) async {
    if (state.contains(key) == folded) return;
    state = folded ? {...state, key} : ({...state}..remove(key));
    await _prefs.setStringList(_kFoldedAreas, state.toList()..sort());
  }
}

final projectAreaFoldsProvider =
    StateNotifierProvider<ProjectAreaFolds, Set<String>>(
      (ref) => ProjectAreaFolds(ref.watch(sharedPreferencesProvider)),
    );

/// The desktop sidebar's folded area groups, by
/// [ProjectSection.areaFoldKey]: kept apart from the Projects page's, as
/// the sidebar is folded to stay short. Null until the user folds or
/// unfolds one, while the sidebar's default applies (see
/// `sidebarFoldedAreas`); from then on the saved set is the whole choice.
class SidebarAreaFolds extends StateNotifier<Set<String>?> {
  SidebarAreaFolds(this._prefs) : super(_read(_prefs));

  final SharedPreferences _prefs;

  static Set<String>? _read(SharedPreferences prefs) {
    final keys = prefs.getStringList(_kSidebarFoldedAreas);
    return keys == null ? null : {...keys};
  }

  /// Folds the group saved under [key] when [folded], unfolds it
  /// otherwise. The first choice starts from [current], the folds the
  /// sidebar showed by default, so the other groups stay as they were.
  Future<void> setFolded(
    String key,
    bool folded, {
    required Set<String> current,
  }) async {
    final base = state ?? current;
    final next = folded ? {...base, key} : ({...base}..remove(key));
    state = next;
    await _prefs.setStringList(_kSidebarFoldedAreas, next.toList()..sort());
  }
}

final sidebarAreaFoldsProvider =
    StateNotifierProvider<SidebarAreaFolds, Set<String>?>(
      (ref) => SidebarAreaFolds(ref.watch(sharedPreferencesProvider)),
    );

/// The projects most recently picked in the project picker, newest first.
/// Ids may name projects that have since been deleted or put aside; the
/// picker shows only those still offered.
class RecentProjectPicks extends StateNotifier<List<String>> {
  RecentProjectPicks(this._prefs)
    : super(_prefs.getStringList(_kRecentPicks) ?? const []);

  final SharedPreferences _prefs;

  /// Puts [id] first. A few more than the picker shows are kept, so the
  /// group stays full when a recent project is completed or deleted.
  Future<void> record(String id) async {
    final next = [
      id,
      ...state.where((other) => other != id),
    ].take(projectPickerRecentLimit * 2).toList();
    state = next;
    await _prefs.setStringList(_kRecentPicks, next);
  }
}

final recentProjectPicksProvider =
    StateNotifierProvider<RecentProjectPicks, List<String>>(
      (ref) => RecentProjectPicks(ref.watch(sharedPreferencesProvider)),
    );
