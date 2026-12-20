import 'package:cleartray/application/launch_item_rearm.dart';
import 'package:cleartray/application/rearm_on_time_zone_change.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/infrastructure/time_zone.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;


void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('flutter_timezone');
  late LaunchItemRearmGate gate;
  late RearmOnTimeZoneChange rearm;
  late String deviceZone;
  late List<String> passes;
  var fail = false;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    gate = LaunchItemRearmGate(
      await SharedPreferences.getInstance(),
      FakeClock(DateTime(2026, 12, 1)),
    );
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Singapore'));
    deviceZone = 'Asia/Singapore';
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async => deviceZone);
    passes = [];
    fail = false;
    rearm = RearmOnTimeZoneChange(
      refreshLists: () => passes.add('lists in ${tz.local.name}'),
      rearmItems: () async {
        if (fail) throw StateError('boom');
        passes.add('items in ${tz.local.name}');
      },
      rearmStanding: () async => passes.add('standing'),
      gate: gate,
      conditions: () async => 'tz=${tz.local.name}',
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    tz.setLocalLocation(tz.UTC);
  });

  test('a resume in the same zone re-arms nothing', () async {
    await rearm(refreshLocalTimeZone);
    expect(passes, isEmpty);
  });

  test('a new zone re-arms once, in that zone, and tells the gate', () async {
    deviceZone = 'Europe/London';
    await rearm(refreshLocalTimeZone);
    await rearm(refreshLocalTimeZone);
    expect(passes, [
      'lists in Europe/London',
      'items in Europe/London',
      'standing',
    ]);
    expect(gate.isDue('tz=Europe/London'), isFalse);
  });

  test('a failed pass runs again at the next resume', () async {
    deviceZone = 'Europe/London';
    fail = true;
    await expectLater(rearm(refreshLocalTimeZone), throwsStateError);
    fail = false;
    await rearm(refreshLocalTimeZone);
    expect(passes, [
      'lists in Europe/London',
      'items in Europe/London',
      'standing',
    ]);
  });
}
