import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/sync/sync_controller.dart';
import '../../application/sync/sync_providers.dart';
import '../../core/sync_location.dart';
import '../../core/text_share.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/added_by_label.dart';
import 'assistant_guide.dart';

/// Settings › AI assistants on a phone. Phones can't host the connector, so
/// this says what assistants give, lists the steps on the computer, does the
/// one step a phone can (device sync), and gets the guide to the computer.
class AssistantPhoneSetup extends ConsumerWidget {
  const AssistantPhoneSetup({super.key});

  Future<void> _sendLink(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null || !box.hasSize
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    try {
      await ref
          .read(textShareProvider)
          .share(
            l10n.assistantsPhoneShareText(assistantsGuideUrl.toString()),
            subject: l10n.assistantsPhoneShareSubject,
            sharePositionOrigin: origin,
          );
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.assistantsPhoneShareFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sync = syncPreviewEnabled ? ref.watch(syncControllerProvider) : null;
    final membership = sync?.membership;
    final syncDone = membership != null;
    final syncLine = switch (membership?.location) {
      LanClientLocation(:final hostName?) => l10n.assistantsPhoneSyncingWith(
        hostName,
      ),
      _ when syncDone => l10n.assistantsPhoneSyncOn,
      _ => null,
    };
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        Icon(Icons.auto_awesome_outlined, color: scheme.primary, size: 28),
        const SizedBox(height: 10),
        Text(l10n.assistantsPhoneHeadline, style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(
          l10n.assistantsPhoneLead,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          l10n.assistantsPhoneStepsHeading,
          style: theme.textTheme.titleSmall?.copyWith(color: scheme.primary),
        ),
        const SizedBox(height: 12),
        _Step(
          number: 1,
          title: l10n.assistantsPhoneStepInstall,
          body: l10n.assistantsPhoneStepInstallBody,
        ),
        _Step(
          number: 2,
          title: l10n.assistantsPhoneStepTurnOn,
          body: l10n.assistantsPhoneStepTurnOnBody,
        ),
        _Step(
          number: 3,
          done: syncDone,
          title: l10n.assistantsPhoneStepSync,
          body: syncLine ?? l10n.assistantsPhoneStepSyncBody,
          action: syncPreviewEnabled && !syncDone
              ? OutlinedButton(
                  onPressed: () => context.push('/settings/sync'),
                  child: Text(l10n.assistantsPhoneSetUpSync),
                )
              : null,
        ),
        const SizedBox(height: 12),
        Builder(
          builder: (buttonContext) => FilledButton.icon(
            onPressed: () => _sendLink(buttonContext, ref),
            icon: const Icon(Icons.send_to_mobile_outlined),
            label: Text(l10n.assistantsPhoneSendLink),
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => openAssistantsGuide(ref),
          child: Text(l10n.assistantsPhoneOpenGuide),
        ),
        const SizedBox(height: 20),
        const Divider(),
        const SizedBox(height: 16),
        const Row(children: [AddedByChip(app: 'Claude Code')]),
        const SizedBox(height: 8),
        Text(
          l10n.assistantsPhoneLabel,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.number,
    required this.title,
    required this.body,
    this.done = false,
    this.action,
  });

  final int number;
  final String title;
  final String body;
  final bool done;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: done ? scheme.primary : scheme.primaryContainer,
            foregroundColor: done
                ? scheme.onPrimary
                : scheme.onPrimaryContainer,
            child: done
                ? const Icon(Icons.check, size: 16)
                : Text('$number', style: theme.textTheme.labelLarge),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (action != null) ...[const SizedBox(height: 8), action!],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
