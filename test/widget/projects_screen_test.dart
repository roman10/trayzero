import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/projects/projects_screen.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/harness.dart';

Project _project(String id, String title, ProjectStatus status) {
  final ts = DateTime(2026, 5, 14, 9);
  return Project(
    id: id,
    title: title,
    status: status,
    createdAt: ts,
    updatedAt: ts,
  );
}

void main() {
  late TestEnv env;
  late ProjectRepository projects;

  setUp(() async {
    env = await TestEnv.create();
    projects = ProjectRepository(env.db);
  });
  tearDown(() => env.dispose());

  testWidgets('dropped projects get their own section after Completed', (
    tester,
  ) async {
    await projects.upsert(_project('a', 'Launch site', ProjectStatus.active));
    await projects.upsert(_project('d', 'Old launch', ProjectStatus.done));
    await projects.upsert(_project('x', 'Podcast idea', ProjectStatus.dropped));

    await pumpApp(tester, const ProjectsScreen(), env: env);
    await tester.pumpAndSettle();

    expect(find.text('DROPPED'), findsOneWidget);
    // Folded until unfolded.
    expect(find.text('Podcast idea'), findsNothing);
    await tester.tap(find.text('DROPPED'));
    await tester.pumpAndSettle();
    expect(find.text('Podcast idea'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('COMPLETED')).dy,
      lessThan(tester.getTopLeft(find.text('DROPPED')).dy),
    );
  });

  testWidgets('only dropped projects list them instead of a blank screen', (
    tester,
  ) async {
    await projects.upsert(_project('x', 'Podcast idea', ProjectStatus.dropped));

    await pumpApp(tester, const ProjectsScreen(), env: env);
    await tester.pumpAndSettle();

    expect(find.text('DROPPED'), findsOneWidget);
    await tester.tap(find.text('DROPPED'));
    await tester.pumpAndSettle();
    expect(find.text('Podcast idea'), findsOneWidget);
  });

  testWidgets('a dropped project opens its detail screen', (tester) async {
    await projects.upsert(_project('x', 'Podcast idea', ProjectStatus.dropped));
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
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('DROPPED'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Podcast idea'));
    await tester.pumpAndSettle();

    expect(find.text('project x'), findsOneWidget);
  });
}
