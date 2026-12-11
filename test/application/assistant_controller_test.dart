import 'package:cleartray/application/assistant/assistant_controller.dart';
import 'package:cleartray/core/assistant_platform.dart';
import 'package:dart_mcp/client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/assistant_fakes.dart';
import '../support/harness.dart';

void main() {
  late TestEnv env;
  late FakeAssistantPlatform platform;
  late FakeAssistantTransport transport;

  setUp(() async {
    env = await TestEnv.create(prefsValues: {'onboarding_complete_v1': true});
    platform = FakeAssistantPlatform();
    transport = FakeAssistantTransport();
  });
  tearDown(() => env.dispose());

  ProviderContainer container() => env.container([
    assistantPlatformProvider.overrideWithValue(platform),
    assistantTransportProvider.overrideWithValue(transport),
  ]);

  Future<AssistantStatus> loaded(ProviderContainer c) async {
    c.read(assistantControllerProvider);
    await pumpEventQueue();
    return c.read(assistantControllerProvider);
  }

  test('off by default: reads the platform and does not listen', () async {
    final c = container();
    final status = await loaded(c);
    expect(status.loaded, isTrue);
    expect(status.enabled, isFalse);
    expect(status.listening, isFalse);
    expect(transport.bound, isEmpty);
  });

  test('turning on listens on the socket path; off stops', () async {
    final c = container();
    await loaded(c);
    final controller = c.read(assistantControllerProvider.notifier);
    await controller.setEnabled(true);
    expect(platform.state.enabled, isTrue);
    expect(c.read(assistantControllerProvider).listening, isTrue);
    expect(transport.bound, ['/tmp/trayzero-test.sock']);
    // Native would take "none connected" as the last assistant leaving.
    expect(platform.connections, isEmpty);

    await controller.setEnabled(false);
    expect(c.read(assistantControllerProvider).listening, isFalse);
    expect(transport.listening, isFalse);
  });

  test('quitting stops listening and keeps the setting', () async {
    platform.state = await platform.setEnabled(true);
    final c = container();
    await loaded(c);
    final client = MCPClient(Implementation(name: 't', version: '1'));
    addTearDown(client.shutdown);
    final connection = transport.connect(client);
    await pumpEventQueue();

    await c.read(assistantControllerProvider.notifier).shutdown();
    expect(transport.listening, isFalse);
    expect(platform.state.enabled, isTrue);
    await connection.done.timeout(const Duration(seconds: 5));
  });

  test('an unavailable build never listens', () async {
    platform.state = const AssistantPlatformState(
      enabled: true,
      socketPath: '/tmp/x.sock',
      available: false,
      unavailableReason: 'Not signed for the App Group.',
    );
    final c = container();
    final status = await loaded(c);
    expect(status.listening, isFalse);
    expect(transport.bound, isEmpty);
  });

  test('reports connection counts and app names to native', () async {
    platform.state = await platform.setEnabled(true);
    final c = container();
    await loaded(c);
    final client = MCPClient(Implementation(name: 't', version: '1'));
    addTearDown(client.shutdown);
    final connection = transport.connect(client);
    await pumpEventQueue();
    expect(platform.connections.last.count, 1);
    expect(platform.connections.last.clients, isEmpty);

    // Approval opens a dialog in the app; bring the window forward first.
    await initializeAs(connection, 'Claude Code');
    await pumpEventQueue();
    expect(platform.connections.last.clients, ['Claude Code']);
    expect(platform.windowShown, 1);
    expect(c.read(assistantApprovalsProvider).pending, hasLength(1));

    await connection.shutdown();
    await pumpEventQueue();
    expect(platform.connections.last.count, 0);
  });

  test('a phone has no connector', () async {
    final c = env.container();
    final status = await loaded(c);
    expect(status.supported, isFalse);
  });
}
