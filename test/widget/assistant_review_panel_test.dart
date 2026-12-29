import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/assistant/assistant_changes.dart';
import 'package:cleartray/application/assistant/assistant_controller.dart';
import 'package:cleartray/application/assistant/assistant_reviews.dart';
import 'package:cleartray/core/assistant_platform.dart';
import 'package:cleartray/data/providers.dart';
import 'package:cleartray/domain/assistant/assistant_client.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/assistant/assistant_review_panel.dart';
import 'package:cleartray/features/assistant/press_guard.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/features/shell/desktop_sidebar.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/assistant_fakes.dart';
import '../support/harness.dart';

/// The review panel in the whole Mac app (ADR 0023 §5).
void main() {
  const mac = TargetPlatformVariant({TargetPlatform.macOS});
  const claude = AssistantClientKey('claude-code');
  const codex = AssistantClientKey('Codex');
  final now = DateTime(2026, 12, 8, 10);

  late ProviderContainer c;

  Future<void> boot(
    WidgetTester tester, {
    Size size = const Size(1280, 800),
    String start = '/waiting',
    double textScale = 1,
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
      prefsValues: {'onboarding_complete_v1': true, 'today_enabled': true},
    );
    addTearDown(env.dispose);
    c = env.container([
      assistantPlatformProvider.overrideWithValue(FakeAssistantPlatform()),
      assistantTransportProvider.overrideWithValue(FakeAssistantTransport()),
    ]);
    for (final id in ['a', 'b', 'c']) {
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
    await tester.pumpWidget(
      UncontrolledProviderScope(container: c, child: const TrayzeroApp()),
    );
    await tester.pumpAndSettle();
    c.read(routerProvider).go(start);
    await tester.pumpAndSettle();
  }

  /// Asks like an assistant would; completes with its result.
  Future<({Future<Map<String, Object?>> result})> ask(
    WidgetTester tester,
    List<Map<String, Object?>> changes, {
    AssistantClientKey key = claude,
    String reason = 'You said these are done',
    bool settled = true,
  }) async {
    // A one-shot read of a database stream needs real time.
    final call = (await tester.runAsync(
      () => c.read(assistantChangesProvider).readItemChanges({
        'changes': changes,
        'reason': reason,
      }),
    ))!;
    expect(call.proposals, hasLength(changes.length));
    final result = c
        .read(assistantReviewsProvider)
        .request(
          AssistantReviewCall(
            key: key,
            session: Object(),
            proposals: call.proposals,
            reason: call.reason,
          ),
        )
        .then(call.result);
    await tester.pumpAndSettle();
    if (settled) await tester.pump(PressGuard.delay);
    return (result: result);
  }

  Map<String, Object?> rename(String id, [String? title]) => {
    'type': 'rename',
    'id': id,
    'title': title ?? 'New $id',
  };

  List<Object?> results(Map<String, Object?> result) => [
    for (final r in result['results']! as List) (r as Map)['result'],
  ];

  Future<Item> get(String id) async =>
      (await c.read(itemRepositoryProvider).getById(id))!;

  final panel = find.byType(AssistantReviewPanel);
  Finder inPanel(Finder finder) => find.descendant(of: panel, matching: finder);

  bool canApply(WidgetTester tester) =>
      tester
          .widget<FilledButton>(inPanel(find.byType(FilledButton)))
          .onPressed !=
      null;

  testWidgets(
    'a project plan shows the destination, mode, policy and Next impact together',
    (tester) async {
      await boot(tester);
      await c
          .read(projectRepositoryProvider)
          .upsert(
            Project(
              id: 'p',
              title: 'Launch',
              status: ProjectStatus.active,
              createdAt: now,
              updatedAt: now,
            ),
          );
      await tester.pumpAndSettle();
      final call = (await tester.runAsync(() async {
        return c.read(assistantChangesProvider).readPlan({
          'projectId': 'p',
          'requestId': 'review-plan',
          'mode': 'phases',
          'reason': 'Prepare first',
          'sections': [
            {
              'title': 'Preparation',
              'actions': [
                {'title': 'Instrument', 'notes': 'Track starts'},
              ],
            },
            {
              'title': 'Experiments',
              'oneAtATime': true,
              'actions': [
                {'title': 'Test price'},
              ],
            },
          ],
        }, codex);
      }))!;
      final reviews = c.read(assistantReviewsProvider);
      final pending = reviews.request(
        AssistantReviewCall(
          key: codex,
          session: Object(),
          proposals: call.proposals,
          reason: call.reason,
        ),
      );
      await tester.pumpAndSettle();
      for (final text in [
        'Launch',
        'Parallel → Phases',
        'Joining Next actions',
        'Track starts',
        'One at a time',
        'Test price',
      ]) {
        expect(inPanel(find.textContaining(text)), findsWidgets);
      }
      expect(inPanel(find.byType(CheckboxListTile)), findsNWidgets(2));
      expect(inPanel(find.text('Don’t ask again for Codex')), findsOneWidget);
      reviews.decline(reviews.current!.calls);
      await pending;
      await tester.pumpAndSettle();
    },
    variant: mac,
  );

  testWidgets('shows beside the page; applies what is checked, with Undo', (
    tester,
  ) async {
    await boot(tester);
    final sidebar = tester.state(find.byType(DesktopSidebar));
    expect(panel, findsNothing);

    final call = await ask(tester, [
      {'type': 'complete', 'id': 'a'},
      rename('b'),
      {'type': 'set_dates', 'id': 'c', 'due': '2026-12-10T15:00'},
    ]);
    expect(find.text('Claude Code wants to make 3 changes'), findsOneWidget);
    expect(find.text('Claude Code says'), findsOneWidget);
    expect(find.text('“You said these are done”'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('Title: from Title b to New b')),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp('Status: from Waiting for to Done')),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp(r'Due: from Not set to Thu, Dec 10 3:00')),
      findsOneWidget,
    );
    // The page is still there, beside it.
    expect(find.text('Title a').hitTestable(), findsNWidgets(2));
    expect(tester.state(find.byType(DesktopSidebar)), same(sidebar));
    expect(tester.getSize(panel).width, 361);

    await tester.tap(inPanel(find.text('Title a')));
    await tester.pump();
    expect((await get('b')).title, 'Title b');
    await tester.tap(find.text('Apply 2 changes'));
    await tester.pumpAndSettle();
    expect(results(await call.result), ['declined', 'applied', 'applied']);
    expect(panel, findsNothing);
    expect((await get('a')).status, ItemStatus.waiting);
    expect((await get('b')).title, 'New b');
    expect((await get('c')).dueAt, DateTime(2026, 12, 10, 15));

    expect(find.text('Applied 2 changes.'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await get('b')).title, 'Title b');
    expect((await get('c')).dueAt, isNull);
  }, variant: mac);

  testWidgets('Undo says what it left alone', (tester) async {
    await boot(tester);
    await ask(tester, [rename('a')]);
    await tester.tap(find.text('Apply 1 change'));
    await tester.pumpAndSettle();
    await c
        .read(itemRepositoryProvider)
        .upsert((await get('a')).copyWith(title: 'Mine'));
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 change stayed'), findsOneWidget);
    expect((await get('a')).title, 'Mine');
    await tester.pumpAndSettle(const Duration(seconds: 6));
  }, variant: mac);

  testWidgets('Decline all changes nothing, and neither does no answer', (
    tester,
  ) async {
    await boot(tester);
    final declined = await ask(tester, [rename('a')]);
    await tester.tap(find.text('Decline all'));
    await tester.pumpAndSettle();
    expect(results(await declined.result), ['declined']);
    expect(panel, findsNothing);

    final ignored = await ask(tester, [rename('a')]);
    await tester.pump(const Duration(minutes: 2));
    await tester.pumpAndSettle();
    expect(results(await ignored.result), ['declined']);
    expect(panel, findsNothing);
    expect((await get('a')).title, 'Title a');
  }, variant: mac);

  testWidgets('keys and clicks meant for the page accept nothing', (
    tester,
  ) async {
    await boot(tester, start: '/inbox');
    // Typing a capture when the panel appears.
    final field = find.byType(EditableText).first;
    await tester.tap(field);
    await tester.pump();
    final focus = FocusManager.instance.primaryFocus;
    expect(focus, isNotNull);
    final call = await ask(tester, [rename('a'), rename('b')], settled: false);
    // Not even a narrower page takes the field away while they type.
    expect(FocusManager.instance.primaryFocus, same(focus));
    await tester.enterText(field, 'Buy milk');
    expect(find.text('Buy milk'), findsOneWidget);

    // A click already on its way lands on Apply before it is ready.
    expect(canApply(tester), isFalse);
    await tester.tap(inPanel(find.byType(FilledButton)));
    await tester.pump(PressGuard.delay);
    expect(canApply(tester), isTrue);

    focus!.unfocus();
    await tester.pump();
    for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }
    expect(panel, findsOneWidget);

    // More changes join under the pointer: wait again before accepting them.
    final more = await ask(tester, [rename('c')], settled: false);
    expect(find.text('Claude Code wants to make 3 changes'), findsOneWidget);
    expect(canApply(tester), isFalse);
    await tester.tap(inPanel(find.byType(FilledButton)));
    await tester.pumpAndSettle();
    for (final id in ['a', 'b', 'c']) {
      expect((await get(id)).title, 'Title $id');
    }

    // By keyboard on purpose still works: reach the button, then press.
    await tester.pump(PressGuard.delay);
    Focus.of(tester.element(find.text('Apply 3 changes'))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(results(await call.result), ['applied', 'applied']);
    expect(results(await more.result), ['applied']);
    await tester.pumpAndSettle(const Duration(seconds: 6));
  }, variant: mac);

  testWidgets('a small window shows the panel alone, then the page again', (
    tester,
  ) async {
    await boot(tester, size: const Size(700, 560));
    expect(find.text('Title a').hitTestable(), findsOneWidget);
    await ask(tester, [rename('b')]);
    expect(panel, findsOneWidget);
    expect(find.text('Title a').hitTestable(), findsNothing);
    final other = await ask(tester, [rename('c')], key: codex);
    // The other app waits its turn.
    expect(find.text('Claude Code wants to make 1 change'), findsOneWidget);

    await tester.tap(find.text('Apply 1 change'));
    await tester.pumpAndSettle();
    expect(find.text('Codex wants to make 1 change'), findsOneWidget);
    // The Undo for the first stays in reach.
    await tester.tap(find.text('Undo').hitTestable());
    await tester.pumpAndSettle();
    expect((await get('b')).title, 'Title b');

    await tester.tap(find.text('Decline all'));
    await tester.pumpAndSettle();
    expect(results(await other.result), ['declined']);
    expect(find.text('Title a').hitTestable(), findsOneWidget);
  }, variant: mac);

  testWidgets('long text at large sizes, all of it readable', (tester) async {
    for (final (size, scale) in [
      (const Size(1280, 800), 1.0),
      (const Size(1280, 800), 2.0),
      (const Size(480, 400), 1.5),
    ]) {
      await boot(tester, size: size, textScale: scale);
      final notes = [for (var i = 0; i < 40; i++) 'Line $i'].join('\n');
      await ask(tester, [
        rename('a', 'word ' * 99),
        {'type': 'set_notes', 'id': 'b', 'notes': notes},
        rename('c', 'x' * 400),
      ], reason: 'because ' * 60);
      expect(tester.takeException(), isNull);
      final list = inPanel(find.byType(Scrollable)).first;
      await tester.scrollUntilVisible(find.text(notes), 100, scrollable: list);
      expect(tester.widget<Text>(find.text(notes)).maxLines, 6);
      final tile = find.ancestor(
        of: find.text(notes),
        matching: find.byType(CheckboxListTile),
      );
      final showAll = find.descendant(
        of: tile,
        matching: find.text('Show all'),
      );
      await tester.ensureVisible(showAll);
      await tester.pumpAndSettle();
      await tester.tap(showAll);
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.text(notes)).maxLines, isNull);
      await tester.scrollUntilVisible(
        find.text('Decline all'),
        300,
        scrollable: list,
      );
      await tester.ensureVisible(find.text('Decline all'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Decline all'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 1));
    }
  }, variant: mac);

  testWidgets('a new project lists what it adds', (tester) async {
    await boot(tester);
    final call = (await tester.runAsync(
      () => c.read(assistantChangesProvider).readProject({
        'title': 'Launch site',
        'outcome': 'The site is live',
        'actions': ['Pick a host', 'Write the copy'],
      }, clientName: 'Claude Code'),
    ))!;
    final result = c
        .read(assistantReviewsProvider)
        .request(
          AssistantReviewCall(
            key: claude,
            session: Object(),
            proposals: call.proposals,
          ),
        );
    await tester.pumpAndSettle();
    await tester.pump(PressGuard.delay);
    for (final text in [
      'Launch site',
      'New project',
      'The site is live',
      '• Pick a host',
      '• Write the copy',
    ]) {
      expect(inPanel(find.text(text)), findsOneWidget);
    }
    // No reason given: nothing is put in the assistant's mouth.
    expect(find.text('Claude Code says'), findsNothing);
    await tester.tap(find.text('Apply 1 change'));
    await tester.pumpAndSettle();
    expect((await result).values.single.result, AssistantChangeResult.applied);
    final project = (await tester.runAsync(
      () => c.read(projectRepositoryProvider).watchAll().first,
    ))!.single;
    expect(project.addedBy, 'Claude Code');
    await tester.pumpAndSettle(const Duration(seconds: 6));
  }, variant: mac);

  testWidgets('a change to the item open in an editor keeps its typed text', (
    tester,
  ) async {
    await boot(tester, start: '/item/a');
    final fields = find.descendant(
      of: find.byType(ItemEditScreen),
      matching: find.byType(EditableText),
    );
    final notes = find.ancestor(
      of: find.text(lookupAppLocalizations(const Locale('en')).notesLabel),
      matching: find.byType(TextField),
    );
    await ask(tester, [rename('a')]);
    await tester.enterText(
      notes.evaluate().isNotEmpty ? notes.first : fields.last,
      'Typed just now',
    );
    // Inside the editor's save delay.
    await tester.tap(find.text('Apply 1 change'));
    await tester.pumpAndSettle();
    final saved = await get('a');
    expect((saved.title, saved.notes), ('New a', 'Typed just now'));
    expect([
      for (final e in fields.evaluate())
        (e.widget as EditableText).controller.text,
    ], containsAll(['New a', 'Typed just now']));

    // Leaving the editor saves nothing old over it.
    c.read(routerProvider).go('/inbox');
    await tester.pumpAndSettle(const Duration(seconds: 6));
    expect((await get('a')).title, 'New a');
  }, variant: mac);
}
