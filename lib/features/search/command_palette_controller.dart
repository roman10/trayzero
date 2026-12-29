import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/appearance_preferences.dart';
import '../../core/search_text.dart';
import '../../domain/entities/entities.dart';
import '../projects/project_search.dart';
import '../../l10n/gen/app_localizations.dart';
import '../shell/shell_destinations.dart';
import 'search_controller.dart';

/// What choosing a command palette row does. The palette closes first; the
/// caller then runs the choice (see `runPaletteChoice`), so focus and the
/// route stack are settled when it acts.
sealed class PaletteChoice {
  const PaletteChoice();
}

/// Switch the window to a destination, saving an open editor first.
class PaletteGoTo extends PaletteChoice {
  const PaletteGoTo(this.location);
  final String location;
}

/// Focus the toolbar's capture field (the capture sheet where there is none).
class PaletteCapture extends PaletteChoice {
  const PaletteCapture();
}

/// The Process inbox flow.
class PaletteClarifyInbox extends PaletteChoice {
  const PaletteClarifyInbox();
}

/// Resume the unfinished Weekly Review, or start one.
class PaletteWeeklyReview extends PaletteChoice {
  const PaletteWeeklyReview();
}

class PaletteSyncNow extends PaletteChoice {
  const PaletteSyncNow();
}

/// Desktop "Check for updates" (Sparkle on macOS).
class PaletteCheckForUpdates extends PaletteChoice {
  const PaletteCheckForUpdates();
}

/// Shows or hides the key hints under desktop lists and in Clarify.
class PaletteToggleKeyHints extends PaletteChoice {
  const PaletteToggleKeyHints();
}

/// Makes text and icons one step bigger or smaller, or the default size.
class PaletteTextSize extends PaletteChoice {
  const PaletteTextSize(this.change);
  final TextSizeChange change;
}

class PaletteNewProject extends PaletteChoice {
  const PaletteNewProject();
}

class PaletteOpenProject extends PaletteChoice {
  const PaletteOpenProject(this.projectId);
  final String projectId;
}

class PaletteOpenItem extends PaletteChoice {
  const PaletteOpenItem(this.itemId);
  final String itemId;
}

class PaletteShowAllInSearch extends PaletteChoice {
  const PaletteShowAllInSearch(this.query);
  final String query;
}

/// What the "Selected item" rows do to the item selected in the desktop list
/// under the palette.
enum PaletteItemAction { moveToProject, setDueDate }

/// Runs [action] on [itemId], the item selected in the list under the
/// palette, with that list's own picker (see `ItemListRowActions`).
class PaletteSelectedItem extends PaletteChoice {
  const PaletteSelectedItem(this.itemId, this.action);
  final String itemId;
  final PaletteItemAction action;
}

enum PaletteGroup { selected, goTo, actions, projects, items }

/// How many rows of each group a search shows.
const paletteGroupCap = {
  PaletteGroup.selected: 2,
  PaletteGroup.goTo: 10,
  PaletteGroup.actions: 7,
  PaletteGroup.projects: 5,
  PaletteGroup.items: 8,
};

/// One selectable row.
@immutable
class PaletteEntry {
  const PaletteEntry({
    required this.group,
    required this.id,
    required this.label,
    required this.icon,
    required this.choice,
    this.list,
    this.trailing,
    this.shortcut,
    this.filterText,
    this.searchOnly = false,
  });

  final PaletteGroup group;

  /// Stable across rebuilds, so the highlight can follow a row.
  final String id;
  final String label;
  final IconData icon;
  final PaletteChoice choice;

  /// The sidebar list whose colour tints the icon.
  final SidebarList? list;

  /// A status or similar, shown muted at the row's end.
  final String? trailing;

  /// A key hint such as ⌘N, shown at the row's end.
  final String? shortcut;

  /// What a typed query is matched against; [label] when null.
  final String? filterText;

  /// Listed only for a query that matches it.
  final bool searchOnly;
}

/// The "Go to" rows: the sidebar's lists (Today only while it is on), the
/// Weekly Review and Settings.
List<PaletteEntry> paletteGoToEntries(
  AppLocalizations l, {
  required bool todayEnabled,
  required bool showSectionKeys,
}) {
  final lists = sidebarLists(todayEnabled: todayEnabled);
  return [
    for (final list in lists)
      PaletteEntry(
        group: PaletteGroup.goTo,
        id: 'go:${list.name}',
        label: sidebarListLabel(l, list),
        icon: sidebarListIcon(list),
        list: list,
        choice: PaletteGoTo(sidebarListLocation(list)),
        shortcut: showSectionKeys ? '⌘${sectionNumber(list)}' : null,
      ),
    PaletteEntry(
      group: PaletteGroup.goTo,
      id: 'go:review',
      label: l.weeklyReviewCardTitle,
      icon: Icons.refresh,
      choice: const PaletteGoTo('/review'),
    ),
    PaletteEntry(
      group: PaletteGroup.goTo,
      id: 'go:settings',
      label: l.settings,
      icon: Icons.settings_outlined,
      choice: const PaletteGoTo('/settings'),
      shortcut: showSectionKeys ? '⌘,' : null,
    ),
  ];
}

