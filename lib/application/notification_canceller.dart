import '../core/notification_scheduler.dart';

/// The ids scheduled, and the ids showing in the tray, at one moment.
typedef NotificationSnapshot = ({Set<int> scheduled, Set<int> showing});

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
  NotificationCanceller.withSnapshot(
    this._scheduler,
    NotificationSnapshot? snapshot,
  ) : _snapshot = snapshot,
      _loaded = true;

  final NotificationScheduler _scheduler;
  NotificationSnapshot? _snapshot;
  bool _loaded = false;

  /// Ids scheduled or showing, or null when they can't be read.
  static Future<NotificationSnapshot?> snapshot(
    NotificationScheduler scheduler,
  ) async {
    try {
      final pending = await scheduler.getPendingNotifications();
      final active = await scheduler.getActiveNotifications();
      return (
        scheduled: {for (final n in pending) n.id},
        showing: {for (final n in active) n.id},
      );
    } catch (_) {
      return null;
    }
  }

  Future<NotificationSnapshot?> _load() async {
    if (!_loaded) {
      _snapshot = await snapshot(_scheduler);
      _loaded = true;
    }
    return _snapshot;
  }

  Future<void> cancel(int id) async {
    final live = await _load();
    if (live != null &&
        !live.scheduled.contains(id) &&
        !live.showing.contains(id)) {
      return;
    }
    await _cancel(id);
  }

  /// Clears [id] from the tray before it is scheduled for a later time.
  ///
  /// Scheduling replaces a pending request but leaves the notification an
  /// earlier one posted, which would then show the old time until the new
  /// one fires. This also drops a pending request, so schedule after it.
  Future<void> clearShowing(int id) async {
    final live = await _load();
    if (live != null && !live.showing.contains(id)) return;
    await _cancel(id);
  }

  Future<void> _cancel(int id) async {
    await _scheduler.cancel(id);
    _snapshot?.scheduled.remove(id);
    _snapshot?.showing.remove(id);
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
  void scheduled(int id) => _snapshot?.scheduled.add(id);
}
