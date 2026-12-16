import 'dart:io';

import 'package:cleartray/infrastructure/sync/lan_pairing_connect.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const unreachable = SocketException(
    'No route to host',
    osError: OSError('No route to host', 65),
  );

  testWidgets('opens immediately when Wi-Fi is ready', (tester) async {
    var attempts = 0;
    final connection = openIosPairingConnection(() async => ++attempts);
    expect(await connection, 1);
  });

  testWidgets('recovers while local network access becomes available', (
    tester,
  ) async {
    var attempts = 0;
    final connection = openIosPairingConnection(() async {
      if (++attempts < 3) throw unreachable;
      return 'connected';
    });
    await tester.pump();
    expect(attempts, 1);
    await tester.pump(const Duration(milliseconds: 500));
    expect(attempts, 2);
    await tester.pump(const Duration(seconds: 1));
    expect(attempts, 3);
    expect(await connection, 'connected');
  });

  testWidgets('persistent failure returns to route selection after 3 retries', (
    tester,
  ) async {
    var attempts = 0;
    final failure = expectLater(
      openIosPairingConnection<void>(() async {
        attempts++;
        throw unreachable;
      }),
      throwsA(same(unreachable)),
    );
    await tester.pump();
    for (final ms in [500, 1000, 2000]) {
      await tester.pump(Duration(milliseconds: ms));
    }
    expect(attempts, 4);
    await failure;
  });

  for (final error in [
    const SocketException('Refused', osError: OSError('Refused', 61)),
    const SocketException('Unknown'),
    const HandshakeException('TLS failed'),
  ]) {
    test('does not retry $error', () async {
      var attempts = 0;
      await expectLater(
        openIosPairingConnection<void>(() async {
          attempts++;
          throw error;
        }),
        throwsA(same(error)),
      );
      expect(attempts, 1);
    });
  }
}
