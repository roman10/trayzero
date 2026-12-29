import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:timezone/timezone.dart' as tz;

import '../app/notification_strings.dart';
import '../core/apple_reminders_gateway.dart';
import 'prepare_apple_reminders_import.dart';
import '../core/app_review.dart';
import '../core/clock.dart';
import '../core/things_snapshot_reader.dart';
import '../core/due_status.dart';
import '../core/home_widget_bridge.dart';
import '../core/platform_capabilities.dart' show hasMacWidgets;
import '../core/id_generator.dart';
import '../core/notification_scheduler.dart';
import '../core/notification_strings.dart';
import '../core/result.dart';
import '../core/system_settings.dart';
import '../core/week.dart';
import '../data/db/distinct_rows.dart';
import '../data/providers.dart';
import '../domain/entities/entities.dart';
import '../domain/project_availability.dart';
import '../domain/project_sequence.dart';
import '../domain/tags.dart';
import '../features/settings/settings_controller.dart';
import 'backup_service.dart';
import 'add_agenda_item.dart';
import 'add_project_next_action.dart';
import 'add_project_reference.dart';
import 'change_project_status.dart';
import 'start_weekly_review.dart';
import 'save_weekly_review_step.dart';
import 'finish_weekly_review.dart';
import 'find_project_needing_next_step.dart';
import 'batch_delete_items.dart';
import 'capture_item.dart';
import 'capture_shared_text.dart';
import 'check_exact_alarm_permission.dart';
import 'check_notification_permission.dart';
import 'checklist_from_notes.dart';
import 'complete_item.dart';
import 'complete_past_appointments.dart';
import 'convert_to_project.dart';
import 'create_project.dart';
import 'current_time.dart';
import 'delete_item.dart';
import 'drain_external_queue.dart';
import 'export_backup.dart';
import 'find_next_project_step.dart';
import 'finish_daily_review.dart';
import 'import_backup.dart';
import 'import_from_app.dart';
import 'item_snooze.dart';
import 'purge_trash.dart';
import 'restore_trashed_item.dart';
import 'trash_item.dart';
import 'undo_process_decision.dart';
import 'mark_project_reviewed.dart';
import 'manage_tags.dart';
import 'maybe_request_app_review.dart';
import 'next_actions_widget.dart';
import 'move_item_to_next_actions.dart';
import 'move_item_to_project.dart';
import 'open_notification_settings.dart';
import 'process_inbox_decision.dart';
import 'launch_item_rearm.dart';
import 'rearm_item_reminders.dart';
import 'rearm_on_permission_granted.dart';
import 'rearm_on_setting_change.dart';
import 'rearm_on_time_zone_change.dart';
import 'limited_notification_scheduler.dart';
import 'reminder_overflow.dart';
import 'restore_item_reminders.dart';
import 'rearm_standing_reminders.dart';
import 'relocalize_reminders.dart';
import 'reorder_project_actions.dart';
import 'request_exact_alarm_permission.dart';
import 'request_notification_permission.dart';
import 'save_item.dart';
import 'schedule_backup_reminder.dart';
import 'schedule_weekly_review_reminder.dart';
import 'set_today_focus.dart';
import 'skip_inbox_item.dart';
import 'sweep_stale_item_notifications.dart';
import 'today_widget_snapshot.dart';

/// Re-export the data-layer DI so features depend on a single
/// application-facing facade rather than reaching into data/ directly.
export '../data/providers.dart';

