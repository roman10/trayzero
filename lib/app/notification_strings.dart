import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/providers.dart';
import '../core/notification_intent.dart';
import '../core/notification_strings.dart';
import '../features/settings/settings_controller.dart';
import '../l10n/gen/app_localizations.dart';
import 'locale_resolution.dart';

/// The language reminders are written in: the in-app language when one is
/// chosen, else the device's, resolved exactly as [MaterialApp] resolves it.
/// The device half is read when this builds; invalidate it when the device
/// locales change.
final notificationLocaleProvider = Provider<Locale>(
  (ref) =>
      ref.watch(localeOverrideProvider) ??
      resolveAppLocale(WidgetsBinding.instance.platformDispatcher.locales),
);

/// Overrides `notificationStringsProvider` in the composition root, so
/// reminder use cases write the app language without a `BuildContext`.
final appNotificationStrings = notificationStringsProvider.overrideWith(
  (ref) => notificationStringsFor(
    lookupAppLocalizations(ref.watch(notificationLocaleProvider)),
  ),
);

/// Rewrites every scheduled reminder when the reminder language changes.
/// Scheduled reminders carry their words into the OS, so a language change
/// (in the app, or on the device when the app follows it) has to rewrite
/// them.
///
/// The re-arm is read a microtask later, not inside the listener: Riverpod
/// calls listeners before it marks dependent providers stale, so reading
/// [relocalizeRemindersProvider] straight away would return the one built
/// for the previous language.
ProviderSubscription<Locale> relocalizeRemindersOnLanguageChange(
  ProviderContainer container,
) => container.listen<Locale>(notificationLocaleProvider, (_, _) {
  unawaited(
    Future.microtask(() async {
      try {
        await container.read(relocalizeRemindersProvider).call();
      } catch (e, st) {
        debugPrint('[notif] language re-arm FAILED: $e\n$st');
      }
    }),
  );
});

NotificationStrings notificationStringsFor(AppLocalizations l10n) =>
    NotificationStrings(
      dueTitle: l10n.notificationDueTitle,
      soonTitle: l10n.notificationSoonTitle,
      readyTitle: l10n.notificationReadyTitle,
      readyBody: l10n.notificationReadyBody,
      weeklyReviewTitle: l10n.notificationWeeklyReviewTitle,
      weeklyReviewBody: l10n.notificationWeeklyReviewBody,
      backupTitle: l10n.notificationBackupTitle,
      // Names the real labels, so the path stays right if they change.
      backupBody: l10n.notificationBackupBody(
        l10n.navMore,
        l10n.moreBackupRestore,
      ),
      labels: NotificationLabels(
        actions: {
          NotificationAction.snooze: l10n.notificationActionSnooze,
          NotificationAction.snooze10Minutes:
              l10n.notificationActionSnooze10Minutes,
          NotificationAction.snooze1Hour: l10n.notificationActionSnooze1Hour,
          NotificationAction.snoozeTomorrow:
              l10n.notificationActionSnoozeTomorrow,
          NotificationAction.done: l10n.notificationActionDone,
          NotificationAction.moveToNextActions:
              l10n.notificationActionMoveToNextActions,
          NotificationAction.startReview: l10n.notificationActionStartReview,
          NotificationAction.backupNow: l10n.notificationActionBackUpNow,
        },
        compactActions: {
          NotificationAction.done: l10n.notificationActionDoneShort,
          NotificationAction.snooze10Minutes:
              l10n.notificationActionSnooze10MinutesShort,
          NotificationAction.snooze1Hour:
              l10n.notificationActionSnooze1HourShort,
          NotificationAction.snoozeTomorrow:
              l10n.notificationActionSnoozeTomorrowShort,
        },
        channelName: l10n.notificationChannelName,
        channelDescription: l10n.notificationChannelDescription,
      ),
    );
