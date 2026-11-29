import '../core/notification_scheduler.dart';
import 'rearm_item_reminders.dart';
import 'rearm_standing_reminders.dart';

/// Rewrites every scheduled reminder in the current app language after the
/// language changes: first the words the OS keeps outside each request
/// (action labels, the Android channel name), then each request through the
/// launch re-arms, which already replace every reminder in place. A pending
/// Snooze is a user override the re-arms keep, so it fires in the language it
/// was posted in.
final class RelocalizeReminders {
  RelocalizeReminders({
    required NotificationScheduler scheduler,
    required NotificationLabels labels,
    required RearmItemReminders rearmItems,
    required RearmStandingReminders rearmStanding,
  }) : _scheduler = scheduler,
       _labels = labels,
       _rearmItems = rearmItems,
       _rearmStanding = rearmStanding;

  final NotificationScheduler _scheduler;
  final NotificationLabels _labels;
  final RearmItemReminders _rearmItems;
  final RearmStandingReminders _rearmStanding;

  Future<void> call() async {
    await _scheduler.setLabels(_labels);
    await _rearmItems.call();
    await _rearmStanding.call();
  }
}
