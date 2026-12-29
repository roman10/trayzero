import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/providers.dart';
import '../../core/clock.dart';
import '../../core/notification_scheduler.dart';
import '../../core/platform_capabilities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/attention_banner.dart';
import '../common/notification_permission_recovery.dart';

final _futureReminderProvider = Provider.autoDispose.family<bool, DateTime>((
  ref,
  lastReminderAt,
) {
  final clock = ref.watch(clockProvider);
  if (!lastReminderAt.isAfter(clock.now())) return false;
  ref.onDispose(clock.scheduleAt(lastReminderAt, ref.invalidateSelf));
  return true;
});

/// Due and ready alerts apply even when the user has turned off weekly nudges.
class ImportReminderWarning extends ConsumerWidget {
  const ImportReminderWarning({super.key, required this.lastReminderAt});

  final DateTime lastReminderAt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (isDesktop || !ref.watch(_futureReminderProvider(lastReminderAt))) {
      return const SizedBox.shrink();
    }
    final status = ref.watch(notificationPermissionStatusProvider).valueOrNull;
    if (status == null || status.isGranted) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    if (status.canPrompt) {
      // Not answered yet, or still askable: ask in place.
      return AttentionBanner(
        tone: AttentionTone.invitation,
        icon: Icons.notifications_none_outlined,
        title: l10n.notificationStatusOffTitle,
        body: l10n.importRemindersBlockedBody,
        actionLabel: l10n.notificationActionTurnOn,
        onAction: () async {
          await runNotificationPermissionRecovery(context, ref);
          ref.invalidate(notificationPermissionStatusProvider);
        },
      );
    }
    return AttentionBanner(
      icon: Icons.notifications_off_outlined,
      title: l10n.moreRemindersBlockedTitle,
      body: l10n.importRemindersBlockedBody,
      actionLabel: l10n.moreFix,
      onAction: () => context.push('/settings/reminders'),
    );
  }
}
