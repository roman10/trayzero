import 'package:cleartray/app/theme.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/project_section_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/complete_circle.dart';
import 'package:cleartray/features/common/item_row.dart';
import 'package:cleartray/features/projects/project_detail_screen.dart';
import 'package:cleartray/features/projects/project_slivers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

const _desktop = TargetPlatformVariant({TargetPlatform.macOS});
final _actionTitle = find.byKey(const Key('project-outline-action-title'));
final _actionSubmit = find.byKey(const Key('project-outline-action-submit'));
final _projectAdd = find.byKey(const Key('project-outline-add-action'));

void _window(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

const _wide = Size(1100, 900);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late TestEnv env;
  late ItemRepository items;
  late ProjectRepository projects;
  late ProjectSectionRepository sections;

  setUp(() async {
    env = await TestEnv.create(now: DateTime(2026, 5, 14, 9));
    items = ItemRepository(env.db, env.clock);
    projects = ProjectRepository(env.db);
    sections = ProjectSectionRepository(env.db);
  });
  tearDown(() => env.dispose());

  final ts = DateTime(2026, 5, 14, 9);

  Future<void> project({
    String id = 'p1',
    String title = 'Launch website',
    ProjectStatus status = ProjectStatus.active,
    String? outcome = 'Site is live and indexed',
    bool sequential = false,
    String? areaId,
    DateTime? dueAt,
    String? defaultContextId,
  }) async {
    await projects.upsert(
      Project(
        id: id,
        title: title,
        status: status,
        outcome: outcome,
        areaId: areaId,
        dueAt: dueAt,
        defaultContextId: defaultContextId,
        createdAt: ts,
        updatedAt: ts,
      ),
    );
    if (sequential) await projects.setSequential(id, true, ts);
  }

  Future<void> step(
    String id,
    String title, {
    ItemStatus status = ItemStatus.nextAction,
    String? sectionId,
    String? waitingOn,
    DateTime? dueAt,
    int minutes = 0,
  }) => items.upsert(
    anItem(
      id: id,
      title: title,
      status: status,
      projectId: 'p1',
      waitingOn: waitingOn,
      dueAt: dueAt,
      createdAt: ts.add(Duration(minutes: minutes)),
    ).copyWith(sectionId: sectionId),
  );

  Future<void> pump(
    WidgetTester tester, {
    ValueChanged<String>? onOpen,
    String? selected,
    Locale? locale,
    TextScaler? textScaler,
    ThemeData? theme,
  }) async {
    await pumpApp(
      tester,
      ProjectDetailScreen(
        projectId: 'p1',
        onOpenItem: onOpen,
        selectedItemId: selected,
      ),
      env: env,
      locale: locale,
      textScaler: textScaler,
      theme: theme,
    );
    await _settle(tester);
  }

  testWidgets(
    'the header shows the outcome, facts, progress and actions',
    (tester) async {
      _window(tester, _wide);
      await AreaRepository(env.db).upsert(
        const Area(id: 'work', name: 'Work'),
      );
      await project(
        sequential: true,
        areaId: 'work',
        dueAt: DateTime(2026, 6, 30),
      );
      await step('a', 'Draft copy');
      await step('b', 'Pick hosting', minutes: 1);
      await items.upsert(
        anItem(
          id: 'done1',
          title: 'Buy the domain',
          status: ItemStatus.done,
          projectId: 'p1',
        ).copyWith(completedAt: ts),
      );
      await pump(tester);

      expect(find.byKey(const Key('project-outline-header')), findsOneWidget);
      final outcome = tester.widget<TextField>(
        find.byKey(const Key('project-outline-outcome')),
      );
      expect(outcome.controller!.text, 'Site is live and indexed');
      expect(find.text('Outcome'), findsOneWidget);
      // Labelled above, so the outcome starts flush with the facts below.
      expect(
        tester.getTopLeft(find.text('Site is live and indexed')).dx,
        moreOrLessEquals(
          tester.getTopLeft(find.byKey(const Key('project-outline-status'))).dx,
          epsilon: 1,
        ),
      );
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Sequential'), findsOneWidget);
      expect(find.text('Work'), findsOneWidget);
      expect(find.text('Due Jun 30, 2026'), findsOneWidget);
      expect(find.text('1 of 3 done'), findsOneWidget);
      expect(find.text('Add action'), findsOneWidget);
      expect(find.text('Add section'), findsOneWidget);
      expect(find.byTooltip('Share a copy…'), findsOneWidget);
      // The card layout's controls and floating button are gone.
      expect(find.byKey(const Key('project-sequence-mode')), findsNothing);
      expect(find.byType(FloatingActionButton), findsNothing);
    },
    variant: _desktop,
  );

  testWidgets(
    'editing the outcome line saves it',
    (tester) async {
      _window(tester, _wide);
      await project();
      await pump(tester);

      await tester.enterText(
        find.byKey(const Key('project-outline-outcome')),
        'Live by June',
      );
      await _settle(tester);
      expect((await projects.getById('p1'))!.outcome, 'Live by June');
    },
    variant: _desktop,
  );

  testWidgets(
    'the status, mode and due pills change the project',
    (tester) async {
      _window(tester, _wide);
      await project(dueAt: DateTime(2026, 6, 30));
      await pump(tester);

      await tester.tap(find.byKey(const Key('project-outline-mode')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sequential').last);
      await tester.pumpAndSettle();
      expect((await projects.getById('p1'))!.sequential, isTrue);
      expect(find.text('Sequential'), findsOneWidget);

      await tester.tap(find.byKey(const Key('project-outline-status')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('On hold'));
      await _settle(tester);
      expect((await projects.getById('p1'))!.status, ProjectStatus.onHold);
      // The inactive notice stays.
      expect(find.byKey(const Key('project-status-banner')), findsOneWidget);

      await tester.tap(find.byTooltip('Clear date'));
      await _settle(tester);
      expect((await projects.getById('p1'))!.dueAt, isNull);
    },
    variant: _desktop,
  );

  group('step states', () {
    testWidgets(
      'a sequential project marks Next, Queued and Waiting on',
      (tester) async {
        _window(tester, _wide);
        await project(sequential: true);
        await step('a', 'Draft copy');
        await step('b', 'Pick hosting', minutes: 1);
        await step('c', 'Send brief', minutes: 2);
        await step(
          'w',
          'Logo files',
          status: ItemStatus.waiting,
          waitingOn: 'Priya',
          minutes: 3,
        );
        await step(
          'k',
          'Kickoff call',
          status: ItemStatus.calendar,
          dueAt: DateTime(2026, 5, 20, 10),
          minutes: 4,
        );
        await pump(tester);

        expect(find.text('Next'), findsOneWidget);
        expect(find.text('Queued'), findsNWidgets(2));
        expect(find.text('Waiting on Priya'), findsOneWidget);
        expect(find.textContaining('Wed 10:00'), findsOneWidget);
        // Order follows the project's own.
        double y(String t) => tester.getTopLeft(find.text(t)).dy;
        expect(y('Draft copy'), lessThan(y('Pick hosting')));
        expect(y('Send brief'), lessThan(y('Logo files')));
      },
      variant: _desktop,
    );

    testWidgets(
      'a waiting step that comes first blocks the steps behind it',
      (tester) async {
        _window(tester, _wide);
        await project(sequential: true);
        await step(
          'w',
          'Logo files',
          status: ItemStatus.waiting,
          waitingOn: 'Priya',
        );
        await step('a', 'Draft copy', minutes: 1);
        await pump(tester);

        expect(find.text('Waiting on Priya'), findsOneWidget);
        expect(find.text('Queued'), findsOneWidget);
        expect(find.text('Next'), findsNothing);
      },
      variant: _desktop,
    );

    testWidgets(
      'each section of a sequential project has its own Next step',
      (tester) async {
        _window(tester, _wide);
        await project(sequential: true);
        await sections.create('p1', 'Content', id: 's1');
        await sections.create('p1', 'Tech', id: 's2');
        await step('a', 'Loose end');
        await step('b', 'Write home page', sectionId: 's1', minutes: 1);
        await step('c', 'Write about page', sectionId: 's1', minutes: 2);
        await step('d', 'Set up DNS', sectionId: 's2', minutes: 3);
        await pump(tester);

        expect(find.text('Next'), findsNWidgets(3));
        expect(find.text('Queued'), findsOneWidget);
        // Headers carry their step counts.
        expect(
          find.text('Content  2', findRichText: true),
          findsOneWidget,
        );
        expect(find.text('Tech  1', findRichText: true), findsOneWidget);
      },
      variant: _desktop,
    );

    testWidgets(
      'a parallel project shows every next action as Next, waiting where it blocks',
      (tester) async {
        _window(tester, _wide);
        await project();
        await step('a', 'Draft copy');
        await step('b', 'Pick hosting', minutes: 1);
        await step(
          'w',
          'Logo files',
          status: ItemStatus.waiting,
          waitingOn: 'Priya',
          minutes: 2,
        );
        await step(
          'k',
          'Kickoff call',
          status: ItemStatus.calendar,
          dueAt: DateTime(2026, 5, 20, 10),
          minutes: 3,
        );
        await pump(tester);

        expect(find.text('Next'), findsNWidgets(2));
        expect(find.text('Queued'), findsNothing);
        expect(find.text('Waiting on Priya'), findsOneWidget);
        // Scheduled items stay collapsed, as on the card layout.
        expect(find.text('Kickoff call'), findsNothing);
        await tester.tap(find.byKey(const ValueKey('section-scheduled')));
        await tester.pumpAndSettle();
        expect(find.text('Kickoff call'), findsOneWidget);
        expect(find.textContaining('Wed 10:00'), findsOneWidget);
      },
      variant: _desktop,
    );
  });

  group('sections and reorder', () {
    Future<void> seed({bool sequential = false}) async {
      await project(sequential: sequential);
      await sections.create('p1', 'Paint', id: 's1');
      await sections.create('p1', 'Shelves', id: 's2');
      for (final (i, (title, section)) in [
        ('Loose end', null),
        ('Buy paint', 's1'),
        ('Paint walls', 's1'),
        ('Measure wall', 's2'),
      ].indexed) {
        await step('i$i', title, sectionId: section, minutes: i);
      }
    }

    testWidgets(
      'phases in the outline share the project and section menus',
      (tester) async {
        _window(tester, _wide);
        await seed();
        await pump(tester);
        await tester.tap(find.byKey(const Key('project-outline-mode')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Phases'));
        await _settle(tester);
        expect((await projects.getById('p1'))!.phased, isTrue);
        expect(find.text('Phase 1 of 2'), findsOneWidget);
        expect(find.text('Queued'), findsOneWidget);
        await tester.tap(find.byTooltip('Section options').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('One at a time'));
        await _settle(tester);
        expect(find.text('Queued'), findsNWidgets(2));
      },
      variant: _desktop,
    );

    testWidgets(
      'dragging across a header moves a step into that section',
      (tester) async {
        _window(tester, _wide);
        await seed(sequential: true);
        await pump(tester);

        // Rows: Loose end, Paint, Buy paint, Paint walls, Shelves, Measure.
        final list = tester.widget<ProjectStepsSliver>(
          find.byType(ProjectStepsSliver),
        );
        list.onReorderItem!(0, 4);
        await _settle(tester);

        expect((await items.getById('i0'))!.sectionId, 's2');
        expect(find.text('Next'), findsNWidgets(2));
      },
      variant: _desktop,
    );

    testWidgets(
      'every step has a drag handle that starts a reorder',
      (tester) async {
        _window(tester, _wide);
        await seed();
        await pump(tester);

        expect(find.byType(ReorderableDragStartListener), findsNWidgets(4));
        final handle = find.byType(ReorderableDragStartListener).at(1);
        await tester.timedDrag(
          handle,
          const Offset(0, 34 * 2),
          const Duration(milliseconds: 600),
        );
        await _settle(tester);
        // Dropped below "Paint walls": still in Paint, now after it.
        final order = [for (final i in await items.getForProject('p1')) i.id];
        expect(order.indexOf('i2'), lessThan(order.indexOf('i1')));
      },
      variant: _desktop,
    );

    testWidgets(
      'the section button adds inline at the end of its section',
      (tester) async {
        _window(tester, _wide);
        await seed();
        await pump(tester);

        final trigger = find.byTooltip('Add action to “Paint”');
        await tester.tap(trigger);
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);
        expect(
          tester.widget<TextField>(_actionTitle).focusNode!.hasFocus,
          isTrue,
        );
        expect(tester.widget<FilledButton>(_actionSubmit).onPressed, isNull);
        expect(
          tester.getTopLeft(_actionTitle).dy,
          greaterThan(tester.getBottomLeft(find.text('Paint walls')).dy),
        );
        expect(
          tester.getBottomLeft(_actionTitle).dy,
          lessThan(
            tester.getTopLeft(find.text('Shelves  1', findRichText: true)).dy,
          ),
        );

        await tester.enterText(_actionTitle, '  Buy rollers  ');
        await tester.pump();
        await tester.tap(_actionSubmit);
        await _settle(tester);

        final added = (await items.getForProject(
          'p1',
        )).firstWhere((i) => i.title == 'Buy rollers');
        expect(added.sectionId, 's1');
        expect(_actionTitle, findsNothing);
        final button = find.ancestor(
          of: trigger,
          matching: find.byType(IconButton),
        );
        expect(tester.widget<IconButton>(button).focusNode!.hasFocus, isTrue);
        expect(find.text('Buy rollers'), findsOneWidget);
      },
      variant: _desktop,
    );

    testWidgets('reordering across the composer only moves the step', (
      tester,
    ) async {
      _window(tester, _wide);
      await seed();
      await pump(tester);
      await tester.tap(find.byTooltip('Add action to “Paint”'));
      await tester.pumpAndSettle();
      await tester.enterText(_actionTitle, 'Unfinished draft');

      final list = tester.widget<ProjectStepsSliver>(
        find.byType(ProjectStepsSliver),
      );
      // Pick up the last step, after the composer, and drop it before
      // the other steps in Paint.
      list.onReorderItem!(6, 2);
      await _settle(tester);
      final moved = await items.getById('i3');
      expect(moved!.sectionId, 's1');
      expect(find.text('Unfinished draft'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }, variant: _desktop);

    testWidgets(
      'project add scrolls into view and supports Enter and Escape',
      (tester) async {
        _window(tester, const Size(1100, 520));
        await seed();
        for (var i = 0; i < 14; i++) {
          await step('loose-$i', 'Loose action $i', minutes: i + 10);
        }
        await pump(tester);

        await tester.tap(_projectAdd);
        await tester.pumpAndSettle();
        expect(_actionTitle.hitTestable(), findsOneWidget);
        await tester.enterText(_actionTitle, '  ');
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(_actionTitle, findsOneWidget);
        await tester.enterText(_actionTitle, 'Discard this');
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(_actionTitle, findsNothing);
        expect((await items.getForProject('p1')).length, 18);

        expect(_projectAdd.hitTestable(), findsOneWidget);
        expect(
          tester.widget<TextButton>(_projectAdd).focusNode!.hasFocus,
          isTrue,
        );
        await tester.tap(_projectAdd);
        await tester.pumpAndSettle();
        await tester.enterText(_actionTitle, 'Email the painter');
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await _settle(tester);
        final saved = (await items.getForProject(
          'p1',
        )).where((item) => item.title == 'Email the painter').single;
        expect(saved.status, ItemStatus.nextAction);
        expect(saved.sectionId, isNull);
        expect(find.text('Email the painter').hitTestable(), findsOneWidget);
        expect(_actionTitle, findsNothing);
      },
      variant: _desktop,
    );

    testWidgets('failed inline save keeps the draft available to retry', (
      tester,
    ) async {
      _window(tester, _wide);
      await project();
      await step('a', 'Draft copy');
      await env.db.customStatement('''
        CREATE TRIGGER fail_add BEFORE INSERT ON items
        BEGIN SELECT RAISE(ABORT, 'simulated write failure'); END
      ''');
      await pump(tester);
      await tester.tap(_projectAdd);
      await tester.pumpAndSettle();
      await tester.enterText(_actionTitle, 'Confirm the deadline');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await _settle(tester);

      final field = tester.widget<TextField>(_actionTitle);
      expect(field.controller!.text, 'Confirm the deadline');
      expect(field.decoration!.errorText, isNotNull);
      expect(await items.getForProject('p1'), hasLength(1));

      await env.db.customStatement('DROP TRIGGER fail_add');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await _settle(tester);
      expect(_actionTitle, findsNothing);
      expect(find.text('Confirm the deadline'), findsOneWidget);
      expect(await items.getForProject('p1'), hasLength(2));
    }, variant: _desktop);

    testWidgets('resizing through the card layout keeps the section draft', (
      tester,
    ) async {
      _window(tester, _wide);
      await seed();
      await pump(tester);
      await tester.tap(find.byTooltip('Add action to “Paint”'));
      await tester.pumpAndSettle();
      await tester.enterText(_actionTitle, 'Buy rollers');

      tester.view.physicalSize = const Size(380, 900);
      await tester.pumpAndSettle();
      expect(_actionTitle, findsNothing);
      expect(find.byType(FloatingActionButton), findsOneWidget);
      tester.view.physicalSize = _wide;
      await tester.pumpAndSettle();

      expect(
        tester.widget<TextField>(_actionTitle).controller!.text,
        'Buy rollers',
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await _settle(tester);
      final saved = (await items.getForProject('p1'))
          .where((item) => item.title == 'Buy rollers')
          .single;
      expect(saved.sectionId, 's1');
    }, variant: _desktop);

    testWidgets('another add button cannot move a draft to its section', (
      tester,
    ) async {
      _window(tester, _wide);
      await seed();
      await pump(tester);
      await tester.tap(find.byTooltip('Add action to “Paint”'));
      await tester.pumpAndSettle();
      await tester.enterText(_actionTitle, 'Buy rollers');
      await tester.pump();
      await tester.tap(find.byTooltip('Add action to “Shelves”'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await _settle(tester);

      final saved = (await items.getForProject('p1'))
          .where((item) => item.title == 'Buy rollers')
          .single;
      expect(saved.sectionId, 's1');
    }, variant: _desktop);

    testWidgets(
      'the section menu renames, moves and deletes',
      (tester) async {
        _window(tester, _wide);
        await seed();
        await pump(tester);

        await tester.tap(find.byTooltip('Section options').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Rename'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).last, 'Painting');
        await tester.tap(find.text('Save'));
        await _settle(tester);
        expect(
          [for (final s in await sections.getForProject('p1')) s.title],
          ['Painting', 'Shelves'],
        );

        await tester.tap(find.byTooltip('Section options').first);
        await tester.pumpAndSettle();
        expect(find.text('Move down'), findsOneWidget);
        expect(find.text('Move up'), findsNothing);
        await tester.tap(find.text('Move down'));
        await _settle(tester);
        expect(
          [for (final s in await sections.getForProject('p1')) s.title],
          ['Shelves', 'Painting'],
        );

        await tester.tap(find.byTooltip('Section options').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete section'));
        await _settle(tester);
        expect(
          [for (final s in await sections.getForProject('p1')) s.title],
          ['Painting'],
        );
      },
      variant: _desktop,
    );

    testWidgets(
      'Add section in the header adds a section',
      (tester) async {
        _window(tester, _wide);
        await project();
        await pump(tester);

        await tester.tap(find.byKey(const Key('project-outline-add-section')));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).last, 'Launch');
        await tester.tap(find.text('Add').last);
        await _settle(tester);
        expect(
          [for (final s in await sections.getForProject('p1')) s.title],
          ['Launch'],
        );
      },
      variant: _desktop,
    );
  });

  testWidgets(
    'completing a step removes it from the open steps and counts it done',
    (tester) async {
      _window(tester, _wide);
      await project(sequential: true);
      await step('a', 'Draft copy');
      await step('b', 'Pick hosting', minutes: 1);
      await pump(tester);
      expect(find.text('0 of 2 done'), findsOneWidget);

      await tester.tap(find.byType(CompleteCircle).first);
      await _settle(tester);
      await tester.pump(const Duration(seconds: 1));
      await _settle(tester);

      expect(find.text('Draft copy'), findsNothing);
      expect(find.text('1 of 2 done'), findsOneWidget);
      // Pick hosting is now the Next step.
      expect(find.text('Next'), findsOneWidget);
      expect(find.text('Queued'), findsNothing);
    },
    variant: _desktop,
  );

  group('reference', () {
    testWidgets(
      'shows compact rows with a hint, show all and Add reference',
      (tester) async {
        _window(tester, _wide);
        await project();
        await step('a', 'Draft copy');
        for (final (i, t) in ['Brand guideline', 'Old sitemap', 'Quotes'].indexed) {
          await items.upsert(
            anItem(
              id: 'r$i',
              title: t,
              status: ItemStatus.reference,
              projectId: 'p1',
              createdAt: ts.add(Duration(minutes: i)),
            ),
          );
        }
        await pump(tester);

        expect(find.text('Reference  3', findRichText: true), findsOneWidget);
        // The newest two, as on the card layout.
        expect(find.text('Quotes'), findsOneWidget);
        expect(find.text('Old sitemap'), findsOneWidget);
        expect(find.text('Brand guideline'), findsNothing);
        expect(find.text('Note'), findsNWidgets(2));
        expect(find.byIcon(Icons.description_outlined), findsNWidgets(2));

        await tester.tap(find.text('Show all 3 references'));
        await tester.pumpAndSettle();
        expect(find.text('Brand guideline'), findsOneWidget);
        await tester.tap(find.text('Show fewer references'));
        await tester.pumpAndSettle();
        expect(find.text('Brand guideline'), findsNothing);

        await tester.tap(find.text('Add reference'));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
      },
      variant: _desktop,
    );

    testWidgets(
      'a reference item opens like a step',
      (tester) async {
        _window(tester, _wide);
        await project();
        await items.upsert(
          anItem(
            id: 'r0',
            title: 'Brand guideline',
            status: ItemStatus.reference,
            projectId: 'p1',
          ),
        );
        final opened = <String>[];
        await pump(tester, onOpen: opened.add);

        await tester.tap(find.text('Brand guideline'));
        expect(opened, ['r0']);
      },
      variant: _desktop,
    );
  });

  testWidgets(
    'completed steps stay in a collapsed group',
    (tester) async {
      _window(tester, _wide);
      await project();
      await step('a', 'Draft copy');
      await items.upsert(
        anItem(
          id: 'd',
          title: 'Buy the domain',
          status: ItemStatus.done,
          projectId: 'p1',
        ).copyWith(completedAt: ts),
      );
      await pump(tester);

      expect(find.text('Completed  1', findRichText: true), findsOneWidget);
      expect(find.text('Buy the domain'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('section-completed')));
      await tester.pumpAndSettle();
      expect(find.text('Buy the domain'), findsOneWidget);
    },
    variant: _desktop,
  );

  group('a project with no next action', () {
    testWidgets(
      'asks for one inline and takes it',
      (tester) async {
        _window(tester, _wide);
        await project();
        await pump(tester);

        expect(find.text('No next action defined'), findsOneWidget);
        expect(find.text('What is the very next physical step?'), findsOneWidget);
        // The box says it, so the stalled banner does not repeat it.
        expect(find.textContaining('Stalled'), findsNothing);

        await tester.enterText(
          find.byKey(const Key('project-first-action-field')),
          'Email Sara the timeline',
        );
        await tester.tap(find.byKey(const Key('project-first-action-add')));
        await _settle(tester);

        expect(find.text('No next action defined'), findsNothing);
        expect(find.text('Email Sara the timeline'), findsOneWidget);
        final saved = await items.getForProject('p1');
        expect(saved.single.status, ItemStatus.nextAction);
        expect(saved.single.projectId, 'p1');
      },
      variant: _desktop,
    );

    testWidgets(
      'both fields take the default context, or a typed one',
      (tester) async {
        _window(tester, _wide);
        for (final id in ['errands', 'phone']) {
          await ContextRepository(env.db).upsert(
            GtdContext(id: id, name: '@$id', icon: 'label', color: 1),
          );
        }
        await project(defaultContextId: 'errands');
        await sections.create('p1', 'Shopping', id: 's1');
        await pump(tester);

        await tester.enterText(
          find.byKey(const Key('project-first-action-field')),
          'Call the decorator @phone',
        );
        await tester.pump();
        expect(find.byKey(const Key('typed-context')), findsOneWidget);
        await tester.tap(find.byKey(const Key('project-first-action-add')));
        await _settle(tester);

        await tester.tap(find.byTooltip('Add action to “Shopping”'));
        await _settle(tester);
        await tester.enterText(_actionTitle, 'Buy masking tape');
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await _settle(tester);

        expect(
          {
            for (final i in await items.getForProject('p1'))
              i.title: (i.contextId, i.sectionId),
          },
          {
            'Call the decorator': ('phone', null),
            'Buy masking tape': ('errands', 's1'),
          },
        );
      },
      variant: _desktop,
    );

    testWidgets(
      'Enter in the field adds it',
      (tester) async {
        _window(tester, _wide);
        await project();
        await pump(tester);

        await tester.enterText(
          find.byKey(const Key('project-first-action-field')),
          'Call the printer',
        );
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await _settle(tester);
        expect((await items.getForProject('p1')).single.title, 'Call the printer');
      },
      variant: _desktop,
    );

    testWidgets(
      'waiting-only keeps its calm notice next to the prompt',
      (tester) async {
        _window(tester, _wide);
        await project();
        await step(
          'w',
          'Logo files',
          status: ItemStatus.waiting,
          waitingOn: 'Priya',
        );
        await pump(tester);

        expect(find.textContaining('moving through waiting or scheduled'),
            findsOneWidget);
        expect(find.text('No next action defined'), findsOneWidget);
        expect(find.textContaining('Stalled'), findsNothing);
      },
      variant: _desktop,
    );
  });

  group('beside the inspector', () {
    testWidgets(
      'tapping a step opens it, and the open one is highlighted',
      (tester) async {
        _window(tester, _wide);
        await project();
        await step('a', 'Draft copy');
        await step('b', 'Pick hosting', minutes: 1);
        final opened = <String>[];
        await pump(tester, onOpen: opened.add, selected: 'a');

        await tester.tap(find.text('Pick hosting'));
        expect(opened, ['b']);
        // The open row does not reopen itself.
        await tester.tap(find.text('Draft copy'));
        expect(opened, ['b']);
        final open = tester.widget<ItemRow>(find.byKey(const ValueKey('row-a')));
        expect(open.highlighted, isTrue);
        final other = tester.widget<ItemRow>(find.byKey(const ValueKey('row-b')));
        expect(other.highlighted, isFalse);
      },
      variant: _desktop,
    );
  });

  group('layout', () {
    testWidgets(
      'a narrow desktop window keeps the card layout and the add button',
      (tester) async {
        _window(tester, const Size(380, 900));
        await project();
        await step('a', 'Draft copy');
        await pump(tester);

        expect(find.byKey(const Key('project-outline-header')), findsNothing);
        expect(find.byKey(const Key('project-sequence-mode')), findsOneWidget);
        expect(find.byType(FloatingActionButton), findsOneWidget);
      },
      variant: _desktop,
    );

    testWidgets(
      'mobile uses the card layout and Add action dialog even in a wide pane',
      (tester) async {
        _window(tester, const Size(1100, 900));
        await project();
        await step('a', 'Draft copy');
        await pump(tester);

        expect(find.byKey(const Key('project-outline-header')), findsNothing);
        expect(find.byKey(const Key('project-sequence-mode')), findsOneWidget);
        expect(find.byType(ItemRow), findsNothing);
        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(_actionTitle, findsNothing);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
      }),
    );

    for (final (name, locale, title, section, who) in [
      (
        'German',
        const Locale('de'),
        'Donaudampfschifffahrtsgesellschaftskapitän begrüßen und Unterlagen vorbereiten',
        'Bundesausbildungsförderungsgesetzabschnitt',
        'Rechtsanwaltskanzlei Müller-Lüdenscheidt',
      ),
      (
        'Russian',
        const Locale('ru'),
        'Согласовать окончательную редакцию договора с юридическим отделом',
        'Подготовительные мероприятия и согласование',
        'Общество с ограниченной ответственностью «Ромашка»',
      ),
    ]) {
      testWidgets(
        'long $name text at a large text size does not overflow',
        (tester) async {
          _window(tester, const Size(1000, 1000));
          await project(
            sequential: true,
            outcome: '$title $title',
            dueAt: DateTime(2026, 6, 30),
          );
          await sections.create('p1', section, id: 's1');
          await step('a', title, sectionId: 's1');
          await step('b', title, sectionId: 's1', minutes: 1);
          await step(
            'w',
            title,
            status: ItemStatus.waiting,
            waitingOn: who,
            minutes: 2,
          );
          await pump(
            tester,
            locale: locale,
            textScaler: const TextScaler.linear(1.6),
          );

          expect(tester.takeException(), isNull);
          expect(find.byKey(const Key('project-outline-header')), findsOneWidget);
        },
        variant: _desktop,
      );
    }

    testWidgets(
      'the header keeps its actions on the facts\' line while both fit',
      (tester) async {
        double rise() {
          double y(String key) => tester.getCenter(find.byKey(Key(key))).dy;
          return y('project-outline-add-action') - y('project-outline-status');
        }

        // No steps, so no progress bar: the facts are the short pills.
        await project();
        _window(tester, const Size(900, 800));
        // The test font is wide: small text lets both fit below 980.
        await pump(tester, textScaler: const TextScaler.linear(0.8));
        expect(rise(), moreOrLessEquals(0, epsilon: 2));
        // Too narrow for both: the actions take the next line.
        _window(tester, const Size(560, 800));
        await _settle(tester);
        expect(rise(), greaterThan(20));
        expect(tester.takeException(), isNull);
      },
      variant: _desktop,
    );

    testWidgets(
      'renders in the dark theme',
      (tester) async {
        _window(tester, _wide);
        await project();
        await step('a', 'Draft copy');
        await pump(tester, theme: AppTheme.dark());
        expect(tester.takeException(), isNull);
        expect(find.text('Draft copy'), findsOneWidget);
      },
      variant: _desktop,
    );
  });
}
