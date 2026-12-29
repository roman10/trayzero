import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/calendar_aware_date_picker.dart';
import 'package:cleartray/features/common/item_list_keys.dart';
import 'package:cleartray/features/common/item_list_status_bar.dart';
import 'package:cleartray/features/common/item_row.dart';
import 'package:cleartray/features/engage/engage_controller.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/features/search/command_palette.dart';
import 'package:cleartray/features/shell/desktop_sidebar.dart';
import 'package:cleartray/features/shell/desktop_toolbar.dart';
import 'package:flutter/gestures.dart' show kSecondaryButton;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';

const _mac = TargetPlatformVariant({TargetPlatform.macOS});
final _now = DateTime(2026, 5, 14, 9);

Future<ProviderContainer> _boot(
  WidgetTester tester, {
  Size size = const Size(1280, 800),
  String start = '/do',
  bool today = false,
  List<Item> extra = const [],
  Future<void> Function(ProviderContainer c)? before,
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
      'today_enabled': today,
      if (today) 'do_view': 'today',
    },
  );
  addTearDown(env.dispose);
  final container = env.container();
  await _seed(container, extra);
  await before?.call(container);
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
    find.ancestor(of: find.text(title), matching: find.byType(ItemRow));

Finder _editor() => find.byType(ItemEditScreen);

Finder _titleField() =>
    find.descendant(of: _editor(), matching: find.byType(TextField)).first;

EditableText _titleEditable(WidgetTester tester) => tester.widget<EditableText>(
  find.descendant(of: _titleField(), matching: find.byType(EditableText)),
);

Finder _statusBar() => find.byType(ItemListStatusBar);

Finder _toolbar() => find.byType(DesktopToolbar);

/// Move to project's title, not its key hint in the status bar.
Finder _projectPicker() => find.descendant(
  of: find.byType(Dialog),
  matching: find.text('Move to project'),
);

Finder _keyCap(String key) => find.descendant(
  of: _statusBar(),
  matching: find.widgetWithText(KeyCap, key),
);

/// The rows the list on screen offers its keys, in order.
List<String> _rows() => ItemListKeys.activeSelection()!.rows;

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

