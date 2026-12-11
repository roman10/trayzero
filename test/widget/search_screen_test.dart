import 'package:cleartray/data/db/database.dart'
    show
        ReferenceFilingRow,
        ReferenceSectionRow,
        SomedayFilingRow,
        SomedaySectionRow;
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/item_card.dart';
import 'package:cleartray/features/search/search_controller.dart'
    show searchTypingPause;
import 'package:cleartray/features/search/search_screen.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/harness.dart';

Project _project({required String id, required String title}) {
  final ts = DateTime(2026, 5, 14, 9);
  return Project(
    id: id,
    title: title,
    status: ProjectStatus.active,
    createdAt: ts,
    updatedAt: ts,
  );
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

  Future<void> type(WidgetTester tester, String q) async {
    await tester.enterText(find.byType(TextField), q);
    await tester.pump();
    // Text queries run after the typing pause.
    await tester.pump(searchTypingPause);
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('prompts for two characters before searching', (tester) async {
    await pumpApp(tester, const SearchScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Type at least two characters'), findsOneWidget);
  });

  testWidgets('filter chips keep a 48dp touch target', (tester) async {
    await pumpApp(tester, const SearchScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));
    for (final label in ['Inbox', 'All contexts', 'No context']) {
      final size = tester.getSize(find.widgetWithText(FilterChip, label));
      expect(size.height, greaterThanOrEqualTo(48), reason: label);
    }
  });

  testWidgets('hides the Area filter until an Area exists', (tester) async {
    await pumpApp(tester, const SearchScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('search-filter-area')), findsNothing);
  });

  testWidgets('Area filter browses by effective Area and No area', (
    tester,
  ) async {
    await AreaRepository(env.db).upsert(const Area(id: 'home', name: 'Home'));
    await projects.upsert(
      _project(id: 'p', title: 'Garden').copyWith(areaId: 'home'),
    );
    await items.upsert(
      anItem(id: 'a', title: 'Own area task').copyWith(areaId: 'home'),
    );
    await items.upsert(
      anItem(id: 'b', title: 'Inherited task', projectId: 'p'),
    );
    await items.upsert(anItem(id: 'c', title: 'Loose task'));

    await pumpApp(tester, const SearchScreen(), env: env);
    await tester.pumpAndSettle();
    final chip = find.byKey(const Key('search-filter-area'));
    expect(find.text('All areas'), findsOneWidget);

    await tester.tap(chip);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    expect(find.text('Own area task'), findsOneWidget);
    expect(find.text('Inherited task'), findsOneWidget);
    expect(find.text('Loose task'), findsNothing);

    await tester.tap(chip);
    await tester.pumpAndSettle();
    await tester.tap(find.text('No area').last);
    await tester.pumpAndSettle();
    expect(find.text('Loose task'), findsOneWidget);
    expect(find.text('Own area task'), findsNothing);

    await type(tester, 'task');
    expect(find.text('Loose task'), findsOneWidget);
    expect(find.text('Inherited task'), findsNothing);
  });

  testWidgets('No context browses unassigned items and combines with text', (
    tester,
  ) async {
    await ContextRepository(env.db).upsert(
      const GtdContext(id: 'home', name: '@home', icon: 'home', color: 0),
    );
    final unassigned = anItem(id: 'a', title: 'Report unassigned');
    await items.upsert(unassigned);
    await items.upsert(
      anItem(id: 'b', title: 'Report at home', contextId: 'home'),
    );
    await items.upsert(anItem(id: 'c', title: 'Buy milk'));
    await items.upsert(
      anItem(id: 'd', title: 'Deleted report', status: ItemStatus.trashed),
    );

    await pumpApp(tester, const SearchScreen(), env: env);
    final noContext = find.widgetWithText(FilterChip, 'No context');
    final allContexts = find.widgetWithText(FilterChip, 'All contexts');
    await tester.tap(noContext);
    await tester.pumpAndSettle();

    expect(tester.widget<FilterChip>(noContext).selected, isTrue);
    expect(tester.widget<FilterChip>(allContexts).selected, isFalse);
    expect(find.byTooltip('Clear filters'), findsOneWidget);
    expect(find.text('Report unassigned'), findsOneWidget);
    expect(find.text('Buy milk'), findsOneWidget);
    expect(find.text('Report at home'), findsNothing);
    expect(find.text('Deleted report'), findsNothing);

    await type(tester, 'report');
    expect(find.text('Report unassigned'), findsOneWidget);
    expect(find.text('Buy milk'), findsNothing);
    expect(find.text('Report at home'), findsNothing);

    final home = find.widgetWithText(FilterChip, '@home');
    await tester.tap(home);
    await tester.pumpAndSettle();
    expect(tester.widget<FilterChip>(noContext).selected, isFalse);
    expect(find.text('Report unassigned'), findsNothing);
    expect(find.text('Report at home'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Report at home'), findsOneWidget);
    expect(find.text('Report unassigned'), findsNothing);
    expect(find.text('Buy milk'), findsNothing);

    await tester.tap(noContext);
    await tester.pumpAndSettle();
    expect(tester.widget<FilterChip>(home).selected, isFalse);
    expect(find.text('Buy milk'), findsOneWidget);

    await items.upsert(unassigned.copyWith(contextId: 'home'));
    await tester.pumpAndSettle();
    expect(find.text('Report unassigned'), findsNothing);

    await tester.tap(find.byTooltip('Clear filters'));
    await tester.pumpAndSettle();
    expect(tester.widget<FilterChip>(allContexts).selected, isTrue);
    expect(find.text('Type at least two characters'), findsOneWidget);
  });

  testWidgets('toggling a status chip re-filters without retyping', (
    tester,
  ) async {
    await items.upsert(
      anItem(id: 'a', title: 'Report alpha', status: ItemStatus.inbox),
    );
    await items.upsert(
      anItem(id: 'b', title: 'Report beta', status: ItemStatus.nextAction),
    );

    await pumpApp(tester, const SearchScreen(), env: env);
    await type(tester, 'report');

    expect(find.text('Report alpha'), findsOneWidget);
    expect(find.text('Report beta'), findsOneWidget);

    // Narrow to Inbox only — no retyping.
    await tester.tap(find.widgetWithText(FilterChip, 'Inbox'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Report alpha'), findsOneWidget);
    expect(find.text('Report beta'), findsNothing);
  });

  testWidgets('completed items are hidden until the Completed chip is on', (
    tester,
  ) async {
    await items.upsert(
      anItem(id: 'a', title: 'Report live', status: ItemStatus.nextAction),
    );
    await items.upsert(
      anItem(
        id: 'b',
        title: 'Report finished',
        status: ItemStatus.done,
        completedAt: DateTime(2026, 5, 13),
      ),
    );

    await pumpApp(tester, const SearchScreen(), env: env);
    await type(tester, 'report');

    expect(find.text('Report live'), findsOneWidget);
    expect(find.text('Report finished'), findsNothing);

    final completedChip = find.widgetWithText(FilterChip, 'Completed');
    await tester.ensureVisible(completedChip);
    await tester.pump();
    await tester.tap(completedChip);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Report finished'), findsOneWidget);
  });

  testWidgets('clear-filters button resets to unfiltered results', (
    tester,
  ) async {
    await items.upsert(
      anItem(id: 'a', title: 'Report alpha', status: ItemStatus.inbox),
    );
    await items.upsert(
      anItem(id: 'b', title: 'Report beta', status: ItemStatus.nextAction),
    );

    await pumpApp(tester, const SearchScreen(), env: env);
    await type(tester, 'report');

    await tester.tap(find.widgetWithText(FilterChip, 'Inbox'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Report beta'), findsNothing);

    await tester.tap(find.byTooltip('Clear filters'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Report alpha'), findsOneWidget);
    expect(find.text('Report beta'), findsOneWidget);
  });

  testWidgets('empty-state copy differs with vs without active filters', (
    tester,
  ) async {
    await items.upsert(
      anItem(id: 'a', title: 'Report alpha', status: ItemStatus.inbox),
    );

    await pumpApp(tester, const SearchScreen(), env: env);

    // No filter, no match → "No matches for ...".
    await type(tester, 'zzzzz');
    expect(find.textContaining('No matches for'), findsOneWidget);

    // A query that matches but is filtered out → filtered empty state.
    await type(tester, 'report');
    await tester.tap(find.widgetWithText(FilterChip, 'Waiting'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Nothing matches'), findsOneWidget);
    expect(find.text('Clear filters'), findsOneWidget);
  });

  // The project chip sits at the end of the horizontal status strip; on the
  // default 800px test surface it is off-screen and the lazy sliver never
  // builds it. Widen the viewport so the whole strip is laid out.
  void useWideSurface(WidgetTester tester) {
    tester.view.physicalSize = const Size(2400, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('picking a project from the sheet narrows results', (
    tester,
  ) async {
    useWideSurface(tester);
    for (final area in ['School', 'Home']) {
      await AreaRepository(env.db).upsert(Area(id: area, name: area));
      await projects.upsert(
        _project(id: area, title: 'Website').copyWith(areaId: area),
      );
    }
    await ContextRepository(env.db).upsert(
      const GtdContext(id: 'desk', name: '@desk', icon: 'home', color: 0),
    );
    await items.upsert(
      anItem(
        id: 'a',
        title: 'Report alpha',
        status: ItemStatus.nextAction,
        contextId: 'desk',
        projectId: 'School',
      ),
    );
    await items.upsert(
      anItem(
        id: 'b',
        title: 'Report beta',
        status: ItemStatus.nextAction,
        projectId: 'Home',
      ),
    );

    await pumpApp(tester, const SearchScreen(), env: env);
    await type(tester, 'report');
    expect(find.text('Report alpha'), findsOneWidget);
    expect(find.text('Report beta'), findsOneWidget);

    // Open the project picker chip and choose the project.
    await tester.tap(find.widgetWithText(FilterChip, 'All projects'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'Website · Home'), findsOneWidget);
    await tester.tap(find.widgetWithText(ListTile, 'Website · School'));
    await tester.pumpAndSettle();

    expect(find.text('Report alpha'), findsOneWidget);
    expect(find.text('Report beta'), findsNothing);
    await type(tester, '');
    expect(find.text('Report alpha'), findsOneWidget);
    expect(find.text('Report beta'), findsNothing);
    await tester.tap(find.widgetWithText(FilterChip, 'No context'));
    await tester.pumpAndSettle();
    expect(find.text('Report alpha'), findsNothing);
    await tester.tap(find.widgetWithText(FilterChip, '@desk'));
    await tester.pumpAndSettle();
    expect(find.text('Report alpha'), findsOneWidget);
    // The chip now reflects the active project selection.
    expect(find.widgetWithText(FilterChip, 'Website · School'), findsOneWidget);
  });

  testWidgets('a deleted selected context stops filtering and selecting', (
    tester,
  ) async {
    final contexts = ContextRepository(env.db);
    await contexts.upsert(
      const GtdContext(id: 'dup', name: '@home', icon: 'home', color: 0),
    );
    await items.upsert(
      anItem(id: 'a', title: 'Report at home', contextId: 'dup'),
    );
    await items.upsert(anItem(id: 'b', title: 'Report loose'));

    await pumpApp(tester, const SearchScreen(), env: env);
    await type(tester, 'report');
    await tester.tap(find.widgetWithText(FilterChip, '@home'));
    await tester.pumpAndSettle();
    expect(find.text('Report loose'), findsNothing);

    // A merge or delete removes the context; the filter must not keep
    // pointing at it.
    await items.upsert(anItem(id: 'a', title: 'Report at home'));
    await contexts.delete('dup');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Report at home'), findsOneWidget);
    expect(find.text('Report loose'), findsOneWidget);
    expect(
      tester
          .widget<FilterChip>(find.widgetWithText(FilterChip, 'All contexts'))
          .selected,
      isTrue,
    );
    expect(find.byTooltip('Clear filters'), findsNothing);
  });

  testWidgets('a deleted selected project self-heals to all projects', (
    tester,
  ) async {
    useWideSurface(tester);
    await projects.upsert(_project(id: 'p1', title: 'Website'));
    await items.upsert(
      anItem(
        id: 'a',
        title: 'Report alpha',
        status: ItemStatus.nextAction,
        projectId: 'p1',
      ),
    );
    await items.upsert(
      anItem(id: 'b', title: 'Report beta', status: ItemStatus.nextAction),
    );

    await pumpApp(tester, const SearchScreen(), env: env);
    await type(tester, 'report');

    await tester.tap(find.widgetWithText(FilterChip, 'All projects'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Website'));
    await tester.pumpAndSettle();
    expect(find.text('Report beta'), findsNothing);

    // The selected project disappears (deleted elsewhere) — the dangling
    // filter must drop rather than silently hide everything.
    await projects.delete('p1');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.widgetWithText(FilterChip, 'All projects'), findsOneWidget);
    expect(find.text('Report alpha'), findsOneWidget);
    expect(find.text('Report beta'), findsOneWidget);
  });

  testWidgets('reference results show their section', (tester) async {
    await env.db
        .into(env.db.referenceSections)
        .insert(const ReferenceSectionRow(id: 'songs', name: 'Songs'));
    await items.upsert(
      anItem(id: 'a', title: 'Chords alpha', status: ItemStatus.reference),
    );
    await items.upsert(
      anItem(id: 'b', title: 'Chords beta', status: ItemStatus.reference),
    );
    await items.upsert(
      anItem(id: 'c', title: 'Chords gamma', status: ItemStatus.nextAction),
    );
    await env.db
        .into(env.db.referenceFilings)
        .insert(const ReferenceFilingRow(itemId: 'a', sectionId: 'songs'));

    await pumpApp(tester, const SearchScreen(), env: env);
    await type(tester, 'chords');
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Songs'), findsOneWidget);
    expect(find.text('Unfiled'), findsOneWidget);
    expect(find.text('Chords gamma'), findsOneWidget);
  });

  testWidgets('Someday results show their section when in one', (
    tester,
  ) async {
    await env.db
        .into(env.db.somedaySections)
        .insert(const SomedaySectionRow(id: 'travel', name: 'Travel'));
    await items.upsert(
      anItem(id: 'a', title: 'Trip alpha', status: ItemStatus.someday),
    );
    await items.upsert(
      anItem(id: 'b', title: 'Trip beta', status: ItemStatus.someday),
    );
    await env.db
        .into(env.db.somedayFilings)
        .insert(const SomedayFilingRow(itemId: 'a', sectionId: 'travel'));

    await pumpApp(tester, const SearchScreen(), env: env);
    await type(tester, 'trip');
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Travel'), findsOneWidget);
    expect(find.text('No section'), findsNothing);
    expect(find.text('Trip beta'), findsOneWidget);
  });

  testWidgets(
    'long search builds a window of projects and reveals an item below them',
    (tester) async {
      final contexts = ContextRepository(env.db);
      for (var i = 0; i < 200; i++) {
        await projects.upsert(
          _project(id: 'p$i', title: 'Matching project $i'),
        );
        await contexts.upsert(
          GtdContext(id: 'c$i', name: 'Context $i', icon: 'home', color: 0),
        );
      }
      await items.upsert(anItem(id: 'item', title: 'Matching task'));
      final selected = ValueNotifier<String?>(null);
      addTearDown(selected.dispose);
      await pumpApp(
        tester,
        ValueListenableBuilder<String?>(
          valueListenable: selected,
          builder: (_, id, _) => SearchScreen(selectedItemId: id),
        ),
        env: env,
      );
      await type(tester, 'matching');
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Matching project ').evaluate().length,
        inInclusiveRange(1, 40),
      );
      expect(
        find.textContaining('Context ').evaluate().length,
        inInclusiveRange(1, 40),
      );
      expect(find.byType(ItemCard), findsNothing);

      selected.value = 'item';
      await tester.pumpAndSettle();
      expect(find.text('Matching task').hitTestable(), findsOneWidget);
      expect(
        find.textContaining('Matching project ').evaluate().length,
        lessThan(40),
      );
      // The first project has been recycled. Down from the field must
      // bring it back and transfer keyboard focus to it.
      await tester.tap(find.byType(TextField));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      final first = tester.widget<ListTile>(
        find.widgetWithText(ListTile, 'Matching project 0'),
      );
      expect(first.focusNode!.hasFocus, isTrue);
    },
    variant: const TargetPlatformVariant({TargetPlatform.macOS}),
  );

  group('project results', () {
    final group = find.byKey(const Key('search-project-results'));
    Finder projectTile(String text) => find.widgetWithText(ListTile, text);

    testWidgets('a matching project is listed above items and opens', (
      tester,
    ) async {
      await projects.upsert(_project(id: 'p1', title: 'Launch website'));
      await items.upsert(
        anItem(id: 'a', title: 'Website copy', status: ItemStatus.nextAction),
      );
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const SearchScreen()),
          GoRoute(
            path: '/project/:id',
            builder: (_, state) => Scaffold(
              body: Text('project page ${state.pathParameters['id']}'),
            ),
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
      await tester.pump(const Duration(milliseconds: 100));
      await type(tester, 'WEBSITE');

      expect(find.text('PROJECTS'), findsOneWidget);
      expect(projectTile('Launch website'), findsOneWidget);
      expect(find.text('Website copy'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Launch website')).dy,
        lessThan(tester.getTopLeft(find.text('Website copy')).dy),
      );

      await tester.tap(find.text('Launch website'));
      await tester.pumpAndSettle();
      expect(find.text('project page p1'), findsOneWidget);
    });

    testWidgets('a project match alone replaces the no-results hint', (
      tester,
    ) async {
      await projects.upsert(
        _project(
          id: 'p1',
          title: 'Old garage sale',
        ).copyWith(status: ProjectStatus.dropped),
      );
      await projects.upsert(_project(id: 'p2', title: 'Garage shelves'));

      await pumpApp(tester, const SearchScreen(), env: env);
      await type(tester, 'garage');

      expect(find.textContaining('No results'), findsNothing);
      // Active first; an inactive project names its status.
      expect(
        tester.getTopLeft(projectTile('Garage shelves')).dy,
        lessThan(tester.getTopLeft(projectTile('Old garage sale')).dy),
      );
      expect(projectTile('Dropped'), findsOneWidget);
      expect(find.byType(ItemCard), findsNothing);
    });

    testWidgets('only a text query lists projects', (tester) async {
      await AreaRepository(env.db).upsert(const Area(id: 'home', name: 'Home'));
      await projects.upsert(
        _project(id: 'p1', title: 'Garden').copyWith(areaId: 'home'),
      );
      await items.upsert(anItem(id: 'a', title: 'Weed', projectId: 'p1'));

      await pumpApp(tester, const SearchScreen(), env: env);
      await tester.pumpAndSettle();
      // Browsing by Area with no text lists items only.
      await tester.tap(find.byKey(const Key('search-filter-area')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Home'));
      await tester.pumpAndSettle();
      expect(find.text('Weed'), findsOneWidget);
      expect(group, findsNothing);

      await type(tester, 'gard');
      expect(projectTile('Garden'), findsOneWidget);
    });

    testWidgets('the Area filter applies; a project filter hides the group', (
      tester,
    ) async {
      useWideSurface(tester);
      for (final area in ['School', 'Home']) {
        await AreaRepository(env.db).upsert(Area(id: area, name: area));
        await projects.upsert(
          _project(id: area, title: 'Website').copyWith(areaId: area),
        );
      }
      await items.upsert(
        anItem(id: 'a', title: 'Website copy', projectId: 'School'),
      );

      await pumpApp(tester, const SearchScreen(), env: env);
      await type(tester, 'website');
      // Same-named projects are told apart by Area.
      expect(projectTile('Website · School'), findsOneWidget);
      expect(projectTile('Website · Home'), findsOneWidget);

      await tester.tap(find.byKey(const Key('search-filter-area')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Home'));
      await tester.pumpAndSettle();
      expect(projectTile('Website · Home'), findsOneWidget);
      expect(projectTile('Website · School'), findsNothing);

      await tester.tap(find.byKey(const Key('search-filter-area')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'All areas'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, 'All projects'));
      await tester.pumpAndSettle();
      // The picker sheet sits above the results' own project row.
      await tester.tap(find.widgetWithText(ListTile, 'Website · School').last);
      await tester.pumpAndSettle();
      expect(group, findsNothing);
      expect(find.text('Website copy'), findsOneWidget);
    });
  });
}
