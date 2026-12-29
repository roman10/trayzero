import 'dart:async';
import 'dart:ui' show AppExitResponse;

import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/item_workspace.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/data/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/adaptive_workspace.dart';
import 'package:cleartray/features/common/complete_circle.dart';
import 'package:cleartray/features/common/item_card.dart';
import 'package:cleartray/features/common/item_list_selection.dart';
import 'package:cleartray/features/common/item_row.dart';
import 'package:cleartray/features/engage/engage_controller.dart';
import 'package:cleartray/features/engage/engage_screen.dart';
import 'package:cleartray/features/engage/today_controller.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/features/projects/inspector_project_context.dart';
import 'package:cleartray/features/shell/desktop_sidebar.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';

void main() {
  const mac = TargetPlatformVariant({TargetPlatform.macOS});
  const desktop = TargetPlatformVariant({
    TargetPlatform.macOS,
    TargetPlatform.linux,
  });
  final now = DateTime(2026, 5, 14, 9);

  Future<ProviderContainer> boot(
    WidgetTester tester, {
    Size size = const Size(1280, 800),
    bool todayEnabled = false,
    String start = '/do',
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
      },
    );
    addTearDown(env.dispose);
    final container = env.container();
    await seed(container);
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TrayzeroApp(),
      ),
    );
    await tester.pumpAndSettle();
    container.read(routerProvider).go(start);
    await tester.pumpAndSettle();
    return container;
  }

  String location(ProviderContainer c) =>
      c.read(routerProvider).state.uri.toString();

  Future<Item?> stored(ProviderContainer c, String id) =>
      c.read(itemRepositoryProvider).getById(id);

  Finder row(String title) =>
      find.ancestor(of: find.text(title), matching: find.byType(ItemRow));

  Finder editor() => find.byType(ItemEditScreen);

  Finder circle(String title) =>
      find.descendant(of: row(title), matching: find.byType(CompleteCircle));

  Finder titleField() =>
      find.descendant(of: editor(), matching: find.byType(TextField)).first;

  ItemListSelection selection(WidgetTester tester) =>
      ItemListSelectionScope.maybeOf(
        tester.element(find.byType(EngageScreen)),
      )!;

  Future<void> open(WidgetTester tester, String title) async {
    await tester.tap(row(title));
    await tester.pumpAndSettle();
  }

  /// Lets the editor's "Saved" tick fade, so no timer outlives the test.
  Future<void> finish(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  }

  testWidgets('a row opens in the inspector beside a list that stays live', (
    tester,
  ) async {
    final c = await boot(tester);
    expect(editor(), findsNothing);
    await open(tester, 'Call Sam');

    expect(location(c), '/item/call?workspace=do');
    expect(editor(), findsOneWidget);
    // The inspector is a pane of about its own width; the list keeps the rest.
    final inspectorWidth = tester.getSize(editor()).width;
    expect(inspectorWidth, inInclusiveRange(inspectorPaneWidth, 460));
    expect(
      tester.getSize(find.byType(EngageScreen)).width,
      greaterThan(inspectorWidth),
    );
    // Rows keep their actions: the completion circle is there.
    expect(circle('Sweep porch'), findsOneWidget);
    final model = selection(tester);
    expect(model.list, 'do');
    expect(model.selectedId, 'call');
    expect(model.rows, ['call', 'call2', 'sweep', 'copy']);
    expect(model.adjacent(1), 'call2');

    // Selecting another row switches the inspector in place.
    await open(tester, 'Sweep porch');
    expect(location(c), '/item/sweep?workspace=do');
    expect(model.selectedId, 'sweep');
    expect(find.byType(EngageScreen), findsOneWidget);
  }, variant: mac);

  testWidgets('switching rows saves text still inside the save delay', (
    tester,
  ) async {
    final c = await boot(tester);
    await open(tester, 'Call Sam');
    await tester.enterText(titleField(), 'Call Sam about the boat');
    // No time for the 600 ms debounce or a blur.
    await tester.tap(row('Sweep porch'));
    await tester.pumpAndSettle();

    expect((await stored(c, 'call'))!.title, 'Call Sam about the boat');
    expect(location(c), '/item/sweep?workspace=do');
    expect(find.text('Call Sam about the boat'), findsOneWidget);
    await finish(tester);
  }, variant: mac);

  testWidgets('completing the open row saves its draft, moves on and Undo '
      'brings it back', (tester) async {
    final c = await boot(tester);
    await open(tester, 'Call Sam');
    await tester.enterText(titleField(), 'Call Sam back');
    await tester.tap(circle('Call Sam'));
    await tester.pumpAndSettle();

    final done = (await stored(c, 'call'))!;
    expect(done.completedAt, isNotNull);
    expect(done.title, 'Call Sam back');
    // The inspector shows the row that took its place.
    expect(location(c), '/item/call2?workspace=do');
    expect(selection(tester).selectedId, 'call2');
    expect(find.text('Completed'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    final back = (await stored(c, 'call'))!;
    expect(back.completedAt, isNull);
    expect(back.title, 'Call Sam back');
    expect(row('Call Sam back'), findsOneWidget);
    await finish(tester);
  }, variant: mac);

  testWidgets('deleting the only row closes the inspector and Undo restores '
      'it', (tester) async {
    final c = await boot(tester);
    c.read(engageFilterProvider.notifier).setContext('home');
    await tester.pumpAndSettle();
    await open(tester, 'Sweep porch');
    await tester.enterText(titleField(), 'Sweep the porch');

    await tester.tap(row('Sweep porch'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trash'));
    await tester.pumpAndSettle();

    expect(editor(), findsNothing);
    expect(location(c), '/do');
    final trashed = (await stored(c, 'sweep'))!;
    expect(trashed.status, ItemStatus.trashed);
    expect(trashed.title, 'Sweep the porch');
    expect(find.text('Deleted 1 item.'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    final restored = (await stored(c, 'sweep'))!;
    expect(restored.status, ItemStatus.nextAction);
    expect(restored.title, 'Sweep the porch');
    await finish(tester);
  }, variant: mac);

  testWidgets('completing in the inspector moves to the next row', (
    tester,
  ) async {
    final c = await boot(tester);
    await open(tester, 'Call the bank');
    await tester.tap(find.byKey(const Key('app-bar-complete')));
    await tester.pumpAndSettle();

    expect((await stored(c, 'call2'))!.completedAt, isNotNull);
    expect(location(c), '/item/sweep?workspace=do');
    expect(find.text('Completed'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await stored(c, 'call2'))!.completedAt, isNull);
    await finish(tester);
  }, variant: mac);

  testWidgets('the Today star on the open row survives the draft', (
    tester,
  ) async {
    final c = await boot(tester, todayEnabled: true);
    await c.read(doViewProvider.notifier).set(DoView.nextActions);
    await tester.pumpAndSettle();
    await open(tester, 'Call Sam');
    await tester.enterText(titleField(), 'Call Sam twice');

    await tester.tap(row('Call Sam'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to Today'));
    await tester.pumpAndSettle();

    var item = (await stored(c, 'call'))!;
    expect(item.focusedAt, isNotNull);
    expect(item.title, 'Call Sam twice');

    // Typing on and saving again keeps the star the list set.
    await tester.enterText(titleField(), 'Call Sam three times');
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    item = (await stored(c, 'call'))!;
    expect(item.title, 'Call Sam three times');
    expect(item.focusedAt, isNotNull);
    await finish(tester);
  }, variant: mac);

  testWidgets('moving the open row to a project keeps the draft', (
    tester,
  ) async {
    final c = await boot(tester);
    await open(tester, 'Sweep porch');
    await tester.enterText(titleField(), 'Sweep the back porch');

    await tester.tap(row('Sweep porch'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    // Not the status bar's key hint of the same name.
    await tester.tap(
      find.descendant(
        of: find.byWidgetPredicate((w) => w is PopupMenuItem),
        matching: find.text('Move to project'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.text('Launch site'),
      ),
    );
    await tester.pumpAndSettle();

    var item = (await stored(c, 'sweep'))!;
    expect(item.projectId, 'site');
    expect(item.title, 'Sweep the back porch');
    // The inspector shows the move and its next save keeps it.
    expect(
      find.descendant(of: editor(), matching: find.text('Launch site')),
      findsWidgets,
    );
    await tester.enterText(titleField(), 'Sweep the front porch');
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    item = (await stored(c, 'sweep'))!;
    expect(item.projectId, 'site');
    expect(item.title, 'Sweep the front porch');
    await finish(tester);
  }, variant: mac);

  testWidgets('changing filters keeps the inspector and updates the list', (
    tester,
  ) async {
    final c = await boot(tester);
    await open(tester, 'Call Sam');
    c.read(engageFilterProvider.notifier).setContext('home');
    await tester.pumpAndSettle();

    expect(location(c), '/item/call?workspace=do');
    expect(editor(), findsOneWidget);
    expect(row('Call the bank'), findsNothing);
    expect(row('Sweep porch'), findsOneWidget);
    expect(selection(tester).rows, ['sweep']);

    c.read(engageFilterProvider.notifier).clear();
    await tester.pumpAndSettle();
    expect(row('Call the bank'), findsOneWidget);
  }, variant: mac);

  testWidgets('sidebar navigation saves the open draft', (tester) async {
    final c = await boot(tester);
    await open(tester, 'Call Sam');
    await tester.enterText(titleField(), 'Call Sam on Friday');
    await tester.tap(
      find.descendant(
        of: find.byType(DesktopSidebar),
        matching: find.text('Waiting for'),
      ),
    );
    await tester.pumpAndSettle();

    expect(location(c), '/waiting');
    expect(editor(), findsNothing);
    expect((await stored(c, 'call'))!.title, 'Call Sam on Friday');
    await finish(tester);
  }, variant: mac);

  testWidgets('quitting saves the open draft', (tester) async {
    final c = await boot(tester);
    await open(tester, 'Call Sam');
    await tester.enterText(titleField(), 'Call Sam before quitting');
    expect(await tester.binding.handleRequestAppExit(), AppExitResponse.exit);
    expect((await stored(c, 'call'))!.title, 'Call Sam before quitting');
    await finish(tester);
  }, variant: mac);

  group('another device deletes the task being edited', () {
    const message =
        "This item was deleted, so your latest changes weren't saved.";

    Future<ProviderContainer> typeIntoDeleted(WidgetTester tester) async {
      final c = await boot(tester);
      await open(tester, 'Call Sam');
      final item = (await stored(c, 'call'))!;
      // As a sync writes it: not through the list or the editor.
      await c
          .read(itemRepositoryProvider)
          .upsert(item.copyWith(status: ItemStatus.trashed));
      await tester.pumpAndSettle();
      expect(editor(), findsOneWidget);
      await tester.enterText(titleField(), 'Call Sam on Friday');
      return c;
    }

    Future<void> expectStillDeleted(ProviderContainer c) async {
      final item = (await stored(c, 'call'))!;
      expect(item.status, ItemStatus.trashed);
      expect(item.title, 'Call Sam');
    }

    testWidgets('the inspector says so and closes', (tester) async {
      final c = await typeIntoDeleted(tester);
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
      expect(editor(), findsNothing);
      expect(location(c), '/do');
      await expectStillDeleted(c);
      await finish(tester);
    }, variant: desktop);

    testWidgets('another row opens at once', (tester) async {
      final c = await typeIntoDeleted(tester);
      await open(tester, 'Sweep porch');
      expect(location(c), '/item/sweep?workspace=do');
      expect(editor(), findsOneWidget);
      expect(find.text(message), findsOneWidget);
      await expectStillDeleted(c);
      await finish(tester);
    }, variant: desktop);

    testWidgets('the sidebar opens another page at once', (tester) async {
      final c = await typeIntoDeleted(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(DesktopSidebar),
          matching: find.text('Waiting for'),
        ),
      );
      await tester.pumpAndSettle();
      expect(location(c), '/waiting');
      expect(editor(), findsNothing);
      await expectStillDeleted(c);
      await finish(tester);
    }, variant: desktop);

    testWidgets('quitting is not held up', (tester) async {
      final c = await typeIntoDeleted(tester);
      expect(await tester.binding.handleRequestAppExit(), AppExitResponse.exit);
      await expectStillDeleted(c);
      await finish(tester);
    }, variant: desktop);

    testWidgets(
      'a phone goes back to the list',
      (tester) async {
        final c = await boot(tester, size: const Size(390, 844));
        unawaited(c.read(routerProvider).push('/item/call'));
        await tester.pumpAndSettle();
        await c.read(itemRepositoryProvider).delete('call');
        await tester.enterText(titleField(), 'Call Sam on Friday');
        await tester.pump(const Duration(milliseconds: 700));
        await tester.pumpAndSettle();
        expect(find.text(message), findsOneWidget);
        expect(editor(), findsNothing);
        expect(find.byType(EngageScreen), findsOneWidget);
        expect(await stored(c, 'call'), isNull);
        await finish(tester);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
      }),
    );
  });

  testWidgets('an item link opens in the inspector, and closing it shows the '
      'list', (tester) async {
    final c = await boot(tester);
    unawaited(
      openDeepLink(
        c.read(routerProvider),
        '/item/sweep?workspace=do',
        anchor: '/do',
      ),
    );
    await tester.pumpAndSettle();
    expect(editor(), findsOneWidget);
    expect(selection(tester).selectedId, 'sweep');
    final selected = tester.widget<ItemRow>(row('Sweep porch'));
    expect(selected.highlighted, isTrue);
    expect(selected.onComplete, isNotNull);

    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(editor(), findsNothing);
    expect(location(c), '/do');
    expect(row('Sweep porch'), findsOneWidget);

    // Opened with nothing beneath, the inspector still closes to its list.
    c.read(routerProvider).go('/item/call?workspace=do');
    await tester.pumpAndSettle();
    expect(editor(), findsOneWidget);
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(editor(), findsNothing);
    expect(location(c), '/do');

    // A plain item link still opens the lone editor, and Esc leaves it.
    unawaited(openDeepLink(c.read(routerProvider), '/item/sweep'));
    await tester.pumpAndSettle();
    expect(editor(), findsOneWidget);
    expect(find.byType(EngageScreen), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(editor(), findsNothing);
  }, variant: mac);

  testWidgets('a Waiting for row opens beside its page, which stays live', (
    tester,
  ) async {
    final c = await boot(tester, start: '/waiting');
    await tester.tap(row('Logo from Ana'));
    await tester.pumpAndSettle();
    expect(location(c), '/item/wait?workspace=waiting');
    expect(editor(), findsOneWidget);
    final waiting = tester.widget<ItemRow>(row('Logo from Ana'));
    expect(waiting.highlighted, isTrue);
    expect(waiting.onComplete, isNotNull);
  }, variant: mac);

  testWidgets('without room for three panes the window falls back', (
    tester,
  ) async {
    final c = await boot(tester, size: const Size(1120, 720));
    await open(tester, 'Call Sam');
    expect(location(c), '/item/call?workspace=do');
    expect(find.byType(DesktopSidebar).hitTestable(), findsOneWidget);
    expect(
      tester
          .widget<AdaptiveWorkspace>(find.byType(AdaptiveWorkspace))
          .inspectorWidth,
      inspectorPaneWidth,
    );
    expect(row('Sweep porch').hitTestable(), findsOneWidget);

    // The navigation depends on the window alone, as on every page; the
    // workspace beside it shows the editor alone, with Back, once the list
    // has no room beside it.
    for (final (width, sidebar) in [(820.0, true), (760.0, false)]) {
      await tester.binding.setSurfaceSize(Size(width, 700));
      await tester.pumpAndSettle();
      expect(editor(), findsOneWidget, reason: '$width');
      expect(
        find.byType(DesktopSidebar),
        sidebar ? findsOneWidget : findsNothing,
        reason: '$width',
      );
      expect(
        find.byType(NavigationRail).hitTestable(),
        sidebar ? findsNothing : findsOneWidget,
        reason: '$width',
      );
      expect(row('Sweep porch').hitTestable(), findsNothing, reason: '$width');
      expect(find.byType(BackButton), findsOneWidget, reason: '$width');
    }

    // Too narrow for the labelled rail: the compact one, still beside it.
    await tester.binding.setSurfaceSize(const Size(600, 700));
    await tester.pumpAndSettle();
    expect(editor(), findsOneWidget);
    expect(find.byType(NavigationRail).hitTestable(), findsOneWidget);
    expect(row('Sweep porch').hitTestable(), findsNothing);
    expect(find.byType(BackButton), findsOneWidget);

    // Too small for any navigation: the editor keeps its Back and gets no
    // tab bar.
    await tester.binding.setSurfaceSize(const Size(440, 700));
    await tester.pumpAndSettle();
    expect(editor(), findsOneWidget);
    expect(find.byType(NavigationRail).hitTestable(), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(BackButton), findsOneWidget);
  }, variant: mac);

  testWidgets('the inspector shows the project and its other steps', (
    tester,
  ) async {
    final c = await boot(tester);
    await c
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
    final items = c.read(itemRepositoryProvider);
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
    await tester.pumpAndSettle();
    await open(tester, 'Pack books');
    await tester.enterText(titleField(), 'Pack all books');

    final context = find.byType(InspectorProjectContext);
    await tester.scrollUntilVisible(
      context,
      200,
      scrollable: find
          .descendant(of: editor(), matching: find.byType(Scrollable))
          .first,
    );
    expect(context, findsOneWidget);
    Finder inContext(String text) =>
        find.descendant(of: context, matching: find.text(text));
    expect(inContext('Move house'), findsOneWidget);
    expect(inContext('Living in the new flat'), findsOneWidget);
    expect(inContext('Pack books'), findsNothing);
    expect(inContext('Pack all books'), findsNothing);
    expect(inContext('Book a van'), findsOneWidget);
    expect(inContext('Queued'), findsOneWidget);
    expect(inContext('Keys from agent'), findsOneWidget);
    expect(inContext('Waiting on Lee'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('inspector-open-project')));
    await tester.tap(find.byKey(const Key('inspector-open-project')));
    await tester.pumpAndSettle();
    expect(location(c), '/project/move');
    expect((await stored(c, 'pack'))!.title, 'Pack all books');
    await finish(tester);
  }, variant: mac);

  testWidgets('beside its own project outline the inspector leaves the '
      'project out', (tester) async {
    final c = await boot(tester);
    await c
        .read(projectRepositoryProvider)
        .upsert(
          Project(
            id: 'move',
            title: 'Move house',
            outcome: 'Living in the new flat',
            status: ProjectStatus.active,
            createdAt: now,
            updatedAt: now,
          ),
        );
    final items = c.read(itemRepositoryProvider);
    await items.upsert(
      anItem(
        id: 'pack',
        title: 'Pack books',
        status: ItemStatus.nextAction,
        projectId: 'move',
      ),
    );
    await items.upsert(
      anItem(
        id: 'van',
        title: 'Book a van',
        status: ItemStatus.nextAction,
        projectId: 'move',
      ),
    );
    c.read(routerProvider).go('/item/pack?project=move&workspace=project');
    await tester.pumpAndSettle();

    final footer = tester.widget<ItemEditScreen>(editor()).footerBuilder;
    expect(footer, isNotNull);
    expect(footer!((await stored(c, 'pack'))!), isNull);
    // An item of another project would still name its own.
    expect(
      footer((await stored(c, 'pack'))!.copyWith(projectId: 'site')),
      isA<InspectorProjectContext>(),
    );
    await finish(tester);
  }, variant: mac);

  testWidgets(
    'tablets keep cards and a list that only selects',
    (tester) async {
      await boot(tester);
      expect(find.byType(ItemRow), findsNothing);
      await tester.tap(find.widgetWithText(ItemCard, 'Call Sam'));
      await tester.pumpAndSettle();
      expect(editor(), findsOneWidget);
      expect(
        ItemListSelectionScope.maybeOf(
          tester.element(find.byType(EngageScreen)),
        ),
        isNull,
      );
      final card = tester.widget<ItemCard>(
        find.widgetWithText(ItemCard, 'Sweep porch'),
      );
      expect(card.onComplete, isNull);
      expect(
        tester
            .widget<AdaptiveWorkspace>(find.byType(AdaptiveWorkspace))
            .inspectorWidth,
        isNull,
      );
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );

  // The seed is shared by every test above.
}

/// Next actions in two contexts and one without, one waiting, an area-free
/// project.
Future<void> seed(ProviderContainer c) async {
  final now = DateTime(2026, 5, 14, 9);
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
      .read(projectRepositoryProvider)
      .upsert(
        Project(
          id: 'site',
          title: 'Launch site',
          status: ProjectStatus.active,
          createdAt: now,
          updatedAt: now,
        ),
      );
  final items = c.read(itemRepositoryProvider);
  for (final item in [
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
  ]) {
    await items.upsert(item);
  }
}
