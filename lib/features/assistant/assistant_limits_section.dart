import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/assistant/assistant_controller.dart';
import '../../application/providers.dart';
import '../../domain/assistant/assistant_client.dart';
import '../../domain/assistant/assistant_limits.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../settings/settings_tiles.dart';

/// "Limits for every app" in Settings › AI assistants (ADR 0023 §5–6): hidden
/// Areas, Ask before changes and Include notes.
class AssistantLimitsSection extends ConsumerWidget {
  const AssistantLimitsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final areas = ref.watch(areasProvider).valueOrNull;
    final hidden = ref.watch(assistantHiddenAreasProvider).valueOrNull;
    final notes = ref.watch(assistantIncludeNotesProvider).valueOrNull;
    final limits = ref.read(assistantLimitsRepositoryProvider);
    final hiddenNames = [
      for (final a in areas ?? const <Area>[])
        if (isAreaHidden(a, hidden ?? const [])) a.name,
    ];
    return SettingsGroup(
      label: l10n.assistantsLimitsHeading,
      children: [
        SettingsRow(
          icon: Icons.visibility_off_outlined,
          title: l10n.assistantsHiddenAreas,
          subtitle: areas == null || hidden == null
              ? null
              : areas.isEmpty
              ? l10n.assistantsHiddenAreasNoAreas
              : hiddenNames.isEmpty
              ? l10n.assistantsHiddenAreasNone
              : l10n.assistantsHiddenAreasSome(hiddenNames.join(', ')),
          onTap: areas == null || hidden == null || areas.isEmpty
              ? null
              : () => showDialog<void>(
                  context: context,
                  builder: (_) => const AssistantHiddenAreasDialog(),
                ),
        ),
        if (areas != null && hidden != null)
          for (final lost in lostAreas(hidden, areas))
            _LostArea(lost, onShow: () => limits.forget(lost)),
        const _AskFirst(),
        SettingsSwitchRow(
          icon: Icons.notes_outlined,
          title: l10n.assistantsIncludeNotes,
          subtitle: notes == null
              ? null
              : notes
              ? l10n.assistantsIncludeNotesOn
              : l10n.assistantsIncludeNotesOff,
          value: notes ?? false,
          onChanged: notes == null ? null : limits.setIncludeNotes,
        ),
      ],
    );
  }
}

/// A hidden Area was deleted. Until the person decides, nothing without an
/// Area is shown to assistants.
class _LostArea extends StatelessWidget {
  const _LostArea(this.area, {required this.onShow});

  final HiddenArea area;
  final VoidCallback onShow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.assistantsHiddenAreaLost(area.name),
              style: TextStyle(color: scheme.onSecondaryContainer),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: scheme.onSecondaryContainer,
                padding: EdgeInsets.zero,
              ),
              onPressed: onShow,
              child: Text(l10n.assistantsHiddenAreaLostShow),
            ),
          ],
        ),
      ),
    );
  }
}

/// Which Areas assistants cannot see. Each change takes effect at once.
class AssistantHiddenAreasDialog extends ConsumerWidget {
  const AssistantHiddenAreasDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final areas = ref.watch(areasProvider).valueOrNull ?? const [];
    final hidden = ref.watch(assistantHiddenAreasProvider).valueOrNull;
    final limits = ref.read(assistantLimitsRepositoryProvider);
    return AlertDialog(
      title: Text(l10n.assistantsHiddenAreas),
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
                child: Text(l10n.assistantsHiddenAreasBody),
              ),
              for (final area in areas)
                CheckboxListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(area.name),
                  value: hidden != null && isAreaHidden(area, hidden),
                  onChanged: hidden == null
                      ? null
                      : (hide) => hide! ? limits.hide(area) : limits.show(area),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.done),
        ),
      ],
    );
  }
}

/// Ask before changes: for every app that can change items, and for each.
///
/// What counts is kept per app. The switch sets it for all of them, so an app
/// approved later still asks; it is off once none of them asks.
class _AskFirst extends ConsumerWidget {
  const _AskFirst();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final clients = [
      for (final c
          in ref.watch(assistantClientsProvider).valueOrNull ??
              const <AssistantClient>[])
        if (c.access.allows(AssistantAccess.change)) c,
    ];
    final unasked = [
      for (final c in clients)
        if (!c.asksFirst) c.name,
    ];
    final asks = clients.isEmpty || unasked.length < clients.length;

    Future<void> set(bool ask, [AssistantClient? client]) async {
      final controller = ref.read(assistantControllerProvider.notifier);
      if (!ask && !await _confirm(context, client)) return;
      await controller.setAsksFirst(ask, key: client?.key);
    }

    return Column(
      children: [
        SettingsSwitchRow(
          icon: Icons.verified_user_outlined,
          title: l10n.assistantsAskFirst,
          subtitle: clients.isEmpty
              ? l10n.assistantsAskFirstNoApps
              : !asks
              ? l10n.assistantsAskFirstOff
              : unasked.isEmpty
              ? l10n.assistantsAskFirstOn
              : l10n.assistantsAskFirstSome(unasked.join(', ')),
          value: asks,
          onChanged: clients.isEmpty ? null : set,
        ),
        // With one app the switch above is its own.
        if (clients.length > 1)
          for (final client in clients)
            SwitchListTile(
              key: ValueKey('assistant-asks-${client.key.value}'),
              dense: true,
              contentPadding: const EdgeInsetsDirectional.only(
                start: 58,
                end: 14,
              ),
              title: Text(l10n.assistantsAskFirstApp(client.name)),
              value: client.asksFirst,
              onChanged: (ask) => set(ask, client),
            ),
      ],
    );
  }

  static Future<bool> _confirm(
    BuildContext context,
    AssistantClient? client,
  ) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) {
          final l10n = AppLocalizations.of(context);
          return AlertDialog(
            scrollable: true,
            title: Text(
              client == null
                  ? l10n.assistantsAskOffTitle
                  : l10n.assistantsAskOffTitleApp(client.name),
            ),
            content: SizedBox(
              width: 440,
              child: Text(l10n.assistantsAskOffBody),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.assistantsAskOffConfirm),
              ),
            ],
          );
        },
      ) ??
      false;
}

/// For the approval dialog: what the app will not see.
class AssistantHiddenAreasNote extends ConsumerWidget {
  const AssistantHiddenAreasNote({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final hidden = ref.watch(assistantHiddenAreasProvider).valueOrNull;
    if (hidden == null) return const SizedBox.shrink();
    return Text(
      hidden.isEmpty
          ? l10n.assistantsApproveNoneHidden
          : l10n.assistantsApproveHidden(
              [for (final h in hidden) h.name].join(', '),
            ),
      style: Theme.of(context).textTheme.bodyMedium,
    );
  }
}
