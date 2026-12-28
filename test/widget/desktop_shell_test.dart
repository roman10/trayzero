import 'dart:async';
import 'dart:ui' show AppExitResponse, Tristate;

import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/application/sync/sync_controller.dart';
import 'package:cleartray/application/sync/sync_providers.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/secret_store.dart';
import 'package:cleartray/core/sync_location.dart';
import 'package:cleartray/data/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/capture/capture_sheet.dart';
import 'package:cleartray/features/common/desktop_capture_scope.dart';
import 'package:cleartray/features/common/item_list_keys.dart';
import 'package:cleartray/features/common/item_list_status_bar.dart';
import 'package:cleartray/features/common/keyboard_shortcut_actions.dart';
import 'package:cleartray/features/contexts/contexts_screen.dart';
import 'package:cleartray/features/engage/engage_controller.dart';
import 'package:cleartray/features/engage/today_controller.dart';
import 'package:cleartray/features/inbox/inbox_screen.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/features/process/clarify_one_screen.dart';
import 'package:cleartray/features/projects/project_detail_screen.dart';
import 'package:cleartray/features/projects/projects_screen.dart';
import 'package:cleartray/features/review/reference_library.dart';
import 'package:cleartray/features/review/review_list_screen.dart';
import 'package:cleartray/features/review/weekly_review_screen.dart';
import 'package:cleartray/features/settings/settings_controller.dart'
    show sharedPreferencesProvider;
import 'package:cleartray/features/settings/settings_screen.dart';
import 'package:cleartray/features/shell/desktop_sidebar.dart';
import 'package:cleartray/features/shell/desktop_sidebar_controller.dart';
import 'package:cleartray/features/shell/desktop_toolbar.dart';
import 'package:cleartray/features/sync/sync_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';
import '../support/sync_sim.dart';

