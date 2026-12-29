import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/data/providers.dart';
import 'package:cleartray/domain/checklist_text.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/checklist/checklist_inline.dart';
import 'package:cleartray/features/common/complete_circle.dart';
import 'package:cleartray/features/common/item_list_tile.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/features/item_edit/item_inspector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';

/// Checklists on cards, rows and in both editors (ADR 0037).
void main() {
  const mac = TargetPlatformVariant({TargetPlatform.macOS});
  final now = DateTime(2026, 5, 14, 9);
  late TestEnv env;

  setUp(
    () async => env = await TestEnv.create(
      now: now,
      prefsValues: {'onboarding_complete_v1': true},
    ),
  );
  tearDown(() => env.dispose());

  Future<Item> put(List<ChecklistLine> lines, {Item? item}) async {
    final c = env.container();
    final task =
        item ??
        anItem(id: 'pack', title: 'Pack', status: ItemStatus.nextAction);
    await c.read(itemRepositoryProvider).upsert(task);
    await c.read(checklistRepositoryProvider).add(task.id, lines);
    return task;
  }

  Future<List<String>> shown() async => [
    for (final i
        in await env
            .container()
            .read(checklistRepositoryProvider)
            .getForItem('pack'))
      '${i.done ? 'x' : '-'} ${i.title}',
  ];

  const lines = [
    (title: 'Passport', done: true),
    (title: 'Tickets', done: false),
    (title: 'Adapter', done: false),
  ];

  final section = find.byKey(const Key('checklist-section'));
  Finder field(String text) => find.descendant(
    of: section,
    matching: find.widgetWithText(TextField, text),
  );
  Finder pill() => find.byType(ChecklistPill);

  Future<void> settle(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  }

  Future<void> pumpTile(
    WidgetTester tester,
    Item item, {
    VoidCallback? onTap,
    VoidCallback? onComplete,
    bool selectionMode = false,
    bool fixedHeight = false,
  }) async {
    await pumpApp(
      tester,
      Scaffold(
        body: Column(
          children: [
            ItemListTile(
              item: item,
              onTap: onTap,
              onComplete: onComplete,
              selectionMode: selectionMode,
              fixedHeight: fixedHeight,
              onToggleSelected: () {},
            ),
          ],
        ),
      ),
      env: env,
    );
    await tester.pumpAndSettle();
  }

  for (final (name, variant) in [
    ('card', TargetPlatformVariant.only(TargetPlatform.iOS)),
    ('row', mac),
  ]) {
    group('a $name', () {
      testWidgets('opens the checklist in place, to tick without opening the '
          'task', (tester) async {
        var opened = 0;
        var completed = 0;
        final item = await put(lines);
        await pumpTile(
          tester,
          item,
          onTap: () => opened++,
          onComplete: () => completed++,
        );
        expect(find.text('1/3'), findsOneWidget);
        expect(find.text('Tickets'), findsNothing);

        await tester.tap(pill());
        await tester.pumpAndSettle();
        await tester.tap(find.text('Tickets'));
        await tester.pumpAndSettle();
        expect(find.text('2/3'), findsOneWidget);
        expect(find.byKey(const Key('checklist-all-ticked')), findsNothing);
        await tester.tap(find.text('Adapter'));
        await tester.pumpAndSettle();
        expect(await shown(), ['x Passport', 'x Tickets', 'x Adapter']);
        // Offered, never done by itself.
        expect(completed, 0);
        await tester.tap(find.text('Mark complete'));
        await tester.pumpAndSettle();
        expect(completed, 1);
        expect(opened, 0);

        await tester.tap(pill());
        await tester.pumpAndSettle();
        expect(find.text('Tickets'), findsNothing);
        await settle(tester);
      }, variant: variant);

      testWidgets('without a checklist shows no count', (tester) async {
        await pumpTile(tester, await put(const []));
        expect(pill(), findsNothing);
      }, variant: variant);

      testWidgets('while selecting only shows the count', (tester) async {
        await pumpTile(tester, await put(lines), selectionMode: true);
        await tester.tap(pill());
        await tester.pumpAndSettle();
        expect(find.text('1/3'), findsOneWidget);
        expect(find.text('Tickets'), findsNothing);
      }, variant: variant);
    });
  }

  testWidgets('says its count and state to a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpTile(tester, await put(lines));
    await tester.tap(pill());
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Checklist, 1 of 3')),
      isSemantics(isButton: true, isExpanded: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Passport')),
      isSemantics(isChecked: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  testWidgets('a row of fixed height cannot open it', (tester) async {
    await pumpTile(tester, await put(lines), fixedHeight: true);
    await tester.tap(pill());
    await tester.pumpAndSettle();
    expect(find.text('Tickets'), findsNothing);
  }, variant: mac);

  group('the phone editor', () {
    Future<void> open(WidgetTester tester) async {
      await pumpApp(tester, const ItemEditScreen(itemId: 'pack'), env: env);
      await tester.pumpAndSettle();
    }

    testWidgets('starts a checklist; Return adds the next and ends it', (
      tester,
    ) async {
      await put(const []);
      await open(tester);
      expect(section, findsNothing);
      await tester.tap(find.byKey(const Key('add-checklist')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('add-checklist')), findsNothing);

      // The new item has the cursor.
      tester.testTextInput.enterText('Passport');
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();
      tester.testTextInput.enterText('Tickets');
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();
      expect(await shown(), ['- Passport', '- Tickets']);
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();
      expect(await shown(), ['- Passport', '- Tickets']);
      expect(
        find.descendant(of: section, matching: find.byType(TextField)),
        findsNWidgets(2),
      );
      expect(find.text('Item removed.'), findsNothing);
      await settle(tester);
    });

    testWidgets('Return splits an item at the cursor', (tester) async {
      await put(const [(title: 'Milk and eggs', done: false)]);
      await open(tester);
      await tester.tap(field('Milk and eggs'));
      await tester.pump();
      final text = tester.widget<TextField>(field('Milk and eggs')).controller!;
      text.selection = const TextSelection.collapsed(offset: 4);
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();
      expect(await shown(), ['- Milk', '- and eggs']);
      await settle(tester);
    });

    testWidgets('pasted lines become items', (tester) async {
      await put(lines);
      await open(tester);
      await tester.enterText(field('Tickets'), 'Tickets\n- [x] Socks\n* Hat');
      await tester.pumpAndSettle();
      expect(await shown(), [
        'x Passport',
        '- Tickets',
        'x Socks',
        '- Hat',
        '- Adapter',
      ]);
      await settle(tester);
    });

    testWidgets('saves typed text on leaving, before the save delay', (
      tester,
    ) async {
      await put(lines);
      await open(tester);
      await tester.enterText(field('Tickets'), 'Train tickets');
      expect(await ItemEditScreen.flushOpenEditors(), isTrue);
      expect(await shown(), ['x Passport', '- Train tickets', '- Adapter']);

      await tester.enterText(field('Adapter'), 'Two adapters');
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      expect((await shown()).last, '- Two adapters');
      await settle(tester);
    });

    testWidgets('an emptied item goes, with Undo', (tester) async {
      await put(lines);
      await open(tester);
      await tester.enterText(field('Tickets'), '');
      FocusManager.instance.primaryFocus!.unfocus();
      await tester.pumpAndSettle();
      expect(await shown(), ['x Passport', '- Adapter']);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(await shown(), ['x Passport', '- Tickets', '- Adapter']);
      expect(field('Tickets'), findsOneWidget);
      await settle(tester);
    });

    testWidgets('a tick made elsewhere shows without disturbing typing', (
      tester,
    ) async {
      await put(lines);
      await open(tester);
      await tester.enterText(field('Adapter'), 'Adapter, EU');
      final repository = env.container().read(checklistRepositoryProvider);
      final tickets = (await repository.getForItem('pack'))[1];
      await repository.setDone(tickets.id, true);
      await tester.pumpAndSettle();
      expect(find.textContaining('2 of 3'), findsOneWidget);
      expect(field('Adapter, EU'), findsOneWidget);
      await settle(tester);
      expect(await shown(), ['x Passport', 'x Tickets', '- Adapter, EU']);
    });

    testWidgets('takes [ ] lines from the notes on request', (tester) async {
      await put(
        const [],
        item: anItem(
          id: 'pack',
          title: 'Pack',
          status: ItemStatus.nextAction,
          notes: 'Lisbon\n[ ] Passport\n[x] Tickets',
        ),
      );
      await open(tester);
      await tester.tap(find.text('Turn 2 lines into a checklist'));
      await tester.pumpAndSettle();
      expect(await shown(), ['- Passport', 'x Tickets']);
      expect(find.widgetWithText(TextField, 'Lisbon'), findsOneWidget);
      expect(find.byKey(const Key('checklist-from-notes')), findsNothing);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(await shown(), isEmpty);
      expect(find.text('Turn 2 lines into a checklist'), findsOneWidget);
      await settle(tester);
    });

    testWidgets('its menu unticks, deletes with Undo', (tester) async {
      await put(lines);
      await open(tester);
      Future<void> choose(String label) async {
        await tester.tap(find.byKey(const Key('checklist-menu')));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      await choose('Untick all');
      expect(await shown(), ['- Passport', '- Tickets', '- Adapter']);
      await choose('Delete checklist');
      expect(await shown(), isEmpty);
      expect(section, findsNothing);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(await shown(), ['- Passport', '- Tickets', '- Adapter']);
      expect(section, findsOneWidget);
      await settle(tester);
    });
  });

  group('the Mac inspector', () {
    Future<ProviderContainer> boot(WidgetTester tester) async {
      ReceiveSharingIntent.setMockValues(
        initialMedia: [],
        mediaStream: const Stream.empty(),
      );
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(1280, 800);
      addTearDown(tester.view.reset);
      final container = env.container();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const TrayzeroApp(),
        ),
      );
      await tester.pumpAndSettle();
      container.read(routerProvider).go('/do');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pack').first);
      await tester.pumpAndSettle();
      expect(find.byType(ItemInspectorView), findsOneWidget);
      return container;
    }

    Future<void> key(WidgetTester tester, LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    testWidgets('moves between items and removes an empty one by keyboard', (
      tester,
    ) async {
      await put(lines);
      await boot(tester);
      await tester.tap(field('Tickets'));
      await tester.pumpAndSettle();
      await key(tester, LogicalKeyboardKey.arrowDown);
      TextField at(String text) => tester.widget<TextField>(field(text));
      expect(at('Adapter').focusNode!.hasFocus, isTrue);
      await key(tester, LogicalKeyboardKey.arrowUp);
      expect(at('Tickets').focusNode!.hasFocus, isTrue);
      await tester.enterText(field('Tickets'), '');
      await key(tester, LogicalKeyboardKey.backspace);
      expect(at('Passport').focusNode!.hasFocus, isTrue);
      expect(await shown(), ['x Passport', '- Adapter']);
      await settle(tester);
    }, variant: mac);

    testWidgets('Tab goes on through the items and out of the list', (
      tester,
    ) async {
      await put(lines);
      await boot(tester);
      await tester.tap(field('Tickets'));
      await tester.pumpAndSettle();
      bool inField(String text) =>
          tester.widget<TextField>(field(text)).focusNode!.hasFocus;
      Future<void> tabTo(String text) async {
        for (var i = 0; i < 5 && !inField(text); i++) {
          await key(tester, LogicalKeyboardKey.tab);
        }
        expect(inField(text), isTrue, reason: text);
      }

      await key(tester, LogicalKeyboardKey.tab);
      expect(inField('Tickets'), isFalse);
      await tabTo('Adapter');
      for (var i = 0; i < 5; i++) {
        await key(tester, LogicalKeyboardKey.tab);
        for (final text in ['Passport', 'Tickets', 'Adapter']) {
          expect(inField(text), isFalse, reason: text);
        }
      }
      await settle(tester);
    }, variant: mac);

    testWidgets('the grip moves an item with the arrow keys', (tester) async {
      await put(lines);
      await boot(tester);
      final id =
          (await env
                  .container()
                  .read(checklistRepositoryProvider)
                  .getForItem('pack'))
              .last
              .id;
      Focus.of(
        tester.element(find.byKey(Key('checklist-grip-$id'))),
      ).requestFocus();
      await tester.pump();
      await key(tester, LogicalKeyboardKey.arrowUp);
      await key(tester, LogicalKeyboardKey.arrowUp);
      expect(await shown(), ['- Adapter', 'x Passport', '- Tickets']);
      await settle(tester);
    }, variant: mac);

    testWidgets('a tick in the row shows in the inspector beside it', (
      tester,
    ) async {
      await put(lines);
      await boot(tester);
      await tester.tap(pill());
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(ChecklistInline),
          matching: find.text('Tickets'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('2 of 3'), findsOneWidget);
      await settle(tester);
    }, variant: mac);

    testWidgets('completing from the list keeps text just typed', (
      tester,
    ) async {
      await put(lines);
      await boot(tester);
      await tester.enterText(field('Tickets'), 'Train tickets');
      await tester.tap(find.byType(CompleteCircle).first);
      await tester.pumpAndSettle();
      expect((await shown())[1], '- Train tickets');
      await settle(tester);
    }, variant: mac);

    testWidgets('turns the task into a project, with Undo', (tester) async {
      await put(lines);
      final c = await boot(tester);
      await tester.tap(find.byKey(const Key('checklist-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Turn into project'));
      await tester.pumpAndSettle();
      expect(
        find.text('Turned into a project with 2 actions.'),
        findsOneWidget,
      );
      final items = c.read(itemRepositoryProvider);
      expect((await items.getById('pack'))!.status, ItemStatus.project);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect((await items.getById('pack'))!.status, ItemStatus.nextAction);
      expect(await shown(), ['x Passport', '- Tickets', '- Adapter']);
      await settle(tester);
    }, variant: mac);
  });
}
