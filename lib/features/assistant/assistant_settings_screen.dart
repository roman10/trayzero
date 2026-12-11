import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../application/assistant/assistant_controller.dart';
import '../../application/current_time.dart';
import '../../core/platform_capabilities.dart';
import '../../domain/assistant/assistant_client.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/added_by_label.dart';
import '../common/desktop_readable_width.dart';
import '../common/item_row_labels.dart';
import '../common/localized_dates.dart';
import '../settings/settings_tiles.dart';
import '../shell/desktop_toolbar.dart' show ShellAppBar;
import 'assistant_activity_screen.dart';
import 'assistant_connect_app.dart';
import 'assistant_labels.dart';
import 'assistant_limits_section.dart';
import 'assistant_phone_setup.dart';

/// Settings › Data › AI assistants (ADR 0023): turn the connector on, set up
/// an app, and manage the apps allowed. Phones get an explanation only.
class AssistantSettingsScreen extends StatelessWidget {
  const AssistantSettingsScreen({this.desktop, super.key});

  /// Overrides the platform check, for tests.
  final bool? desktop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.assistantsTitle)).inShell(context),
      body: DesktopReadableWidth(
        child: (desktop ?? isDesktop)
            ? const _DesktopAssistants()
            : const AssistantPhoneSetup(),
      ),
    );
  }
}

class _DesktopAssistants extends ConsumerWidget {
  const _DesktopAssistants();

  /// Native's reason code (`AssistantPlatformState.unavailableReason`) in
  /// words.
  static String _unavailable(String? reason, AppLocalizations l10n) =>
      switch (reason) {
        'notTeamSigned' => l10n.assistantsReasonNotOfficial,
        'helperMissing' => l10n.assistantsReasonIncomplete,
        'appTranslocated' => l10n.assistantsReasonMoveApp,
        'socketPathTooLong' => l10n.assistantsReasonPathTooLong,
        'unsupportedPackage' => l10n.assistantsReasonPackage,
        _ => l10n.assistantsUnavailable,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final status = ref.watch(assistantControllerProvider);
    final controller = ref.read(assistantControllerProvider.notifier);
    final canToggle =
        status.supported &&
        status.loaded &&
        (status.available || status.enabled);
    final notice = !status.supported
        ? l10n.assistantsNotOnThisDesktop
        : status.loaded && !status.available
        ? _unavailable(status.platform?.unavailableReason, l10n)
        : status.enabled && status.startError != null
        ? l10n.assistantsStartFailed
        : null;
    return ListView(
      padding: const EdgeInsets.only(top: 4, bottom: 32),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 8, 28, 4),
          child: Text(l10n.assistantsIntro),
        ),
        SettingsGroup(
          children: [
            SettingsSwitchRow(
              icon: addedByIcon,
              title: l10n.assistantsSwitch,
              value: status.enabled,
              onChanged: canToggle ? controller.setEnabled : null,
            ),
          ],
        ),
        if (notice != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 4, 28, 8),
            child: Text(notice, style: TextStyle(color: scheme.error)),
          ),
        if (status.enabled && status.available) ...[
          AssistantConnectApp(helperPath: status.helperPath),
          const _ConnectedApps(),
        ] else
          const _Introduction(),
        // Also while off: limits can be set before anything connects.
        if (status.supported && status.available) ...const [
          AssistantLimitsSection(),
          AssistantActivitySection(),
        ],
      ],
    );
  }
}

/// Mock screen 1: what turning AI assistants on means.
class _Introduction extends StatelessWidget {
  const _Introduction();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Widget point(IconData icon, String title, String body) => ListTile(
      leading: SettingsIconBadge(icon: icon),
      title: Text(title),
      subtitle: Text(body),
    );
    Widget can(String title, String body) =>
        ListTile(title: Text(title), subtitle: Text(body));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsGroup(
          children: [
            point(
              Icons.computer_outlined,
              l10n.assistantsCardLocalTitle,
              l10n.assistantsCardLocalBody,
            ),
            point(
              Icons.visibility_outlined,
              l10n.assistantsCardProviderTitle,
              l10n.assistantsCardProviderBody,
            ),
            point(
              Icons.verified_user_outlined,
              l10n.assistantsCardApproveTitle,
              l10n.assistantsCardApproveBody,
            ),
          ],
        ),
        SettingsGroup(
          label: l10n.assistantsCanDoHeading,
          children: [
            can(l10n.assistantsCanRead, l10n.assistantsCanReadBody),
            can(l10n.assistantsCanCapture, l10n.assistantsCanCaptureBody),
            can(l10n.assistantsCanChange, l10n.assistantsCanChangeBody),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 4, 28, 8),
          child: Text(
            l10n.assistantsNever,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// The simple part of mock screen 4: approved apps, their access, when they
/// were last used, and Disconnect.
class _ConnectedApps extends ConsumerWidget {
  const _ConnectedApps();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final clients = ref.watch(assistantClientsProvider).valueOrNull ?? const [];
    final live = {
      for (final c in ref.watch(assistantControllerProvider).connections)
        ?c.key,
    };
    final now = ref.watch(currentTimeProvider);
    String used(AssistantClient client) {
      final at = client.lastUsedAt;
      if (at == null) return l10n.assistantsNeverUsed;
      final sameDay =
          at.year == now.year && at.month == now.month && at.day == now.day;
      return l10n.assistantsLastUsed(
        sameDay
            ? DateFormat.jm(l10n.dateLocaleName).format(at)
            : itemRowDay(at, now, l10n),
      );
    }

    return SettingsGroup(
      label: l10n.assistantsConnectedHeading,
      children: [
        if (clients.isEmpty)
          ListTile(title: Text(l10n.assistantsNoApps))
        else
          for (final client in clients)
            ListTile(
              key: ValueKey('assistant-client-${client.key.value}'),
              title: Text(client.name),
              subtitle: Text(
                [
                  if (live.contains(client.key)) l10n.assistantsConnectedNow,
                  used(client),
                  ?client.key.parentPath,
                ].join(' · '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    label: l10n.assistantsAccessFor(client.name),
                    child: DropdownButton<AssistantAccess>(
                      value: client.access,
                      underline: const SizedBox.shrink(),
                      items: [
                        for (final level in AssistantAccess.values)
                          DropdownMenuItem(
                            value: level,
                            child: Text(level.label(l10n)),
                          ),
                      ],
                      onChanged: (level) {
                        if (level == null) return;
                        ref
                            .read(assistantControllerProvider.notifier)
                            .setAccess(client.key, level);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: scheme.error),
                    onPressed: () async {
                      await ref
                          .read(assistantControllerProvider.notifier)
                          .disconnect(client.key);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            l10n.assistantsDisconnected(client.name),
                          ),
                        ),
                      );
                    },
                    child: Text(l10n.assistantsDisconnect),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}
