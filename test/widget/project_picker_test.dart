import 'dart:async';

import 'package:cleartray/application/providers.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/projects/project_picker.dart';
import 'package:cleartray/features/projects/projects_controller.dart';
import 'package:flutter/material.dart';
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
