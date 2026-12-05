import '../core/clock.dart';
import '../core/notification_scheduler.dart';
import '../core/notification_strings.dart';
import '../data/repositories/item_repository.dart';
import '../domain/entities/entities.dart';
import 'calendar_sync_service.dart';
import 'migrate_item_reminder_ids.dart';
import 'reconcile_item_reminders.dart';
import 'pending_snoozed_reminders.dart';
import 'notification_canceller.dart';

/// On app launch, re-schedule the Due:/Soon:/Ready: reminder for every
/// active dated item.
///
/// `SaveItem` is the only thing that schedules item reminders, so an item
/// written by any other path keeps no alarm: a restored backup / Google
/// Tasks import (`BackupService.import` upserts in bulk), and any pending
/// alarm an OEM force-stop wiped (the documented final failure in
/// `LocalNotificationScheduler`). Re-arming here heals all of them, and
/// shares `reconcileItemReminders` with `SaveItem` so the rules can't drift.
///
/// Idempotent: deterministic `notificationIdFor` ids, so a re-run just
/// replaces the existing alarm, and the scheduler's past-time DROP guard
/// skips items whose moment already passed — stale history never spams.
/// Pending, unexpired Snoozes are the exception: preserve the explicit alert
/// override from the OS payload while leaving the Item's dates untouched.
///
/// Runs unawaited after launch, so the loop overlaps the first seconds of
/// use. It therefore re-reads each candidate by id immediately before
/// acting, instead of trusting the initial list snapshot: a concurrent
/// edit / complete / delete must win, and a row removed mid-loop must not
/// have its reminder revived. SQLite returns only candidate IDs so the pass
/// does not load undated items. Saves already reconcile newly dated items.
///
/// Requests still pending under an older notification-id scheme are first
/// moved onto the current ids ([migrateItemReminderIds]).
///
/// Imported calendar events (`cal-` id prefix) are skipped: they came from
/// the user's real calendar, which already alerts, so Trayzero nagging too
/// would be wrong — the same boundary [CalendarSyncService.mirrorOut] draws.
final class RearmItemReminders {
  RearmItemReminders({
    required ItemRepository items,
    required NotificationScheduler scheduler,
    required Clock clock,
    required int leadTimeMinutes,
    required int deferSurfaceMinutes,
    NotificationStrings strings = NotificationStrings.english,
  }) : _items = items,
       _scheduler = scheduler,
       _clock = clock,
       _leadTimeMinutes = leadTimeMinutes,
       _deferSurfaceMinutes = deferSurfaceMinutes,
       _strings = strings;

  final ItemRepository _items;
  final NotificationScheduler _scheduler;
  final Clock _clock;
  final int _leadTimeMinutes;
  final int _deferSurfaceMinutes;

  /// Rewriting every request in [strings] is also how a language change
  /// reaches reminders that are already scheduled.
  final NotificationStrings _strings;

  Future<void> call() async {
    await migrateItemReminderIds(
      pending: await _scheduler.getPendingNotifications(),
      items: _items,
      scheduler: _scheduler,
      now: _clock.now(),
      reconcile: _reconcile,
    );
    final candidateIds = await _items.reminderCandidateIds(
      importedCalendarIdPrefix: CalendarSyncService.importedIdPrefix,
    );
    if (candidateIds.isEmpty) return;

    final pending = await _scheduler.getPendingNotifications();
    final pendingByOwner = pendingSnoozesByOwner(pending);
    // One snapshot for the pass: most candidates need no cancel at all.
    final cancels = NotificationCanceller.withSnapshot(_scheduler, {
      for (final n in pending) n.id,
      for (final n in await _scheduler.getActiveNotifications()) n.id,
    });
    for (final id in candidateIds) {
      // Re-read current truth before acting (this overlaps the first
      // seconds of use): a concurrent edit / complete wins over the
      // snapshot, and a row deleted meanwhile yields null — never revive
      // its reminder.
      final item = await _items.getById(id);
      if (item == null || item.completedAt != null) continue;
      await _reconcile(
        item,
        pendingSnoozedReminderIds(
          pendingByOwner[item.id] ?? const [],
          now: _clock.now(),
          itemId: item.id,
        ),
        cancels,
      );
    }
  }

  Future<void> _reconcile(
    Item item,
    Set<int> preserveIds, [
    NotificationCanceller? cancels,
  ]) => reconcileItemReminders(
    item,
    scheduler: _scheduler,
    strings: _strings,
    now: _clock.now(),
    leadTimeMinutes: _leadTimeMinutes,
    deferSurfaceMinutes: _deferSurfaceMinutes,
    preserveNotificationIds: preserveIds,
    canceller: cancels,
  );
}
