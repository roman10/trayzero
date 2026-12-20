import 'package:cleartray/application/launch_item_rearm.dart';
import 'package:cleartray/application/rearm_on_permission_granted.dart';
import 'package:cleartray/application/request_notification_permission.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fakes.dart';

void main() {
  late FakeNotificationScheduler scheduler;
  late SharedPreferences prefs;
  late LaunchItemRearmGate gate;
  late RearmOnPermissionGranted hook;
  var items = 0;
  var standing = 0;
  var failItems = false;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    scheduler = FakeNotificationScheduler();
    gate = LaunchItemRearmGate(prefs, FakeClock(DateTime(2026, 12, 1)));
    items = 0;
    standing = 0;
    failItems = false;
    hook = RearmOnPermissionGranted(
      scheduler: scheduler,
      rearmItems: () async {
        if (failItems) throw StateError('boom');
        items++;
      },
      rearmStanding: () async => standing++,
      gate: gate,
      conditions: () async => 'conditions-now',
    );
  });

  test('re-arms once when notifications flip to granted', () async {
    scheduler.status = NotificationPermission.denied;
    await hook.observe(); // baseline

    scheduler.status = NotificationPermission.granted;
    await hook.observe();
    await hook.observe();

    expect((items, standing), (1, 1));
    expect(gate.isDue('conditions-now'), isFalse);
  });

  test('does nothing when already granted', () async {
    await hook.observe();
    await hook.observe();
    expect((items, standing), (0, 0));
  });

  test('the request use case triggers the re-arm after the prompt', () async {
    scheduler.status = NotificationPermission.denied;
    await hook.observe();
    final request = RequestNotificationPermission(
      scheduler: scheduler,
      onRequested: hook.observe,
    );
    // The fake grants on request by switching status first.
    scheduler.status = NotificationPermission.granted;
    await request();
    expect((items, standing), (1, 1));
  });

  test('re-arms when exact alarms become allowed', () async {
    scheduler.exactAlarmsAllowed = false;
    await hook.observe();
    scheduler.exactAlarmsAllowed = true;
    await hook.observe();
    expect((items, standing), (1, 1));
  });

  test('a failed pass is retried on the next observe', () async {
    scheduler.status = NotificationPermission.denied;
    await hook.observe();
    scheduler.status = NotificationPermission.granted;
    failItems = true;
    await expectLater(hook.observe(), throwsStateError);
    failItems = false;
    await hook.observe();
    expect((items, standing), (1, 1));
  });
}
