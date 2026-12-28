import '../core/clock.dart';
import '../core/notification_intent.dart';
import '../core/notification_scheduler.dart';
import '../core/notification_strings.dart';

/// Notification id reserved for the weekly review nudge. Kept stable so
/// toggling the setting off cancels the same reminder that was scheduled.
const int weeklyReviewReminderId = 990001;

/// Scheduling the next Friday 4 PM reminder.
final class ScheduleWeeklyReviewReminder {
  ScheduleWeeklyReviewReminder({
    required NotificationScheduler scheduler,
    required Clock clock,
    NotificationStrings strings = NotificationStrings.english,
  })  : _scheduler = scheduler,
        _clock = clock,
        _strings = strings;

  final NotificationScheduler _scheduler;
  final Clock _clock;
  final NotificationStrings _strings;

  Future<void> call() => _scheduler.schedule(
        id: weeklyReviewReminderId,
        at: _nextFriday4pm(_clock.now()),
        title: _strings.weeklyReviewTitle,
        body: _strings.weeklyReviewBody,
        repeat: ScheduleRepeat.weekly,
        payload: NotificationPayload(
          kind: NotificationKind.weeklyReview,
          title: _strings.weeklyReviewTitle,
          body: _strings.weeklyReviewBody,
          minutesOfDay: 16 * 60,
        ).encode(),
      );
}

/// Cancels the same reminder. Separate use case to keep responsibilities
/// one-per-class.
final class CancelWeeklyReviewReminder {
  CancelWeeklyReviewReminder({required NotificationScheduler scheduler})
      : _scheduler = scheduler;
  final NotificationScheduler _scheduler;

  /// Also cancels a pending Snooze, which lives under its own id.
  Future<void> call() async {
    await _scheduler.cancel(weeklyReviewReminderId);
    await _scheduler.cancel(weeklyReviewSnoozeId);
  }
}

/// Next Friday at 16:00, jumping a week if the current moment already
/// passed 16:00 on Friday. Pure helper kept here for unit-testability.
DateTime _nextFriday4pm(DateTime now) {
  var d = now;
  while (d.weekday != DateTime.friday) {
    d = d.add(const Duration(days: 1));
  }
  d = DateTime(d.year, d.month, d.day, 16);
  if (!d.isAfter(now)) d = d.add(const Duration(days: 7));
  return d;
}
