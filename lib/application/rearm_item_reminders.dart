import '../core/clock.dart';
import '../core/notification_scheduler.dart';
import '../core/notification_strings.dart';
import '../data/repositories/item_repository.dart';
import '../domain/due_reminder_times.dart';
import '../domain/entities/entities.dart';
import 'calendar_sync_service.dart';
import 'migrate_item_reminder_ids.dart';
import 'reconcile_item_reminders.dart';
import 'reminder_inputs.dart';
import 'reminder_overflow.dart';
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
/// [forItems] applies the same rules to items device sync changed.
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
    ReminderOverflow? overflow,
  }) : _items = items,
       _scheduler = scheduler,
       _clock = clock,
       _leadTimeMinutes = leadTimeMinutes,
       _deferSurfaceMinutes = deferSurfaceMinutes,
       _strings = strings,
       _overflow = overflow;

  final ItemRepository _items;
  final NotificationScheduler _scheduler;
  final Clock _clock;
  final int _leadTimeMinutes;
  final int _deferSurfaceMinutes;

  /// Rewriting every request in [strings] is also how a language change
  /// reaches reminders that are already scheduled.
  final NotificationStrings _strings;

  /// Set where the platform limits pending reminders (iOS).
  final ReminderOverflow? _overflow;

  Future<void> call() =>
      _overflow?.duringFullPass(_rearmAll) ?? _rearmAll();

  Future<void> _rearmAll() async {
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
    await _rearm(candidateIds);
  }

  /// The same for [ids] only: items another device changed or removed
  /// (ADR 0020 §4). A removed item's reminders are cancelled. A snooze set
  /// here is kept while the reminder it delays is still due, and dropped
  /// once the other device moved that date into the future, so the moved
  /// reminder is set instead.
  ///
  /// [before] holds items as they were before the sync
  /// ([SyncChanges.itemsBefore]; null for one this device did not hold). An
  /// item listed there is left alone when nothing its reminders read
  /// changed ([reminderInputsChanged]), and a new one when it has no date to
  /// remind of: every schedule and cancel rewrites the whole saved schedule,
  /// so re-arming every item a snapshot or a join wrote grows quadratically.
  /// An item missing from [before] is re-armed.
  Future<void> forItems(
    Iterable<String> ids, {
    Map<String, Item?> before = const {},
  }) async {
    final candidates = {
      for (final id in ids)
        if (!id.startsWith(CalendarSyncService.importedIdPrefix)) id,
    };
    if (candidates.isEmpty) return;
    final current = await _items.getByIds(candidates);
    bool needed(String id) {
      final now = current[id];
      if (now == null || !before.containsKey(id)) return true;
      final was = before[id];
      return was == null
          ? now.dueAt != null || now.deferUntil != null
          : reminderInputsChanged(was, now);
    }

    // Removed items first, right after the pass's snapshot of what is
    // scheduled or showing, which their cancels go through.
    await _rearm([
      for (final id in candidates)
        if (current[id] == null) id,
      for (final id in candidates)
        if (current[id] != null && needed(id)) id,
    ], fromSync: true);
  }

  Future<void> _rearm(
    List<String> candidateIds, {
    bool fromSync = false,
  }) async {
    if (candidateIds.isEmpty) return;

    final pending = await _scheduler.getPendingNotifications();
    final pendingByOwner = pendingSnoozesByOwner(pending);
    // One snapshot for the pass: most candidates need no cancel at all.
    final cancels = NotificationCanceller.withSnapshot(_scheduler, (
      scheduled: {for (final n in pending) n.id},
      showing: {
        for (final n in await _scheduler.getActiveNotifications()) n.id,
      },
    ));
    for (final id in candidateIds) {
      // Re-read current truth before acting (this overlaps the first
      // seconds of use): a concurrent edit / complete wins over the
      // snapshot, and a row deleted meanwhile yields null — never revive
      // its reminder.
      final item = await _items.getById(id);
      if (item == null) {
        // Through the snapshot, which [forItems] takes just before it
        // reaches removed items: blind cancels would each rewrite the saved
        // schedule, for a sync removing many items. A save that brings the
        // row back meanwhile sets its own reminder, which must stay.
        if (fromSync) {
          await cancels.cancelAll([
            for (final salt in [1, 2, 3]) notificationIdFor(id, salt),
          ]);
        }
        continue;
      }
      if (item.completedAt != null && !fromSync) continue;
      final now = _clock.now();
      final snoozed = pendingSnoozedReminderIds(
        pendingByOwner[item.id] ?? const [],
        now: now,
        itemId: item.id,
      );
      if (fromSync) {
        final dueTimes = dueReminderTimes(
          item,
          leadTimeMinutes: _leadTimeMinutes,
          morningMinutes: _deferSurfaceMinutes,
        );
        if (dueTimes?.due.isAfter(now) ?? false) {
          snoozed.remove(notificationIdFor(item.id, 1));
        }
        if (item.deferUntil?.isAfter(now) ?? false) {
          snoozed.remove(notificationIdFor(item.id, 2));
        }
      }
      await _reconcile(item, snoozed, cancels);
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
