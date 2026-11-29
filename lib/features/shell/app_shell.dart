import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/providers.dart';
import '../../app/router.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/adaptive_workspace.dart';
import '../settings/settings_controller.dart';

String _navTabLabel(AppLocalizations l, NavTabKey key) {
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
      return l.navMore;
  }
}

class AppShell extends ConsumerWidget {
  const AppShell({
    required this.child,
    required this.location,
    this.detailBodyWidth,
    this.onNavigate,
    super.key,
  });

  final Widget child;
  final String location;

  /// A root detail route only adds navigation when its workspace still fits.
  /// In compact windows the route retains its existing Back affordance.
  final double? detailBodyWidth;
  final ValueChanged<String>? onNavigate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final referencePinned = ref.watch(referenceTabEnabledProvider);
    final tabs = [
      for (final tab in navTabs)
        if (tab.labelKey == NavTabKey.projects && referencePinned)
          referenceTab
        else
          tab,
    ];
    final activePath = switch (location) {
      '/projects' when referencePinned => '/settings',
      '/reference' when !referencePinned => '/review',
      _ => location,
    };
    final index = tabs.indexWhere((tab) => activePath.startsWith(tab.path));
    final inboxCount = ref.watch(inboxCountProvider).valueOrNull ?? 0;
    final l = AppLocalizations.of(context);
    void select(int i) {
      final target = tabs[i].path;
      if (target == location) return;
      final navigate = onNavigate;
      if (navigate == null) {
        context.go(target);
      } else {
        navigate(target);
      }
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        const baseRailWidth = 80.0;
        const labelPadding = 8.0;
        final railWidth =
            baseRailWidth *
            math.max(1.0, MediaQuery.textScalerOf(context).scale(14) / 14);
        final rail = hasNavigationRailRoom(
          context,
          constraints,
          railWidth: baseRailWidth,
          detailWidth: detailBodyWidth ?? 560,
        );
        final keyboard = MediaQuery.viewInsetsOf(context).bottom;
        final body = SafeArea(
          top: false,
          bottom: false,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: rail ? railWidth : 0,
                ),
                // Main routes are nested under the navigation Scaffold below.
                // Scope their floating feedback to the route's own FAB. Detail
                // workspaces have no outer Scaffold and share the root
                // messenger with their route-level save/error callbacks.
                child: detailBodyWidth == null
                    ? ScaffoldMessenger(child: child)
                    : child,
              ),
              // Paint after the nested Navigator so its route semantics
              // cannot hide the shell destinations from accessibility.
              PositionedDirectional(
                start: 0,
                top: 0,
                bottom: rail ? math.min(keyboard, constraints.maxHeight) : 0,
                width: railWidth,
                child: Offstage(
                  offstage: !rail,
                  child: ExcludeFocus(
                    excluding: !rail,
                    child: SafeArea(
                      child: NavigationRail(
                        minWidth: railWidth,
                        labelType: NavigationRailLabelType.all,
                        scrollable: true,
                        selectedIndex: index < 0 ? 0 : index,
                        onDestinationSelected: select,
                        destinations: [
                          for (var i = 0; i < tabs.length; i++)
                            NavigationRailDestination(
                              padding: const EdgeInsets.symmetric(
                                horizontal: labelPadding,
                              ),
                              icon: _IconWithBadge(
                                icon: tabs[i].icon,
                                badge: i == 0 && inboxCount > 0
                                    ? inboxCount
                                    : null,
                              ),
                              selectedIcon: _IconWithBadge(
                                icon: tabs[i].filled,
                                badge: i == 0 && inboxCount > 0
                                    ? inboxCount
                                    : null,
                              ),
                              label: SizedBox(
                                width: railWidth - 2 * labelPadding,
                                child: Text(
                                  _navTabLabel(l, tabs[i].labelKey),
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
            ],
          ),
        );
        if (detailBodyWidth != null) {
          // Let the detail Scaffold handle keyboard insets and snack bars.
          return Material(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: body,
          );
        }
        return Scaffold(
          resizeToAvoidBottomInset: !rail,
          body: body,
          bottomNavigationBar: rail
              ? null
              : NavigationBar(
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
                        label: _navTabLabel(l, tabs[i].labelKey),
                        tooltip: _navTabLabel(l, tabs[i].labelKey),
                      ),
                  ],
                ),
        );
      },
    );
  }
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
    // The glyph never scales with text, so the count must not either: an
    // unclamped label grows past the icon at accessibility sizes. Past this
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
