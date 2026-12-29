import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show AppExitResponse;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/providers.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../core/desktop_window.dart';
import '../../core/platform_capabilities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../assistant/assistant_notices.dart';
import '../assistant/assistant_review_panel.dart';
import '../common/adaptive_workspace.dart';
import '../common/desktop_capture_scope.dart';
import '../common/update_notice.dart';
import '../common/window_title_bar.dart';
import '../engage/engage_controller.dart';
import '../engage/today_controller.dart';
import '../review/open_weekly_review.dart';
import '../settings/settings_controller.dart';
import 'desktop_sidebar.dart';
import 'desktop_toolbar.dart';
import 'resizable_sidebar.dart';
import 'shell_destinations.dart';

/// The localized label of a shell tab.
String navTabLabel(AppLocalizations l, NavTabKey key) {
  switch (key) {
    case NavTabKey.inbox:
      return l.navInbox;
    case NavTabKey.doIt:
      return l.navDo;
    case NavTabKey.reference:
      return l.reference;
    case NavTabKey.projects:
      return l.navProjects;
    case NavTabKey.review:
      return l.navReview;
    case NavTabKey.more:
      return isDesktop ? l.settings : l.navMore;
  }
}

/// Focuses the "Capture to Inbox" field of the desktop shell on the current
/// route. False when none is on screen: phones, tablets, and desktop windows
/// too small for the sidebar, where ⌘N opens the capture sheet instead.
bool focusDesktopCaptureField() {
  for (final shell in _AppShellState._desktopShells.reversed) {
    if (shell._focusCapture()) return true;
  }
  return false;
}

/// The page width the desktop navigation leaves room for, at 1x text: what
/// a list needs (see [AppShell]).
const _desktopPageWidth = 560.0;

