// Issue #12 follow-ups: the Calendar filing's date card leads Add details,
// a project gets its name and due date when it's created from the inbox,
// and project setup shows a calm hint plus an always-visible due date.
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/process/process_inbox_screen.dart';
import 'package:cleartray/features/projects/project_detail_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _toProjectDialog(WidgetTester tester) async {
  for (final label in [
    'Yes — there is something to do',
    'No — keep clarifying',
    "No — it's on me",
    'No — this is a project',
  ]) {
    await _tap(tester, find.text(label));
  }
}

void main() {
  late TestEnv env;
  late ItemRepository items;
  late ProjectRepository projects;

  setUp(() async {
    env = await TestEnv.create(now: DateTime(2026, 5, 14, 9));
    items = ItemRepository(env.db, env.clock);
    projects = ProjectRepository(env.db);
  });
  tearDown(() => env.dispose());

  testWidgets('a Calendar filing shows its date, All day and length above '
      'Context, and no Just show up switch', (tester) async {
    await ContextRepository(env.db).upsert(
      const GtdContext(id: 'phone', name: '@phone', icon: 'phone', color: 0),
    );
    await items.upsert(anItem(id: 'a', title: 'Medical appointment'));
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    for (final label in [
      'Yes — there is something to do',
      'No — keep clarifying',
      "No — it's on me",
      'Yes — single next action',
      'On a specific day or time',
    ]) {
      await _tap(tester, find.text(label));
    }
    await _tap(tester, find.text('OK'));
    await _tap(tester, find.text('OK'));
    await _tap(tester, find.text("Doesn't repeat"));

    final date = find.byKey(const Key('process-calendar-date'));
    final allDay = find.byKey(const Key('process-all-day-switch'));
    final length = find.byKey(const Key('process-calendar-length'));
    final context = find.text('Context');
    for (final above in [date, allDay, length]) {
      expect(
        tester.getTopLeft(above).dy,
        lessThan(tester.getTopLeft(context).dy),
      );
    }
    expect(find.byKey(const Key('process-appointment-switch')), findsNothing);
  });

  testWidgets('a next action keeps Context first', (tester) async {
    await items.upsert(anItem(id: 'a', title: 'Draft slides'));
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    for (final label in [
      'Yes — there is something to do',
      'No — keep clarifying',
      "No — it's on me",
      'Yes — single next action',
      'Available now',
    ]) {
      await _tap(tester, find.text(label));
    }
    expect(
      tester.getTopLeft(find.text('Context')).dy,
      lessThan(
        tester.getTopLeft(find.byKey(const Key('process-availability'))).dy,
      ),
    );
  });

  testWidgets('New project takes a rewritten name and a due date', (
    tester,
  ) async {
    await items.upsert(anItem(id: 'a', title: 'presentation friday'));
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await _toProjectDialog(tester);

    await tester.enterText(
      find.byKey(const Key('new-project-name')),
      'Presentation delivered',
    );
    await _tap(tester, find.byKey(const Key('new-project-due')));
    await _tap(tester, find.byKey(const ValueKey('date-picker-day-22')));
    await _tap(tester, find.text('OK'));
    expect(find.text('Fri, May 22, 2026'), findsOneWidget);
    await _tap(tester, find.text('Create and continue'));

    final capture = (await items.getById('a'))!;
    expect(capture.status, ItemStatus.project);
    final project = (await projects.getById(capture.projectId!))!;
    expect(project.title, 'Presentation delivered');
    expect(project.dueAt, DateTime(2026, 5, 22));
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });

  testWidgets('New project can drop the captured date; a blank name blocks '
      'creating', (tester) async {
    await items.upsert(
      anItem(id: 'a', title: 'Offsite', dueAt: DateTime(2026, 6, 1)),
    );
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await _toProjectDialog(tester);

    expect(find.text('Mon, Jun 1, 2026'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('new-project-name')), '  ');
    await tester.pump();
    expect(
      tester
          .widget<TextButton>(
            find.widgetWithText(TextButton, 'Create and continue'),
          )
          .onPressed,
      isNull,
    );
    await tester.enterText(
      find.byKey(const Key('new-project-name')),
      'Offsite',
    );
    await _tap(tester, find.tooltip('Clear date'));
    await _tap(tester, find.text('Create and continue'));

    final capture = (await items.getById('a'))!;
    expect((await projects.getById(capture.projectId!))!.dueAt, isNull);
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });

  testWidgets('project setup shows a hint, not the Stalled warning', (
    tester,
  ) async {
    await projects.upsert(
      Project(
        id: 'p1',
        title: 'Prepare presentation',
        status: ProjectStatus.active,
        createdAt: env.clock.now(),
        updatedAt: env.clock.now(),
      ),
    );
    await pumpApp(
      tester,
      const ProjectDetailScreen(projectId: 'p1', inboxSetup: true),
      env: env,
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Add the first next action'), findsOneWidget);
    expect(find.textContaining('Stalled'), findsNothing);
  });

  testWidgets('the project due date is shown, set and cleared on the '
      'project screen', (tester) async {
    await projects.upsert(
      Project(
        id: 'p1',
        title: 'Prepare presentation',
        status: ProjectStatus.active,
        createdAt: env.clock.now(),
        updatedAt: env.clock.now(),
      ),
    );
    await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'), env: env);
    await tester.pumpAndSettle();
    final tile = find.byKey(const Key('project-due-tile'));
    expect(
      find.descendant(of: tile, matching: find.text('Not set')),
      findsOneWidget,
    );

    await _tap(tester, tile);
    await _tap(tester, find.byKey(const ValueKey('date-picker-day-22')));
    await _tap(tester, find.text('OK'));
    expect((await projects.getById('p1'))!.dueAt, DateTime(2026, 5, 22));
    expect(
      find.descendant(of: tile, matching: find.text('Fri, May 22, 2026')),
      findsOneWidget,
    );

    await _tap(
      tester,
      find.descendant(of: tile, matching: find.tooltip('Clear date')),
    );
    expect((await projects.getById('p1'))!.dueAt, isNull);
  });

  testWidgets('cancelling Edit project leaves no framework error', (
    tester,
  ) async {
    await projects.upsert(
      Project(
        id: 'p1',
        title: 'Prepare presentation',
        status: ProjectStatus.active,
        createdAt: env.clock.now(),
        updatedAt: env.clock.now(),
      ),
    );
    await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'), env: env);
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(const Key('project-menu')));
    await _tap(tester, find.text('Edit project'));
    await tester.tap(find.text('Cancel'));
    // Step through the sheet's exit animation frame by frame.
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