void main() {
  const mac = TargetPlatformVariant({TargetPlatform.macOS});
  const desktop = TargetPlatformVariant({
    TargetPlatform.macOS,
    TargetPlatform.windows,
    TargetPlatform.linux,
  });
  final now = DateTime(2026, 5, 14, 9);

  Future<ProviderContainer> boot(
    WidgetTester tester, {
    Size size = const Size(1280, 800),
    bool todayEnabled = false,
    String? locale,
    List<Override> overrides = const [],
    Future<void> Function(ProviderContainer)? seed,
  }) async {
    ReceiveSharingIntent.setMockValues(
      initialMedia: [],
      mediaStream: const Stream.empty(),
    );
    final env = await TestEnv.create(
      now: now,
      prefsValues: {
        'onboarding_complete_v1': true,
        'reference_tab_enabled_v1': false,
        'today_enabled': todayEnabled,
        'app_locale': ?locale,
      },
    );
    addTearDown(env.dispose);
    final container = env.container(overrides);
    await seed?.call(container);
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TrayzeroApp(),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  /// A small system: two Inbox items, next actions in two contexts, one
  /// waiting, one someday, one dated, an area with a moving project and an
  /// unfiled project with nothing to do.
  Future<void> seedSystem(ProviderContainer c) async {
    final contexts = c.read(contextRepositoryProvider);
    await contexts.upsert(
      const GtdContext(
        id: 'calls',
        name: '@Calls',
        icon: 'phone',
        color: 0,
        sortOrder: 0,
      ),
    );
    await contexts.upsert(
      const GtdContext(
        id: 'home',
        name: '@Home',
        icon: 'home',
        color: 0,
        sortOrder: 1,
      ),
    );
    await c
        .read(areaRepositoryProvider)
        .upsert(const Area(id: 'work', name: 'Work'));
    final projects = c.read(projectRepositoryProvider);
    await projects.upsert(
      Project(
        id: 'site',
        title: 'Launch site',
        status: ProjectStatus.active,
        areaId: 'work',
        createdAt: now,
        updatedAt: now,
      ),
    );
    await projects.upsert(
      Project(
        id: 'taxes',
        title: 'File taxes',
        status: ProjectStatus.active,
        createdAt: now,
        updatedAt: now,
      ),
    );
    final items = c.read(itemRepositoryProvider);
    for (final item in [
      anItem(id: 'in1', title: 'Loose thought'),
      anItem(id: 'in2', title: 'Another thought'),
      anItem(
        id: 'call',
        title: 'Call Sam',
        status: ItemStatus.nextAction,
        contextId: 'calls',
      ),
      anItem(
        id: 'call2',
        title: 'Call the bank',
        status: ItemStatus.nextAction,
        contextId: 'calls',
      ),
      anItem(
        id: 'sweep',
        title: 'Sweep porch',
        status: ItemStatus.nextAction,
        contextId: 'home',
      ),
      anItem(
        id: 'copy',
        title: 'Write copy',
        status: ItemStatus.nextAction,
        projectId: 'site',
      ),
      anItem(
        id: 'wait',
        title: 'Logo from Ana',
        status: ItemStatus.waiting,
        waitingOn: 'Ana',
      ),
      anItem(id: 'boat', title: 'Learn to sail', status: ItemStatus.someday),
      anItem(
        id: 'dentist',
        title: 'Dentist',
        status: ItemStatus.calendar,
        dueAt: DateTime(2026, 5, 16, 10),
      ),
    ]) {
      await items.upsert(item);
    }
  }

  final sidebar = find.byType(DesktopSidebar);
  Finder inSidebar(String text) =>
      find.descendant(of: sidebar, matching: find.text(text));

  /// The texts of the sidebar row labelled [label], label first.
  List<String> row(WidgetTester tester, String label) {
    final ink = find
        .ancestor(of: inSidebar(label), matching: find.byType(InkWell))
        .first;
    return [
      for (final text in tester.widgetList<Text>(
        find.descendant(of: ink, matching: find.byType(Text)),
      ))
        text.data ?? '',
    ];
  }

  bool selected(WidgetTester tester, String label) =>
      tester
          .getSemantics(
            find
                .ancestor(of: inSidebar(label), matching: find.byType(InkWell))
                .first,
          )
          .getSemanticsData()
          .flagsCollection
          .isSelected ==
      Tristate.isTrue;

  Finder captureField() => find.byKey(desktopCaptureFieldKey);

  /// The sidebar foot's Settings button: an icon, named by its tooltip.
  final settingsButton = find.descendant(
    of: sidebar,
    matching: find.byIcon(Icons.tune),
  );

  /// The page bars on screen: one per page, or one per pane.
  final bars = find.byType(DesktopToolbar);
  Finder inBar(Finder what) => find.descendant(of: bars, matching: what);

  String location(ProviderContainer c) =>
      c.read(routerProvider).state.uri.toString();

  testWidgets('the sidebar shows the whole system with live counts', (
    tester,
  ) async {
    final container = await boot(tester, seed: seedSystem);
    expect(sidebar, findsOneWidget);
    expect(find.byType(NavigationRail).hitTestable(), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);

    expect(row(tester, 'Inbox'), ['Inbox', '2']);
    // Today is off by default.
    expect(inSidebar('Today'), findsNothing);
    expect(row(tester, 'Next actions'), ['Next actions', '4']);
    expect(row(tester, 'Calendar'), ['Calendar', '1']);
    expect(row(tester, 'Waiting for'), ['Waiting for', '1']);
    expect(row(tester, 'Projects'), ['Projects', '2']);
    expect(row(tester, 'Someday / Maybe'), ['Someday / Maybe', '1']);
    expect(row(tester, 'Reference'), ['Reference']);

    expect(inSidebar('Contexts'), findsOneWidget);
    expect(row(tester, 'Calls'), ['@', 'Calls', '2']);
    expect(row(tester, 'Home'), ['@', 'Home', '1']);

    expect(inSidebar('Active projects'), findsOneWidget);
    expect(inSidebar('Work'), findsOneWidget);
    expect(row(tester, 'Launch site'), ['Launch site', '1']);
    expect(inSidebar('Unfiled'), findsOneWidget);
    // A project with nothing to do gets a hollow marker instead of a count.
    expect(row(tester, 'File taxes'), ['File taxes']);
    final hollow = find.descendant(
      of: sidebar,
      matching: find.byTooltip('No next action defined'),
    );
    expect(hollow, findsOneWidget);
    BoxDecoration marker(Finder within) =>
        tester
                .widget<Container>(
                  find
                      .descendant(
                        of: within,
                        matching: find.byWidgetPredicate(
                          (w) =>
                              w is Container &&
                              w.constraints?.maxWidth == 8 &&
                              w.decoration is BoxDecoration,
                        ),
                      )
                      .first,
                )
                .decoration!
            as BoxDecoration;
    expect(marker(hollow).color, isNull);
    expect(marker(hollow).border, isNotNull);
    expect(
      marker(
        find
            .ancestor(
              of: find.text('Launch site'),
              matching: find.byType(InkWell),
            )
            .first,
      ).color,
      isNotNull,
    );
    // No red dot: nothing in the sidebar is drawn in the error colour.
    final scheme = Theme.of(tester.element(sidebar)).colorScheme;
    expect(
      find.descendant(
        of: sidebar,
        matching: find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration! as BoxDecoration).color == scheme.error,
        ),
      ),
      findsNothing,
    );

    // Counts follow the data.
    await container
        .read(itemRepositoryProvider)
        .upsert(anItem(id: 'in3', title: 'Third thought'));
    await tester.pumpAndSettle();
    expect(row(tester, 'Inbox'), ['Inbox', '3']);

    // The foot: Weekly review and Settings, with no sync line while sync is
    // off.
    expect(inSidebar('Weekly review'), findsOneWidget);
    expect(settingsButton, findsOneWidget);
    expect(
      find.descendant(of: sidebar, matching: find.byTooltip('Settings (⌘,)')),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Settings'), findsWidgets);
    expect(inSidebar('⌘,'), findsOneWidget);
    expect(inSidebar('Not synced yet'), findsNothing);
  }, variant: mac);

  group('sidebar area folds', () {
    final workHeading = find.byKey(const Key('sidebar-area-work'));
    List<String>? saved(ProviderContainer c, String key) =>
        c.read(sharedPreferencesProvider).getStringList(key);
    Tristate expanded(WidgetTester tester, Finder heading) =>
        tester.getSemantics(heading).flagsCollection.isExpanded;

    testWidgets('fold with a count, are remembered apart from the page, and '
        'open for the selected project', (tester) async {
      final container = await boot(tester, seed: seedSystem);
      // Two projects: every area starts open.
      expect(row(tester, 'Work'), ['Work', '1']);
      expect(expanded(tester, workHeading), Tristate.isTrue);
      expect(inSidebar('Launch site'), findsOneWidget);

      await tester.tap(workHeading);
      await tester.pumpAndSettle();
      expect(inSidebar('Launch site'), findsNothing);
      expect(inSidebar('Work'), findsOneWidget);
      expect(expanded(tester, workHeading), Tristate.isFalse);
      expect(saved(container, 'sidebar_folded_areas_v1'), ['work']);
      expect(saved(container, 'projects_folded_areas_v1'), isNull);

      // Opening its project shows the area open, without changing the
      // saved fold.
      container.read(routerProvider).go('/project/site');
      await tester.pumpAndSettle();
      expect(inSidebar('Launch site'), findsOneWidget);
      expect(selected(tester, 'Launch site'), isTrue);
      expect(saved(container, 'sidebar_folded_areas_v1'), ['work']);

      // Folding it again is the user's call.
      await tester.tap(workHeading);
      await tester.pumpAndSettle();
      expect(inSidebar('Launch site'), findsNothing);
      await tester.tap(workHeading);
      await tester.pumpAndSettle();
      expect(inSidebar('Launch site'), findsOneWidget);
      expect(saved(container, 'sidebar_folded_areas_v1'), isEmpty);
    }, variant: mac);

    testWidgets('many projects start folded, but for the selected one\'s '
        'area', (tester) async {
      final container = await boot(
        tester,
        // Tall enough for the open area and the headings below it.
        size: const Size(1280, 1400),
        seed: (c) async {
          await seedSystem(c);
          await c
              .read(areaRepositoryProvider)
              .upsert(const Area(id: 'home', name: 'Household'));
          for (var i = 0; i < 12; i++) {
            await c
                .read(projectRepositoryProvider)
                .upsert(
                  Project(
                    id: 'h$i',
                    title: 'Home project $i',
                    status: ProjectStatus.active,
                    areaId: 'home',
                    createdAt: now,
                    updatedAt: now,
                  ),
                );
          }
        },
      );
      final homeHeading = find.byKey(const Key('sidebar-area-home'));
      expect(row(tester, 'Household'), ['Household', '12']);
      expect(expanded(tester, homeHeading), Tristate.isFalse);
      expect(expanded(tester, workHeading), Tristate.isFalse);
      expect(inSidebar('Home project 0'), findsNothing);
      expect(inSidebar('Launch site'), findsNothing);
      expect(saved(container, 'sidebar_folded_areas_v1'), isNull);

      container.read(routerProvider).go('/project/h3');
      await tester.pumpAndSettle();
      expect(inSidebar('Home project 3'), findsOneWidget);
      expect(inSidebar('Launch site'), findsNothing);

      // Unfolding Work keeps Home folded (it is only shown open for the
      // selected project) once the choice is saved.
      await tester.tap(workHeading);
      await tester.pumpAndSettle();
      expect(inSidebar('Launch site'), findsOneWidget);
      expect(saved(container, 'sidebar_folded_areas_v1'), ['_unfiled', 'home']);
      expect(inSidebar('Home project 3'), findsOneWidget);
      container.read(routerProvider).go('/inbox');
      await tester.pumpAndSettle();
      expect(inSidebar('Home project 3'), findsNothing);
      expect(inSidebar('Launch site'), findsOneWidget);
    }, variant: mac);
  });

  testWidgets('the Projects bar sorts by name; Recently changed reorders the '
      'page and the sidebar', (tester) async {
    final container = await boot(
      tester,
      size: const Size(1800, 900),
      seed: (c) async {
        await seedSystem(c);
        await c
            .read(projectRepositoryProvider)
            .upsert(
              Project(
                id: 'zine',
                title: 'Zine layout',
                status: ProjectStatus.active,
                areaId: 'work',
                createdAt: now,
                updatedAt: now.add(const Duration(hours: 1)),
              ),
            );
      },
    );
    await tester.tap(inSidebar('Projects'));
    await tester.pumpAndSettle();
    double top(Finder f) => tester.getTopLeft(f).dy;
    Finder onPage(String text) => find.descendant(
      of: find.byType(ProjectsScreen),
      matching: find.textContaining(text),
    );

    expect(inBar(find.text('Sort: Name')), findsOneWidget);
    // With room, the filter stays whole beside the sort and the field.
    expect(captureField(), findsOneWidget);
    expect(
      tester.getRect(find.byKey(const Key('projects-filter-none'))).height,
      moreOrLessEquals(28),
    );
    expect(top(onPage('Launch site')), lessThan(top(onPage('Zine layout'))));
    expect(
      top(inSidebar('Launch site')),
      lessThan(top(inSidebar('Zine layout'))),
    );

    await tester.tap(inBar(find.byKey(const Key('projects-sort'))));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('projects-sort-recentlyChanged')));
    await tester.pumpAndSettle();
    expect(inBar(find.text('Sort: Recently changed')), findsOneWidget);
    expect(top(onPage('Zine layout')), lessThan(top(onPage('Launch site'))));
    expect(
      top(inSidebar('Zine layout')),
      lessThan(top(inSidebar('Launch site'))),
    );
    expect(
      container
          .read(sharedPreferencesProvider)
          .getString('projects_sort_order_v1'),
      'recentlyChanged',
    );
    expect(tester.takeException(), isNull);
  }, variant: mac);

  testWidgets('Today is a sidebar row while it is turned on', (tester) async {
    final container = await boot(tester, todayEnabled: true);
    expect(row(tester, 'Today'), ['Today']);
    await tester.tap(inSidebar('Today'));
    await tester.pumpAndSettle();
    expect(location(container), '/do');
    expect(container.read(effectiveDoViewProvider), DoView.today);
    // The sidebar switches the views, so the page has no switch of its own.
    expect(find.byType(SegmentedButton<DoView>), findsNothing);

    await tester.tap(inSidebar('Next actions'));
    await tester.pumpAndSettle();
    expect(container.read(effectiveDoViewProvider), DoView.nextActions);
    expect(find.byType(SegmentedButton<DoView>), findsNothing);

    // Without the sidebar, the page keeps its switch.
    await tester.binding.setSurfaceSize(const Size(700, 600));
    await tester.pumpAndSettle();
    expect(sidebar, findsNothing);
    expect(find.byType(SegmentedButton<DoView>), findsOneWidget);
  }, variant: mac);

  testWidgets('Today counts what it lists: the Calendar band and the stars', (
    tester,
  ) async {
    await boot(
      tester,
      todayEnabled: true,
      seed: (c) => c
          .read(itemRepositoryProvider)
          .upsert(
            anItem(
              id: 'standup',
              title: 'Stand-up',
              status: ItemStatus.calendar,
              dueAt: DateTime(2026, 5, 14, 15),
            ),
          ),
    );
    expect(row(tester, 'Today'), ['Today', '1']);
    await tester.tap(inSidebar('Today'));
    await tester.pumpAndSettle();
    expect(find.text('Stand-up'), findsOneWidget);
    expect(inBar(find.text('1 open item')), findsOneWidget);
  }, variant: mac);

  testWidgets('a context row shows Next actions for that context', (
    tester,
  ) async {
    final container = await boot(tester, seed: seedSystem);
    await tester.tap(inSidebar('Calls'));
    await tester.pumpAndSettle();
    expect(location(container), '/do');
    expect(container.read(engageFilterProvider).contextId, 'calls');
    expect(find.text('Call Sam'), findsOneWidget);
    expect(find.text('Sweep porch'), findsNothing);
    expect(selected(tester, 'Calls'), isTrue);
    expect(selected(tester, 'Next actions'), isFalse);

    // Next actions itself is the whole list again.
    await tester.tap(inSidebar('Next actions'));
    await tester.pumpAndSettle();
    expect(container.read(engageFilterProvider).contextId, isNull);
    expect(find.text('Sweep porch'), findsOneWidget);
    expect(selected(tester, 'Next actions'), isTrue);
  }, variant: mac);

  testWidgets('sidebar rows open every list, project and the foot', (
    tester,
  ) async {
    final container = await boot(tester, seed: seedSystem);
    final router = container.read(routerProvider);

    await tester.tap(inSidebar('Calendar'));
    await tester.pumpAndSettle();
    expect(location(container), '/calendar');
    expect(find.byType(ReviewListScreen), findsOneWidget);
    expect(find.text('Dentist'), findsOneWidget);

    await tester.tap(inSidebar('Waiting for'));
    await tester.pumpAndSettle();
    expect(location(container), '/waiting');
    expect(find.text('Logo from Ana'), findsOneWidget);

    // An Item opens beside its list, with the sidebar still there.
    await tester.tap(find.text('Logo from Ana'));
    await tester.pumpAndSettle();
    expect(find.byType(ItemEditScreen), findsOneWidget);
    expect(find.byType(ReviewListScreen), findsOneWidget);
    expect(sidebar, findsOneWidget);
    await tester.tap(inSidebar('Someday / Maybe'));
    await tester.pumpAndSettle();
    expect(location(container), '/someday');
    expect(find.byType(ItemEditScreen), findsNothing);
    expect(find.text('Learn to sail'), findsOneWidget);

    await tester.tap(inSidebar('Reference'));
    await tester.pumpAndSettle();
    expect(find.byType(ReferenceLibrary), findsOneWidget);

    await tester.tap(inSidebar('Projects'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectsScreen), findsOneWidget);

    // A project opens over Projects, so Back still has somewhere to go.
    await tester.tap(inSidebar('Launch site'));
    await tester.pumpAndSettle();
    expect(location(container), '/project/site');
    expect(find.byType(ProjectDetailScreen), findsOneWidget);
    expect(router.canPop(), isTrue);
    expect(selected(tester, 'Launch site'), isTrue);
    expect(selected(tester, 'Projects'), isFalse);

    await tester.tap(inSidebar('Weekly review'));
    await tester.pumpAndSettle();
    // The review opens in the window, with the sidebar still beside it.
    expect(find.byType(WeeklyReviewScreen), findsOneWidget);
    expect(find.byType(DesktopSidebar), findsOneWidget);
    expect(selected(tester, 'Weekly review'), isTrue);

    await tester.tap(settingsButton);
    await tester.pumpAndSettle();
    expect(location(container), '/settings');
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: desktop);

  testWidgets('the foot shows a saved review step and the last finish', (
    tester,
  ) async {
    await boot(
      tester,
      seed: (c) async {
        final reviews = c.read(reviewRepositoryProvider);
        await reviews.insert(
          ReviewLog(
            id: 'done',
            type: ReviewType.weekly,
            startedAt: now.subtract(const Duration(days: 6, hours: 1)),
            completedAt: now.subtract(const Duration(days: 6)),
          ),
        );
        await reviews.insert(
          ReviewLog(
            id: 'open',
            type: ReviewType.weekly,
            startedAt: now.subtract(const Duration(hours: 2)),
            currentStep: WeeklyReviewStep.waiting,
          ),
        );
      },
    );
    expect(inSidebar('Step 4 of 7'), findsOneWidget);
    expect(inSidebar('Last finished 6 days ago'), findsOneWidget);
  }, variant: mac);

  testWidgets('the capture field adds each line to the Inbox and stays ready', (
    tester,
  ) async {
    final container = await boot(tester, seed: seedSystem);
    // The field replaces the floating Capture button (the Inbox beside the
    // sidebar is the Clarify workbench, which has none).
    expect(find.byType(InboxScreen), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);

    // ⌘N focuses the field instead of opening the capture sheet.
    final field = captureField();
    final focus = tester.widget<TextField>(field).focusNode!;
    expect(focus.hasFocus, isFalse);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();
    expect(find.byType(CaptureSheet), findsNothing);
    expect(focus.hasFocus, isTrue);

    await tester.enterText(field, 'Call the plumber @Calls\nBuy stamps 2099-03-05 at 5pm');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    final inbox = [
      for (final i in await container.read(itemRepositoryProvider).allActive())
        if (i.status == ItemStatus.inbox) i,
    ];
    final titles = {for (final i in inbox) i.title};
    expect(titles, containsAll(['Call the plumber', 'Buy stamps']));
    final plumber = inbox.firstWhere((i) => i.title == 'Call the plumber');
    expect(plumber.contextId, 'calls');
    expect(
      inbox.firstWhere((i) => i.title == 'Buy stamps').deferUntil,
      DateTime(2099, 3, 5, 17),
    );
    expect(tester.widget<TextField>(field).controller!.text, isEmpty);
    expect(focus.hasFocus, isTrue);
    expect(find.text('2 items added to inbox'), findsOneWidget);
    expect(row(tester, 'Inbox'), ['Inbox', '4']);

    // Undo takes the whole batch back (the snack bar's; Clarify's key hint
    // beside the Inbox says Undo too).
    await tester.tap(
      find.descendant(of: find.byType(SnackBar), matching: find.text('Undo')),
    );
    await tester.pumpAndSettle();
    expect(row(tester, 'Inbox'), ['Inbox', '2']);

    // A blank Enter adds nothing.
    await tester.enterText(field, '   ');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(row(tester, 'Inbox'), ['Inbox', '2']);
  }, variant: mac);

  testWidgets('quitting asks before dropping a capture field draft', (
    tester,
  ) async {
    await boot(tester);
    expect(await tester.binding.handleRequestAppExit(), AppExitResponse.exit);
    await tester.enterText(captureField(), 'Half a thought');
    var exit = tester.binding.handleRequestAppExit();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(await exit, AppExitResponse.cancel);
    expect(find.text('Half a thought'), findsOneWidget);

    exit = tester.binding.handleRequestAppExit();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(await exit, AppExitResponse.exit);
  }, variant: desktop);

  testWidgets('a quit with a hidden window raises it, and asks once', (
    tester,
  ) async {
    final events = <String>[];
    const channel = MethodChannel('app.trayzero/desktop_commands');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      events.add(
        '${call.method}:${find.text('Discard this capture?').evaluate().length}',
      );
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    await boot(tester);
    await tester.enterText(captureField(), 'Half a thought');

    final first = tester.binding.handleRequestAppExit();
    final second = tester.binding.handleRequestAppExit();
    await tester.pumpAndSettle();
    // Raised before any dialog existed, on both requests.
    expect(events, ['raiseWindow:0', 'raiseWindow:0']);
    expect(find.text('Discard this capture?'), findsOneWidget);
    expect(await second, AppExitResponse.cancel);

    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(await first, AppExitResponse.cancel);
    expect(find.text('Discard this capture?'), findsNothing);
  }, variant: desktop);

  testWidgets('narrow and short windows fall back to the side rail', (
    tester,
  ) async {
    final container = await boot(tester);
    container.read(routerProvider).go('/inbox');
    await tester.pumpAndSettle();
    final field = captureField();
    await tester.enterText(field, 'Half a thought');
    expect(find.byType(FloatingActionButton), findsNothing);

    for (final size in const [Size(780, 800), Size(1280, 470)]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpAndSettle();
      expect(sidebar, findsNothing, reason: '$size');
      expect(find.byType(NavigationRail).hitTestable(), findsOneWidget);
      expect(field.hitTestable(), findsNothing);
      // The floating button is back while the field is hidden.
      expect(find.byType(FloatingActionButton), findsOneWidget);
    }

    // Large text needs a wider window for the sidebar.
    await tester.binding.setSurfaceSize(const Size(1000, 800));
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(sidebar, findsNothing);
    tester.platformDispatcher.clearTextScaleFactorTestValue();
    await tester.pumpAndSettle();
    expect(sidebar, findsOneWidget);

    // The draft survives the round trip.
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field).controller!.text, 'Half a thought');
    expect(tester.takeException(), isNull);
  }, variant: desktop);

  testWidgets('the key-hint footer shows only beside the sidebar', (
    tester,
  ) async {
    // Seeded so every list has a row and its footer.
    final container = await boot(
      tester,
      seed: (c) async {
        final items = c.read(itemRepositoryProvider);
        for (final item in [
          anItem(id: 'n', title: 'Call Sam', status: ItemStatus.nextAction),
          anItem(
            id: 'c',
            title: 'Dentist',
            status: ItemStatus.calendar,
            dueAt: DateTime(2026, 5, 16, 10),
          ),
          anItem(
            id: 'w',
            title: 'Logo from Ana',
            status: ItemStatus.waiting,
            waitingOn: 'Ana',
          ),
          anItem(id: 's', title: 'Learn to sail', status: ItemStatus.someday),
          anItem(id: 'r', title: 'Lease', status: ItemStatus.reference),
        ]) {
          await items.upsert(item);
        }
      },
    );
    final router = container.read(routerProvider);
    const lists = ['/do', '/calendar', '/waiting', '/someday', '/reference'];
    Finder footer() => find.descendant(
      of: find.byType(ItemListStatusBar),
      matching: find.byType(Text),
    );

    for (final path in lists) {
      router.go(path);
      await tester.pumpAndSettle();
      expect(sidebar, findsOneWidget, reason: path);
      expect(footer(), findsWidgets, reason: path);
      expect(find.text('J'), findsOneWidget, reason: path);
    }

    // At 1000 px with larger text the window falls back to the rail: the
    // lists show as on a tablet, with no desktop footer.
    await tester.binding.setSurfaceSize(const Size(1000, 800));
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    for (final path in lists) {
      router.go(path);
      await tester.pumpAndSettle();
      expect(sidebar, findsNothing, reason: path);
      expect(find.byType(NavigationRail), findsOneWidget, reason: path);
      expect(footer(), findsNothing, reason: path);
      expect(find.text('J'), findsNothing, reason: path);
    }
    expect(tester.takeException(), isNull);
  }, variant: mac);

  testWidgets('⌘N opens the capture sheet while the sidebar is hidden', (
    tester,
  ) async {
    await boot(tester, size: const Size(700, 600));
    expect(sidebar, findsNothing);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();
    expect(find.byType(CaptureSheet), findsOneWidget);
  }, variant: mac);

  testWidgets('each page shows one bar: title, count, actions, capture and '
      'search', (tester) async {
    final container = await boot(tester, seed: seedSystem);
    final router = container.read(routerProvider);

    /// One bar with [title], the capture field and search; no app bar.
    void expectBar(
      String title, {
      String? count,
      List<String> tips = const [],
      bool captureButton = false,
    }) {
      expect(find.byType(AppBar), findsNothing, reason: title);
      expect(inBar(find.text(title)), findsOneWidget, reason: title);
      if (count != null) {
        expect(inBar(find.text(count)), findsOneWidget, reason: title);
      }
      for (final tip in tips) {
        expect(inBar(find.byTooltip(tip)), findsOneWidget, reason: tip);
      }
      if (captureButton) {
        expect(captureField(), findsNothing, reason: title);
        expect(
          inBar(find.byTooltip('Capture to Inbox (⌘N)')),
          findsOneWidget,
          reason: title,
        );
      } else {
        expect(captureField(), findsOneWidget, reason: title);
      }
      expect(find.byKey(desktopPaletteButtonKey), findsOneWidget);
      expect(
        tester.getSize(bars.first).height,
        desktopToolbarHeight,
        reason: title,
      );
    }

    expectBar(
      'Inbox',
      count: '2 items to clarify',
      tips: ['Select', 'How GTD works'],
    );
    // The section's icon sits before the title, in its GTD colour.
    expect(inBar(find.byIcon(Icons.inbox_outlined)), findsWidgets);
    // The floating Capture button gives way to the field, and the page's
    // search to the bar's (⌘K).
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(inBar(find.byType(SearchShortcutButton)), findsNothing);

    await tester.tap(inSidebar('Next actions'));
    await tester.pumpAndSettle();
    expectBar('Next actions', count: '4 actions');

    await tester.tap(inSidebar('Calls'));
    await tester.pumpAndSettle();
    expectBar('@Calls', count: '2 actions');

    await tester.tap(inSidebar('Waiting for'));
    await tester.pumpAndSettle();
    expectBar('Waiting for', count: '1 open item');

    await tester.tap(inSidebar('Projects'));
    await tester.pumpAndSettle();
    // The test font is wide: beside the filter, the sort and the find
    // field, the capture field gives way to its button, and the sort button
    // to its icon, rather than squeeze the filter.
    expectBar(
      'Projects',
      tips: ['Organize loose actions', 'Sort projects'],
      captureButton: true,
    );
    expect(inBar(find.byKey(const Key('projects-sort'))), findsOneWidget);
    expect(inBar(find.text('Sort: Name')), findsNothing);
    // The bar holds the filter, with its counts; the table leaves it there.
    String choice(String key) => (tester
        .widget<Text>(
          inBar(
            find.descendant(
              of: find.byKey(Key(key)),
              matching: find.byType(Text),
            ),
          ),
        )
        .textSpan!
        .toPlainText());
    expect(choice('projects-filter-all'), 'All 2');
    expect(choice('projects-filter-none'), 'No next action 1');
    expect(find.byKey(const Key('projects-table-summary')), findsNothing);
    // No warning colour anywhere on it.
    final scheme = Theme.of(tester.element(bars.first)).colorScheme;
    expect(
      find.descendant(
        of: bars.first,
        matching: find.byWidgetPredicate(
          (w) => w is Text && w.style?.color == scheme.error,
        ),
      ),
      findsNothing,
    );
    await tester.tap(find.byKey(const Key('projects-filter-none')));
    await tester.pumpAndSettle();
    expect(find.textContaining('File taxes'), findsWidgets);
    expect(
      find.descendant(
        of: find.byType(ProjectsScreen),
        matching: find.textContaining('Launch site'),
      ),
      findsNothing,
    );
    await tester.tap(find.byKey(const Key('projects-filter-all')));
    await tester.pumpAndSettle();

    await tester.tap(inSidebar('Reference'));
    await tester.pumpAndSettle();
    expectBar('Reference');

    await tester.tap(settingsButton);
    await tester.pumpAndSettle();
    expectBar('Settings');

    // A page pushed over its section: Back in the same bar, no count.
    await tester.tap(
      find.descendant(
        of: find.byType(SettingsScreen),
        matching: find.text('Contexts'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ContextsScreen), findsOneWidget);
    expect(sidebar.hitTestable(), findsOneWidget);
    expect(selected(tester, 'Weekly review'), isFalse);
    expectBar('Contexts');
    expect(inBar(find.byType(BackButton)), findsOneWidget);
    await tester.tap(inBar(find.byType(BackButton)));
    await tester.pumpAndSettle();
    expect(location(container), '/settings');
    expect(find.byType(ContextsScreen), findsNothing);
    expect(router.canPop(), isFalse);
    expect(tester.takeException(), isNull);
  }, variant: mac);

  testWidgets('a project and an item beside their list share one capture '
      'field; Back is in the bar', (tester) async {
    final container = await boot(tester, seed: seedSystem);
    await tester.tap(inSidebar('Launch site'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectDetailScreen), findsOneWidget);
    expect(find.byType(AppBar), findsNothing);
    expect(inBar(find.text('Launch site')), findsOneWidget);
    expect(captureField(), findsOneWidget);
    expect(find.byKey(desktopPaletteButtonKey), findsOneWidget);
    expect(container.read(routerProvider).canPop(), isTrue);
    // The outline's header keeps the project's actions and menu; the bar
    // shows the title once and no second menu.
    final header = find.byKey(const Key('project-outline-header'));
    expect(header, findsOneWidget);
    expect(
      find.descendant(of: header, matching: find.text('Launch site')),
      findsNothing,
    );
    expect(find.byKey(const Key('project-outline-menu')), findsOneWidget);
    expect(find.byKey(const Key('project-menu')), findsNothing);

    await tester.tap(inSidebar('Waiting for'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Logo from Ana'));
    await tester.pumpAndSettle();
    expect(find.byType(ItemEditScreen), findsOneWidget);
    // The list's bar and the inspector's line up; the field shows once.
    expect(bars, findsNWidgets(2));
    expect(tester.getTopLeft(bars.first).dy, tester.getTopLeft(bars.last).dy);
    expect(tester.getSize(bars.first).height, tester.getSize(bars.last).height);
    expect(captureField(), findsOneWidget);
    expect(find.byType(AppBar), findsNothing);
    expect(tester.takeException(), isNull);
  }, variant: mac);

  testWidgets('selection mode takes over the bar', (tester) async {
    await boot(tester, seed: seedSystem);
    await tester.tap(inBar(find.byTooltip('Select')));
    await tester.pumpAndSettle();
    expect(inBar(find.text('0 selected')), findsOneWidget);
    expect(inBar(find.byTooltip('Cancel')), findsOneWidget);
    expect(inBar(find.byTooltip('Delete')), findsOneWidget);
    expect(inBar(find.text('All')), findsOneWidget);
    // The section's title and count give way to the selection.
    expect(inBar(find.text('2 items to clarify')), findsNothing);
    expect(find.byType(AppBar), findsNothing);

    await tester.tap(inBar(find.text('All')));
    await tester.pumpAndSettle();
    expect(inBar(find.text('2 selected')), findsOneWidget);
    expect(inBar(find.text('None')), findsOneWidget);

    await tester.tap(inBar(find.byTooltip('Cancel')));
    await tester.pumpAndSettle();
    expect(inBar(find.text('Inbox')), findsOneWidget);
    expect(inBar(find.text('2 items to clarify')), findsOneWidget);
  }, variant: mac);

  group('a list\'s single keys', () {
    Future<void> key(WidgetTester tester, LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    Future<void> commandN(WidgetTester tester) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();
    }

    /// Opens the first next action beside the list with J.
    Future<(ProviderContainer, String)> openFirst(WidgetTester tester) async {
      // The window itself, which Clarify measures to stay in the shell.
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1280, 800);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final container = await boot(tester, seed: seedSystem);
      await tester.tap(inSidebar('Next actions'));
      await tester.pumpAndSettle();
      await key(tester, LogicalKeyboardKey.keyJ);
      expect(find.byType(ItemEditScreen), findsOneWidget);
      return (container, location(container));
    }

    final moveToProject = find.text('Move to project');
    const listKeys = [
      LogicalKeyboardKey.keyJ,
      LogicalKeyboardKey.keyK,
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.keyE,
      LogicalKeyboardKey.keyM,
    ];

    testWidgets('are text in the bar\'s capture field beside an open item; '
        'Esc hands them back', (tester) async {
      final (container, opened) = await openFirst(tester);
      final id = Uri.parse(opened).pathSegments.last;
      final menus = moveToProject.evaluate().length;

      // Beside the inspector the list's bar holds the field; ⌘N focuses it.
      await commandN(tester);
      expect(find.byType(CaptureSheet), findsNothing);
      final focus = tester.widget<TextField>(captureField()).focusNode!;
      expect(focus.hasFocus, isTrue);
      for (final k in listKeys) {
        await key(tester, k);
      }
      expect(location(container), opened);
      expect(focus.hasFocus, isTrue);
      expect(moveToProject.evaluate().length, menus);
      final item = await container.read(itemRepositoryProvider).getById(id);
      expect(item!.completedAt, isNull);

      await key(tester, LogicalKeyboardKey.escape);
      expect(focus.hasFocus, isFalse);
      await key(tester, LogicalKeyboardKey.keyJ);
      expect(location(container), isNot(opened));
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    }, variant: mac);

    testWidgets('stay quiet while Clarify is open over the list, and return '
        'when it closes', (tester) async {
      final (container, opened) = await openFirst(tester);
      final id = Uri.parse(opened).pathSegments.last;
      final items = container.read(itemRepositoryProvider);
      expect(ItemListKeys.activeSelection()?.selectedId, id);

      unawaited(container.read(routerProvider).push('/process'));
      await tester.pumpAndSettle();
      expect(find.byType(ClarifyOneScreen), findsOneWidget);
      expect(sidebar.hitTestable(), findsOneWidget);
      expect(ItemListKeys.activeSelection(), isNull);
      final menus = moveToProject.evaluate().length;
      await key(tester, LogicalKeyboardKey.space);
      await key(tester, LogicalKeyboardKey.keyM);
      expect(moveToProject.evaluate().length, menus);
      expect((await items.getById(id))!.completedAt, isNull);
      // Clarify's own keys still work.
      await key(tester, LogicalKeyboardKey.keyT);
      final trashed = [
        for (final inbox in ['in1', 'in2'])
          (await items.getById(inbox))!.status == ItemStatus.trashed,
      ];
      expect(trashed.where((t) => t), hasLength(1));

      // Esc with nothing open closes Clarify; the list has its keys again.
      await key(tester, LogicalKeyboardKey.escape);
      expect(find.byType(ClarifyOneScreen), findsNothing);
      expect(location(container), opened);
      await key(tester, LogicalKeyboardKey.keyJ);
      expect(location(container), isNot(opened));
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    }, variant: mac);
  });

  group('the sync line', () {
    const membership = SyncMembership(
      spaceId: 'space',
      deviceId: 'mac',
      deviceName: 'Mac',
      location: FolderLocation(handle: '/sync', label: 'Sync'),
    );
    late StateProvider<SyncStatus?> status;

    Future<ProviderContainer> bootSync(
      WidgetTester tester,
      SyncStatus? initial,
    ) {
      status = StateProvider<SyncStatus?>((_) => initial);
      return boot(
        tester,
        overrides: [
          sidebarSyncStatusProvider.overrideWith((ref) => ref.watch(status)),
        ],
      );
    }

    Color? dot(WidgetTester tester) {
      final circle = find.descendant(
        of: sidebar,
        matching: find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration! as BoxDecoration).shape == BoxShape.circle,
        ),
      );
      if (circle.evaluate().isEmpty) return null;
      return (tester.widget<Container>(circle).decoration! as BoxDecoration)
          .color;
    }

    testWidgets('is hidden while sync is off', (tester) async {
      final container = await bootSync(tester, const SyncStatus(loaded: true));
      expect(dot(tester), isNull);
      expect(find.byTooltip('Sync now'), findsNothing);
      container.read(status.notifier).state = null;
      await tester.pumpAndSettle();
      expect(dot(tester), isNull);
      expect(find.byTooltip('Sync now'), findsNothing);
      expect(settingsButton, findsOneWidget);
    }, variant: mac);

    testWidgets('starts a sync from the current list', (tester) async {
      final container = await boot(
        tester,
        overrides: [
          secretStoreProvider.overrideWithValue(MemorySecretStore()),
          syncLocationsProvider.overrideWithValue(MemorySyncLocations({})),
        ],
      );
      final route = location(container);
      await container
          .read(syncStoreProvider)
          .enable(
            deviceId: membership.deviceId,
            spaceId: membership.spaceId,
            deviceName: membership.deviceName,
            location: membership.location,
          );
      await container.read(syncControllerProvider.notifier).refresh();
      await tester.pumpAndSettle();
      expect(inSidebar('Not synced yet'), findsOneWidget);
      await tester.tap(find.byTooltip('Sync now'));
      await tester.pumpAndSettle();
      // With no key in the test keyring, the real sync reports the problem.
      expect(
        container.read(syncControllerProvider).issue,
        SyncIssue.missingKey,
      );
      expect(inSidebar('Sync needs attention'), findsOneWidget);
      expect(location(container), route);
    }, variant: mac);

    testWidgets('a ready host offers sync without claiming a peer exchange', (
      tester,
    ) async {
      await bootSync(
        tester,
        SyncStatus(
          loaded: true,
          membership: const SyncMembership(
            spaceId: 'space',
            deviceId: 'mac',
            deviceName: 'Mac',
            location: LanHostLocation(hostId: 'mac'),
          ),
          lastSuccess: now,
        ),
      );
      expect(inSidebar('Ready to sync'), findsOneWidget);
      expect(
        tester
            .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.sync))
            .onPressed,
        isNotNull,
      );
    }, variant: mac);

    testWidgets('counts the time since the last sync', (tester) async {
      final container = await bootSync(
        tester,
        SyncStatus(
          loaded: true,
          membership: membership,
          lastSuccess: now.subtract(const Duration(seconds: 20)),
        ),
      );
      final clock = container.read(clockProvider) as FakeClock;
      final scheme = Theme.of(tester.element(sidebar)).colorScheme;
      expect(inSidebar('Synced just now'), findsOneWidget);
      expect(dot(tester), isNot(scheme.error));

      clock.advance(const Duration(minutes: 2));
      await tester.pumpAndSettle();
      expect(inSidebar('Synced 2 min ago'), findsOneWidget);

      clock.advance(const Duration(hours: 2));
      await tester.pumpAndSettle();
      expect(inSidebar('Synced 2 hours ago'), findsOneWidget);

      clock.advance(const Duration(days: 2));
      await tester.pumpAndSettle();
      expect(inSidebar('Last synced May 14'), findsOneWidget);
    }, variant: mac);

    testWidgets('shows a sync running, none yet, and a problem that opens '
        'Sync devices', (tester) async {
      final container = await bootSync(
        tester,
        const SyncStatus(loaded: true, membership: membership, running: true),
      );
      final scheme = Theme.of(tester.element(sidebar)).colorScheme;
      expect(inSidebar('Syncing…'), findsOneWidget);
      expect(dot(tester), scheme.primary);
      expect(
        tester
            .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.sync))
            .onPressed,
        isNull,
      );

      container.read(status.notifier).state = const SyncStatus(
        loaded: true,
        membership: membership,
      );
      await tester.pumpAndSettle();
      expect(inSidebar('Not synced yet'), findsOneWidget);
      expect(dot(tester), scheme.outline);

      container.read(status.notifier).state = const SyncStatus(
        loaded: true,
        membership: membership,
        running: true,
        issue: SyncIssue.locationUnavailable,
      );
      await tester.pumpAndSettle();
      expect(inSidebar('Syncing…'), findsOneWidget);
      expect(
        tester
            .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.sync))
            .onPressed,
        isNull,
      );
      container.read(status.notifier).state = container
          .read(status)!
          .copyWith(running: false);
      await tester.pumpAndSettle();
      expect(inSidebar('Sync needs attention'), findsOneWidget);
      expect(dot(tester), scheme.error);

      await tester.tap(inSidebar('Sync needs attention'));
      await tester.pumpAndSettle();
      expect(location(container), '/settings/sync');
      expect(find.byType(SyncScreen), findsOneWidget);
      // Sync devices opens over Settings, with the sidebar beside it and
      // Back in the bar.
      expect(sidebar.hitTestable(), findsOneWidget);
      expect(inBar(find.text('Sync devices')), findsOneWidget);
      await tester.tap(inBar(find.byType(BackButton)));
      await tester.pumpAndSettle();
      expect(location(container), '/settings');
    }, variant: mac);
  });

  /// The sidebar in German at [scale], with the longest foot it can have:
  /// a saved review step and a sync problem.
  Future<void> germanSidebar(WidgetTester tester, double scale) async {
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    // The window itself, so MediaQuery's height matches it.
    final size = Size(1280 * scale, 800 * scale);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final status = StateProvider<SyncStatus?>(
      (_) => const SyncStatus(
        loaded: true,
        membership: SyncMembership(
          spaceId: 'space',
          deviceId: 'mac',
          deviceName: 'Mac',
          location: FolderLocation(handle: '/sync', label: 'Sync'),
        ),
        issue: SyncIssue.failed,
      ),
    );
    await boot(
      tester,
      size: size,
      locale: 'de',
      seed: (c) async {
        await seedSystem(c);
        await c
            .read(reviewRepositoryProvider)
            .insert(
              ReviewLog(
                id: 'open',
                type: ReviewType.weekly,
                startedAt: now.subtract(const Duration(hours: 2)),
                currentStep: WeeklyReviewStep.waiting,
              ),
            );
      },
      overrides: [
        sidebarSyncStatusProvider.overrideWith((ref) => ref.watch(status)),
      ],
    );
    expect(sidebar, findsOneWidget);
    expect(inSidebar('Sync braucht Aufmerksamkeit'), findsOneWidget);
    expect(settingsButton, findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(inSidebar('Warten auf'));
    await tester.pumpAndSettle();
    expect(bars, findsOneWidget);
    expect(tester.takeException(), isNull);
  }

  testWidgets('the sidebar and bar fit German', (tester) async {
    await germanSidebar(tester, 1);
  }, variant: mac);

  testWidgets('the sidebar and bar fit German with large text', (tester) async {
    await germanSidebar(tester, 1.3);
  }, variant: mac);

  testWidgets('a window too small for the sidebar keeps each page\'s own '
      'app bar', (tester) async {
    final container = await boot(tester, seed: seedSystem);
    final router = container.read(routerProvider);
    await tester.binding.setSurfaceSize(const Size(780, 800));
    await tester.pumpAndSettle();
    expect(sidebar, findsNothing);
    expect(bars, findsNothing);
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Inbox'), findsOneWidget);

    // Pushed pages keep their Back in their own app bar.
    router.go('/settings');
    await tester.pumpAndSettle();
    unawaited(router.push('/settings/contexts'));
    await tester.pumpAndSettle();
    expect(find.byType(ContextsScreen), findsOneWidget);
    expect(bars, findsNothing);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(BackButton),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  }, variant: mac);

  testWidgets('a window too small for the sidebar still searches with ⌘K', (
    tester,
  ) async {
    await boot(tester, size: const Size(700, 800), seed: seedSystem);
    expect(sidebar, findsNothing);
    final search = find.byType(SearchShortcutButton);
    expect(search, findsOneWidget);
    expect(find.text('⌘F'), findsNothing);
    expect(
      find.descendant(of: search, matching: find.text('⌘K')),
      findsOneWidget,
    );
    await tester.tap(search);
    await tester.pumpAndSettle();
    expect(find.text('Go to'), findsOneWidget);
  }, variant: mac);

  testWidgets(
    'phones and tablets keep their navigation',
    (tester) async {
      await boot(tester, size: const Size(390, 844), seed: seedSystem);
      for (final size in const [Size(390, 844), Size(1376, 1032)]) {
        await tester.binding.setSurfaceSize(size);
        await tester.pumpAndSettle();
        expect(sidebar, findsNothing);
        expect(find.byType(DesktopToolbar), findsNothing);
        expect(find.byType(DesktopShellScope), findsNothing);
        expect(find.byType(AppBar), findsOneWidget);
        expect(find.byType(DesktopCaptureScope), findsNothing);
        expect(find.byType(FloatingActionButton), findsOneWidget);
        if (size.width < 600) {
          expect(find.byType(NavigationBar), findsOneWidget);
        } else {
          expect(find.byType(NavigationRail).hitTestable(), findsOneWidget);
        }
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );
}
