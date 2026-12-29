import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../engage/today_controller.dart';

/// The GTD lists in the desktop sidebar, top to bottom.
enum SidebarList {
  inbox,
  today,
  nextActions,
  calendar,
  waiting,
  projects,
  someday,
  reference,
}

/// Query parameters on `/do` that pick what Do shows. The router applies
/// them to the Do view and its context filter, then drops them from the
/// location (see `app/router.dart`).
const doViewQuery = 'view';
const doViewToday = 'today';
const doViewNextActions = 'next';
const doContextQuery = 'context';

/// Width of the desktop sidebar at 1x text until the user drags its edge,
/// and the room a window needs for it whatever width they chose.
const desktopSidebarWidth = 232.0;

/// How narrow and how wide the user can make the sidebar, at 1x text.
const desktopSidebarMinWidth = 200.0;
const desktopSidebarMaxWidth = 400.0;

/// The lists ⌘1–⌘8 open, in number order. The numbers never depend on the
/// Today setting: Today's ⌘6 does nothing while Today is off, and every other
/// list keeps its number. The macOS Go menu lists them all, in this order.
const sectionShortcutLists = [
  SidebarList.inbox,
  SidebarList.nextActions,
  SidebarList.calendar,
  SidebarList.waiting,
  SidebarList.projects,
  SidebarList.today,
  SidebarList.someday,
  SidebarList.reference,
];

/// The number key (1-based) that opens [list].
int sectionNumber(SidebarList list) => sectionShortcutLists.indexOf(list) + 1;

/// The sidebar's lists in order. Today is a row only while it is turned on.
List<SidebarList> sidebarLists({required bool todayEnabled}) => [
  for (final list in SidebarList.values)
    if (list != SidebarList.today || todayEnabled) list,
];

/// Where [list] opens. Today and Next actions are the two views of Do.
String sidebarListLocation(SidebarList list) => switch (list) {
  SidebarList.inbox => '/inbox',
  SidebarList.today => '/do?$doViewQuery=$doViewToday',
  SidebarList.nextActions => '/do?$doViewQuery=$doViewNextActions',
  SidebarList.calendar => '/calendar',
  SidebarList.waiting => '/waiting',
  SidebarList.projects => '/projects',
  SidebarList.someday => '/someday',
  SidebarList.reference => '/reference',
};

/// Next actions filtered to one context.
String contextLocation(String contextId) =>
    Uri(path: '/do', queryParameters: {doContextQuery: contextId}).toString();

String sidebarListLabel(AppLocalizations l, SidebarList list) => switch (list) {
  SidebarList.inbox => l.navInbox,
  SidebarList.today => l.doViewToday,
  SidebarList.nextActions => l.doViewNextActions,
  SidebarList.calendar => l.calendar,
  SidebarList.waiting => l.waitingFor,
  SidebarList.projects => l.navProjects,
  SidebarList.someday => l.somedayMaybe,
  SidebarList.reference => l.reference,
};

IconData sidebarListIcon(SidebarList list) => switch (list) {
  SidebarList.inbox => Icons.inbox_outlined,
  SidebarList.today => Icons.star_outline_rounded,
  SidebarList.nextActions => Icons.play_circle_outline,
  SidebarList.calendar => Icons.event_outlined,
  SidebarList.waiting => Icons.hourglass_top_outlined,
  SidebarList.projects => Icons.folder_outlined,
  SidebarList.someday => Icons.cloud_outlined,
  SidebarList.reference => Icons.bookmark_outline,
};

/// The list's GTD colour. Today has none of its own; it uses the accent, as
/// a Today star does.
Color sidebarListColor(BuildContext context, SidebarList list) {
  final gtd = context.gtd;
  return switch (list) {
    SidebarList.inbox => gtd.inbox,
    SidebarList.today => Theme.of(context).colorScheme.primary,
    SidebarList.nextActions => gtd.nextAction,
    SidebarList.calendar => gtd.calendar,
    SidebarList.waiting => gtd.waiting,
    SidebarList.projects => gtd.project,
    SidebarList.someday => gtd.someday,
    SidebarList.reference => gtd.reference,
  };
}

/// The sidebar row that shows where the window is.
@immutable
class SidebarSelection {
  const SidebarSelection._({
    this.list,
    this.contextId,
    this.projectId,
    this.review = false,
    this.settings = false,
  });

  const SidebarSelection.none() : this._();
  const SidebarSelection.list(SidebarList list) : this._(list: list);
  const SidebarSelection.context(String id) : this._(contextId: id);
  const SidebarSelection.project(String id) : this._(projectId: id);
  const SidebarSelection.review() : this._(review: true);
  const SidebarSelection.settings() : this._(settings: true);

  final SidebarList? list;
  final String? contextId;
  final String? projectId;
  final bool review;
  final bool settings;

  @override
  bool operator ==(Object other) =>
      other is SidebarSelection &&
      other.list == list &&
      other.contextId == contextId &&
      other.projectId == projectId &&
      other.review == review &&
      other.settings == settings;

