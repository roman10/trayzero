import 'package:cleartray/application/launch_item_rearm.dart';
import 'package:cleartray/core/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  late FakeClock clock;
  late LaunchItemRearmGate gate;
  var runs = 0;

  String conditions({int lead = 60, String tz = 'Europe/Paris'}) =>
      launchItemRearmConditions(
        build: '1.0.11+66',
        leadTimeMinutes: lead,
        deferSurfaceMinutes: 540,
        timeZone: tz,
        locale: 'en',
        notificationPermission: 'granted',
        exactAlarms: true,
      );
  Future<bool> launch(String c) => gate.runIfDue(c, () async => runs++);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    clock = FakeClock(DateTime(2026, 12, 5, 9));
    gate = LaunchItemRearmGate(prefs, clock);
    runs = 0;
  });

  test('first launch, including the first after upgrading, re-arms', () async {
    expect(await launch(conditions()), isTrue);
    expect(runs, 1);
  });

  test('later launches skip until a day has passed', () async {
    await launch(conditions());
    clock.advance(const Duration(hours: 23));
    expect(await launch(conditions()), isFalse);
    clock.advance(const Duration(hours: 1));
    expect(await launch(conditions()), isTrue);
    expect(runs, 2);
  });

  test('a changed setting, time zone or build re-arms at once', () async {
    await launch(conditions());
    expect(await launch(conditions(lead: 30)), isTrue);
    expect(await launch(conditions(lead: 30, tz: 'Asia/Tokyo')), isTrue);
    expect(runs, 3);
  });

  test('a failed pass is not recorded, so the next launch retries', () async {
    await expectLater(
      gate.runIfDue(conditions(), () async => throw StateError('boom')),
      throwsStateError,
    );
    expect(await launch(conditions()), isTrue);
  });

  test('a clock set backwards does not postpone the pass', () async {
    await launch(conditions());
    clock.setTo(DateTime(2026, 12, 1));
    expect(await launch(conditions()), isTrue);
  });
}
