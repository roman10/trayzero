import 'package:cleartray/application/assistant/assistant_approvals.dart';
import 'package:cleartray/application/sync/sync_controller.dart';
import 'package:cleartray/core/sync_location.dart';
import 'package:cleartray/data/sync/sync_store.dart';
import 'package:cleartray/features/settings/feedback_links.dart';
import 'package:cleartray/core/assistant_platform.dart';
import 'package:cleartray/data/repositories/assistant_client_repository.dart';
import 'package:cleartray/domain/assistant/assistant_client.dart';
import 'package:cleartray/features/assistant/assistant_approval.dart';
import 'package:cleartray/features/assistant/assistant_settings_screen.dart';
import 'package:cleartray/features/assistant/press_guard.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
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

  final opened = <Uri>[];

  Future<void> pumpSettings(WidgetTester tester, {bool desktop = true}) async {
    opened.clear();
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(
      tester,
      AssistantSettingsScreen(desktop: desktop),
      env: env,
      extraOverrides: [
        assistantPlatformProvider.overrideWithValue(platform),
        assistantTransportProvider.overrideWithValue(transport),
        externalLinkLauncherProvider.overrideWithValue((uri) async {
          opened.add(uri);
          return true;
        }),
      ],
    );
    await tester.pumpAndSettle();
  }

  testWidgets('setup links to the website guide', (tester) async {
    await pumpSettings(tester);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Setup help and troubleshooting'));
    await tester.tap(find.text('Setup help and troubleshooting'));
    await tester.pumpAndSettle();
    expect(opened, [Uri.parse('https://trayzero.app/assistants')]);
  });

  testWidgets('off: explains the connector; turning on shows setup', (
    tester,
  ) async {
    await pumpSettings(tester);
    expect(find.text('Runs on this computer'), findsOneWidget);
    expect(find.text('Connect an app'), findsNothing);

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(platform.state.enabled, isTrue);
    expect(transport.listening, isTrue);
    expect(find.text('Connect an app'), findsOneWidget);
    expect(
      find.text(
        'claude mcp add --scope user trayzero -- '
        "'/Applications/Trayzero.app/Contents/Helpers/trayzero-mcp'",
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('assistant-app-codex')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'codex mcp add trayzero -- '
        "'/Applications/Trayzero.app/Contents/Helpers/trayzero-mcp'",
      ),
      findsOneWidget,
    );
    expect(
      find.text('No apps yet. Each app shows here after you allow it.'),
      findsOneWidget,
    );

    // Leave nothing listening.
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(transport.listening, isFalse);
  });

  testWidgets('an unavailable build says why and cannot turn on', (
    tester,
  ) async {
    platform.state = const AssistantPlatformState(
      enabled: false,
      available: false,
      unavailableReason: 'appTranslocated',
    );
    await pumpSettings(tester);
    expect(
      find.text(
        'Move Trayzero to your Applications folder and open it again to use '
        'AI assistants.',
      ),
      findsOneWidget,
    );
    expect(tester.widget<Switch>(find.byType(Switch)).onChanged, isNull);
  });

  testWidgets('lists approved apps; Disconnect forgets one', (tester) async {
    platform.state = await platform.setEnabled(true);
    await AssistantClientRepository(env.db).save(
      AssistantClient(
        key: const AssistantClientKey('Claude Code', '/usr/local/bin/claude'),
        access: AssistantAccess.capture,
        approvedAt: env.clock.now(),
      ),
    );
    await pumpSettings(tester);
    expect(find.text('Claude Code'), findsWidgets);
    expect(find.text('Read and capture'), findsOneWidget);

    // A grant from before the change tools keeps its level until changed.
    await tester.tap(find.text('Read and capture'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Read and change').last);
    await tester.pumpAndSettle();
    expect(
      (await AssistantClientRepository(env.db).get(
        const AssistantClientKey('Claude Code', '/usr/local/bin/claude'),
      ))!.access,
      AssistantAccess.change,
    );
    expect(find.text('Read and change'), findsOneWidget);

    await tester.tap(find.text('Disconnect'));
    await tester.pumpAndSettle();
    expect(
      await AssistantClientRepository(
        env.db,
      ).get(const AssistantClientKey('Claude Code', '/usr/local/bin/claude')),
      isNull,
    );
    expect(
      find.text('No apps yet. Each app shows here after you allow it.'),
      findsOneWidget,
    );
  });

  group('phone', () {
    Future<List<Uri>> pumpPhone(WidgetTester tester, {SyncStatus? sync}) async {
      final opened = <Uri>[];
      tester.view.physicalSize = const Size(400, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpApp(
        tester,
        const AssistantSettingsScreen(desktop: false),
        env: env,
        extraOverrides: [
          assistantPlatformProvider.overrideWithValue(platform),
          assistantTransportProvider.overrideWithValue(transport),
          externalLinkLauncherProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return true;
          }),
          if (sync != null)
            syncControllerProvider.overrideWith((_) => _FixedSync(env, sync)),
        ],
      );
      await tester.pumpAndSettle();
      return opened;
    }

    testWidgets('lists the steps and offers sync when it is off', (
      tester,
    ) async {
      await pumpPhone(tester);
      expect(
        find.text('Talk to your lists from Claude or Codex'),
        findsOneWidget,
      );
      expect(find.text('Install Trayzero on your computer'), findsOneWidget);
      expect(find.text('Turn on AI assistants there'), findsOneWidget);
      expect(find.text('Set up sync'), findsOneWidget);
      expect(find.text('Added by Claude Code'), findsOneWidget);
      expect(find.byType(Switch), findsNothing);
    });

    testWidgets('shows the paired computer when sync is on', (tester) async {
      await pumpPhone(
        tester,
        sync: const SyncStatus(
          loaded: true,
          membership: SyncMembership(
            spaceId: 'space',
            deviceId: 'device',
            deviceName: 'My Android',
            location: LanClientLocation(
              hostId: 'mac',
              peerId: 'peer',
              fingerprint: 'pin',
              endpoint: null,
              hostName: 'My Mac',
            ),
          ),
        ),
      );
      expect(find.text('Syncing with My Mac'), findsOneWidget);
      expect(find.text('Set up sync'), findsNothing);
      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('sends the guide link and opens the guide', (tester) async {
      final opened = await pumpPhone(tester);
      await tester.tap(find.text('Send setup link to my computer'));
      await tester.pumpAndSettle();
      expect(
        env.textShare.shared.single.text,
        'Set up AI assistants for Trayzero: https://trayzero.app/assistants',
      );

      await tester.tap(find.text('Open setup guide'));
      await tester.pumpAndSettle();
      expect(opened, [Uri.parse('https://trayzero.app/assistants')]);
    });

    testWidgets('a failed share points to the guide', (tester) async {
      env.textShare.error = StateError('no share sheet');
      await pumpPhone(tester);
      await tester.tap(find.text('Send setup link to my computer'));
      await tester.pumpAndSettle();
      expect(
        find.text("Couldn't share the link. Open the guide instead."),
        findsOneWidget,
      );
    });
  });

  group('approval dialog', () {
    Future<(AssistantApprovals, Future<AssistantAccess?>)> open(
      WidgetTester tester, {
      Duration timeout = const Duration(minutes: 2),
      bool settled = true,
    }) async {
      final approvals = AssistantApprovals(timeout: timeout);
      final answer = approvals.request(
        const AssistantClientKey('Claude Code', '/usr/local/bin/claude'),
      );
      final request = approvals.pending.single;
      await pumpApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => approvals.answer(
              request,
              await showAssistantApprovalDialog(context, request),
            ),
            child: const Text('open'),
          ),
        ),
        env: env,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      if (settled) await tester.pump(PressGuard.delay);
      return (approvals, answer);
    }

    testWidgets('names the app and defaults to Read and capture', (
      tester,
    ) async {
      final (_, answer) = await open(tester);
      expect(find.text('Claude Code wants to use Trayzero'), findsOneWidget);
      expect(find.text('Started by /usr/local/bin/claude'), findsOneWidget);
      await tester.tap(find.text('Allow'));
      await tester.pumpAndSettle();
      expect(await answer, AssistantAccess.capture);
    });

    testWidgets('Read only can be chosen', (tester) async {
      final (_, answer) = await open(tester);
      await tester.tap(find.text('Read only'));
      await tester.tap(find.text('Allow'));
      await tester.pumpAndSettle();
      expect(await answer, AssistantAccess.read);
    });

    testWidgets('Read and change can be chosen', (tester) async {
      final (_, answer) = await open(tester);
      await tester.tap(find.text('Read and change'));
      await tester.tap(find.text('Allow'));
      await tester.pumpAndSettle();
      expect(await answer, AssistantAccess.change);
    });

    testWidgets('a key or click meant for something else allows nothing', (
      tester,
    ) async {
      final (approvals, answer) = await open(tester, settled: false);
      bool ready() =>
          tester
              .widget<FilledButton>(find.widgetWithText(FilledButton, 'Allow'))
              .onPressed !=
          null;

      // Just appeared: the click lands on Allow and does nothing.
      expect(ready(), isFalse);
      await tester.tap(find.text('Allow'));
      // Typing goes nowhere: no button starts out focused.
      for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
        await tester.sendKeyEvent(key);
      }
      await tester.pump(PressGuard.delay);
      expect(ready(), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(approvals.pending, hasLength(1));

      // So does a click that brings the window to the front.
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump();
      expect(ready(), isFalse);
      await tester.tap(find.text('Allow'));
      await tester.pump(PressGuard.delay);
      expect(approvals.pending, hasLength(1));

      await tester.tap(find.text('Allow'));
      await tester.pumpAndSettle();
      expect(await answer, AssistantAccess.capture);
    });

    testWidgets("Don't allow denies", (tester) async {
      final (_, answer) = await open(tester);
      await tester.tap(find.text("Don't allow"));
      await tester.pumpAndSettle();
      expect(await answer, isNull);
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('closes by itself when the time runs out', (tester) async {
      final (approvals, answer) = await open(
        tester,
        timeout: const Duration(seconds: 5),
      );
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(await answer, isNull);
      expect(find.byType(AssistantApprovalDialog), findsNothing);
      // The page under the dialog stays.
      expect(find.text('open'), findsOneWidget);
      expect(approvals.pending, isEmpty);
    });
  });
}

class _FixedSync extends SyncController {
  _FixedSync(TestEnv env, SyncStatus status)
    : super(
        store: SyncStore(env.db),
        run: () => throw StateError('No sync scheduled in this test'),
        leave: () async {},
        clock: env.clock,
        localChanges: const Stream.empty(),
      ) {
    state = status;
  }

  @override
  Future<void> refresh() async {}
}
