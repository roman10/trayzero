import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/notification_scheduler.dart';
import 'settings_controller.dart';

/// The notification permission the More hub should surface: null when
/// notifications are allowed or no reminder feature is on, else the status.
///
/// [NotificationPermission.denied] can still show the OS prompt (on a fresh
/// install it has never been asked), so it is an invitation to turn
/// reminders on. Only [NotificationPermission.permanentlyDenied] is a block
/// that needs system settings, which earns the error banner and red dot.
final remindersPermissionNoticeProvider =
    Provider.autoDispose<NotificationPermission?>((ref) {
      final status = ref
          .watch(notificationPermissionStatusProvider)
          .valueOrNull;
      if (status == null || status.isGranted) return null;
      final anyOn =
          ref.watch(weeklyReviewReminderProvider) ||
          ref.watch(reminderLeadTimeProvider) > 0 ||
          ref.watch(backupReminderEnabledProvider);
      return anyOn ? status : null;
    });
