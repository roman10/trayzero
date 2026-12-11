import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../settings/settings_controller.dart' show sharedPreferencesProvider;
import 'projects_controller.dart';

const _kOpenSections = 'projects_open_sections_v1';
const _kRecentPicks = 'project_picker_recent_v1';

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
