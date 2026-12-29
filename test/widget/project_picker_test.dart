import 'dart:async';

import 'package:cleartray/application/providers.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/projects/project_picker.dart';
import 'package:cleartray/features/projects/projects_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  testWidgets('first open loads the current project and distinguishes Areas', (
    tester,
  ) async {
    final env = await TestEnv.create();
    addTearDown(env.dispose);
    final projects = StreamController<List<Project>>();
    addTearDown(projects.close);
    ProjectPick? picked;
    await pumpApp(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              picked = await showProjectPicker(context, currentId: 'held');
            },
            child: const Text('Pick project'),
          ),
        ),
      ),
      env: env,
      extraOverrides: [
        projectsProvider.overrideWith((_) => projects.stream),
        areasProvider.overrideWith(
          (_) => Stream.value(const [
            Area(id: 'home', name: 'Home'),
            Area(id: 'school', name: 'School'),
          ]),
        ),
      ],
    );
    await tester.tap(find.text('Pick project'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    Project project(
      String id,
      String title,
      ProjectStatus status, {
      String? area,
    }) => Project(
      id: id,
      title: title,
      status: status,
      areaId: area,
      createdAt: env.clock.now(),
      updatedAt: env.clock.now(),
    );
    projects.add([
      project('held', 'Lab redesign', ProjectStatus.onHold),
      project('other', 'Inactive', ProjectStatus.onHold),
      project('home-plan', 'Planning', ProjectStatus.active, area: 'home'),
      project('school-plan', 'Planning', ProjectStatus.active, area: 'school'),
      project('unfiled', 'Planning', ProjectStatus.active),
    ]);
    await tester.pumpAndSettle();
    expect(find.text('Inactive'), findsNothing);
    expect(
      tester
          .widget<ListTile>(
            find.widgetWithText(ListTile, 'Lab redesign · On hold'),
          )
          .selected,
      isTrue,
    );
    expect(find.text('Planning · Home'), findsOneWidget);
    expect(find.text('Planning · No area'), findsOneWidget);
    await tester.tap(find.text('Planning · School'));
    await tester.pumpAndSettle();
    expect((picked as ProjectPickId).id, 'school-plan');
  });

  group('projectPickerGroups', () {
    final ts = DateTime(2026, 12, 10);
    Project p(
      String id, {
      ProjectStatus status = ProjectStatus.active,
      String? area,
      String? outcome,
    }) => Project(
      id: id,
      title: id,
      status: status,
      areaId: area,
      outcome: outcome,
      createdAt: ts,
      updatedAt: ts,
    );
    const areas = [
      Area(id: 'home', name: 'Home'),
      Area(id: 'work', name: 'Work'),
    ];
    final choices = [
      p('held', status: ProjectStatus.onHold),
      p('a', area: 'home'),
      p('b', area: 'work'),
      p('c'),
      p('d', area: 'gone'),
      p('e', area: 'work'),
    ];
    String describe(ProjectPickerGroup g) =>
        '${g.kind.name}${g.areaName == null ? '' : ' ${g.areaName}'}: '
        '${g.projects.map((p) => p.id).join(',')}';

    test('current, then Recent, then by Area with the unfiled last', () {
      expect(
        projectPickerGroups(
          choices,
          areas,
          currentId: 'held',
          // Deleted or parked ids are skipped; at most three are shown.
          recentIds: ['missing', 'e', 'held', 'c', 'a', 'b'],
        ).map(describe),
        ['current: held', 'recent: e,c,a', 'area Work: b', 'unfiled: d'],
      );
    });

    test('Area groups follow the sort order; Recent stays most recent', () {
      final list = [
        p('zeta', area: 'work'),
        p('Alpha', area: 'work'),
        p('mid', area: 'work'),
        p('omega'),
        p('beta'),
      ];
      List<String> of(ProjectSortOrder sort) => [
        ...projectPickerGroups(
          list,
          areas,
          recentIds: ['mid', 'zeta'],
          sort: sort,
        ).map(describe),
      ];
      expect(of(ProjectSortOrder.name), [
        'recent: mid,zeta',
        'area Work: Alpha',
        'unfiled: beta,omega',
      ]);
      expect(of(ProjectSortOrder.recentlyChanged), [
        'recent: mid,zeta',
        'area Work: Alpha',
        'unfiled: omega,beta',
      ]);
    });

    test('a query lists its matches alone, Area names included', () {
      expect(projectPickerGroups(choices, areas, query: 'work').map(describe), [
        'matches: b,e',
      ]);
      expect(projectPickerGroups(choices, areas, query: 'zzz'), isEmpty);
    });

    test('a query also lists matching projects that are not active', () {
      Project titled(String id, String title, ProjectStatus status) => Project(
        id: id,
        title: title,
        status: status,
        createdAt: ts,
        updatedAt: ts,
      );
      final all = [
        titled('sale', 'Garage sale', ProjectStatus.done),
        titled('exact', 'Garage', ProjectStatus.dropped),
        titled('held', 'Garage door', ProjectStatus.onHold),
        titled('live', 'Garage shelves', ProjectStatus.active),
      ];
      final picks = [
        all[2], // The current project, already a choice.
        all[3],
      ];
      expect(
        projectPickerGroups(
          picks,
          areas,
          currentId: 'held',
          query: 'GARAGE',
          others: all,
        ).map(describe),
        // The exact title leads; the rest by status. Choices and active
        // projects are not repeated.
        ['matches: live,held', 'notActive: exact,sale'],
      );
      expect(
        projectPickerGroups(
          picks,
          areas,
          query: 'sale',
          others: all,
        ).map(describe),
        ['notActive: sale'],
      );
      // Without a query, only the choices.
      expect(projectPickerGroups(picks, areas, others: all).map(describe), [
        'unfiled: live',
      ]);
    });
  });

  group('Area of a project created for an item', () {
    late TestEnv env;
    setUp(() async {
      env = await TestEnv.create(idQueue: ['new-project']);
      final areas = AreaRepository(env.db);
      await areas.upsert(const Area(id: 'home', name: 'Home'));
      await areas.upsert(const Area(id: 'work', name: 'Work'));
    });
    tearDown(() => env.dispose());

    /// Opens "Move to project" for [item] and, in it, the new-project form.
    Future<void> openForm(WidgetTester tester, Item item) async {
      await ItemRepository(env.db, env.clock).upsert(item);
      await pumpApp(
        tester,
        Scaffold(
          body: Consumer(
            builder: (context, ref, _) => TextButton(
              onPressed: () => pickAndMoveToProject(context, ref, item),
              child: const Text('Move'),
            ),
          ),
        ),
        env: env,
      );
      await tester.tap(find.text('Move'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New project'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Project name'),
        'Paint the hallway',
      );
    }

    String? chosenArea(WidgetTester tester) => tester
        .state<FormFieldState<String?>>(
          find.byType(DropdownButtonFormField<String?>),
        )
        .value;

    /// Creates the project; returns the Areas of it and of the item in it.
    Future<(String?, String?)> create(WidgetTester tester) async {
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();
      final item = await ItemRepository(env.db, env.clock).getById('a');
      final project = await ProjectRepository(env.db).getById(item!.projectId!);
      await tester.pumpAndSettle(const Duration(seconds: 5));
      return (project!.areaId, item.areaId);
    }

    testWidgets("starts as the item's", (tester) async {
      await openForm(tester, anItem(id: 'a').copyWith(areaId: 'home'));
      expect(chosenArea(tester), 'home');
      expect(await create(tester), ('home', 'home'));
    });

    testWidgets('can be changed, leaving the item its own', (tester) async {
      await openForm(tester, anItem(id: 'a').copyWith(areaId: 'home'));
      await tester.tap(find.byType(DropdownButtonFormField<String?>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Work').last);
      await tester.pumpAndSettle();
      expect(await create(tester), ('work', 'home'));
    });

    testWidgets('stays unset for an item without one', (tester) async {
      await openForm(tester, anItem(id: 'a'));
      expect(chosenArea(tester), isNull);
      expect(await create(tester), (null, null));
    });

    testWidgets('an Area that is gone counts as none', (tester) async {
      await pumpApp(
        tester,
        Scaffold(
          body: Consumer(
            builder: (context, ref, _) {
              ref.watch(areasProvider);
              return TextButton(
                onPressed: () =>
                    showNewProjectSheet(context, ref, initialAreaId: 'gone'),
                child: const Text('New'),
              );
            },
          ),
        ),
        env: env,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('New'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(chosenArea(tester), isNull);
    });

    test('several items share one only when all have it', () {
      Item item(String? area) => anItem().copyWith(areaId: area);
      expect(sharedAreaId([item('home'), item('home')]), 'home');
      expect(sharedAreaId([item('home'), item('work')]), isNull);
      expect(sharedAreaId([item('home'), item(null)]), isNull);
      expect(sharedAreaId([item(null), item(null)]), isNull);
      expect(sharedAreaId(const []), isNull);
    });
  });

  group('find, Recent and create', () {
    late TestEnv env;
    setUp(() async => env = await TestEnv.create(idQueue: ['new-project']));
    tearDown(() => env.dispose());

    Future<void> seedMany() async {
      final repo = ProjectRepository(env.db);
      for (var i = 0; i < 10; i++) {
        await repo.upsert(
          Project(
            id: 'p$i',
            title: 'Project $i',
            outcome: i == 7 ? 'Garden is planted' : null,
            status: ProjectStatus.active,
            createdAt: env.clock.now(),
            updatedAt: env.clock.now(),
          ),
        );
      }
    }

    Future<Future<ProjectPick?> Function()> pumpPicker(
      WidgetTester tester,
    ) async {
      ProjectPick? picked;
      var done = false;
      await pumpApp(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                done = false;
                picked = await showProjectPicker(context);
                done = true;
              },
              child: const Text('Pick project'),
            ),
          ),
        ),
        env: env,
      );
      return () async {
        expect(done, isTrue);
        return picked;
      };
    }

    Future<void> open(WidgetTester tester) async {
      await tester.tap(find.text('Pick project'));
      await tester.pumpAndSettle();
    }

    final findField = find.byKey(const Key('project-picker-find'));

    testWidgets('a short list has no find field', (tester) async {
      await ProjectRepository(env.db).upsert(
        Project(
          id: 'only',
          title: 'Only one',
          status: ProjectStatus.active,
          createdAt: env.clock.now(),
          updatedAt: env.clock.now(),
        ),
      );
      await pumpPicker(tester);
      await tester.pumpAndSettle();
      await open(tester);
      expect(findField, findsNothing);
      expect(find.text('Only one'), findsOneWidget);
    });

    testWidgets('a long list finds by outcome and remembers recent picks', (
      tester,
    ) async {
      await seedMany();
      final result = await pumpPicker(tester);
      await tester.pumpAndSettle();
      await open(tester);
      // On a phone the keyboard stays down until the field is tapped.
      expect(findField, findsOneWidget);
      expect(tester.widget<TextField>(findField).focusNode!.hasFocus, isFalse);
      expect(find.text('Recent'), findsNothing);

      await tester.enterText(findField, 'garden');
      await tester.pumpAndSettle();
      expect(find.text('Project 7'), findsOneWidget);
      expect(find.text('Project 1'), findsNothing);
      expect(find.text('No project'), findsNothing);
      await tester.tap(find.text('Project 7'));
      await tester.pumpAndSettle();
      expect(((await result())! as ProjectPickId).id, 'p7');
      expect(env.prefs.getStringList('project_picker_recent_v1'), ['p7']);

      await open(tester);
      expect(find.text('Recent'), findsOneWidget);
      // Listed once, under Recent, right after "No project".
      expect(find.text('Project 7'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Project 7')).dy,
        lessThan(tester.getTopLeft(find.text('Project 0')).dy),
      );
    });

    testWidgets('no match offers to create the project with that name', (
      tester,
    ) async {
      await seedMany();
      final result = await pumpPicker(tester);
      await tester.pumpAndSettle();
      await open(tester);
      await tester.enterText(findField, 'Paint the fence');
      await tester.pumpAndSettle();
      expect(find.text('Create project "Paint the fence"'), findsOneWidget);
      await tester.tap(find.byKey(const Key('project-picker-create')));
      await tester.pumpAndSettle();
      // The new-project form opens with the name filled in.
      expect(find.widgetWithText(TextField, 'Paint the fence'), findsWidgets);
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();
      final pick = (await result())! as ProjectPickId;
      final created = await ProjectRepository(env.db).getById(pick.id);
      expect(created!.title, 'Paint the fence');
      expect(env.prefs.getStringList('project_picker_recent_v1'), [pick.id]);
    });

    testWidgets('a closed project of that name shows, not pickable', (
      tester,
    ) async {
      await seedMany();
      await ProjectRepository(env.db).upsert(
        Project(
          id: 'sale',
          title: 'Garage sale',
          status: ProjectStatus.done,
          createdAt: env.clock.now(),
          updatedAt: env.clock.now(),
        ),
      );
      final result = await pumpPicker(tester);
      await tester.pumpAndSettle();
      await open(tester);
      // Not offered without a query.
      expect(find.text('Garage sale'), findsNothing);

      await tester.enterText(findField, 'garage');
      await tester.pumpAndSettle();
      final row = find.byKey(const ValueKey('project-pick-inactive-sale'));
      expect(find.text('Not active'), findsOneWidget);
      expect(
        find.text('Make a project active to move items into it.'),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.text('Garage sale')),
        findsOneWidget,
      );
      // Worded as the Projects page's section heading.
      expect(
        find.descendant(of: row, matching: find.text('Completed')),
        findsOneWidget,
      );
      expect(tester.widget<ListTile>(row).enabled, isFalse);
      // The existing project is listed before the offer to create one.
      final create = find.byKey(const Key('project-picker-create'));
      expect(find.text('Create project "garage"'), findsOneWidget);
      expect(tester.getTopLeft(row).dy, lessThan(tester.getTopLeft(create).dy));

      // Tapping it does nothing; the sheet stays open.
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(findField, findsOneWidget);

      // Creating a new one is still offered.
      await tester.tap(create);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();
      final pick = (await result())! as ProjectPickId;
      expect(pick.id, isNot('sale'));
    });

    testWidgets('an active match keeps the closed ones below it', (
      tester,
    ) async {
      await seedMany();
      await ProjectRepository(env.db).upsert(
        Project(
          id: 'old',
          title: 'Project 3 archive',
          status: ProjectStatus.dropped,
          createdAt: env.clock.now(),
          updatedAt: env.clock.now(),
        ),
      );
      await pumpPicker(tester);
      await tester.pumpAndSettle();
      await open(tester);
      await tester.enterText(findField, 'project 3');
      await tester.pumpAndSettle();
      final row = find.byKey(const ValueKey('project-pick-inactive-old'));
      expect(find.text('Dropped'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Project 3')).dy,
        lessThan(tester.getTopLeft(row).dy),
      );
      expect(find.byKey(const Key('project-picker-create')), findsNothing);
    });

    testWidgets(
      'desktop focuses the field; Return picks the best match',
      (tester) async {
        await seedMany();
        final result = await pumpPicker(tester);
        await tester.pumpAndSettle();
        await open(tester);
        expect(tester.widget<TextField>(findField).focusNode!.hasFocus, isTrue);
        await tester.enterText(findField, 'project 3');
        await tester.pump();
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();
        expect(((await result())! as ProjectPickId).id, 'p3');
      },
      variant: const TargetPlatformVariant({TargetPlatform.macOS}),
    );
  });
}
