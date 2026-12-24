import 'dart:async';

import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/item_card.dart';
import 'package:cleartray/features/common/item_row.dart';
import 'package:cleartray/features/inbox/inbox_screen.dart';
import 'package:cleartray/features/inbox/inbox_selection.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/features/process/clarify_one_screen.dart';
import 'package:cleartray/features/shell/desktop_sidebar.dart';
import 'package:cleartray/features/shell/desktop_toolbar.dart';
import 'package:flutter/gestures.dart' show kSecondaryButton;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';

const _mac = TargetPlatformVariant({TargetPlatform.macOS});
const _phones = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.iOS,
});

final _now = DateTime(2026, 5, 14, 9);

/// The app in a window of [size] on the Inbox, with three items to clarify,
/// the newest first.
Future<(ProviderContainer, ItemRepository)> _boot(
  WidgetTester tester, {
  Size size = const Size(1280, 800),
  bool seed = true,
}) async {
  ReceiveSharingIntent.setMockValues(
    initialMedia: [],
    mediaStream: const Stream.empty(),
  );
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final env = await TestEnv.create(
    now: _now,
    prefsValues: {'onboarding_complete_v1': true},
  );
  addTearDown(env.dispose);
  final items = ItemRepository(env.db, env.clock);
  if (seed) {
    for (final (id, title, minutesAgo) in [
      ('a', 'Alpha', 1),
      ('b', 'Bravo', 2),
      ('c', 'Charlie', 3),
    ]) {
      await items.upsert(
        anItem(
          id: id,
          title: title,
          createdAt: _now.subtract(Duration(minutes: minutesAgo)),
        ),
      );
    }
  }
  final container = env.container();
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const TrayzeroApp()),
  );
  await tester.pumpAndSettle();
  container.read(routerProvider).go('/inbox');
  await tester.pumpAndSettle();
  return (container, items);
}

String _location(ProviderContainer c) =>
    c.read(routerProvider).state.uri.toString();

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

/// Lets snack bars and their purge timers finish.
Future<void> _finish(WidgetTester tester) =>
    tester.pumpAndSettle(const Duration(seconds: 6));

/// The title of the item being clarified.
String _clarifying(WidgetTester tester) => tester
    .widget<Text>(
      find.descendant(
        of: find.byKey(const Key('clarify-title')),
        matching: find.byType(Text),
      ),
    )
    .data!;

Finder _row(String title) => find.descendant(
  of: find.byKey(const Key('clarify-queue')),
  matching: find.text(title),
);

final _workbench = find.descendant(
  of: find.byType(InboxScreen),
  matching: find.byType(ClarifyOneScreen),
);

Finder _inBar(Finder matching) => find.descendant(
  of: find.byType(DesktopToolbar).hitTestable(),
  matching: matching,
);

Finder _inPanel(String text) => find.descendant(
  of: find.byType(InboxBulkActionsPanel),
  matching: find.text(text),
);

