import 'dart:async';

import 'package:cleartray/features/common/leave_guard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('with nothing open, the window may leave at once', () async {
    expect(await readyToLeavePage(), isTrue);
  });

  test('leaving waits for every guard, and stays if one fails', () async {
    final first = Completer<bool>();
    final second = Completer<bool>();
    Future<bool> a() => first.future;
    Future<bool> b() => second.future;
    addLeaveGuard(a);
    addLeaveGuard(b);
    addTearDown(() {
      removeLeaveGuard(a);
      removeLeaveGuard(b);
    });

    var ready = false;
    final leaving = readyToLeavePage().then((ok) => ready = ok);
    first.complete(true);
    await pumpEventQueue();
    expect(ready, isFalse);
    second.complete(false);
    await leaving;
    expect(ready, isFalse);

    removeLeaveGuard(b);
    expect(await readyToLeavePage(), isTrue);
  });

  test('a busy page holds leaving until its save is done', () async {
    final guard = BusyLeaveGuard();
    addLeaveGuard(guard.call);
    addTearDown(() => removeLeaveGuard(guard.call));

    guard.busy = true;
    var left = false;
    final leaving = readyToLeavePage().then((ok) => left = ok);
    await pumpEventQueue();
    expect(left, isFalse);

    // A second save before the first wait ends is waited out too.
    guard.busy = false;
    guard.busy = true;
    await pumpEventQueue();
    expect(left, isFalse);

    guard.busy = false;
    await leaving;
    expect(left, isTrue);
  });

  test('a page that goes lets any wait go', () async {
    final guard = BusyLeaveGuard()..busy = true;
    addLeaveGuard(guard.call);
    final leaving = readyToLeavePage();
    removeLeaveGuard(guard.call);
    guard.dispose();
    expect(await leaving, isTrue);
  });
}
