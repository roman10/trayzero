import '../core/clock.dart';
import '../core/notification_intent.dart';
import '../core/notification_scheduler.dart';
import 'pending_snoozed_reminders.dart';

/// Reads and cancels an Item's snoozed reminder. A Snooze lives only in the
/// OS schedule of the device it was made on, never in the database
/// (ADR 0034).
final class ItemSnooze {
  ItemSnooze({required NotificationScheduler scheduler, required Clock clock})
    : _scheduler = scheduler,
      _clock = clock;

  final NotificationScheduler _scheduler;
  final Clock _clock;

  /// When [itemId]'s snoozed reminder returns, or null without one.
  Future<DateTime?> until(String itemId) async {
    final snoozed = await _snoozed(itemId);
    return snoozed.isEmpty ? null : snoozed.first.$2.snoozedUntil!.toLocal();
  }

  /// Drops the Snooze. The date it reminds of has passed, so nothing else is
  /// scheduled in its place.
  Future<void> cancel(String itemId) async {
    for (final (id, _) in await _snoozed(itemId)) {
      await _scheduler.cancel(id);
    }
  }

  Future<List<(int, NotificationPayload)>> _snoozed(String itemId) async =>
      snoozedRemindersOf(
        itemId,
        await _scheduler.getPendingNotifications(),
        now: _clock.now(),
      );
}
