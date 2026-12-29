import 'dart:io';

import 'package:cleartray/application/providers.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/project_section_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/import/import_plan.dart';
import 'package:cleartray/features/common/item_card.dart';
import 'package:cleartray/features/engage/engage_screen.dart';
import 'package:material_ui/material_ui.dart'
    show FilterChip, Icons, Key, PageStorageKey, Scrollable, Size, Text;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

/// Time and energy live in a sheet behind one chip.
Future<void> pickUnder5Minutes(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('engage-filter-time-energy')));
  await tester.pumpAndSettle();
  await tester.tap(find.text('< 5m'));
  await tester.pump();
  await tester.tap(find.text('Done'));
  await tester.pumpAndSettle();
}

void main() {
  late TestEnv env;
  late ItemRepository items;

  setUp(() async {
    env = await TestEnv.create(now: DateTime(2026, 5, 14, 9));
    items = ItemRepository(env.db, env.clock);
  });
  tearDown(() => env.dispose());

  testWidgets('shows the empty state when there are no next actions', (
    tester,
  ) async {
    await pumpApp(tester, const EngageScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('No next actions yet'), findsOneWidget);
    expect(find.text('Open inbox'), findsOneWidget);
  });

  Future<void> openMindwtrExport(WidgetTester tester, String fileName) async {
    env.clock.setTo(DateTime(2026, 11, 28, 9));
    final importer = env.container().read(importFromAppProvider);
    final plan = importer.parseFile(
      ImportSourceApp.mindwtr,
      fileName: fileName,
      bytes: File('test/fixtures/import/$fileName').readAsBytesSync(),
    );
    await tester.runAsync(() => importer(plan));
    await pumpApp(tester, const EngageScreen(), env: env);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'imported future actions are discoverable until their start date',
    (tester) async {
      await openMindwtrExport(tester, 'mindwtr_deferred.csv');

      final upcoming = find.text('View upcoming actions');
      expect(upcoming, findsOneWidget);
      expect(find.text('2 upcoming actions'), findsOneWidget);
      expect(find.text('Next available Tue, Dec 1.'), findsOneWidget);
      expect(find.text('Open inbox'), findsNothing);
      expect(find.text('Prepare December budget'), findsNothing);

      await tester.tap(upcoming);
      await tester.pumpAndSettle();
      expect(find.text('Upcoming actions'), findsOneWidget);
      expect(find.text('Starts Tue, Dec 1'), findsOneWidget);
      expect(find.text('Starts Thu, Dec 3'), findsOneWidget);
      final budget = find.text('Prepare December budget');
      final renewal = find.text('Review renewal terms');
      expect(
        tester.getTopLeft(budget).dy,
        lessThan(tester.getTopLeft(renewal).dy),
      );

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      env.clock.setTo(DateTime(2026, 12, 1));
      await tester.pumpAndSettle();
      expect(budget, findsOneWidget);
      expect(renewal, findsNothing);
      expect(upcoming, findsNothing);
    },
  );

  testWidgets('mixed Mindwtr import lists upcoming actions below ready tasks', (
    tester,
  ) async {
    await openMindwtrExport(tester, 'mindwtr_mixed.csv');

    final ready = find.text('Send the supplier quote');
    final budget = find.text('Prepare December budget');
    final renewal = find.text('Review renewal terms');
    final upcoming = find.text('2 upcoming actions');
    expect(
      tester.getBottomLeft(ready).dy,
      lessThan(tester.getTopLeft(upcoming).dy),
    );
    expect(budget, findsNothing);
    expect(renewal, findsNothing);

    await tester.tap(upcoming);
    await tester.pumpAndSettle();
    expect(find.text('Upcoming actions'), findsOneWidget);
    expect(
      tester.getTopLeft(budget).dy,
      lessThan(tester.getTopLeft(renewal).dy),
    );
    expect(find.text('Starts Tue, Dec 1'), findsOneWidget);
    expect(find.text('Starts Thu, Dec 3'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    env.clock.setTo(DateTime(2026, 12, 1));
    await tester.pumpAndSettle();
    expect(ready, findsOneWidget);
    expect(budget, findsOneWidget);
    expect(renewal, findsNothing);
    expect(find.text('1 upcoming action'), findsOneWidget);

    env.clock.setTo(DateTime(2026, 12, 3));
    await tester.pumpAndSettle();
    expect(renewal, findsOneWidget);
    expect(find.textContaining('upcoming action'), findsNothing);
  });

  testWidgets('context filters ready and upcoming Mindwtr actions together', (
    tester,
  ) async {
    await env
        .container()
        .read(contextRepositoryProvider)
        .upsert(
          const GtdContext(
            id: 'errands',
            name: '@errands',
            icon: 'store',
            color: 0,
          ),
        );
    await openMindwtrExport(tester, 'mindwtr_context.csv');

    Future<void> selectContext(String name) async {
      final chip = find.widgetWithText(FilterChip, name);
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
    }

    final ready = find.text('Email the supplier quote');
    final computer = find.text('Prepare December budget');
    final phone = find.text('Call about renewal');
    final oneUpcoming = find.text('1 upcoming action');

    await selectContext('@computer');
    expect(
      tester.getBottomLeft(ready).dy,
      lessThan(tester.getTopLeft(oneUpcoming).dy),
    );
    await tester.tap(oneUpcoming);
    await tester.pumpAndSettle();
    expect(computer, findsOneWidget);
    expect(phone, findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await selectContext('@phone');
    expect(ready, findsNothing);
    expect(oneUpcoming, findsOneWidget);
    expect(find.text('Next available Thu, Dec 3.'), findsOneWidget);
    await tester.tap(find.text('View upcoming actions'));
    await tester.pumpAndSettle();
    expect(phone, findsOneWidget);
    expect(computer, findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await selectContext('@errands');
    expect(find.text('Nothing matches'), findsOneWidget);
    expect(
      find.text('3 next actions are hidden by your filters'),
      findsOneWidget,
    );
    expect(find.textContaining('upcoming action'), findsNothing);
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(ready, findsOneWidget);
    expect(find.text('2 upcoming actions'), findsOneWidget);
  });

  testWidgets(
    'keeps today’s calendar visible and opens a timed upcoming action',
    (tester) async {
      final now = env.clock.now();
      await items.upsertAll([
        anItem(
          id: 'meeting',
          title: 'Client meeting',
          status: ItemStatus.calendar,
          dueAt: now,
        ),
        anItem(
          id: 'minutes',
          title: 'Send minutes',
          status: ItemStatus.nextAction,
          deferUntil: now.add(const Duration(hours: 2)),
        ),
      ]);
      String? opened;
      await pumpApp(
        tester,
        EngageScreen(onOpenItem: (id) => opened = id),
        env: env,
      );
      await tester.pumpAndSettle();

      expect(find.text('Client meeting'), findsOneWidget);
      expect(find.text('1 upcoming action'), findsOneWidget);
      await tester.tap(find.text('View upcoming actions'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Starts Thu, May 14 11:00'), findsOneWidget);
      await tester.tap(find.text('Send minutes'));
      await tester.pumpAndSettle();
      expect(opened, 'minutes');
      expect(find.text('Client meeting'), findsOneWidget);
    },
  );

  testWidgets('priority sort can be switched back to the underlying order', (
    tester,
  ) async {
    await env.prefs.setString('action_priority_mode', 'highestFirst');
    await items.upsertAll([
      anItem(id: 'a', title: 'File notes', status: ItemStatus.nextAction),
      anItem(
        id: 'b',
        title: 'Call Maya',
        status: ItemStatus.nextAction,
      ).copyWith(sortOrder: 1, priority: ActionPriority.high),
    ]);
    await pumpApp(tester, const EngageScreen(), env: env);
    await tester.pumpAndSettle();
    double top(String title) => tester.getTopLeft(find.text(title)).dy;
    expect(top('Call Maya'), lessThan(top('File notes')));
    expect(find.text('Priority: High'), findsOneWidget);
    // Shown as a metadata chip with the level's signal-bars icon.
    expect(find.byIcon(Icons.signal_cellular_alt), findsOneWidget);
    await tester.tap(find.text('Highest priority first'));
    await tester.pumpAndSettle();
    expect(top('File notes'), lessThan(top('Call Maya')));
    expect(find.text('Priority: High'), findsOneWidget);
    expect(env.prefs.getString('action_priority_mode'), 'usualOrder');
  });

  testWidgets('highest priority first reveals the first matching action', (
    tester,
  ) async {
    await env.prefs.setString('action_priority_mode', 'usualOrder');
    await items.upsertAll([
      for (var i = 0; i < 12; i++)
        anItem(
          id: 'calendar-$i',
          title: 'Appointment $i',
          status: ItemStatus.calendar,
          dueAt: env.clock.now(),
        ),
      for (var i = 0; i < 45; i++)
        anItem(
          id: 'action-$i',
          title: 'Action $i',
          status: ItemStatus.nextAction,
        ).copyWith(
          sortOrder: i,
          priority: i == 44 ? ActionPriority.high : ActionPriority.low,
        ),
    ]);

    await pumpApp(tester, const EngageScreen(), env: env);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Action 12'),
      400,
      scrollable: find
          .descendant(
            of: find.byKey(const PageStorageKey('do-next-actions')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Action 44').hitTestable(), findsNothing);
    await tester.tap(find.text('Usual order'));
    await tester.pumpAndSettle();
    expect(find.text('Action 44').hitTestable(), findsOneWidget);
  });

  testWidgets('renders next-action items', (tester) async {
    await items.upsert(
      anItem(
        id: 'a',
        title: 'Email Sara',
        status: ItemStatus.nextAction,
      ).copyWith(priority: ActionPriority.high),
    );
    await items.upsert(
      anItem(id: 'b', title: 'Draft proposal', status: ItemStatus.nextAction),
    );
    // Inbox item must not appear in the Do-now list.
    await items.upsert(anItem(id: 'c', title: 'Random thought'));

    await pumpApp(tester, const EngageScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Email Sara'), findsOneWidget);
    expect(find.text('Draft proposal'), findsOneWidget);
    expect(find.text('Random thought'), findsNothing);
    expect(find.text('Priority: High'), findsNothing);
    expect(find.text('Highest priority first'), findsNothing);
  });

  testWidgets('shows a deadline in Next Actions through completion', (
    tester,
  ) async {
    await items.upsert(
      anItem(
        id: 'dated',
        title: 'Draft slides',
        status: ItemStatus.nextAction,
        dueAt: DateTime(2026, 5, 15, 17),
      ),
    );
    await pumpApp(tester, const EngageScreen(), env: env);
    await tester.pumpAndSettle();

    expect(find.text('Draft slides'), findsOneWidget);
    expect(find.textContaining('Due by May 15'), findsOneWidget);
    expect(find.byKey(const Key('do-calendar-band')), findsNothing);

    env.clock.setTo(DateTime(2026, 5, 16, 9));
    await tester.pumpAndSettle();
    expect(find.text('Draft slides'), findsOneWidget);
    expect(find.textContaining('Overdue'), findsOneWidget);

    await items.markCompleted('dated', env.clock.now());
    await tester.pumpAndSettle();
    expect(find.text('Draft slides'), findsNothing);
  });

  testWidgets('upcoming Next Actions show both their start and deadline', (
    tester,
  ) async {
    await items.upsert(
      anItem(
        id: 'dated',
        title: 'Draft slides',
        status: ItemStatus.nextAction,
        deferUntil: DateTime(2026, 5, 15),
        dueAt: DateTime(2026, 5, 18, 17),
      ),
    );
    await pumpApp(tester, const EngageScreen(), env: env);
    await tester.pumpAndSettle();

    await tester.tap(find.text('View upcoming actions'));
    await tester.pumpAndSettle();
    expect(find.text('Draft slides'), findsOneWidget);
    expect(find.textContaining('Starts Fri, May 15'), findsOneWidget);
    expect(find.textContaining('Due by May 18'), findsOneWidget);
  });

  testWidgets('switches between direct and inherited Areas', (tester) async {
    final areas = AreaRepository(env.db);
    await areas.upsert(const Area(id: 'home', name: 'Household'));
    await areas.upsert(const Area(id: 'school', name: 'School'));
    await ProjectRepository(env.db).upsert(
      Project(
        id: 'p',
        title: 'Finish the semester',
        status: ProjectStatus.active,
        areaId: 'school',
        createdAt: env.clock.now(),
        updatedAt: env.clock.now(),
      ),
    );
    await items.upsertAll([
      anItem(
        id: 'a',
        title: 'Wash dishes',
        status: ItemStatus.nextAction,
      ).copyWith(areaId: 'home'),
      anItem(
        id: 'b',
        title: 'Study for exam',
        status: ItemStatus.nextAction,
      ).copyWith(projectId: 'p'),
      anItem(
        id: 'c',
        title: 'Clean desk',
        status: ItemStatus.nextAction,
      ).copyWith(projectId: 'p', areaId: 'home'),
      anItem(id: 'd', title: 'Loose action', status: ItemStatus.nextAction),
    ]);

    await pumpApp(tester, const EngageScreen(), env: env);
    await tester.pumpAndSettle();
    final filter = find.byKey(const Key('engage-filter-area'));
    Future<void> select(String name) async {
      await tester.tap(filter);
      await tester.pumpAndSettle();
      await tester.tap(find.text(name).last);
      await tester.pumpAndSettle();
    }

    await select('Household');
    expect(find.text('Wash dishes'), findsOneWidget);
    expect(find.text('Clean desk'), findsOneWidget);
    expect(find.text('Study for exam'), findsNothing);

    await select('School');
    expect(find.text('Study for exam'), findsOneWidget);
    expect(find.text('Clean desk'), findsNothing);
    expect(find.text('Wash dishes'), findsNothing);

    await select('No area');
    expect(find.text('Loose action'), findsOneWidget);
    expect(find.text('Study for exam'), findsNothing);
    expect(find.text('Clean desk'), findsNothing);
    expect(find.text('Wash dishes'), findsNothing);

    await select('All areas');
    expect(find.text('Loose action'), findsOneWidget);
    expect(find.text('Wash dishes'), findsOneWidget);
    expect(find.text('Study for exam'), findsOneWidget);
  });

  testWidgets('a sequential project shows its current step and a hint', (
    tester,
  ) async {
    final now = env.clock.now();
    await ProjectRepository(env.db).upsert(
      Project(
        id: 'p',
        title: 'Garage',
        status: ProjectStatus.active,
        sequential: true,
        createdAt: now,
        updatedAt: now,
      ),
    );
    for (final (i, title) in ['Clear shelves', 'Paint walls', 'Fit lights']
        .indexed) {
      await items.upsert(
        anItem(
          id: 's$i',
          title: title,
          status: ItemStatus.nextAction,
          projectId: 'p',
          createdAt: now.add(Duration(minutes: i)),
        ),
      );
    }

    await pumpApp(tester, const EngageScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Clear shelves'), findsOneWidget);
    expect(find.text('Paint walls'), findsNothing);
    expect(find.text('Fit lights'), findsNothing);
    expect(find.text('2 queued project steps hidden'), findsOneWidget);
  });

  testWidgets('a step in a section names it after its project, on one line', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final now = env.clock.now();
    const longTitle = 'Renovate the study, the hallway and the guest room';
    await ProjectRepository(env.db).upsert(
      Project(
        id: 'p',
        title: longTitle,
        status: ProjectStatus.active,
        sequential: false,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await ProjectSectionRepository(
      env.db,
    ).create('p', 'Shelves', id: 'shelves');
    await items.upsert(
      anItem(
        id: 'a',
        title: 'Buy brackets',
        status: ItemStatus.nextAction,
        projectId: 'p',
      ).copyWith(sectionId: 'shelves'),
    );
    await items.upsert(
      anItem(
        id: 'b',
        title: 'Pick paint',
        status: ItemStatus.nextAction,
        projectId: 'p',
        createdAt: now.add(const Duration(minutes: 1)),
      ),
    );

    await pumpApp(tester, const EngageScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    await tester.pump(const Duration(milliseconds: 100));
    // Only the sectioned step carries the suffix; its project chip keeps to
    // one line and ellipsizes the project title, never the section.
    expect(find.text('Shelves'), findsOneWidget);
    expect(find.text(' › '), findsOneWidget);
    expect(find.text(longTitle), findsNWidgets(2));
    final section = tester.renderObject<RenderParagraph>(find.text('Shelves'));
    expect(section.didExceedMaxLines, isFalse);
    final sectioned = find.descendant(
      of: find.ancestor(
        of: find.text('Buy brackets'),
        matching: find.byType(ItemCard),
      ),
      matching: find.text(longTitle),
    );
    expect(tester.widget<Text>(sectioned).maxLines, 1);
    expect(
      tester.renderObject<RenderParagraph>(sectioned).didExceedMaxLines,
      isTrue,
    );

    // The chip's tooltip keeps the full name (a tap opens the project).
    expect(find.tooltip('$longTitle › Shelves'), findsOneWidget);
  });

  testWidgets('time filter narrows the list to matching estimates', (
    tester,
  ) async {
    await items.upsert(
      anItem(
        id: 'quick',
        title: 'Quick win',
        status: ItemStatus.nextAction,
      ).copyWith(timeEstimateMinutes: 5),
    );
    await items.upsert(
      anItem(
        id: 'long',
        title: 'Long slog',
        status: ItemStatus.nextAction,
      ).copyWith(timeEstimateMinutes: 120),
    );

    await pumpApp(tester, const EngageScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Quick win'), findsOneWidget);
    expect(find.text('Long slog'), findsOneWidget);

    await pickUnder5Minutes(tester);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Quick win'), findsOneWidget);
    expect(find.text('Long slog'), findsNothing);
  });

  testWidgets('calendar actions identify same-name tasks by Area', (
    tester,
  ) async {
    final areas = AreaRepository(env.db);
    await areas.upsert(const Area(id: 'home', name: 'Home'));
    await areas.upsert(const Area(id: 'school', name: 'School'));
    await items.upsertAll([
      for (final area in ['home', 'school'])
        anItem(
          title: 'Review budget',
          status: ItemStatus.calendar,
          dueAt: DateTime(2026, 5, area == 'home' ? 14 : 13, 15),
        ).copyWith(areaId: area),
    ]);

    await pumpApp(tester, const EngageScreen(), env: env);
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('School'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Mark Review budget · Home done'),
      findsOneWidget,
    );
    for (final action in ['Reschedule', 'Complete', 'Drop']) {
      expect(
        find.bySemanticsLabel('$action · Review budget · School'),
        findsOneWidget,
      );
    }
  });

  testWidgets('no hard-landscape band when there are no calendar items', (
    tester,
  ) async {
    await items.upsert(
      anItem(id: 'a', title: 'Email Sara', status: ItemStatus.nextAction),
    );

    await pumpApp(tester, const EngageScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.textContaining('Calendar ·'), findsNothing);
    expect(find.text('Email Sara'), findsOneWidget);
  });

  testWidgets(
    'band shows overdue (with re-decide) + today calendar items above '
    'next actions',
    (tester) async {
      await items.upsert(
        anItem(
          id: 'over',
          title: 'File taxes',
          status: ItemStatus.calendar,
          dueAt: DateTime(2026, 5, 10, 9),
        ),
      );
      await items.upsert(
        anItem(
          id: 'today',
          title: 'Dentist',
          status: ItemStatus.calendar,
          dueAt: DateTime(2026, 5, 14, 15),
        ),
      );
      await items.upsert(
        anItem(
          id: 'na',
          title: 'Draft proposal',
          status: ItemStatus.nextAction,
        ),
      );

      await pumpApp(tester, const EngageScreen(), env: env);
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.textContaining('Calendar ·'), findsOneWidget);
      expect(find.text('File taxes'), findsOneWidget);
      expect(find.text('Dentist'), findsOneWidget);
      expect(find.text('Draft proposal'), findsOneWidget);
      // Overdue item carries the explicit re-decide actions.
      expect(find.text('Reschedule'), findsOneWidget);
    },
  );

  testWidgets(
    'band stays visible (with inline note, not full-screen empty state) '
    'when there are no next actions',
    (tester) async {
      await items.upsert(
        anItem(
          id: 'today',
          title: 'Dentist',
          status: ItemStatus.calendar,
          dueAt: DateTime(2026, 5, 14, 15),
        ),
      );

      await pumpApp(tester, const EngageScreen(), env: env);
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.textContaining('Calendar ·'), findsOneWidget);
      expect(find.text('Dentist'), findsOneWidget);
      expect(
        find.text('No next actions yet — capture or process your inbox.'),
        findsOneWidget,
      );
      // The full-screen empty state must NOT take over.
      expect(find.text('Open inbox'), findsNothing);
      expect(find.text('No next actions yet'), findsNothing);
    },
  );

  testWidgets('filters narrow next actions but never touch the band', (
    tester,
  ) async {
    await items.upsert(
      anItem(
        id: 'today',
        title: 'Dentist',
        status: ItemStatus.calendar,
        dueAt: DateTime(2026, 5, 14, 15),
      ),
    );
    await items.upsert(
      anItem(
        id: 'long',
        title: 'Long slog',
        status: ItemStatus.nextAction,
      ).copyWith(timeEstimateMinutes: 120),
    );

    await pumpApp(tester, const EngageScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('Calendar ·'), findsOneWidget);
    expect(find.text('Long slog'), findsOneWidget);

    await pickUnder5Minutes(tester);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Long slog'), findsNothing);
    // Band is unaffected by the discretionary filter.
    expect(find.textContaining('Calendar ·'), findsOneWidget);
    expect(find.text('Dentist'), findsOneWidget);
  });

  testWidgets('tapping the complete affordance removes it from the list', (
    tester,
  ) async {
    await items.upsert(
      anItem(id: 'a', title: 'Finish report', status: ItemStatus.nextAction),
    );

    await pumpApp(tester, const EngageScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));
    // Let the staggered list entrance animation finish so the card is laid
    // out and hit-testable.
    await tester.pumpAndSettle();

    // Swipe the card left to reveal the Slidable end action pane, then tap
    // its "Done" action.
    await tester.drag(find.text('Finish report'), const Offset(-300, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect((await items.getById('a'))!.status, ItemStatus.done);
    expect(find.text('Finish report'), findsNothing);
  });

  testWidgets('filters hiding everything offer Clear filters and a count', (
    tester,
  ) async {
    await items.upsert(
      anItem(
        id: 'long',
        title: 'Long slog',
        status: ItemStatus.nextAction,
      ).copyWith(timeEstimateMinutes: 120),
    );

    await pumpApp(tester, const EngageScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('engage-filter-reset')), findsNothing);

    await pickUnder5Minutes(tester);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Nothing matches'), findsOneWidget);
    expect(
      find.text('1 next action is hidden by your filters'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('engage-filter-reset')), findsOneWidget);

    await tester.tap(find.text('Clear filters'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Long slog'), findsOneWidget);
    expect(find.byKey(const Key('engage-filter-reset')), findsNothing);
  });

  testWidgets('filters fit one row; time and energy sit behind one chip', (
    tester,
  ) async {
    await items.upsert(
      anItem(
        id: 'a',
        title: 'Quick win',
        status: ItemStatus.nextAction,
      ).copyWith(timeEstimateMinutes: 5),
    );
    await pumpApp(tester, const EngageScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    // Time/energy choices are not in the strip until the sheet opens.
    expect(find.text('Time & energy'), findsOneWidget);
    expect(find.text('< 5m'), findsNothing);
    expect(find.text('Any energy'), findsNothing);
    final reset = find.byKey(const Key('engage-filter-reset'));
    expect(reset, findsNothing);

    await pickUnder5Minutes(tester);
    // The chip now summarises the active choice and Reset appears.
    expect(find.text('< 5m'), findsOneWidget);
    expect(find.text('Time & energy'), findsNothing);
    expect(reset, findsOneWidget);
    expect(find.text('Quick win'), findsOneWidget);
  });

  testWidgets('Reset chip clears active filters', (tester) async {
    await items.upsert(
      anItem(
        id: 'long',
        title: 'Long slog',
        status: ItemStatus.nextAction,
      ).copyWith(timeEstimateMinutes: 120),
    );
    await items.upsert(
      anItem(
        id: 'quick',
        title: 'Quick win',
        status: ItemStatus.nextAction,
      ).copyWith(timeEstimateMinutes: 5),
    );

    await pumpApp(tester, const EngageScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));
    await pickUnder5Minutes(tester);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Long slog'), findsNothing);

    await tester.tap(find.byKey(const Key('engage-filter-reset')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Long slog'), findsOneWidget);
  });
}