/// The app's navigation around its pages.
///
/// Phones and tablets use a bottom bar or a side rail around a section's
/// page; a page opened over a section is full screen above it.
///
/// On desktop one shell holds every page for the life of the window, so
/// moving between pages never builds the navigation again (ADR 0022). What
/// it shows (the sidebar row, the rail's tab, whether the bottom bar shows)
/// comes from [location] alone (see [shellPlace]). The navigation depends
/// only on the window, the same on every page:
///
/// * the sidebar when the window has room for it beside a 560px page
///   (232 + 560 at 1x text, and at least 480 tall at any text size), where
///   the page's one bar (see `shellAppBar`) holds an always-visible capture field. The
///   user can make it wider or narrower (see [ShellPanes]), which never
///   changes when the window shows it;
/// * else the labelled rail beside a 560px page (184 + 560);
/// * else the compact rail, in a window at least 468 by 360;
/// * else no navigation: a section's page gets the bottom bar, a page over
///   a section keeps its Back.
///
/// A page that needs more room adapts inside what is left: a list and its
/// inspector become the editor alone, Clarify and the Weekly Review their
/// step-by-step pages.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({
    required this.child,
    required this.location,
    this.detailBodyWidth,
    super.key,
  });

  final Widget child;

  /// Where the window is: the location of the page in [child].
  final String location;

  /// Phones and tablets: a workspace opened over a section, full screen
  /// above it, brings the rail back beside it only when the window has room
  /// for the rail and this much content. Compact windows keep the page's
  /// Back.
  final double? detailBodyWidth;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  /// Mounted desktop shells, oldest first: one per window.
  static final _desktopShells = <_AppShellState>[];

  /// The capture fields in this shell's page bars. Desktop only.
  DesktopCaptureFields? _captureFields;

  /// Quitting would otherwise drop a typed capture draft silently, as it
  /// would in the capture sheet. Desktop only.
  AppLifecycleListener? _exitGuard;

  /// The discard question is open, so another quit only brings it forward.
  static bool _confirmingExit = false;

  /// Whether the last layout showed the sidebar, and so the capture field.
  bool _sidebarShown = false;

  @override
  void initState() {
    super.initState();
    if (isDesktop) {
      _captureFields = DesktopCaptureFields();
      _exitGuard = AppLifecycleListener(onExitRequested: _onExitRequested);
      _desktopShells.add(this);
    }
  }

  @override
  void dispose() {
    _desktopShells.remove(this);
    _exitGuard?.dispose();
    super.dispose();
  }

  bool _focusCapture() {
    if (!mounted || !_sidebarShown) return false;
    if (ModalRoute.of(context)?.isCurrent == false) return false;
    // A bar too narrow for the field shows a button instead.
    final field = _captureFields?.current;
    if (field == null) return false;
    field.requestFocus();
    return true;
  }

  /// The draft is the app's, so the newest shell asks once for all.
  Future<AppExitResponse> _onExitRequested() async {
    final draft = ref.read(desktopCaptureDraftProvider).controller;
    if (!mounted || _desktopShells.last != this || draft.text.trim().isEmpty) {
      return AppExitResponse.exit;
    }
    // The window may be hidden (menu-bar icon): the question must be seen.
    unawaited(raiseMainWindow());
    if (_confirmingExit || !mounted) return AppExitResponse.cancel;
    _confirmingExit = true;
    final bool? discard;
    try {
      discard = await _askDiscard();
    } finally {
      _confirmingExit = false;
    }
    if (discard != true && mounted) _focusCapture();
    return discard == true ? AppExitResponse.exit : AppExitResponse.cancel;
  }

  Future<bool?> _askDiscard() {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final l = AppLocalizations.of(dialogContext);
        return AlertDialog(
          title: Text(l.discardCaptureTitle),
          content: Text(l.discardCaptureBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l.keepEditing),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(dialogContext).colorScheme.error,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l.discard),
            ),
          ],
        );
      },
    );
  }

  /// Opens a place the sidebar, rail or bottom bar offers. Compared with
  /// the real location, so a list's row opens the list from an Item open
  /// beside it, as from anywhere else; the pages it replaces save first
  /// (see [openShellDestination]).
  void _navigate(String target) {
    final location = widget.location;
    if (target == location) return;
    final router = GoRouter.of(context);
    if (target == '/review/weekly' &&
        widget.detailBodyWidth == null &&
        !shellPlace(location).overSection) {
      // Above a section's page, so finishing returns to it with a
      // confirmation.
      unawaited(openWeeklyReview(context, ref));
    } else {
      unawaited(openShellDestination(router, target));
    }
  }

  @override
  Widget build(BuildContext context) {
    final location = widget.location;
    final place = shellPlace(location);
    final detailBodyWidth = widget.detailBodyWidth;
    final child = widget.child;
    final referencePinned = ref.watch(referenceTabEnabledProvider);
    final tabs = shellTabs(referencePinned: referencePinned);
    final activePath = switch (place.section) {
      '/projects' when referencePinned => '/settings',
      '/reference' when !referencePinned => '/review',
      // The Review lists that have their own desktop page.
      '/calendar' || '/waiting' || '/someday' => '/review',
      '/today' => '/do',
      '/organize' => '/projects',
      final section => section,
    };
    final index = tabs.indexWhere((tab) => activePath.startsWith(tab.path));
    final inboxCount = ref.watch(inboxCountProvider).valueOrNull ?? 0;
    final l = AppLocalizations.of(context);
    final selection = isDesktop
        ? sidebarSelection(
            place.section,
            doView: ref.watch(effectiveDoViewProvider),
            contextFilter: ref.watch(
              engageFilterProvider.select((f) => f.contextId),
            ),
            projectId: place.projectId,
          )
        : const SidebarSelection.none();
    void select(int i) => _navigate(tabs[i].path);

    return LayoutBuilder(
      builder: (context, constraints) {
        final desktop = isDesktop;
        final baseRailWidth = desktop ? 72.0 : 80.0;
        // The compact panel leaves room around its icon target so the rail's
        // label transition fits while the window shrinks.
        final railDestinationWidth = desktop ? 64.0 : baseRailWidth;
        const sidebarWidth = 184.0;
        const labelPadding = 8.0;
        final scale = math.max(
          1.0,
          MediaQuery.textScalerOf(context).scale(14) / 14,
        );
        // Onboarding keeps the window to itself.
        final navigation = !(desktop && place.fullWindow);
        // Desktop measures every page alike, so moving between pages never
        // swaps the sidebar for the rail (see the class comment).
        final detailWidth = desktop
            ? _desktopPageWidth
            : detailBodyWidth ?? _desktopPageWidth;
        final sidebar =
            desktop &&
            navigation &&
            hasNavigationRailRoom(
              context,
              constraints,
              railWidth: desktopSidebarWidth,
              detailWidth: detailWidth,
              // Large text scrolls in it rather than hiding it.
              scaleHeight: false,
            );
        _sidebarShown = sidebar;
        final extended =
            desktop &&
            navigation &&
            !sidebar &&
            hasNavigationRailRoom(
              context,
              constraints,
              railWidth: sidebarWidth,
              detailWidth: detailWidth,
            );
        final railWidth = (extended ? sidebarWidth : baseRailWidth) * scale;
        // A compact desktop rail stays visible without room for two panes;
        // the page beside it shows one.
        final compactDesktopRail =
            desktop &&
            constraints.maxWidth >= (baseRailWidth + 396) * scale &&
            constraints.maxHeight >= 360 * scale;
        final rail =
            navigation &&
            !sidebar &&
            (extended ||
                compactDesktopRail ||
                hasNavigationRailRoom(
                  context,
                  constraints,
                  railWidth: baseRailWidth,
                  detailWidth: detailWidth,
                ));
        final railInset = rail ? railWidth : 0.0;
        // What is left beside the page, by the same sum as the check above.
        final maxSidebarWidth =
            ((constraints.maxWidth -
                            MediaQuery.paddingOf(context).horizontal -
                            1) /
                        scale -
                    _desktopPageWidth)
                .clamp(desktopSidebarWidth, desktopSidebarMaxWidth);
        final keyboard = MediaQuery.viewInsetsOf(context).bottom;
        // Each page draws its own bar (see `shellAppBar`), with the capture
        // field while the sidebar shows. The scope stays while the window is
        // too small, so the page keeps its place in the tree; the draft is
        // the app's, so it survives resizing.
        final page = desktop
            ? DesktopShellScope(
                active: sidebar,
                selection: selection,
                fields: _captureFields!,
                child: FocusTraversalGroup(
                  policy: desktopPageTraversalPolicy,
                  child: ScrollConfiguration(
                    behavior: DesktopScrollTabGroups(
                      ScrollConfiguration.of(context),
                    ),
                    child: child,
                  ),
                ),
              )
            : child;
        final body = SafeArea(
          top: false,
          // The bottom tab bar normally reserves this inset for the page.
          // A rail leaves the page beside it exposed to system navigation.
          bottom:
              rail &&
              !kIsWeb &&
              defaultTargetPlatform == TargetPlatform.android,
          child: ShellPanes(
            scale: scale,
            railInset: railInset,
            maxSidebarWidth: maxSidebarWidth,
            // Pages are nested under the navigation Scaffold below. Scope
            // their floating feedback to the page's own FAB; on desktop
            // every page shares this messenger, so an Undo outlives the
            // page that offered it. A phone or tablet workspace over a
            // section has no outer Scaffold and shares the root
            // messenger with its route-level save/error callbacks.
            page: detailBodyWidth == null
                ? ScaffoldMessenger(
                    // Changes an assistant wants to make show beside any
                    // page, and their Undo in the page (ADR 0023 §5).
                    // The update notice shows over any page, too.
                    child: desktop
                        ? TitleBarPart(
                            // Even the narrowest sidebar is wider
                            // than the traffic lights.
                            start: sidebar
                                ? desktopSidebarMinWidth * scale
                                : railInset,
                            dialogs: shellTitleBarDialogs,
                            child: UpdateNoticeHost(
                              child: AssistantNotices(
                                child: AssistantReviewPane(child: page),
                              ),
                            ),
                          )
                        : page,
                  )
                : page,
            // Painted after the nested Navigator so its route semantics
            // cannot hide the shell destinations from accessibility.
            rail: PositionedDirectional(
              start: 0,
              top: 0,
              bottom: rail ? math.min(keyboard, constraints.maxHeight) : 0,
              width: railWidth,
              child: Offstage(
                offstage: !rail,
                child: ExcludeFocus(
                  excluding: !rail,
                  child: TitleBarNavigation(
                    color: DesktopColors.of(context).sidebar,
                    child: SafeArea(
                      child: NavigationRail(
                        backgroundColor: desktop
                            ? DesktopColors.of(context).sidebar
                            : null,
                        minWidth: railDestinationWidth * scale,
                        minExtendedWidth: desktop ? sidebarWidth * scale : null,
                        extended: extended,
                        labelType: desktop
                            ? NavigationRailLabelType.none
                            : NavigationRailLabelType.all,
                        scrollable: true,
                        selectedIndex: index < 0 ? 0 : index,
                        onDestinationSelected: select,
                        destinations: [
                          for (var i = 0; i < tabs.length; i++)
                            NavigationRailDestination(
                              padding: desktop
                                  ? null
                                  : const EdgeInsets.symmetric(
                                      horizontal: labelPadding,
                                    ),
                              icon: _RailIcon(
                                icon: tabs[i].icon,
                                badge: i == 0 && inboxCount > 0
                                    ? inboxCount
                                    : null,
                                tooltip: desktop && !extended
                                    ? navTabLabel(l, tabs[i].labelKey)
                                    : null,
                              ),
                              selectedIcon: _RailIcon(
                                icon: tabs[i].filled,
                                badge: i == 0 && inboxCount > 0
                                    ? inboxCount
                                    : null,
                                tooltip: desktop && !extended
                                    ? navTabLabel(l, tabs[i].labelKey)
                                    : null,
                              ),
                              label: desktop
                                  ? Text(
                                      navTabLabel(l, tabs[i].labelKey),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    )
                                  : SizedBox(
                                      width: railWidth - 2 * labelPadding,
                                      child: Text(
                                        navTabLabel(l, tabs[i].labelKey),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            sidebar: sidebar
                ? TitleBarNavigation(
                    child: DesktopSidebar(
                      selection: selection,
                      onNavigate: _navigate,
                    ),
                  )
                : null,
          ),
        );
        final Widget shell;
        if (detailBodyWidth != null) {
          // Let the detail Scaffold handle keyboard insets and snack bars.
          shell = Material(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: body,
          );
        } else {
          final bar = rail || sidebar;
          // A desktop page over a section, too narrow for the rail, keeps
          // its Back instead (phones show such pages above the shell).
          final bottomBar = !bar && navigation && !place.overSection;
          shell = Scaffold(
            resizeToAvoidBottomInset: !bar,
            body: body,
            bottomNavigationBar: !bottomBar
                ? null
                : NavigationBar(
                    height: _bottomBarHeight(context),
                    selectedIndex: index < 0 ? 0 : index,
                    onDestinationSelected: select,
                    destinations: [
                      for (var i = 0; i < tabs.length; i++)
                        NavigationDestination(
                          icon: _IconWithBadge(
                            icon: tabs[i].icon,
                            badge: i == 0 && inboxCount > 0 ? inboxCount : null,
                          ),
                          selectedIcon: _IconWithBadge(
                            icon: tabs[i].filled,
                            badge: i == 0 && inboxCount > 0 ? inboxCount : null,
                          ),
                          label: navTabLabel(l, tabs[i].labelKey),
                          tooltip: navTabLabel(l, tabs[i].labelKey),
                        ),
                    ],
                  ),
          );
        }
        if (!desktop) return shell;
        return DesktopCaptureScope(
          active: sidebar,
          focusField: _focusCapture,
          child: shell,
        );
      },
    );
  }
}

class _RailIcon extends StatelessWidget {
  const _RailIcon({required this.icon, this.badge, this.tooltip});

  final IconData icon;
  final int? badge;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final child = _IconWithBadge(icon: icon, badge: badge);
    final label = tooltip;
    return label == null
        ? child
        : Tooltip(message: label, excludeFromSemantics: true, child: child);
  }
}

/// The theme's height, plus what the icons outgrow at a large desktop text
/// size (ADR 0035): the labels below them would be cut off. Labels stop
/// growing at 1.3x, and on phones the icons do not grow.
double? _bottomBarHeight(BuildContext context) {
  final base = NavigationBarTheme.of(context).height;
  if (!isDesktop || base == null) return null;
  const iconSize = 24.0;
  const indicatorHeight = 32.0;
  final icon = MediaQuery.textScalerOf(context).scale(iconSize);
  return base + math.max(0, icon - indicatorHeight);
}

/// Upper bound for the nav badge count's text scale.
const _maxBadgeTextScale = 1.3;

class _IconWithBadge extends StatelessWidget {
  const _IconWithBadge({required this.icon, this.badge});
  final IconData icon;
  final int? badge;

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon);
    if (badge == null || badge == 0) return iconWidget;
    // On phones the glyph does not scale with text, so the count must not
    // either: an unclamped label grows past the icon. Past this
    // cap the label stays legible and anchored to the icon's corner.
    return Badge(
      label: Text(
        badge! > 999 ? '999+' : '$badge',
        textScaler: MediaQuery.textScalerOf(
          context,
        ).clamp(maxScaleFactor: _maxBadgeTextScale),
      ),
      child: iconWidget,
    );
  }
}
