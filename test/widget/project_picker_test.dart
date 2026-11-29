import 'dart:async';

import 'package:cleartray/application/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/projects/project_picker.dart';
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
}