/// Lets the editor's "Saved" tick and any Undo snackbar time out, so no
/// timer outlives the test.
Future<void> _finish(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 10));
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetCommandPalette);

  group('Next actions', () {
    testWidgets('J with nothing open opens the first row; J, K and the '
        'arrows move through the rows across group headers', (tester) async {
      final c = await _boot(tester);
      expect(_editor(), findsNothing);

      await _key(tester, LogicalKeyboardKey.keyJ);
      expect(_location(c), '/item/call?workspace=do');
      expect(_editor(), findsOneWidget);
      expect(tester.widget<ItemRow>(_row('Call Sam')).highlighted, isTrue);

      await _key(tester, LogicalKeyboardKey.keyJ);
      expect(_location(c), '/item/call2?workspace=do');
      // Past the @Calls group into @Home.
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_location(c), '/item/sweep?workspace=do');
      expect(tester.widget<ItemRow>(_row('Sweep porch')).highlighted, isTrue);
      await _key(tester, LogicalKeyboardKey.keyK);
      expect(_location(c), '/item/call2?workspace=do');
      await _key(tester, LogicalKeyboardKey.arrowUp);
      expect(_location(c), '/item/call?workspace=do');
      // The first row stays put.
      await _key(tester, LogicalKeyboardKey.keyK);
      expect(_location(c), '/item/call?workspace=do');
      await _finish(tester);
    }, variant: _mac);

    testWidgets('Space completes the selected row and moves on; ⌘Z is its '
        'Undo', (tester) async {
      final c = await _boot(tester);
      await _key(tester, LogicalKeyboardKey.keyJ);
      await _key(tester, LogicalKeyboardKey.space);

      expect((await _stored(c, 'call'))!.completedAt, isNotNull);
      expect(_location(c), '/item/call2?workspace=do');
      expect(find.text('Undo'), findsOneWidget);

      await _chord(
        tester,
        LogicalKeyboardKey.metaLeft,
        LogicalKeyboardKey.keyZ,
      );
      expect((await _stored(c, 'call'))!.completedAt, isNull);
      await _finish(tester);
    }, variant: _mac);

    testWidgets('E puts the cursor in the title; Esc comes back to the list, '
        'J saves the draft and moves on, a second Esc closes', (tester) async {
      final c = await _boot(tester);
      await _key(tester, LogicalKeyboardKey.keyJ);
      await _key(tester, LogicalKeyboardKey.keyE);
      expect(_titleEditable(tester).focusNode.hasFocus, isTrue);

      // Letters now type.
      await tester.enterText(_titleField(), 'Call Sam about June');
      await tester.sendKeyEvent(LogicalKeyboardKey.keyJ);
      await tester.pump();
      expect(_location(c), '/item/call?workspace=do');

      await _key(tester, LogicalKeyboardKey.escape);
      expect(_titleEditable(tester).focusNode.hasFocus, isFalse);
      expect(_editor(), findsOneWidget);

      await _key(tester, LogicalKeyboardKey.keyJ);
      expect(_location(c), '/item/call2?workspace=do');
      expect((await _stored(c, 'call'))!.title, 'Call Sam about June');

      await _key(tester, LogicalKeyboardKey.escape);
      expect(_editor(), findsNothing);
      expect(_location(c), '/do');
      await _finish(tester);
    }, variant: _mac);

    testWidgets('Enter also goes to the title', (tester) async {
      await _boot(tester);
      await _key(tester, LogicalKeyboardKey.keyJ);
      await _key(tester, LogicalKeyboardKey.enter);
      expect(_titleEditable(tester).focusNode.hasFocus, isTrue);
      await _finish(tester);
    }, variant: _mac);

    testWidgets('M opens Move to project for the selected row', (tester) async {
      final c = await _boot(tester);
      await _key(tester, LogicalKeyboardKey.keyJ);
      await _key(tester, LogicalKeyboardKey.keyM);
      expect(_projectPicker(), findsWidgets);
      await tester.tap(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.text('Launch site'),
        ),
      );
      await tester.pumpAndSettle();
      expect((await _stored(c, 'call'))!.projectId, 'site');
      await _finish(tester);
    }, variant: _mac);

    testWidgets('the toolbar counts the list; the status bar names the '
        'hidden ones and clears the filters', (tester) async {
      final c = await _boot(tester);
      expect(_statusBar(), findsOneWidget);
      expect(
        find.descendant(
          of: _toolbar(),
          matching: find.textContaining('4 actions'),
        ),
        findsOneWidget,
      );
      for (final key in ['J', 'K', 'Space', 'E', 'M']) {
        expect(_keyCap(key), findsOneWidget, reason: key);
      }

      // Beside the sidebar a context is the page, not a filter on it: the
      // other contexts' actions are not hidden ones.
      c.read(engageFilterProvider.notifier).setContext('calls');
      await tester.pumpAndSettle();
      expect(_rows(), hasLength(2));
      expect(
        find.descendant(
          of: _statusBar(),
          matching: find.textContaining('hidden'),
        ),
        findsNothing,
      );
      // J moves through what shows.
      await _key(tester, LogicalKeyboardKey.keyJ);
      await _key(tester, LogicalKeyboardKey.keyJ);
      await _key(tester, LogicalKeyboardKey.keyJ);
      expect(_location(c), '/item/call2?workspace=do');

      // A filter on the page counts, and clears, within it.
      c.read(engageFilterProvider.notifier).setMaxTime(15);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: _statusBar(),
          matching: find.textContaining('2 hidden by filters'),
        ),
        findsOneWidget,
      );
      await tester.tap(
        find.descendant(of: _statusBar(), matching: find.text('Clear filters')),
      );
      await tester.pumpAndSettle();
      expect(c.read(engageFilterProvider).contextId, 'calls');
      expect(c.read(engageFilterProvider).maxTimeMinutes, isNull);
      expect(
        find.descendant(
          of: _statusBar(),
          matching: find.textContaining('hidden'),
        ),
        findsNothing,
      );
      await _finish(tester);
    }, variant: _mac);
  });

  group('Calendar, Waiting for and Someday / Maybe', () {
    for (final (path, list) in [
      ('/calendar', 'calendar'),
      ('/waiting', 'waiting'),
      ('/someday', 'someday'),
    ]) {
      testWidgets('$list: J, K, Space, E, M and the status bar', (
        tester,
      ) async {
        final c = await _boot(tester, start: path);
        final rows = _rows();
        expect(rows, isNotEmpty);
        expect(
          find.descendant(
            of: _toolbar(),
            matching: find.text(
              rows.length == 1 ? '1 open item' : '${rows.length} open items',
            ),
          ),
          findsOneWidget,
        );
        for (final key in ['J', 'K', 'Space', 'E', 'M']) {
          expect(_keyCap(key), findsOneWidget, reason: key);
        }
        // No sections: nothing to move to (ADR 0025).
        expect(_keyCap('S'), findsNothing);

        await _key(tester, LogicalKeyboardKey.keyJ);
        expect(_location(c), '/item/${rows.first}?workspace=$list');
        if (rows.length > 1) {
          await _key(tester, LogicalKeyboardKey.keyJ);
          expect(_location(c), '/item/${rows[1]}?workspace=$list');
          await _key(tester, LogicalKeyboardKey.keyK);
          expect(_location(c), '/item/${rows.first}?workspace=$list');
        }

        await _key(tester, LogicalKeyboardKey.keyE);
        expect(_titleEditable(tester).focusNode.hasFocus, isTrue);
        await _key(tester, LogicalKeyboardKey.escape);
        expect(_titleEditable(tester).focusNode.hasFocus, isFalse);

        await _key(tester, LogicalKeyboardKey.keyM);
        await tester.tap(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.text('Launch site'),
          ),
        );
        await tester.pumpAndSettle();
        expect((await _stored(c, rows.first))!.projectId, 'site');

        await _key(tester, LogicalKeyboardKey.space);
        expect((await _stored(c, rows.first))!.completedAt, isNotNull);
        await _finish(tester);
      }, variant: _mac);
    }

    testWidgets('Someday sections: headings, collapsing, S and the row menu', (
      tester,
    ) async {
      final c = await _boot(
        tester,
        start: '/someday',
        before: (c) async {
          final sections = c.read(somedaySectionRepositoryProvider);
          await sections.create('Travel');
          await sections.create('Music');
          await sections.file('some2', 'travel');
        },
      );
      Future<Map<String, String>> filings() async => {
        for (final f in await c.read(databaseProvider).select(
          c.read(databaseProvider).somedayFilings,
        ).get())
          f.itemId: f.sectionId,
      };
      // The item in no section first, then the sections' items.
      expect(_rows(), ['some', 'some2']);
      expect(find.byKey(const Key('someday-section-music')), findsOneWidget);
      expect(find.byKey(const Key('someday-new-section')), findsOneWidget);
      expect(_keyCap('S'), findsOneWidget);
      expect(
        find.descendant(of: _toolbar(), matching: find.text('2 open items')),
        findsOneWidget,
      );

      // A collapsed section's rows leave the list and J / K.
      await tester.tap(find.byKey(const Key('someday-section-travel')));
      await tester.pumpAndSettle();
      expect(find.text('Visit Lisbon'), findsNothing);
      expect(_rows(), ['some']);
      await tester.tap(find.byKey(const Key('someday-section-travel')));
      await tester.pumpAndSettle();
      expect(_rows(), ['some', 'some2']);

      // S moves the selected row.
      await _key(tester, LogicalKeyboardKey.keyJ);
      expect(_location(c), '/item/some?workspace=someday');
      await _key(tester, LogicalKeyboardKey.keyS);
      expect(find.text('Move to section'), findsOneWidget);
      await tester.tap(find.text('Music').last);
      await tester.pumpAndSettle();
      expect(await filings(), {'some': 'music', 'some2': 'travel'});

      // And the row's menu.
      await tester.tap(_row('Visit Lisbon'), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Move to section…'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('No section').last);
      await tester.pumpAndSettle();
      expect(await filings(), {'some': 'music'});
      await _finish(tester);
    }, variant: _mac);

    testWidgets('a past-due Calendar row needs a new decision: Space and M '
        'leave it alone', (tester) async {
      final c = await _boot(
        tester,
        // Room for every key hint beside the inspector, in the wide test font.
        size: const Size(1800, 800),
        start: '/calendar',
        extra: [
          anItem(
            id: 'lease',
            title: 'Send the lease back',
            status: ItemStatus.calendar,
            dueAt: DateTime(2026, 5, 12, 10),
          ),
        ],
      );
      expect(_rows(), ['lease', 'dentist']);
      await _key(tester, LogicalKeyboardKey.keyJ);
      expect(_location(c), '/item/lease?workspace=calendar');
      // The status bar names only the keys that work on this row.
      expect(_keyCap('J'), findsOneWidget);
      expect(_keyCap('E'), findsOneWidget);
      expect(_keyCap('Space'), findsNothing);
      expect(_keyCap('M'), findsNothing);
      await _key(tester, LogicalKeyboardKey.space);
      await _key(tester, LogicalKeyboardKey.keyM);
      expect(_projectPicker(), findsNothing);
      expect((await _stored(c, 'lease'))!.completedAt, isNull);
      expect(_location(c), '/item/lease?workspace=calendar');
      // J goes on into today and upcoming, where both keys work again.
      await _key(tester, LogicalKeyboardKey.keyJ);
      expect(_location(c), '/item/dentist?workspace=calendar');
      expect(_keyCap('Space'), findsOneWidget);
      expect(_keyCap('M'), findsOneWidget);
      await _finish(tester);
    }, variant: _mac);
  });

  testWidgets('Reference: J, K and E; nothing to complete or move', (
    tester,
  ) async {
    final c = await _boot(tester, start: '/reference');
    final rows = _rows();
    expect(rows, unorderedEquals(['ref', 'ref2']));
    expect(
      find.descendant(of: _toolbar(), matching: find.text('2 items')),
      findsOneWidget,
    );
    expect(_keyCap('J'), findsOneWidget);
    expect(_keyCap('E'), findsOneWidget);
    expect(_keyCap('Space'), findsNothing);
    expect(_keyCap('M'), findsNothing);

    await _key(tester, LogicalKeyboardKey.keyJ);
    expect(_location(c), '/item/${rows.first}?workspace=reference');
    await _key(tester, LogicalKeyboardKey.keyJ);
    expect(_location(c), '/item/${rows.last}?workspace=reference');
    await _key(tester, LogicalKeyboardKey.space);
    await _key(tester, LogicalKeyboardKey.keyM);
    expect(_projectPicker(), findsNothing);
    expect((await _stored(c, rows.last))!.completedAt, isNull);
    await _key(tester, LogicalKeyboardKey.keyE);
    expect(_titleEditable(tester).focusNode.hasFocus, isTrue);
    await _finish(tester);
  }, variant: _mac);

  testWidgets('Today: J opens the first focused item, Space completes it', (
    tester,
  ) async {
    final c = await _boot(
      tester,
      today: true,
      extra: [
        anItem(
          id: 'focus1',
          title: 'Draft the plan',
          status: ItemStatus.nextAction,
        ).copyWith(focusedAt: _now, focusRank: 0),
        anItem(
          id: 'focus2',
          title: 'Pay the rent',
          status: ItemStatus.nextAction,
        ).copyWith(focusedAt: _now, focusRank: 1),
      ],
    );
    expect(_rows(), ['focus1', 'focus2']);
    expect(_keyCap('Space'), findsOneWidget);
    expect(_keyCap('M'), findsNothing);

    await _key(tester, LogicalKeyboardKey.keyJ);
    expect(_location(c), '/item/focus1?workspace=do');
    await _key(tester, LogicalKeyboardKey.space);
    expect((await _stored(c, 'focus1'))!.completedAt, isNotNull);
    await _finish(tester);
  }, variant: _mac);

  testWidgets('a project outline: J opens the first step, Space completes '
      'it', (tester) async {
    final c = await _boot(tester, start: '/project/site');
    await _key(tester, LogicalKeyboardKey.keyJ);
    expect(_location(c), startsWith('/item/copy?project=site'));
    expect(_editor(), findsOneWidget);
    await _key(tester, LogicalKeyboardKey.space);
    expect((await _stored(c, 'copy'))!.completedAt, isNotNull);
    await _finish(tester);
  }, variant: _mac);

  group('keys stay out of the way', () {
    testWidgets('while typing in the toolbar capture field', (tester) async {
      final c = await _boot(tester);
      await tester.tap(find.byKey(desktopCaptureFieldKey));
      await tester.pumpAndSettle();
      await _key(tester, LogicalKeyboardKey.keyJ);
      await _key(tester, LogicalKeyboardKey.space);
      expect(_location(c), '/do');
      expect(_editor(), findsNothing);
      await _finish(tester);
    }, variant: _mac);

    testWidgets('with a modifier held', (tester) async {
      final c = await _boot(tester);
      for (final modifier in [
        LogicalKeyboardKey.shiftLeft,
        LogicalKeyboardKey.controlLeft,
        LogicalKeyboardKey.altLeft,
        LogicalKeyboardKey.metaLeft,
      ]) {
        await _chord(tester, modifier, LogicalKeyboardKey.keyJ);
        expect(_location(c), '/do', reason: '$modifier');
      }
      await _key(tester, LogicalKeyboardKey.keyJ);
      for (final modifier in [
        LogicalKeyboardKey.shiftLeft,
        LogicalKeyboardKey.altLeft,
      ]) {
        await _chord(tester, modifier, LogicalKeyboardKey.space);
        await _chord(tester, modifier, LogicalKeyboardKey.keyM);
      }
      expect((await _stored(c, 'call'))!.completedAt, isNull);
      expect(_projectPicker(), findsNothing);
      await _finish(tester);
    }, variant: _mac);

    testWidgets('behind a dialog', (tester) async {
      final c = await _boot(tester);
      await _key(tester, LogicalKeyboardKey.keyJ);
      await _key(tester, LogicalKeyboardKey.keyM);
      expect(_projectPicker(), findsWidgets);
      await _key(tester, LogicalKeyboardKey.keyJ);
      await _key(tester, LogicalKeyboardKey.keyK);
      expect(_location(c), '/item/call?workspace=do');
      expect(_projectPicker(), findsWidgets);
      await _finish(tester);
    }, variant: _mac);

    testWidgets('behind the command palette', (tester) async {
      final c = await _boot(tester);
      await _chord(
        tester,
        LogicalKeyboardKey.metaLeft,
        LogicalKeyboardKey.keyK,
      );
      expect(find.byKey(commandPaletteFieldKey), findsOneWidget);
      await _key(tester, LogicalKeyboardKey.keyJ);
      expect(_location(c), '/do');
      expect(find.byKey(commandPaletteFieldKey), findsOneWidget);
      await _finish(tester);
    }, variant: _mac);

    testWidgets('a held Space completes one item, not a run', (tester) async {
      final c = await _boot(tester);
      await _key(tester, LogicalKeyboardKey.keyJ);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect((await _stored(c, 'call'))!.completedAt, isNotNull);
      expect((await _stored(c, 'call2'))!.completedAt, isNull);
      expect(_location(c), '/item/call2?workspace=do');
      await _finish(tester);
    }, variant: _mac);
  });

  group('command palette', () {
    testWidgets('offers the selected item a project and a due date', (
      tester,
    ) async {
      final c = await _boot(tester);
      await _key(tester, LogicalKeyboardKey.keyJ);

      await _chord(
        tester,
        LogicalKeyboardKey.metaLeft,
        LogicalKeyboardKey.keyK,
      );
      expect(find.text('Selected item'), findsOneWidget);
      expect(find.text('Set due date…'), findsOneWidget);
      await tester.tap(find.text('Move to project…'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.text('Launch site'),
        ),
      );
      await tester.pumpAndSettle();
      expect((await _stored(c, 'call'))!.projectId, 'site');

      await _chord(
        tester,
        LogicalKeyboardKey.metaLeft,
        LogicalKeyboardKey.keyK,
      );
      await tester.tap(find.text('Set due date…'));
      await tester.pumpAndSettle();
      expect(find.byType(CalendarAwareDatePickerDialog), findsOneWidget);
      await _key(tester, LogicalKeyboardKey.escape);
      expect(find.byType(CalendarAwareDatePickerDialog), findsNothing);
      expect((await _stored(c, 'call'))!.dueAt, isNull);
      await _finish(tester);
    }, variant: _mac);

    testWidgets('has no selected-item rows with nothing selected', (
      tester,
    ) async {
      await _boot(tester);
      await _chord(
        tester,
        LogicalKeyboardKey.metaLeft,
        LogicalKeyboardKey.keyK,
      );
      expect(find.byKey(commandPaletteFieldKey), findsOneWidget);
      expect(find.text('Selected item'), findsNothing);
      expect(find.text('Move to project…'), findsNothing);
      await _finish(tester);
    }, variant: _mac);
  });

  testWidgets('the sidebar: ↑ and ↓ move between its rows, Enter opens the '
      'list and hands it the keys', (tester) async {
    final c = await _boot(tester);
    Finder sidebarRow(String label) => find.descendant(
      of: find.byType(DesktopSidebar),
      matching: find.text(label),
    );
    bool focused(String label) =>
        Focus.of(tester.element(sidebarRow(label))).hasPrimaryFocus;

    Focus.of(tester.element(sidebarRow('Next actions'))).requestFocus();
    await tester.pumpAndSettle();
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(focused('Calendar'), isTrue);
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(focused('Waiting for'), isTrue);
    await _key(tester, LogicalKeyboardKey.arrowUp);
    expect(focused('Calendar'), isTrue);
    // J does nothing here: the sidebar is not the list.
    await _key(tester, LogicalKeyboardKey.keyJ);
    expect(_location(c), '/do');

    await _key(tester, LogicalKeyboardKey.enter);
    expect(_location(c), '/calendar');
    await _key(tester, LogicalKeyboardKey.keyJ);
    expect(_location(c), '/item/dentist?workspace=calendar');
    await _finish(tester);
  }, variant: _mac);

  group('phones and tablets are unchanged', () {
    for (final (name, size) in [
      ('phone', const Size(390, 844)),
      ('tablet', const Size(1366, 1024)),
    ]) {
      testWidgets(
        '$name: no list keys and no status bar',
        (tester) async {
          final c = await _boot(tester, size: size);
          expect(_statusBar(), findsNothing);
          expect(find.byType(ItemListKeys), findsNothing);
          await _key(tester, LogicalKeyboardKey.keyJ);
          await _key(tester, LogicalKeyboardKey.space);
          expect(_location(c), '/do');
          expect((await _stored(c, 'call'))!.completedAt, isNull);
          await _finish(tester);
        },
        variant: const TargetPlatformVariant({TargetPlatform.iOS}),
      );
    }
  });
}

/// Next actions in two contexts and one in a project, two waiting, two
/// someday, one upcoming Calendar item, two Reference items, and a project.
Future<void> _seed(ProviderContainer c, List<Item> extra) async {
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
    ...extra,
  ]) {
    await items.upsert(item);
  }
}
