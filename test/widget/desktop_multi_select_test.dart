import 'dart:ui' show Tristate;

import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/item_card.dart';
import 'package:cleartray/features/common/item_list_batch_panel.dart';
import 'package:cleartray/features/common/item_list_keys.dart';
import 'package:cleartray/features/common/item_list_status_bar.dart';
import 'package:cleartray/features/common/item_row.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/features/search/command_palette.dart';
import 'package:cleartray/features/shell/desktop_toolbar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';
import '../support/menu_bar_recorder.dart';

const _mac = TargetPlatformVariant({TargetPlatform.macOS});
final _now = DateTime(2026, 5, 14, 9);

Future<ProviderContainer> _boot(
  WidgetTester tester, {
  Size size = const Size(1280, 800),
  String start = '/do',
}) async {
  ReceiveSharingIntent.setMockValues(
    initialMedia: [],
    mediaStream: const Stream.empty(),
  );
  final env = await TestEnv.create(
    now: _now,
    prefsValues: {
      'onboarding_complete_v1': true,
      'reference_tab_enabled_v1': false,
      'today_enabled': false,
    },
  );
  addTearDown(env.dispose);
  final container = env.container();
  await _seed(container);
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const TrayzeroApp()),
  );
  await tester.pumpAndSettle();
  container.read(routerProvider).go(start);
  await tester.pumpAndSettle();
  return container;
}

String _location(ProviderContainer c) =>
    c.read(routerProvider).state.uri.toString();

Future<Item?> _stored(ProviderContainer c, String id) =>
    c.read(itemRepositoryProvider).getById(id);

Finder _row(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(ItemRow)).first;

Finder _panel() => find.byType(ItemListBatchPanel);

Finder _inPanel(String text) =>
    find.descendant(of: _panel(), matching: find.text(text));

Finder _editor() => find.byType(ItemEditScreen);

/// The rows selected together in the list on screen.
Set<String> _batch() => ItemListKeys.activeSelection()!.batch.value;

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Clicks [finder] with [modifier] held.
Future<void> _clickWith(
  WidgetTester tester,
  LogicalKeyboardKey modifier,
  Finder finder,
) async {
  await tester.sendKeyDownEvent(modifier);
  await tester.tap(finder);
  await tester.sendKeyUpEvent(modifier);
  await tester.pumpAndSettle();
}

Future<void> _cmdClick(WidgetTester tester, String title) =>
    _clickWith(tester, LogicalKeyboardKey.metaLeft, _row(title));

Future<void> _shiftClick(WidgetTester tester, String title) =>
    _clickWith(tester, LogicalKeyboardKey.shiftLeft, _row(title));

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

Future<void> _chord(
  WidgetTester tester,
  LogicalKeyboardKey modifier,
  LogicalKeyboardKey key,
) async {
  await tester.sendKeyDownEvent(modifier);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(modifier);
  await tester.pumpAndSettle();
}

/// Lets any Undo snackbar time out, so no timer outlives the test.
Future<void> _finish(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 10));
  await tester.pumpAndSettle();
}

/// Selects "Call Sam" and "Call the bank" together.
Future<void> _selectTwoCalls(WidgetTester tester) async {
  await _cmdClick(tester, 'Call Sam');
  await _cmdClick(tester, 'Call the bank');
}

