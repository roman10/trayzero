import '../core/notification_scheduler.dart';

/// Cancels only notifications that exist: scheduled, or showing in the tray.
///
/// On Android every cancel makes flutter_local_notifications re-read and
/// rewrite its whole saved schedule on the main thread, even for an id that
/// was never scheduled, so a pass over many items grows quadratically. One
/// snapshot of what is scheduled or showing turns most cancels into no-ops.
/// Cancelling a showing notification still clears it from the tray.
///
/// If the snapshot can't be read, every cancel goes through, as before.
class NotificationCanceller {
  NotificationCanceller(this._scheduler);

  /// Starts from a snapshot taken once for a whole pass.
  NotificationCanceller.withSnapshot(this._scheduler, Set<int>? live)
    : _live = live,
      _loaded = true;

  final NotificationScheduler _scheduler;
  Set<int>? _live;
  bool _loaded = false;

  /// Ids scheduled or showing, or null when they can't be read.
  static Future<Set<int>?> snapshot(NotificationScheduler scheduler) async {
    try {
      final pending = await scheduler.getPendingNotifications();
      final active = await scheduler.getActiveNotifications();
      return {for (final n in pending) n.id, for (final n in active) n.id};
    } catch (_) {
      return null;
    }
  }

  Future<void> cancel(int id) async {
    if (!_loaded) {
      _live = await snapshot(_scheduler);
      _loaded = true;
    }
    final live = _live;
    if (live != null && !live.contains(id)) return;
    await _scheduler.cancel(id);
    live?.remove(id);
  }

  Future<void> cancelAll(Iterable<int> ids) async {
    for (final id in ids) {
      await cancel(id);
    }
  }

  /// Cancels the Due, Ready and Soon reminders of item [itemId].
  Future<void> cancelItem(String itemId) => cancelAll([
    for (final salt in [1, 2, 3]) notificationIdFor(itemId, salt),
  ]);

  /// Records an id scheduled during the pass, so a later cancel reaches it.
  void scheduled(int id) => _live?.add(id);
}