/// The "Actions" rows.
List<PaletteEntry> paletteActionEntries(
  AppLocalizations l, {
  required bool reviewInProgress,
  required bool canSync,
  required String? captureShortcut,
  bool canCheckForUpdates = false,
  bool keyHintsShown = true,
  int textSize = defaultTextSizePercent,
  String Function(TextSizeChange)? textSizeShortcut,
}) => [
  PaletteEntry(
    group: PaletteGroup.actions,
    id: 'act:capture',
    label: l.captureToInbox,
    icon: Icons.add,
    choice: const PaletteCapture(),
    shortcut: captureShortcut,
  ),
  PaletteEntry(
    group: PaletteGroup.actions,
    id: 'act:clarify',
    label: l.processInbox,
    icon: Icons.play_arrow_rounded,
    choice: const PaletteClarifyInbox(),
  ),
  PaletteEntry(
    group: PaletteGroup.actions,
    id: 'act:review',
    label: reviewInProgress
        ? l.weeklyReviewResume
        : l.commandPaletteStartReview,
    icon: Icons.refresh,
    choice: const PaletteWeeklyReview(),
  ),
  PaletteEntry(
    group: PaletteGroup.actions,
    id: 'act:new-project',
    label: l.newProject,
    icon: Icons.create_new_folder_outlined,
    choice: const PaletteNewProject(),
  ),
  if (canSync)
    PaletteEntry(
      group: PaletteGroup.actions,
      id: 'act:sync',
      label: l.syncNow,
      icon: Icons.sync,
      choice: const PaletteSyncNow(),
    ),
  if (canCheckForUpdates)
    PaletteEntry(
      group: PaletteGroup.actions,
      id: 'act:updates',
      label: l.updatesCheckNow,
      icon: Icons.system_update_alt_outlined,
      choice: const PaletteCheckForUpdates(),
    ),
  PaletteEntry(
    group: PaletteGroup.actions,
    id: 'act:key-hints',
    label: keyHintsShown ? l.hideKeyHints : l.showKeyHints,
    icon: Icons.keyboard_outlined,
    choice: const PaletteToggleKeyHints(),
  ),
  for (final (change, label, icon) in [
    (TextSizeChange.bigger, l.textSizeBigger, Icons.text_increase),
    (TextSizeChange.smaller, l.textSizeSmaller, Icons.text_decrease),
    (TextSizeChange.reset, l.textSizeDefault, Icons.format_size),
  ])
    if (textSizeAfter(textSize, change) != null)
      PaletteEntry(
        group: PaletteGroup.actions,
        id: 'act:text-size-${change.name}',
        label: label,
        icon: icon,
        choice: PaletteTextSize(change),
        shortcut: textSizeShortcut?.call(change),
        filterText: '$label, ${l.textSizeLabel}, ${l.textSizeSearchTerms}',
        searchOnly: true,
      ),
];

/// The "Selected item" rows for [itemId], for the actions [actions] holds
/// ("M" names the list's own key for moving).
List<PaletteEntry> paletteSelectedItemEntries(
  AppLocalizations l, {
  required String itemId,
  required Set<PaletteItemAction> actions,
}) => [
  if (actions.contains(PaletteItemAction.moveToProject))
    PaletteEntry(
      group: PaletteGroup.selected,
      id: 'selected:move',
      label: '${l.projectPickerTitle}…',
      icon: Icons.drive_file_move_outlined,
      choice: PaletteSelectedItem(itemId, PaletteItemAction.moveToProject),
      shortcut: 'M',
    ),
  if (actions.contains(PaletteItemAction.setDueDate))
    PaletteEntry(
      group: PaletteGroup.selected,
      id: 'selected:due',
      label: '${l.commandPaletteSetDueDate}…',
      icon: Icons.event_outlined,
      choice: PaletteSelectedItem(itemId, PaletteItemAction.setDueDate),
    ),
];

/// [entries] whose text contains [query], folded like item search (case- and
/// accent-insensitive). A blank query keeps all but the
/// [PaletteEntry.searchOnly] ones.
List<PaletteEntry> filterPaletteEntries(
  List<PaletteEntry> entries,
  String query,
) {
  final needle = normalizeForSearch(query.trim());
  if (needle.isEmpty) return entries.where((e) => !e.searchOnly).toList();
  return [
    for (final e in entries)
      if (normalizeForSearch(e.filterText ?? e.label).contains(needle)) e,
  ];
}

/// Projects whose title, outcome or Area matches [query]: the search
/// screen's matching and order (active first), for a query long enough to
/// search.
final paletteProjectResultsProvider = Provider.autoDispose
    .family<List<Project>, String>((ref, query) {
      final q = query.trim();
      if (!isSearchableQuery(q)) return const [];
      return projectsMatchingQuery(
        ref.watch(projectsProvider).valueOrNull ?? const [],
        q,
        areas: ref.watch(areasProvider).valueOrNull ?? const [],
      );
    });

typedef PaletteItemResults = ({List<Item> items, bool hasMore});

/// Item preview with the default Search filters and one extra row to detect
/// overflow. Empty until the query is long enough to search.
final paletteItemResultsProvider = StreamProvider.autoDispose
    .family<PaletteItemResults, String>((ref, query) {
      final q = query.trim();
      if (!isSearchableQuery(q)) {
        return Stream.value((items: const <Item>[], hasMore: false));
      }
      final tagIds = ref.watch(
        tagsProvider.select(
          (tags) =>
              tagIdsMatchingQuery(tags.valueOrNull ?? const [], q).join(' '),
        ),
      );
      final matchingProjects = {
        for (final p in ref.watch(paletteProjectResultsProvider(q))) p.id,
      };
      final cap = paletteGroupCap[PaletteGroup.items]!;
      return ref
          .watch(itemRepositoryProvider)
          .watchSearchPreview(
            q,
            limit: cap + 1,
            matchingProjectIds: matchingProjects,
            tagIds: tagIds.isEmpty ? const [] : tagIds.split(' '),
          )
          .map(
            (items) =>
                (items: items.take(cap).toList(), hasMore: items.length > cap),
          );
    });
