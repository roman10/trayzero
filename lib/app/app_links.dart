import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/share/share_link.dart';
import '../features/engage/today_controller.dart';
import '../features/settings/settings_controller.dart';
import 'open_shared_list.dart';
import 'router.dart';

/// Where a `cleartray://` link leads (ADR 0009).
class AppLinkTarget {
  const AppLinkTarget(
    this.location, {
    this.anchor = '/inbox',
    this.showToday = false,
  });

  /// Router location to open.
  final String location;

  /// Shell tab placed beneath a detail [location] so closing it lands
  /// somewhere sensible.
  final String anchor;

  /// Select the Today view of the Do tab first.
  final bool showToday;

  @override
  bool operator ==(Object other) =>
      other is AppLinkTarget &&
      other.location == location &&
      other.anchor == anchor &&
      other.showToday == showToday;

  @override
  int get hashCode => Object.hash(location, anchor, showToday);

  @override
  String toString() =>
      'AppLinkTarget($location, anchor: $anchor, showToday: $showToday)';
}

/// Pure: maps a link from a widget, tile, shortcut, or App Intent to a
/// router target. The link name is the host (`cleartray://today`); a bare
/// path (`cleartray:today`) is accepted too. Unknown links open the Inbox.
///
/// While Today is turned off ([todayEnabled] false), Today and plan links
/// open the Do tab's Next actions, and `settings` opens More, where the
/// Today widget's "turn on" button leads.
AppLinkTarget resolveAppLink(Uri uri, {bool todayEnabled = true}) {
  final name = uri.host.isNotEmpty ? uri.host : uri.path.replaceAll('/', '');
  switch (name) {
    case 'capture':
      return const AppLinkTarget('/capture');
    case 'today':
      return AppLinkTarget('/do', showToday: todayEnabled);
    case 'plan':
      return todayEnabled
          ? const AppLinkTarget('/today/plan', anchor: '/do', showToday: true)
          : const AppLinkTarget('/do');
    case 'process':
      return const AppLinkTarget('/process');
    case 'settings':
      return const AppLinkTarget('/settings');
    case 'item':
      final id = uri.queryParameters['id'];
      if (id != null && id.isNotEmpty) {
        final fromInbox = uri.queryParameters['source'] == 'inbox';
        return AppLinkTarget(
          '/item/${Uri.encodeComponent(id)}',
          anchor: fromInbox ? '/inbox' : '/do',
          showToday: !fromInbox && todayEnabled,
        );
      }
  }
  return const AppLinkTarget('/inbox');
}

/// Opens [uri] through the shared deep-link funnel. A share link
/// (`cleartray://share#v1.…`) opens the shared list's import preview.
void openAppLink(ProviderContainer container, Uri uri) {
  if (isShareLink(uri)) {
    unawaited(openShareLink(container, uri));
    return;
  }
  final target = resolveAppLink(
    uri,
    todayEnabled: container.read(todayEnabledProvider),
  );
  if (target.showToday) {
    unawaited(container.read(doViewProvider.notifier).set(DoView.today));
  }
  openDeepLink(
    container.read(routerProvider),
    target.location,
    anchor: target.anchor,
  );
}