  @override
  int get hashCode => Object.hash(list, contextId, projectId, review, settings);

  @override
  String toString() =>
      'SidebarSelection($list, $contextId, $projectId, $review, $settings)';
}

/// Where the page at a location sits in the app shell: the section it
/// belongs to, the project open, and how much of the window's navigation
/// stays beside it. See [shellPlace].
@immutable
class ShellPlace {
  const ShellPlace(
    this.section, {
    this.projectId,
    this.overSection = false,
    this.fullWindow = false,
  });

  /// The location of the section the page belongs to, as
  /// [sidebarSelection] and the rail read it: `/inbox` for an Inbox item,
  /// `/projects` for a project, `/review/weekly`, a Settings page's own path.
  final String section;

  /// The project open, on its own or beside one of its Items.
  final String? projectId;

  /// A page opened over a section (an Item, a project, Clarify, a Settings
  /// page) rather than a section's own page. Phones show these above the
  /// shell; a desktop window too small for the rail shows them without the
  /// bottom bar.
  final bool overSection;

  /// Onboarding, and the import begun from it, keep the window to
  /// themselves: no sidebar, rail or bottom bar.
  final bool fullWindow;

  @override
  bool operator ==(Object other) =>
      other is ShellPlace &&
      other.section == section &&
      other.projectId == projectId &&
      other.overSection == overSection &&
      other.fullWindow == fullWindow;

  @override
  int get hashCode => Object.hash(section, projectId, overSection, fullWindow);

  @override
  String toString() =>
      'ShellPlace($section, project: $projectId, '
      'overSection: $overSection, fullWindow: $fullWindow)';
}

/// The sections' own locations: the sidebar's lists, Review and Settings.
const _sectionPaths = {
  '/inbox',
  '/do',
  '/calendar',
  '/waiting',
  '/projects',
  '/someday',
  '/reference',
  '/review',
  '/settings',
};

/// What the shell shows around the page at [location], from the location
/// alone, so one shell can serve every page without the page telling it.
///
/// An Item opened beside a list belongs to that list's section (its route's
/// `workspace`), a project's Item to the project, an Item opened from the
/// weekly review to the review. Clarify belongs to the Inbox, the daily plan
/// to Today, the Review screen's Reference library to Reference.
ShellPlace shellPlace(String location) {
  final uri = Uri.parse(location);
  final path = uri.path;
  final query = uri.queryParameters;
  if (path == '/onboarding' || query['onboarding'] == '1') {
    return ShellPlace(path, overSection: true, fullWindow: true);
  }
  if (_sectionPaths.contains(path)) return ShellPlace(path);
  ShellPlace over(String section, {String? projectId}) =>
      ShellPlace(section, projectId: projectId, overSection: true);
  switch (uri.pathSegments) {
    // A section's own sub-pages: Reference's list, Capture over the Inbox.
    case [final section, _] when section == 'inbox' || section == 'reference':
      return ShellPlace('/$section');
    case ['item', _]:
      if (query['review'] == 'weekly') return over('/review/weekly');
      final project = query['project'];
      if (project != null && project.isNotEmpty) {
        return over('/projects', projectId: project);
      }
      return switch (query['workspace']) {
        final list? when list == 'search' || _sectionPaths.contains('/$list') =>
          over('/$list'),
        _ => over(path),
      };
    case ['project', final id]:
      return over('/projects', projectId: id);
    case ['review', 'reference', ...]:
      return over('/reference');
    case ['today', ...]:
      return over('/today');
  }
  return over(path);
}

/// Which row [location] (a [ShellPlace.section]) selects. Do is Today, a
/// context, or Next actions depending on its view and context filter; a
/// project open beside the Projects list selects its row.
SidebarSelection sidebarSelection(
  String location, {
  required DoView doView,
  String? contextFilter,
  String? projectId,
}) {
  final path = Uri.parse(location).path;
  bool at(String root) => path == root || path.startsWith('$root/');
  // Clarify works through the Inbox.
  if (at('/inbox') || at('/process')) {
    return const SidebarSelection.list(SidebarList.inbox);
  }
  // The daily plan plans Today.
  if (at('/today')) return const SidebarSelection.list(SidebarList.today);
  if (at('/do')) {
    if (doView == DoView.today) {
      return const SidebarSelection.list(SidebarList.today);
    }
    return contextFilter == null
        ? const SidebarSelection.list(SidebarList.nextActions)
        : SidebarSelection.context(contextFilter);
  }
  // Organize files loose actions into projects.
  if (at('/projects') || at('/organize')) {
    return projectId == null
        ? const SidebarSelection.list(SidebarList.projects)
        : SidebarSelection.project(projectId);
  }
  for (final list in const [
    SidebarList.calendar,
    SidebarList.waiting,
    SidebarList.someday,
    SidebarList.reference,
  ]) {
    if (at(sidebarListLocation(list))) return SidebarSelection.list(list);
  }
  if (at('/review')) return const SidebarSelection.review();
  if (at('/settings')) return const SidebarSelection.settings();
  return const SidebarSelection.none();
}
