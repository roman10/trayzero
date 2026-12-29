import 'dart:async';

import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/assistant/assistant_controller.dart';
import 'package:cleartray/application/assistant/assistant_reviews.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/core/assistant_platform.dart';
import 'package:cleartray/domain/assistant/assistant_activity.dart';
import 'package:cleartray/domain/assistant/assistant_client.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/assistant/assistant_activity_screen.dart';
import 'package:cleartray/features/assistant/assistant_approval.dart';
import 'package:cleartray/features/assistant/press_guard.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/assistant_fakes.dart';
import '../support/harness.dart';

/// Limits, activity and notices of AI assistants in the whole Mac app
/// (ADR 0023 §5–7).
void main() {
  const mac = TargetPlatformVariant({TargetPlatform.macOS});
  const claude = AssistantClientKey('claude-code');
  const codex = AssistantClientKey('Codex');
  const health = Area(id: 'health', name: 'Health');
  final now = DateTime(2026, 12, 8, 10);

  late ProviderContainer c;

  Future<void> grant(
    AssistantClientKey key, {
    AssistantAccess access = AssistantAccess.change,
    bool asks = true,
  }) => c
      .read(assistantClientRepositoryProvider)
      .save(
        AssistantClient(
          key: key,
          access: access,
          approvedAt: now,
          asksFirst: asks,
        ),
      );

  Future<void> boot(
    WidgetTester tester, {
    String start = '/settings/assistants',
    Size size = const Size(1280, 2400),
    double textScale = 1,
    Future<void> Function()? seed,
  }) async {
    ReceiveSharingIntent.setMockValues(
      initialMedia: [],
      mediaStream: const Stream.empty(),
    );
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final env = await TestEnv.create(
      now: now,
      prefsValues: {'onboarding_complete_v1': true},
    );
    addTearDown(env.dispose);
    c = env.container([
      assistantPlatformProvider.overrideWithValue(FakeAssistantPlatform()),
      assistantTransportProvider.overrideWithValue(FakeAssistantTransport()),
    ]);
    await c.read(areaRepositoryProvider).upsert(health);
    await c
        .read(areaRepositoryProvider)
        .upsert(const Area(id: 'work', name: 'Work'));
    for (final id in ['a', 'b']) {
      await c
          .read(itemRepositoryProvider)
          .upsert(
            Item(
              id: id,
              title: 'Title $id',
              status: ItemStatus.waiting,
              createdAt: now,
              updatedAt: now,
            ),
          );
    }
    await seed?.call();
    await tester.pumpWidget(
      UncontrolledProviderScope(container: c, child: const TrayzeroApp()),
    );
    await tester.pumpAndSettle();
    c.read(routerProvider).go(start);
    await tester.pumpAndSettle();
  }

  Future<AssistantReviewCall> renames(
    WidgetTester tester,
    List<String> ids, {
    AssistantClientKey key = claude,
  }) async {
    final call = (await tester.runAsync(
      () => c.read(assistantChangesProvider).readItemChanges({
        'changes': [
          for (final id in ids)
            {'type': 'rename', 'id': id, 'title': 'New $id'},
        ],
        'reason': 'Clearer',
      }),
    ))!;
    return AssistantReviewCall(
      key: key,
      session: Object(),
      proposals: call.proposals,
      reason: call.reason,
    );
  }

  Future<void> change(
    WidgetTester tester,
    List<String> ids, {
    AssistantClientKey key = claude,
  }) async {
    final call = await renames(tester, ids, key: key);
    await c
        .read(assistantWritesProvider)
        .applyUnattended(
          call,
          besideEditor: (_, write) => write(),
          proceed: () => true,
        );
    await tester.pumpAndSettle();
  }

  Future<Item> get(String id) async =>
      (await c.read(itemRepositoryProvider).getById(id))!;

  Future<bool> asks(AssistantClientKey key) async =>
      (await c.read(assistantClientRepositoryProvider).get(key))!.asksFirst;

  testWidgets('hides Areas, at once, before anything is connected', (
    tester,
  ) async {
    await boot(tester);
    expect(find.text('Limits for every app'), findsOneWidget);
    expect(find.text('None. AI apps can see every Area.'), findsOneWidget);
    await tester.tap(find.text('Hidden Areas'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Health'));
    await tester.pumpAndSettle();
    final limits = c.read(assistantLimitsRepositoryProvider);
    expect((await limits.get()).hiddenAreas.single.id, 'health');
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Done'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hidden from AI apps: Health'), findsOneWidget);

    await tester.tap(find.text('Include notes'));
    await tester.pumpAndSettle();
    expect((await limits.get()).includeNotes, isFalse);
    expect(find.textContaining('but no notes'), findsOneWidget);
  }, variant: mac);

  testWidgets('deleting a hidden Area warns, then waits for a decision', (
    tester,
  ) async {
    await boot(
      tester,
      start: '/settings/areas',
      seed: () => c.read(assistantLimitsRepositoryProvider).hide(health),
    );
    await tester.tap(find.text('Health').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('This Area is hidden from AI apps.'),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    c.read(routerProvider).go('/settings/assistants');
    await tester.pumpAndSettle();
    expect(
      find.textContaining('The hidden Area “Health” was deleted'),
      findsOneWidget,
    );
    await tester.tap(find.text('Show what has no Area'));
    await tester.pumpAndSettle();
    expect(find.textContaining('was deleted or'), findsNothing);
    expect(
      (await c.read(assistantLimitsRepositoryProvider).get()).hiddenAreas,
      isEmpty,
    );
  }, variant: mac);

  testWidgets('Ask before changes: for all, and for each app', (tester) async {
    await boot(
      tester,
      seed: () async {
        await grant(claude);
        await grant(codex);
        await grant(
          const AssistantClientKey('Reader'),
          access: AssistantAccess.read,
        );
      },
    );
    expect(find.text('You review changes before they are made.'), findsOne);
    expect(find.text('Ask before changes by Reader'), findsNothing);

    // Cancel keeps asking.
    await tester.tap(find.text('Ask before changes'));
    await tester.pumpAndSettle();
    expect(find.text('Make changes without asking?'), findsOneWidget);
    expect(find.textContaining('without you seeing it first'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await asks(claude), isTrue);

    await tester.tap(find.text('Ask before changes by Codex'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Don’t ask'));
    await tester.pumpAndSettle();
    expect((await asks(claude), await asks(codex)), (true, false));
    expect(find.textContaining('except from Codex'), findsOneWidget);

    await tester.tap(find.text('Ask before changes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Don’t ask'));
    await tester.pumpAndSettle();
    expect(await asks(claude), isFalse);
    expect(find.textContaining('Changes are made at once.'), findsOneWidget);

    // Turning it back on needs no question.
    await tester.tap(find.text('Ask before changes'));
    await tester.pumpAndSettle();
    expect((await asks(claude), await asks(codex)), (true, true));
  }, variant: mac);

  testWidgets(
    'with no app that can change items there is nothing to turn off',
    (tester) async {
      await boot(tester);
      expect(
        find.textContaining('No connected app can change'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<SwitchListTile>(
              find.widgetWithText(SwitchListTile, 'Ask before changes'),
            )
            .onChanged,
        isNull,
      );
    },
    variant: mac,
  );

  testWidgets('the review panel can stop asking, with Apply only', (
    tester,
  ) async {
    await boot(tester, start: '/waiting', seed: () => grant(claude));
    final reviews = c.read(assistantReviewsProvider);
    final box = find.text('Don’t ask again for Claude Code');

    Future<void> ask(String id) async {
      final call = await renames(tester, [id]);
      unawaited(reviews.request(call));
      await tester.pumpAndSettle();
      await tester.pump(PressGuard.delay);
    }

    await ask('a');
    expect(find.textContaining('From now on'), findsNothing);
    await tester.tap(box);
    await tester.pumpAndSettle();
    expect(find.textContaining('From now on'), findsOneWidget);
    await tester.tap(find.text('Decline all'));
    await tester.pumpAndSettle();
    expect(await asks(claude), isTrue);

    await ask('b');
    await tester.tap(box);
    await tester.pump();
    // What Apply means has changed: it waits again.
    await tester.tap(find.text('Apply 1 change'));
    await tester.pump(PressGuard.delay);
    expect((await get('b')).title, 'Title b');
    await tester.tap(find.text('Apply 1 change'));
    await tester.pumpAndSettle();
    expect((await get('b')).title, 'New b');
    expect(await asks(claude), isFalse);
    await tester.pumpAndSettle(const Duration(seconds: 6));
  }, variant: mac);

  testWidgets('changes made without asking show one quiet notice, with Undo', (
    tester,
  ) async {
    await boot(tester, start: '/waiting');
    final focus = FocusManager.instance.primaryFocus;
    await change(tester, ['a']);
    expect(find.text('Claude Code made 1 change.'), findsOneWidget);
    expect(FocusManager.instance.primaryFocus, focus);
    // What follows while it shows comes as one more.
    await change(tester, ['b']);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await get('a')).title, 'Title a');
    expect((await get('b')).title, 'New b');
    expect(find.text('Claude Code made 1 change.'), findsOneWidget);
    // ⌘Z reaches it like every Undo.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();
    expect((await get('b')).title, 'Title b');
    await tester.pumpAndSettle(const Duration(seconds: 6));
  }, variant: mac);

  testWidgets('activity: says what happened, undoes once, and can be cleared', (
    tester,
  ) async {
    await boot(tester);
    expect(find.textContaining('Nothing yet.'), findsOneWidget);
    await change(tester, ['a']);
    await tester.pumpAndSettle(const Duration(seconds: 6));
    final log = c.read(assistantActivityLogProvider);
    for (var i = 0; i < 3; i++) {
      log.read(claude, 'list_items', {'view': 'next', 'area': 'work'});
    }
    log.read(codex, 'get_item', {'id': 'b'});
    log.read(codex, 'search', {'query': 'tax'});
    await log.flush();
    final activity = c.read(assistantActivityRepositoryProvider);
    for (final state in [
      AssistantActivityState.timedOut,
      AssistantActivityState.declined,
    ]) {
      await activity.add(
        codex,
        'change_items',
        at: now.add(const Duration(minutes: 1)),
        state: state,
        detail: const AssistantActivityDetail(titles: ['X'], count: 2),
      );
    }
    await tester.pumpAndSettle();
    expect(find.byType(AssistantActivityTile), findsNWidgets(5));
    await tester.tap(find.text('Show all activity'));
    await tester.pumpAndSettle();
    expect(find.byType(AssistantActivityTile), findsNWidgets(6));
    expect(find.text('Read: Next actions, Work'), findsOneWidget);
    expect(find.textContaining('3 times'), findsOneWidget);
    expect(find.text('Read: Title b'), findsOneWidget);
    expect(find.text('Searched for “tax”'), findsOneWidget);
    expect(find.text('Wanted to make 2 changes'), findsNWidgets(2));
    expect(find.textContaining('No answer in time'), findsOneWidget);
    expect(find.textContaining('You declined'), findsOneWidget);
    expect(find.text('Changed “Title a” · Title'), findsOneWidget);
    expect(find.textContaining('“Clearer”'), findsOneWidget);

    expect(find.bySemanticsLabel('Undo: Changed “Title a” · Title'), findsOne);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await get('a')).title, 'Title a');
    expect(find.textContaining('Undone'), findsOneWidget);
    expect(find.text('Undo'), findsNothing);

    await tester.tap(find.tooltip('Clear activity'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Clear activity'));
    await tester.pumpAndSettle();
    expect(find.byType(AssistantActivityTile), findsNothing);
    expect(await activity.watch(since: DateTime(2000)).first, isEmpty);
  }, variant: mac);

  testWidgets('undoing a capture goes through Trash, and back', (tester) async {
    await boot(tester);
    await c.read(assistantWritesProvider).capture(
      claude,
      c.read(assistantToolsProvider),
      [(title: 'Passport', notes: null)],
    );
    await tester.pumpAndSettle();
    expect(find.text('Captured “Passport”'), findsOneWidget);
    Future<List<Item>> all() =>
        c.read(itemRepositoryProvider).allRestorable(includeTrash: true);
    Future<Item?> passport() async =>
        (await all()).where((i) => i.title == 'Passport').firstOrNull;

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await passport())!.status, ItemStatus.trashed);
    expect(find.text('Deleted 1 item.'), findsOneWidget);
    expect(find.textContaining('Undone'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await passport())!.status, ItemStatus.inbox);
    expect(find.textContaining('Undone'), findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle(const Duration(seconds: 6));
    expect(await passport(), isNull);
    expect(find.textContaining('Undone'), findsOneWidget);
  }, variant: mac);

  testWidgets('the approval dialog names the hidden Areas', (tester) async {
    await boot(tester);
    Future<void> ask(String name) async {
      unawaited(
        c.read(assistantApprovalsProvider).request(AssistantClientKey(name)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AssistantApprovalDialog), findsOneWidget);
    }

    await ask('One');
    expect(find.textContaining('No Areas are hidden.'), findsOneWidget);
    await tester.tap(find.text("Don't allow"));
    await tester.pumpAndSettle();
    await c.read(assistantLimitsRepositoryProvider).hide(health);
    await ask('Two');
    expect(
      find.text('It won’t see these hidden Areas: Health.'),
      findsOneWidget,
    );
    await tester.tap(find.text("Don't allow"));
    await tester.pumpAndSettle();
  }, variant: mac);

  testWidgets('fits a narrow window with large text, in the dark', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    Future<void> seed() async {
      final limits = c.read(assistantLimitsRepositoryProvider);
      await limits.hide(health);
      await limits.hide(const Area(id: 'gone', name: 'An Area long gone'));
      await c
          .read(assistantActivityRepositoryProvider)
          .add(
            codex,
            'change_items',
            at: now,
            state: AssistantActivityState.partlyUndone,
            detail: AssistantActivityDetail(
              titles: ['A long title ' * 10],
              count: 1,
              applied: 1,
              kept: 1,
              reason: 'A long reason ' * 20,
            ),
          );
    }

    await boot(tester, size: const Size(480, 5000), textScale: 2, seed: seed);
    await tester.scrollUntilVisible(
      find.textContaining('Partly undone'),
      400,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Hidden Areas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hidden Areas'));
    await tester.pumpAndSettle();
    expect(find.byType(CheckboxListTile), findsNWidgets(2));
    // Closes from the keyboard.
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(CheckboxListTile), findsNothing);
  }, variant: mac);
}
