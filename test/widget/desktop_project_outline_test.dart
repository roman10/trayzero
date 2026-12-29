import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/data/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/complete_circle.dart';
import 'package:cleartray/features/common/desktop_menu.dart';
import 'package:cleartray/features/common/item_list_selection.dart';
import 'package:cleartray/features/common/item_row.dart';
import 'package:cleartray/features/engage/do_desktop_layout.dart'
    show doListMaxWidth;
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/features/projects/project_detail_screen.dart';
import 'package:cleartray/features/projects/project_outline_rows.dart';
import 'package:cleartray/features/projects/projects_screen.dart';
import 'package:cleartray/features/projects/projects_table.dart';
import 'package:cleartray/features/shell/desktop_sidebar.dart';
import 'package:cleartray/features/shell/desktop_toolbar.dart';
import 'package:cleartray/features/shell/shell_destinations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';

void main() {
  const mac = TargetPlatformVariant({TargetPlatform.macOS});
  final now = DateTime(2026, 5, 14, 9);

  Future<ProviderContainer> boot(
    WidgetTester tester, {
    Size size = const Size(1400, 900),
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
        'today_enabled': false,
      },
    );
    addTearDown(env.dispose);
    final container = env.container();
    await container
        .read(projectRepositoryProvider)
        .upsert(
          Project(
            id: 'move',
            title: 'Move house',
            outcome: 'Living in the new flat',
            status: ProjectStatus.active,
            sequential: true,
            createdAt: now,
            updatedAt: now,
          ),
        );
    final items = container.read(itemRepositoryProvider);
    Item step(
      String id,
      String title,
      int order,
      ItemStatus status, {
      String? waitingOn,
    }) => anItem(
      id: id,
      title: title,
      status: status,
      projectId: 'move',
      waitingOn: waitingOn,
    ).copyWith(projectSortOrder: order);
    await items.upsert(step('pack', 'Pack books', 0, ItemStatus.nextAction));
    await items.upsert(step('van', 'Book a van', 1, ItemStatus.nextAction));
    await items.upsert(
      step('keys', 'Keys from agent', 2, ItemStatus.waiting, waitingOn: 'Lee'),
    );
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TrayzeroApp(),
      ),
    );
    await tester.pumpAndSettle();
    // As the sidebar's project row opens it: over Projects.
    await openShellDestination(container.read(routerProvider), '/project/move');
    await tester.pumpAndSettle();
    return container;
  }

  String location(ProviderContainer c) =>
      c.read(routerProvider).state.uri.toString();

  Finder row(String title) =>
      find.ancestor(of: find.text(title), matching: find.byType(ItemRow));

  Finder circle(String title) =>
      find.descendant(of: row(title), matching: find.byType(CompleteCircle));

  Finder editor() => find.byType(ItemEditScreen);

  Future<void> finish(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  }

  testWidgets('a step opens in the inspector beside the live outline', (
    tester,
  ) async {
    final c = await boot(tester);
    expect(find.byKey(const Key('project-outline-header')), findsWidgets);

    await tester.tap(row('Pack books').first);
    await tester.pumpAndSettle();
    expect(location(c), '/item/pack?project=move');
    expect(editor(), findsOneWidget);
    // The outline is still there with its actions and step states.
    expect(find.text('Next'), findsWidgets);
    expect(find.text('Waiting on Lee'), findsWidgets);
    expect(circle('Book a van'), findsWidgets);
    final selection = ItemListSelectionScope.maybeOf(
      tester.element(find.byType(ProjectDetailScreen).last),
    )!;
    expect(selection.list, 'project');
    expect(selection.selectedId, 'pack');
    expect(selection.rows, ['pack', 'van', 'keys']);

    // Another step switches the inspector in place, keeping the outline.
    final outline = tester.state(find.byType(ProjectDetailScreen).last);
    await tester.tap(row('Book a van').last);
    await tester.pumpAndSettle();
    expect(location(c), '/item/van?project=move&workspace=project');
    expect(selection.selectedId, 'van');
    expect(tester.state(find.byType(ProjectDetailScreen).last), same(outline));
    await finish(tester);
  }, variant: mac);

  testWidgets('completing the open step moves the inspector on', (
    tester,
  ) async {
    final c = await boot(tester);
    await tester.tap(row('Pack books').first);
    await tester.pumpAndSettle();

    await tester.tap(circle('Pack books').last);
    await tester.pumpAndSettle();
    expect(
      (await c.read(itemRepositoryProvider).getById('pack'))!.completedAt,
      isNotNull,
    );
    expect(location(c), '/item/van?project=move&workspace=project');
    await finish(tester);
  }, variant: mac);

  testWidgets('adding inline leaves the selected step and inspector open', (
    tester,
  ) async {
    final c = await boot(tester);
    await tester.tap(row('Pack books'));
    await tester.pumpAndSettle();
    final before = location(c);

    await tester.tap(
      find.byKey(const Key('project-outline-add-action')).hitTestable(),
    );
    await tester.pumpAndSettle();
    final title = find.byKey(const Key('project-outline-action-title'));
    expect(title.hitTestable(), findsOneWidget);
    await tester.enterText(title, 'Label each box');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(location(c), before);
    expect(editor(), findsOneWidget);
    expect(row('Label each box').hitTestable(), findsOneWidget);
    expect(tester.widget<ItemRow>(row('Pack books').last).highlighted, isTrue);
    await finish(tester);
  }, variant: mac);

  testWidgets('closing the inspector returns to the project', (tester) async {
    final c = await boot(tester);
    await tester.tap(row('Pack books').first);
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(of: editor(), matching: find.byType(CloseButton)),
    );
    await tester.pumpAndSettle();
    expect(editor(), findsNothing);
    expect(location(c), '/project/move');
    await finish(tester);
  }, variant: mac);

  group('beside the sidebar the project has the page to itself', () {
    testWidgets('no Projects list or floating button beside the outline', (
      tester,
    ) async {
      final c = await boot(tester, size: const Size(1280, 800));
      expect(find.byType(DesktopSidebar).hitTestable(), findsOneWidget);
      expect(find.byType(ProjectsScreen), findsNothing);
      expect(find.byType(FloatingActionButton), findsNothing);
      // The outline takes the content area; its steps and header grow to
      // Do's column, and the rest of the window stays empty after them.
      final page = find.byType(ProjectDetailScreen);
      expect(tester.getTopLeft(page).dx, desktopSidebarWidth);
      expect(tester.getSize(page).width, 1280 - desktopSidebarWidth);
      final step = find.ancestor(
        of: row('Pack books'),
        matching: find.byType(ProjectStepRow),
      );
      expect(tester.getSize(step).width, doListMaxWidth - 20);
      expect(
        tester.getTopRight(find.byKey(const Key('project-outline-menu'))).dx,
        lessThanOrEqualTo(desktopSidebarWidth + doListMaxWidth),
      );
      // No inspector until a step is chosen.
      expect(editor(), findsNothing);
      await tester.tap(row('Pack books'));
      await tester.pumpAndSettle();
      expect(editor(), findsOneWidget);
      expect(
        tester.getTopLeft(editor()).dx,
        greaterThan(tester.getTopRight(row('Pack books').first).dx),
      );
      await tester.tap(
        find.descendant(of: editor(), matching: find.byType(CloseButton)),
      );
      await tester.pumpAndSettle();
      expect(editor(), findsNothing);

      // Back returns to the Projects table.
      await tester.tap(
        find.descendant(of: page, matching: find.byType(BackButton)),
      );
      await tester.pumpAndSettle();
      expect(location(c), '/projects');
      expect(find.byType(ProjectsTableHeader), findsOneWidget);
      await finish(tester);
    }, variant: mac);

    testWidgets("the project's menu is a compact desktop menu", (tester) async {
      await boot(tester, size: const Size(1280, 800));
      await tester.tap(find.byKey(const Key('project-outline-menu')));
      await tester.pumpAndSettle();
      expect(find.text('Edit project'), findsOneWidget);
      expect(
        find.byWidgetPredicate((w) => w is PopupMenuItem && w is! AppMenuItem),
        findsNothing,
      );
      expect(
        tester
            .getSize(
              find.ancestor(
                of: find.text('Edit project'),
                matching: find.byType(InkWell),
              ),
            )
            .height,
        desktopMenuItemHeight,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
    }, variant: mac);

    testWidgets("a step's badge leaves the rest of the row to its title", (
      tester,
    ) async {
      await boot(tester, size: const Size(1280, 800));
      // With the inspector open too, where rows are at their narrowest.
      await tester.tap(row('Book a van'));
      await tester.pumpAndSettle();
      for (final title in ['Pack books', 'Book a van', 'Keys from agent']) {
        final step = row(title).first;
        final titleBox = find
            .ancestor(
              of: find.text(title).first,
              matching: find.byType(Expanded),
            )
            .first;
        final badge = find.descendant(
          of: step,
          matching: find.byType(ProjectStepBadge),
        );
        expect(
          tester.getTopLeft(badge).dx - tester.getTopRight(titleBox).dx,
          moreOrLessEquals(12, epsilon: 1),
          reason: title,
        );
      }
      await finish(tester);
    }, variant: mac);

    testWidgets('beside the rail the project keeps the Projects list', (
      tester,
    ) async {
      await boot(tester, size: const Size(760, 700));
      expect(find.byType(DesktopSidebar), findsNothing);
      expect(find.byType(ProjectsScreen), findsOneWidget);
      expect(find.byType(ProjectDetailScreen), findsOneWidget);
    }, variant: mac);

    testWidgets('resizing between the two keeps the project and its draft', (
      tester,
    ) async {
      final c = await boot(tester, size: const Size(1280, 800));
      final project = tester.state(find.byType(ProjectDetailScreen));
      await tester.enterText(
        find.byKey(const Key('project-outline-outcome')),
        'Keys handed back',
      );
      await tester.pump();
      tester.view.physicalSize = const Size(760, 700);
      await tester.pumpAndSettle();
      expect(find.byType(ProjectsScreen), findsOneWidget);
      expect(tester.state(find.byType(ProjectDetailScreen)), same(project));
      tester.view.physicalSize = const Size(1280, 800);
      await tester.pumpAndSettle();
      expect(find.byType(ProjectsScreen), findsNothing);
      expect(tester.state(find.byType(ProjectDetailScreen)), same(project));
      await finish(tester);
      expect(
        (await c.read(projectRepositoryProvider).getById('move'))!.outcome,
        'Keys handed back',
      );
    }, variant: mac);
  });

  group('the Projects page', () {
    Finder newProjectInBar() => find.descendant(
      of: find.byType(DesktopToolbar),
      matching: find.byKey(const Key('projects-new-project')),
    );

    testWidgets('beside the sidebar, New project is in the bar', (
      tester,
    ) async {
      final c = await boot(tester, size: const Size(1280, 800));
      c.read(routerProvider).go('/projects');
      await tester.pumpAndSettle();
      expect(find.byType(ProjectsTableHeader), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(newProjectInBar(), findsOneWidget);
      await tester.tap(newProjectInBar());
      await tester.pumpAndSettle();
      expect(find.text('Project name'), findsOneWidget);
    }, variant: mac);

    testWidgets('a narrower window still has the table', (tester) async {
      final c = await boot(tester, size: const Size(1000, 800));
      c.read(routerProvider).go('/projects');
      await tester.pumpAndSettle();
      expect(find.byType(DesktopSidebar).hitTestable(), findsOneWidget);
      expect(find.byType(ProjectsTableHeader), findsOneWidget);
      expect(newProjectInBar(), findsOneWidget);
    }, variant: mac);

    testWidgets('beside the rail, the floating button as before', (
      tester,
    ) async {
      final c = await boot(tester, size: const Size(760, 700));
      c.read(routerProvider).go('/projects');
      await tester.pumpAndSettle();
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.byKey(const Key('projects-new-project')), findsNothing);
    }, variant: mac);
  });
}
