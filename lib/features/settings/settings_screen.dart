import '../../application/calendar_connection_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/locale_resolution.dart';
import '../../application/appearance_controller.dart';
import '../../application/assistant/assistant_controller.dart';
import '../../application/automatic_folder_backup.dart';
import '../../application/billing_controller.dart';
import '../../application/providers.dart';
import '../../application/sync/sync_controller.dart';
import '../../application/sync/sync_providers.dart';
import '../../core/appearance_preferences.dart';
import '../../core/assistant_platform.dart' show kAssistantsOnPhones;
import '../../core/clock.dart';
import '../../core/first_weekday.dart';
import '../../core/folder_backup.dart';
import '../../core/notification_scheduler.dart';
import '../../core/platform_capabilities.dart';
import '../../core/sync_location.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/adaptive_sheet.dart';
import '../common/calendar_aware_date_picker.dart' show firstWeekdayOf;
import '../common/desktop_readable_width.dart';
import '../common/attention_banner.dart';
import '../common/gtd_workflow_diagram.dart';
import '../engage/today_controller.dart';
import '../common/localized_dates.dart';
import '../common/notification_permission_recovery.dart';
import '../shell/desktop_toolbar.dart' show DesktopShellScope, ShellAppBar;
import 'app_color_picker.dart';
import 'backup_io.dart' show desktopBackupLastSavedLabel;
import 'feedback_links.dart';
import 'menu_bar_capture_settings.dart';
import 'reminders_status.dart';
import 'settings_controller.dart';
import 'settings_tiles.dart';
import 'update_settings_rows.dart';

export 'legal_links.dart' show kPrivacyPolicyUrl, kTermsOfUseUrl;

