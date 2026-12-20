import 'dart:async';

import 'package:cleartray/application/launch_item_rearm.dart';
import 'package:cleartray/application/rearm_on_setting_change.dart';
import 'package:cleartray/core/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late LaunchItemRearmGate gate;
  late RearmOnSettingChange rearm;
  late List<String> passes;
  var setting = 'defer=540';
  Completer<void>? hold;
  var fail = false;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    gate = LaunchItemRearmGate(
      await SharedPreferences.getInstance(),
      FakeClock(DateTime(2026, 12, 1)),
    );
    setting = 'defer=540';
    await gate.record(setting);
    passes = [];
    hold = null;
    fail = false;
    rearm = RearmOnSettingChange(
      rearmItems: () async {
        if (fail) throw StateError('boom');
        passes.add(setting);
        await hold?.future;
      },
      gate: gate,
      conditions: () async => setting,
    );
  });

  test('a change re-arms once and the next launch does not repeat it', () async {
    setting = 'defer=600';
    await rearm();
    await rearm();
    expect(passes, ['defer=600']);
    expect(gate.isDue('defer=600'), isFalse);
  });

  test('picking the same value re-arms nothing', () async {
    await rearm();
    expect(passes, isEmpty);
  });

  test('a change during a pass gets its own pass after it', () async {
    hold = Completer();
    setting = 'defer=600';
    final first = rearm();
    await pumpEventQueue();
    setting = 'defer=660';
    final second = rearm();
    await pumpEventQueue();
    expect(passes, ['defer=600']);
    hold!.complete();
    await Future.wait([first, second]);
    expect(passes, ['defer=600', 'defer=660']);
    expect(gate.isDue('defer=660'), isFalse);
  });

  test('a failed pass is left to the next change or launch', () async {
    fail = true;
    setting = 'defer=600';
    await expectLater(rearm(), throwsStateError);
    expect(gate.isDue('defer=600'), isTrue);
    fail = false;
    await rearm();
    expect(passes, ['defer=600']);
  });
}
