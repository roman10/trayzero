import '../core/clock.dart';
import '../core/notification_intent.dart';
import '../core/notification_scheduler.dart';
import '../data/repositories/item_repository.dart';
import '../domain/due_reminder_times.dart';

/// Cancels per-item "Soon:" / "Ready:" notifications that have outlived
/// their meaning — the early-warning banner sitting next to (or instead of)
/// the live "Due:" one for the same item.
///
/// Android mostly retires these itself, through
/// `AndroidNotificationDetails.timeoutAfter` (set in
/// [reconcileItemReminders] when Soon / Ready is scheduled). The sweep covers
/// what that can't: a Soon that posted late, since the timeout counts from
/// then, or a `dueAt` that changed while it was in the tray. On iOS the sweep
/// is the only path: it has no `timeoutAfter` equivalent and `UNUser-
/// NotificationCenter` won't auto-clear a delivered notification later.
///
/// iOS returns the payload of a showing notification; Android does not. There
/// the item and kind are found from the id, which [notificationIdFor] derives
/// from both.
///
/// Runs on app launch and on every `AppLifecycleListener.onResume` —
/// foreground is when the user is about to look at the tray anyway, so
/// "best-effort eventually" is fine for the iOS path. Unawaited from
/// `main()` so it never blocks UI; failures are swallowed by the scheduler
/// impl and logged.
///
/// What counts as stale:
/// - The item was deleted or completed (defensive; the lifecycle paths
///   already cancel by id, but a sweep is cheap insurance).
/// - Kind is `soon` and the item lost its `dueAt`, or its Due reminder's
///   time has passed (Due has already fired).
/// - Kind is `ready` and the item now has a Due reminder whose time has
///   passed (Due took over; the "newly available" framing is irrelevant).
///
/// Standing-reminder kinds (`weeklyReview`, `backup`) are item-less and
/// never stale by this definition — they're skipped.
final class SweepStaleItemNotifications {
  SweepStaleItemNotifications({
    required ItemRepository items,
    required NotificationScheduler scheduler,
    required Clock clock,
    required int deferSurfaceMinutes,
  })  : _items = items,
        _scheduler = scheduler,
        _clock = clock,
        _deferSurfaceMinutes = deferSurfaceMinutes;

  final ItemRepository _items;
  final NotificationScheduler _scheduler;
  final Clock _clock;
  final int _deferSurfaceMinutes;

  Future<void> call() async {
    final active = await _scheduler.getActiveNotifications();
    if (active.isEmpty) return;
    final now = _clock.now();
    Map<int, String>? owners;
    for (final n in active) {
      final NotificationKind kind;
      final String? itemId;
      final payload = NotificationPayload.tryDecode(n.payload);
      if (payload != null) {
        kind = payload.kind;
        itemId = payload.itemId;
        if (itemId == null) continue;
      } else {
        final fromId = switch (itemReminderSaltOf(n.id)) {
          2 => NotificationKind.ready,
          3 => NotificationKind.soon,
          _ => null,
        };
        if (fromId == null) continue;
        kind = fromId;
        // Null when no open item has this id: it was finished or deleted.
        itemId = (owners ??= await _openItemsByReminderId())[n.id];
      }
      // Only item-scoped early-warning kinds are candidates. Due is
      // never stale (it IS the surviving banner). Standing kinds have
      // no item to consult.
      if (kind != NotificationKind.soon && kind != NotificationKind.ready) {
        continue;
      }
      final item = itemId == null ? null : await _items.getById(itemId);
      if (item == null || item.completedAt != null) {
        await _scheduler.cancel(n.id);
        continue;
      }
      // Only when Due fires matters here, not how far ahead Soon did.
      final dueFiresAt = dueReminderTimes(
        item,
        leadTimeMinutes: 0,
        morningMinutes: _deferSurfaceMinutes,
      )?.due;
      final isStale = switch (kind) {
        NotificationKind.soon =>
          dueFiresAt == null || !dueFiresAt.isAfter(now),
        NotificationKind.ready =>
          dueFiresAt != null && !dueFiresAt.isAfter(now),
        _ => false,
      };
      if (isStale) await _scheduler.cancel(n.id);
    }
  }

  /// The Ready and Soon ids of every open item.
  Future<Map<int, String>> _openItemsByReminderId() async => {
    for (final id in await _items.openItemIds())
      for (final salt in const [2, 3]) notificationIdFor(id, salt): id,
  };
}
