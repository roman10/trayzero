import 'dart:ui' show Tristate;

import 'package:cleartray/application/providers.dart' show itemRepositoryProvider;
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/data/db/database.dart' show ReferenceSectionRow;
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/project_section_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/features/item_edit/recurrence_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void expectPickerSelection(WidgetTester tester, String label, bool selected) {
  final node = tester.getSemantics(find.text(label).last);
  expect(
    node.getSemanticsData().flagsCollection.isSelected,
    selected ? Tristate.isTrue : Tristate.isFalse,
    reason: label,
  );
}

class _FailingItems extends ItemRepository {
  _FailingItems(TestEnv env) : super(env.db, env.clock);
  bool fail = true;
  @override
  Future<void> upsert(Item item) async {
    if (fail) throw StateError('write failed');
    await super.upsert(item);
  }
}

void main() {
  late TestEnv env;
  late ItemRepository items;

  setUp(() async {
    env = await TestEnv.create(now: DateTime(2026, 5, 14, 9));
    items = ItemRepository(env.db, env.clock);
  });
  tearDown(() => env.dispose());

  for (final permission in [
    NotificationPermission.denied,
    NotificationPermission.permanentlyDenied,
  ]) {
    testWidgets('reminder warning expires after editing ($permission)',
        (tester) async {
      env.scheduler.status = permission;
      await items.upsert(anItem(
        id: 'reminder',
        title: 'Book a table',
        dueAt: DateTime(2026, 5, 15, 19),
      ));
      await pumpApp(tester, const ItemEditScreen(itemId: 'reminder'), env: env);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.enterText(
        find.widgetWithText(TextField, 'Notes'),
        'Ask for a quiet table',
      );
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();

      expect(find.textContaining("this won't alert you."), findsOneWidget);
      expect((await items.getById('reminder'))!.notes, 'Ask for a quiet table');
      await tester.pump(const Duration(seconds: 7));
      await tester.pumpAndSettle();
      expect(find.textContaining("this won't alert you."), findsNothing);
    });
  }

  testWidgets('screen reader retains the reminder recovery action',
      (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    env.scheduler.status = NotificationPermission.denied;
    await items.upsert(anItem(
      id: 'reminder',
      title: 'Book a table',
      dueAt: DateTime(2026, 5, 15, 19),
    ));
    await pumpApp(tester, const ItemEditScreen(itemId: 'reminder'), env: env);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(
      find.widgetWithText(TextField, 'Notes'),
      'Ask for a quiet table',
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(find.textContaining("this won't alert you."), findsOneWidget);
    await tester.tap(find.text('Enable'));
    await tester.pumpAndSettle();
    expect(find.text('Turn on reminders?'), findsOneWidget);
  });

  testWidgets('shows the shared error view when the item cannot be loaded',
      (tester) async {
    await pumpApp(tester, const ItemEditScreen(itemId: 'missing'), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text("Couldn't load this"), findsOneWidget);
    expect(find.textContaining('missing'), findsNothing);
  });

  testWidgets('seeds the form fields from the loaded item', (tester) async {
    await items.upsert(anItem(
      id: 'a',
      title: 'Call the plumber',
      notes: 'Leaking tap in kitchen',
      status: ItemStatus.nextAction,
    ));

    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Call the plumber'), findsOneWidget);
    expect(find.text('Leaking tap in kitchen'), findsOneWidget);
    // nextAction shows the Context/Energy sections.
    expect(find.text('CONTEXT'), findsOneWidget);
    expect(find.text('ENERGY'), findsOneWidget);
  });

  testWidgets('an assigned on-hold project can be cleared with no active projects',
      (tester) async {
    final projects = ProjectRepository(env.db);
    Project held(String id, String title) => Project(
      id: id,
      title: title,
      status: ProjectStatus.onHold,
      createdAt: env.clock.now(),
      updatedAt: env.clock.now(),
    );
    await projects.upsert(held('held', 'Chemistry'));
    await projects.upsert(held('other', 'History'));
    await items.upsert(anItem(id: 'a', projectId: 'held'));
    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
    await tester.pumpAndSettle();

    final selected = find.widgetWithText(ChoiceChip, 'Chemistry · On hold');
    await tester.scrollUntilVisible(
      selected,
      180,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.widget<ChoiceChip>(selected).selected, isTrue);
    expect(find.textContaining('History'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'None').last);
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.projectId, isNull);
    expect(find.text('No active projects yet.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('long project lists use a picker next to the task Area', (
    tester,
  ) async {
    await AreaRepository(
      env.db,
    ).upsert(const Area(id: 'school', name: 'School'));
    final projects = ProjectRepository(env.db);
    for (var i = 0; i < 16; i++) {
      await projects.upsert(
        Project(
          id: 'p$i',
          title: 'Semester project number $i',
          areaId: 'school',
          status: ProjectStatus.active,
          createdAt: env.clock.now(),
          updatedAt: env.clock.now(),
        ),
      );
    }
    await items.upsert(anItem(id: 'a'));
    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
    await tester.pumpAndSettle();
    final row = find.widgetWithText(ListTile, 'Project');
    await tester.scrollUntilVisible(
      row,
      180,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Semester project number 0'), findsNothing);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expectPickerSelection(tester, 'No project', true);
    expectPickerSelection(tester, 'Semester project number 0', false);
    await tester.tap(find.text('Semester project number 0'));
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.projectId, 'p0');
    expect(
      find.widgetWithText(ListTile, 'School (from project)'),
      findsOneWidget,
    );
    await tester.tap(row);
    await tester.pumpAndSettle();
    expectPickerSelection(tester, 'No project', false);
    expectPickerSelection(tester, 'Semester project number 0', true);
    await tester.tap(find.text('No project'));
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.projectId, isNull);
    expect(find.text('School (from project)'), findsNothing);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('assigns and clears an Area at large text on a compact phone', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 650));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await AreaRepository(env.db).upsert(
      const Area(id: 'home', name: 'Household'),
    );
    await items.upsert(anItem(id: 'a', title: 'Wash dishes'));
    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
    await tester.pumpAndSettle();

    final field = find.text('Area of focus');
    await tester.scrollUntilVisible(
      field,
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(field);
    await tester.pumpAndSettle();
    expectPickerSelection(tester, 'None', true);
    expectPickerSelection(tester, 'Household', false);
    await tester.tap(find.text('Household'));
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.areaId, 'home');

    await tester.tap(field);
    await tester.pumpAndSettle();
    expectPickerSelection(tester, 'None', false);
    expectPickerSelection(tester, 'Household', true);
    await tester.tap(find.text('None').last);
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.areaId, isNull);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('creates an Area from the picker and assigns it', (tester) async {
    final areaRepo = AreaRepository(env.db);
    await areaRepo.upsert(const Area(id: 'home', name: 'Household'));
    await items.upsert(anItem(id: 'a', title: 'Wash dishes'));
    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
    await tester.pumpAndSettle();

    final field = find.text('Area of focus');
    await tester.scrollUntilVisible(
      field,
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(field);
    await tester.pumpAndSettle();
    await tester.tap(find.text('New area'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '  School ');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    final created = (await env.db.select(env.db.areas).get()).firstWhere(
      (a) => a.name == 'School',
    );
    expect((await items.getById('a'))!.areaId, created.id);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('a typed name that matches an Area selects it', (tester) async {
    final areaRepo = AreaRepository(env.db);
    await areaRepo.upsert(const Area(id: 'home', name: 'Household'));
    await items.upsert(anItem(id: 'a', title: 'Wash dishes'));
    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
    await tester.pumpAndSettle();

    final field = find.text('Area of focus');
    await tester.scrollUntilVisible(
      field,
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(field);
    await tester.pumpAndSettle();
    await tester.tap(find.text('New area'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'household');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(await env.db.select(env.db.areas).get(), hasLength(1));
    expect((await items.getById('a'))!.areaId, 'home');
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('an open task can save after its Area is deleted', (tester) async {
    final areas = AreaRepository(env.db);
    await areas.upsert(const Area(id: 'home', name: 'Household'));
    await items.upsert(
      anItem(id: 'a', title: 'Wash dishes').copyWith(areaId: 'home'),
    );
    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
    await tester.pumpAndSettle();
    expect(find.text('Household'), findsOneWidget);

    await areas.delete('home');
    await tester.enterText(
      find.widgetWithText(TextField, 'Wash dishes'),
      'Wash and dry dishes',
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    final saved = (await items.getById('a'))!;
    expect(saved.title, 'Wash and dry dishes');
    expect(saved.areaId, isNull);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('editing the title and unfocusing persists via the repo',
      (tester) async {
    await items.upsert(anItem(
      id: 'a',
      title: 'Old title',
      status: ItemStatus.nextAction,
    ));

    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    await tester.enterText(
        find.widgetWithText(TextField, 'Old title'), 'New shiny title');
    // The title field schedules a 600ms debounced commit on change.
    await tester.pump(const Duration(milliseconds: 700));

    final saved = await items.getById('a');
    expect(saved!.title, 'New shiny title');

    // Drain the post-save "Saved" flash timer before the tree disposes.
    await tester.pump(const Duration(seconds: 3));
  });

  group('an emptied title', () {
    const hint = 'A title is required. Leaving keeps “Call Mom”.';

    Future<Finder> emptyTitle(WidgetTester tester) async {
      await items.upsert(anItem(id: 'a', title: 'Call Mom'));
      await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
      await tester.pump(const Duration(milliseconds: 100));
      final field = find.byType(TextField).first;
      // Backspacing one character at a time, with a pause long enough for
      // autosave between keystrokes.
      for (final shorter in ['Call', 'C']) {
        await tester.enterText(field, shorter);
        await tester.pump(const Duration(milliseconds: 700));
      }
      expect((await items.getById('a'))!.title, 'C');
      await tester.enterText(field, '');
      await tester.pump();
      return field;
    }

    testWidgets('shows inline guidance and autosaves the previous title', (
      tester,
    ) async {
      await emptyTitle(tester);
      expect(find.text(hint), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 700));
      expect((await items.getById('a'))!.title, 'Call Mom');
      // The field stays empty while it has focus, so typing continues.
      expect(
        tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        isEmpty,
      );
      await tester.enterText(find.byType(TextField).first, 'Call Mom today');
      await tester.pump();
      expect(find.text(hint), findsNothing);
      await tester.pump(const Duration(milliseconds: 700));
      expect((await items.getById('a'))!.title, 'Call Mom today');
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('leaving the field restores the previous title', (
      tester,
    ) async {
      await emptyTitle(tester);
      await tester.tap(find.widgetWithText(TextField, 'Notes'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text(hint), findsNothing);
      expect(
        tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        'Call Mom',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 100));
      expect((await items.getById('a'))!.title, 'Call Mom');
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('leaving the screen saves the previous title', (tester) async {
      await items.upsert(anItem(id: 'a', title: 'Call Mom'));
      await pumpApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ItemEditScreen(itemId: 'a'),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
        env: env,
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      final field = find.byType(TextField).first;
      await tester.enterText(field, 'C');
      await tester.enterText(field, '');
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Open'), findsOneWidget);
      expect((await items.getById('a'))!.title, 'Call Mom');
      await tester.pump(const Duration(seconds: 3));
    });
  });

  testWidgets('changing status commits immediately', (tester) async {
    await items.upsert(anItem(
      id: 'a',
      title: 'Reconsider later',
      status: ItemStatus.nextAction,
    ));

    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.widgetWithText(ChoiceChip, 'Someday / Maybe'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final saved = await items.getById('a');
    expect(saved!.status, ItemStatus.someday);

    // Drain the post-save "Saved" flash timer before the tree disposes.
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('debounced text change persists notes', (tester) async {
    await items.upsert(anItem(
      id: 'a',
      title: 'Task',
      status: ItemStatus.nextAction,
    ));

    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    await tester.enterText(
        find.widgetWithText(TextField, 'Notes'), 'Some fresh notes');
    // 600ms debounce timer flushes the commit.
    await tester.pump(const Duration(milliseconds: 700));

    final saved = await items.getById('a');
    expect(saved!.notes, 'Some fresh notes');

    // Drain the post-save "Saved" flash timer before the tree disposes.
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets(
    'clearing notes persists an empty value and removes searchable text',
    (tester) async {
      await items.upsert(
        anItem(
          id: 'a',
          title: 'Task',
          status: ItemStatus.nextAction,
          notes: 'obsolete notes',
        ),
      );
      await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.enterText(find.widgetWithText(TextField, 'Notes'), '');
      await tester.pump(const Duration(milliseconds: 700));
      expect((await items.getById('a'))!.notes, isNull);
      expect(await items.search('obsolete'), isEmpty);
      await tester.pump(const Duration(seconds: 3));
    },
  );

  testWidgets('failed autosave keeps the draft and Retry persists it', (tester) async {
    await items.upsert(anItem(id: 'a', title: 'Original', status: ItemStatus.nextAction));
    final failing = _FailingItems(env);
    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env,
      extraOverrides: [itemRepositoryProvider.overrideWithValue(failing)]);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(find.widgetWithText(TextField, 'Title'), 'Keep this edit');
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text("Couldn't save your changes. Please try again."), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Keep this edit'), findsOneWidget);
    expect((await items.getById('a'))!.title, 'Original');
    failing.fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pump(const Duration(milliseconds: 100));
    expect((await items.getById('a'))!.title, 'Keep this edit');
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('recurrence interval stepper persists recurrenceInterval',
      (tester) async {
    await items.upsert(anItem(
      id: 'a',
      title: 'Water the plants',
      status: ItemStatus.nextAction,
      recurrence: Recurrence.weekly,
      recurrenceInterval: 1,
    ));

    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    // The stepper only renders when a recurrence is set; it lives near the
    // bottom of the form so scroll it into view first.
    await tester.scrollUntilVisible(
      find.byIcon(Icons.add_circle_outline),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    // Removing the Due tile for next actions shortens the form, so the
    // stepper can settle flush against the viewport edge — pull it fully
    // into view before tapping.
    await tester.ensureVisible(find.byIcon(Icons.add_circle_outline));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.add_circle_outline));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final saved = await items.getById('a');
    expect(saved!.recurrenceInterval, 2);

    // Drain the post-save "Saved" flash timer before the tree disposes.
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('type, cancel and step a daily repeat interval', (tester) async {
    await items.upsert(anItem(id: 'a', recurrence: Recurrence.daily));
    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    final field = find.descendant(
      of: find.byType(IntervalStepper),
      matching: find.byType(TextField),
    );
    await tester.scrollUntilVisible(
      field,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(field);
    await tester.enterText(field, '180');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.recurrenceInterval, 180);

    await tester.enterText(field, '45');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field).controller!.text, '180');
    expect((await items.getById('a'))!.recurrenceInterval, 180);

    for (final invalid in ['1000', '0', '', '1.5']) {
      await tester.enterText(field, invalid);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(field).controller!.text, invalid);
      expect(find.text('Enter a number from 1 to 999.'), findsOneWidget);
      expect((await items.getById('a'))!.recurrenceInterval, 180);
    }

    await tester.enterText(field, '998');
    await tester.pump();
    await tester.tap(find.byTooltip('Increase repeat interval'));
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.recurrenceInterval, 999);
    expect(find.text('Enter a number from 1 to 999.'), findsNothing);
    final plus = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.add_circle_outline),
    );
    expect(plus.onPressed, isNull);
    await tester.tap(find.byTooltip('Decrease repeat interval'));
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.recurrenceInterval, 998);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('preserves imported intervals above the entry limit', (
    tester,
  ) async {
    await items.upsert(
      anItem(id: 'a', recurrence: Recurrence.daily, recurrenceInterval: 1200),
    );
    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(
      find.widgetWithText(TextField, 'Notes'),
      'Still current',
    );
    await tester.pump(const Duration(milliseconds: 700));
    expect((await items.getById('a'))!.recurrenceInterval, 1200);

    final minus = find.byTooltip('Decrease repeat interval');
    await tester.scrollUntilVisible(
      minus,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(minus);
    await tester.pumpAndSettle();
    expect(find.text('1200'), findsOneWidget);
    expect(find.text('Enter a number from 1 to 999.'), findsNothing);
    expect(
      tester
          .widget<IconButton>(
            find.widgetWithIcon(IconButton, Icons.add_circle_outline),
          )
          .onPressed,
      isNull,
    );
    await tester.tap(minus);
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.recurrenceInterval, 1199);

    final field = find.descendant(
      of: find.byType(IntervalStepper),
      matching: find.byType(TextField),
    );
    await tester.enterText(field, '1201');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Enter a number from 1 to 999.'), findsOneWidget);
    expect((await items.getById('a'))!.recurrenceInterval, 1199);
    await tester.enterText(field, '1');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.recurrenceInterval, 1);
    expect(
      tester
          .widget<IconButton>(
            find.widgetWithIcon(IconButton, Icons.remove_circle_outline),
          )
          .onPressed,
      isNull,
    );
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('recurrence end picker enforces until/count exclusivity',
      (tester) async {
    await items.upsert(anItem(
      id: 'a',
      title: 'Weekly standup',
      status: ItemStatus.nextAction,
      recurrence: Recurrence.weekly,
      recurrenceUntil: DateTime(2026, 12, 31),
    ));

    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    // Switching to a count cap must clear the until-date (at most one
    // end condition is meaningful at a time).
    await tester.scrollUntilVisible(
      find.widgetWithText(ChoiceChip, 'After N times'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(ChoiceChip, 'After N times'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    var saved = await items.getById('a');
    expect(saved!.recurrenceCount, 2, reason: 'count floored at 2');
    expect(saved.recurrenceUntil, isNull, reason: 'until must be cleared');

    final field = find.descendant(
      of: find.byType(RecurrenceEndPicker),
      matching: find.byType(TextField),
    );
    await tester.ensureVisible(field);
    await tester.enterText(field, '180');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.recurrenceCount, 180);
    for (final invalid in ['1', '1000']) {
      await tester.enterText(field, invalid);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text('Enter a number from 2 to 999.'), findsOneWidget);
      expect(tester.widget<TextField>(field).controller!.text, invalid);
      expect((await items.getById('a'))!.recurrenceCount, 180);
    }
    await tester.enterText(field, '998');
    await tester.pump();
    await tester.tap(find.byTooltip('Increase repeat count'));
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.recurrenceCount, 999);

    // Switching modes while the count still has focus clears both caps.
    await tester.enterText(field, '250');
    await tester.pump();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Never'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    saved = await items.getById('a');
    expect(saved!.recurrenceCount, isNull);
    expect(saved.recurrenceUntil, isNull);

    // Drain the post-save "Saved" flash timer before the tree disposes.
    await tester.pump(const Duration(seconds: 3));
  });

  for (final importedCount in [1, 1200]) {
    testWidgets('preserves imported occurrence count $importedCount', (
      tester,
    ) async {
      await items.upsert(
        anItem(
          id: 'a',
          recurrence: Recurrence.weekly,
          recurrenceCount: importedCount,
          recurrenceDoneCount: importedCount == 1 ? 0 : 5,
        ),
      );
      await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
      await tester.pump(const Duration(milliseconds: 100));
      final field = find.descendant(
        of: find.byType(RecurrenceEndPicker),
        matching: find.byType(TextField),
      );
      await tester.scrollUntilVisible(
        field,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(field);
      await tester.tap(field);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text('Enter a number from 2 to 999.'), findsNothing);
      expect((await items.getById('a'))!.recurrenceCount, importedCount);
      await tester.tap(
        find.byTooltip(
          importedCount == 1
              ? 'Increase repeat count'
              : 'Decrease repeat count',
        ),
      );
      await tester.pumpAndSettle();
      final saved = (await items.getById('a'))!;
      expect(saved.recurrenceCount, importedCount == 1 ? 2 : 1199);
      expect(saved.recurrenceDoneCount, importedCount == 1 ? 0 : 5);
      await tester.pump(const Duration(seconds: 3));
    });
  }

  testWidgets('weekly weekday picker persists recurrenceByWeekdays',
      (tester) async {
    await items.upsert(anItem(
      id: 'a',
      title: 'Standup',
      status: ItemStatus.nextAction,
      recurrence: Recurrence.weekly,
    ));

    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    await tester.scrollUntilVisible(
      find.widgetWithText(FilterChip, 'Wed'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(FilterChip, 'Mon'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.widgetWithText(FilterChip, 'Wed'));
    await tester.pump(const Duration(milliseconds: 100));

    final saved = await items.getById('a');
    expect(saved!.recurrenceByWeekdays, const [1, 3]);

    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('monthly "Day of week" sets the nth-weekday qualifier',
      (tester) async {
    await items.upsert(anItem(
      id: 'a',
      title: 'Rent',
      status: ItemStatus.nextAction,
      recurrence: Recurrence.monthly,
    ));

    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    await tester.scrollUntilVisible(
      find.widgetWithText(ChoiceChip, 'Day of week'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(ChoiceChip, 'Day of week'));
    await tester.pump(const Duration(milliseconds: 100));

    final saved = await items.getById('a');
    expect(saved!.recurrenceMonthlyWeek, 1);
    expect(saved.recurrenceMonthlyWeekday, DateTime.monday);
    expect(saved.recurrenceRule?.monthlyMode, MonthlyMode.nthWeekday);

    await tester.pump(const Duration(seconds: 3));
  });

  // The form is a lazily-built list; scroll the Dates section into the
  // viewport so its tiles are actually constructed before asserting.
  Future<void> revealDates(WidgetTester tester) => tester.scrollUntilVisible(
        find.text('Defer until'),
        300,
        scrollable: find.byType(Scrollable).first,
      );

  testWidgets('no Due tile for a next action; Defer until is still offered',
      (tester) async {
    await items.upsert(anItem(
      id: 'a',
      title: 'Email Alice',
      status: ItemStatus.nextAction,
    ));

    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
    await tester.pump(const Duration(milliseconds: 100));
    await revealDates(tester);

    expect(find.text('Defer until'), findsOneWidget);
    expect(find.text('Due'), findsNothing);
  });

  testWidgets('a calendar item still shows the Due tile', (tester) async {
    await items.upsert(anItem(
      id: 'a',
      title: 'Dentist',
      status: ItemStatus.calendar,
      dueAt: DateTime(2026, 5, 20, 9),
    ));

    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
    await tester.pump(const Duration(milliseconds: 100));
    await revealDates(tester);

    expect(find.text('Due'), findsOneWidget);
  });

  /// Taps the Next action status chip, which asks about the deadline first.
  Future<void> chooseNextAction(WidgetTester tester) async {
    // The status chips sit at the top of the form, in view from the start.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Next action'));
    await tester.pumpAndSettle();
    expect(find.text('This item has a deadline'), findsOneWidget);
  }

  testWidgets('switching status to Next Action can clear the Due date',
      (tester) async {
    await items.upsert(anItem(
      id: 'a',
      title: 'Dentist',
      status: ItemStatus.calendar,
      dueAt: DateTime(2026, 5, 20, 9),
    ));

    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    await chooseNextAction(tester);
    await tester.tap(find.text('Remove deadline'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final saved = await items.getById('a');
    expect(saved!.status, ItemStatus.nextAction);
    expect(saved.dueAt, isNull);

    // And the control is gone once it is a next action.
    await revealDates(tester);
    expect(find.text('Defer until'), findsOneWidget);
    expect(find.text('Due'), findsNothing);

    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('Next Action on a dated Inbox item can keep it in Calendar',
      (tester) async {
    final due = DateTime(2026, 5, 20, 9);
    await items.upsert(anItem(id: 'a', title: 'Send tax documents', dueAt: due));

    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    await chooseNextAction(tester);
    await tester.tap(find.text('Keep deadline in Calendar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final saved = (await items.getById('a'))!;
    expect(saved.status, ItemStatus.calendar);
    expect(saved.dueAt, due);

    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('dismissing the deadline question changes nothing',
      (tester) async {
    final due = DateTime(2026, 5, 20, 9);
    await items.upsert(anItem(id: 'a', title: 'Send tax documents', dueAt: due));

    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    await chooseNextAction(tester);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    final saved = (await items.getById('a'))!;
    expect(saved.status, ItemStatus.inbox);
    expect(saved.dueAt, due);
  });

  testWidgets('Next Action on an undated item files without asking',
      (tester) async {
    await items.upsert(anItem(id: 'a', title: 'Call Bob'));

    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.widgetWithText(ChoiceChip, 'Next action'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('This item has a deadline'), findsNothing);
    expect((await items.getById('a'))!.status, ItemStatus.nextAction);

    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('a reference item can be filed, moved and unfiled', (
    tester,
  ) async {
    await env.db
        .into(env.db.referenceSections)
        .insert(const ReferenceSectionRow(id: 'songs', name: 'Songs'));
    await items.upsert(anItem(id: 'r', status: ItemStatus.reference));
    Future<Map<String, String>> filings() async => {
      for (final f in await env.db.select(env.db.referenceFilings).get())
        f.itemId: f.sectionId,
    };

    await pumpApp(tester, const ItemEditScreen(itemId: 'r'), env: env);
    await tester.pumpAndSettle();
    expect(find.text('Section'), findsOneWidget);
    expect(find.text('Unfiled'), findsOneWidget);
    await tester.tap(find.text('Section'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Songs'));
    await tester.pumpAndSettle();
    expect(await filings(), {'r': 'songs'});
    expect(find.text('Songs'), findsOneWidget);

    await tester.tap(find.text('Section'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unfiled'));
    await tester.pumpAndSettle();
    expect(await filings(), isEmpty);
    expect(find.text('Unfiled'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('only a reference item shows the section field', (tester) async {
    await items.upsert(anItem(id: 'n', status: ItemStatus.nextAction));
    await pumpApp(tester, const ItemEditScreen(itemId: 'n'), env: env);
    await tester.pumpAndSettle();
    expect(find.text('Section'), findsNothing);
    await tester.pump(const Duration(seconds: 3));
  });

  group('project sections (ADR 0015)', () {
    late ProjectSectionRepository sections;

    setUp(() async {
      final projects = ProjectRepository(env.db);
      for (final (id, title) in [
        ('room', 'Renovate study'),
        ('car', 'Sell car'),
      ]) {
        await projects.upsert(
          Project(
            id: id,
            title: title,
            status: ProjectStatus.active,
            createdAt: env.clock.now(),
            updatedAt: env.clock.now(),
          ),
        );
      }
      sections = ProjectSectionRepository(env.db);
      await sections.create('room', 'Paint', id: 'paint');
      await sections.create('room', 'Shelves', id: 'shelves');
    });

    Future<void> openEditor(WidgetTester tester, Item item) async {
      await items.upsert(item);
      await pumpApp(tester, ItemEditScreen(itemId: item.id), env: env);
      await tester.pumpAndSettle();
    }

    // Built rows of the long editor, on screen or not.
    Finder row(String text) =>
        find.widgetWithText(ListTile, text, skipOffstage: false);

    Future<void> tapVisible(WidgetTester tester, Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Item step(String id, String projectId, {String? sectionId}) => anItem(
      id: id,
      title: id,
      status: ItemStatus.nextAction,
      projectId: projectId,
    ).copyWith(sectionId: sectionId);

    testWidgets('a project without sections shows no Section row', (
      tester,
    ) async {
      await openEditor(tester, step('a', 'car'));
      await tester.ensureVisible(find.text('Add tag', skipOffstage: false));
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(ChoiceChip, 'Sell car', skipOffstage: false),
        findsOneWidget,
      );
      expect(find.text('Section', skipOffstage: false), findsNothing);
      expect(find.text('No section', skipOffstage: false), findsNothing);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('picks a section, which the step joins last, and clears it', (
      tester,
    ) async {
      await items.upsert(
        step('shelf', 'room', sectionId: 'shelves').copyWith(
          projectSortOrder: 5,
        ),
      );
      await openEditor(tester, step('a', 'room'));
      expect(row('No section'), findsOneWidget);

      await tapVisible(tester, row('Section'));
      expectPickerSelection(tester, 'No section', true);
      expectPickerSelection(tester, 'Shelves', false);
      await tester.tap(find.text('Shelves'));
      await tester.pumpAndSettle();
      final moved = (await items.getById('a'))!;
      expect(moved.sectionId, 'shelves');
      expect(moved.projectSortOrder, greaterThan(5));
      expect(row('Shelves'), findsOneWidget);

      await tapVisible(tester, row('Section'));
      expectPickerSelection(tester, 'Shelves', true);
      await tester.tap(find.text('No section').last);
      await tester.pumpAndSettle();
      expect((await items.getById('a'))!.sectionId, isNull);
      expect(row('No section'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('changing the project resets the section', (tester) async {
      await sections.create('car', 'Listing', id: 'listing');
      await openEditor(tester, step('a', 'room', sectionId: 'paint'));
      expect(row('Paint'), findsOneWidget);

      await tapVisible(
        tester,
        find.widgetWithText(ChoiceChip, 'Sell car', skipOffstage: false),
      );
      final moved = (await items.getById('a'))!;
      expect(moved.projectId, 'car');
      expect(moved.sectionId, isNull);
      expect(row('No section'), findsOneWidget);
      await tapVisible(tester, row('Section'));
      expect(find.text('Listing'), findsOneWidget);
      expect(find.text('Paint'), findsNothing);
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      await tapVisible(
        tester,
        find.widgetWithText(ChoiceChip, 'None', skipOffstage: false).last,
      );
      expect((await items.getById('a'))!.projectId, isNull);
      expect(find.text('Section', skipOffstage: false), findsNothing);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('a Reference item in a sectioned project shows one Section', (
      tester,
    ) async {
      await openEditor(
        tester,
        anItem(id: 'r', status: ItemStatus.reference, projectId: 'room'),
      );
      await tester.ensureVisible(find.text('Add tag', skipOffstage: false));
      await tester.pumpAndSettle();
      expect(find.text('Section', skipOffstage: false), findsOneWidget);
      expect(find.text('Unfiled', skipOffstage: false), findsOneWidget);
      expect(find.text('No section', skipOffstage: false), findsNothing);
      await tester.pump(const Duration(seconds: 3));
    });
  });
}
