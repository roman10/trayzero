import 'package:cleartray/app/theme.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/features/process/process_inbox_screen.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/project_section_repository.dart';
import 'package:cleartray/data/repositories/review_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/focus_star.dart';
import 'package:cleartray/features/common/item_metadata_label.dart';
import 'package:cleartray/features/engage/daily_plan_screen.dart';
import 'package:cleartray/features/engage/engage_screen.dart';
import 'package:cleartray/features/settings/settings_controller.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/harness.dart';

/// The Do tab's Today view and the daily plan (ADR 0007).
void main() {
  late TestEnv env;
  late ItemRepository items;
  final now = DateTime(2026, 5, 14, 9);

  setUp(() async {
    env = await TestEnv.create(now: now, prefsValues: {'today_enabled': true});
    items = ItemRepository(env.db, env.clock);
  });
  tearDown(() => env.dispose());

  Finder planCount(String value) => find.byWidgetPredicate(
    (widget) => widget is Semantics && widget.properties.value == value,
  );

  Future<void> pumpDo(WidgetTester tester) async {
    final container = ProviderContainer(overrides: env.overrides());
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const EngageScreen()),
        GoRoute(
          path: '/today/plan',
          builder: (_, _) => const DailyPlanScreen(),
        ),
        GoRoute(
          path: '/process',
          builder: (_, _) => const ProcessInboxScreen(),
        ),
        GoRoute(
          path: '/item/:id',
          builder: (_, _) => const Scaffold(body: Text('item')),
        ),
      ],
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      router.dispose();
      container.dispose();
      await tester.pump(const Duration(seconds: 1));
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openToday(WidgetTester tester) async {
    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
  }

  testWidgets('Next actions stays the default view', (tester) async {
    await items.upsert(
      anItem(id: 'a', title: 'Email Sara', status: ItemStatus.nextAction),
    );
    await pumpDo(tester);
    expect(find.text('Email Sara'), findsOneWidget);
    expect(find.text('Plan your day'), findsNothing);
  });

  testWidgets('starring a next action commits it to Today', (tester) async {
    await items.upsert(
      anItem(id: 'a', title: 'Email Sara', status: ItemStatus.nextAction),
    );
    await pumpDo(tester);
    await tester.tap(find.bySemanticsLabel('Add Email Sara to Today'));
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.focusedAt, now);
    expect(find.bySemanticsLabel('Remove Email Sara from Today'), findsOne);

    await openToday(tester);
    expect(find.text('Plan your day'), findsOneWidget);
    expect(find.text('Focus'), findsOneWidget);
    expect(find.text('Email Sara'), findsOneWidget);

    // Unstarring from Today removes it from the list.
    await tester.tap(find.bySemanticsLabel('Remove Email Sara from Today'));
    await tester.pumpAndSettle();
    expect(find.text('Email Sara'), findsNothing);
    expect((await items.getById('a'))!.focusedAt, isNull);
  });

  testWidgets('Today and daily planning distinguish duplicate tasks by Area', (
    tester,
  ) async {
    final areas = AreaRepository(env.db);
    await areas.upsert(const Area(id: 'school', name: 'School'));
    await areas.upsert(const Area(id: 'home', name: 'Home'));
    await ProjectRepository(env.db).upsert(
      Project(
        id: 'p',
        title: 'School fair',
        status: ProjectStatus.active,
        areaId: 'school',
        createdAt: now,
        updatedAt: now,
      ),
    );
    await items.upsertAll([
      for (final id in ['school', 'home'])
        anItem(
          id: id,
          title: 'Review budget',
          status: ItemStatus.nextAction,
        ).copyWith(projectId: 'p', areaId: id == 'home' ? id : null),
    ]);
    await items.setFocusedAt({'school': now, 'home': now});
    await pumpDo(tester);
    await openToday(tester);
    for (final area in ['School', 'Home']) {
      expect(find.text(area), findsOneWidget);
      expect(
        find.bySemanticsLabel('Mark Review budget · $area done'),
        findsOne,
      );
      expect(
        find.bySemanticsLabel('Remove Review budget · $area from Today'),
        findsOne,
      );
    }
    await tester.tap(find.text('Plan today'));
    await tester.pumpAndSettle();
    for (final area in ['School', 'Home']) {
      expect(find.text(area), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          'Remove Review budget, School fair, $area from Today',
        ),
        findsOne,
      );
    }
  });

  testWidgets('empty plan opens the first Inbox item for processing', (
    tester,
  ) async {
    await pumpDo(tester);
    await openToday(tester);
    await tester.tap(find.text('Plan today'));
    await tester.pumpAndSettle();
    expect(find.text('Process inbox'), findsNothing);

    await items.upsert(
      anItem(id: 'capture', title: 'Call Jo', status: ItemStatus.inbox),
    );
    await tester.pumpAndSettle();
    final ref = ProviderScope.containerOf(
      tester.element(find.byType(DailyPlanScreen)),
    );
    final sub = ref.listen(todayWidgetSnapshotProvider, (_, _) {});
    await tester.pumpAndSettle();
    expect(sub.read()?.toJson()['emptyPlan'], isTrue);
    await tester.tap(find.text('Process inbox'));
    await tester.pumpAndSettle();
    expect(find.text('Call Jo'), findsOneWidget);
    expect(find.text('Is this actionable?'), findsOneWidget);

    await items.upsert(
      anItem(id: 'action', title: 'Send notes', status: ItemStatus.nextAction),
    );
    await tester.pumpAndSettle();
    expect(sub.read()?.emptyPlan, isFalse);
    sub.close();
  });

  for (final mode in ActionPriorityMode.values) {
    testWidgets('plan and Focus respect ${mode.name} priorities', (
      tester,
    ) async {
      await env.prefs.setString('action_priority_mode', mode.name);
      await items.upsertAll([
        anItem(
          title: 'Archive notes',
          status: ItemStatus.nextAction,
        ).copyWith(priority: ActionPriority.low, sortOrder: 0),
        anItem(
          title: 'Approve payroll',
          status: ItemStatus.nextAction,
        ).copyWith(priority: ActionPriority.high, sortOrder: 1),
        anItem(
          title: 'Send receipt',
          status: ItemStatus.nextAction,
        ).copyWith(sortOrder: 2),
      ]);
      await pumpDo(tester);
      await openToday(tester);
      await tester.tap(find.text('Plan today'));
      await tester.pumpAndSettle();

      final payroll = tester.getTopLeft(find.text('Approve payroll')).dy;
      final notes = tester.getTopLeft(find.text('Archive notes')).dy;
      expect(payroll < notes, mode == ActionPriorityMode.highestFirst);
      expect(
        tester.getTopLeft(find.text('Send receipt')).dy,
        greaterThan(payroll),
      );
      final labelCount = mode == ActionPriorityMode.disabled ? 0 : 1;
      expect(find.text('Priority: High'), findsNWidgets(labelCount));
      expect(find.text('Priority: Low'), findsNWidgets(labelCount));
      expect(find.textContaining('Priority:'), findsNWidgets(2 * labelCount));

      for (final title in ['Archive notes', 'Approve payroll']) {
        final star = find.bySemanticsLabel(RegExp('^Add $title.* to Today'));
        await tester.ensureVisible(star);
        await tester.tap(star);
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Start my day'));
      await tester.pumpAndSettle();
      expect(find.text('Focus'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Approve payroll')).dy <
            tester.getTopLeft(find.text('Archive notes')).dy,
        mode == ActionPriorityMode.highestFirst,
      );
      expect(find.text('Priority: High'), findsNWidgets(labelCount));
      expect(find.text('Priority: Low'), findsNWidgets(labelCount));
    });
  }

  group('manual Today order (ADR 0021)', () {
    Future<void> seedFocus(List<String> titles) async {
      await items.upsertAll([
        for (final (i, title) in titles.indexed)
          anItem(id: 'f$i', title: title, status: ItemStatus.nextAction)
              .copyWith(
                priority: title == 'Call plumber' ? ActionPriority.high : null,
              ),
      ]);
      await items.setFocusedAt({
        for (var i = 0; i < titles.length; i++)
          'f$i': now.add(Duration(minutes: i)),
      });
    }

    List<String> shownOrder(WidgetTester tester, List<String> titles) =>
        [...titles]..sort(
          (a, b) => tester
              .getTopLeft(find.text(a))
              .dy
              .compareTo(tester.getTopLeft(find.text(b)).dy),
        );

    Future<List<String>> savedOrder() async => [
      for (final i in await items.getFocused(since: now)) i.title,
    ];

    const titles = ['Email Sara', 'Buy milk', 'Call plumber'];

    testWidgets('dragging a handle moves a task and keeps the order', (
      tester,
    ) async {
      await seedFocus(titles);
      await pumpDo(tester);
      await openToday(tester);
      expect(find.bySemanticsLabel('Drag to reorder'), findsNWidgets(3));
      // Screen readers get move actions instead of a drag.
      final semantics = tester.ensureSemantics();
      final middle = tester.getSemantics(
        find.byKey(const ValueKey('today-row-f1')),
      );
      expect(
        middle.getSemanticsData().customSemanticsActionIds,
        hasLength(greaterThanOrEqualTo(2)),
      );
      semantics.dispose();

      // Drag "Call plumber" by its handle above "Email Sara".
      final handle = find.byKey(const ValueKey('today-drag-f2'));
      final target = tester.getTopLeft(find.text('Email Sara')).dy;
      final gesture = await tester.startGesture(tester.getCenter(handle));
      await tester.pump(const Duration(milliseconds: 50));
      final distance = target - tester.getCenter(handle).dy;
      for (var step = 0; step < 10; step++) {
        await gesture.moveBy(Offset(0, distance / 10));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await gesture.up();
      await tester.pumpAndSettle();

      expect(shownOrder(tester, titles), [
        'Call plumber',
        'Email Sara',
        'Buy milk',
      ]);
      expect(await savedOrder(), ['Call plumber', 'Email Sara', 'Buy milk']);
      expect(env.prefs.getString('action_priority_mode'), isNull);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('a single task has no drag handle', (tester) async {
      await seedFocus(['Email Sara']);
      await pumpDo(tester);
      await openToday(tester);
      expect(find.text('Email Sara'), findsOneWidget);
      expect(find.bySemanticsLabel('Drag to reorder'), findsNothing);
    });

    testWidgets('dragging while Highest priority first is on turns it off', (
      tester,
    ) async {
      await env.prefs.setString('action_priority_mode', 'highestFirst');
      await seedFocus(titles);
      await pumpDo(tester);
      await openToday(tester);
      // High priority shows first: Call plumber, Email Sara, Buy milk.
      expect(shownOrder(tester, titles), [
        'Call plumber',
        'Email Sara',
        'Buy milk',
      ]);

      // Move "Buy milk" to the top of what is shown.
      tester
          .widget<ReorderableListView>(find.byType(ReorderableListView))
          .onReorderItem!(2, 0);
      await tester.pumpAndSettle();

      expect(
        env.prefs.getString('action_priority_mode'),
        ActionPriorityMode.usualOrder.name,
      );
      expect(
        find.text('Highest priority first is off, so your order is kept.'),
        findsOneWidget,
      );
      const dragged = ['Buy milk', 'Call plumber', 'Email Sara'];
      expect(shownOrder(tester, titles), dragged);
      expect(await savedOrder(), dragged);
      // Priority labels stay on: only the sort changed.
      expect(find.text('Priority: High'), findsOneWidget);
    });
  });

  testWidgets('the chosen view is remembered', (tester) async {
    await pumpDo(tester);
    await openToday(tester);
    expect(env.prefs.getString('do_view'), 'today');
  });

  testWidgets('the daily plan clears un-kept carry-over, with Undo', (
    tester,
  ) async {
    final yesterday = now.subtract(const Duration(days: 1));
    await items.upsertAll([
      anItem(id: 'keep', title: 'Book flights', status: ItemStatus.nextAction),
      anItem(id: 'drop', title: 'Fix the gate', status: ItemStatus.nextAction),
      anItem(id: 'new', title: 'Water plants', status: ItemStatus.nextAction),
    ]);
    await items.setFocusedAt({'keep': yesterday, 'drop': yesterday});

    await pumpDo(tester);
    await openToday(tester);
    // The plan card carries the carry-over line; no separate banner.
    expect(find.text('2 from earlier need a decision'), findsOneWidget);
    expect(find.text('Review'), findsNothing);
    expect(find.textContaining('Star next actions'), findsNothing);

    await tester.tap(find.text('Plan today'));
    await tester.pumpAndSettle();
    expect(find.text('From earlier'), findsOneWidget);
    expect(planCount('Nothing focused yet'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Add Book flights to Today'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Add Water plants to Today'));
    await tester.pumpAndSettle();
    expect(planCount('2 focused for today'), findsOneWidget);
    // Kept rows stay in place rather than jumping sections.
    expect(find.text('Book flights'), findsOneWidget);

    await tester.tap(find.text('Start my day'));
    await tester.pumpAndSettle();
    expect(find.text('Day planned · 1 item back on its list'), findsOneWidget);
    expect((await items.getById('drop'))!.focusedAt, isNull);
    expect((await items.getById('keep'))!.focusedAt, now);
    expect((await items.getById('new'))!.focusedAt, now);
    final reviews = await ReviewRepository(env.db).all();
    expect(reviews.single.type, ReviewType.daily);
    expect(reviews.single.completedAt, now);

    // Back on Today: planned, so no plan card or carry-over line.
    expect(find.text('Plan your day'), findsNothing);
    expect(find.textContaining('from earlier need'), findsNothing);
    expect(find.text('Book flights'), findsOneWidget);
    expect(find.text('Water plants'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await items.getById('drop'))!.focusedAt, yesterday);
  });

  testWidgets(
    'Today after planning with nothing focused shows the empty state',
    (tester) async {
      await ReviewRepository(env.db).insert(
        ReviewLog(
          id: 'd',
          type: ReviewType.daily,
          startedAt: now,
          completedAt: now,
        ),
      );
      await pumpDo(tester);
      await openToday(tester);
      expect(find.text('Nothing focused yet'), findsOneWidget);
      expect(find.text('Plan today'), findsOneWidget);
    },
  );

  testWidgets('calendar band items have no star and carry a count', (
    tester,
  ) async {
    await items.upsertAll([
      anItem(
        id: 'cal',
        title: 'Dentist',
        status: ItemStatus.calendar,
        dueAt: DateTime(2026, 5, 14, 15),
      ),
      anItem(id: 'a', title: 'Email Sara', status: ItemStatus.nextAction),
    ]);
    await pumpDo(tester);
    await openToday(tester);
    expect(find.textContaining('Calendar ·'), findsOneWidget);
    expect(find.textContaining('due today & overdue'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Dentist'), findsOneWidget);
    expect(find.bySemanticsLabel('Add Dentist to Today'), findsNothing);
    expect(find.bySemanticsLabel('Remove Dentist from Today'), findsNothing);
  });

  testWidgets('the plan shows calendar items read-only, not as carry-over', (
    tester,
  ) async {
    final yesterday = now.subtract(const Duration(days: 1));
    await items.upsertAll([
      anItem(
        id: 'cal',
        title: 'Dentist',
        status: ItemStatus.calendar,
        dueAt: DateTime(2026, 5, 14, 15),
      ),
      anItem(id: 'a', title: 'Email Sara', status: ItemStatus.nextAction),
    ]);
    // A stale star on a band item must not read as carry-over.
    await items.setFocusedAt({'cal': yesterday});
    await pumpDo(tester);
    await openToday(tester);
    expect(find.textContaining('from earlier need'), findsNothing);
    expect(find.text('Plan your day'), findsOneWidget);

    await tester.tap(find.text('Plan today'));
    await tester.pumpAndSettle();
    expect(find.text('From earlier'), findsNothing);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('On Today'), findsOneWidget);
    expect(find.bySemanticsLabel('Add Dentist to Today'), findsNothing);
    expect(planCount('Nothing focused yet'), findsOneWidget);

    await tester.tap(find.text('Dentist'));
    await tester.pumpAndSettle();
    expect(find.text('item'), findsOneWidget);
  });

  testWidgets('a calendar item completed today counts as done', (tester) async {
    await items.upsert(
      anItem(
        id: 'cal',
        title: 'Dentist',
        status: ItemStatus.calendar,
        dueAt: DateTime(2026, 5, 14, 15),
      ),
    );
    await items.markCompleted('cal', now);
    await ReviewRepository(env.db).insert(
      ReviewLog(
        id: 'd',
        type: ReviewType.daily,
        startedAt: now,
        completedAt: now,
      ),
    );
    await pumpDo(tester);
    await openToday(tester);
    expect(find.text('1 done today'), findsOneWidget);
  });

  Future<void> seedPlanMetadata() async {
    final projects = ProjectRepository(env.db);
    for (final (id, title) in [
      ('web', 'Website redesign and customer onboarding'),
      ('kitchen', 'Kitchen renovation and appliance installation'),
    ]) {
      await projects.upsert(
        Project(
          id: id,
          title: title,
          status: ProjectStatus.active,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    await ContextRepository(env.db).upsert(
      const GtdContext(
        id: 'office',
        name: '@office',
        icon: 'work',
        color: 0xFF1E88E5,
      ),
    );
    await items.upsertAll([
      anItem(
        id: 'waiting',
        title: 'Confirm delivery',
        status: ItemStatus.waiting,
        projectId: 'kitchen',
        waitingOn: 'Alex',
        deferUntil: DateTime(2026, 5, 13),
        dueAt: DateTime(2026, 5, 15),
      ),
      anItem(
        id: 'scheduled',
        title: 'Installation appointment',
        status: ItemStatus.calendar,
        projectId: 'kitchen',
        dueAt: DateTime(2026, 5, 16, 15, 30),
      ),
      anItem(
        id: 'calendar',
        title: 'Client meeting',
        status: ItemStatus.calendar,
        projectId: 'web',
        dueAt: DateTime(2026, 5, 14, 10),
      ),
      anItem(
        id: 'follow',
        title: 'Check approval',
        status: ItemStatus.waiting,
        projectId: 'web',
        waitingOn: 'Sam',
        dueAt: DateTime(2026, 5, 14),
      ),
      anItem(
        id: 'available',
        title: 'Prepare proposal',
        status: ItemStatus.nextAction,
        projectId: 'web',
        contextId: 'office',
        deferUntil: DateTime(2026, 5, 14),
      ).copyWith(timeEstimateMinutes: 25),
      anItem(
        id: 'next',
        title: 'Prepare proposal',
        status: ItemStatus.nextAction,
        projectId: 'kitchen',
        isTwoMin: true,
      ),
      anItem(
        id: 'plain',
        title: 'Standalone action',
        status: ItemStatus.nextAction,
      ),
    ]);
    await items.setFocusedAt({
      'waiting': now.subtract(const Duration(days: 1)),
      'scheduled': now.subtract(const Duration(days: 1)),
    });
  }

  Finder planRow(String id) => find.byKey(ValueKey('plan-$id'));
  Finder rowText(String id, Pattern text) =>
      find.descendant(of: planRow(id), matching: find.textContaining(text));

  testWidgets('planning rows identify projects and preserve date meanings', (
    tester,
  ) async {
    await seedPlanMetadata();
    // A tall viewport lets this test inspect all sections and their ordering.
    await tester.binding.setSurfaceSize(const Size(600, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(tester, const DailyPlanScreen(), env: env);
    await tester.pumpAndSettle();
    expect(rowText('available', 'Website redesign'), findsOneWidget);
    expect(rowText('next', 'Kitchen renovation'), findsOneWidget);
    expect(rowText('available', '@office'), findsOneWidget);
    expect(rowText('available', '25 min'), findsOneWidget);
    expect(rowText('available', 'Starts'), findsOneWidget);
    expect(rowText('available', 'Due'), findsNothing);
    expect(rowText('next', '2 min'), findsOneWidget);
    expect(rowText('waiting', 'Waiting on Alex'), findsOneWidget);
    expect(rowText('waiting', 'Follow up'), findsOneWidget);
    expect(rowText('waiting', 'Due'), findsOneWidget);
    expect(rowText('waiting', 'Starts'), findsNothing);
    expect(rowText('scheduled', 'Scheduled'), findsOneWidget);
    expect(rowText('scheduled', '3:30'), findsOneWidget);
    expect(rowText('scheduled', 'PM'), findsOneWidget);
    expect(rowText('calendar', 'Website redesign'), findsOneWidget);
    expect(rowText('calendar', 'Scheduled'), findsOneWidget);
    expect(rowText('calendar', 'On Today'), findsOneWidget);
    expect(
      find.descendant(
        of: planRow('calendar'),
        matching: find.byType(FocusStar),
      ),
      findsNothing,
    );
    expect(rowText('follow', 'Waiting on Sam'), findsOneWidget);
    expect(rowText('follow', 'Follow up'), findsOneWidget);
    expect(
      find.descendant(of: planRow('plain'), matching: find.byType(Text)),
      findsOneWidget,
    );
    final sections = [
      'From earlier',
      'Calendar',
      'Waiting follow-ups',
      'Available from today',
      'Next actions',
    ];
    for (var i = 1; i < sections.length; i++) {
      expect(
        tester.getTopLeft(find.text(sections[i])).dy,
        greaterThan(tester.getTopLeft(find.text(sections[i - 1])).dy),
      );
    }
  });

  testWidgets('a planning row names a step section after its project', (
    tester,
  ) async {
    await seedPlanMetadata();
    await ProjectSectionRepository(
      env.db,
    ).create('kitchen', 'Cabinets', id: 'cabinets');
    final next = (await items.getById('next'))!;
    await items.upsert(next.copyWith(sectionId: 'cabinets'));
    await tester.binding.setSurfaceSize(const Size(600, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(tester, const DailyPlanScreen(), env: env);
    await tester.pumpAndSettle();

    final label = find.descendant(
      of: planRow('next'),
      matching: find.byType(ItemMetadataLabel),
    );
    expect(tester.widget<ItemMetadataLabel>(label.first).suffix, 'Cabinets');
    expect(rowText('next', 'Cabinets'), findsOneWidget);
    expect(rowText('available', ' › '), findsNothing);
  });

  testWidgets('opening a planning row and starring it are independent', (
    tester,
  ) async {
    await seedPlanMetadata();
    await pumpDo(tester);
    await openToday(tester);
    await tester.tap(find.text('Plan today'));
    await tester.pumpAndSettle();
    final star = find.descendant(
      of: planRow('waiting'),
      matching: find.byType(FocusStar),
    );
    final semantics = tester.ensureSemantics();
    await tester.pump();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Start my day')).value,
      'Nothing focused yet',
    );
    expect(
      tester.getSemantics(
        find.bySemanticsLabel(
          'Add Confirm delivery, Kitchen renovation and appliance installation, '
          'Waiting on Alex, Follow up Wed, May 13, Due Fri, May 15 to Today',
        ),
      ),
      matchesSemantics(
        label:
            'Add Confirm delivery, Kitchen renovation and appliance installation, '
            'Waiting on Alex, Follow up Wed, May 13, Due Fri, May 15 to Today',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasToggledState: true,
        hasTapAction: true,
      ),
    );
    await tester.tap(star);
    await tester.pumpAndSettle();
    expect((await items.getById('waiting'))!.focusedAt, now);
    expect(find.text('Start my day'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Start my day')).value,
      '1 focused for today',
    );
    semantics.dispose();
    await tester.tap(rowText('waiting', 'Confirm delivery'));
    await tester.pumpAndSettle();
    expect(find.text('item'), findsOneWidget);
    expect((await items.getById('waiting'))!.focusedAt, now);
    // Returning from details uses live content without moving carry-over rows.
    final current = (await items.getById('waiting'))!;
    await items.upsert(
      current.copyWith(title: 'Updated delivery', projectId: 'web'),
    );
    GoRouter.of(tester.element(find.text('item'))).pop();
    await tester.pumpAndSettle();
    expect(rowText('waiting', 'Updated delivery'), findsOneWidget);
    expect(rowText('waiting', 'Website redesign'), findsOneWidget);
    expect((await items.getById('waiting'))!.focusedAt, now);
  });

  group('estimated total', () {
    final totalLine = find.byKey(const ValueKey('today-estimate-total'));
    final planTotal = find.byKey(const ValueKey('plan-estimate-total'));

    Future<void> seedFocused({bool withEstimates = true}) async {
      await items.upsert(
        anItem(
          id: 'long',
          title: 'Write report',
          status: ItemStatus.nextAction,
        ).copyWith(
          focusedAt: now,
          timeEstimateMinutes: withEstimates ? 115 : null,
        ),
      );
      await items.upsert(
        anItem(
          id: 'quick',
          title: 'Reply to Ann',
          status: ItemStatus.nextAction,
          isTwoMin: withEstimates,
        ).copyWith(focusedAt: now),
      );
      await items.upsert(
        anItem(
          id: 'untimed',
          title: 'Tidy desk',
          status: ItemStatus.nextAction,
        ).copyWith(focusedAt: now),
      );
      // Done work no longer counts toward what is left today.
      await items.upsert(
        anItem(
          id: 'done',
          title: 'Pay rent',
          status: ItemStatus.done,
          completedAt: now,
        ).copyWith(focusedAt: now, timeEstimateMinutes: 60),
      );
    }

    testWidgets('Today shows the open starred total under Focus', (
      tester,
    ) async {
      await seedFocused();
      await pumpDo(tester);
      await openToday(tester);
      expect(totalLine, findsOneWidget);
      expect(find.text('≈ 1 h 57 min · 1 without estimate'), findsOneWidget);
      expect(
        tester.getTopLeft(totalLine).dy,
        greaterThan(tester.getBottomLeft(find.text('Focus')).dy),
      );
      expect(
        find.bySemanticsLabel(
          'Estimated: about 1 hour 57 minutes, 1 without estimate',
        ),
        findsOneWidget,
      );

      // Completing the long task drops it from the total.
      await items.markCompleted('long', now);
      await tester.pumpAndSettle();
      expect(find.text('≈ 2 min · 1 without estimate'), findsOneWidget);
    });

    testWidgets('Today hides the total when nothing has an estimate', (
      tester,
    ) async {
      await seedFocused(withEstimates: false);
      await pumpDo(tester);
      await openToday(tester);
      expect(find.text('Tidy desk'), findsOneWidget);
      expect(totalLine, findsNothing);
      expect(find.textContaining('without estimate'), findsNothing);
    });

    testWidgets('the daily plan shows the running total under its intro', (
      tester,
    ) async {
      await seedFocused();
      await pumpApp(tester, const DailyPlanScreen(), env: env);
      await tester.pumpAndSettle();
      final l = await AppLocalizations.delegate.load(const Locale('en'));
      expect(
        tester.getTopLeft(planTotal).dy,
        greaterThan(tester.getBottomLeft(find.text(l.planTodayIntro)).dy),
      );
      expect(
        find.bySemanticsLabel(
          'Estimated: about 1 hour 57 minutes, 1 without estimate',
        ),
        findsOneWidget,
      );
      expect(find.text('≈ 1 h 57 min · 1 without estimate'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Start my day')).value,
        '3 focused for today, '
        'Estimated: about 1 hour 57 minutes, 1 without estimate',
      );

      // Unstarring updates the running total.
      Finder star(String id) =>
          find.descendant(of: planRow(id), matching: find.byType(FocusStar));
      await tester.ensureVisible(star('quick'));
      await tester.tap(star('quick'));
      await tester.pumpAndSettle();
      expect(find.text('≈ 1 h 55 min · 1 without estimate'), findsOneWidget);
      await tester.ensureVisible(star('long'));
      await tester.tap(star('long'));
      await tester.pumpAndSettle();
      expect(planTotal, findsNothing);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Start my day')).value,
        '1 focused for today',
      );
    });

    for (final locale in [const Locale('en'), const Locale('de')]) {
      testWidgets('the total fits a 320px phone at 3x ${locale.languageCode} '
          'text', (tester) async {
        await tester.binding.setSurfaceSize(const Size(320, 568));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await seedFocused();
        await pumpApp(
          tester,
          const DailyPlanScreen(),
          env: env,
          locale: locale,
          textScaler: const TextScaler.linear(3),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(planTotal, 100, maxScrolls: 50);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(planTotal, findsOneWidget);
        expect(tester.getRect(planTotal).left, greaterThanOrEqualTo(0));
        expect(tester.getRect(planTotal).right, lessThanOrEqualTo(320));
        expect(
          tester.getSize(find.byType(FilledButton)).height,
          lessThan(568 / 2),
          reason: 'Keep most of the small viewport available to cards',
        );
      });
    }
  });

  for (final scale in [1.0, 3.0]) {
    for (final locale in [const Locale('en'), const Locale('de')]) {
      testWidgets(
        'rich planning cards fit a 320px phone at ${scale}x ${locale.languageCode} text',
        (tester) async {
          await tester.binding.setSurfaceSize(const Size(320, 568));
          addTearDown(() => tester.binding.setSurfaceSize(null));
          await seedPlanMetadata();
          await pumpApp(
            tester,
            const DailyPlanScreen(),
            env: env,
            locale: locale,
            textScaler: TextScaler.linear(scale),
          );
          await tester.pumpAndSettle();
          for (final id in [
            'waiting',
            'scheduled',
            'calendar',
            'follow',
            'available',
            'next',
            'plain',
          ]) {
            await tester.scrollUntilVisible(planRow(id), 150, maxScrolls: 100);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: 'Layout of $id');
            final row = planRow(id);
            for (final text
                in find
                    .descendant(of: row, matching: find.byType(Text))
                    .evaluate()) {
              final rect = tester.getRect(find.byWidget(text.widget));
              expect(rect.left, greaterThanOrEqualTo(0));
              expect(rect.right, lessThanOrEqualTo(320));
            }
            if (id != 'calendar') {
              final star = find.descendant(
                of: row,
                matching: find.byType(FocusStar),
              );
              expect(tester.getSize(star), const Size(48, 48));
              final labels = find.descendant(
                of: row,
                matching: find.byType(ItemMetadataLabel),
              );
              if (labels.evaluate().isNotEmpty) {
                expect(
                  tester.getTopLeft(labels.first).dy,
                  greaterThanOrEqualTo(tester.getBottomRight(star).dy),
                  reason: 'Metadata must not overlap the star touch target',
                );
              }
            }
          }
          final l = await AppLocalizations.delegate.load(locale);
          expect(find.text(l.planStartDay).hitTestable(), findsOneWidget);
          expect(planCount(l.planFocusedCount(0)), findsOneWidget);
          expect(find.text(l.planFocusedCount(0)), findsNothing);
          expect(
            tester.getSize(find.byType(FilledButton)).height,
            lessThan(568 / 2),
            reason: 'Keep most of the small viewport available to cards',
          );
        },
      );
    }
  }
}
