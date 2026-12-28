import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/sync/sync_providers.dart';
import '../domain/share/share_link.dart';
import '../domain/sync/lan_pairing_code.dart';
import '../features/engage/today_controller.dart';
import '../features/settings/settings_controller.dart';
import '../features/shell/shell_destinations.dart'
    show doViewNextActions, doViewQuery;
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

/// Do on its Next actions view, with no context chosen.
const _nextActions = '/do?$doViewQuery=$doViewNextActions';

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
    case 'next':
      return const AppLinkTarget(_nextActions);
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
        final source = uri.queryParameters['source'];
        return AppLinkTarget(
          '/item/${Uri.encodeComponent(id)}',
          anchor: switch (source) {
            'inbox' => '/inbox',
            'next' => _nextActions,
            _ => '/do',
          },
          showToday: source != 'inbox' && source != 'next' && todayEnabled,
        );
      }
  }
  return const AppLinkTarget('/inbox');
}

/// Opens [uri] through the shared deep-link funnel. Pairing invitations
/// open sync setup on Android, and share links open the import preview.
void openAppLink(ProviderContainer container, Uri uri) {
  if (LanPairingCode.isAppLink(uri)) {
    if (!syncPreviewEnabled ||
        defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    LanPairingCode? invitation;
    try {
      invitation = LanPairingCode.fromAppLink(uri);
    } on FormatException {
      // Land on sync settings so the person can scan a fresh code.
    }
    unawaited(
      openDeepLink(
        container.read(routerProvider),
        '/settings/sync',
        // Keep the short-lived credential out of the router URL.
        extra: invitation,
      ),
    );
    return;
  }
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
  unawaited(
    openDeepLink(
      container.read(routerProvider),
      target.location,
      anchor: target.anchor,
    ),
  );
}
