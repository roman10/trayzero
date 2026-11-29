import '../core/clock.dart';
import '../core/notification_intent.dart';
import '../core/notification_scheduler.dart';
import '../core/notification_strings.dart';

const int backupReminderId = 990002;

final class ScheduleBackupReminder {
  ScheduleBackupReminder({
    required NotificationScheduler scheduler,
    required Clock clock,
    NotificationStrings strings = NotificationStrings.english,
  })  : _scheduler = scheduler,
        _clock = clock,
        _strings = strings;

  final NotificationScheduler _scheduler;
  final Clock _clock;
  final NotificationStrings _strings;

  // The body names the real path (More → Backup & restore); tapping the
  // notification opens that screen directly.
  Future<void> call() => _scheduler.schedule(
        id: backupReminderId,
        at: _nextSunday9am(_clock.now()),
        title: _strings.backupTitle,
        body: _strings.backupBody,
        repeat: ScheduleRepeat.weekly,
        payload: NotificationPayload(
          kind: NotificationKind.backup,
          title: _strings.backupTitle,
          body: _strings.backupBody,
        ).encode(),
      );
}

final class CancelBackupReminder {
  CancelBackupReminder({required NotificationScheduler scheduler})
      : _scheduler = scheduler;
  final NotificationScheduler _scheduler;

  /// Also cancels a pending Snooze, which lives under its own id.
  Future<void> call() async {
    await _scheduler.cancel(backupReminderId);
    await _scheduler.cancel(backupSnoozeId);
  }
}

DateTime _nextSunday9am(DateTime now) {
  var d = now;
  while (d.weekday != DateTime.sunday) {
    d = d.add(const Duration(days: 1));
  }
  d = DateTime(d.year, d.month, d.day, 9);
  if (!d.isAfter(now)) d = d.add(const Duration(days: 7));
  return d;
}
