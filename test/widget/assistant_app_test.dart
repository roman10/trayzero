import 'dart:async';

import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/assistant/assistant_controller.dart';
import 'package:cleartray/core/assistant_platform.dart';
import 'package:cleartray/data/providers.dart';
import 'package:cleartray/domain/assistant/assistant_client.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/assistant/assistant_approval.dart';
import 'package:cleartray/features/assistant/press_guard.dart';
import 'package:cleartray/features/common/item_card.dart';
import 'package:cleartray/features/common/item_row.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/assistant_fakes.dart';
import '../support/harness.dart';

void main() {
  const mac = TargetPlatformVariant({TargetPlatform.macOS});
  final now = DateTime(2026, 12, 8, 10);

  Item item(ItemStatus status) => Item(
    id: 'a',
    title: 'Renew passport',
    status: status,
    addedBy: 'Claude Code',
    createdAt: now,
    updatedAt: now,
  );

  group('in the Mac app', () {
    late FakeAssistantPlatform platform;

    Future<ProviderContainer> boot(WidgetTester tester) async {
      ReceiveSharingIntent.setMockValues(
        initialMedia: [],
        mediaStream: const Stream.empty(),
      );
      final env = await TestEnv.create(
        now: now,
        prefsValues: {'onboarding_complete_v1': true},
      );
      addTearDown(env.dispose);
      platform = FakeAssistantPlatform();
      final container = env.container([
        assistantPlatformProvider.overrideWithValue(platform),
        assistantTransportProvider.overrideWithValue(FakeAssistantTransport()),
      ]);
      await container
          .read(itemRepositoryProvider)
          .upsert(item(ItemStatus.inbox));
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const TrayzeroApp(),
        ),
      );
      await tester.pumpAndSettle();
      return container;
    }

    testWidgets('shows each request in turn; an expired one closes', (
      tester,
    ) async {
      final c = await boot(tester);
      // Native fills in the names: AssistantHost.swift replaces {clients}.
      expect(platform.labels.last, {
        'inUse': 'Trayzero · in use by {clients}',
        'open': 'Open Trayzero',
        'quit': 'Quit Trayzero',
      });

      final approvals = c.read(assistantApprovalsProvider);
      final first = approvals.request(const AssistantClientKey('claude-code'));
      final second = approvals.request(const AssistantClientKey('Other'));
      await tester.pumpAndSettle();
      expect(find.text('Claude Code wants to use Trayzero'), findsOneWidget);
      await tester.pump(PressGuard.delay);
      await tester.tap(find.text('Allow'));
      await tester.pumpAndSettle();
      expect(await first, AssistantAccess.capture);

      expect(find.text('Other wants to use Trayzero'), findsOneWidget);
      // Another dialog on top does not keep an expired request open.
      unawaited(
        showDialog<void>(
          context: tester.element(find.byType(AssistantApprovalDialog)),
          builder: (_) => const AlertDialog(title: Text('On top')),
        ),
      );
      await tester.pumpAndSettle();
      await tester.pump(const Duration(minutes: 2));
      await tester.pumpAndSettle();
      expect(await second, isNull);
      expect(find.byType(AssistantApprovalDialog), findsNothing);
      expect(find.text('On top'), findsOneWidget);
    }, variant: mac);

    testWidgets('settings list the page, and the editor names the app', (
      tester,
    ) async {
      final c = await boot(tester);
      c.read(routerProvider).go('/settings/assistants');
      await tester.pumpAndSettle();
      expect(find.text('Use AI assistants'), findsOneWidget);

      c.read(routerProvider).go('/item/a');
      await tester.pumpAndSettle();
      expect(find.text('Added by Claude Code'), findsWidgets);

      // The Inbox shows the item beside the list.
      c.read(routerProvider).go('/inbox');
      await tester.pumpAndSettle();
      expect(find.textContaining('Added by Claude Code'), findsWidgets);
    }, variant: mac);
  });

  for (final (name, build) in <(String, Widget Function(Item))>[
    ('card', (i) => ItemCard(item: i)),
    ('row', (i) => ItemRow(item: i)),
  ]) {
    testWidgets('a $name names the assistant only in the Inbox', (
      tester,
    ) async {
      final env = await TestEnv.create(now: now);
      addTearDown(env.dispose);
      for (final (status, label) in [
        (ItemStatus.inbox, findsOneWidget),
        (ItemStatus.nextAction, findsNothing),
      ]) {
        await pumpApp(tester, Scaffold(body: build(item(status))), env: env);
        await tester.pumpAndSettle();
        expect(find.text('Renew passport'), findsOneWidget);
        expect(
          find.text(name == 'row' ? 'Claude Code' : 'Added by Claude Code'),
          label,
        );
        if (name == 'row') {
          expect(find.tooltip('Added by Claude Code'), label);
        }
        // Let released providers dispose before the test ends.
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(milliseconds: 1));
      }
    });
  }

  testWidgets('in a narrow list the label takes no room from the title', (
    tester,
  ) async {
    final env = await TestEnv.create(now: now);
    addTearDown(env.dispose);
    Future<double> titleWidth(Item item) async {
      await pumpApp(
        tester,
        Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: 500, child: ItemRow(item: item)),
          ),
        ),
        env: env,
      );
      await tester.pumpAndSettle();
      final title = find.ancestor(
        of: find.text('Renew passport'),
        matching: find.byType(Expanded),
      );
      return tester.getSize(title.first).width;
    }

    final labelled = item(ItemStatus.inbox);
    final plain = Item(
      id: 'b',
      title: labelled.title,
      status: ItemStatus.inbox,
      createdAt: now,
      updatedAt: now,
    );
    expect(await titleWidth(labelled), await titleWidth(plain));

    // Narrower still, as in the Inbox beside its item: an icon says it.
    await pumpApp(
      tester,
      Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: 300, child: ItemRow(item: labelled)),
        ),
      ),
      env: env,
    );
    await tester.pumpAndSettle();
    expect(find.text('Claude Code'), findsNothing);
    expect(find.tooltip('Added by Claude Code'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
