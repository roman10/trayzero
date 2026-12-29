import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/project_section_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/item_card.dart';
import 'package:cleartray/features/common/item_row.dart';
import 'package:cleartray/features/projects/project_detail_screen.dart';
import 'package:cleartray/features/projects/project_outline_rows.dart';
import 'package:cleartray/features/projects/project_slivers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

const _android = TargetPlatformVariant({TargetPlatform.android});
const _mac = TargetPlatformVariant({TargetPlatform.macOS});
final _composer = find.byKey(const Key('project-outline-action-title'));

/// A project with hundreds of items, as a large import leaves: only the rows
/// near the viewport are built, and dragging, the inline composer and the
/// screen-reader moves still reach the others.
void main() {
  final ts = DateTime(2026, 5, 14, 9);
  late TestEnv env;
  late ItemRepository items;
  late ProjectSectionRepository sections;

  setUp(() async {
    env = await TestEnv.create(now: ts);
    items = ItemRepository(env.db, env.clock);
    sections = ProjectSectionRepository(env.db);
    await ProjectRepository(env.db).upsert(
      Project(
        id: 'p1',
        title: 'Imported',
        status: ProjectStatus.active,
        createdAt: ts,
        updatedAt: ts,
      ),
    );
  });
  tearDown(() => env.dispose());

  Future<void> seed({
    int steps = 300,
    int completed = 0,
    String? Function(int i)? section,
  }) => env.db.transaction(() async {
    for (var i = 0; i < steps; i++) {
      await items.upsert(
        anItem(
          id: 's$i',
          title: 'Step $i',
          status: ItemStatus.nextAction,
          projectId: 'p1',
        ).copyWith(projectSortOrder: i, sectionId: section?.call(i)),
      );
    }
    for (var i = 0; i < completed; i++) {
      await items.upsert(
        anItem(
          id: 'd$i',
          title: 'Done $i',
          status: ItemStatus.done,
          projectId: 'p1',
        ).copyWith(completedAt: ts.add(Duration(minutes: i))),
      );
    }
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  bool desktop() => debugDefaultTargetPlatformOverride == TargetPlatform.macOS;

  Future<void> open(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = desktop()
        ? const Size(1100, 700)
        : const Size(390, 800);
    addTearDown(tester.view.reset);
    await pumpApp(tester, const ProjectDetailScreen(projectId: 'p1'), env: env);
    await settle(tester);
  }

  int built() => find
      .byType(desktop() ? ItemRow : ItemCard, skipOffstage: false)
      .evaluate()
      .length;

  ScrollPosition page(WidgetTester tester) => tester
      .state<ScrollableState>(
        find
            .descendant(
              of: find.byType(CustomScrollView),
              matching: find.byType(Scrollable),
            )
            .first,
      )
      .position;

  Future<void> scrollTo(WidgetTester tester, double Function() offset) async {
    // The end is an estimate until the rows before it are laid out.
    for (var i = 0; i < 12; i++) {
      page(tester).jumpTo(offset());
      await tester.pump();
    }
  }

  Finder handle(String title) => find.descendant(
    of: find
        .ancestor(
          of: find.text(title),
          matching: find.byWidgetPredicate(
            (w) => w is Row && w.children.last is ReorderableDragStartListener,
          ),
        )
        .first,
    matching: find.byType(ReorderableDragStartListener),
  );

  Future<List<String>> order() async => [
    for (final i in await items.getForProject('p1'))
      if (i.status == ItemStatus.nextAction) i.id,
  ];

  const both = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.macOS,
  });

  testWidgets('builds only the rows near the viewport', (tester) async {
    await seed(completed: 300);
    await open(tester);
    expect(find.text('Step 0'), findsOneWidget);
    expect(built(), inInclusiveRange(5, 50));

    await scrollTo(tester, () => page(tester).maxScrollExtent);
    expect(built(), lessThan(50));
    await tester.tap(find.byKey(const ValueKey('section-completed')));
    await settle(tester);
    expect(find.textContaining('Done '), findsWidgets);
    expect(built(), inInclusiveRange(5, 60));

    // The open list stays open while it is scrolled out of view.
    await scrollTo(tester, () => 0);
    expect(find.text('Step 0'), findsOneWidget);
    await scrollTo(tester, () => page(tester).maxScrollExtent);
    expect(find.text('Done 0'), findsOneWidget);
    expect(built(), lessThan(50));
  }, variant: both);

  testWidgets('a row dragged to the edge scrolls on and drops far away', (
    tester,
  ) async {
    await sections.create('p1', 'Later', id: 'later');
    await seed(steps: 80, section: (i) => i < 30 ? null : 'later');
    await open(tester);

    final from = tester.getCenter(handle('Step 1'));
    final drag = await tester.startGesture(from);
    await tester.pump(const Duration(milliseconds: 20));
    final bottom = tester.getBottomLeft(find.byType(CustomScrollView)).dy;
    for (var i = 0; i < 10; i++) {
      await drag.moveBy(Offset(0, (bottom - from.dy) / 10));
      await tester.pump(const Duration(milliseconds: 20));
    }
    for (var i = 0; i < 800 && page(tester).extentAfter > 400; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(page(tester).pixels, greaterThan(1000));
    await drag.up();
    await settle(tester);

    final now = await order();
    expect(now.indexOf('s1'), greaterThan(40));
    expect((await items.getById('s1'))!.sectionId, 'later');
    expect(tester.takeException(), isNull);
  }, variant: both);

  testWidgets('dragging stops scrolling where the steps end', (tester) async {
    await seed(steps: 12, completed: 300);
    await open(tester);
    await scrollTo(tester, () => page(tester).maxScrollExtent);
    await tester.tap(find.byKey(const ValueKey('section-completed')));
    await settle(tester);
    await scrollTo(tester, () => 0);

    final from = tester.getCenter(handle('Step 2'));
    final drag = await tester.startGesture(from);
    await tester.pump(const Duration(milliseconds: 20));
    final bottom = tester.getBottomLeft(find.byType(CustomScrollView)).dy;
    for (var i = 0; i < 10; i++) {
      await drag.moveBy(Offset(0, (bottom - from.dy) / 10));
      await tester.pump(const Duration(milliseconds: 20));
    }
    for (var i = 0; i < 300; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    final held = page(tester).pixels;
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(page(tester).pixels, held);
    expect(held, lessThan(1100));
    await drag.up();
    await settle(tester);
    expect((await order()).last, 's2');
    expect(tester.takeException(), isNull);
  }, variant: both);

  testWidgets('the wheel can scroll the page during a drag', (tester) async {
    await seed(steps: 100, completed: 5);
    await open(tester);
    final drag = await tester.startGesture(
      tester.getCenter(handle('Step 2')),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump(const Duration(milliseconds: 20));
    await drag.moveBy(const Offset(0, 40));
    await tester.pump(const Duration(milliseconds: 300));

    // Past the last step, with the pointer still.
    final wheel = TestPointer(9, PointerDeviceKind.mouse)
      ..hover(tester.getCenter(find.byType(CustomScrollView)));
    for (var i = 0; i < 10; i++) {
      await tester.sendEventToBinding(wheel.scroll(const Offset(0, 1500)));
      await tester.pump(const Duration(milliseconds: 20));
    }
    await drag.up();
    await settle(tester);
    expect((await order()).indexOf('s2'), greaterThan(80));
    expect(tester.takeException(), isNull);
  }, variant: _mac);

  testWidgets('a screen reader can move a step', (tester) async {
    final semantics = tester.ensureSemantics();
    await seed();
    await open(tester);

    SemanticsNode stepNode() {
      var node = tester.getSemantics(find.text('Step 1'));
      while (node.getSemanticsData().customSemanticsActionIds?.any(
            (id) =>
                CustomSemanticsAction.getAction(id)?.label == 'Move to the end',
          ) !=
          true) {
        node = node.parent!;
      }
      return node;
    }

    final node = stepNode();
    final ids = {
      for (final id in node.getSemanticsData().customSemanticsActionIds!)
        CustomSemanticsAction.getAction(id)!.label!: id,
    };
    expect(
      ids.keys,
      containsAll(['Move to the start', 'Move up', 'Move down']),
    );
    node.owner!.performAction(
      node.id,
      SemanticsAction.customAction,
      ids['Move to the end'],
    );
    await settle(tester);
    expect((await order()).last, 's1');
    semantics.dispose();
  }, variant: both);

  testWidgets('a moved row keeps its state', (tester) async {
    await seed(steps: 10);
    await open(tester);
    State stateOf(String title) => tester.state(
      find.ancestor(
        of: find.text(title),
        matching: find.byType(ProjectStepRow),
      ),
    );
    final before = stateOf('Step 1');
    tester
        .widget<ProjectStepsSliver>(find.byType(ProjectStepsSliver))
        .onReorderItem!(1, 3);
    await settle(tester);
    expect((await order()).indexOf('s1'), 3);
    expect(stateOf('Step 1'), same(before));
  }, variant: _mac);

  testWidgets('a section far down opens its composer and keeps the draft', (
    tester,
  ) async {
    await sections.create('p1', 'Long', id: 'long');
    await sections.create('p1', 'Last', id: 'last');
    await seed(section: (i) => i < 150 ? 'long' : 'last');
    await open(tester);

    final trigger = find.tooltip('Add action to “Long”');
    await tester.tap(trigger);
    await settle(tester);
    expect(_composer.hitTestable(), findsOneWidget);
    expect(find.text('Step 149').hitTestable(), findsOneWidget);
    FocusNode focus() => tester
        .widget<TextField>(find.byKey(
          const Key('project-outline-action-title'),
          skipOffstage: false,
        ))
        .focusNode!;
    expect(focus().hasPrimaryFocus, isTrue);
    await tester.enterText(_composer, 'Half typed');

    // Out of view it keeps the cursor; asking again comes back to it.
    await scrollTo(tester, () => 0);
    expect(find.text('Step 0'), findsOneWidget);
    expect(_composer, findsNothing);
    expect(focus().hasPrimaryFocus, isTrue);
    await tester.tap(trigger);
    await settle(tester);
    expect(_composer.hitTestable(), findsOneWidget);
    expect(find.text('Half typed'), findsOneWidget);

    // Cancel returns to the button, whose header was not built.
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);
    expect(trigger.hitTestable(), findsOneWidget);
    final button = find.ancestor(
      of: trigger,
      matching: find.byType(IconButton),
    );
    expect(tester.widget<IconButton>(button).focusNode!.hasFocus, isTrue);
  }, variant: _mac);

  testWidgets('a first action half typed survives scrolling', (tester) async {
    await seed(steps: 0, completed: 300);
    await open(tester);
    final field = find.byKey(const Key('project-first-action-field'));
    await tester.enterText(field, 'Call the bank');
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.tap(find.byKey(const ValueKey('section-completed')));
    await settle(tester);
    await scrollTo(tester, () => page(tester).maxScrollExtent);
    expect(field, findsNothing);
    await scrollTo(tester, () => 0);
    expect(find.text('Call the bank'), findsOneWidget);
  }, variant: _mac);

  testWidgets('the dragged card is lifted', (tester) async {
    await seed(steps: 5);
    await open(tester);
    final drag = await tester.startGesture(tester.getCenter(handle('Step 1')));
    await tester.pump(const Duration(milliseconds: 20));
    await drag.moveBy(const Offset(0, 30));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      tester
          .widgetList<Material>(
            find.ancestor(
              of: find.text('Step 1'),
              matching: find.byType(Material),
            ),
          )
          .map((m) => m.elevation),
      contains(6),
    );
    await drag.up();
    await settle(tester);
  }, variant: _android);
}