/// The More tab: a grouped hub for preferences and focused settings pages.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final appearance = ref.watch(appearanceProvider);
    final locale = ref.watch(localeOverrideProvider);
    final skipDelegation = ref.watch(skipDelegationProvider);
    final referencePinned = ref.watch(referenceTabEnabledProvider);
    final todayEnabled = ref.watch(todayEnabledProvider);
    final remindersOn = isDesktop
        ? null
        : [
            ref.watch(weeklyReviewReminderProvider),
            ref.watch(reminderLeadTimeProvider) > 0,
            ref.watch(backupReminderEnabledProvider),
          ].where((on) => on).length;
    final remindersNotice = isDesktop
        ? null
        : ref.watch(remindersPermissionNoticeProvider);
    final remindersBlocked =
        remindersNotice == NotificationPermission.permanentlyDenied;
    final folderBackup = isDesktop
        ? null
        : ref.watch(automaticFolderBackupProvider);
    final supporter =
        !isDesktop &&
        (ref.watch(supporterStatusProvider).valueOrNull?.isSupporter ?? false);
    final version = ref.watch(packageInfoProvider).valueOrNull?.version;
    final themeLabel = switch (appearance.mode) {
      AppearanceMode.system => l10n.themeFollowSystem,
      AppearanceMode.light => l10n.themeLight,
      AppearanceMode.dark => l10n.themeDark,
    };
    final contexts = ref.watch(contextsProvider).valueOrNull?.length;
    final tags = ref.watch(tagsProvider).valueOrNull?.length;
    final areas = ref.watch(areasProvider).valueOrNull?.length;
    final calendar = isDesktop ? null : ref.watch(calendarConnectionProvider);
    final sync = syncPreviewEnabled ? ref.watch(syncControllerProvider) : null;
    final assistants = ref.watch(assistantControllerProvider);

    final backupHealth = isDesktop ? null : ref.watch(backupHealthProvider);
    final String backupSubtitle;
    if (folderBackup == null) {
      backupSubtitle = desktopBackupLastSavedLabel(
        l10n,
        ref.watch(desktopBackupLastSavedProvider),
        ref.watch(clockProvider).now(),
      );
    } else if (backupHealth == BackupHealth.stale) {
      backupSubtitle = l10n.moreBackupSubtitleStale(
        ref
            .watch(clockProvider)
            .now()
            .difference(folderBackup.settings.lastHealthy!)
            .inDays,
      );
    } else if (folderBackup.failed) {
      backupSubtitle = l10n.moreBackupSubtitleFailed;
    } else if (!folderBackup.settings.enabled) {
      backupSubtitle = l10n.moreBackupSubtitleOff;
    } else if (folderBackup.settings.lastSuccess == null) {
      backupSubtitle = l10n.folderBackupNever;
    } else {
      backupSubtitle = l10n.folderBackupLastSuccess(
        dayWithTime(
          DateFormat.yMMMd(l10n.dateLocaleName),
          use24h: use24HourOf(context),
        ).format(folderBackup.settings.lastSuccess!.toLocal()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isDesktop ? l10n.settings : l10n.more),
      ).inShell(context),
      body: DesktopReadableWidth(
        child: ListView(
          padding: const EdgeInsets.only(top: 4, bottom: 32),
          children: [
            if (remindersBlocked)
              AttentionBanner(
                icon: Icons.notifications_off_outlined,
                title: l10n.moreRemindersBlockedTitle,
                body: l10n.moreRemindersBlockedBody,
                actionLabel: l10n.moreFix,
                onAction: () => context.push('/settings/reminders'),
              )
            else if (folderBackup?.failed == true)
              AttentionBanner(
                icon: Icons.error_outline,
                title: l10n.moreBackupFailedTitle,
                body: l10n.moreBackupFailedBody,
                actionLabel: l10n.moreFix,
                onAction: () => context.push('/settings/backup'),
              )
            else if (remindersNotice == NotificationPermission.denied)
              // Not answered yet, or still askable: invite rather than alarm.
              AttentionBanner(
                tone: AttentionTone.invitation,
                icon: Icons.notifications_none_outlined,
                title: l10n.notificationStatusOffTitle,
                body: l10n.notificationStatusOffBody,
                actionLabel: l10n.notificationActionTurnOn,
                onAction: () async {
                  await runNotificationPermissionRecovery(context, ref);
                  ref.invalidate(notificationPermissionStatusProvider);
                },
              ),
            SettingsGroup(
              label: l10n.moreGroupOrganize,
              children: [
                if (referencePinned)
                  SettingsRow(
                    icon: Icons.folder_outlined,
                    title: l10n.navProjects,
                    onTap: () => isDesktop
                        ? context.pushNamed('settings-projects')
                        : context.push('/projects'),
                  ),
                SettingsRow(
                  icon: Icons.label_outline,
                  title: l10n.contextsLabel,
                  trailingText: contexts?.toString(),
                  onTap: () => context.push('/settings/contexts'),
                ),
                SettingsRow(
                  icon: Icons.sell_outlined,
                  title: l10n.tagsAndPeopleLabel,
                  trailingText: tags?.toString(),
                  onTap: () => context.push('/settings/tags'),
                ),
                SettingsRow(
                  icon: Icons.flag_outlined,
                  title: l10n.areasOfFocusLabel,
                  trailingText: areas?.toString(),
                  onTap: () => context.push('/settings/areas'),
                ),
              ],
            ),
            SettingsGroup(
              label: l10n.moreGroupPreferences,
              children: [
                SettingsRow(
                  icon: Icons.palette_outlined,
                  title: l10n.appearanceSection,
                  subtitle: l10n.moreAppearanceSummary(
                    themeLabel,
                    paletteLabel(l10n, appearance.palette),
                  ),
                  onTap: () => context.push('/settings/appearance'),
                ),
                if (remindersOn != null)
                  SettingsRow(
                    icon: Icons.notifications_active_outlined,
                    title: l10n.remindersSection,
                    subtitle: l10n.moreRemindersSummary(remindersOn),
                    trailing: remindersBlocked
                        ? Padding(
                            padding: const EdgeInsetsDirectional.only(end: 4),
                            child: Icon(
                              Icons.circle,
                              size: 10,
                              color: Theme.of(context).colorScheme.error,
                            ),
                          )
                        : null,
                    onTap: () => context.push('/settings/reminders'),
                  ),
                SettingsRow(
                  icon: Icons.translate_outlined,
                  title: l10n.languageLabel,
                  subtitle: locale == null
                      ? l10n.languageFollowSystem
                      : _localeEndonym(locale),
                  onTap: () async {
                    final choice = await showAdaptiveSheet<_LangChoice>(
                      context: context,
                      showDragHandle: true,
                      isScrollControlled: true,
                      builder: (_) => _LanguagePicker(current: locale),
                    );
                    if (choice != null) {
                      await ref
                          .read(localeOverrideProvider.notifier)
                          .set(choice.locale);
                    }
                  },
                ),
                const _FirstWeekdayRow(),
                // Chooses the phone's third bottom tab; the sidebar has both.
                if (!DesktopShellScope.isActive(context))
                  SettingsRow(
                    icon: Icons.tab_outlined,
                    title: l10n.thirdTab,
                    subtitle: referencePinned
                        ? l10n.projectsInMore
                        : l10n.referenceInReview,
                    trailingText: referencePinned
                        ? l10n.reference
                        : l10n.navProjects,
                    onTap: () async {
                      final choice = await showAdaptiveSheet<bool>(
                        context: context,
                        showDragHandle: true,
                        builder: (sheet) => SafeArea(
                          child: ListView(
                            shrinkWrap: true,
                            children: [
                              ListTile(
                                dense: isDesktop,
                                title: Text(
                                  l10n.thirdTab,
                                  style: Theme.of(sheet).textTheme.titleLarge,
                                ),
                              ),
                              RadioGroup<bool>(
                                groupValue: referencePinned,
                                onChanged: (value) =>
                                    Navigator.pop(sheet, value),
                                child: Column(
                                  children: [
                                    RadioListTile(
                                      dense: isDesktop,
                                      value: false,
                                      title: Text(l10n.navProjects),
                                      subtitle: Text(l10n.referenceInReview),
                                    ),
                                    RadioListTile(
                                      dense: isDesktop,
                                      value: true,
                                      title: Text(l10n.reference),
                                      subtitle: Text(l10n.projectsInMore),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                      if (choice != null && context.mounted) {
                        await ref
                            .read(referenceTabEnabledProvider.notifier)
                            .set(choice);
                      }
                    },
                  ),
              ],
            ),
            SettingsGroup(
              label: l10n.moreGroupWorkflow,
              children: [
                SettingsSwitchRow(
                  icon: Icons.star_outline_rounded,
                  title: l10n.todaySettingTitle,
                  subtitle: l10n.todaySettingDescription,
                  value: todayEnabled,
                  onChanged: (on) async {
                    await ref.read(todayEnabledProvider.notifier).set(on);
                    // Show what was just turned on the next time Do opens.
                    if (on) {
                      await ref.read(doViewProvider.notifier).set(DoView.today);
                    }
                  },
                ),
                SettingsSwitchRow(
                  icon: Icons.low_priority,
                  title: l10n.actionPriorities,
                  subtitle: l10n.actionPrioritiesDescription,
                  value:
                      ref.watch(actionPriorityModeProvider) !=
                      ActionPriorityMode.disabled,
                  onChanged: ref
                      .read(actionPriorityModeProvider.notifier)
                      .setEnabled,
                ),
                SettingsSwitchRow(
                  icon: Icons.person_outline,
                  title: l10n.skipDelegationTitle,
                  subtitle: l10n.skipDelegationDescription,
                  value: skipDelegation,
                  onChanged: ref.read(skipDelegationProvider.notifier).set,
                ),
              ],
            ),
            const MenuBarCaptureSettingsGroup(),
            SettingsGroup(
              label: l10n.moreGroupData,
              children: [
                SettingsRow(
                  icon: Icons.cloud_upload_outlined,
                  title: l10n.moreBackupRestore,
                  subtitle: backupSubtitle,
                  trailing: backupHealth == BackupHealth.stale
                      ? Padding(
                          padding: const EdgeInsetsDirectional.only(end: 4),
                          child: Icon(
                            Icons.circle,
                            size: 10,
                            color: Theme.of(context).colorScheme.error,
                          ),
                        )
                      : null,
                  onTap: () => context.push('/settings/backup'),
                ),
                SettingsRow(
                  icon: Icons.move_down_outlined,
                  title: l10n.importFromApp,
                  subtitle: l10n.moreImportSources,
                  onTap: () => context.push('/settings/import'),
                ),
                if (sync != null)
                  SettingsRow(
                    icon: Icons.sync,
                    title: l10n.syncTitle,
                    trailingText: switch (sync) {
                      SyncStatus(loaded: false) => null,
                      SyncStatus(membership: null) => l10n.syncSetUp,
                      SyncStatus(running: true, looking: false) =>
                        l10n.syncSyncing,
                      SyncStatus(
                        issue: SyncIssue.lanPermission ||
                            SyncIssue.lanPermissionBlocked,
                      ) =>
                        l10n.syncLanNeedsAccess,
                      SyncStatus(
                        issue: SyncIssue.lanUnavailable || SyncIssue.lanNoWifi,
                        membership: SyncMembership(
                          location: LanClientLocation(:final hostName),
                        ),
                      ) =>
                        l10n.syncLanWaitingForMac(
                          hostName ?? l10n.syncDeviceNameMac,
                        ),
                      SyncStatus(issue: final _?) => l10n.syncNeedsAttention,
                      _ => l10n.syncRowOn,
                    },
                    onTap: () => context.push('/settings/sync'),
                  ),
                if (isDesktop || kAssistantsOnPhones)
                  SettingsRow(
                    icon: Icons.auto_awesome_outlined,
                    title: l10n.assistantsTitle,
                    trailingText: !assistants.supported
                        ? null
                        : assistants.enabled
                        ? l10n.assistantsRowOn
                        : l10n.moreOff,
                    onTap: () => context.push('/settings/assistants'),
                  ),
                if (calendar != null)
                  SettingsRow(
                    icon: Icons.event_note_outlined,
                    title: l10n.calendarConnectionTitle,
                    trailingText: calendar.issue != null
                        ? l10n.calendarNeedsAttention
                        : calendar.settings.removing
                        ? l10n.calendarRemovalPending
                        : !calendar.settings.connected
                        ? l10n.moreOff
                        : calendar.settings.automatic
                        ? l10n.calendarConnected
                        : l10n.calendarPaused,
                    onTap: () => context.push('/settings/calendar-sync'),
                  ),
              ],
            ),
            SettingsGroup(
              label: l10n.appName,
              children: [
                if (!isDesktop)
                  SettingsRow(
                    icon: Icons.favorite,
                    title: l10n.supportTitle,
                    trailingText: supporter
                        ? l10n.moreSupportTrailingSupporter
                        : l10n.moreSupportTrailing,
                    onTap: () => context.push('/settings/support'),
                  ),
                const FeedbackSettingsRows(),
                SettingsRow(
                  icon: Icons.menu_book_outlined,
                  title: l10n.moreHowGtdWorks,
                  onTap: () => showGtdWorkflowSheet(context),
                ),
                const UpdateSettingsRows(),
                SettingsRow(
                  icon: Icons.info_outline,
                  title: l10n.moreAboutPrivacy,
                  trailingText: version,
                  onTap: () => context.push('/settings/about'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                l10n.settingsFooter,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Endonym (native-language name) for a supported locale. Names read the same
/// regardless of the app's current language, so they live here rather than in
/// the ARB files.
String _localeEndonym(Locale l) => switch (localeToTag(l)) {
  'de' => 'Deutsch',
  'en' => 'English',
  'es' => 'Español',
  'fr' => 'Français',
  'ja' => '日本語',
  'ko' => '한국어',
  'pl' => 'Polski',
  'pt' => 'Português',
  'ru' => 'Русский',
  'zh' => '简体中文',
  'zh-Hant' => '繁體中文',
  _ => l.languageCode,
};

/// "First day of the week": what date pickers start their weeks on.
class _FirstWeekdayRow extends ConsumerWidget {
  const _FirstWeekdayRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = ref.watch(firstWeekdayProvider);
    String dayName(int weekday) {
      final format = DateFormat.EEEE(l10n.dateLocaleName);
      // 1 January 2024 was a Monday.
      return toBeginningOfSentenceCase(
        format.format(DateTime(2024, 1, weekday)),
        l10n.dateLocaleName,
      );
    }

    String label(FirstWeekday day) => switch (day.weekday) {
      null => l10n.firstWeekdaySystem,
      final weekday => dayName(weekday),
    };
    final automatic = l10n.firstWeekdaySystemDetail(
      dayName(firstWeekdayOf(context, ref, automatic: true)),
    );
    return SettingsRow(
      icon: Icons.calendar_view_week_outlined,
      title: l10n.firstWeekdayLabel,
      subtitle: current == FirstWeekday.system ? automatic : label(current),
      onTap: () async {
        final choice = await showAdaptiveSheet<FirstWeekday>(
          context: context,
          showDragHandle: true,
          isScrollControlled: true,
          builder: (sheet) => SafeArea(
            child: ListView(
              shrinkWrap: true,
              children: [
                ListTile(
                  dense: isDesktop,
                  title: Text(
                    l10n.firstWeekdayLabel,
                    style: Theme.of(sheet).textTheme.titleLarge,
                  ),
                ),
                RadioGroup<FirstWeekday>(
                  groupValue: current,
                  onChanged: (value) => Navigator.pop(sheet, value),
                  child: Column(
                    children: [
                      for (final day in FirstWeekday.values)
                        RadioListTile(
                          dense: isDesktop,
                          value: day,
                          title: Text(label(day)),
                          subtitle: day == FirstWeekday.system
                              ? Text(automatic)
                              : null,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
        if (choice != null) {
          await ref.read(firstWeekdayProvider.notifier).set(choice);
        }
      },
    );
  }
}

/// Result of the language sheet. Wraps a nullable [Locale] so "System default"
/// (locale == null) is distinguishable from a dismissed sheet (result == null).
class _LangChoice {
  const _LangChoice(this.locale);
  final Locale? locale;
}

class _LanguagePicker extends StatelessWidget {
  const _LanguagePicker({required this.current});
  final Locale? current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            dense: isDesktop,
            minTileHeight: isDesktop ? 40 : null,
            title: Text(l10n.languageFollowSystem),
            trailing: current == null ? const Icon(Icons.check) : null,
            onTap: () => Navigator.pop(context, const _LangChoice(null)),
          ),
          const Divider(height: 1),
          for (final loc in appSupportedLocales)
            ListTile(
              dense: isDesktop,
              minTileHeight: isDesktop ? 40 : null,
              title: Text(_localeEndonym(loc)),
              trailing:
                  current != null &&
                      current!.languageCode == loc.languageCode &&
                      current!.scriptCode == loc.scriptCode
                  ? const Icon(Icons.check)
                  : null,
              onTap: () => Navigator.pop(context, _LangChoice(loc)),
            ),
        ],
      ),
    );
  }
}
