import 'dart:ui' show AppExitResponse;

import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/item_workspace.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/fit_or_hide.dart';
import 'package:cleartray/features/common/item_row.dart';
import 'package:cleartray/features/engage/engage_screen.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/features/item_edit/item_inspector.dart';
import 'package:cleartray/features/shell/desktop_sidebar.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';

/// Saves through the database unless told to fail, as a full disk would.
class _FlakyItems extends ItemRepository {
  _FlakyItems(TestEnv env) : super(env.db, env.clock);
  bool fail = false;

  @override
  Future<void> upsert(Item item) async {
    if (fail) throw StateError('write failed');
    await super.upsert(item);
  }
}

final _now = DateTime(2026, 5, 14, 9);

void main() {
  const mac = TargetPlatformVariant({TargetPlatform.macOS});

  late _FlakyItems items;

  void resize(WidgetTester tester, Size size) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
  }

  Future<ProviderContainer> boot(
    WidgetTester tester, {
    Size size = const Size(1280, 800),
    String start = '/do',
    Map<String, Object> prefs = const {},
    String longTitle = '',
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
        ...prefs,
      },
    );
    addTearDown(env.dispose);
    items = _FlakyItems(env);
    final container = env.container([
      itemRepositoryProvider.overrideWithValue(items),
    ]);
    await _seed(container);
    // The window itself, so MediaQuery sees its size too.
    resize(tester, size);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TrayzeroApp(),
      ),
    );
    await tester.pumpAndSettle();
    container.read(routerProvider).go(start);
    await tester.pumpAndSettle();
    return container;
  }

  String location(ProviderContainer c) =>
      c.read(routerProvider).state.uri.toString();

  Future<Item> stored(String id) async => (await items.getById(id))!;

  Finder listRow(String title) =>
      find.ancestor(of: find.text(title), matching: find.byType(ItemRow));

  Finder inspector() => find.byType(ItemInspectorView);

  Finder property(String id) => find.byKey(Key('inspector-row-$id'));

  Finder inProperty(String id, Finder finder) =>
      find.descendant(of: property(id), matching: finder);

  Finder menuItem(String text) => find.descendant(
    of: find.byWidgetPredicate((w) => w is PopupMenuItem),
    matching: find.text(text),
  );

  String saveState(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('inspector-save-state'))).data!;

  Future<void> open(WidgetTester tester, String title) async {
    await tester.tap(listRow(title));
    await tester.pumpAndSettle();
  }

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Lets the editor's "Saved" tick fade, so no timer outlives the test.
  Future<void> finish(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  }

  /// Picks [day] of the shown month in the date picker, then OK.
  Future<void> pickDay(WidgetTester tester, int day) async {
    await tapAndSettle(tester, find.byKey(ValueKey('date-picker-day-$day')));
    await tapAndSettle(tester, find.text('OK'));
  }

  /// The inspector control holding the keyboard, by its key.
  String? focused() {
    final context = FocusManager.instance.primaryFocus?.context;
    String? found;
    context?.visitAncestorElements((element) {
      final key = element.widget.key;
      if (key is ValueKey<String> &&
          (key.value.startsWith('inspector-') ||
              key.value == 'app-bar-complete' ||
              key.value == 'add-checklist')) {
        found = key.value;
        return false;
      }
      return true;
    });
    return found;
  }

  group('rows', () {
    testWidgets('an open row is a property list over the editor\'s draft', (
      tester,
    ) async {
      final c = await boot(tester);
      await open(tester, 'Call Sam');

      expect(location(c), '/item/call?workspace=do');
      expect(inspector(), findsOneWidget);
      // The full form's fields are not shown beside the list.
      expect(find.byKey(const Key('status-field')), findsNothing);
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('inspector-title')))
            .controller!
            .text,
        'Call Sam',
      );
      for (final id in [
        'status',
        'project',
        'context',
        'due',
        'time',
        'energy',
        'defer',
        'repeat',
        'tags',
        'attachments',
      ]) {
        expect(property(id), findsOneWidget, reason: id);
      }
      expect(inProperty('status', find.text('Next action')), findsOneWidget);
      expect(inProperty('context', find.text('@Calls')), findsOneWidget);
      expect(inProperty('project', find.text('No project')), findsOneWidget);
      expect(inProperty('defer', find.text('Available now')), findsOneWidget);
      expect(inProperty('attachments', find.text('Photo')), findsOneWidget);
      // Without a project there is no section; priority is off by default and
      // an area waits behind "More details".
      expect(property('section'), findsNothing);
      expect(property('priority'), findsNothing);
      expect(property('area'), findsNothing);
      expect(find.byKey(const Key('inspector-more-details')), findsOneWidget);
      expect(saveState(tester), 'Saved');
    }, variant: mac);

    testWidgets('menus set the section, context, time, energy and status', (
      tester,
    ) async {
      final c = await boot(tester);
      await open(tester, 'Write copy');

      expect(inProperty('section', find.text('Content')), findsOneWidget);
      await tapAndSettle(tester, property('section'));
      await tapAndSettle(tester, menuItem('Tech'));
      expect((await stored('copy')).sectionId, 'tech');
      expect(inProperty('section', find.text('Tech')), findsOneWidget);

      await tapAndSettle(tester, property('context'));
      await tapAndSettle(tester, menuItem('@Home'));
      expect((await stored('copy')).contextId, 'home');
      expect(inProperty('context', find.text('@Home')), findsOneWidget);
      await tapAndSettle(tester, property('context'));
      await tapAndSettle(tester, menuItem('No context'));
      expect((await stored('copy')).contextId, isNull);
      expect(inProperty('context', find.text('None')), findsOneWidget);

      await tapAndSettle(tester, property('time'));
      await tapAndSettle(tester, menuItem('15 min'));
      expect((await stored('copy')).timeEstimateMinutes, 15);
      expect(inProperty('time', find.text('15 min')), findsOneWidget);
      await tapAndSettle(tester, property('time'));
      await tapAndSettle(tester, menuItem('None'));
      expect((await stored('copy')).timeEstimateMinutes, isNull);

      await tapAndSettle(tester, property('energy'));
      await tapAndSettle(tester, menuItem('High'));
      expect((await stored('copy')).energy, Energy.high);
      expect(inProperty('energy', find.text('High')), findsOneWidget);

      await tapAndSettle(tester, property('status'));
      await tapAndSettle(tester, menuItem('Someday / Maybe'));
      expect((await stored('copy')).status, ItemStatus.someday);
      expect(location(c), '/item/copy?workspace=do');
      await finish(tester);
    }, variant: mac);

    testWidgets('a new context made from the menu goes on the item', (
      tester,
    ) async {
      await boot(tester);
      await open(tester, 'Call Sam');
      await tapAndSettle(tester, property('context'));
      await tapAndSettle(tester, menuItem('New context'));
      await tester.enterText(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.byType(TextField),
        ),
        'Garden',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      final item = await stored('call');
      expect(item.contextId, isNot('calls'));
      expect(item.contextId, isNotNull);
      expect(inProperty('context', find.textContaining('Garden')), findsOne);
      await finish(tester);
    }, variant: mac);

    testWidgets('a date-only due reads as the day; the pickers set and clear '
        'dates', (tester) async {
      await boot(tester);
      await open(tester, 'Sweep porch');

      // Due at local midnight: the day alone, never "12:00 AM".
      expect(inProperty('due', find.text('Thu, May 21')), findsOneWidget);
      expect(inProperty('due', find.textContaining('12:00')), findsNothing);

      // The value opens the editor's picker, where a day is enough.
      await tapAndSettle(tester, property('due'));
      await pickDay(tester, 22);
      expect((await stored('sweep')).dueAt, DateTime(2026, 5, 22));
      expect((await stored('sweep')).dueIsDate, isTrue);
      expect(inProperty('due', find.text('Fri, May 22')), findsOneWidget);

      // A time can be added, and 12:00 AM is one.
      await items.upsert((await stored('sweep')).copyWith(dueDateOnly: false));
      await tester.pumpAndSettle();
      await open(tester, 'Call Sam');
      await open(tester, 'Sweep porch');
      expect(inProperty('due', find.textContaining('12:00')), findsOneWidget);
      await tapAndSettle(tester, property('due'));
      await tapAndSettle(tester, find.tooltip('Remove time'));
      await tapAndSettle(tester, find.byKey(const Key('date-picker-time')));
      await tapAndSettle(tester, find.text('OK').last);
      await tapAndSettle(tester, find.text('OK'));
      expect((await stored('sweep')).dueAt, DateTime(2026, 5, 22, 10));
      expect((await stored('sweep')).dueIsDate, isFalse);

      // A timed due shows its time.
      await items.upsert(
        (await stored('sweep')).copyWith(dueAt: DateTime(2026, 5, 22, 15, 30)),
      );
      await tester.pumpAndSettle();
      await open(tester, 'Call Sam');
      await open(tester, 'Sweep porch');
      expect(inProperty('due', find.textContaining('3:30')), findsOneWidget);

      // × shows on hover and clears.
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(property('due')));
      await tester.pumpAndSettle();
      await tapAndSettle(
        tester,
        inProperty('due', find.tooltip('Clear date')),
      );
      expect((await stored('sweep')).dueAt, isNull);
      expect(inProperty('due', find.text('None')), findsOneWidget);

      // Defer until: date only; Delete on the focused row clears it.
      await tapAndSettle(tester, property('defer'));
      await pickDay(tester, 20);
      expect((await stored('sweep')).deferUntil, DateTime(2026, 5, 20));
      expect(inProperty('defer', find.text('Wed, May 20')), findsOneWidget);
      Focus.of(
        tester.element(inProperty('defer', find.text('Defer until'))),
      ).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.delete);
      await tester.pumpAndSettle();
      expect((await stored('sweep')).deferUntil, isNull);
      await finish(tester);
    }, variant: mac);

    testWidgets('a hidden × takes no clicks', (tester) async {
      await boot(tester);
      await open(tester, 'Sweep porch');
      // A tap at the row's end, where × appears on hover, opens the picker.
      await tester.tapAt(
        tester.getTopRight(property('due')) + const Offset(-14, 16),
      );
      await tester.pumpAndSettle();
      expect(find.text('OK'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect((await stored('sweep')).dueAt, DateTime(2026, 5, 21));
    }, variant: mac);

    testWidgets('Repeat unfolds the editor\'s repeat controls in place', (
      tester,
    ) async {
      await boot(tester);
      await open(tester, 'Sweep porch');
      expect(inProperty('repeat', find.text("Doesn't repeat")), findsOne);
      expect(find.byKey(const Key('inspector-repeat-editor')), findsNothing);

      await tapAndSettle(tester, property('repeat'));
      expect(find.byKey(const Key('inspector-repeat-editor')), findsOneWidget);
      await tapAndSettle(tester, find.widgetWithText(ChoiceChip, 'Weekly'));
      expect((await stored('sweep')).recurrence, Recurrence.weekly);
      expect(inProperty('repeat', find.text("Doesn't repeat")), findsNothing);

      await tapAndSettle(tester, property('repeat'));
      expect(find.byKey(const Key('inspector-repeat-editor')), findsNothing);
      await finish(tester);
    }, variant: mac);

    testWidgets("a project created in the picker has the item's Area", (
      tester,
    ) async {
      final c = await boot(tester);
      await items.upsert((await stored('call')).copyWith(areaId: 'personal'));
      await tester.pumpAndSettle();
      await open(tester, 'Call Sam');

      await tapAndSettle(tester, property('project'));
      await tapAndSettle(tester, find.text('New project'));
      await tester.enterText(
        find.widgetWithText(TextField, 'Project name'),
        'Paint the hallway',
      );
      await tapAndSettle(tester, find.text('Create'));

      final item = await stored('call');
      final project = await c
          .read(projectRepositoryProvider)
          .getById(item.projectId!);
      expect((project!.areaId, item.areaId), ('personal', 'personal'));
      await finish(tester);
    }, variant: mac);

    testWidgets('project, tags, priority and area open their pickers', (
      tester,
    ) async {
      await boot(tester, prefs: {'action_priority_mode': 'highestFirst'});
      await open(tester, 'Call Sam');

      await tapAndSettle(tester, property('project'));
      await tapAndSettle(
        tester,
        find.descendant(
          of: find.byType(Dialog),
          matching: find.text('Launch site'),
        ),
      );
      expect((await stored('call')).projectId, 'site');
      expect(inProperty('project', find.text('Launch site')), findsOneWidget);
      // The project has sections, so the item can now go in one.
      expect(property('section'), findsOneWidget);

      await tapAndSettle(tester, property('tags'));
      await tapAndSettle(
        tester,
        find.widgetWithText(CheckboxListTile, 'errand'),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(inProperty('tags', find.text('errand')), findsOneWidget);

      // Priority and area are behind "More details" until set.
      expect(property('priority'), findsNothing);
      await tapAndSettle(
        tester,
        find.byKey(const Key('inspector-more-details')),
      );
      await tapAndSettle(tester, menuItem('Priority'));
      // The new row takes the keyboard and its menu opens on it.
      expect(focused(), isNot('inspector-more-details'));
      await tapAndSettle(tester, menuItem('High'));
      expect((await stored('call')).priority, ActionPriority.high);
      expect(inProperty('priority', find.text('High')), findsOneWidget);
      expect(focused(), 'inspector-row-priority');

      await tapAndSettle(
        tester,
        find.byKey(const Key('inspector-more-details')),
      );
      await tapAndSettle(tester, menuItem('Area of focus'));
      await tapAndSettle(
        tester,
        find.descendant(of: find.byType(Dialog), matching: find.text('Home')),
      );
      expect((await stored('call')).areaId, 'personal');
      expect(inProperty('area', find.text('Home')), findsOneWidget);
      // Nothing is left to add.
      expect(find.byKey(const Key('inspector-more-details')), findsNothing);
      await finish(tester);
    }, variant: mac);

    testWidgets('title, notes and Waiting on edit in place', (tester) async {
      await boot(tester, start: '/waiting');
      await open(tester, 'Logo from Ana');
      expect(property('waiting'), findsOneWidget);
      expect(property('context'), findsNothing);

      await tester.enterText(
        find.byKey(const Key('inspector-title')),
        'Logo files from Ana',
      );
      await tester.enterText(
        find.byKey(const Key('inspector-notes')),
        'SVG and PNG',
      );
      await tester.enterText(
        find.byKey(const Key('inspector-waiting-on')),
        'Ana Lima',
      );
      await tester.pump();
      expect(saveState(tester), 'Saving…');
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      final item = await stored('wait');
      expect(item.title, 'Logo files from Ana');
      expect(item.notes, 'SVG and PNG');
      expect(item.waitingOn, 'Ana Lima');
      expect(saveState(tester), 'Saved');
      await finish(tester);
    }, variant: mac);

    testWidgets('a Calendar item: Scheduled, All day and Just show up', (
      tester,
    ) async {
      final c = await boot(tester);
      c.read(routerProvider).go('/item/dentist?workspace=calendar');
      await tester.pumpAndSettle();

      expect(inProperty('due', find.text('Scheduled')), findsOneWidget);
      expect(inProperty('due', find.textContaining('3:30')), findsOneWidget);
      // A Calendar item's start is a detail it rarely needs.
      expect(property('defer'), findsNothing);

      await tapAndSettle(tester, property('appointment'));
      expect((await stored('dentist')).isAppointment, isTrue);

      await tapAndSettle(tester, property('all-day'));
      var item = await stored('dentist');
      expect(item.isAllDay, isTrue);
      expect(item.dueAt, DateTime(2026, 5, 15));
      expect(inProperty('due', find.text('Fri, May 15')), findsOneWidget);

      // Off asks for a time on the same day.
      await tapAndSettle(tester, property('all-day'));
      await tapAndSettle(tester, find.text('OK'));
      item = await stored('dentist');
      expect(item.isAllDay, isFalse);
      expect(item.dueAt, DateTime(2026, 5, 15, 10));
      await finish(tester);
    }, variant: mac);

    testWidgets('a Reference item files into a section', (tester) async {
      final c = await boot(tester);
      c.read(routerProvider).go('/item/manual?workspace=reference');
      await tester.pumpAndSettle();

      expect(inProperty('reference-section', find.text('Unfiled')), findsOne);
      expect(property('context'), findsNothing);
      await tapAndSettle(tester, property('reference-section'));
      await tapAndSettle(
        tester,
        find.descendant(
          of: find.byType(Dialog),
          matching: find.text('Manuals'),
        ),
      );
      expect(inProperty('reference-section', find.text('Manuals')), findsOne);
      final filings = await c.read(referenceFilingsProvider.future);
      expect(filings['manual'], isNotNull);
      await finish(tester);
    }, variant: mac);
  });

  group('foot', () {
    testWidgets('Move… files the item on another list or in a project', (
      tester,
    ) async {
      await boot(tester);
      await open(tester, 'Sweep porch');
      await tapAndSettle(tester, find.byKey(const Key('inspector-move')));
      await tapAndSettle(tester, menuItem('Waiting for'));
      expect((await stored('sweep')).status, ItemStatus.waiting);

      await tapAndSettle(tester, find.byKey(const Key('inspector-move')));
      await tapAndSettle(tester, menuItem('Move to project'));
      await tapAndSettle(
        tester,
        find.descendant(
          of: find.byType(Dialog),
          matching: find.text('Launch site'),
        ),
      );
      expect((await stored('sweep')).projectId, 'site');
      await finish(tester);
    }, variant: mac);

    testWidgets('the other actions: Delete asks first, then moves on', (
      tester,
    ) async {
      final c = await boot(tester);
      await open(tester, 'Sweep porch');
      await tapAndSettle(
        tester,
        find.byKey(const Key('inspector-more-actions')),
      );
      await tapAndSettle(tester, menuItem('Delete'));
      await tapAndSettle(
        tester,
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Delete'),
        ),
      );
      // As in the full form, the editor's Delete removes the item for good.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(await items.getById('sweep'), isNull);
      // The inspector moves on to the next row, as after completing.
      expect(location(c), '/item/copy?workspace=do');
      expect(listRow('Sweep porch'), findsNothing);
      await finish(tester);
    }, variant: mac);

    testWidgets('Mark complete completes and moves on', (tester) async {
      final c = await boot(tester);
      await open(tester, 'Call Sam');
      await tapAndSettle(tester, find.byKey(const Key('app-bar-complete')));
      expect((await stored('call')).completedAt, isNotNull);
      expect(location(c), '/item/call2?workspace=do');
      await finish(tester);
    }, variant: mac);

    testWidgets('the save state follows the autosave, failures included', (
      tester,
    ) async {
      await boot(tester);
      await open(tester, 'Call Sam');
      expect(saveState(tester), 'Saved');

      await tester.enterText(
        find.byKey(const Key('inspector-title')),
        'Call Sam today',
      );
      await tester.pump();
      expect(saveState(tester), 'Saving…');
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(saveState(tester), 'Saved');

      items.fail = true;
      await tester.enterText(
        find.byKey(const Key('inspector-title')),
        'Call Sam tonight',
      );
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump();
      expect(saveState(tester), 'Not saved');
      expect(
        find.text("Couldn't save your changes. Please try again."),
        findsOneWidget,
      );
      expect((await stored('call')).title, 'Call Sam today');

      items.fail = false;
      await tester.tap(find.text('Retry'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();
      expect((await stored('call')).title, 'Call Sam tonight');
      expect(saveState(tester), 'Saved');
      await finish(tester);
    }, variant: mac);
  });

  group('keyboard', () {
    testWidgets('E goes to the title, Tab walks the properties in order, '
        'Enter opens one, Esc leaves for the list and then closes', (
      tester,
    ) async {
      final c = await boot(tester);
      await open(tester, 'Call Sam');
      await tester.sendKeyEvent(LogicalKeyboardKey.keyE);
      await tester.pumpAndSettle();
      expect(focused(), 'inspector-title');

      final order = <String?>[];
      for (var i = 0; i < 16; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        order.add(focused());
      }
      expect(order, [
        'inspector-notes',
        'add-checklist',
        'inspector-row-status',
        'inspector-row-project',
        'inspector-row-context',
        'inspector-row-due',
        'inspector-row-time',
        'inspector-row-energy',
        'inspector-row-defer',
        'inspector-row-repeat',
        'inspector-row-tags',
        'inspector-row-attachments',
        'inspector-more-details',
        'app-bar-complete',
        'inspector-move',
        'inspector-more-actions',
      ]);

      // Back to Context; Enter opens its menu, Esc closes it on the row.
      for (var i = 0; i < 11; i++) {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.pump();
      }
      expect(focused(), 'inspector-row-context');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(menuItem('@Home'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(menuItem('@Home'), findsNothing);
      expect(focused(), 'inspector-row-context');
      expect((await stored('call')).contextId, 'calls');

      // Space opens it too, and the arrows pick.
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(menuItem('@Home'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      // The first Esc leaves the inspector for the list, the second closes.
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(focused(), isNull);
      expect(inspector(), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(inspector(), findsNothing);
      expect(location(c), '/do');
    }, variant: mac);
  });

  group('drafts', () {
    testWidgets('typed text and a value picked after it both save, and '
        'leaving keeps them', (tester) async {
      final c = await boot(tester);
      await open(tester, 'Call Sam');
      await tester.enterText(
        find.byKey(const Key('inspector-title')),
        'Call Sam about the boat',
      );
      // No time for the save delay: the menu's save carries the text.
      await tapAndSettle(tester, property('energy'));
      await tapAndSettle(tester, menuItem('Low'));
      var item = await stored('call');
      expect(item.title, 'Call Sam about the boat');
      expect(item.energy, Energy.low);

      await tester.enterText(
        find.byKey(const Key('inspector-notes')),
        'Ask about the mooring',
      );
      await tester.tap(
        find.descendant(
          of: find.byType(DesktopSidebar),
          matching: find.text('Waiting for'),
        ),
      );
      await tester.pumpAndSettle();
      expect(location(c), '/waiting');
      item = await stored('call');
      expect(item.notes, 'Ask about the mooring');
      expect(item.energy, Energy.low);
      await finish(tester);
    }, variant: mac);

    testWidgets('switching rows and quitting save a value and typed text', (
      tester,
    ) async {
      final c = await boot(tester);
      await open(tester, 'Call Sam');
      await tapAndSettle(tester, property('time'));
      await tapAndSettle(tester, menuItem('5 min'));
      await tester.enterText(
        find.byKey(const Key('inspector-title')),
        'Call Sam first',
      );
      await tester.tap(listRow('Sweep porch'));
      await tester.pumpAndSettle();
      expect(location(c), '/item/sweep?workspace=do');
      var item = await stored('call');
      expect(item.title, 'Call Sam first');
      expect(item.timeEstimateMinutes, 5);

      await tester.enterText(
        find.byKey(const Key('inspector-notes')),
        'Front and back',
      );
      expect(await tester.binding.handleRequestAppExit(), AppExitResponse.exit);
      item = await stored('sweep');
      expect(item.notes, 'Front and back');
      await finish(tester);
    }, variant: mac);
  });

  group('layout', () {
    for (final locale in ['de', 'ru']) {
      testWidgets('long values and enlarged text fit ($locale)', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final c = await boot(
          tester,
          start: '/waiting',
          prefs: {'app_locale': locale},
        );
        await open(tester, 'Logo from Ana');
        expect(inspector(), findsOneWidget);
        c.read(routerProvider).go('/item/long?workspace=waiting');
        await tester.pumpAndSettle();
        expect(inspector(), findsOneWidget);
        // Every row keeps to one line or wraps its label; none overflows.
        await tapAndSettle(tester, property('repeat'));
        expect(find.byKey(const Key('inspector-repeat-editor')), findsOne);
        await finish(tester);
      }, variant: mac);
    }

    testWidgets('the inspector keeps its width and the list at least 400 '
        'from 1000 px; narrower, the item opens alone in the full form', (
      tester,
    ) async {
      await boot(tester, size: const Size(1000, 800));
      await open(tester, 'Call Sam');
      expect(inspector(), findsOneWidget);
      expect(tester.getSize(find.byType(ItemEditScreen)).width, 320);
      expect(
        tester.getSize(find.byType(EngageScreen)).width,
        greaterThanOrEqualTo(inspectorListMinWidth),
      );

      resize(tester, const Size(1280, 800));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(ItemEditScreen)).width,
        inInclusiveRange(350, 362),
      );

      resize(tester, const Size(1920, 1000));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(ItemEditScreen)).width, 416);

      resize(tester, const Size(940, 800));
      await tester.pumpAndSettle();
      expect(find.byType(ItemEditScreen), findsOneWidget);
      expect(inspector(), findsNothing);
      expect(find.byKey(const Key('status-field')), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);
      expect(listRow('Sweep porch').hitTestable(), findsNothing);
      await finish(tester);
    }, variant: mac);

    testWidgets('the bar\'s count shows whole or not at all', (tester) async {
      await boot(tester, size: const Size(1000, 800));
      await open(tester, 'Call Sam');
      RenderFitOrHide count() => tester.renderObject(
        find.ancestor(
          of: find.text('4 actions'),
          matching: find.byType(FitOrHide),
        ),
      );
      // At every width beside the inspector the count is either shown in
      // full or left out entirely, never cut mid-word.
      for (final width in [1000.0, 1100.0, 1200.0, 1440.0]) {
        resize(tester, Size(width, 800));
        await tester.pumpAndSettle();
        final box = count();
        final child = box.child!;
        final needed = child.getMaxIntrinsicWidth(double.infinity);
        if (box.fits) {
          // Shown, and given all the width its text needs.
          expect(
            child.size.width,
            greaterThanOrEqualTo(needed - 0.5),
            reason: '$width',
          );
          expect(find.text('4 actions').hitTestable(), findsOneWidget);
        } else {
          // Hidden: not painted and not hit, rather than cut short.
          expect(box.size.width, lessThan(needed), reason: '$width');
          expect(find.text('4 actions').hitTestable(), findsNothing);
        }
      }
      // With room to spare it shows.
      expect(count().fits, isTrue);
    }, variant: mac);
  });

  group('other devices', () {
    testWidgets(
      'phones keep the full form',
      (tester) async {
        final c = await boot(tester, size: const Size(390, 844));
        c.read(routerProvider).go('/item/call');
        await tester.pumpAndSettle();
        expect(find.byType(ItemEditScreen), findsOneWidget);
        expect(inspector(), findsNothing);
        expect(find.byKey(const Key('status-field')), findsOneWidget);
      },
      variant: const TargetPlatformVariant({TargetPlatform.iOS}),
    );

    testWidgets(
      'tablets keep the full form beside the list',
      (tester) async {
        final c = await boot(tester);
        c.read(routerProvider).go('/item/call?workspace=do');
        await tester.pumpAndSettle();
        expect(find.byType(ItemEditScreen), findsOneWidget);
        expect(inspector(), findsNothing);
        expect(find.byKey(const Key('status-field')), findsOneWidget);
      },
      variant: const TargetPlatformVariant({TargetPlatform.android}),
    );

    testWidgets('a desktop item link on its own keeps the full form', (
      tester,
    ) async {
      final c = await boot(tester);
      c.read(routerProvider).go('/item/call');
      await tester.pumpAndSettle();
      expect(find.byType(ItemEditScreen), findsOneWidget);
      expect(inspector(), findsNothing);
      expect(find.byKey(const Key('status-field')), findsOneWidget);
    }, variant: mac);
  });
}

Future<void> _seed(ProviderContainer c) async {
  final contexts = c.read(contextRepositoryProvider);
  var order = 0;
  for (final (id, name) in [('calls', '@Calls'), ('home', '@Home')]) {
    await contexts.upsert(
      GtdContext(id: id, name: name, icon: 'x', color: 0, sortOrder: order++),
    );
  }
  await c
      .read(areaRepositoryProvider)
      .upsert(const Area(id: 'personal', name: 'Home'));
  final projects = c.read(projectRepositoryProvider);
  await projects.upsert(
    Project(
      id: 'site',
      title: 'Launch site',
      status: ProjectStatus.active,
      createdAt: _now,
      updatedAt: _now,
    ),
  );
  await projects.upsert(
    Project(
      id: 'long',
      title:
          'Überarbeitung der gesamten Dokumentation für die Steuererklärung '
          'des vergangenen Geschäftsjahres',
      status: ProjectStatus.active,
      createdAt: _now,
      updatedAt: _now,
    ),
  );
  final sections = c.read(projectSectionRepositoryProvider);
  await sections.create('site', 'Content', id: 'content');
  await sections.create('site', 'Tech', id: 'tech');
  await c.read(referenceSectionRepositoryProvider).create('Manuals');
  await c.read(manageTagsProvider).obtain('errand');
  final items = c.read(itemRepositoryProvider);
  for (final item in [
    anItem(
      id: 'call',
      title: 'Call Sam',
      status: ItemStatus.nextAction,
      contextId: 'calls',
    ),
    anItem(
      id: 'sweep',
      title: 'Sweep porch',
      status: ItemStatus.nextAction,
      contextId: 'home',
      dueAt: DateTime(2026, 5, 21),
    ),
    anItem(
      id: 'copy',
      title: 'Write copy',
      status: ItemStatus.nextAction,
      projectId: 'site',
    ).copyWith(sectionId: 'content'),
    anItem(
      id: 'call2',
      title: 'Call the bank',
      status: ItemStatus.nextAction,
      contextId: 'calls',
    ),
    anItem(
      id: 'wait',
      title: 'Logo from Ana',
      status: ItemStatus.waiting,
      waitingOn: 'Ana',
    ),
    anItem(
      id: 'long',
      title:
          'Unterschriebene Vollmacht für die Grundbuchänderung und die '
          'beglaubigte Kopie des Kaufvertrags zurückbekommen',
      status: ItemStatus.waiting,
      projectId: 'long',
      waitingOn:
          'Notariat Dr. Maximilian Schwarzenberger-Hohenlohe (Sekretariat)',
      dueAt: DateTime(2026, 5, 29, 16, 45),
      deferUntil: DateTime(2026, 5, 20),
      recurrence: Recurrence.monthly,
      notes: 'Rückruf unter der Durchwahl, nicht über die Zentrale.',
    ),
    anItem(
      id: 'dentist',
      title: 'Dentist',
      status: ItemStatus.calendar,
      dueAt: DateTime(2026, 5, 15, 15, 30),
    ),
    anItem(id: 'manual', title: 'Oven manual', status: ItemStatus.reference),
  ]) {
    await items.upsert(item);
  }
}