final startWeeklyReviewProvider = Provider<StartWeeklyReview>(
  (ref) => StartWeeklyReview(
    reviews: ref.watch(reviewRepositoryProvider),
    clock: ref.watch(clockProvider),
    ids: ref.watch(idGeneratorProvider),
  ),
);
final saveWeeklyReviewStepProvider = Provider<SaveWeeklyReviewStep>(
  (ref) => SaveWeeklyReviewStep(ref.watch(reviewRepositoryProvider)),
);
final finishWeeklyReviewProvider = Provider<FinishWeeklyReview>(
  (ref) => FinishWeeklyReview(
    reviews: ref.watch(reviewRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);
final incompleteWeeklyReviewProvider = StreamProvider<ReviewLog?>(
  (ref) => ref.watch(reviewRepositoryProvider).watchIncompleteWeekly(),
);

/// The unfinished Weekly Review that opening the review would resume, or
/// null when the next start is fresh (none, or too old to resume).
final resumableWeeklyReviewProvider = Provider.autoDispose<ReviewLog?>((ref) {
  final review = ref.watch(incompleteWeeklyReviewProvider).valueOrNull;
  if (review == null) return null;
  final now = ref.watch(currentTimeProvider);
  return isResumableWeeklyReview(review, now) ? review : null;
});

/// The last finished Weekly Review, or null before the first one.
final latestWeeklyReviewProvider = StreamProvider<ReviewLog?>(
  (ref) => ref.watch(reviewRepositoryProvider).watchLatestCompletedWeekly(),
);
final reviewItemsProvider = StreamProvider.autoDispose<List<Item>>(
  (ref) => ref.watch(itemRepositoryProvider).watchActiveForReview(),
);
final addProjectNextActionProvider = Provider<AddProjectNextAction>(
  (ref) => AddProjectNextAction(
    projects: ref.watch(projectRepositoryProvider),
    saveItem: ref.watch(saveItemProvider),
    clock: ref.watch(clockProvider),
    ids: ref.watch(idGeneratorProvider),
  ),
);
final addProjectReferenceProvider = Provider<AddProjectReference>(
  (ref) => AddProjectReference(
    database: ref.watch(databaseProvider),
    projects: ref.watch(projectRepositoryProvider),
    saveItem: ref.watch(saveItemProvider),
    attachments: ref.watch(attachmentRepositoryProvider),
    clock: ref.watch(clockProvider),
    ids: ref.watch(idGeneratorProvider),
  ),
);

final changeProjectStatusProvider = Provider<ChangeProjectStatus>(
  (ref) => ChangeProjectStatus(
    projects: ref.watch(projectRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

final captureItemProvider = Provider<CaptureItem>(
  (ref) => CaptureItem(
    items: ref.watch(itemRepositoryProvider),
    clock: ref.watch(clockProvider),
    ids: ref.watch(idGeneratorProvider),
    reconcileReminders: ref.watch(saveItemProvider).reconcileReminders,
    database: ref.watch(databaseProvider),
    tags: ref.watch(manageTagsProvider),
  ),
);

final captureSharedTextProvider = Provider<CaptureSharedText>(
  (ref) => CaptureSharedText(
    items: ref.watch(itemRepositoryProvider),
    clock: ref.watch(clockProvider),
    ids: ref.watch(idGeneratorProvider),
  ),
);

final manageTagsProvider = Provider<ManageTags>(
  (ref) => ManageTags(
    database: ref.watch(databaseProvider),
    tags: ref.watch(tagRepositoryProvider),
    clock: ref.watch(clockProvider),
    ids: ref.watch(idGeneratorProvider),
  ),
);

final addAgendaItemProvider = Provider<AddAgendaItem>(
  (ref) => AddAgendaItem(
    database: ref.watch(databaseProvider),
    items: ref.watch(itemRepositoryProvider),
    tags: ref.watch(tagRepositoryProvider),
    clock: ref.watch(clockProvider),
    ids: ref.watch(idGeneratorProvider),
  ),
);

final setTodayFocusProvider = Provider<SetTodayFocus>(
  (ref) => SetTodayFocus(
    items: ref.watch(itemRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

final finishDailyReviewProvider = Provider<FinishDailyReview>(
  (ref) => FinishDailyReview(
    database: ref.watch(databaseProvider),
    items: ref.watch(itemRepositoryProvider),
    reviews: ref.watch(reviewRepositoryProvider),
    clock: ref.watch(clockProvider),
    ids: ref.watch(idGeneratorProvider),
  ),
);

final markProjectReviewedProvider = Provider<MarkProjectReviewed>(
  (ref) => MarkProjectReviewed(
    projects: ref.watch(projectRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

final maybeRequestAppReviewProvider = Provider<MaybeRequestAppReview>(
  (ref) => MaybeRequestAppReview(
    prompter: ref.watch(appReviewPrompterProvider),
    store: ref.watch(reviewPromptStoreProvider),
    clock: ref.watch(clockProvider),
  ),
);

final recordAppActiveDayProvider = Provider<RecordAppActiveDay>(
  (ref) => RecordAppActiveDay(
    store: ref.watch(reviewPromptStoreProvider),
    clock: ref.watch(clockProvider),
  ),
);

final saveItemProvider = Provider<SaveItem>(
  (ref) => SaveItem(
    items: ref.watch(itemRepositoryProvider),
    scheduler: ref.watch(notificationSchedulerProvider),
    clock: ref.watch(clockProvider),
    leadTimeMinutes: ref.watch(reminderLeadTimeProvider),
    deferSurfaceMinutes: ref.watch(deferSurfaceMinutesProvider),
    strings: ref.watch(notificationStringsProvider),
  ),
);

final itemSnoozeProvider = Provider<ItemSnooze>(
  (ref) => ItemSnooze(
    scheduler: ref.watch(notificationSchedulerProvider),
    clock: ref.watch(clockProvider),
  ),
);

final completeItemProvider = Provider<CompleteItem>(
  (ref) => CompleteItem(
    items: ref.watch(itemRepositoryProvider),
    scheduler: ref.watch(notificationSchedulerProvider),
    clock: ref.watch(clockProvider),
    saveItem: ref.watch(saveItemProvider),
  ),
);

final completePastAppointmentsProvider = Provider<CompletePastAppointments>(
  (ref) => CompletePastAppointments(
    items: ref.watch(itemRepositoryProvider),
    completeItem: ref.watch(completeItemProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// Applies Today widget completions and Siri captures queued outside the
/// app (ADR 0009). One instance, so overlapping drains coalesce.
/// Publishes the Mac's Next actions widget (ADR 0036).
final nextActionsWidgetProvider = Provider<NextActionsWidget>((ref) {
  final widget = NextActionsWidget(
    bridge: ref.watch(homeWidgetBridgeProvider),
    items: ref.watch(itemRepositoryProvider),
    projects: ref.watch(projectRepositoryProvider),
    sections: ref.watch(projectSectionRepositoryProvider),
    clock: ref.watch(clockProvider),
    todayEnabled: () => ref.read(todayEnabledProvider),
    priorityFirst: () =>
        ref.read(actionPriorityModeProvider) == ActionPriorityMode.highestFirst,
  );
  ref.onDispose(widget.dispose);
  return widget;
});

final drainExternalQueueProvider = Provider<DrainExternalQueue>((ref) {
  final bridge = ref.watch(homeWidgetBridgeProvider);
  final items = ref.watch(itemRepositoryProvider);
  final clock = ref.watch(clockProvider);
  return DrainExternalQueue(
    bridge: bridge,
    items: items,
    completeItem: ref.watch(completeItemProvider),
    captureItem: ref.watch(captureItemProvider),
    publishTodayAfterCompletion: () async {
      if (hasMacWidgets) {
        await ref.read(nextActionsWidgetProvider).publish();
        return;
      }
      // The database can commit a widget action while the app is backgrounded
      // and the reactive publisher is waiting for a foreground frame.
      final now = clock.now().toLocal();
      final today = _startOfDay(now);
      if (!ref.read(todayEnabledProvider)) {
        await bridge.publishToday(TodayWidgetSnapshot.off(today));
        return;
      }
      final inactive = inactiveProjectIds(
        await ref.read(projectRepositoryProvider).watchAll().first,
      );
      final focused = withoutInactiveProjectItems(
        await items.getFocused(since: today),
        inactive,
      );
      final (actions, waiting, calendar) = await (
        items.watchByStatus(ItemStatus.nextAction, now: now).first,
        items.watchByStatus(ItemStatus.waiting).first,
        items.watchCalendar().first,
      ).wait;
      await bridge.publishToday(
        ref.read(todayEnabledProvider)
            ? buildTodayWidgetSnapshot(
                focused,
                now,
                priorityFirst:
                    ref.read(actionPriorityModeProvider) ==
                    ActionPriorityMode.highestFirst,
                nextActions: withoutInactiveProjectItems(actions, inactive),
                waiting: waiting,
                calendar: calendar,
              )
            : TodayWidgetSnapshot.off(today),
      );
    },
  );
});

final reopenItemProvider = Provider<ReopenItem>(
  (ref) => ReopenItem(
    items: ref.watch(itemRepositoryProvider),
    saveItem: ref.watch(saveItemProvider),
  ),
);

final undoCompleteProvider = Provider<UndoComplete>(
  (ref) => UndoComplete(
    items: ref.watch(itemRepositoryProvider),
    saveItem: ref.watch(saveItemProvider),
  ),
);

final findProjectNeedingNextStepProvider =
    Provider<FindProjectNeedingNextStep>(
      (ref) => FindProjectNeedingNextStep(
        items: ref.watch(itemRepositoryProvider),
        projects: ref.watch(projectRepositoryProvider),
      ),
    );

final deleteItemProvider = Provider<DeleteItem>(
  (ref) => DeleteItem(
    items: ref.watch(itemRepositoryProvider),
    attachments: ref.watch(attachmentRepositoryProvider),
    scheduler: ref.watch(notificationSchedulerProvider),
  ),
);

final trashItemProvider = Provider<TrashItem>(
  (ref) => TrashItem(
    items: ref.watch(itemRepositoryProvider),
    scheduler: ref.watch(notificationSchedulerProvider),
    clock: ref.watch(clockProvider),
  ),
);

final restoreTrashedItemProvider = Provider<RestoreTrashedItem>(
  (ref) => RestoreTrashedItem(
    items: ref.watch(itemRepositoryProvider),
    saveItem: ref.watch(saveItemProvider),
  ),
);

final purgeTrashProvider = Provider<PurgeTrash>(
  (ref) => PurgeTrash(
    items: ref.watch(itemRepositoryProvider),
    deleteItem: ref.watch(deleteItemProvider),
  ),
);

final batchDeleteItemsProvider = Provider<BatchDeleteItems>(
  (ref) => BatchDeleteItems(
    items: ref.watch(itemRepositoryProvider),
    attachments: ref.watch(attachmentRepositoryProvider),
    scheduler: ref.watch(notificationSchedulerProvider),
  ),
);

final skipInboxItemProvider = Provider<SkipInboxItem>(
  (ref) => SkipInboxItem(
    items: ref.watch(itemRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

final checklistFromNotesProvider = Provider<ChecklistFromNotes>(
  (ref) => ChecklistFromNotes(
    database: ref.watch(databaseProvider),
    items: ref.watch(itemRepositoryProvider),
    checklists: ref.watch(checklistRepositoryProvider),
    saveItem: ref.watch(saveItemProvider),
  ),
);

final convertToProjectProvider = Provider<ConvertToProject>(
  (ref) => ConvertToProject(
    database: ref.watch(databaseProvider),
    projects: ref.watch(projectRepositoryProvider),
    items: ref.watch(itemRepositoryProvider),
    saveItem: ref.watch(saveItemProvider),
    clock: ref.watch(clockProvider),
    ids: ref.watch(idGeneratorProvider),
  ),
);

final createProjectProvider = Provider<CreateProject>(
  (ref) => CreateProject(
    database: ref.watch(databaseProvider),
    projects: ref.watch(projectRepositoryProvider),
    saveItem: ref.watch(saveItemProvider),
    clock: ref.watch(clockProvider),
    ids: ref.watch(idGeneratorProvider),
  ),
);

final moveItemToProjectProvider = Provider<MoveItemToProject>(
  (ref) => MoveItemToProject(saveItem: ref.watch(saveItemProvider)),
);

final moveItemToNextActionsProvider = Provider<MoveItemToNextActions>(
  (ref) => MoveItemToNextActions(
    items: ref.watch(itemRepositoryProvider),
    saveItem: ref.watch(saveItemProvider),
  ),
);

final findNextProjectStepProvider = Provider<FindNextProjectStep>(
  (ref) => FindNextProjectStep(
    sections: ref.watch(projectSectionRepositoryProvider),
    items: ref.watch(itemRepositoryProvider),
    projects: ref.watch(projectRepositoryProvider),
  ),
);

final reorderProjectActionsProvider = Provider<ReorderProjectActions>(
  (ref) => ReorderProjectActions(
    items: ref.watch(itemRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

final processInboxDecisionProvider = Provider<ProcessInboxDecisionUseCase>(
  (ref) => ProcessInboxDecisionUseCase(
    saveItem: ref.watch(saveItemProvider),
    trashItem: ref.watch(trashItemProvider),
    completeItem: ref.watch(completeItemProvider),
    convertToProject: ref.watch(convertToProjectProvider),
  ),
);

final undoProcessDecisionProvider = Provider<UndoProcessDecision>(
  (ref) => UndoProcessDecision(
    saveItem: ref.watch(saveItemProvider),
    restoreTrashedItem: ref.watch(restoreTrashedItemProvider),
    undoComplete: ref.watch(undoCompleteProvider),
    referenceSections: ref.watch(referenceSectionRepositoryProvider),
    somedaySections: ref.watch(somedaySectionRepositoryProvider),
  ),
);

/// Everything that shapes all item reminders right now, as the launch gate
/// records it (see [launchItemRearmConditions]).
final launchItemRearmConditionsProvider = Provider<Future<String> Function()>(
  (ref) => () async {
    final scheduler = ref.read(notificationSchedulerProvider);
    final info = await PackageInfo.fromPlatform();
    return launchItemRearmConditions(
      build: '${info.version}+${info.buildNumber}',
      leadTimeMinutes: ref.read(reminderLeadTimeProvider),
      deferSurfaceMinutes: ref.read(deferSurfaceMinutesProvider),
      timeZone: tz.local.name,
      locale: ref.read(notificationLocaleProvider).toLanguageTag(),
      notificationPermission: (await scheduler.permissionStatus()).name,
      exactAlarms: await scheduler.canScheduleExactAlarms(),
    );
  },
);

final launchItemRearmGateProvider = Provider<LaunchItemRearmGate>(
  (ref) => LaunchItemRearmGate(
    ref.watch(sharedPreferencesProvider),
    ref.watch(clockProvider),
  ),
);

/// Re-arms reminders when notifications or exact alarms get allowed while
/// the app runs. Seeded at launch and read again on resume and after each
/// permission request.
final rearmOnPermissionGrantedProvider = Provider<RearmOnPermissionGranted>(
  (ref) => RearmOnPermissionGranted(
    scheduler: ref.watch(notificationSchedulerProvider),
    rearmItems: () => ref.read(rearmItemRemindersProvider).call(),
    rearmStanding: () => ref.read(rearmStandingRemindersProvider).call(),
    gate: ref.watch(launchItemRearmGateProvider),
    conditions: ref.watch(launchItemRearmConditionsProvider),
  ),
);

/// Read by Settings after a reminder's timing changes.
final rearmOnSettingChangeProvider = Provider<RearmOnSettingChange>(
  (ref) => RearmOnSettingChange(
    rearmItems: () => ref.read(rearmItemRemindersProvider).call(),
    gate: ref.watch(launchItemRearmGateProvider),
    conditions: () => ref.read(launchItemRearmConditionsProvider)(),
  ),
);

/// Follows a time zone change on resume.
final rearmOnTimeZoneChangeProvider = Provider<RearmOnTimeZoneChange>(
  (ref) => RearmOnTimeZoneChange(
    refreshLists: () => rereadAllRows(ref.read(databaseProvider)),
    rearmItems: () => ref.read(rearmItemRemindersProvider).call(),
    rearmStanding: () => ref.read(rearmStandingRemindersProvider).call(),
    gate: ref.watch(launchItemRearmGateProvider),
    conditions: ref.watch(launchItemRearmConditionsProvider),
  ),
);

final requestNotificationPermissionProvider =
    Provider<RequestNotificationPermission>(
      (ref) => RequestNotificationPermission(
        scheduler: ref.watch(notificationSchedulerProvider),
        onRequested: ref.watch(rearmOnPermissionGrantedProvider).observe,
      ),
    );

final checkNotificationPermissionProvider =
    Provider<CheckNotificationPermission>(
      (ref) => CheckNotificationPermission(
        scheduler: ref.watch(notificationSchedulerProvider),
      ),
    );

final checkExactAlarmPermissionProvider = Provider<CheckExactAlarmPermission>(
  (ref) => CheckExactAlarmPermission(
    scheduler: ref.watch(notificationSchedulerProvider),
  ),
);

final openNotificationSettingsProvider = Provider<OpenNotificationSettings>(
  (ref) =>
      OpenNotificationSettings(settings: ref.watch(systemSettingsProvider)),
);

final requestExactAlarmPermissionProvider =
    Provider<RequestExactAlarmPermission>(
      (ref) => RequestExactAlarmPermission(
        scheduler: ref.watch(notificationSchedulerProvider),
        onRequested: ref.watch(rearmOnPermissionGrantedProvider).observe,
      ),
    );

/// Reactive notification-permission status for display surfaces (the
/// Settings tile). Invalidated on app resume so a grant made in the OS
/// settings app is reflected when the user returns. Reads fail-open
/// (granted) so a transient read error never shows a false "blocked".
final notificationPermissionStatusProvider =
    FutureProvider.autoDispose<NotificationPermission>((ref) async {
      final res = await ref.watch(checkNotificationPermissionProvider).call();
      return switch (res) {
        Ok(:final value) => value,
        Err() => NotificationPermission.granted,
      };
    });

final scheduleWeeklyReviewReminderProvider =
    Provider<ScheduleWeeklyReviewReminder>(
      (ref) => ScheduleWeeklyReviewReminder(
        scheduler: ref.watch(notificationSchedulerProvider),
        clock: ref.watch(clockProvider),
        strings: ref.watch(notificationStringsProvider),
      ),
    );

final cancelWeeklyReviewReminderProvider = Provider<CancelWeeklyReviewReminder>(
  (ref) => CancelWeeklyReviewReminder(
    scheduler: ref.watch(notificationSchedulerProvider),
  ),
);

final scheduleBackupReminderProvider = Provider<ScheduleBackupReminder>(
  (ref) => ScheduleBackupReminder(
    scheduler: ref.watch(notificationSchedulerProvider),
    clock: ref.watch(clockProvider),
    strings: ref.watch(notificationStringsProvider),
  ),
);

final cancelBackupReminderProvider = Provider<CancelBackupReminder>(
  (ref) =>
      CancelBackupReminder(scheduler: ref.watch(notificationSchedulerProvider)),
);

/// Re-arms the enabled standing reminders on launch (see
/// [RearmStandingReminders]). Read once from `main()` after notifications
/// init and the first frame.
final rearmStandingRemindersProvider = Provider<RearmStandingReminders>(
  (ref) => RearmStandingReminders(
    scheduler: ref.watch(notificationSchedulerProvider),
    scheduleWeeklyReview: ref.watch(scheduleWeeklyReviewReminderProvider),
    scheduleBackup: ref.watch(scheduleBackupReminderProvider),
    weeklyReviewEnabled: ref.watch(weeklyReviewReminderProvider),
    backupEnabled: ref.watch(backupReminderEnabledProvider),
  ),
);

/// Finishes when the app's initial standing reminder reconciliation has
/// settled. Settings uses this to keep a user change ordered after startup.
final startupStandingRemindersProvider = Provider<Future<void>>(
  (_) => Future<void>.value(),
);

/// Read from `main()` on launch and resume; null where nothing is limited.
final topUpItemRemindersProvider = Provider<TopUpItemReminders?>((ref) {
  final overflow = ref.watch(reminderOverflowProvider);
  if (overflow == null) return null;
  return TopUpItemReminders(
    scheduler: ref.watch(notificationSchedulerProvider),
    overflow: overflow,
    rearm: ref.watch(rearmItemRemindersProvider).call,
  );
});

/// Re-arms every active dated item's reminder on launch (see
/// [RearmItemReminders]) — heals a restored backup / Google Tasks import and
/// any OEM-wiped alarm. Read once from `main()` after notifications init,
/// off the critical path; not watched by the UI.
final rearmItemRemindersProvider = Provider<RearmItemReminders>(
  (ref) => RearmItemReminders(
    items: ref.watch(itemRepositoryProvider),
    scheduler: ref.watch(notificationSchedulerProvider),
    clock: ref.watch(clockProvider),
    leadTimeMinutes: ref.watch(reminderLeadTimeProvider),
    deferSurfaceMinutes: ref.watch(deferSurfaceMinutesProvider),
    strings: ref.watch(notificationStringsProvider),
    overflow: ref.watch(reminderOverflowProvider),
  ),
);

/// Read from `main()` whenever the reminder language changes.
final relocalizeRemindersProvider = Provider<RelocalizeReminders>(
  (ref) => RelocalizeReminders(
    scheduler: ref.watch(notificationSchedulerProvider),
    labels: ref.watch(notificationStringsProvider).labels,
    rearmItems: ref.watch(rearmItemRemindersProvider),
    rearmStanding: ref.watch(rearmStandingRemindersProvider),
  ),
);

/// Foreground sweep of stale "Soon:" / "Ready:" notifications (see
/// [SweepStaleItemNotifications]). It clears what Android's
/// `timeoutAfter`-based auto-dismiss misses, and is iOS's only cleanup.
/// Read from `main()` and from the app's resume hook; not watched by the UI.
final sweepStaleItemNotificationsProvider =
    Provider<SweepStaleItemNotifications>(
  (ref) => SweepStaleItemNotifications(
    items: ref.watch(itemRepositoryProvider),
    scheduler: ref.watch(notificationSchedulerProvider),
    clock: ref.watch(clockProvider),
    deferSurfaceMinutes: ref.watch(deferSurfaceMinutesProvider),
  ),
);

final exportBackupProvider = Provider<ExportBackup>(
  (ref) => ExportBackup(backup: ref.watch(backupServiceProvider)),
);

final importBackupProvider = Provider<ImportBackup>(
  (ref) => ImportBackup(
    backup: ref.watch(backupServiceProvider),
    reconcileReminders: RestoreItemReminders(
      items: ref.watch(itemRepositoryProvider),
      scheduler: ref.watch(notificationSchedulerProvider),
      clock: ref.watch(clockProvider),
      leadTimeMinutes: ref.watch(reminderLeadTimeProvider),
      deferSurfaceMinutes: ref.watch(deferSurfaceMinutesProvider),
      strings: ref.watch(notificationStringsProvider),
    ).call,
  ),
);

// ---- Canonical read-model streams -------------------------------------------
// Derived views over the repositories. Application-level read models the UI
// watches; the UI never queries repositories directly for these.

final areasProvider = StreamProvider<List<Area>>(
  (ref) => ref.watch(areaRepositoryProvider).watchAll(),
);

/// Auto-disposed: each opened item would otherwise keep its query alive.
final attachmentsForItemProvider =
    StreamProvider.autoDispose.family<List<Attachment>, String>(
      (ref, id) => ref.watch(attachmentRepositoryProvider).watchForItem(id),
    );

/// App-wide map of itemId -> attachment counts, watched by list cards for the
/// media indicator. One stream instead of one per card.
final attachmentSummariesProvider =
    StreamProvider<Map<String, AttachmentSummary>>(
      (ref) => ref.watch(attachmentRepositoryProvider).watchSummaries(),
    );

/// App-wide map of Item id → checklist (ADR 0037), watched by cards and the
/// editor. One stream instead of one per card.
final checklistsProvider = StreamProvider<Map<String, Checklist>>(
  (ref) => ref.watch(checklistRepositoryProvider).watchByItem(),
);

/// One Item's checklist, empty when it has none.
final checklistOfProvider = Provider.autoDispose.family<Checklist, String>(
  (ref, itemId) => ref.watch(
    checklistsProvider.select((m) => m.valueOrNull?[itemId] ?? Checklist.empty),
  ),
);

final inboxItemsProvider = StreamProvider<List<Item>>(
  (ref) => ref.watch(itemRepositoryProvider).watchInbox(),
);

final inboxWidgetSnapshotProvider = StreamProvider<InboxWidgetSnapshot>(
  (ref) => ref.watch(itemRepositoryProvider).watchInboxWidget(),
);

final inboxCountProvider = StreamProvider<int>(
  (ref) => ref.watch(itemRepositoryProvider).watchInboxCount(),
);

final keptItemCountProvider = StreamProvider<int>(
  (ref) => ref.watch(itemRepositoryProvider).watchKeptCount(),
);

final nextActionsSourceProvider = StreamProvider<List<Item>>(
  (ref) => ref.watch(itemRepositoryProvider).watchByStatus(ItemStatus.nextAction),
);

/// Ids of Projects that are not active; their actions are not available.
final inactiveProjectIdsProvider =
    Provider.autoDispose<AsyncValue<Set<String>>>(
      (ref) => ref.watch(projectsProvider).whenData(inactiveProjectIds),
    );

/// Next actions of active Projects and of no Project.
final _activeNextActionsProvider =
    Provider.autoDispose<AsyncValue<List<Item>>>((ref) {
      final source = ref.watch(nextActionsSourceProvider);
      final inactive = ref.watch(inactiveProjectIdsProvider);
      if (inactive.hasError) {
        return AsyncError(inactive.error!, inactive.stackTrace!);
      }
      if (!inactive.hasValue) return const AsyncLoading();
      return source.whenData(
        (items) => withoutInactiveProjectItems(items, inactive.value!),
      );
    });

typedef _NextActionGroups = ({List<Item> available, List<Item> upcoming});

/// Keep the database subscription stable while the clock changes. Refresh
/// exactly at the next defer, and on clock ticks/resume, without a DB write.
final _nextActionGroupsProvider =
    Provider.autoDispose<AsyncValue<_NextActionGroups>>((ref) {
      ref.watch(currentTimeProvider);
      // A database emission may arrive between clock ticks; use the actual
      // instant when filtering and scheduling its next transition.
      final now = ref.watch(clockProvider).now();
      final source = ref.watch(_activeNextActionsProvider);
      return source.whenData((items) {
        DateTime? next;
        final available = <Item>[];
        final upcoming = <Item>[];
        for (final item in items) {
          final defer = item.deferUntil;
          if (defer == null || !defer.isAfter(now)) {
            available.add(item);
          } else {
            upcoming.add(item);
            if (next == null || defer.isBefore(next)) next = defer;
          }
        }
        if (next != null) {
          final cancel = ref.read(clockProvider).scheduleAt(next, () {
            ref.read(currentTimeProvider.notifier).refresh();
          });
          ref.onDispose(cancel);
        }
        return (available: available, upcoming: upcoming);
      });
    });

final _sequentialProjectStepsProvider = StreamProvider<List<Item>>(
  (ref) => ref.watch(itemRepositoryProvider).watchSequentialProjectSteps(),
);

final _projectPhasesProvider = StreamProvider.autoDispose<Map<String, List<Section>>>(
  (ref) => ref.watch(projectSectionRepositoryProvider).watchPhases(),
);

/// Next actions waiting their turn in a sequential Project
/// (`domain/project_sequence.dart`).
final queuedStepIdsProvider = Provider.autoDispose<AsyncValue<Set<String>>>(
  (ref) {
    final phases = ref.watch(_projectPhasesProvider);
    final steps = ref.watch(_sequentialProjectStepsProvider);
    if (phases.hasError) return AsyncError(phases.error!, phases.stackTrace!);
    if (!phases.hasValue) return const AsyncLoading();
    return steps.whenData(
      (items) => queuedStepIds(items, phases: phases.requireValue),
    );
  },
);

/// [_nextActionGroupsProvider] without queued steps. A deferred current step
/// stays in upcoming; the steps queued behind it stay hidden.
final _sequencedNextActionGroupsProvider =
    Provider.autoDispose<AsyncValue<_NextActionGroups>>((ref) {
      final groups = ref.watch(_nextActionGroupsProvider);
      final queued = ref.watch(queuedStepIdsProvider);
      final todayEnabled = ref.watch(todayEnabledProvider);
      if (queued.hasError) return AsyncError(queued.error!, queued.stackTrace!);
      if (!queued.hasValue) return const AsyncLoading();
      return groups.whenData(
        (g) => (
          available: withoutQueuedSteps(
            g.available,
            queued.value!,
            todayEnabled: todayEnabled,
          ),
          upcoming: withoutQueuedSteps(
            g.upcoming,
            queued.value!,
            todayEnabled: todayEnabled,
          ),
        ),
      );
    });

/// The available next actions: started, and not queued behind an earlier
/// step of a sequential Project. Every "what can I do now" surface reads
/// this; Search and the Project screen show all Items.
final nextActionsProvider = Provider.autoDispose<AsyncValue<List<Item>>>(
  (ref) => ref
      .watch(_sequencedNextActionGroupsProvider)
      .whenData((groups) => groups.available),
);

final upcomingNextActionsProvider =
    Provider.autoDispose<AsyncValue<List<Item>>>(
      (ref) => ref.watch(_sequencedNextActionGroupsProvider).whenData((groups) {
        return [...groups.upcoming]..sort((a, b) {
          final byStart = a.deferUntil!.compareTo(b.deferUntil!);
          return byStart != 0 ? byStart : a.title.compareTo(b.title);
        });
      }),
    );

/// Next actions (started or upcoming) left out because they are queued, for
/// the Do tab's hint. The Do filters narrow them in `engage_controller.dart`.
final hiddenQueuedStepsProvider = Provider.autoDispose<AsyncValue<List<Item>>>((
  ref,
) {
  final all = ref.watch(_nextActionGroupsProvider);
  final shown = ref.watch(_sequencedNextActionGroupsProvider);
  if (all.hasError) return AsyncError(all.error!, all.stackTrace!);
  if (shown.hasError) return AsyncError(shown.error!, shown.stackTrace!);
  final allGroups = all.valueOrNull;
  final shownGroups = shown.valueOrNull;
  if (allGroups == null || shownGroups == null) return const AsyncLoading();
  final shownIds = {
    for (final i in [...shownGroups.available, ...shownGroups.upcoming]) i.id,
  };
  return AsyncData([
    for (final i in [...allGroups.available, ...allGroups.upcoming])
      if (!shownIds.contains(i.id)) i,
  ]);
});

final waitingForProvider = StreamProvider<List<Item>>(
  (ref) => ref.watch(itemRepositoryProvider).watchByStatus(ItemStatus.waiting),
);

final somedayProvider = StreamProvider<List<Item>>(
  (ref) => ref.watch(itemRepositoryProvider).watchByStatus(ItemStatus.someday),
);

/// Open Items per status, for the counts that only need a number.
final openItemCountsProvider = StreamProvider<Map<ItemStatus, int>>(
  (ref) => ref.watch(itemRepositoryProvider).watchOpenCountsByStatus(),
);

final referenceProvider = StreamProvider<List<Item>>(
  (ref) =>
      ref.watch(itemRepositoryProvider).watchByStatus(ItemStatus.reference),
);

final completedThisWeekProvider = StreamProvider.autoDispose<List<Item>>((ref) {
  final since = ref.watch(currentTimeProvider.select(startOfWeek));
  return ref.watch(itemRepositoryProvider).watchCompletedSince(since);
});

/// Scheduled Calendar items ordered by dueAt.
final _calendarSourceProvider = StreamProvider<List<Item>>(
  (ref) => ref.watch(itemRepositoryProvider).watchCalendar(),
);

final _reviewCalendarProvider = StreamProvider.autoDispose<List<Item>>(
  (ref) =>
      ref.watch(itemRepositoryProvider).watchCalendar(includeDeadlines: true),
);

/// What the date picker shows for one day (issue #12).
enum DatePickerEntryKind { scheduled, allDay, due }

/// One thing already on a day: a Calendar item, or the deadline of an open
/// next action or active project.
class DatePickerEntry {
  const DatePickerEntry({
    required this.id,
    required this.title,
    required this.at,
    required this.kind,
  });

  /// The item's or project's id, so the one being edited can be left out.
  final String id;
  final String title;
  final DateTime at;
  final DatePickerEntryKind kind;
}

/// Everything dated, keyed by local day (midnight): Calendar items in time
/// order, then deadlines (open next actions with a Due by date and active
/// projects' due dates). Feeds the date picker's dots and day list.
final datePickerDaysProvider =
    Provider.autoDispose<Map<DateTime, List<DatePickerEntry>>>((ref) {
      final items =
          ref.watch(_reviewCalendarProvider).valueOrNull ?? const <Item>[];
      final projects =
          ref.watch(activeProjectsProvider).valueOrNull ?? const <Project>[];
      final entries = <DatePickerEntry>[
        for (final item in items)
          DatePickerEntry(
            id: item.id,
            title: item.title,
            at: item.dueAt!,
            kind: item.status != ItemStatus.calendar
                ? DatePickerEntryKind.due
                : item.isAllDay
                ? DatePickerEntryKind.allDay
                : DatePickerEntryKind.scheduled,
          ),
        for (final project in projects)
          if (project.dueAt case final due?)
            DatePickerEntry(
              id: project.id,
              title: project.title,
              at: due,
              kind: DatePickerEntryKind.due,
            ),
      ];
      entries.sort((a, b) {
        final deadline = (a.kind == DatePickerEntryKind.due ? 1 : 0)
            .compareTo(b.kind == DatePickerEntryKind.due ? 1 : 0);
        if (deadline != 0) return deadline;
        final time = a.at.compareTo(b.at);
        return time != 0 ? time : a.title.compareTo(b.title);
      });
      final byDay = <DateTime, List<DatePickerEntry>>{};
      for (final entry in entries) {
        final d = entry.at;
        (byDay[DateTime(d.year, d.month, d.day)] ??= []).add(entry);
      }
      return byDay;
    });

/// Items whose due day is in the past — they need rescheduling, completing,
/// or dropping (GTD: a missed hard date is a decision, not a notification).
final pastDueItemsProvider = Provider.autoDispose<List<Item>>((ref) {
  final now = ref.watch(currentTimeProvider);
  final all = ref.watch(_reviewCalendarProvider).valueOrNull ?? const [];
  return all
      .where((i) => dueStatusOf(i.dueAt!, now).phase == DuePhase.overdue)
      .toList();
});

/// Today + upcoming due items — the live hard landscape.
final calendarItemsProvider = Provider.autoDispose<List<Item>>((ref) {
  final now = ref.watch(currentTimeProvider);
  final all = ref.watch(_reviewCalendarProvider).valueOrNull ?? const [];
  return all
      .where((i) => dueStatusOf(i.dueAt!, now).phase != DuePhase.overdue)
      .toList();
});

/// The hard-landscape band shown on the Do ("Engage") screen: calendar
/// items due today or already overdue. GTD's Engage step is "calendar
/// first, then next actions", so these surface on the same screen the user
/// picks work from — separate from, and unaffected by, the discretionary
/// context/energy/time filters. Upcoming calendar items stay on Review only.
///
/// Order: most-overdue first, then today. `_calendarSourceProvider` is
/// already sorted by `dueAt` ascending and every overdue date precedes
/// every today date, so a phase filter preserves that exact order.
final engageCalendarBandProvider = Provider.autoDispose<List<Item>>((ref) {
  final now = ref.watch(currentTimeProvider);
  final all = ref.watch(_calendarSourceProvider).valueOrNull ?? const [];
  return all
      .where((i) => dueStatusOf(i.dueAt!, now).phase != DuePhase.upcoming)
      .toList();
});

/// Items finished since local midnight; Today counts those that were due
/// today as done even if never focused (calendar items are on Today by
/// definition).
final completedTodayProvider = StreamProvider.autoDispose<List<Item>>((ref) {
  final since = ref.watch(currentTimeProvider.select(_startOfDay));
  return ref.watch(itemRepositoryProvider).watchCompletedSince(since);
});

/// Items focused for Today, carried over from earlier days, or completed
/// today after being focused (ADR 0007). Re-queried at local midnight.
final focusedItemsSourceProvider = StreamProvider.autoDispose<List<Item>>((
  ref,
) {
  final since = ref.watch(currentTimeProvider.select(_startOfDay));
  return ref.watch(itemRepositoryProvider).watchFocused(since: since);
});

/// [focusedItemsSourceProvider] without the open Items of inactive Projects.
final focusedItemsProvider = Provider.autoDispose<AsyncValue<List<Item>>>((
  ref,
) {
  final source = ref.watch(focusedItemsSourceProvider);
  final inactive = ref.watch(inactiveProjectIdsProvider);
  if (inactive.hasError) {
    return AsyncError(inactive.error!, inactive.stackTrace!);
  }
  if (!inactive.hasValue) return const AsyncLoading();
  return source.whenData(
    (items) => withoutInactiveProjectItems(items, inactive.value!),
  );
});

/// Mirrors focused items to the widget when the app changes them.
final todayWidgetSnapshotProvider = Provider.autoDispose<TodayWidgetSnapshot?>((
  ref,
) {
  final now = ref.watch(currentTimeProvider);
  if (!ref.watch(todayEnabledProvider)) {
    final local = now.toLocal();
    return TodayWidgetSnapshot.off(
      DateTime(local.year, local.month, local.day),
    );
  }
  final items = ref.watch(focusedItemsProvider).valueOrNull;
  if (items == null) return null;
  return buildTodayWidgetSnapshot(
    items,
    now,
    priorityFirst:
        ref.watch(actionPriorityModeProvider) ==
        ActionPriorityMode.highestFirst,
    nextActions: ref.watch(nextActionsProvider).valueOrNull,
    waiting: ref.watch(waitingForProvider).valueOrNull,
    calendar: ref.watch(_calendarSourceProvider).valueOrNull,
  );
});

DateTime _startOfDay(DateTime now) => DateTime(now.year, now.month, now.day);

/// Latest finished daily plan; Today offers the plan card until one exists
/// for the current day.
final latestDailyReviewProvider = StreamProvider<ReviewLog?>(
  (ref) => ref.watch(reviewRepositoryProvider).watchLatestCompletedDaily(),
);

/// Last action activity per Project id, for stalled-project detection.
final projectActivityProvider = StreamProvider.autoDispose<Map<String, DateTime>>(
  (ref) => ref.watch(itemRepositoryProvider).watchProjectActivity(),
);

final projectsProvider = StreamProvider<List<Project>>(
  (ref) => ref.watch(projectRepositoryProvider).watchAll(),
);

/// The default context of one Project (ADR 0027), or null for none.
final projectDefaultContextProvider = Provider.autoDispose
    .family<String?, String>(
      (ref, projectId) => ref.watch(
        projectsProvider.select(
          (projects) => projects.valueOrNull
              ?.where((p) => p.id == projectId)
              .firstOrNull
              ?.defaultContextId,
        ),
      ),
    );

final activeProjectsProvider = StreamProvider<List<Project>>(
  (ref) =>
      ref.watch(projectRepositoryProvider).watchByStatus(ProjectStatus.active),
);

final activeProjectCountProvider = StreamProvider<int>(
  (ref) => ref
      .watch(projectRepositoryProvider)
      .watchCountByStatus(ProjectStatus.active),
);

/// Active destinations, plus the assigned project so it can be kept or cleared.
final projectChoicesProvider = Provider.autoDispose
    .family<AsyncValue<List<Project>>, String?>((ref, currentId) {
      return ref.watch(projectsProvider).whenData((projects) => [
        ...projects.where(
          (p) => p.id == currentId && p.status != ProjectStatus.active,
        ),
        ...projects.where((p) => p.status == ProjectStatus.active),
      ]);
    });

final contextsProvider = StreamProvider<List<GtdContext>>(
  (ref) => ref.watch(contextRepositoryProvider).watchAll(),
);

/// Every tag, alphabetical (ADR 0010).
final tagsProvider = StreamProvider<List<Tag>>(
  (ref) => ref.watch(tagRepositoryProvider).watchAll(),
);

/// App-wide map of Item id → tag ids, watched by cards and filters. One
/// stream instead of one per card, like [attachmentSummariesProvider].
final itemTagIdsProvider = StreamProvider<Map<String, List<String>>>(
  (ref) => ref.watch(tagRepositoryProvider).watchItemTagIds(),
);

/// Open Items per tag id, for the Tags screen.
final tagOpenCountsProvider = StreamProvider.autoDispose<Map<String, int>>(
  (ref) => ref.watch(tagRepositoryProvider).watchOpenCounts(),
);

/// One Agenda per person tag (ADR 0010), built from the open Items. Empty
/// while no tag is a person, which hides the Review tab's Agendas bucket.
final agendasProvider = Provider.autoDispose<List<Agenda>>((ref) {
  final tags = ref.watch(tagsProvider).valueOrNull ?? const [];
  if (!tags.any((t) => t.isPerson)) return const [];
  return buildAgendas(
    tags: tags,
    items: ref.watch(reviewItemsProvider).valueOrNull ?? const [],
    itemTags: ref.watch(itemTagIdsProvider).valueOrNull ?? const {},
  );
});

/// Open-Item counts per status for every Project id: the Projects list's
/// tile read model, one query instead of one per tile.
final projectStatusCountsProvider =
    StreamProvider.autoDispose<Map<String, Map<ItemStatus, int>>>(
  (ref) => ref.watch(itemRepositoryProvider).watchProjectStatusCounts(),
);

final projectItemsProvider =
    StreamProvider.autoDispose.family<List<Item>, String>(
  (ref, id) => ref.watch(itemRepositoryProvider).watchForProject(id),
);

/// One project's sections in display order (ADR 0015).
final projectSectionListProvider =
    StreamProvider.autoDispose.family<List<Section>, String>(
  (ref, id) => ref.watch(projectSectionRepositoryProvider).watchForProject(id),
);

/// Every project section's title by id, for the Project label on cards.
final projectSectionTitlesProvider =
    StreamProvider.autoDispose<Map<String, String>>(
  (ref) => ref.watch(projectSectionRepositoryProvider).watchTitles(),
);

/// Completion history for one project. Kept separate from
/// [projectItemsProvider] so the active lists never pay for done rows.
final completedProjectItemsProvider =
    StreamProvider.autoDispose.family<List<Item>, String>(
  (ref, id) => ref.watch(itemRepositoryProvider).watchCompletedForProject(id),
);

final importFromAppProvider = Provider<ImportFromApp>(
  (ref) => ImportFromApp(
    thingsReader: ref.watch(thingsSnapshotReaderProvider),
    database: ref.watch(databaseProvider),
    items: ref.watch(itemRepositoryProvider),
    projects: ref.watch(projectRepositoryProvider),
    contexts: ref.watch(contextRepositoryProvider),
    tags: ref.watch(tagRepositoryProvider),
    ids: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
    deleteItems: ref.watch(batchDeleteItemsProvider),
    reconcileReminders: ref.watch(saveItemProvider).reconcileReminders,
    morningMinutes: ref.watch(deferSurfaceMinutesProvider),
  ),
);

final prepareAppleRemindersImportProvider = Provider<PrepareAppleRemindersImport>(
  (ref) => PrepareAppleRemindersImport(ref.watch(appleRemindersGatewayProvider)),
);

final referenceSectionsProvider = StreamProvider.autoDispose<Map<String, String>>(
  (ref) => ref.watch(referenceSectionRepositoryProvider).watchSections(),
);
final referenceFilingsProvider = StreamProvider.autoDispose<Map<String, String>>(
  (ref) => ref.watch(referenceSectionRepositoryProvider).watchFilings(),
);

/// Someday / Maybe's sections, id → name (ADR 0025).
final somedaySectionsProvider = StreamProvider.autoDispose<Map<String, String>>(
  (ref) => ref.watch(somedaySectionRepositoryProvider).watchSections(),
);

/// Which Someday section each filed Item is in, item id → section id.
final somedayFilingsProvider = StreamProvider.autoDispose<Map<String, String>>(
  (ref) => ref.watch(somedaySectionRepositoryProvider).watchFilings(),
);
