import 'dart:async';

import 'package:cleartray/infrastructure/background_time.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('app.cleartray/background_time');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <(String, Object?)>[];
  Object? Function() begin = () => 7;

  setUp(() {
    calls.clear();
    begin = () => 7;
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add((call.method, call.arguments));
      return call.method == 'begin' ? begin() : null;
    });
  });
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(channel, null);
  });

  test('iOS time is held until the work is done', () async {
    final work = Completer<void>();
    final held = finishInBackground(work.future);
    await pumpEventQueue();
    expect(calls, [('begin', null)]);
    work.complete();
    await held;
    expect(calls, [('begin', null), ('end', 7)]);
  });

  test('iOS time is given back when the work fails', () async {
    final work = Completer<void>();
    final held = finishInBackground(work.future);
    final failed = expectLater(held, throwsStateError);
    await pumpEventQueue();
    work.completeError(StateError('failed'));
    await failed;
    expect(calls.last, ('end', 7));
  });

  test('the work goes on when iOS gives no time', () async {
    for (final refusal in [
      () => null,
      () => throw PlatformException(code: 'no'),
    ]) {
      calls.clear();
      begin = refusal;
      await finishInBackground(Future.value());
      expect(calls, [('begin', null)]);
    }
  });

  test('Android is not asked', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await finishInBackground(Future.value());
    expect(calls, isEmpty);
  });
}
