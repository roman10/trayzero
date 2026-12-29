import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/platform_capabilities.dart';
import '../domain/import/import_plan.dart';
import '../domain/import/shared_project_text.dart';
import '../features/app_import/app_import_screen.dart';
import '../features/app_import/app_import_source_screen.dart';
import '../features/app_import/shared_import_screen.dart';
import '../features/areas/areas_screen.dart';
import '../application/sync/sync_providers.dart';
import '../domain/sync/lan_pairing_code.dart';
import '../features/calendar_sync/calendar_sync_screen.dart';
import '../features/sync/sync_screen.dart';
import '../features/capture/capture_sheet.dart';
import '../features/common/leave_guard.dart';
import '../features/common/window_title_bar.dart';
import '../features/contexts/contexts_screen.dart';
import '../features/engage/daily_plan_screen.dart';
import '../features/engage/engage_controller.dart';
import '../features/engage/engage_screen.dart';
import '../features/engage/today_controller.dart';
import '../features/inbox/inbox_screen.dart';
import '../features/item_edit/item_edit_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/process/process_inbox_screen.dart';
import '../features/projects/organize_actions_screen.dart';
import '../features/projects/project_detail_screen.dart';
import '../features/projects/projects_screen.dart';
import '../features/review/review_list_screen.dart';
import '../features/review/review_screen.dart';
import '../features/review/reference_library.dart';
import '../features/review/weekly_review_screen.dart';
import '../features/search/search_screen.dart';
import '../features/assistant/assistant_activity_screen.dart';
import '../features/assistant/assistant_settings_screen.dart';
import '../features/settings/settings_controller.dart';
import '../features/settings/about_screen.dart';
import '../features/settings/appearance_screen.dart';
import '../features/settings/backup_screen.dart';
import '../features/settings/restore_from_folder_screen.dart';
import '../features/settings/reminders_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/settings/support_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/shell/shell_destinations.dart';
import '../features/tags/agenda_screen.dart';
import '../features/tags/tags_screen.dart';
import 'item_workspace.dart';
import 'project_item_workspace.dart';
import 'project_workspace.dart';
import 'weekly_review_item_workspace.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final onboardingComplete = ref.watch(onboardingCompleteProvider);
  // Desktop keeps every page in the shell, beside the sidebar and bar it
  // builds once for the window (ADR 0022). Phones and tablets show a page
  // opened over a section full screen, above the shell and its tab bar.
  final desktop = isDesktop;
  final hasMacMenu = desktop && defaultTargetPlatform == TargetPlatform.macOS;
  final pages = _pageRoutes(ref, inShell: desktop);
  return GoRouter(
    navigatorKey: _rootKey,
    observers: [
      if (hasMacMenu) ...[_macRootRoutes, rootTitleBarDialogs],
    ],
    initialLocation: onboardingComplete ? '/inbox' : '/onboarding',
    routes: [
      if (!desktop) ...pages,
      GoRoute(
        path: '/capture',
        redirect: (_, state) =>
            state.uri.replace(path: '/inbox/capture').toString(),
      ),
      // A Project shared into the app as text (ADR 0017). The text travels
      // as `extra`; without it (e.g. a restored route) there is nothing to
      // preview.
      GoRoute(
        path: '/import/shared',
        name: 'shared-import',
        parentNavigatorKey: _rootKey,
        redirect: (_, state) =>
            state.extra is SharedProjectImport ? null : '/inbox',
        builder: (_, state) =>
            SharedImportScreen(shared: state.extra! as SharedProjectImport),
      ),
      ShellRoute(
        navigatorKey: _shellKey,
        observers: [
          if (hasMacMenu) ...[_macShellRoutes, shellTitleBarDialogs],
        ],
        // The root's observers tell what is over the whole window. Told of
        // the shell's pages too, they would take those for it.
        notifyRootObserver: false,
        // The shell reads what it shows (the selected sidebar row, the open
        // project) from the location, so one shell serves every page. Its
        // page keeps one key, so a router made again (when onboarding
        // finishes) updates the window's shell instead of building a
        // second one, with the same navigator, beside it.
        pageBuilder: (context, state, child) => MaterialPage<void>(
          key: _shellPageKey,
          restorationId: _shellPageKey.value,
          child: AppShell(location: state.uri.toString(), child: child),
        ),
        routes: [
          GoRoute(
            path: '/inbox',
            name: 'inbox',
            pageBuilder: (_, _) =>
                _noTransitionPage(const InboxScreen()),
            routes: [
              GoRoute(
                path: 'capture',
                name: 'capture',
                parentNavigatorKey: _rootKey,
                pageBuilder: (_, state) => CapturePage(
                  key: state.pageKey,
                  initialText: state.uri.queryParameters['text'],
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/do',
            name: 'do',
            redirect: (_, state) => _applyDoSelection(ref, state.uri),
            pageBuilder: (_, _) =>
                _noTransitionPage(const EngageScreen()),
          ),
          // Desktop pages for lists the Review screen holds as buckets. The
          // sidebar links to them; elsewhere they are part of Review.
          for (final list in ReviewList.values)
            GoRoute(
              path: reviewListPath(list),
              redirect: (_, _) => isDesktop ? null : '/review',
              pageBuilder: (_, state) => _noTransitionPage(
                ReviewListScreen(
                  list: list,
                  initialSection: state.uri.queryParameters['section'],
                ),
              ),
            ),
          GoRoute(
            path: '/reference',
            pageBuilder: (_, _) => _noTransitionPage(
              const ReferenceLibrary(basePath: referenceTabPath),
            ),
            routes: [
              GoRoute(
                path: 'list',
                builder: (_, state) => ReferenceLibrary(
                  basePath: referenceTabPath,
                  browseItems: true,
                  sectionId: state.uri.queryParameters['section'],
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/projects',
            name: 'projects',
            pageBuilder: (_, _) =>
                _noTransitionPage(const ProjectsScreen()),
          ),
          GoRoute(
            path: '/review',
            name: 'review',
            pageBuilder: (_, _) =>
                _noTransitionPage(const ReviewScreen()),
            routes: [
              // Someday / Maybe as a page of Review on phones and tablets,
              // opened from its bucket once it has sections (ADR 0025).
              // Desktop has its own page in the sidebar.
              GoRoute(
                path: 'someday',
                redirect: (_, state) => isDesktop
                    ? Uri(
                        path: reviewListPath(ReviewList.someday),
                        queryParameters: state.uri.queryParameters.isEmpty
                            ? null
                            : state.uri.queryParameters,
                      ).toString()
                    : null,
                builder: (_, state) => ReviewListScreen(
                  list: ReviewList.someday,
                  initialSection: state.uri.queryParameters['section'],
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/settings',
            name: 'settings',
            pageBuilder: (_, _) =>
                _noTransitionPage(const SettingsScreen()),
          ),
          if (desktop) ...pages,
        ],
      ),
    ],
  );
});

/// The pages opened over a section, defined once for both layouts.
///
/// [inShell] (desktop) puts them in the shell's navigator, beside the
/// sidebar and under its one bar, without a transition: moving between any
/// two pages then never builds the window's navigation again. Otherwise
/// (phones and tablets) each is a full-screen page on the root navigator,
/// above the shell's tab bar or rail.
List<RouteBase> _pageRoutes(Ref ref, {required bool inShell}) {
  GoRoute page(
    String path, {
    String? name,
    GoRouterRedirect? redirect,
    required Widget Function(GoRouterState state) build,
    Page<void> Function(GoRouterState state, Widget child)? fullScreenPage,
    List<RouteBase> routes = const [],
  }) => GoRoute(
    path: path,
    name: name,
    parentNavigatorKey: inShell ? null : _rootKey,
    redirect: redirect,
    pageBuilder: (_, state) {
      final child = build(state);
      if (inShell) {
        return _ShellPage(
          key: state.pageKey,
          name: state.name ?? state.path,
          arguments: _pageArguments(state),
          restorationId: state.pageKey.value,
          child: child,
        );
      }
      // Full-screen settings sit above the shell's tab bar. Paint the page
      // surface through the system insets without scrolling controls into them.
      final androidSettings =
          !kIsWeb &&
          defaultTargetPlatform == TargetPlatform.android &&
          path.startsWith('/settings/');
      final pageBody = androidSettings
          ? Builder(
              builder: (context) => ColoredBox(
                color: Theme.of(context).scaffoldBackgroundColor,
                child: SafeArea(top: false, child: child),
              ),
            )
          : child;
      return fullScreenPage?.call(state, pageBody) ??
          MaterialPage<void>(
            key: state.pageKey,
            name: state.name ?? state.path,
            arguments: _pageArguments(state),
            restorationId: state.pageKey.value,
            child: pageBody,
          );
    },
    routes: routes,
  );

  Page<void> liveBackground(
    GoRouterState state,
    Widget child, {
    required bool snapshotForeground,
  }) => _LiveBackgroundPage(
    key: state.pageKey,
    name: state.name ?? state.path,
    arguments: _pageArguments(state),
    restorationId: state.pageKey.value,
    snapshotForeground: snapshotForeground,
    child: child,
  );

  bool fromOnboarding(GoRouterState state) =>
      state.uri.queryParameters['onboarding'] == '1';

  return [
    // On desktop the shell shows onboarding, and the import begun from it,
    // on its own (see `ShellPlace.fullWindow`).
    page(
      '/onboarding',
      name: 'onboarding',
      build: (_) => const OnboardingScreen(),
    ),
    page(
      '/review/reference',
      build: (_) => const ReferenceLibrary(),
      routes: [
        page(
          'list',
          build: (state) => ReferenceLibrary(
            browseItems: true,
            sectionId: state.uri.queryParameters['section'],
          ),
        ),
      ],
    ),
    page(
      '/review/weekly',
      name: 'weekly-review',
      build: (_) => const WeeklyReviewScreen(),
    ),
    page(
      '/item/:id',
      name: 'item',
      build: (state) => _buildItemEditor(state, inShell: inShell),
      // Project actions and references can show stray pixels if the
      // incoming editor is snapshotted during the Android zoom.
      fullScreenPage: (state, child) => liveBackground(
        state,
        child,
        snapshotForeground:
            state.uri.queryParameters['project']?.isNotEmpty != true,
      ),
    ),
    page(
      '/process',
      name: 'process',
      build: (_) => const ProcessInboxScreen(),
      routes: [
        page(
          'project/:id',
          name: 'process-project-setup',
          build: (state) => ProjectDetailScreen(
            projectId: state.pathParameters['id']!,
            inboxSetup: true,
          ),
        ),
      ],
    ),
    page(
      '/today/plan',
      name: 'daily-plan',
      // Stale widgets, shortcuts, and App Intents can still ask for the
      // plan after Today is turned off; land on Do instead.
      redirect: (_, _) => ref.read(todayEnabledProvider) ? null : '/do',
      build: (_) => const DailyPlanScreen(),
    ),
    page('/search', name: 'search', build: (_) => const SearchScreen()),
    page(
      '/organize',
      name: 'organize',
      build: (_) => const OrganizeActionsScreen(),
    ),
    page(
      '/project/:id',
      name: 'project',
      build: (state) => _shellAround(
        state,
        ProjectWorkspace(
          projectId: state.pathParameters['id']!,
          initialScrollOffset: state.extra is double
              ? state.extra as double
              : 0,
        ),
        workspaceWidth: projectWorkspaceWidth,
        inShell: inShell,
      ),
    ),
    page(
      '/settings/projects',
      name: 'settings-projects',
      redirect: (_, _) => isDesktop ? null : '/projects',
      build: (_) => const ProjectsScreen(),
    ),
    page(
      '/settings/contexts',
      name: 'contexts',
      build: (_) => const ContextsScreen(),
    ),
    page('/settings/tags', name: 'tags', build: (_) => const TagsScreen()),
    page(
      '/agenda/:id',
      name: 'agenda',
      build: (state) => AgendaScreen(tagId: state.pathParameters['id']!),
    ),
    page(
      '/settings/areas',
      name: 'areas',
      build: (_) => const AreasScreen(),
    ),
    page(
      '/settings/calendar-sync',
      name: 'calendar-sync',
      redirect: (_, _) => isDesktop ? '/settings' : null,
      build: (_) => const CalendarSyncScreen(),
    ),
    page(
      '/settings/sync',
      name: 'sync',
      redirect: (_, _) => syncPreviewEnabled ? null : '/settings',
      build: (state) => SyncScreen(
        invitation: switch (state.extra) {
          final LanPairingCode invitation => invitation,
          _ => null,
        },
      ),
    ),
    page(
      '/settings/import',
      name: 'app-import',
      build: (state) =>
          AppImportScreen(fromOnboarding: fromOnboarding(state)),
    ),
    page(
      '/settings/import/:source',
      name: 'app-import-source',
      redirect: (_, state) =>
          ImportSourceApp.values.asNameMap()[state.pathParameters['source']] ==
              null
          ? '/settings/import'
          : null,
      build: (state) => AppImportSourceScreen(
        fromOnboarding: fromOnboarding(state),
        source: ImportSourceApp.values.byName(state.pathParameters['source']!),
      ),
    ),
    page(
      '/settings/appearance',
      name: 'appearance',
      build: (_) => const AppearanceScreen(),
      fullScreenPage: (state, child) =>
          liveBackground(state, child, snapshotForeground: false),
    ),
    page(
      '/settings/reminders',
      name: 'reminders',
      redirect: (_, _) => isDesktop ? '/settings' : null,
      build: (_) => const RemindersScreen(),
    ),
    page(
      '/settings/backup',
      name: 'backup',
      build: (_) => const BackupScreen(),
    ),
    page(
      '/settings/backup/restore',
      name: 'backup-restore',
      redirect: (_, state) {
        if (!isDesktop) return null;
        return fromOnboarding(state) ? '/onboarding' : '/settings/backup';
      },
      build: (state) =>
          RestoreFromFolderScreen(fromOnboarding: fromOnboarding(state)),
    ),
    page(
      '/settings/support',
      name: 'support',
      redirect: (_, _) => isDesktop ? '/settings' : null,
      build: (_) => const SupportScreen(),
    ),
    page(
      '/settings/about',
      name: 'about',
      build: (_) => const AboutScreen(),
    ),
    page(
      '/settings/assistants',
      name: 'assistants',
      build: (_) => const AssistantSettingsScreen(),
    ),
    page(
      '/settings/assistants/activity',
      name: 'assistantActivity',
      build: (_) => const AssistantActivityScreen(),
    ),
  ];
}

Map<String, String> _pageArguments(GoRouterState state) => {
  ...state.pathParameters,
  ...state.uri.queryParameters,
};

/// On phones and tablets a workspace opened over a section brings the rail
/// back beside it once the window has room for both (see
/// [AppShell.detailBodyWidth]). Desktop's one shell is already around it.
Widget _shellAround(
  GoRouterState state,
  Widget workspace, {
  required double workspaceWidth,
  required bool inShell,
}) => inShell
    ? workspace
    : AppShell(
        location: state.uri.toString(),
        detailBodyWidth: workspaceWidth,
        child: workspace,
      );

Widget _buildItemEditor(GoRouterState state, {required bool inShell}) {
  final id = state.pathParameters['id']!;
  if (state.uri.queryParameters['review'] == 'weekly') {
    return WeeklyReviewItemWorkspace(itemId: id);
  }
  final projectId = state.uri.queryParameters['project'];
  if (projectId != null && projectId.isNotEmpty) {
    return _shellAround(
      state,
      ProjectItemWorkspace(itemId: id, projectId: projectId),
      workspaceWidth: ProjectItemWorkspace.primaryWidth + itemEditorPaneWidth,
      inShell: inShell,
    );
  }
  final source = state.uri.queryParameters['workspace'];
  final reviewList = ReviewList.values.asNameMap()[source];
  if (reviewList != null && isDesktop) {
    final offset = state.extra is double ? state.extra as double : 0.0;
    return ItemWorkspace(
      itemId: id,
      queryParameters: {'workspace': reviewList.name},
      routeExtra: state.extra,
      minPrimaryWidth: 320,
      navigationLocation: reviewListPath(reviewList),
      primaryBuilder: (select, _) => ReviewListScreen(
        list: reviewList,
        onOpenItem: select,
        selectedItemId: id,
        initialScrollOffset: offset,
      ),
    );
  }
  if (source == 'inbox' ||
      source == 'do' ||
      source == 'search' ||
      source == 'reference') {
    final section = state.uri.queryParameters['section'];
    final offset = state.extra is double ? state.extra as double : 0.0;
    final primaryWidth = source == 'inbox' ? 240.0 : 320.0;
    final workspace = ItemWorkspace(
      itemId: id,
      queryParameters: {
        'workspace': source!,
        if (source == 'reference' && section != null) 'section': section,
      },
      routeExtra: state.extra,
      minPrimaryWidth: primaryWidth,
      navigationLocation: source == 'search' ? null : '/$source',
      primaryBuilder: (select, searchFocus) => switch (source) {
        'inbox' => InboxScreen(
          onOpenItem: select,
          selectedItemId: id,
          initialScrollOffset: offset,
        ),
        'do' => EngageScreen(
          onOpenItem: select,
          selectedItemId: id,
          initialScrollOffset: offset,
        ),
        'reference' => ReferenceLibrary(
          basePath: referenceTabPath,
          browseItems: section != null,
          sectionId: section,
          onOpenItem: select,
          selectedItemId: id,
          initialScrollOffset: offset,
        ),
        _ => SearchScreen(
          onOpenItem: select,
          selectedItemId: id,
          initialScrollOffset: offset,
          focusNode: searchFocus,
        ),
      },
    );
    // On a phone or tablet Search's workspace keeps the screen to itself.
    return source == 'search'
        ? workspace
        : _shellAround(
            state,
            workspace,
            workspaceWidth: primaryWidth + itemEditorPaneWidth,
            inShell: inShell,
          );
  }
  return ItemEditScreen(
    key: ValueKey(id),
    itemId: id,
    projectId: state.uri.queryParameters['referenceProject'],
  );
}

/// A page opened over a section in the desktop shell. It replaces the page
/// beneath at once, with no transition time, whatever the theme says; the
/// theme's transition still wraps it, so a page that arrives instantly
/// still gets the focus the theme hands it (see `AppTheme`).
class _ShellPage extends Page<void> {
  const _ShellPage({
    required this.child,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  });

  final Widget child;

  @override
  Route<void> createRoute(BuildContext context) => _ShellPageRoute(this);
}

class _ShellPageRoute extends PageRoute<void>
    with MaterialRouteTransitionMixin<void> {
  _ShellPageRoute(_ShellPage page) : super(settings: page);

  @override
  Widget buildContent(BuildContext context) =>
      (settings as _ShellPage).child;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Duration get reverseTransitionDuration => Duration.zero;
}

class _LiveBackgroundPage extends MaterialPage<void> {
  const _LiveBackgroundPage({
    required super.key,
    required super.name,
    required super.arguments,
    required super.restorationId,
    required super.child,
    this.snapshotForeground = true,
  });

  final bool snapshotForeground;

  @override
  Route<void> createRoute(BuildContext context) {
    return Theme.of(context).platform == TargetPlatform.android
        ? _LiveBackgroundRoute(this)
        : super.createRoute(context);
  }
}

class _LiveBackgroundRoute extends PageRoute<void>
    with MaterialRouteTransitionMixin<void> {
  _LiveBackgroundRoute(_LiveBackgroundPage page)
    : super(settings: page, allowSnapshotting: page.snapshotForeground);

  _LiveBackgroundPage get _page => settings as _LiveBackgroundPage;

  @override
  bool get maintainState => _page.maintainState;

  @override
  Widget buildContent(BuildContext context) => _page.child;

  // The page underneath uses this delegate and has its own snapshot setting.
  // Keep it live without changing how the incoming page paints.
  @override
  DelegatedTransitionBuilder? get delegatedTransition => _buildLiveTransition;

  static Widget? _buildLiveTransition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    bool _,
    Widget? child,
  ) {
    final theme = Theme.of(context);
    return theme.pageTransitionsTheme
        .delegatedTransition(theme.platform)
        ?.call(context, animation, secondaryAnimation, false, child);
  }
}

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final _shellKey = GlobalKey<NavigatorState>(debugLabel: 'shell');
const _shellPageKey = ValueKey<String>('shell');

final _macRootRoutes = _MacMenuRouteObserver();
final _macShellRoutes = _MacMenuRouteObserver();

/// macOS can send a menu command before Flutter has focused a page widget.
BuildContext? macMenuPageContext() {
  final rootContext = _macRootRoutes.pageContext;
  if (rootContext == null) return null;
  final shellContext = _shellKey.currentContext;
  if (shellContext != null &&
      identical(ModalRoute.of(shellContext), _macRootRoutes.topRoute)) {
    return _macShellRoutes.pageContext;
  }
  return rootContext;
}

class _MacMenuRouteObserver extends NavigatorObserver {
  Route<dynamic>? topRoute;

  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    this.topRoute = topRoute;
  }

  BuildContext? get pageContext {
    final route = topRoute;
    if (route is! PageRoute || !route.isCurrent || route.fullscreenDialog) {
      return null;
    }
    final context = route.subtreeContext;
    return context?.mounted == true ? context : null;
  }
}

/// A section's page in the shell: switching sections is instant, with no
/// animation for the old page to wait out.
Page<void> _noTransitionPage(Widget child) =>
    NoTransitionPage<void>(child: child);

/// Identifier for each bottom-nav tab. Used to look up its localized label
/// via [AppLocalizations] in the shell so the const [navTabs] table itself
/// stays free of locale-bound strings.
enum NavTabKey { inbox, doIt, projects, reference, review, more }

/// Mapping of bottom-nav indices ↔ root paths. [labelKey] picks the
/// localized label at render time (see `app_shell.dart`).
const navTabs =
    <({String path, NavTabKey labelKey, IconData icon, IconData filled})>[
  (
    path: '/inbox',
    labelKey: NavTabKey.inbox,
    icon: Icons.inbox_outlined,
    filled: Icons.inbox,
  ),
  (
    path: '/do',
    labelKey: NavTabKey.doIt,
    icon: Icons.play_arrow_outlined,
    filled: Icons.play_arrow,
  ),
  (
    path: '/projects',
    labelKey: NavTabKey.projects,
    icon: Icons.folder_outlined,
    filled: Icons.folder,
  ),
  (
    path: '/review',
    labelKey: NavTabKey.review,
    icon: Icons.refresh_outlined,
    filled: Icons.refresh,
  ),
  (
    path: '/settings',
    labelKey: NavTabKey.more,
    icon: Icons.tune_outlined,
    filled: Icons.tune,
  ),
];

const referenceTab = (
  path: '/reference',
  labelKey: NavTabKey.reference,
  icon: Icons.bookmark_outline,
  filled: Icons.bookmark,
);

/// The tabs the shell shows, in order. A pinned Reference tab takes the
/// Projects slot.
List<({String path, NavTabKey labelKey, IconData icon, IconData filled})>
shellTabs({required bool referencePinned}) => [
  for (final tab in navTabs)
    if (tab.labelKey == NavTabKey.projects && referencePinned)
      referenceTab
    else
      tab,
];

/// The self-contained shell tabs, derived from [navTabs] so the two can
/// never drift apart. Anything *not* in here is a detail route that lives
/// on top of a tab.
final _shellPaths = {
  for (final t in navTabs) t.path,
  referenceTab.path,
  for (final list in ReviewList.values) reviewListPath(list),
};

/// Whether [location] is one of the self-contained bottom-nav tabs (vs. a
/// detail route that sits on top of one). Compared by path, so a query
/// string (e.g. `/inbox?...`) does not change the answer.
bool isShellLocation(String location) =>
    _shellPaths.contains(Uri.parse(location).path);

enum DeepLinkNav { go, push }

/// One step of a deep-link navigation plan. Pure data so the policy is
/// unit-testable without a widget tree.
class DeepLinkStep {
  const DeepLinkStep.go(this.location) : kind = DeepLinkNav.go;
  const DeepLinkStep.push(this.location) : kind = DeepLinkNav.push;

  final DeepLinkNav kind;
  final String location;

  @override
  bool operator ==(Object other) =>
      other is DeepLinkStep &&
      other.kind == kind &&
      other.location == location;

  @override
  int get hashCode => Object.hash(kind, location);

  @override
  String toString() => 'DeepLinkStep.${kind.name}($location)';
}

/// How to open an external deep link so the destination always has a real
/// screen behind it.
///
/// Capture is a child of Inbox, so one navigation builds the entire stack
/// even if the widget link arrives before the first frame. Standalone detail
/// routes return to [anchor] when they pop. Without one, a More subpage
/// (`/settings/...`) returns to More, the weekly review wizard returns to the
/// Review tab, and anything else to Inbox. Because the plan starts with a
/// `go`, an already-open copy of the destination is replaced, never stacked.
List<DeepLinkStep> deepLinkPlan(String location, {String? anchor}) {
  final path = Uri.parse(location).path;
  if (isShellLocation(location) ||
      path == '/capture' ||
      path == '/inbox/capture') {
    return [DeepLinkStep.go(location)];
  }
  final base =
      anchor ??
      (path.startsWith('/settings/')
          ? '/settings'
          : path == '/review/weekly'
          ? '/review'
          : '/inbox');
  return [DeepLinkStep.go(base), DeepLinkStep.push(location)];
}

/// Executes [deepLinkPlan] for [location] on [router]. The single funnel
/// every notification / home-widget deep link and every place the shell's
/// navigation offers goes through.
///
/// The plan's `go` replaces the pages on screen without popping them, so it
/// first saves what they hold (see [readyToLeavePage]); a draft that cannot
/// be saved keeps the window where it is.
Future<void> openDeepLink(
  GoRouter router,
  String location, {
  String? anchor,
  Object? extra,
}) async {
  if (!await readyToLeavePage()) return;
  for (final step in deepLinkPlan(location, anchor: anchor)) {
    switch (step.kind) {
      case DeepLinkNav.go:
        router.go(
          step.location,
          extra: step.location == location ? extra : null,
        );
      case DeepLinkNav.push:
        unawaited(router.push<Object?>(step.location, extra: extra));
    }
  }
}

/// Opens a place the shell's navigation offers: a section replaces the
/// stack; a project (from the desktop sidebar) opens over Projects, as a tap
/// in the Projects list does, so a narrow window still has Back. Other pages
/// open over their usual section (see [deepLinkPlan]): the Weekly Review
/// over Review, a Settings page (the sidebar's sync status) over Settings.
Future<void> openShellDestination(GoRouter router, String location) =>
    openDeepLink(
      router,
      location,
      anchor: Uri.parse(location).path.startsWith('/project/')
          ? '/projects'
          : null,
    );

/// The desktop sidebar opens Today, Next actions or one context as `/do`
/// with a query (see `shell_destinations.dart`). Applies it to Do's view and
/// context filter, then drops it, so `/do` stays Do's one location.
String? _applyDoSelection(Ref ref, Uri uri) {
  final view = uri.queryParameters[doViewQuery];
  final contextId = uri.queryParameters[doContextQuery];
  if (view == null && contextId == null) return null;
  void apply() {
    final doView = ref.read(doViewProvider.notifier);
    final filter = ref.read(engageFilterProvider.notifier);
    if (contextId != null) {
      unawaited(doView.set(DoView.nextActions));
      filter.setContext(contextId);
    } else if (view == doViewToday) {
      unawaited(doView.set(DoView.today));
    } else {
      unawaited(doView.set(DoView.nextActions));
      filter.setContext(null);
    }
  }

  // The router can resolve a location while it builds (the first location,
  // a restored one), when providers must not change.
  if (SchedulerBinding.instance.schedulerPhase ==
      SchedulerPhase.persistentCallbacks) {
    scheduleMicrotask(apply);
  } else {
    apply();
  }
  return '/do';
}
