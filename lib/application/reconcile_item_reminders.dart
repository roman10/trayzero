import '../core/defer_time.dart';
import '../core/notification_intent.dart';
import '../core/notification_scheduler.dart';
import '../core/notification_strings.dart';
import '../domain/calendar_slot.dart';
import '../domain/entities/entities.dart';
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
/// [now] anchors the lead-window check.
/// [strings] is the app-language copy written into each request.
Future<void> reconcileItemReminders(
  Item item, {
  required NotificationScheduler scheduler,
  required NotificationStrings strings,
  required DateTime now,
  required int leadTimeMinutes,
  required int deferSurfaceMinutes,
  // Startup alone supplies validated future Snoozes. Saves deliberately use
  // the empty default so edits/completion still replace or cancel the alarm.
  Set<int> preserveNotificationIds = const {},
  // Shared by a pass over many items; otherwise one per call. It skips
  // cancels of ids that are neither scheduled nor showing.
  NotificationCanceller? canceller,
}) async {
  final cancels = canceller ?? NotificationCanceller(scheduler);
  final dueId = notificationIdFor(item.id, 1);
  final deferId = notificationIdFor(item.id, 2);
  final soonId = notificationIdFor(item.id, 3);
  if (item.status == ItemStatus.done ||
      item.status == ItemStatus.trashed ||
      item.status == ItemStatus.project ||
      item.completedAt != null) {
    for (final id in [dueId, deferId, soonId]) {
      await cancels.cancel(id);
    }
    return;
  }
  // Schedule only when Due is still in the future. A past dueAt must take
  // the cancel branch, not the schedule branch: `scheduler.schedule` drops a
  // past `at` with an early return that skips `zonedSchedule` — and it is
  // `zonedSchedule` that *replaces* the existing notification for an id. So
  // scheduling a now-past dueAt would neither post nor cancel, leaving a
  // previously-armed Due (from when the date was still future) alive to fire
  // at the old time. Reachable by editing a due date backward. Mirrors the
  // Soon/Ready branches, which already guard `isAfter(now)` then else-cancel.
  //
  // An all-day Calendar item (ADR 0019) is due at midnight; its reminder
  // arrives at the same humane morning hour as a date-only defer.
  final allDay = isAllDayCalendarItem(item);
  final dueReminderAt = item.dueAt == null
      ? null
      : allDay
      ? deferReminderAt(item.dueAt!, deferSurfaceMinutes)
      : item.dueAt!;
  if (!(item.dueAt != null && preserveNotificationIds.contains(dueId))) {
    if (dueReminderAt != null && dueReminderAt.isAfter(now)) {
      final title = strings.dueTitle(item.title);
      final body = item.notes ?? '';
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
  // An all-day item has no start time to lead up to.
  final leadMoment = item.dueAt?.subtract(Duration(minutes: leadTimeMinutes));
  if (item.dueAt != null &&
      !allDay &&
      leadTimeMinutes > 0 &&
      leadMoment != null &&
      leadMoment.isAfter(now)) {
    final title = strings.soonTitle(item.title);
    final body = item.notes ?? '';
    await scheduler.schedule(
      id: soonId,
      at: leadMoment,
      title: title,
      body: body,
      // Android: auto-dismiss Soon at dueAt so the tray doesn't hold a
      // stale "upcoming" banner once Due itself fires. iOS ignores this
      // (no equivalent OS property) — the foreground sweep covers iOS.
      timeoutAfter: Duration(minutes: leadTimeMinutes),
      payload: NotificationPayload(
        kind: NotificationKind.soon,
        itemId: item.id,
        title: title,
        body: body,
      ).encode(),
    );
    cancels.scheduled(soonId);
  } else {
    await cancels.cancel(soonId);
  }
  final readyAt = item.deferUntil == null
      ? null
      : deferReminderAt(item.deferUntil!, deferSurfaceMinutes);
  // Retained recurrence anchors must retire a spent Ready notification.
  if (!(item.deferUntil != null && preserveNotificationIds.contains(deferId))) {
    if (readyAt != null && readyAt.isAfter(now)) {
      final title = strings.readyTitle(item.title);
      final body = strings.readyBody;
      // Same "retire when Due fires" trick: when a deferred item also carries
      // a dueAt that lands after Ready surfaces, auto-dismiss Ready at dueAt.
      // Without a dueAt (or with dueAt <= readyAt, which shouldn't happen but
      // we don't trust it) Ready stays until the user touches it.
      final readyTimeout = (item.dueAt != null && item.dueAt!.isAfter(readyAt))
          ? item.dueAt!.difference(readyAt)
          : null;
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
