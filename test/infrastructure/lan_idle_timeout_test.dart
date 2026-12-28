import 'dart:async';

import 'package:paired_store/transport.dart' hide LanDiscovery;
// ignore: depend_on_referenced_packages
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const idle = Duration(seconds: 30);

  test('a slow transfer that keeps moving outlasts the idle limit', () {
    fakeAsync((async) {
      String? result;
      Object? error;
      withIdleTimeout(idle, (progress) async {
        // Ten minutes in total, never silent for more than 20 seconds.
        for (var i = 0; i < 30; i++) {
          await Future<void>.delayed(const Duration(seconds: 20));
          progress();
        }
        return 'done';
      }).then<void>(
        (v) => result = v,
        onError: (Object e) => error = e,
      );
      async.elapse(const Duration(minutes: 11));
      expect(error, isNull);
      expect(result, 'done');
    });
  });

  test('a transfer that goes quiet fails within the idle limit', () {
    fakeAsync((async) {
      Object? error;
      withIdleTimeout(idle, (progress) async {
        progress();
        await Future<void>.delayed(const Duration(seconds: 25));
        progress();
        await Completer<void>().future; // Stalls for good.
      }).then<void>((_) {}, onError: (Object e) => error = e);
      async.elapse(const Duration(seconds: 54));
      expect(error, isNull);
      async.elapse(const Duration(seconds: 2));
      expect(error, isA<TimeoutException>());
    });
  });

  test('the body failing first is the error reported', () {
    fakeAsync((async) {
      Object? error;
      withIdleTimeout(idle, (progress) async {
        throw const LanAccessRevoked();
      }).then<void>((_) {}, onError: (Object e) => error = e);
      async.flushMicrotasks();
      expect(error, isA<LanAccessRevoked>());
    });
  });
}
