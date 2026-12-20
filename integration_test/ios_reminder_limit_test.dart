// iOS keeps 64 pending notifications per app and discards by the order they
// were added. This checks that against the real OS, and that Trayzero's limit
// keeps the reminders that fire soonest (see LimitedNotificationScheduler).
//
// Needs a simulator and no permission dialog: it asks for provisional
// authorization, which iOS grants silently. Use a new simulator, since it
// clears the app's pending notifications:
//
//   flutter test integration_test/ios_reminder_limit_test.dart -d <device>

import 'package:cleartray/application/limited_notification_scheduler.dart';
import 'package:cleartray/application/reminder_overflow.dart';
import 'package:cleartray/core/notification_intent.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/infrastructure/local_notification_scheduler.dart';
import 'package:cleartray/infrastructure/time_zone.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final skip = defaultTargetPlatform != TargetPlatform.iOS;
  final os = LocalNotificationScheduler();

  setUpAll(() async {
    if (skip) return;
    await configureLocalTimeZone();
    await os.init();
    final granted = await FlutterLocalNotificationsPlugin()
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()!
        // The plugin ignores `provisional` without another option.
        .requestPermissions(alert: true, provisional: true);
    expect(granted, isTrue);
  });
  setUp(() async {
    if (!skip) await os.cancelAll();
  });
  tearDownAll(() async {
    if (!skip) await os.cancelAll();
  });

  // Added soonest first, so iOS discards the soonest.
  Future<Set<int>> pendingDaysAfterAdding80(NotificationScheduler to) async {
    final now = DateTime.now();
    for (var day = 1; day <= 80; day++) {
      await to.schedule(
        id: notificationIdFor('limit-$day', 1),
        at: now.add(Duration(days: day)),
        title: 'limit-$day',
        body: '',
        payload: NotificationPayload(
          kind: NotificationKind.due,
          itemId: 'limit-$day',
          title: 'limit-$day',
          body: '',
        ).encode(),
      );
    }
    return {
      for (final p in await os.getPendingNotifications())
        int.parse(
          NotificationPayload.tryDecode(p.payload)!.itemId!.split('-').last,
        ),
    };
  }

  testWidgets('iOS alone discards the soonest reminders', (_) async {
    final days = await pendingDaysAfterAdding80(os);
    debugPrint('[limit] iOS alone kept ${days.length}: $days');
    expect(days, hasLength(64));
    expect(days, isNot(contains(1)));
  }, skip: skip);

  testWidgets('the limit keeps the soonest reminders', (_) async {
    final overflow = ReminderOverflow(await SharedPreferences.getInstance());
    final watch = Stopwatch()..start();
    final days = await pendingDaysAfterAdding80(
      LimitedNotificationScheduler(os, overflow),
    );
    debugPrint('[limit] kept $days in ${watch.elapsedMilliseconds} ms');
    expect(days, {for (var d = 1; d <= iosItemReminderLimit; d++) d});
    expect(overflow.earliest, isNotNull);
    await overflow.duringFullPass(() async {});
  }, skip: skip);
}
