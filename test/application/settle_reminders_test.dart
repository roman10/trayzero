import 'dart:async';

import 'package:cleartray/application/settle_reminders.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('remindersSettled waits for running passes, failed ones too', () async {
    final gate = Completer<void>();
    unawaited(settleReminders(() => gate.future));
    unawaited(settleReminders(() async => throw StateError('plugin boom')));
    var settled = false;
    final waiting = remindersSettled().then((_) => settled = true);
    await pumpEventQueue();
    expect(settled, isFalse);
    gate.complete();
    await waiting;
    expect(settled, isTrue);
  });

  test('a pass that hangs holds it only up to the limit', () async {
    final gate = Completer<void>();
    unawaited(settleReminders(() => gate.future));
    await remindersSettled(limit: const Duration(milliseconds: 10));
    gate.complete();
  });
}
