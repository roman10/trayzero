import 'dart:ui' show Tristate;

import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/projects/projects_controller.dart';
import 'package:cleartray/features/projects/projects_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  late TestEnv env;
  late ProjectRepository projects;

  setUp(() async {
    env = await TestEnv.create();
    projects = ProjectRepository(env.db);
  });
  tearDown(() => env.dispose());

  final ts = DateTime(2026, 5, 14, 9);

  /// [age] in days since the last change: 0 is the most recent.
  Future<void> project(
    String id,
    String title, {
    int age = 0,
    String? areaId,
    ProjectStatus status = ProjectStatus.active,
  }) => projects.upsert(
    Project(
      id: id,
      title: title,
      status: status,
      areaId: areaId,
      createdAt: ts,
      updatedAt: ts.subtract(Duration(days: age)),
    ),
  );

  /// Home holds three projects whose names and recency disagree; one more
  /// is unfiled.
  Future<void> seed() async {
    await AreaRepository(env.db).upsert(const Area(id: 'home', name: 'Home'));
    await project('paint', 'paint the fence', areaId: 'home', age: 0);
    await project('bike', 'Bike repair', areaId: 'home', age: 1);
    await project('eaves', 'Éaves cleaning', areaId: 'home', age: 2);
    await project('taxes', 'Taxes', age: 3);
  }

  Future<void> pumpScreen(
    WidgetTester tester, {
    String? selectedProjectId,
  }) async {
    await pumpApp(
      tester,
      ProjectsScreen(selectedProjectId: selectedProjectId),
      env: env,
    );
    await tester.pumpAndSettle();
  }

  /// The listed titles among [titles], top to bottom.
  List<String> order(WidgetTester tester, List<String> titles) {
    final shown = [
      for (final title in titles)
        if (find.textContaining(title).evaluate().isNotEmpty) title,
    ];
    return shown..sort(
      (a, b) => tester
          .getTopLeft(find.textContaining(a).first)
          .dy
          .compareTo(tester.getTopLeft(find.textContaining(b).first).dy),
    );
  }

  const home = ['Bike repair', 'Éaves cleaning', 'paint the fence'];
  final sortButton = find.byKey(const Key('projects-sort'));
  final homeHeading = find.byKey(const Key('projects-area-home'));
  final unfiledHeading = find.byKey(const Key('projects-area-$unfiledFoldKey'));

  Future<void> chooseSort(WidgetTester tester, String choice) async {
    await tester.tap(sortButton);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('projects-sort-$choice')));
    await tester.pumpAndSettle();
  }

  group('phone', () {
    testWidgets('sorts by name until Recently changed is chosen, and keeps '
        'the choice', (tester) async {
      await seed();
      await pumpScreen(tester);

      // Name: case and accents do not split the list.
      expect(order(tester, home), [
        'Bike repair',
        'Éaves cleaning',
        'paint the fence',
      ]);
      expect(find.tooltip('Sort projects'), findsOneWidget);

      await tester.tap(sortButton);
      await tester.pumpAndSettle();
      // The current choice is checked.
      expect(
        tester
            .widget<CheckedPopupMenuItem<ProjectSortOrder>>(
              find.byKey(const Key('projects-sort-name')),
            )
            .checked,
        isTrue,
      );
      expect(find.text('Recently changed'), findsOneWidget);
      await tester.tap(find.byKey(const Key('projects-sort-recentlyChanged')));
      await tester.pumpAndSettle();
      expect(order(tester, home), [
        'paint the fence',
        'Bike repair',
        'Éaves cleaning',
      ]);
      expect(env.prefs.getString('projects_sort_order_v1'), 'recentlyChanged');

      // While sorted by recency, an edit moves a project to the top.
      await project('eaves', 'Éaves cleaning', areaId: 'home', age: -1);
      await tester.pumpAndSettle();
      expect(order(tester, home), [
        'Éaves cleaning',
        'paint the fence',
        'Bike repair',
      ]);

      // A new page (as after a restart) keeps the choice.
      await tester.pumpWidget(const SizedBox());
      await pumpScreen(tester);
      expect(order(tester, home).first, 'Éaves cleaning');

      await chooseSort(tester, 'name');
      expect(order(tester, home), [
        'Bike repair',
        'Éaves cleaning',
        'paint the fence',
      ]);
      expect(env.prefs.getString('projects_sort_order_v1'), 'name');
    });

    testWidgets('Area and Unfiled headings fold, and the choice outlives '
        'the page', (tester) async {
      await seed();
      await pumpScreen(tester);

      expect(find.text('HOME'), findsOneWidget);
      expect(
        find.descendant(of: homeHeading, matching: find.text('3')),
        findsOneWidget,
      );
      expect(
        tester.getSemantics(homeHeading).flagsCollection.isExpanded,
        Tristate.isTrue,
      );

      await tester.tap(homeHeading);
      await tester.pumpAndSettle();
      for (final title in home) {
        expect(find.text(title), findsNothing);
      }
      expect(find.text('HOME'), findsOneWidget);
      expect(find.text('Taxes'), findsOneWidget);
      expect(
        tester.getSemantics(homeHeading).flagsCollection.isExpanded,
        Tristate.isFalse,
      );
      expect(env.prefs.getStringList('projects_folded_areas_v1'), ['home']);

      await tester.tap(unfiledHeading);
      await tester.pumpAndSettle();
      expect(find.text('Taxes'), findsNothing);
      expect(env.prefs.getStringList('projects_folded_areas_v1'), [
        '_unfiled',
        'home',
      ]);

      // A new page keeps both folded.
      await tester.pumpWidget(const SizedBox());
      await pumpScreen(tester);
      expect(find.text('Bike repair'), findsNothing);
      expect(find.text('Taxes'), findsNothing);

      await tester.tap(homeHeading);
      await tester.pumpAndSettle();
      expect(find.text('Bike repair'), findsOneWidget);
      expect(env.prefs.getStringList('projects_folded_areas_v1'), ['_unfiled']);
      // The sidebar's own folds are untouched.
      expect(env.prefs.getStringList('sidebar_folded_areas_v1'), isNull);
    });

    testWidgets('an open project in a folded area is unfolded for it', (
      tester,
    ) async {
      await env.prefs.setStringList('projects_folded_areas_v1', ['home']);
      await seed();
      await pumpScreen(tester, selectedProjectId: 'eaves');

      expect(find.text('Éaves cleaning'), findsOneWidget);
      expect(find.text('Bike repair'), findsOneWidget);
      // Only for this page: the saved fold stays.
      expect(env.prefs.getStringList('projects_folded_areas_v1'), ['home']);

      // Folding it again is the user's call.
      await tester.tap(homeHeading);
      await tester.pumpAndSettle();
      expect(find.text('Éaves cleaning'), findsNothing);
      expect(env.prefs.getStringList('projects_folded_areas_v1'), ['home']);
    });

    testWidgets('finding ignores folds and keeps the best match first', (
      tester,
    ) async {
      await env.prefs.setStringList('projects_folded_areas_v1', [
        'home',
        '_unfiled',
      ]);
      await seed();
      await pumpScreen(tester);
      expect(find.text('Bike repair'), findsNothing);

      await tester.enterText(find.byKey(const Key('projects-find')), 'e');
      await tester.pumpAndSettle();
      // Headings give way to the matches, folded or not.
      expect(homeHeading, findsNothing);
      // A title that starts with the query leads, whatever the sort.
      expect(order(tester, [...home, 'Taxes']), [
        'Éaves cleaning',
        'paint the fence',
        'Bike repair',
        'Taxes',
      ]);

      await tester.tap(find.byKey(const Key('projects-find-clear')));
      await tester.pumpAndSettle();
      expect(find.text('Bike repair'), findsNothing);
      expect(homeHeading, findsOneWidget);
    });
  });

  group('desktop table', () {
    const desktop = TargetPlatformVariant({TargetPlatform.macOS});

    void wide(WidgetTester tester) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1400, 1000);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    testWidgets('the sort menu reorders the rows', (tester) async {
      wide(tester);
      await seed();
      await pumpScreen(tester);
      expect(order(tester, home), [
        'Bike repair',
        'Éaves cleaning',
        'paint the fence',
      ]);
      await project('eaves', 'Éaves cleaning', areaId: 'home', age: -1);
      await tester.pumpAndSettle();
      // Editing does not move a project while sorted by name.
      expect(order(tester, home)[1], 'Éaves cleaning');

      await chooseSort(tester, 'recentlyChanged');
      expect(order(tester, home), [
        'Éaves cleaning',
        'paint the fence',
        'Bike repair',
      ]);
      expect(env.prefs.getString('projects_sort_order_v1'), 'recentlyChanged');
    }, variant: desktop);

    testWidgets('an Area heading folds from the keyboard', (tester) async {
      wide(tester);
      await seed();
      await pumpScreen(tester);
      expect(find.textContaining('Bike repair'), findsOneWidget);

      final focus = Focus.of(
        tester.element(
          find.descendant(of: homeHeading, matching: find.byType(Row)).first,
        ),
      );
      focus.requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.textContaining('Bike repair'), findsNothing);
      expect(env.prefs.getStringList('projects_folded_areas_v1'), ['home']);

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(find.textContaining('Bike repair'), findsOneWidget);
      expect(env.prefs.getStringList('projects_folded_areas_v1'), isEmpty);
    }, variant: desktop);
  });
}