void main() {
  group('beside the sidebar, the Inbox is the Clarify workbench', () {
    testWidgets('dense rows beside the outcomes, under the Inbox bar', (
      tester,
    ) async {
      final (c, _) = await _boot(tester);
      expect(_workbench, findsOneWidget);
      expect(find.byType(DesktopSidebar).hitTestable(), findsOneWidget);
      // The Inbox's own bar: no Back, its title, Select and the guide.
      expect(_inBar(find.text('Inbox')), findsOneWidget);
      expect(_inBar(find.text('Process inbox')), findsNothing);
      expect(_inBar(find.byType(BackButton)), findsNothing);
      expect(_inBar(find.byTooltip('Select')), findsOneWidget);
      expect(_inBar(find.byTooltip('How GTD works')), findsOneWidget);
      // Dense rows, newest first, the first being clarified; the status bar
      // counts them. The bar's field captures, so no floating button.
      final rows = find.descendant(
        of: find.byKey(const Key('clarify-queue')),
        matching: find.byType(ItemRow),
      );
      expect(rows, findsNWidgets(3));
      expect(find.byType(ItemCard), findsNothing);
      expect(
        tester.getTopLeft(_row('Alpha')).dy,
        lessThan(tester.getTopLeft(_row('Bravo')).dy),
      );
      expect(_clarifying(tester), 'Alpha');
      expect(
        find.descendant(
          of: find.byType(DesktopToolbar),
          matching: find.text('3 items to clarify'),
        ),
        findsOneWidget,
      );
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.text('Keep as reference'), findsOneWidget);
      // Rows and outcomes share the page, the outcomes keeping their room.
      final queue = tester.getSize(find.byKey(const Key('clarify-queue')));
      expect(queue.width, inInclusiveRange(300, 420));
      expect(_location(c), '/inbox');
    }, variant: _mac);

    testWidgets('a row click clarifies that item in place', (tester) async {
      final (c, _) = await _boot(tester);
      await tester.tap(_row('Charlie'));
      await tester.pumpAndSettle();
      expect(_clarifying(tester), 'Charlie');
      expect(_location(c), '/inbox');
      expect(find.byType(ItemEditScreen), findsNothing);
      // J and K move through the rows from there.
      await _key(tester, LogicalKeyboardKey.keyK);
      expect(_clarifying(tester), 'Bravo');
      await _key(tester, LogicalKeyboardKey.keyJ);
      expect(_clarifying(tester), 'Charlie');
    }, variant: _mac);

    testWidgets('titles have the date column until a capture has a date', (
      tester,
    ) async {
      final (_, items) = await _boot(tester);
      double titleWidth(String title) => tester
          .getSize(
            find
                .ancestor(of: _row(title), matching: find.byType(Expanded))
                .first,
          )
          .width;
      final undated = titleWidth('Alpha');

      await items.upsert(
        anItem(
          id: 'b',
          title: 'Bravo',
          createdAt: _now.subtract(const Duration(minutes: 2)),
          dueAt: DateTime(2026, 5, 15),
        ),
      );
      await tester.pumpAndSettle();
      expect(titleWidth('Alpha'), lessThan(undated - 50));
      expect(
        find.descendant(
          of: find.ancestor(of: _row('Bravo'), matching: find.byType(ItemRow)),
          matching: find.text('Tomorrow'),
        ),
        findsOneWidget,
      );
    }, variant: _mac);

    testWidgets("Clarify's keys file from the Inbox, and take their turn", (
      tester,
    ) async {
      final (c, items) = await _boot(tester);
      // S files the item being clarified; the next one follows.
      await _key(tester, LogicalKeyboardKey.keyS);
      expect((await items.getById('a'))!.status, ItemStatus.someday);
      expect(_clarifying(tester), 'Bravo');
      expect(
        find.descendant(
          of: find.byType(DesktopToolbar),
          matching: find.text('2 items to clarify'),
        ),
        findsOneWidget,
      );

      // Chords belong to the app.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();
      expect((await items.getById('b'))!.status, ItemStatus.inbox);

      // A held key files one item, not a run of them.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyS);
      await tester.pumpAndSettle();
      expect((await items.getById('b'))!.status, ItemStatus.someday);
      expect((await items.getById('c'))!.status, ItemStatus.inbox);

      // While the bar's capture field has focus, letters are text.
      final field = find.byKey(desktopCaptureFieldKey).hitTestable();
      await tester.tap(field);
      await tester.pumpAndSettle();
      await _key(tester, LogicalKeyboardKey.keyT);
      expect((await items.getById('c'))!.status, ItemStatus.inbox);
      // Esc hands the keys back.
      await _key(tester, LogicalKeyboardKey.escape);
      await _key(tester, LogicalKeyboardKey.keyT);
      expect((await items.getById('c'))!.status, ItemStatus.trashed);
      expect(_location(c), '/inbox');
      await _finish(tester);
    }, variant: _mac);

    testWidgets('a row completes in place, the two-minute way, and its menu '
        'opens the editor beside the Inbox', (tester) async {
      final (c, items) = await _boot(tester);
      await tester.tap(_row('Bravo'), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mark complete'));
      await tester.pumpAndSettle();
      expect((await items.getById('b'))!.status, ItemStatus.done);
      expect(_clarifying(tester), 'Alpha');

      await tester.tap(_row('Charlie'), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      // Clicking a row clarifies it, so its menu says so; the editor is the
      // other entry.
      final entries = find.byWidgetPredicate((w) => w is PopupMenuEntry);
      expect(
        find.descendant(of: entries, matching: find.text('Clarify')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: entries, matching: find.text('Edit')),
        findsNothing,
      );
      await tester.tap(find.text('Edit all details'));
      await tester.pumpAndSettle();
      expect(_location(c), '/item/c?workspace=inbox');
      expect(find.byType(ItemEditScreen), findsOneWidget);
      // The Inbox stays beside it, as its list.
      expect(
        find.descendant(
          of: find.byType(InboxScreen),
          matching: find.text('Alpha'),
        ),
        findsOneWidget,
      );
      await _finish(tester);
    }, variant: _mac);

    testWidgets('picking rows trades the outcomes for the bulk actions', (
      tester,
    ) async {
      final (c, items) = await _boot(tester);
      await tester.tap(_inBar(find.byTooltip('Select')));
      await tester.pumpAndSettle();
      expect(find.byType(InboxBulkActionsPanel), findsOneWidget);
      expect(find.text('Keep as reference'), findsNothing);
      expect(find.text('0 selected'), findsNWidgets(2));

      // A click picks a row rather than clarifying it.
      await tester.tap(_row('Alpha'));
      await tester.tap(_row('Charlie'));
      await tester.pumpAndSettle();
      expect(find.text('2 selected'), findsNWidgets(2));

      // Clarify's keys wait meanwhile.
      await _key(tester, LogicalKeyboardKey.keyT);
      expect((await items.getById('a'))!.status, ItemStatus.inbox);

      await tester.tap(_inPanel('Someday'));
      await tester.pumpAndSettle();
      expect((await items.getById('a'))!.status, ItemStatus.someday);
      expect((await items.getById('b'))!.status, ItemStatus.inbox);
      expect((await items.getById('c'))!.status, ItemStatus.someday);
      expect(find.text('Moved 2 to Someday.'), findsOneWidget);
      // Picking ends with the action; Bravo is left to clarify.
      expect(find.byType(InboxBulkActionsPanel), findsNothing);
      expect(_clarifying(tester), 'Bravo');
      expect(_location(c), '/inbox');
      await _finish(tester);
    }, variant: _mac);

    testWidgets('Context sets the picked rows and leaves them to clarify', (
      tester,
    ) async {
      final (c, items) = await _boot(tester);
      await c
          .read(contextRepositoryProvider)
          .upsert(
            const GtdContext(
              id: 'errands',
              name: '@Errands',
              icon: 'home',
              color: 0,
              sortOrder: 0,
            ),
          );
      await tester.tap(_inBar(find.byTooltip('Select')));
      await tester.pumpAndSettle();
      await tester.tap(_row('Alpha'));
      await tester.tap(_row('Charlie'));
      await tester.pumpAndSettle();

      // Esc closes only the picker.
      await tester.tap(_inPanel('Context'));
      await tester.pumpAndSettle();
      await _key(tester, LogicalKeyboardKey.escape);
      expect(find.byType(SimpleDialog), findsNothing);
      expect(find.text('2 selected'), findsNWidgets(2));

      await tester.tap(_inPanel('Context'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(SimpleDialog),
          matching: find.text('@Errands'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(InboxBulkActionsPanel), findsNothing);
      expect((await items.getById('a'))!.contextId, 'errands');
      expect((await items.getById('b'))!.contextId, isNull);
      expect((await items.getById('c'))!.contextId, 'errands');
      expect((await items.getById('a'))!.status, ItemStatus.inbox);
      await _finish(tester);
    }, variant: _mac);

    testWidgets('Select all, Done and Esc while picking', (tester) async {
      final (_, items) = await _boot(tester);
      // ⌘-click starts picking with that row.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.tap(_row('Bravo'));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();
      expect(find.text('1 selected'), findsNWidgets(2));

      // Esc stops picking and gives the keys back to Clarify.
      await _key(tester, LogicalKeyboardKey.escape);
      expect(find.byType(InboxBulkActionsPanel), findsNothing);
      expect(find.text('Keep as reference'), findsOneWidget);

      await tester.tap(_inBar(find.byTooltip('Select')));
      await tester.pumpAndSettle();
      await tester.tap(_inBar(find.text('All')));
      await tester.pumpAndSettle();
      expect(find.text('3 selected'), findsNWidgets(2));
      await tester.tap(_inPanel('Done'));
      await tester.pumpAndSettle();
      for (final id in ['a', 'b', 'c']) {
        expect((await items.getById(id))!.status, ItemStatus.done, reason: id);
      }
      await _finish(tester);
    }, variant: _mac);

    testWidgets('picking survives the window narrowing to the list', (
      tester,
    ) async {
      await _boot(tester);
      await tester.tap(_inBar(find.byTooltip('Select')));
      await tester.pumpAndSettle();
      await tester.tap(_row('Bravo'));
      await tester.pumpAndSettle();

      tester.view.physicalSize = const Size(1000, 800);
      await tester.pumpAndSettle();
      expect(_workbench, findsNothing);
      expect(find.byType(InboxSelectionActionBar), findsOneWidget);
      expect(find.text('1 selected'), findsOneWidget);
    }, variant: _mac);

    testWidgets('an empty Inbox is a calm Inbox zero', (tester) async {
      await _boot(tester, seed: false);
      expect(find.byType(InboxScreen), findsOneWidget);
      expect(find.text('Inbox zero'), findsOneWidget);
      expect(
        find.text(
          'Nothing to clarify. Click Capture to brain-dump anything that has '
          "your attention — you'll process it later.",
        ),
        findsOneWidget,
      );
      // No celebration, Back or Select; Capture goes to the bar's field.
      expect(find.byIcon(Icons.celebration_outlined), findsNothing);
      expect(_inBar(find.byType(BackButton)), findsNothing);
      expect(_inBar(find.byTooltip('Select')), findsNothing);
      await tester.tap(find.text('Capture something'));
      await tester.pumpAndSettle();
      final field = tester.widget<TextField>(
        find.byKey(desktopCaptureFieldKey).hitTestable(),
      );
      expect(field.focusNode!.hasFocus, isTrue);
    }, variant: _mac);

    testWidgets('clarifying the last item ends at Inbox zero with the tally', (
      tester,
    ) async {
      await _boot(tester);
      await _key(tester, LogicalKeyboardKey.keyS);
      await _key(tester, LogicalKeyboardKey.keyT);
      await _key(tester, LogicalKeyboardKey.keyS);
      expect(_workbench, findsNothing);
      expect(find.text('Inbox zero!'), findsOneWidget);
      expect(
        find.text(
          'You filed 2, knocked out 0 in under 2 minutes, and trashed 1. '
          'Nicely done.',
        ),
        findsOneWidget,
      );
      await _finish(tester);
    }, variant: _mac);

    testWidgets('/process is the same workbench, with Back to where it was '
        'opened', (tester) async {
      final (c, items) = await _boot(tester);
      c.read(routerProvider).go('/waiting');
      await tester.pumpAndSettle();
      // As the widget, the palette and cleartray://process open it.
      unawaited(openDeepLink(c.read(routerProvider), '/process'));
      await tester.pumpAndSettle();
      expect(_location(c), '/process');
      expect(find.byType(ClarifyOneScreen), findsOneWidget);
      expect(_inBar(find.text('Process inbox')), findsOneWidget);
      expect(_inBar(find.byType(BackButton)), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('clarify-queue')),
          matching: find.byType(ItemRow),
        ),
        findsNWidgets(3),
      );
      await _key(tester, LogicalKeyboardKey.keyS);
      expect((await items.getById('a'))!.status, ItemStatus.someday);

      await tester.tap(_inBar(find.byType(BackButton)));
      await tester.pumpAndSettle();
      expect(_location(c), '/inbox');
      expect(_workbench, findsOneWidget);
      expect(_clarifying(tester), 'Bravo');
      await _finish(tester);
    }, variant: _mac);
  });

  group('without room for the workbench, the Inbox is its list', () {
    testWidgets('beside the sidebar, a row opens the editor', (tester) async {
      final (c, _) = await _boot(tester, size: const Size(1000, 800));
      expect(find.byType(DesktopSidebar).hitTestable(), findsOneWidget);
      expect(find.byType(ClarifyOneScreen), findsNothing);
      // The Process action leads to Clarify step by step.
      expect(find.text('Process inbox'), findsWidgets);
      // No capture has a date, so no row keeps a column for one.
      expect(
        tester
            .widgetList<ItemRow>(find.byType(ItemRow))
            .map((row) => row.dueColumn),
        [false, false, false],
      );
      await tester.tap(find.text('Bravo'));
      await tester.pumpAndSettle();
      expect(_location(c), '/item/b?workspace=inbox');
      expect(find.byType(ItemEditScreen), findsOneWidget);
      await _finish(tester);
    }, variant: _mac);

    testWidgets('beside the rail', (tester) async {
      await _boot(tester, size: const Size(700, 600));
      expect(find.byType(DesktopSidebar), findsNothing);
      expect(find.byType(NavigationRail).hitTestable(), findsOneWidget);
      expect(find.byType(ClarifyOneScreen), findsNothing);
      expect(find.text('Bravo'), findsOneWidget);
    }, variant: _mac);

    for (final (name, size) in [
      ('a phone', const Size(390, 844)),
      ('a tablet', const Size(1280, 800)),
    ]) {
      testWidgets('on $name, cards and the Capture button as before', (
        tester,
      ) async {
        final (c, _) = await _boot(tester, size: size);
        expect(find.byType(ClarifyOneScreen), findsNothing);
        expect(find.byType(ItemCard), findsNWidgets(3));
        expect(find.byType(ItemRow), findsNothing);
        expect(find.byType(FloatingActionButton), findsOneWidget);
        await tester.tap(find.text('Bravo'));
        await tester.pumpAndSettle();
        expect(_location(c), '/item/b?workspace=inbox');
        await _finish(tester);
      }, variant: _phones);
    }
  });
}
