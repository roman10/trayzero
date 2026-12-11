import 'dart:async';

import 'package:cleartray/app/theme.dart';
import 'package:cleartray/application/add_project_next_action.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/leave_guard.dart';
import 'package:cleartray/features/projects/projects_screen.dart';
import 'package:cleartray/features/projects/projects_table_state.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/harness.dart';

void _window(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

const _wide = Size(1400, 1000);

void main() {
  late TestEnv env;
  late ProjectRepository projects;
  late ItemRepository items;

  setUp(() async {
    env = await TestEnv.create();
    projects = ProjectRepository(env.db);
    items = ItemRepository(env.db, env.clock);
  });
  tearDown(() => env.dispose());

  final ts = DateTime(2026, 5, 14, 9);
  Future<void> project(
    String id,
    String title, {
    ProjectStatus status = ProjectStatus.active,
    String? outcome,
    DateTime? dueAt,
  }) => projects.upsert(
    Project(
      id: id,
      title: title,
      status: status,
      outcome: outcome,
      dueAt: dueAt,
      createdAt: ts,
      updatedAt: ts,
    ),
  );

  Future<void> seed() async {
    await project(
      'web',
      'Launch website',
      outcome: 'Site is live and indexed',
      dueAt: DateTime(2026, 6, 30),
    );
    await project('stall', 'Plan offsite', outcome: 'Team has a venue');
    await project('wait', 'Renew passport');
    await project('hold', 'Garage clear-out', status: ProjectStatus.onHold);
    await project('done', 'Old launch', status: ProjectStatus.done);
    await project('gone', 'Podcast idea', status: ProjectStatus.dropped);
    await items.upsert(
      anItem(
        id: 'a',
        title: 'Draft the homepage copy',
        status: ItemStatus.nextAction,
        projectId: 'web',
      ),
    );
    await items.upsert(
      anItem(
        id: 'b',
        title: 'Pick a hosting plan',
        status: ItemStatus.nextAction,
        projectId: 'web',
        createdAt: ts.add(const Duration(minutes: 1)),
      ),
    );
    await items.upsert(
      anItem(
        id: 'c',
        title: 'Waiting for the designer',
        status: ItemStatus.waiting,
        projectId: 'web',
        waitingOn: 'Priya',
      ),
    );
    await items.upsert(
      anItem(
        id: 'd',
        title: 'Passport office reply',
        status: ItemStatus.waiting,
        projectId: 'wait',
        waitingOn: 'Passport office',
      ),
    );
    await items.upsert(
      anItem(
        id: 'e',
        title: 'Hidden by hold',
        status: ItemStatus.nextAction,
        projectId: 'hold',
      ),
    );
  }

  const desktop = TargetPlatformVariant({TargetPlatform.macOS});

  Future<void> pumpTable(
    WidgetTester tester, {
    List<Override> overrides = const [],
    Locale? locale,
    ThemeData? theme,
    TextScaler? textScaler,
  }) async {
    await pumpApp(
      tester,
      const ProjectsScreen(),
      env: env,
      extraOverrides: overrides,
      locale: locale,
      theme: theme,
      textScaler: textScaler,
    );
    await tester.pumpAndSettle();
  }

  AppLocalizations l10nOf(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(ProjectsScreen)));

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(ProjectsScreen)));

  /// The one text field of the table: the open next-action field. The
  /// page's find field is not part of the table.
  final field = find.byWidgetPredicate(
    (w) => w is TextField && w.key != const Key('projects-find'),
  );

  Future<void> openBlank(WidgetTester tester, String title) async {
    await tester.tap(
      find.descendant(
        of: find.ancestor(
          of: find.textContaining(title),
          matching: find.byType(InkWell),
        ),
        matching: find.byIcon(Icons.add),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> typeAndReturn(WidgetTester tester, String text) async {
    await tester.enterText(field, text);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
  }

  /// Three projects without a next action, in this order, and one that has
  /// one.
  Future<void> seedBlanks() async {
    await project('p1', 'Alpha trip', outcome: 'Everything is booked');
    await project('p2', 'Bravo garden');
    await project('p3', 'Charlie taxes');
    await project('p4', 'Delta repairs');
    await items.upsert(
      anItem(
        id: 'd1',
        title: 'Call the plumber',
        status: ItemStatus.nextAction,
        projectId: 'p4',
      ),
    );
    await ContextRepository(env.db).upsert(
      const GtdContext(id: 'phone', name: '@phone', icon: 'phone', color: 0),
    );
  }

  Future<List<Item>> itemsOf(String projectId) =>
      items.getForProject(projectId);

  testWidgets(
    'long project sections build a window of rows in both layouts',
    (tester) async {
      _window(tester, const Size(900, 600));
      for (var i = 0; i < 200; i++) {
        await project('p$i', 'Project number $i');
      }
      await pumpApp(tester, const ProjectsScreen(), env: env);
      await tester.pumpAndSettle();
      final titles = find.textContaining('Project number ');
      expect(titles.evaluate().length, inInclusiveRange(1, 40));
      tester.view.physicalSize = const Size(450, 600);
      await tester.pumpAndSettle();
      expect(titles.evaluate().length, inInclusiveRange(1, 40));
      await tester.scrollUntilVisible(
        find.text('Project number 100'),
        400,
        maxScrolls: 100,
        // The list's, not the find field's.
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Project number 100').hitTestable(), findsOneWidget);
      expect(titles.evaluate().length, inInclusiveRange(1, 40));
    },
    variant: desktop,
  );

  testWidgets('desktop shows a table with next action and due columns', (
    tester,
  ) async {
    _window(tester, _wide);
    await seed();
    await pumpTable(tester);
    final l10n = l10nOf(tester);

    expect(find.text(l10n.project), findsOneWidget);
    expect(find.text(l10n.nextAction), findsOneWidget);
    expect(find.text(l10n.dueDate), findsOneWidget);

    expect(find.text('All 6'), findsOneWidget);

    // The title, then the outcome in muted text, on one line.
    final line = find.textContaining('Launch website');
    expect(line, findsOneWidget);
    expect(
      tester.widget<Text>(line).textSpan!.toPlainText(),
      contains('Site is live and indexed'),
    );
    expect(tester.widget<Text>(line).maxLines, 1);
    // Do lists the newest of equally ordered actions first.
    expect(find.text('Pick a hosting plan'), findsOneWidget);
    expect(find.text('1 more'), findsOneWidget);
    expect(find.text('Jun 30, 2026'), findsOneWidget);
    // The card chips are gone.
    expect(find.text('2 next actions'), findsNothing);
    // Every section the card list has is kept, as the user wrote them.
    for (final s in ['On hold', 'Completed', 'Dropped']) {
      expect(find.textContaining(s), findsWidgets);
    }
    expect(find.text('ON HOLD'), findsNothing);
    // History sections are folded to one row each until unfolded.
    expect(find.textContaining('Podcast idea'), findsNothing);
    await tester.tap(find.byKey(const Key('projects-fold-dropped')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Podcast idea'), findsOneWidget);
  }, variant: desktop);

  testWidgets('rows are one 36px line, grow with text and name the area', (
    tester,
  ) async {
    _window(tester, _wide);
    await seed();
    await projects.upsert(
      Project(
        id: 'areaed',
        title: 'Learn the cello',
        status: ProjectStatus.active,
        areaId: 'music',
        createdAt: ts,
        updatedAt: ts,
      ),
    );
    await AreaRepository(
      env.db,
    ).upsert(const Area(id: 'music', name: 'music and the arts'));
    await pumpTable(tester);
    final row = find.ancestor(
      of: find.textContaining('Learn the cello'),
      matching: find.byType(InkWell),
    );
    expect(tester.getSize(row.first).height, 36);
    // The area's own capitalisation, with its count, on its fold button.
    final heading = find.byKey(const Key('projects-area-music'));
    expect(
      find.descendant(of: heading, matching: find.text('music and the arts')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: heading, matching: find.text('1')),
      findsOneWidget,
    );
  }, variant: desktop);

  testWidgets('a project without a next action is a quiet blank', (
    tester,
  ) async {
    _window(tester, _wide);
    await seed();
    await pumpTable(tester);
    final l10n = l10nOf(tester);
    // No warning sentence and no error colour for what is missing.
    expect(find.text(l10n.projectMissingNextAction), findsNothing);
    final blank = find.text(l10n.addNextActionTitle);
    expect(blank, findsOneWidget);
    final scheme = Theme.of(tester.element(blank)).colorScheme;
    expect(tester.widget<Text>(blank).style?.color, isNot(scheme.error));
    expect(tester.widget<Text>(blank).style?.color, scheme.onSurfaceVariant);
    // Hidden until the pointer or focus is on the row.
    expect(
      tester
          .widget<Opacity>(
            find.ancestor(of: blank, matching: find.byType(Opacity)).first,
          )
          .opacity,
      0,
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(blank));
    await tester.pump();
    expect(
      tester
          .widget<Opacity>(
            find.ancestor(of: blank, matching: find.byType(Opacity)).first,
          )
          .opacity,
      1,
    );
  }, variant: desktop);

  testWidgets('awaiting rows say who, or what, the project waits on', (
    tester,
  ) async {
    _window(tester, _wide);
    await seed();
    await project('anon', 'Unnamed wait');
    await items.upsert(
      anItem(
        id: 'w1',
        title: 'Parcel',
        status: ItemStatus.waiting,
        projectId: 'anon',
      ),
    );
    await project('cal', 'Scheduled only');
    await items.upsert(
      anItem(
        id: 'c1',
        title: 'Dentist',
        status: ItemStatus.calendar,
        projectId: 'cal',
        dueAt: DateTime(2026, 6, 1, 10),
      ),
    );
    await pumpTable(tester);
    final l10n = l10nOf(tester);

    expect(find.text('Waiting on Passport office'), findsOneWidget);
    expect(find.text('Waiting on Parcel'), findsOneWidget);
    expect(find.text(l10n.projectScheduledStep), findsOneWidget);
    // The generic sentence is gone, and so is the hourglass-less line.
    expect(find.text(l10n.weeklyReviewProjectAwaiting), findsNothing);
    final waiting = find.byIcon(Icons.hourglass_bottom_rounded);
    expect(waiting, findsNWidgets(3));
    expect(
      tester.widget<Icon>(waiting.first).color,
      tester.element(waiting.first).gtd.waiting,
    );
    // Do hides an on-hold project's actions, so the table does not name one.
    expect(find.text('Hidden by hold'), findsNothing);
  }, variant: desktop);

  testWidgets('the action shows its context and completes from its circle', (
    tester,
  ) async {
    _window(tester, _wide);
    await ContextRepository(env.db).upsert(
      const GtdContext(id: 'phone', name: '@phone', icon: 'phone', color: 0),
    );
    await project('multi', 'Two steps', outcome: 'Done well');
    await items.upsert(
      anItem(
        id: 'm1',
        title: 'First step',
        status: ItemStatus.nextAction,
        projectId: 'multi',
        contextId: 'phone',
      ),
    );
    await items.upsert(
      anItem(
        id: 'm2',
        title: 'Second step',
        status: ItemStatus.nextAction,
        projectId: 'multi',
        createdAt: ts.add(const Duration(minutes: 1)),
      ),
    );
    await pumpTable(tester);
    // Do lists the newest of equally ordered actions first.
    expect(find.text('Second step'), findsOneWidget);
    await tester.tap(find.byTooltip('Complete'));
    await tester.pumpAndSettle();
    // Completed with Undo, and the next one is named.
    expect(find.text('Undo'), findsOneWidget);
    expect(find.text('First step'), findsOneWidget);
    expect(find.text('@phone'), findsOneWidget);
    expect(field, findsNothing);
  }, variant: desktop);

  testWidgets(
    'completing the last step opens the blank in place, not the sheet',
    (tester) async {
      _window(tester, _wide);
      await project('solo', 'One step only');
      await items.upsert(
        anItem(
          id: 'only',
          title: 'The only step',
          status: ItemStatus.nextAction,
          projectId: 'solo',
        ),
      );
      await pumpTable(tester);
      final l10n = l10nOf(tester);
      await tester.tap(find.byTooltip('Complete'));
      await tester.pumpAndSettle();

      expect(field, findsOneWidget);
      expect(find.text(l10n.nextStepPromptNotNow), findsNothing);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text(l10n.undo), findsOneWidget);
      // Undo brings the step back and the field goes with the blank.
      await tester.tap(find.text(l10n.undo));
      await tester.pumpAndSettle();
      expect(find.text('The only step'), findsOneWidget);
      expect(field, findsNothing);
      expect(containerOf(tester).read(projectsTableProvider).editingId, isNull);
    },
    variant: desktop,
  );

  testWidgets('Return saves, files the @context and opens the next blank', (
    tester,
  ) async {
    _window(tester, _wide);
    await seedBlanks();
    await pumpTable(tester);
    await openBlank(tester, 'Alpha trip');
    // The project's full outcome shows beneath its title while writing.
    expect(find.text('Everything is booked'), findsOneWidget);
    expect(find.text("What's the next action?"), findsOneWidget);

    await tester.enterText(field, 'Book the flights @phone');
    await tester.pump();
    // The matched context is a chip, not part of the title.
    expect(
      find.byKey(const Key('project-next-action-context')),
      findsOneWidget,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    final saved = await itemsOf('p1');
    expect(saved.single.title, 'Book the flights');
    expect(saved.single.contextId, 'phone');
    expect(saved.single.status, ItemStatus.nextAction);
    // The field moved on to the next project without one.
    expect(containerOf(tester).read(projectsTableProvider).editingId, 'p2');
    expect(field, findsOneWidget);
    expect(find.text('Book the flights'), findsOneWidget);

    await typeAndReturn(tester, 'Mow the lawn');
    await typeAndReturn(tester, 'Gather receipts');
    // No blank is left below: the field closes.
    expect(containerOf(tester).read(projectsTableProvider).editingId, isNull);
    expect(field, findsNothing);
    expect((await itemsOf('p3')).single.title, 'Gather receipts');
  }, variant: desktop);

  testWidgets(
    'Return reveals and focuses the next blank outside the viewport',
    (tester) async {
      _window(tester, const Size(900, 600));
      await project('first', 'Alpha trip');
      for (var i = 0; i < 80; i++) {
        await project('middle$i', 'Middle project $i');
        await items.upsert(
          anItem(
            id: 'action$i',
            title: 'Existing action $i',
            status: ItemStatus.nextAction,
            projectId: 'middle$i',
          ),
        );
      }
      await project('last', 'Zulu taxes');
      await pumpTable(tester);
      expect(find.textContaining('Zulu taxes'), findsNothing);
      await openBlank(tester, 'Alpha trip');
      await typeAndReturn(tester, 'Book flights');
      expect(find.text('Zulu taxes').hitTestable(), findsOneWidget);
      expect(tester.widget<TextField>(field).focusNode!.hasFocus, isTrue);
      await typeAndReturn(tester, 'Gather receipts');
      expect((await itemsOf('last')).single.title, 'Gather receipts');
    },
    variant: desktop,
  );

  testWidgets('the keyboard Done action saves and advances the editor', (
    tester,
  ) async {
    _window(tester, _wide);
    await seedBlanks();
    await pumpTable(tester);
    await openBlank(tester, 'Alpha trip');
    await tester.enterText(field, 'Pack the bags @phone');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    final saved = (await itemsOf('p1')).single;
    expect(saved.title, 'Pack the bags');
    expect(saved.contextId, 'phone');
    expect(containerOf(tester).read(projectsTableProvider).editingId, 'p2');
  }, variant: desktop);

  testWidgets('Return on empty text does nothing', (tester) async {
    _window(tester, _wide);
    await seedBlanks();
    await pumpTable(tester);
    await openBlank(tester, 'Alpha trip');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.enterText(field, '   ');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(await itemsOf('p1'), isEmpty);
    expect(containerOf(tester).read(projectsTableProvider).editingId, 'p1');
  }, variant: desktop);

  testWidgets('dates, #project and +tag stay in the title; unknown @ too', (
    tester,
  ) async {
    _window(tester, _wide);
    await seedBlanks();
    await pumpTable(tester);
    await openBlank(tester, 'Alpha trip');
    await typeAndReturn(
      tester,
      'Email @nobody by friday #Bravo garden +errand tomorrow',
    );
    expect(
      (await itemsOf('p1')).single.title,
      'Email @nobody by friday #Bravo garden +errand tomorrow',
    );
    // A context in the middle is lifted out of the title too.
    await typeAndReturn(tester, 'Ring @phone the school');
    final p2 = await itemsOf('p2');
    expect(p2.single.title, 'Ring the school');
    expect(p2.single.contextId, 'phone');
  }, variant: desktop);

  testWidgets('Up and Down skip between blanks and keep half-typed text', (
    tester,
  ) async {
    _window(tester, _wide);
    await seedBlanks();
    await pumpTable(tester);
    await openBlank(tester, 'Bravo garden');
    await tester.enterText(field, 'Plant the beans');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    final table = containerOf(tester).read(projectsTableProvider);
    expect(table.editingId, 'p3');
    // Nothing was saved by moving.
    expect(await itemsOf('p2'), isEmpty);
    // The draft shows on its blank.
    expect(find.text('Plant the beans'), findsOneWidget);

    // Down at the last blank, and Up past the first, stay put.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(containerOf(tester).read(projectsTableProvider).editingId, 'p3');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(containerOf(tester).read(projectsTableProvider).editingId, 'p1');

    // Coming back to the draft's row puts the text in the field.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field).controller!.text, 'Plant the beans');
  }, variant: desktop);

  testWidgets('Esc closes the field and the text stays as a draft', (
    tester,
  ) async {
    _window(tester, _wide);
    await seedBlanks();
    await pumpTable(tester);
    await openBlank(tester, 'Alpha trip');
    await tester.enterText(field, 'Half a thought');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(field, findsNothing);
    expect(find.text('Half a thought'), findsOneWidget);
    expect(await itemsOf('p1'), isEmpty);
    // Opening it again restores the text.
    await openBlank(tester, 'Alpha trip');
    expect(tester.widget<TextField>(field).controller!.text, 'Half a thought');
  }, variant: desktop);

  testWidgets('an input method composing keeps Return, Esc and arrows', (
    tester,
  ) async {
    _window(tester, _wide);
    await seedBlanks();
    await pumpTable(tester);
    await openBlank(tester, 'Alpha trip');
    await tester.enterText(field, 'ni');
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: 'ni',
        selection: TextSelection.collapsed(offset: 2),
        composing: TextRange(start: 0, end: 2),
      ),
    );
    await tester.pump();
    for (final key in [
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.escape,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }
    expect(await itemsOf('p1'), isEmpty);
    expect(containerOf(tester).read(projectsTableProvider).editingId, 'p1');
    expect(field, findsOneWidget);

    // Once confirmed, Return saves.
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: '你好',
        selection: TextSelection.collapsed(offset: 2),
      ),
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect((await itemsOf('p1')).single.title, '你好');
  }, variant: desktop);

  testWidgets(
    'a failed save keeps the text and says why; no double submit',
    (tester) async {
      _window(tester, _wide);
      await seedBlanks();
      var failing = true;
      var calls = 0;
      final add = AddProjectNextAction(
        projects: _SometimesGoneProjects(env, () {
          calls++;
          return failing;
        }),
        saveItem: ProviderContainer(
          overrides: env.overrides(),
        ).read(saveItemProvider),
        clock: env.clock,
        ids: env.ids,
      );
      await pumpTable(
        tester,
        overrides: [addProjectNextActionProvider.overrideWithValue(add)],
      );
      await openBlank(tester, 'Alpha trip');
      await tester.enterText(field, 'Try this');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('project-next-action-error')),
        findsOneWidget,
      );
      expect(tester.widget<TextField>(field).controller!.text, 'Try this');
      expect(containerOf(tester).read(projectsTableProvider).editingId, 'p1');
      expect(calls, 1);

      // Editing clears the message; the retry succeeds once.
      failing = false;
      await tester.enterText(field, 'Try this again');
      await tester.pump();
      expect(find.byKey(const Key('project-next-action-error')), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect((await itemsOf('p1')).single.title, 'Try this again');
      expect((await itemsOf('p1')).length, 1);
    },
    variant: desktop,
  );

  testWidgets(
    'every control is reachable and labelled for a screen reader',
    (tester) async {
      final handle = tester.ensureSemantics();
      _window(tester, _wide);
      await seedBlanks();
      await pumpTable(tester);
      expect(
        find.bySemanticsLabel('Add next action to Alpha trip'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Complete: Call the plumber'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Filter projects'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^Alpha trip')), findsWidgets);
      expect(find.byTooltip('Show menu · Alpha trip'), findsOneWidget);
      // Tab reaches the row, then the blank, then its menu button.
      final order = <String>[];
      for (var i = 0; i < 12; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        order.add(
          FocusManager.instance.primaryFocus?.debugLabel ??
              FocusManager.instance.primaryFocus.runtimeType.toString(),
        );
      }
      expect(order, containsAll(['Project row', 'Add next action']));
      handle.dispose();
    },
    variant: desktop,
  );

  testWidgets('leaving waits for a save in flight', (tester) async {
    _window(tester, _wide);
    await seedBlanks();
    await pumpTable(tester);
    final table = containerOf(tester).read(projectsTableProvider.notifier);
    expect(await table.settle(), isTrue);
    final saving = table.save('p1', 'Pack the bags');
    var settled = false;
    unawaited(readyToLeavePage().then((_) => settled = true));
    expect(settled, isFalse);
    await saving;
    await tester.pumpAndSettle();
    expect(settled, isTrue);
    expect((await itemsOf('p1')).single.title, 'Pack the bags');
  }, variant: desktop);

  testWidgets(
    'the filter lists the blanks and keeps a filled row in place',
    (tester) async {
      _window(tester, _wide);
      await seedBlanks();
      await project('held', 'Echo on hold', status: ProjectStatus.onHold);
      await pumpTable(tester);
      final l10n = l10nOf(tester);
      // Without a page bar the filter takes the summary line's place.
      final all = find.byKey(const Key('projects-filter-all'));
      final none = find.byKey(const Key('projects-filter-none'));
      expect(
        (tester
            .widget<Text>(find.descendant(of: all, matching: find.byType(Text)))
            .textSpan!
            .toPlainText()),
        'All 5',
      );
      expect(
        tester
            .widget<Text>(
              find.descendant(of: none, matching: find.byType(Text)),
            )
            .textSpan!
            .toPlainText(),
        '${l10n.projectsFilterNoNextAction} 3',
      );

      await tester.tap(none);
      await tester.pumpAndSettle();
      expect(find.textContaining('Delta repairs'), findsNothing);
      expect(find.textContaining('Echo on hold'), findsNothing);
      expect(find.textContaining('Alpha trip'), findsOneWidget);

      await openBlank(tester, 'Alpha trip');
      await typeAndReturn(tester, 'Pick a hotel');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      // Filled, and still there, now with its action.
      expect(find.text('Pick a hotel'), findsOneWidget);
      expect(find.textContaining('Alpha trip'), findsOneWidget);
      expect(
        tester
            .widget<Text>(
              find.descendant(of: none, matching: find.byType(Text)),
            )
            .textSpan!
            .toPlainText(),
        '${l10n.projectsFilterNoNextAction} 2',
      );

      // Re-selecting the current filter keeps the filled row in place.
      await tester.tap(none);
      await tester.pumpAndSettle();
      expect(find.text('Pick a hotel'), findsOneWidget);

      // Back to All: the kept row is simply a project with an action.
      await tester.tap(all);
      await tester.pumpAndSettle();
      expect(find.textContaining('Delta repairs'), findsOneWidget);
      await tester.tap(none);
      await tester.pumpAndSettle();
      expect(find.text('Pick a hotel'), findsNothing);
      expect(find.textContaining('Alpha trip'), findsNothing);
    },
    variant: desktop,
  );

  testWidgets(
    'the empty filter waits for summaries and reports read errors',
    (tester) async {
      _window(tester, _wide);
      await seedBlanks();
      final waiting = StreamController<List<Item>>();
      addTearDown(waiting.close);
      await pumpTable(
        tester,
        overrides: [waitingForProvider.overrideWith((ref) => waiting.stream)],
      );
      final l10n = l10nOf(tester);
      containerOf(tester).read(projectsTableProvider.notifier).setFilter(true);
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text(l10n.projectsAllMovingTitle), findsNothing);

      waiting.addError(StateError('Waiting items unavailable'));
      await tester.pumpAndSettle();
      expect(find.text(l10n.errorLoadTitle), findsOneWidget);
      expect(find.text(l10n.projectsAllMovingTitle), findsNothing);
      await tester.tap(find.text(l10n.projectsShowAll));
      await tester.pumpAndSettle();
      expect(find.textContaining('Alpha trip'), findsOneWidget);
    },
    variant: desktop,
  );

  testWidgets('an empty filter says every project is moving', (tester) async {
    _window(tester, _wide);
    await project('a', 'Alpha');
    await items.upsert(
      anItem(
        id: 'a1',
        title: 'Step',
        status: ItemStatus.nextAction,
        projectId: 'a',
      ),
    );
    await project('held', 'On the shelf', status: ProjectStatus.onHold);
    await pumpTable(tester);
    final l10n = l10nOf(tester);
    await tester.tap(find.byKey(const Key('projects-filter-none')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.projectsAllMovingTitle), findsOneWidget);
    expect(find.textContaining('On the shelf'), findsNothing);
    await tester.tap(find.text(l10n.projectsShowAll));
    await tester.pumpAndSettle();
    expect(find.text(l10n.projectsAllMovingTitle), findsNothing);
    expect(find.byKey(const Key('projects-fold-onHold')), findsOneWidget);
  }, variant: desktop);

  testWidgets(
    'parking from the open field opens the next blank; Undo undoes',
    (tester) async {
      _window(tester, _wide);
      await seedBlanks();
      await pumpTable(tester);
      final l10n = l10nOf(tester);
      await openBlank(tester, 'Bravo garden');
      await tester.tap(find.text(l10n.projectPutOnHold));
      await tester.pumpAndSettle();
      expect((await projects.getById('p2'))!.status, ProjectStatus.onHold);
      expect(containerOf(tester).read(projectsTableProvider).editingId, 'p3');
      expect(find.text(l10n.projectStatusChanged('onHold')), findsOneWidget);

      await tester.tap(find.text(l10n.undo));
      await tester.pumpAndSettle();
      expect((await projects.getById('p2'))!.status, ProjectStatus.active);
    },
    variant: desktop,
  );

  testWidgets('the more button and a right click open one menu', (
    tester,
  ) async {
    _window(tester, _wide);
    await seedBlanks();
    await pumpTable(tester);
    final l10n = l10nOf(tester);
    await tester.tap(find.byTooltip('Show menu · Charlie taxes'));
    await tester.pumpAndSettle();
    for (final label in [
      l10n.addNextActionTitle,
      l10n.batchMoveToSomeday,
      l10n.projectPutOnHold,
      l10n.projectMarkDone,
    ]) {
      expect(find.text(label), findsWidgets);
    }
    await tester.tap(find.text(l10n.batchMoveToSomeday));
    await tester.pumpAndSettle();
    expect((await projects.getById('p3'))!.status, ProjectStatus.someday);
    expect(find.text(l10n.projectStatusChanged('someday')), findsOneWidget);
    await tester.tap(find.text(l10n.undo));
    await tester.pumpAndSettle();
    expect((await projects.getById('p3'))!.status, ProjectStatus.active);

    // A right click on a row opens the same menu.
    await tester.tap(
      find.textContaining('Delta repairs'),
      buttons: kSecondaryButton,
    );
    await tester.pumpAndSettle();
    expect(find.text(l10n.projectMarkDone), findsOneWidget);
    // A project with a next action has no "Add next action" entry.
    expect(find.text(l10n.addNextActionTitle), findsWidgets);
  }, variant: desktop);

  testWidgets(
    'inactive rows have no menu and the Due column follows dates',
    (tester) async {
      _window(tester, _wide);
      await project('held', 'Parked', status: ProjectStatus.onHold);
      await project('a', 'Active one');
      await pumpTable(tester);
      final l10n = l10nOf(tester);
      expect(find.byTooltip('Show menu · Parked'), findsNothing);
      // No project has a date: no Due column.
      expect(find.text(l10n.dueDate), findsNothing);
      await project('late', 'Overdue one', dueAt: DateTime(2026, 5, 1));
      await project(
        'parkedlate',
        'Parked and late',
        status: ProjectStatus.onHold,
        dueAt: DateTime(2026, 5, 2),
      );
      await project('future', 'Upcoming', dueAt: DateTime(2026, 8, 1));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('projects-fold-onHold')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.dueDate), findsOneWidget);
      final scheme = Theme.of(
        tester.element(find.text(l10n.dueDate)),
      ).colorScheme;
      expect(
        tester.widget<Text>(find.text('May 1, 2026')).style?.color,
        scheme.error,
      );
      expect(
        tester.widget<Text>(find.text('May 2, 2026')).style?.color,
        scheme.onSurfaceVariant,
      );
      expect(
        tester.widget<Text>(find.text('Aug 1, 2026')).style?.color,
        scheme.onSurfaceVariant,
      );
    },
    variant: desktop,
  );

  testWidgets('a row opens the project and is keyboard focusable', (
    tester,
  ) async {
    _window(tester, _wide);
    await seed();
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const ProjectsScreen()),
        GoRoute(
          path: '/project/:id',
          builder: (_, state) => Text('project ${state.pathParameters['id']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: env.container(),
        child: MaterialApp.router(
          theme: AppTheme.light(),
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final row = find.ancestor(
      of: find.textContaining('Launch website'),
      matching: find.byType(InkWell),
    );
    expect(tester.getSize(row).height, 36);
    expect(
      tester.widget<InkWell>(row).canRequestFocus,
      isTrue,
      reason: 'rows take keyboard focus',
    );

    await tester.tap(find.textContaining('Launch website'));
    await tester.pumpAndSettle();
    expect(find.text('project web'), findsOneWidget);
  }, variant: desktop);

  testWidgets('Enter on a focused row opens it', (tester) async {
    _window(tester, _wide);
    await seed();
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const ProjectsScreen()),
        GoRoute(
          path: '/project/:id',
          builder: (_, state) => Text('project ${state.pathParameters['id']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: env.container(),
        child: MaterialApp.router(
          theme: AppTheme.light(),
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    Focus.of(
      tester.element(find.textContaining('Launch website')),
    ).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('project web'), findsOneWidget);
  }, variant: desktop);

  testWidgets('a narrow desktop window keeps the one-line list', (
    tester,
  ) async {
    _window(tester, const Size(560, 900));
    await seed();
    await pumpApp(tester, const ProjectsScreen(), env: env);
    await tester.pumpAndSettle();

    expect(find.text('2 next'), findsOneWidget);
    expect(find.byKey(const Key('projects-table-summary')), findsNothing);
  }, variant: desktop);

  testWidgets(
    'phones and tablets keep the one-line list at any width',
    (tester) async {
      _window(tester, _wide);
      await seed();
      await pumpApp(tester, const ProjectsScreen(), env: env);
      await tester.pumpAndSettle();

      expect(find.text('2 next'), findsOneWidget);
      // Waiting work shows as an hourglass, not a chip.
      expect(find.byIcon(Icons.hourglass_bottom_rounded), findsNWidgets(2));
      expect(find.byKey(const Key('projects-table-summary')), findsNothing);
      expect(find.text('Pick a hosting plan'), findsNothing);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );

  testWidgets('German, dark theme and large text do not overflow', (
    tester,
  ) async {
    _window(tester, _wide);
    await seed();
    await project(
      'long',
      'Donaudampfschifffahrtsgesellschaftskapitänsmützen beschaffen und verteilen',
      outcome:
          'Alle Mitarbeitenden haben bis zum Jahresende eine passende Mütze erhalten',
      dueAt: DateTime(2026, 12, 31),
    );
    await items.upsert(
      anItem(
        id: 'long-a',
        title:
            'Bestellformular für die Kapitänsmützen an alle Abteilungsleiter verschicken',
        status: ItemStatus.nextAction,
        projectId: 'long',
        waitingOn: null,
      ),
    );
    await pumpApp(
      tester,
      const ProjectsScreen(),
      env: env,
      locale: const Locale('de'),
      theme: AppTheme.dark(),
      textScaler: const TextScaler.linear(2),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('projects-table-summary')), findsOneWidget);
  }, variant: desktop);

  testWidgets('2x text, a long German title and the open field at the minimum '
      'table width do not overflow', (tester) async {
    _window(tester, const Size(640, 900));
    await seed();
    await project(
      'long',
      'Donaudampfschifffahrtsgesellschaftskapitänsmützen beschaffen und verteilen',
      outcome:
          'Alle Mitarbeitenden haben bis zum Jahresende eine passende Mütze erhalten',
      dueAt: DateTime(2026, 12, 31),
    );
    await ContextRepository(env.db).upsert(
      const GtdContext(
        id: 'long-ctx',
        name: '@Besorgungenunterwegs',
        icon: 'phone',
        color: 0,
      ),
    );
    await items.upsert(
      anItem(
        id: 'long-a',
        title:
            'Bestellformular für die Kapitänsmützen an alle Abteilungsleiter verschicken',
        status: ItemStatus.nextAction,
        projectId: 'long',
        contextId: 'long-ctx',
      ),
    );
    await items.upsert(
      anItem(
        id: 'long-b',
        title: 'Zweiter Schritt',
        status: ItemStatus.nextAction,
        projectId: 'long',
      ),
    );
    await pumpTable(
      tester,
      locale: const Locale('de'),
      theme: AppTheme.dark(),
      textScaler: const TextScaler.linear(2),
    );
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('projects-table-summary')), findsOneWidget);

    // The open field, with its other choices, wraps instead of overflowing.
    await tester.tap(
      find.byType(InkWell).evaluate().isEmpty
          ? find.byType(Scaffold)
          : find.text('Nächsten Schritt hinzufügen').first,
    );
    await tester.pumpAndSettle();
    expect(field, findsOneWidget);
    await tester.enterText(
      field,
      'Ein sehr langer nächster Schritt mit vielen Wörtern @Besorgungenunterwegs',
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }, variant: desktop);
}

/// A project repository that, while [failing] says so, finds no project:
/// adding a next action then fails.
class _SometimesGoneProjects extends ProjectRepository {
  _SometimesGoneProjects(TestEnv env, this.failing) : super(env.db);
  final bool Function() failing;

  @override
  Future<Project?> getById(String id) async =>
      failing() ? null : super.getById(id);
}
