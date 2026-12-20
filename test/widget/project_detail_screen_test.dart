import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/project_section_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/complete_circle.dart';
import 'package:cleartray/features/projects/project_detail_screen.dart';
import 'package:cleartray/features/projects/project_slivers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../support/harness.dart';

Project _project({
  String id = 'p1',
  String title = 'Launch website',
  ProjectStatus status = ProjectStatus.active,
  String? outcome,
}) {
  final ts = DateTime(2026, 5, 14, 9);
  return Project(
    id: id,
    title: title,
    status: status,
    outcome: outcome,
    createdAt: ts,
    updatedAt: ts,
  );
}

/// The screen first loads the project via a Future (setState), then begins
/// watching the project-items stream — two async hops. Pump a few times so
/// both settle before asserting.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Room for every row: the page builds only the ones near the viewport.
void _tall(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(800, 1200);
  addTearDown(tester.view.reset);
}

void main() {
  setUpAll(() async => initializeDateFormatting());
  group('audit fixes', _auditFixTests);
  late TestEnv env;
  late ItemRepository items;
  late ProjectRepository projects;

  setUp(() async {
    env = await TestEnv.create(now: DateTime(2026, 5, 14, 9));
    items = ItemRepository(env.db, env.clock);
    projects = ProjectRepository(env.db);
  });
  tearDown(() => env.dispose());

  testWidgets('renders Stalled banner when project has no movement',
      (tester) async {
    await projects.upsert(_project());

    await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
        env: env);
    await _settle(tester);

    expect(find.text('Launch website'), findsOneWidget);
    expect(find.text('No next actions yet.'), findsOneWidget);
    expect(find.textContaining('Stalled'), findsOneWidget);
    expect(
      find.textContaining('moving through waiting or scheduled'),
      findsNothing,
    );
  });

  testWidgets('renders Awaiting banner when only waiting items exist',
      (tester) async {
    await projects.upsert(_project());
    await items.upsert(anItem(
      id: 'w',
      title: 'Awaiting designer mockups',
      status: ItemStatus.waiting,
      projectId: 'p1',
    ));

    await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
        env: env);
    await _settle(tester);

    expect(
      find.textContaining('moving through waiting or scheduled'),
      findsOneWidget,
    );
    expect(find.textContaining('Stalled'), findsNothing);
  });

  testWidgets('renders Awaiting banner when only scheduled items exist',
      (tester) async {
    await projects.upsert(_project());
    await items.upsert(anItem(
      id: 'c',
      title: 'Kickoff meeting',
      status: ItemStatus.calendar,
      projectId: 'p1',
    ));

    await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
        env: env);
    await _settle(tester);

    expect(
      find.textContaining('moving through waiting or scheduled'),
      findsOneWidget,
    );
    expect(find.textContaining('Stalled'), findsNothing);
  });

  testWidgets(
      'someday and reference items alone do not count as movement (stalled)',
      (tester) async {
    await projects.upsert(_project());
    await items.upsert(anItem(
      id: 'ref',
      title: 'Hosting comparison doc',
      status: ItemStatus.reference,
      projectId: 'p1',
    ));
    await items.upsert(anItem(
      id: 'sm',
      title: 'Maybe add a blog later',
      status: ItemStatus.someday,
      projectId: 'p1',
    ));

    await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
        env: env);
    await _settle(tester);

    expect(find.textContaining('Stalled'), findsOneWidget);
    expect(
      find.textContaining('moving through waiting or scheduled'),
      findsNothing,
    );
  });

  testWidgets('renders next actions and waiting items for the project',
      (tester) async {
    await projects.upsert(_project());
    await items.upsert(anItem(
      id: 'a',
      title: 'Buy domain',
      status: ItemStatus.nextAction,
      projectId: 'p1',
    ));
    await items.upsert(anItem(
      id: 'b',
      title: 'Awaiting designer mockups',
      status: ItemStatus.waiting,
      projectId: 'p1',
    ));

    await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
        env: env);
    await _settle(tester);

    expect(find.text('Buy domain'), findsOneWidget);
    expect(find.text('Awaiting designer mockups'), findsOneWidget);
    expect(find.text('WAITING FOR'), findsOneWidget);
    // The screen implies the project: its cards carry no project chip that
    // would only reopen this same screen.
    expect(find.byIcon(Icons.folder), findsNothing);
    // Has a next action -> healthy, no banners.
    expect(find.textContaining('Stalled'), findsNothing);
    expect(
      find.textContaining('moving through waiting or scheduled'),
      findsNothing,
    );
  });

  testWidgets('completion labels distinguish direct and inherited Areas',
      (tester) async {
    final areas = AreaRepository(env.db);
    await areas.upsert(const Area(id: 'school', name: 'School'));
    await areas.upsert(const Area(id: 'home', name: 'Home'));
    await projects.upsert(_project().copyWith(areaId: 'school'));
    Item task(String id) => anItem(
      id: id,
      title: 'Review budget',
      status: ItemStatus.nextAction,
      projectId: 'p1',
    );
    await items.upsert(task('school-task'));
    await items.upsert(task('home-task').copyWith(areaId: 'home'));

    await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'), env: env);
    await _settle(tester);
    expect(find.bySemanticsLabel('Mark Review budget · School done'), findsOneWidget);
    expect(find.bySemanticsLabel('Mark Review budget · Home done'), findsOneWidget);
  });

  testWidgets('next actions render as a reorderable list with drag handles',
      (tester) async {
    // The drag→persist→reorder behaviour is covered deterministically by
    // project_reorder_logic_test, reorder_project_actions_test and the
    // item_repository ordering tests. This only asserts the section is
    // wired as a ProjectStepsSliver with a handle per action — driving
    // onReorder + pumpAndSettle here is flaky because flutter_slidable
    // keeps animation controllers alive (hence the fixed-pump _settle).
    await projects.upsert(_project());
    await items.upsert(anItem(
      id: 'a',
      title: 'First action',
      status: ItemStatus.nextAction,
      projectId: 'p1',
      createdAt: DateTime(2026, 5, 14, 9),
    ));
    await items.upsert(anItem(
      id: 'b',
      title: 'Second action',
      status: ItemStatus.nextAction,
      projectId: 'p1',
      createdAt: DateTime(2026, 5, 14, 10),
    ));

    await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
        env: env);
    await _settle(tester);

    expect(find.byType(ProjectStepsSliver), findsOneWidget);
    expect(find.byIcon(Icons.drag_handle), findsNWidgets(2));
    expect(find.text('First action'), findsOneWidget);
    expect(find.text('Second action'), findsOneWidget);
    final list =
        tester.widget<ProjectStepsSliver>(find.byType(ProjectStepsSliver));
    expect(list.onReorderItem, isNotNull);
  });

  group('sequential mode', () {
    Future<void> seedSteps() async {
      for (final (i, title) in ['First step', 'Second step', 'Third step']
          .indexed) {
        await items.upsert(anItem(
          id: 's$i',
          title: title,
          status: ItemStatus.nextAction,
          projectId: 'p1',
          createdAt: DateTime(2026, 5, 14, 9 + i),
        ));
      }
    }

    testWidgets('switching to Sequential persists and labels the steps',
        (tester) async {
      await projects.upsert(_project());
      await seedSteps();
      await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
          env: env);
      await _settle(tester);
      expect(find.text('Queued'), findsNothing);

      await tester.tap(find.text('Sequential'));
      await _settle(tester);

      expect((await projects.getById('p1'))!.sequential, isTrue);
      expect(find.text('Next'), findsOneWidget);
      expect(find.text('Queued'), findsNWidgets(2));
      expect(
        find.text('Only the first open step appears in Do. Drag to change '
            'the order.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Parallel'));
      await _settle(tester);
      expect((await projects.getById('p1'))!.sequential, isFalse);
      expect(find.text('Queued'), findsNothing);
    });

    testWidgets('lists waiting and calendar steps in one ordered Steps list',
        (tester) async {
      await projects.upsert(_project());
      await projects.setSequential('p1', true, env.clock.now());
      for (final (i, status) in [
        ItemStatus.nextAction,
        ItemStatus.waiting,
        ItemStatus.calendar,
      ].indexed) {
        await items.upsert(anItem(
          id: 's$i',
          title: 'Step $i',
          status: status,
          projectId: 'p1',
          dueAt: status == ItemStatus.calendar
              ? DateTime(2026, 6, 1, 9)
              : null,
          createdAt: DateTime(2026, 5, 14, 9 + i),
        ));
      }
      await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
          env: env);
      await _settle(tester);

      expect(find.text('STEPS'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
      expect(find.text('Queued'), findsNWidgets(2));
      expect(find.text('Step 1'), findsOneWidget);
      expect(find.text('Step 2'), findsOneWidget);
      expect(find.textContaining('SCHEDULED'), findsNothing);
      expect(find.byType(ReorderableDragStartListener), findsNWidgets(3));
    });
  });

  group('sections (ADR 0015)', () {
    late ProjectSectionRepository sections;
    setUp(() => sections = ProjectSectionRepository(env.db));

    Future<void> seed({bool sequential = false}) async {
      await projects.upsert(_project());
      if (sequential) await projects.setSequential('p1', true, env.clock.now());
      await sections.create('p1', 'Paint', id: 's1');
      await sections.create('p1', 'Shelves', id: 's2');
      for (final (i, (title, section)) in [
        ('Loose end', null),
        ('Buy paint', 's1'),
        ('Paint walls', 's1'),
        ('Measure wall', 's2'),
        ('Mount shelves', 's2'),
      ].indexed) {
        await items.upsert(
          anItem(
            id: 'i$i',
            title: title,
            status: ItemStatus.nextAction,
            projectId: 'p1',
            createdAt: DateTime(2026, 5, 14, 9 + i),
          ).copyWith(sectionId: section),
        );
      }
    }

    Future<String?> sectionOf(String id) async =>
        (await items.getById(id))!.sectionId;

    Future<void> openSectionMenu(WidgetTester tester, int index) async {
      await tester.tap(find.byTooltip('Section options').at(index));
      await tester.pumpAndSettle();
    }

    testWidgets('Add section in the overflow menu adds a header',
        (tester) async {
      await projects.upsert(_project());
      await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
          env: env);
      await _settle(tester);
      expect(find.byTooltip('Section options'), findsNothing);

      await tester.tap(find.byKey(const Key('project-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add section'));
      await tester.pumpAndSettle();
      expect(find.text('New section'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, ' Paint ');
      await tester.tap(find.text('Add'));
      await _settle(tester);

      expect(
        [for (final s in await sections.getForProject('p1')) s.title],
        ['Paint'],
      );
      expect(find.text('Paint'), findsOneWidget);
    });

    testWidgets('a parallel project groups actions under their headers',
        (tester) async {
      _tall(tester);
      await seed();
      await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
          env: env);
      await _settle(tester);

      double y(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(y('Loose end'), lessThan(y('Paint')));
      expect(y('Paint'), lessThan(y('Buy paint')));
      expect(y('Paint walls'), lessThan(y('Shelves')));
      expect(y('Shelves'), lessThan(y('Measure wall')));
      expect(find.text('Next'), findsNothing);
      expect(find.text('Queued'), findsNothing);
      expect(find.byType(ReorderableDragStartListener), findsNWidgets(5));
    });

    testWidgets('phases fold upcoming work and let a section run in order', (tester) async {
      _tall(tester);
      await seed();
      await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'), env: env);
      await _settle(tester);
      await tester.tap(find.byKey(const Key('project-sequence-mode')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Phases'));
      await _settle(tester);
      expect(find.text('Phase 1 of 2'), findsOneWidget);
      expect(find.text('Measure wall'), findsNothing);
      await tester.ensureVisible(find.byTooltip('Shelves'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Shelves'));
      await _settle(tester);
      expect(find.text('Measure wall'), findsOneWidget);
      await tester.ensureVisible(find.byTooltip('Section options').first);
      await tester.pumpAndSettle();
      await openSectionMenu(tester, 0);
      await tester.tap(find.widgetWithText(CheckedPopupMenuItem<ProjectSectionAction>, 'One at a time'));
      await _settle(tester);
      expect((await sections.getForProject('p1')).first.oneAtATime, isTrue);
      expect(find.text('Queued'), findsNWidgets(3));
    });

    testWidgets('a sequential project marks one Next step per section',
        (tester) async {
      _tall(tester);
      await seed(sequential: true);
      await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
          env: env);
      await _settle(tester);

      expect(find.text('Next'), findsNWidgets(3));
      expect(find.text('Queued'), findsNWidgets(2));
      expect(
        find.text('Each section shows its first open step in Do. Drag to '
            'change the order or the section.'),
        findsOneWidget,
      );
    });

    testWidgets('dragging across a header moves a step into that section',
        (tester) async {
      _tall(tester);
      await seed(sequential: true);
      await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
          env: env);
      await _settle(tester);

      // Rows: Loose end, Paint, Buy paint, Paint walls, Shelves, Measure
      // wall, Mount shelves. Drop "Loose end" between the Shelves steps.
      final list =
          tester.widget<ProjectStepsSliver>(find.byType(ProjectStepsSliver));
      list.onReorderItem!(0, 5);
      await _settle(tester);

      expect(await sectionOf('i0'), 's2');
      expect(
        [for (final i in await items.getForProject('p1')) i.id],
        ['i1', 'i2', 'i3', 'i0', 'i4'],
      );
      expect(find.text('Next'), findsNWidgets(2));

      // And back above the first header: no section again.
      final again =
          tester.widget<ProjectStepsSliver>(find.byType(ProjectStepsSliver));
      again.onReorderItem!(5, 0);
      await _settle(tester);
      expect(await sectionOf('i0'), isNull);
      expect(find.text('Next'), findsNWidgets(3));
    });

    testWidgets('the header add button adds an action to its section',
        (tester) async {
      _tall(tester);
      await seed();
      await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
          env: env);
      await _settle(tester);

      // The Paint header sits clear of the floating Add action button.
      await tester.tap(find.byTooltip('Add action to “Paint”'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Buy rollers');
      await tester.tap(find.text('Add'));
      await _settle(tester);

      expect((await items.getById('test-1'))!.sectionId, 's1');
      double y(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(y('Buy rollers'), greaterThan(y('Paint walls')));
      expect(y('Buy rollers'), lessThan(y('Shelves')));
    });

    testWidgets('the header menu renames and reorders sections',
        (tester) async {
      await seed();
      await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
          env: env);
      await _settle(tester);

      await openSectionMenu(tester, 0);
      expect(find.text('Move up'), findsNothing);
      await tester.tap(find.text('Rename'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Paint the walls');
      await tester.tap(find.text('Save'));
      await _settle(tester);
      expect(find.text('Paint the walls'), findsOneWidget);

      await openSectionMenu(tester, 0);
      await tester.tap(find.text('Move down'));
      await _settle(tester);
      expect(
        [for (final s in await sections.getForProject('p1')) s.title],
        ['Shelves', 'Paint the walls'],
      );
      expect(
        tester.getTopLeft(find.text('Shelves')).dy,
        lessThan(tester.getTopLeft(find.text('Paint the walls')).dy),
      );
    });

    testWidgets('deleting a section keeps its actions; Undo regroups them',
        (tester) async {
      await seed();
      await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
          env: env);
      await _settle(tester);

      await openSectionMenu(tester, 0);
      await tester.tap(find.text('Delete section'));
      await _settle(tester);

      expect(find.text('Paint'), findsNothing);
      expect(find.text('Buy paint'), findsOneWidget);
      expect(await sectionOf('i1'), isNull);
      expect(find.text('Section “Paint” deleted'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await _settle(tester);
      expect(find.text('Paint'), findsOneWidget);
      expect(await sectionOf('i1'), 's1');
      expect(await sectionOf('i2'), 's1');
    });
  });

  testWidgets('Add action dialog persists a new next action via the repo',
      (tester) async {
    await projects.upsert(_project());

    await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
        env: env);
    await _settle(tester);

    await tester.tap(find.text('Add action'));
    await tester.pumpAndSettle();

    expect(find.text('Add next action'), findsOneWidget);
    await tester.enterText(
        find.byType(TextField).last, 'Email the host provider');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    // FixedIdGenerator falls back to a `test-N` sequence; first id is test-1.
    final saved = await items.getById('test-1');
    expect(saved, isNotNull);
    expect(saved!.title, 'Email the host provider');
    expect(saved.status, ItemStatus.nextAction);
    expect(saved.projectId, 'p1');
    // Dialog dismissed; the new action now renders as a card in the list.
    expect(find.text('Add next action'), findsNothing);
    expect(find.text('Email the host provider'), findsOneWidget);
  });

  testWidgets('Enter in the Add action dialog adds like the Add button',
      (tester) async {
    await projects.upsert(_project());
    await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
        env: env);
    await _settle(tester);

    await tester.tap(find.text('Add action'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, ' Call the host ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('Add next action'), findsNothing);
    final saved = await items.getById('test-1');
    expect(saved?.title, 'Call the host');
    expect(saved?.projectId, 'p1');
    expect(find.text('Call the host'), findsOneWidget);

    // Blank input closes the dialog without adding, as Add does.
    await tester.tap(find.text('Add action'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '   ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Add next action'), findsNothing);
    expect(await items.getById('test-2'), isNull);
    expect(await items.getForProject('p1'), hasLength(1));
  });

  testWidgets(
    'references appear while deferred and completed lists stay collapsed',
    (tester) async {
      await projects.upsert(_project());
      await items.upsert(
        anItem(
          id: 'na',
          title: 'Buy domain',
          status: ItemStatus.nextAction,
          projectId: 'p1',
        ),
      );
      await items.upsert(
        anItem(
          id: 'ref',
          title: 'Hosting comparison doc',
          status: ItemStatus.reference,
          projectId: 'p1',
        ),
      );
      await items.upsert(
        anItem(
          id: 'sm',
          title: 'Maybe add a blog later',
          status: ItemStatus.someday,
          projectId: 'p1',
        ),
      );
      await items.upsert(
        anItem(
          id: 'done1',
          title: 'Picked a name',
          status: ItemStatus.done,
          projectId: 'p1',
          completedAt: DateTime(2026, 5, 13, 9),
        ),
      );

    await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
        env: env);
    await _settle(tester);

      expect(find.text('REFERENCE (1)'), findsOneWidget);
      expect(find.text('SOMEDAY (1)'), findsOneWidget);
      expect(find.text('COMPLETED (1)'), findsOneWidget);
      // The active next action is still visible without any interaction.
      expect(find.text('Buy domain'), findsOneWidget);
      // Collapsed bodies are not built.
      expect(find.text('Hosting comparison doc'), findsOneWidget);
      expect(find.text('Maybe add a blog later'), findsNothing);
      expect(find.text('Picked a name'), findsNothing);
    },
  );

  testWidgets('shows the two newest references with notes and can show all', (
    tester,
  ) async {
    await projects.upsert(_project());
    for (var day = 1; day <= 3; day++) {
      await items.upsert(
        anItem(
          title: 'Reference $day',
          notes: day == 3 ? '50 × 70 cm frame\nNail 156 cm above floor' : null,
          status: ItemStatus.reference,
          projectId: 'p1',
          createdAt: DateTime(2026, 5, day),
        ),
      );
    }

    await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'), env: env);
    await _settle(tester);
    // The references sit below the outcome, due date and actions.
    await tester.scrollUntilVisible(
      find.text('Reference 2'),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Reference 1'), findsNothing);
    expect(find.text('Reference 2'), findsOneWidget);
    expect(find.text('Reference 3'), findsOneWidget);
    expect(
      find.text('50 × 70 cm frame Nail 156 cm above floor'),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(find.text('Reference 3')).dy,
      lessThan(tester.getTopLeft(find.text('Reference 2')).dy),
    );

    await tester.ensureVisible(find.text('Show all 3 references'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show all 3 references'));
    await _settle(tester);
    expect(find.text('Reference 1'), findsOneWidget);

    await tester.ensureVisible(find.text('Show fewer references'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show fewer references'));
    await _settle(tester);
    expect(find.text('Reference 1'), findsNothing);
  });

  testWidgets(
    'adds a reference from an empty project and ignores blank or canceled drafts',
    (tester) async {
      await projects.upsert(_project());
      await pumpApp(
        tester,
        const ProjectDetailScreen(projectId: 'p1'),
        env: env,
      );
      await _settle(tester);

      final add = find.widgetWithText(TextButton, 'Add reference');
      await tester.ensureVisible(add);
      await tester.tap(add);
      await tester.pumpAndSettle();
      final dialog = find.byType(AlertDialog);
      final fields = find.descendant(
        of: dialog,
        matching: find.byType(TextField),
      );
      expect(
        find.descendant(of: dialog, matching: find.text('Launch website')),
        findsOneWidget,
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a title'), findsOneWidget);
      expect(await items.getForProject('p1'), isEmpty);

      await tester.enterText(fields.first, 'Draft reference');
      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pumpAndSettle();
      expect(await items.getForProject('p1'), isEmpty);

      await tester.tap(add);
      await tester.pumpAndSettle();
      await tester.enterText(fields.first, '  Wall measurements  ');
      await tester.enterText(fields.last, '  50 × 70 cm frame  ');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(dialog, findsNothing);
      final reference = (await items.getForProject('p1')).single;
      expect(reference.status, ItemStatus.reference);
      expect(reference.title, 'Wall measurements');
      expect(reference.notes, '50 × 70 cm frame');
      expect(find.text('Wall measurements'), findsOneWidget);
      expect(find.text('50 × 70 cm frame'), findsOneWidget);
    },
  );

  testWidgets(
      'completed items surface only via watchCompletedForProject section',
      (tester) async {
    await projects.upsert(_project());
    await items.upsert(anItem(
      id: 'na',
      title: 'Open work',
      status: ItemStatus.nextAction,
      projectId: 'p1',
    ));
    await items.upsert(anItem(
      id: 'done1',
      title: 'Registered the domain',
      status: ItemStatus.done,
      projectId: 'p1',
      completedAt: DateTime(2026, 5, 13, 9),
    ));

    await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
        env: env);
    await _settle(tester);

    expect(find.text('COMPLETED (1)'), findsOneWidget);
    expect(find.text('Registered the domain'), findsNothing);

    await tester.tap(find.text('COMPLETED (1)'));
    await _settle(tester);

    expect(find.text('Registered the domain'), findsOneWidget);
  });

  testWidgets('Add reference is available when no other secondary section is shown',
      (tester) async {
    await projects.upsert(_project());
    await items.upsert(anItem(
      id: 'na',
      title: 'Buy domain',
      status: ItemStatus.nextAction,
      projectId: 'p1',
    ));

    await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
        env: env);
    await _settle(tester);

    expect(find.text('REFERENCE'), findsOneWidget);
    expect(find.text('Add reference'), findsOneWidget);
    expect(find.textContaining('SOMEDAY'), findsNothing);
    expect(find.textContaining('SCHEDULED'), findsNothing);
    expect(find.textContaining('NEEDS CLARIFYING'), findsNothing);
    expect(find.textContaining('COMPLETED'), findsNothing);
  });

  testWidgets('AppBar has a single overflow menu with edit/status/delete',
      (tester) async {
    await projects.upsert(
        _project(title: 'A fairly long project outcome title'));
    await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
        env: env);
    await _settle(tester);

    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    expect(find.byIcon(Icons.delete_outline), findsNothing);
    expect(find.byIcon(Icons.flag_outlined), findsNothing);
    expect(find.byKey(const Key('project-menu')), findsOneWidget);

    await tester.tap(find.byKey(const Key('project-menu')));
    await tester.pumpAndSettle();
    expect(find.text('Edit project'), findsOneWidget);
    expect(find.text('Change status'), findsOneWidget);
    expect(find.text('Add existing actions'), findsOneWidget);
    final delete = tester.widget<Text>(find.text('Delete'));
    final scheme = Theme.of(tester.element(find.text('Delete'))).colorScheme;
    expect(delete.style?.color, scheme.error);
  });

  testWidgets('first open can file the intended same-named loose action',
      (tester) async {
    await projects.upsert(_project());
    await AreaRepository(env.db).upsert(const Area(id: 'school', name: 'School'));
    for (final id in ['school-action', 'other-action']) {
      await items.upsert(anItem(id: id, title: 'Review budget',
        status: ItemStatus.nextAction).copyWith(
          areaId: id == 'school-action' ? 'school' : null));
    }
    await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'), env: env);
    await _settle(tester);
    await tester.tap(find.byKey(const Key('project-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add existing actions'));
    await tester.pumpAndSettle();

    expect(find.text('Review budget · No area'), findsOneWidget);
    await tester.tap(find.text('Review budget · School'));
    await tester.pump();
    await tester.tap(find.text('Add 1'));
    await tester.pumpAndSettle();
    expect((await items.getById('school-action'))?.projectId, 'p1');
    expect((await items.getById('other-action'))?.projectId, isNull);
  });

  testWidgets('Change status opens a picker and applies the choice',
      (tester) async {
    await projects.upsert(_project());
    await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
        env: env);
    await _settle(tester);

    await tester.tap(find.byKey(const Key('project-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Change status'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('On hold'));
    await tester.pumpAndSettle();

    final saved = await projects.getById('p1');
    expect(saved!.status, ProjectStatus.onHold);
    expect(find.text('Project put on hold'), findsOneWidget);
    expect(find.byKey(const Key('project-status-banner')), findsOneWidget);

    // Undo restores the previous status and clears the banner.
    await tester.tap(find.text('Undo'));
    await _settle(tester);
    expect((await projects.getById('p1'))!.status, ProjectStatus.active);
    expect(find.byKey(const Key('project-status-banner')), findsNothing);
  });

  group('inactive status banner', () {
    const explanation =
        'Its actions are hidden from Do until the project is active again.';

    testWidgets('an active project shows no status banner', (tester) async {
      await projects.upsert(_project());
      await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
          env: env);
      await _settle(tester);

      expect(find.byKey(const Key('project-status-banner')), findsNothing);
      expect(find.text(explanation), findsNothing);
    });

    for (final (status, label) in [
      (ProjectStatus.onHold, 'On hold'),
      (ProjectStatus.someday, 'Someday'),
      (ProjectStatus.done, 'Done'),
      (ProjectStatus.dropped, 'Dropped'),
    ]) {
      testWidgets('names the $label status and explains hidden actions',
          (tester) async {
        await projects.upsert(_project(status: status));
        await items.upsert(anItem(
          id: 'a',
          title: 'Buy domain',
          status: ItemStatus.nextAction,
          projectId: 'p1',
        ));
        await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
            env: env);
        await _settle(tester);

        final banner = find.byKey(const Key('project-status-banner'));
        expect(banner, findsOneWidget);
        expect(
          find.descendant(of: banner, matching: find.text(label)),
          findsOneWidget,
        );
        expect(find.text(explanation), findsOneWidget);
        expect(find.text('Make active'), findsOneWidget);
        // The actions are still listed here even though Do hides them.
        expect(find.text('Buy domain'), findsOneWidget);
      });
    }

    testWidgets('Make active reactivates, with Undo back to the old status',
        (tester) async {
      await projects.upsert(_project(status: ProjectStatus.dropped));
      await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
          env: env);
      await _settle(tester);

      await tester.tap(find.text('Make active'));
      await _settle(tester);
      expect((await projects.getById('p1'))!.status, ProjectStatus.active);
      expect(find.byKey(const Key('project-status-banner')), findsNothing);
      expect(find.text('Project is active again'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await _settle(tester);
      expect((await projects.getById('p1'))!.status, ProjectStatus.dropped);
      expect(find.byKey(const Key('project-status-banner')), findsOneWidget);
    });

    testWidgets('fits a small phone at 3x German text', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await projects.upsert(_project(status: ProjectStatus.onHold));
      await pumpApp(
        tester,
        const ProjectDetailScreen(projectId: 'p1'),
        env: env,
        locale: const Locale('de'),
        textScaler: const TextScaler.linear(3),
      );
      await _settle(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Pausiert'), findsOneWidget);
      await tester.ensureVisible(find.text('Aktivieren'));
      await _settle(tester);
      expect(find.text('Aktivieren').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets(
      'completing the last step asks what is next; closing the project '
      'clears the Stalled banner', (tester) async {
    await projects.upsert(_project());
    await items.upsert(
      anItem(id: 'a', status: ItemStatus.nextAction, projectId: 'p1'),
    );
    await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'),
        env: env);
    await _settle(tester);

    await tester.tap(find.byType(CompleteCircle));
    await _settle(tester);
    await tester.pumpAndSettle();
    expect(find.text('What’s next for Launch website?'), findsOneWidget);

    await tester.tap(find.text('Mark project complete'));
    await _settle(tester);
    expect((await projects.getById('p1'))!.status, ProjectStatus.done);
    expect(find.textContaining('Stalled'), findsNothing);

    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  test('due-date picker range includes an overdue due date', () {
    final now = DateTime(2026, 5, 14, 9);
    final overdue = DateTime(2026, 1, 2);
    final r = projectDueDatePickerRange(now, overdue);
    expect(r.first.isAfter(r.initial), isFalse);
    expect(r.initial, overdue);

    final future = projectDueDatePickerRange(now, DateTime(2026, 6, 1));
    expect(future.first, now.subtract(const Duration(days: 1)));
    final none = projectDueDatePickerRange(now, null);
    expect(none.initial, now);
  });
}

void _auditFixTests() {
  late TestEnv env;
  late ProjectRepository projects;

  setUp(() async {
    env = await TestEnv.create(now: DateTime(2026, 5, 14, 9));
    projects = ProjectRepository(env.db);
  });
  tearDown(() => env.dispose());

  testWidgets('cancelling Delete closes only the dialog', (tester) async {
    await projects.upsert(_project());
    // The screen lives in a nested navigator, as in the desktop shell, so
    // popping with the screen's context would pop the page, not the dialog.
    await pumpApp(
      tester,
      Navigator(
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (_) => const ProjectDetailScreen(projectId: 'p1'),
        ),
      ),
      env: env,
    );
    await _settle(tester);
    await tester.tap(find.byKey(const Key('project-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Launch website'), findsWidgets);
    expect(await projects.getById('p1'), isNotNull);
  });

  testWidgets('the due date reads in the app language', (tester) async {
    final due = DateTime(2026, 6, 1);
    await projects.upsert(_project().copyWith(dueAt: due));
    await pumpApp(
      tester,
      const ProjectDetailScreen(projectId: 'p1'),
      env: env,
      locale: const Locale('de'),
    );
    await _settle(tester);
    expect(find.text(DateFormat.yMMMEd('de').format(due)), findsOneWidget);
  });
}
