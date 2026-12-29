import '../core/defer_time.dart';
import '../core/notification_intent.dart';
import '../core/notification_scheduler.dart';
import '../core/notification_strings.dart';
import '../domain/due_reminder_times.dart';
import '../domain/entities/entities.dart';
import 'next_occurrence_reminders.dart';
import 'notification_canceller.dart';

/// Reconciles one item's Due:/Soon:/Ready: reminders against its current
/// dates: schedule when the anchor is set, cancel the matching id when it is
/// not. The three salts mirror [SaveItem]'s original inline block (1 = Due,
/// 2 = Ready/defer, 3 = Soon/lead).
///
/// Extracted from [SaveItem] so the launch re-arm ([RearmItemReminders]) can
/// apply the *identical* logic to a stored item without re-persisting it —
/// `SaveItem` is otherwise the only thing that schedules item reminders, so a
/// restored backup / Google Tasks import and any OEM-wiped alarm would stay
/// silent.
///
/// A reminder still showing from an earlier date is cleared when its id is
/// scheduled again, so the tray never holds a "Due" for a time the item no
/// longer has.
///
/// [now] anchors the lead-window check.
/// [strings] is the app-language copy written into each request.
Future<void> reconcileItemReminders(
  Item item, {
  required NotificationScheduler scheduler,
  required NotificationStrings strings,
  required DateTime now,
  required int leadTimeMinutes,
  required int deferSurfaceMinutes,
  // Startup, and a save that leaves the dates alone, supply validated future
  // Snoozes. Other saves deliberately use the empty default, so a new date or
  // a completion still replaces or cancels the alarm.
  Set<int> preserveNotificationIds = const {},
  // Shared by a pass over many items; otherwise one per call. It skips
  // cancels of ids that are neither scheduled nor showing.
  NotificationCanceller? canceller,
}) async {
  final cancels = canceller ?? NotificationCanceller(scheduler);
  final dueId = notificationIdFor(item.id, 1);
  final deferId = notificationIdFor(item.id, 2);
  final soonId = notificationIdFor(item.id, 3);
  if (!canRemind(item)) {
    for (final id in [dueId, deferId, soonId]) {
      await cancels.cancel(id);
    }
    return;
  }
  // Done is offered on Due and Soon; from a closed app it sets the next
  // occurrence's reminders from this (ADR 0031).
  final next = nextOccurrenceSeed(
    item,
    strings: strings,
    leadTimeMinutes: leadTimeMinutes,
    deferSurfaceMinutes: deferSurfaceMinutes,
  );
  final dueTimes = dueReminderTimes(
    item,
    leadTimeMinutes: leadTimeMinutes,
    morningMinutes: deferSurfaceMinutes,
  );
  final dueReminderAt = dueTimes?.due;
  // Schedule only when Due is still in the future. A past one must take
  // the cancel branch, not the schedule branch: `scheduler.schedule` drops a
  // past `at` with an early return that skips `zonedSchedule` — and it is
  // `zonedSchedule` that *replaces* the existing notification for an id. So
  // scheduling a now-past dueAt would neither post nor cancel, leaving a
  // previously-armed Due (from when the date was still future) alive to fire
  // at the old time. Reachable by editing a due date backward. Mirrors the
  // Soon/Ready branches, which already guard `isAfter(now)` then else-cancel.
  if (!(item.dueAt != null && preserveNotificationIds.contains(dueId))) {
    if (dueReminderAt != null && dueReminderAt.isAfter(now)) {
      final title = strings.dueTitle(item.title);
      final body = item.notes ?? '';
      await cancels.clearShowing(dueId);
      await scheduler.schedule(
        id: dueId,
        at: dueReminderAt,
        title: title,
        body: body,
        payload: NotificationPayload(
          kind: NotificationKind.due,
          itemId: item.id,
          title: title,
          body: body,
          next: next,
          minutesOfDay: dueReminderAt.hour * 60 + dueReminderAt.minute,
          wholeDay: item.dueIsDate,
        ).encode(),
      );
      cancels.scheduled(dueId);
    } else {
      await cancels.cancel(dueId);
    }
  }
  // Pre-due "Soon:" tickler. Only when a lead time is configured and the
  // lead moment is still in the future — if the lead window has already
  // passed (lead larger than time-until-due, or due itself past) we skip
  // it; the due reminder above is handled independently.
  final soonAt = dueTimes?.soon;
  if (soonAt != null && soonAt.isAfter(now)) {
    final title = strings.soonTitle(item.title);
    final body = item.notes ?? '';
    await cancels.clearShowing(soonId);
    await scheduler.schedule(
      id: soonId,
      at: soonAt,
      title: title,
      body: body,
      // Android: auto-dismiss Soon when Due fires so the tray doesn't hold a
      // stale "upcoming" banner once Due itself fires. The OS counts this
      // from when Soon posts, so ReminderAlarmReceiver.kt shortens it for a
      // late alarm, and ReminderBootReceiver.kt for one a restart held back.
      // iOS ignores this (no equivalent OS property) —
      // the foreground sweep covers iOS.
      timeoutAfter: dueTimes!.due.difference(soonAt),
      payload: NotificationPayload(
        kind: NotificationKind.soon,
        itemId: item.id,
        title: title,
        body: body,
        next: next,
      ).encode(),
    );
    cancels.scheduled(soonId);
  } else {
    await cancels.cancel(soonId);
  }
  final readyAt = item.deferUntil == null
      ? null
      : deferReminderAt(
          item.deferUntil!,
          deferSurfaceMinutes,
          dateOnly: item.deferIsDate,
        );
  // Retained recurrence anchors must retire a spent Ready notification.
  if (!(item.deferUntil != null && preserveNotificationIds.contains(deferId))) {
    // A start and a due day that are the same would alert twice at the same
    // minute; Due says more, so it goes alone.
    if (readyAt != null && readyAt.isAfter(now) && readyAt != dueReminderAt) {
      final title = strings.readyTitle(item.title);
      final body = strings.readyBody;
      // Same "retire when Due fires" trick: when a deferred item also carries
      // a Due that fires after Ready surfaces, auto-dismiss Ready then.
      // Without one, Ready stays until the user touches it.
      final readyTimeout =
          (dueReminderAt != null && dueReminderAt.isAfter(readyAt))
          ? dueReminderAt.difference(readyAt)
          : null;
      await cancels.clearShowing(deferId);
      await scheduler.schedule(
        id: deferId,
        at: readyAt,
        title: title,
        body: body,
        timeoutAfter: readyTimeout,
        payload: NotificationPayload(
          kind: NotificationKind.ready,
          itemId: item.id,
          title: title,
          body: body,
        ).encode(),
      );
      cancels.scheduled(deferId);
    } else {
      await cancels.cancel(deferId);
    }
  }
}

/// Whether [item] can still remind: finished Items and Project rows do not.
bool canRemind(Item item) =>
    item.status != ItemStatus.done &&
    item.status != ItemStatus.trashed &&
    item.status != ItemStatus.project &&
    item.completedAt == null;
