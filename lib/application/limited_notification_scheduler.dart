import 'package:synchronized/synchronized.dart';

import '../core/notification_intent.dart';
import '../core/notification_scheduler.dart';
import 'calendar_sync_service.dart';
import 'reminder_overflow.dart';

/// How many item reminders may be pending at once on iOS.
///
/// iOS keeps 64 pending notifications per app and silently discards the
/// rest, by the order they were added and not by when they fire. The gap
/// leaves room for the weekly review and backup reminders with their
/// Snoozes, and for item Snoozes made from the Lock Screen, which a
/// background isolate schedules without going through this class.
const iosItemReminderLimit = 50;

/// Keeps the item reminders that fire soonest when not all of them fit.
///
/// A new reminder takes the place of the pending one that fires last, or is
/// left out when it would itself be last. [ReminderOverflow] records what
/// was left out, and [TopUpItemReminders] schedules it once there is room.
///
/// The plugin does not report when a pending request fires, so each item
/// request carries it in its payload ([NotificationPayload.firesAt]).
///
/// Never left out or replaced:
/// - Snoozes, which the person asked for and which exist nowhere else;
/// - reminders on imported calendar events, which re-arming skips, so they
///   would not come back;
/// - standing reminders, which have reserved ids and pass straight through.
class LimitedNotificationScheduler implements NotificationScheduler {
  LimitedNotificationScheduler(
    this._inner,
    this._overflow, {
    this.limit = iosItemReminderLimit,
  });

  final NotificationScheduler _inner;
  final ReminderOverflow _overflow;
  final int limit;

  /// Making room reads the pending requests and then changes them. Cancels
  /// take the same lock, so one made after a schedule also lands after it.
  final _lock = Lock();

  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
    String? channelId,
    String? channelName,
    ScheduleRepeat repeat = ScheduleRepeat.once,
    String? payload,
    Duration? timeoutAfter,
  }) {
    assert(
      channelId == null && channelName == null,
      'Every reminder uses the one reminder channel.',
    );
    final decoded = NotificationPayload.tryDecode(payload);
    final isItem = decoded?.itemId != null;
    return _lock.synchronized(() async {
      if (isItem && !await _makeRoom(id, at, decoded!)) return;
      final newPayload = isItem ? decoded!.firingAt(at).encode() : payload;
      return _inner.schedule(
        id: id,
        at: at,
        title: title,
        body: body,
        repeat: repeat,
        payload: newPayload,
        timeoutAfter: timeoutAfter,
      );
    });
  }

  /// Whether request [id] may be scheduled at [at], after cancelling later
  /// ones if needed.
  Future<bool> _makeRoom(
    int id,
    DateTime at,
    NotificationPayload payload,
  ) async {
    final List<_Pending> others;
    try {
      others = [
        for (final p in await _pendingItems(_inner))
          if (p.id != id) p,
      ];
    } catch (_) {
      // Unknown is not full: schedule as if there were no limit.
      return true;
    }
    var excess = others.length + 1 - limit;
    if (excess <= 0) return true;

    final replaceable = others.where((p) => p.replaceable).toList()
      ..sort(_latestFirst);
    for (final last in replaceable) {
      if (excess <= 0) break;
      final lastAt = last.at;
      if (!_isProtected(payload) && lastAt != null && !lastAt.isAfter(at)) {
        // This one fires last. Its id may still hold an earlier time.
        await _inner.cancel(id);
        await _overflow.leftOut(at);
        return false;
      }
      // Recorded first: a kill in between costs a spare pass, not a reminder.
      await _overflow.leftOut(lastAt ?? at);
      await _inner.cancel(last.id);
      excess--;
    }
    return true;
  }

  @override
  Future<void> cancel(int id) => _lock.synchronized(() => _inner.cancel(id));

  @override
  Future<void> cancelAll() => _lock.synchronized(_inner.cancelAll);

  @override
  Future<void> init() => _inner.init();

  @override
  Future<void> setLabels(NotificationLabels labels) => _inner.setLabels(labels);

  @override
  Future<NotificationPermission> permissionStatus() =>
      _inner.permissionStatus();

  @override
  Future<NotificationPermission> requestPermission() =>
      _inner.requestPermission();

  @override
  Future<bool> canScheduleExactAlarms() => _inner.canScheduleExactAlarms();

  @override
  Future<bool> requestExactAlarmsPermission() =>
      _inner.requestExactAlarmsPermission();

  @override
  Future<List<ActiveNotification>> getActiveNotifications() =>
      _inner.getActiveNotifications();

  @override
  Future<List<PendingNotification>> getPendingNotifications() =>
      _inner.getPendingNotifications();

  @override
  Stream<NotificationActionEvent> get responses => _inner.responses;

  @override
  Future<NotificationActionEvent?> takeLaunchResponse() =>
      _inner.takeLaunchResponse();
}

/// Schedules left-out item reminders once there is room for them, or once
/// one that fires later holds a place. Runs on launch and resume, and costs
/// nothing while every reminder fits.
class TopUpItemReminders {
  TopUpItemReminders({
    required NotificationScheduler scheduler,
    required ReminderOverflow overflow,
    required Future<void> Function() rearm,
    this.limit = iosItemReminderLimit,
  }) : _scheduler = scheduler,
       _overflow = overflow,
       _rearm = rearm;

  final NotificationScheduler _scheduler;
  final ReminderOverflow _overflow;
  final Future<void> Function() _rearm;
  final int limit;
  bool _running = false;

  Future<void> call() async {
    final leftOut = _overflow.earliest;
    if (leftOut == null || _running) return;
    _running = true;
    try {
      final pending = await _pendingItems(_scheduler);
      final hasPlace =
          pending.length < limit ||
          pending.any(
            (p) => p.replaceable && (p.at?.isAfter(leftOut) ?? true),
          );
      if (hasPlace) await _rearm();
    } finally {
      _running = false;
    }
  }
}

typedef _Pending = ({int id, DateTime? at, bool replaceable});

Future<List<_Pending>> _pendingItems(NotificationScheduler scheduler) async {
  final items = <_Pending>[];
  for (final request in await scheduler.getPendingNotifications()) {
    final payload = NotificationPayload.tryDecode(request.payload);
    if (payload?.itemId == null) continue;
    items.add((
      id: request.id,
      at: payload!.snoozedUntil ?? payload.firesAt,
      replaceable: !_isProtected(payload),
    ));
  }
  return items;
}

bool _isProtected(NotificationPayload payload) =>
    payload.snoozedUntil != null ||
    payload.itemId!.startsWith(CalendarSyncService.importedIdPrefix);

/// A request from a build that did not write its time comes first: the
/// re-arm after an update schedules it again if it still belongs.
int _latestFirst(_Pending a, _Pending b) {
  final (at, bt) = (a.at, b.at);
  if (at == null || bt == null) {
    return (at == null ? 0 : 1) - (bt == null ? 0 : 1);
  }
  return bt.compareTo(at);
}
