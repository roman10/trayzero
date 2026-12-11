import 'dart:ui' show Tristate;

import 'package:cleartray/app/theme.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/page_find_field.dart';
import 'package:cleartray/features/projects/projects_list_row.dart';
import 'package:cleartray/features/projects/projects_screen.dart';
import 'package:cleartray/features/projects/projects_table_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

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
    String? areaId,
  }) => projects.upsert(
    Project(
      id: id,
      title: title,
      status: status,
      outcome: outcome,
      areaId: areaId,
      createdAt: ts,
      updatedAt: ts,
    ),
  );

  Future<void> seed() async {
    await AreaRepository(env.db).upsert(const Area(id: 'home', name: 'Home'));
    await project('kitchen', 'Kitchen remodel', areaId: 'home');
    await project('taxes', 'Taxes', outcome: 'Return filed for the kitchen');
    await project('stall', 'Plan offsite');
    await project('wait', 'Renew passport');
    await project('held', 'Garage clear-out', status: ProjectStatus.onHold);
    await project('done', 'Old kitchen quote', status: ProjectStatus.done);
    await project('gone', 'Podcast idea', status: ProjectStatus.dropped);
    for (final (id, projectId) in [('k1', 'kitchen'), ('k2', 'kitchen')]) {
      await items.upsert(
        anItem(
          id: id,
          title: 'Step $id',
          status: ItemStatus.nextAction,
          projectId: projectId,
        ),
      );
    }
    await items.upsert(
      anItem(
        id: 't1',
        title: 'Gather receipts',
        status: ItemStatus.nextAction,
        projectId: 'taxes',
      ),
    );
    await items.upsert(
      anItem(
        id: 'w1',
        title: 'Passport office reply',
        status: ItemStatus.waiting,
        projectId: 'wait',
        waitingOn: 'Passport office',
      ),
    );
  }

  Future<void> pumpScreen(
    WidgetTester tester, {
    String? selectedProjectId,
    ThemeData? theme,
  }) async {
    await pumpApp(
      tester,
      ProjectsScreen(selectedProjectId: selectedProjectId),
      env: env,
      theme: theme,
    );
    await tester.pumpAndSettle();
  }

  final findField = find.byKey(const Key('projects-find'));

  group('phone', () {
    testWidgets('rows are one line with a quiet count or a need', (
      tester,
    ) async {
      await seed();
      await pumpScreen(tester);

      expect(find.byType(ProjectListRow), findsNWidgets(4));
      for (final row in tester.widgetList<ProjectListRow>(
        find.byType(ProjectListRow),
      )) {
        final height = tester.getSize(find.byWidget(row)).height;
        expect(height, inInclusiveRange(44, 56));
      }
      Finder inRow(String title, Finder finder) => find.descendant(
        of: find.ancestor(
          of: find.text(title),
          matching: find.byType(ProjectListRow),
        ),
        matching: finder,
      );
      expect(inRow('Kitchen remodel', find.text('2 next')), findsOneWidget);
      expect(
        inRow('Plan offsite', find.text('No next action')),
        findsOneWidget,
      );
      expect(
        inRow('Renew passport', find.byIcon(Icons.hourglass_bottom_rounded)),
        findsOneWidget,
      );
      // The outcome is on the project's page, not the row.
      expect(find.text('Return filed for the kitchen'), findsNothing);
      // The title stays on one line.
      expect(tester.widget<Text>(find.text('Kitchen remodel')).maxLines, 1);
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('a long title takes the room a short count leaves '
          '(text ×$scale)', (tester) async {
        await project(
          'long',
          'Crème brûlée workshop for the whole team before the holidays',
        );
        await items.upsert(
          anItem(
            id: 'l1',
            title: 'Book the room',
            status: ItemStatus.nextAction,
            projectId: 'long',
          ),
        );
        await pumpApp(
          tester,
          const ProjectsScreen(),
          env: env,
          textScaler: TextScaler.linear(scale),
        );
        await tester.pumpAndSettle();
        final row = find.byType(ProjectListRow);
        final title = find.textContaining('Crème brûlée');
        expect(find.text('1 next'), findsOneWidget);
        expect(
          tester.getSize(title).width,
          greaterThan(tester.getSize(row).width / 2),
        );
        // The count keeps its natural width.
        expect(
          tester.getSize(find.text('1 next')).width,
          lessThan(tester.getSize(row).width * 0.4),
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('at accessibility text sizes the count goes under a '
        'two-line title', (tester) async {
      await project('stalled', 'Organise the spring volunteer weekend');
      await pumpApp(
        tester,
        const ProjectsScreen(),
        env: env,
        textScaler: const TextScaler.linear(3.1),
      );
      await tester.pumpAndSettle();
      final title = find.textContaining('Organise the spring');
      final note = find.text('No next action');
      expect(tester.widget<Text>(title).maxLines, 2);
      // Under the title, at its start, rather than squeezed beside it.
      expect(
        tester.getTopLeft(note).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(title).dy),
      );
      expect(tester.getTopLeft(note).dx, tester.getTopLeft(title).dx);
      expect(tester.takeException(), isNull);
    });

    testWidgets('history sections fold, and the choice outlives the page', (
      tester,
    ) async {
      await seed();
      await pumpScreen(tester);

      for (final label in ['ON HOLD', 'COMPLETED', 'DROPPED']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('Garage clear-out'), findsNothing);
      expect(find.text('Old kitchen quote'), findsNothing);
      final semantics = tester.getSemantics(
        find.byKey(const Key('projects-fold-completed')),
      );
      expect(semantics.flagsCollection.isExpanded, Tristate.isFalse);

      await tester.tap(find.text('COMPLETED'));
      await tester.pumpAndSettle();
      expect(find.text('Old kitchen quote'), findsOneWidget);
      expect(find.text('Garage clear-out'), findsNothing);
      expect(env.prefs.getStringList('projects_open_sections_v1'), [
        'completed',
      ]);

      // A new page (as after a restart) keeps Completed open.
      await tester.pumpWidget(const SizedBox());
      await pumpScreen(tester);
      expect(find.text('Old kitchen quote'), findsOneWidget);

      await tester.tap(find.text('COMPLETED'));
      await tester.pumpAndSettle();
      expect(find.text('Old kitchen quote'), findsNothing);
      expect(env.prefs.getStringList('projects_open_sections_v1'), isEmpty);
    });

    testWidgets('an open project in a folded section is unfolded for it', (
      tester,
    ) async {
      await seed();
      await pumpScreen(tester, selectedProjectId: 'gone');

      expect(find.text('Podcast idea'), findsOneWidget);
      // Only for this page: nothing is saved.
      expect(env.prefs.getStringList('projects_open_sections_v1'), isNull);
      // Folding it again is the user's call.
      await tester.tap(find.text('DROPPED'));
      await tester.pumpAndSettle();
      expect(find.text('Podcast idea'), findsNothing);
    });

    testWidgets('find matches title, outcome and Area across every status', (
      tester,
    ) async {
      await seed();
      await pumpScreen(tester);

      await tester.enterText(findField, 'kitchen');
      await tester.pumpAndSettle();
      // Folded sections are searched too; closed projects name their status.
      expect(find.text('Kitchen remodel'), findsOneWidget);
      expect(find.text('Taxes'), findsOneWidget);
      expect(find.text('Old kitchen quote'), findsOneWidget);
      // In the words of its section heading, not the status menu's "Done".
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Done'), findsNothing);
      expect(find.text('Plan offsite'), findsNothing);
      expect(find.text('COMPLETED'), findsNothing);
      // Best match first: a title match before an outcome match.
      expect(
        tester.getTopLeft(find.text('Kitchen remodel')).dy,
        lessThan(tester.getTopLeft(find.text('Taxes')).dy),
      );

      await tester.enterText(findField, 'home');
      await tester.pumpAndSettle();
      expect(find.text('Kitchen remodel'), findsOneWidget);
      expect(find.byType(ProjectListRow), findsOneWidget);

      await tester.enterText(findField, 'zebra');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('projects-find-empty')), findsOneWidget);
      expect(find.text('No matches for "zebra"'), findsOneWidget);

      await tester.tap(find.byKey(const Key('projects-find-clear')));
      await tester.pumpAndSettle();
      expect(find.text('Plan offsite'), findsOneWidget);
      expect(find.text('COMPLETED'), findsOneWidget);
      expect(find.text('Old kitchen quote'), findsNothing);
    });

    testWidgets('dark theme and German keep rows on one line', (tester) async {
      await seed();
      await pumpApp(
        tester,
        const ProjectsScreen(),
        env: env,
        theme: AppTheme.dark(),
        locale: const Locale('de'),
      );
      await tester.pumpAndSettle();
      expect(find.text('2 Schritte'), findsOneWidget);
      expect(find.text('Ohne nächsten Schritt'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('desktop', () {
    const desktop = TargetPlatformVariant({TargetPlatform.macOS});

    void wide(WidgetTester tester) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1400, 1000);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    testWidgets('the table folds history and finds in every section', (
      tester,
    ) async {
      wide(tester);
      await seed();
      await pumpScreen(tester);

      expect(find.textContaining('Old kitchen quote'), findsNothing);
      await tester.tap(find.byKey(const Key('projects-fold-completed')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Old kitchen quote'), findsOneWidget);
      await tester.tap(find.byKey(const Key('projects-fold-completed')));
      await tester.pumpAndSettle();

      await tester.enterText(findField, 'kitchen');
      await tester.pumpAndSettle();
      expect(find.textContaining('Old kitchen quote'), findsOneWidget);
      // The status shows in the Next action column, worded as its section.
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Done'), findsNothing);
      expect(find.textContaining('Plan offsite'), findsNothing);
    }, variant: desktop);

    testWidgets('Esc clears the text, then leaves the field', (tester) async {
      wide(tester);
      await seed();
      await pumpScreen(tester);

      await tester.tap(findField);
      await tester.enterText(findField, 'kitchen');
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(findField).controller!.text, isEmpty);
      final focus = tester.widget<TextField>(findField).focusNode!;
      expect(focus.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(focus.hasFocus, isFalse);
    }, variant: desktop);

    testWidgets('⌘F focuses the page find field and selects its text', (
      tester,
    ) async {
      wide(tester);
      await seed();
      await pumpScreen(tester);
      final field = tester.widget<TextField>(findField);
      field.controller!.text = 'tax';
      await tester.pumpAndSettle();

      expect(focusPageFindField(), isTrue);
      await tester.pump();
      expect(field.focusNode!.hasFocus, isTrue);
      expect(field.controller!.selection.extentOffset, 3);
      expect(field.controller!.selection.baseOffset, 0);

      await tester.pumpWidget(const SizedBox());
      expect(focusPageFindField(), isFalse);
    }, variant: desktop);

    testWidgets('finding within the No next action filter', (tester) async {
      wide(tester);
      await seed();
      await pumpScreen(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(ProjectsScreen)),
      );
      container.read(projectsTableProvider.notifier).setFilter(true);
      await tester.pumpAndSettle();

      await tester.enterText(findField, 'plan');
      await tester.pumpAndSettle();
      expect(find.textContaining('Plan offsite'), findsOneWidget);

      await tester.enterText(findField, 'kitchen');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('projects-find-empty')), findsOneWidget);
      await tester.tap(find.text('Show all projects'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Kitchen remodel'), findsOneWidget);
    }, variant: desktop);
  });
}