void main() {
  setUp(resetCommandPalette);

  group('selecting', () {
    testWidgets('⌘-click opens one row, adds a second and shows the batch '
        'panel; ⌘-click again takes a row back out', (tester) async {
      final c = await _boot(tester);
      await _cmdClick(tester, 'Call Sam');
      // One row selected is the inspector's, as a plain click.
      expect(_location(c), '/item/call?workspace=do');
      expect(_editor(), findsOneWidget);
      expect(_panel(), findsNothing);

      await _cmdClick(tester, 'Call the bank');
      expect(_batch(), {'call', 'call2'});
      expect(_panel(), findsOneWidget);
      expect(_editor(), findsNothing);
      expect(_inPanel('2 selected'), findsOneWidget);
      // Both rows show as selected, and the footer counts them.
      expect(
        tester.getSemantics(_row('Call Sam')).flagsCollection.isSelected,
        Tristate.isTrue,
      );
      expect(
        tester.getSemantics(_row('Call the bank')).flagsCollection.isSelected,
        Tristate.isTrue,
      );
      expect(
        find.descendant(
          of: find.byType(ItemListStatusBar),
          matching: find.textContaining('2 selected', findRichText: true),
        ),
        findsOneWidget,
      );

      // Back to one: that one opens in the inspector.
      await _cmdClick(tester, 'Call Sam');
      expect(_batch(), isEmpty);
      expect(_panel(), findsNothing);
      expect(_location(c), '/item/call2?workspace=do');
      expect(_editor(), findsOneWidget);
      await _finish(tester);
    }, variant: _mac);

    testWidgets('Shift-click selects the range from the open row', (
      tester,
    ) async {
      await _boot(tester);
      await _tap(tester, _row('Call Sam'));
      await _shiftClick(tester, 'Sweep porch');
      expect(_batch(), {'call', 'call2', 'sweep'});
      expect(_inPanel('3 selected'), findsOneWidget);
      // A plain click goes back to one row.
      await _tap(tester, _row('Call the bank'));
      expect(_batch(), isEmpty);
      expect(_editor(), findsOneWidget);
      await _finish(tester);
    }, variant: _mac);

    testWidgets('⌘A selects every row of a list on its own, beside it; Esc '
        'clears', (tester) async {
      final c = await _boot(tester);
      expect(_editor(), findsNothing);
      await _chord(
        tester,
        LogicalKeyboardKey.metaLeft,
        LogicalKeyboardKey.keyA,
      );
      final rows = ItemListKeys.activeSelection()!.rows;
      expect(_batch(), rows.toSet());
      expect(rows.length, greaterThan(2));
      expect(_panel(), findsOneWidget);
      // The list stays: nothing was opened.
      expect(_location(c), '/do');

      await _key(tester, LogicalKeyboardKey.escape);
      expect(_batch(), isEmpty);
      expect(_panel(), findsNothing);
      expect(_location(c), '/do');
      await _finish(tester);
    }, variant: _mac);

    testWidgets('Edit › Select All selects the rows, or a focused field\'s '
        'text', (tester) async {
      final bar = MenuBarRecorder(tester);
      await _boot(tester);
      await bar.select('Select All');
      await tester.pumpAndSettle();
      expect(_batch(), ItemListKeys.activeSelection()!.rows.toSet());
      expect(_panel(), findsOneWidget);
      await _key(tester, LogicalKeyboardKey.escape);

      final field = find.byKey(desktopCaptureFieldKey);
      await tester.enterText(field, 'Call Sam');
      await bar.select('Select All');
      await tester.pumpAndSettle();
      expect(_batch(), isEmpty);
      final selection = tester.widget<TextField>(field).controller!.selection;
      expect((selection.start, selection.end), (0, 8));
      await _finish(tester);
    }, variant: _mac);

    testWidgets('Shift+↓ extends from the open row and Esc closes it all', (
      tester,
    ) async {
      final c = await _boot(tester);
      await _tap(tester, _row('Call Sam'));
      await _chord(
        tester,
        LogicalKeyboardKey.shiftLeft,
        LogicalKeyboardKey.arrowDown,
      );
      expect(_batch(), {'call', 'call2'});
      await _chord(
        tester,
        LogicalKeyboardKey.shiftLeft,
        LogicalKeyboardKey.arrowDown,
      );
      expect(_batch(), {'call', 'call2', 'sweep'});
      await _chord(
        tester,
        LogicalKeyboardKey.shiftLeft,
        LogicalKeyboardKey.arrowUp,
      );
      expect(_batch(), {'call', 'call2'});

      await _key(tester, LogicalKeyboardKey.escape);
      expect(_batch(), isEmpty);
      expect(_location(c), '/do');
      await _finish(tester);
    }, variant: _mac);

    testWidgets('the batch panel is reachable by Tab and its buttons are '
        'labelled', (tester) async {
      await _boot(tester);
      await _selectTwoCalls(tester);
      final handle = tester.ensureSemantics();
      expect(
        find.bySemanticsLabel('Actions for 2 selected items'),
        findsOneWidget,
      );
      for (final label in ['Complete', 'Move to project', 'Set context…']) {
        expect(tester.getSemantics(_inPanel(label)).label, contains(label));
      }
      handle.dispose();

      var reached = false;
      for (var i = 0; i < 60 && !reached; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final focus = FocusManager.instance.primaryFocus?.context;
        reached =
            focus != null &&
            find
                .descendant(of: _panel(), matching: find.byWidget(focus.widget))
                .evaluate()
                .isNotEmpty;
      }
      expect(reached, isTrue);
      await _finish(tester);
    }, variant: _mac);

    testWidgets('leaving the list clears the selection', (tester) async {
      final c = await _boot(tester);
      await _selectTwoCalls(tester);
      expect(_batch(), hasLength(2));
      c.read(routerProvider).go('/waiting');
      await tester.pumpAndSettle();
      expect(_panel(), findsNothing);
      await _cmdClick(tester, 'Logo from Ana');
      await _cmdClick(tester, 'Quote from Lee');
      expect(_batch(), {'wait', 'wait2'});
      await _finish(tester);
    }, variant: _mac);
  });

  group('batch actions', () {
    testWidgets('only actions valid for every selected item show', (
      tester,
    ) async {
      await _boot(tester, start: '/waiting');
      await _cmdClick(tester, 'Logo from Ana');
      await _cmdClick(tester, 'Quote from Lee');
      expect(_inPanel('Complete'), findsOneWidget);
      expect(_inPanel('Move to Someday'), findsOneWidget);
      expect(_inPanel('Move to Next actions'), findsOneWidget);
      expect(_inPanel('Defer until'), findsNothing);
      expect(_inPanel('Reschedule'), findsNothing);
      expect(_inPanel('Delete'), findsOneWidget);
      expect(_inPanel('Clear selection'), findsOneWidget);

      await _tap(tester, _inPanel('Clear selection'));
      expect(_panel(), findsNothing);
      await _finish(tester);
    }, variant: _mac);

    testWidgets('Complete completes every selected item with one Undo', (
      tester,
    ) async {
      final c = await _boot(tester);
      await _selectTwoCalls(tester);
      await _tap(tester, _inPanel('Complete'));
      expect((await _stored(c, 'call'))!.completedAt, isNotNull);
      expect((await _stored(c, 'call2'))!.completedAt, isNotNull);
      expect((await _stored(c, 'sweep'))!.completedAt, isNull);
      expect(find.text('Completed 2 items.'), findsOneWidget);
      // Both left the list: nothing is selected and the inspector closed.
      expect(_panel(), findsNothing);
      expect(_location(c), '/do');

      await _tap(tester, find.text('Undo'));
      expect((await _stored(c, 'call'))!.completedAt, isNull);
      expect((await _stored(c, 'call2'))!.completedAt, isNull);
      await _finish(tester);
    }, variant: _mac);

    testWidgets('Move to project moves every selected item with one Undo', (
      tester,
    ) async {
      final c = await _boot(tester);
      await _selectTwoCalls(tester);
      await _tap(tester, _inPanel('Move to project'));
      await _tap(
        tester,
        find.descendant(
          of: find.byType(Dialog),
          matching: find.text('Launch site'),
        ),
      );
      expect((await _stored(c, 'call'))!.projectId, 'site');
      expect((await _stored(c, 'call2'))!.projectId, 'site');
      expect(find.text('Moved 2 to Launch site.'), findsOneWidget);
      // Still Next actions: they stay selected.
      expect(_batch(), {'call', 'call2'});

      await _tap(tester, find.text('Undo'));
      expect((await _stored(c, 'call'))!.projectId, isNull);
      expect((await _stored(c, 'call2'))!.projectId, isNull);
      await _finish(tester);
    }, variant: _mac);

    testWidgets('Set context sets every selected item\'s context with one '
        'Undo', (tester) async {
      final c = await _boot(tester);
      await _selectTwoCalls(tester);
      await _tap(tester, _inPanel('Set context…'));
      await _tap(
        tester,
        find.descendant(
          of: find.byType(SimpleDialog),
          matching: find.text('@Home'),
        ),
      );
      expect((await _stored(c, 'call'))!.contextId, 'home');
      expect((await _stored(c, 'call2'))!.contextId, 'home');
      expect(find.text('Set the context of 2 items.'), findsOneWidget);

      await _tap(tester, find.text('Undo'));
      expect((await _stored(c, 'call'))!.contextId, 'calls');
      expect((await _stored(c, 'call2'))!.contextId, 'calls');
      await _finish(tester);
    }, variant: _mac);

    testWidgets('Delete asks first, then trashes every selected item with '
        'one Undo', (tester) async {
      final c = await _boot(tester);
      await _selectTwoCalls(tester);
      await _tap(tester, _inPanel('Delete'));
      expect(find.text('Delete 2 items?'), findsOneWidget);
      // Cancel changes nothing.
      await _tap(tester, find.text('Cancel'));
      expect((await _stored(c, 'call'))!.status, ItemStatus.nextAction);
      expect(_batch(), {'call', 'call2'});

      await _tap(tester, _inPanel('Delete'));
      await _tap(
        tester,
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Delete'),
        ),
      );
      expect((await _stored(c, 'call'))!.status, ItemStatus.trashed);
      expect((await _stored(c, 'call2'))!.status, ItemStatus.trashed);
      expect(_panel(), findsNothing);

      await _tap(tester, find.text('Undo'));
      expect((await _stored(c, 'call'))!.status, ItemStatus.nextAction);
      expect((await _stored(c, 'call2'))!.status, ItemStatus.nextAction);
      await _finish(tester);
    }, variant: _mac);

    testWidgets('Move to Someday files a list on its own; the rows leave', (
      tester,
    ) async {
      final c = await _boot(tester, start: '/waiting');
      await _chord(
        tester,
        LogicalKeyboardKey.metaLeft,
        LogicalKeyboardKey.keyA,
      );
      expect(_batch(), {'wait', 'wait2'});
      await _tap(tester, _inPanel('Move to Someday'));
      expect((await _stored(c, 'wait'))!.status, ItemStatus.someday);
      expect((await _stored(c, 'wait2'))!.status, ItemStatus.someday);
      expect(_panel(), findsNothing);
      expect(_location(c), '/waiting');
      await _finish(tester);
    }, variant: _mac);

    testWidgets('a project\'s steps select together; Defer until defers '
        'them all', (tester) async {
      final c = await _boot(tester, start: '/project/site');
      await _cmdClick(tester, 'Write copy');
      await _cmdClick(tester, 'Draft the FAQ');
      expect(_batch(), {'copy', 'faq'});
      expect(_editor(), findsNothing);
      expect(_inPanel('Defer until'), findsOneWidget);
      expect(_inPanel('Move to Next actions'), findsNothing);

      await _tap(tester, _inPanel('Defer until'));
      await _tap(tester, find.text('20'));
      await _tap(tester, find.text('OK'));
      expect((await _stored(c, 'copy'))!.deferUntil, isNotNull);
      expect((await _stored(c, 'faq'))!.deferUntil, isNotNull);
      expect(find.text('Deferred 2 items.'), findsOneWidget);
      await _finish(tester);
    }, variant: _mac);
  });

  testWidgets('Reschedule asks for a day and keeps each Calendar item\'s own '
      'time', (tester) async {
    final c = await _boot(tester);
    await c.read(itemRepositoryProvider).upsertAll([
      anItem(
        id: 'standup',
        title: 'Standup',
        status: ItemStatus.calendar,
        dueAt: DateTime(2026, 5, 18, 9),
      ),
      anItem(
        id: 'bank',
        title: 'Bank holiday',
        status: ItemStatus.calendar,
        dueAt: DateTime(2026, 5, 19),
      ).copyWith(isAllDay: true),
    ]);
    c.read(routerProvider).go('/calendar');
    await tester.pumpAndSettle();
    for (final title in ['Standup', 'Bank holiday', 'Dentist']) {
      await _cmdClick(tester, title);
    }
    expect(_batch(), {'standup', 'bank', 'dentist'});
    await _tap(tester, _inPanel('Reschedule'));
    await _tap(tester, find.text('25'));
    await _tap(tester, find.text('OK'));
    expect(find.byType(TimePickerDialog), findsNothing);
    expect(
      find.text('Moved 3 items to Mon, May 25. Times kept.'),
      findsOneWidget,
    );
    expect((await _stored(c, 'standup'))!.dueAt, DateTime(2026, 5, 25, 9));
    expect((await _stored(c, 'dentist'))!.dueAt, DateTime(2026, 5, 25, 15));
    final bank = (await _stored(c, 'bank'))!;
    expect(bank.dueAt, DateTime(2026, 5, 25));
    expect(bank.isAllDay, isTrue);
    // Still on Calendar: they stay selected.
    expect(_batch(), {'standup', 'bank', 'dentist'});

    await _tap(tester, find.text('Undo'));
    expect((await _stored(c, 'standup'))!.dueAt, DateTime(2026, 5, 18, 9));
    expect((await _stored(c, 'dentist'))!.dueAt, DateTime(2026, 5, 20, 15));
    expect((await _stored(c, 'bank'))!.dueAt, DateTime(2026, 5, 19));
    expect((await _stored(c, 'bank'))!.isAllDay, isTrue);
    await _finish(tester);
  }, variant: _mac);

  testWidgets(
    'phones keep one item at a time',
    (tester) async {
      final c = await _boot(tester, size: const Size(400, 800));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.tap(
        find.ancestor(
          of: find.text('Call Sam'),
          matching: find.byType(ItemCard),
        ),
      );
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();
      expect(_panel(), findsNothing);
      expect(find.byType(ItemRow), findsNothing);
      expect(_location(c), startsWith('/item/call'));
      await _finish(tester);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}

Future<void> _seed(ProviderContainer c) async {
  final contexts = c.read(contextRepositoryProvider);
  await contexts.upsert(
    const GtdContext(
      id: 'calls',
      name: '@Calls',
      icon: 'phone',
      color: 0,
      sortOrder: 0,
    ),
  );
  await contexts.upsert(
    const GtdContext(
      id: 'home',
      name: '@Home',
      icon: 'home',
      color: 0,
      sortOrder: 1,
    ),
  );
  await c
      .read(projectRepositoryProvider)
      .upsert(
        Project(
          id: 'site',
          title: 'Launch site',
          status: ProjectStatus.active,
          createdAt: _now,
          updatedAt: _now,
        ),
      );
  final items = c.read(itemRepositoryProvider);
  for (final item in [
    anItem(
      id: 'call',
      title: 'Call Sam',
      status: ItemStatus.nextAction,
      contextId: 'calls',
    ),
    anItem(
      id: 'call2',
      title: 'Call the bank',
      status: ItemStatus.nextAction,
      contextId: 'calls',
    ),
    anItem(
      id: 'sweep',
      title: 'Sweep porch',
      status: ItemStatus.nextAction,
      contextId: 'home',
    ),
    anItem(
      id: 'copy',
      title: 'Write copy',
      status: ItemStatus.nextAction,
      projectId: 'site',
    ),
    anItem(
      id: 'faq',
      title: 'Draft the FAQ',
      status: ItemStatus.nextAction,
      projectId: 'site',
    ),
    anItem(
      id: 'wait',
      title: 'Logo from Ana',
      status: ItemStatus.waiting,
      waitingOn: 'Ana',
    ),
    anItem(
      id: 'wait2',
      title: 'Quote from Lee',
      status: ItemStatus.waiting,
      waitingOn: 'Lee',
    ),
    anItem(id: 'some', title: 'Learn the cello', status: ItemStatus.someday),
    anItem(id: 'some2', title: 'Visit Lisbon', status: ItemStatus.someday),
    anItem(
      id: 'dentist',
      title: 'Dentist',
      status: ItemStatus.calendar,
      dueAt: DateTime(2026, 5, 20, 15),
    ),
    anItem(id: 'ref', title: 'Wifi password', status: ItemStatus.reference),
    anItem(id: 'ref2', title: 'Boiler manual', status: ItemStatus.reference),
  ]) {
    await items.upsert(item);
  }
}
