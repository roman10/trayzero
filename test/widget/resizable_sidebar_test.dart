import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/adaptive_workspace.dart';
import 'package:cleartray/features/common/window_title_bar.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/features/settings/settings_controller.dart'
    show sharedPreferencesProvider;
import 'package:cleartray/features/shell/desktop_sidebar.dart';
import 'package:cleartray/features/shell/desktop_toolbar.dart';
import 'package:cleartray/features/shell/resizable_sidebar.dart';
import 'package:cleartray/features/shell/shell_destinations.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/harness.dart';

const _key = 'sidebar_width_v1';

void main() {
  const mac = TargetPlatformVariant({TargetPlatform.macOS});
  const desktop = TargetPlatformVariant({
    TargetPlatform.macOS,
    TargetPlatform.windows,
    TargetPlatform.linux,
  });
  const longName = 'Photo editor for Android and the whole spring launch';
  final now = DateTime(2026, 5, 14, 9);

  final sidebar = find.byType(DesktopSidebar);
  final divider = find.byKey(sidebarDividerKey);
  double width(WidgetTester tester) => tester.getSize(sidebar).width;
  Object? saved(ProviderContainer c) =>
      c.read(sharedPreferencesProvider).get(_key);

  Future<void> resize(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    await tester.pumpAndSettle();
  }

  Future<ProviderContainer> boot(
    WidgetTester tester, {
    Size size = const Size(1280, 800),
    Object? savedWidth,
    double textScale = 1,
    bool onboarded = true,
  }) async {
    ReceiveSharingIntent.setMockValues(
      initialMedia: [],
      mediaStream: const Stream.empty(),
    );
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final env = await TestEnv.create(
      now: now,
      prefsValues: {
        'onboarding_complete_v1': onboarded,
        'reference_tab_enabled_v1': false,
        _key: ?savedWidth,
      },
    );
    addTearDown(env.dispose);
    final c = env.container();
    await c
        .read(contextRepositoryProvider)
        .upsert(
          const GtdContext(
            id: 'calls',
            name: '@Calls to make from the office before noon',
            icon: 'phone',
            color: 0,
            sortOrder: 0,
          ),
        );
    for (final (id, title) in [('long', longName), ('short', 'Taxes')]) {
      await c
          .read(projectRepositoryProvider)
          .upsert(
            Project(
              id: id,
              title: title,
              status: ProjectStatus.active,
              createdAt: now,
              updatedAt: now,
            ),
          );
    }
    for (var i = 0; i < 3; i++) {
      await c
          .read(itemRepositoryProvider)
          .upsert(
            anItem(
              id: 'a$i',
              title: 'Task $i',
              status: ItemStatus.nextAction,
              contextId: 'calls',
            ),
          );
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(container: c, child: const TrayzeroApp()),
    );
    await tester.pumpAndSettle();
    return c;
  }

  Future<TestGesture> press(WidgetTester tester, {Offset? at}) =>
      tester.startGesture(
        at ?? tester.getCenter(divider),
        kind: PointerDeviceKind.mouse,
      );

  Future<void> drag(WidgetTester tester, double dx) async {
    final gesture = await press(tester);
    await gesture.moveBy(Offset(dx / 2, 0));
    await gesture.moveBy(Offset(dx / 2, 0));
    await gesture.up();
    await tester.pumpAndSettle();
  }

  Color? line(WidgetTester tester) {
    final box = tester.widget<DecoratedBox>(
      find.descendant(of: divider, matching: find.byType(DecoratedBox)).last,
    );
    return (box.decoration as BoxDecoration).color;
  }

  ColorScheme scheme(WidgetTester tester) =>
      Theme.of(tester.element(sidebar)).colorScheme;

  Future<void> focusDivider(WidgetTester tester) async {
    for (var i = 0; i < 60; i++) {
      if (FocusManager.instance.primaryFocus?.debugLabel == 'Sidebar divider') {
        return;
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    }
    fail('Tab never reached the divider');
  }

  testWidgets('by default the sidebar is 232px and its edge draws nothing', (
    tester,
  ) async {
    final c = await boot(tester);
    expect(width(tester), 232);
    expect(tester.getTopLeft(find.byType(DesktopToolbar)).dx, 232);
    expect(saved(c), isNull);
    // 8px, 3 of them over the sidebar, below the bar that moves the window.
    final grab = tester.getRect(divider);
    expect(grab.left, 229);
    expect(grab.width, 8);
    expect(grab.bottom, 800);
    expect(
      grab.top,
      defaultTargetPlatform == TargetPlatform.macOS ? desktopToolbarHeight : 0,
    );
    expect(line(tester)!.a, 0);
  }, variant: desktop);

  testWidgets('a drag resizes live and saves when let go', (tester) async {
    final c = await boot(tester);
    final gesture = await press(tester);
    await gesture.moveBy(const Offset(30, 0));
    await tester.pump();
    expect(width(tester), 262);
    expect(tester.getTopLeft(find.byType(DesktopToolbar)).dx, 262);
    expect(line(tester), scheme(tester).primary);
    await gesture.moveBy(const Offset(40, 200));
    await tester.pump();
    expect(width(tester), 302);
    expect(saved(c), isNull);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(width(tester), 302);
    expect(saved(c), 302.0);
    expect(line(tester), isNot(scheme(tester).primary));
  }, variant: desktop);

  testWidgets('a drag stops at 200 and 400 and waits for the pointer', (
    tester,
  ) async {
    final c = await boot(tester);
    final gesture = await press(tester);
    await gesture.moveBy(const Offset(268, 0));
    await tester.pump();
    expect(width(tester), 400);
    // 100 past the limit, then back 90: still past it.
    await gesture.moveBy(const Offset(-90, 0));
    await tester.pump();
    expect(width(tester), 400);
    await gesture.moveBy(const Offset(-20, 0));
    await tester.pump();
    expect(width(tester), 390);
    await gesture.moveBy(const Offset(-380, 0));
    await tester.pump();
    expect(width(tester), 200);
    expect(sidebar, findsOneWidget);
    await gesture.moveBy(const Offset(180, 0));
    await tester.pump();
    expect(width(tester), 200);
    await gesture.moveBy(const Offset(20, 0));
    await tester.pump();
    expect(width(tester), 210);
    await gesture.moveBy(const Offset(-40, 0));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(saved(c), 200.0);
  }, variant: mac);

  testWidgets('a narrow window takes the extra width and gives it back', (
    tester,
  ) async {
    final c = await boot(tester, savedWidth: 380.0);
    expect(width(tester), 380);
    await resize(tester, const Size(861, 800));
    expect(width(tester), 300);
    // Pushing against the window's limit is not a new choice.
    await drag(tester, 50);
    expect(width(tester), 300);
    expect(saved(c), 380.0);
    await resize(tester, const Size(1280, 800));
    expect(width(tester), 380);
    // A drag in the narrow window is, and starts from what it shows.
    await resize(tester, const Size(861, 800));
    await drag(tester, -20);
    expect(saved(c), 280.0);
  }, variant: mac);

  for (final chosen in [200.0, 232.0, 400.0]) {
    testWidgets('with $chosen chosen the rail still takes over below 793px', (
      tester,
    ) async {
      await boot(tester, size: const Size(793, 800), savedWidth: chosen);
      expect(width(tester), chosen == 200 ? 200 : 232);
      await resize(tester, const Size(792, 800));
      expect(sidebar, findsNothing);
      expect(divider, findsNothing);
      expect(find.byType(NavigationRail).hitTestable(), findsOneWidget);
      await resize(tester, const Size(793, 800));
      expect(width(tester), chosen == 200 ? 200 : 232);
    }, variant: mac);
  }

  testWidgets('the rail threshold and the widths follow the text size', (
    tester,
  ) async {
    const size = Size(792 * 1.5 + 1, 1000);
    final c = await boot(tester, size: size, textScale: 1.5, savedWidth: 300.0);
    expect(width(tester), moreOrLessEquals(232 * 1.5, epsilon: .01));
    await resize(tester, Size(size.width - 1, size.height));
    expect(sidebar, findsNothing);
    await resize(tester, const Size(1600, 1000));
    expect(width(tester), 450);
    // 30 on screen is 20 at 1x text.
    await drag(tester, 30);
    expect(width(tester), 480);
    expect(saved(c), 320.0);
  }, variant: mac);

  testWidgets('a double-click goes back to 232, a click does nothing', (
    tester,
  ) async {
    final c = await boot(tester, savedWidth: 300.0);
    final at = tester.getCenter(divider);
    Future<void> click() async {
      final gesture = await press(tester, at: at);
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 80));
    }

    await click();
    await tester.pump(const Duration(seconds: 1));
    expect(width(tester), 300);
    expect(saved(c), 300.0);
    await click();
    await click();
    await tester.pumpAndSettle();
    expect(width(tester), 232);
    expect(saved(c), isNull);
  }, variant: mac);

  testWidgets('the keyboard moves the focused divider', (tester) async {
    final c = await boot(tester, savedWidth: 390.0);
    await resize(tester, const Size(861, 800));
    await focusDivider(tester);
    expect(line(tester), scheme(tester).primary);
    Future<void> key(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    // At the window's limit already: the choice stays.
    await key(LogicalKeyboardKey.arrowRight);
    await key(LogicalKeyboardKey.end);
    expect(saved(c), 390.0);
    // From the width on screen, not the saved one.
    await key(LogicalKeyboardKey.arrowLeft);
    expect(width(tester), 284);
    expect(saved(c), 284.0);
    await key(LogicalKeyboardKey.arrowRight);
    expect(width(tester), 300);
    await key(LogicalKeyboardKey.home);
    expect(width(tester), 200);
    await key(LogicalKeyboardKey.arrowLeft);
    expect(width(tester), 200);
    await key(LogicalKeyboardKey.end);
    expect(width(tester), 300);
    expect(FocusManager.instance.primaryFocus!.debugLabel, 'Sidebar divider');
  }, variant: mac);

  testWidgets('arrow keys elsewhere pass over the divider', (tester) async {
    final c = await boot(tester);
    c.read(routerProvider).go('/do');
    await tester.pumpAndSettle();
    bool inSidebar() =>
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<DesktopSidebar>() !=
        null;
    for (var i = 0; i < 60 && !inSidebar(); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(inSidebar(), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(inSidebar(), isFalse);
    expect(
      FocusManager.instance.primaryFocus!.debugLabel,
      isNot('Sidebar divider'),
    );
    expect(width(tester), 232);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(
      FocusManager.instance.primaryFocus!.debugLabel,
      isNot('Sidebar divider'),
    );
    expect(width(tester), 232);
  }, variant: mac);

  testWidgets('Mac exposes width changes as accessible presses', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final c = await boot(tester);
    const wider = 'Widen sidebar';
    const narrower = 'Narrow sidebar';
    SemanticsData data(String label) =>
        tester.getSemantics(find.bySemanticsLabel(label)).getSemanticsData();
    Future<void> press(String label) async {
      tester.semantics.performAction(
        find.semantics.byLabel(label),
        SemanticsAction.tap,
      );
      await tester.pumpAndSettle();
    }

    expect(find.bySemanticsLabel('Sidebar width'), findsNothing);
    for (final label in [wider, narrower]) {
      expect(data(label).flagsCollection.isButton, isTrue);
      expect(data(label).value, '232 px');
      expect(data(label).hasAction(SemanticsAction.tap), isTrue);
    }
    await press(wider);
    expect(width(tester), 248);
    expect(saved(c), 248);
    expect(data(narrower).value, '248 px');
    await press(narrower);
    expect(saved(c), isNull);
    await press(narrower);
    await press(narrower);
    expect(width(tester), 200);
    expect(data(narrower).hasAction(SemanticsAction.tap), isFalse);
    expect(data(wider).hasAction(SemanticsAction.tap), isTrue);
    await resize(tester, const Size(800, 800));
    for (var i = 0; i < 3; i++) {
      await press(wider);
    }
    // Leave 560 px for content and 1 px for the border.
    expect(width(tester), 239);
    expect(data(wider).hasAction(SemanticsAction.tap), isFalse);
    expect(data(narrower).hasAction(SemanticsAction.tap), isTrue);
    semantics.dispose();
  }, variant: mac);

  testWidgets(
    'other desktops expose adjustable slider actions',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final c = await boot(tester);
      SemanticsNode node() =>
          tester.getSemantics(find.bySemanticsLabel('Sidebar width'));
      SemanticsData data() => node().getSemanticsData();
      expect(data().flagsCollection.isSlider, isTrue);
      expect(data().value, '232 px');
      expect(data().increasedValue, '248 px');
      expect(data().decreasedValue, '216 px');
      Future<void> act(SemanticsAction action) async {
        tester.semantics.performAction(
          find.semantics.byLabel('Sidebar width'),
          action,
        );
        await tester.pumpAndSettle();
      }

      await act(SemanticsAction.increase);
      expect(data().value, '248 px');
      expect(saved(c), 248.0);
      await act(SemanticsAction.decrease);
      await act(SemanticsAction.decrease);
      await act(SemanticsAction.decrease);
      expect(data().value, '200 px');
      expect(data().hasAction(SemanticsAction.decrease), isFalse);
      expect(data().hasAction(SemanticsAction.increase), isTrue);
      semantics.dispose();
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.linux,
    }),
  );

  testWidgets('the pointer over it thickens the line and changes the cursor, '
      'also when a drag leaves it', (tester) async {
    await boot(tester);
    MouseCursor? cursor() =>
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
    final gesture = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
      pointer: 1,
    );
    await gesture.addPointer(location: tester.getCenter(divider));
    addTearDown(gesture.removePointer);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    expect(line(tester)!.a, 0);
    await tester.pumpAndSettle();
    expect(line(tester), scheme(tester).onSurfaceVariant);
    expect(cursor(), SystemMouseCursors.resizeLeftRight);

    await gesture.down(tester.getCenter(divider));
    await gesture.moveBy(const Offset(500, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(1, 0));
    expect(width(tester), 400);
    expect(cursor(), SystemMouseCursors.resizeLeftRight);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(cursor(), isNot(SystemMouseCursors.resizeLeftRight));
    expect(line(tester)!.a, 0);
  }, variant: mac);

  testWidgets('on a Mac the bar beside it still moves the window', (
    tester,
  ) async {
    final calls = <String>[];
    const channel = MethodChannel('app.trayzero/title_bar');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'getState') {
        return {'fullScreen': false, 'buttonsEnd': 79.0};
      }
      calls.add(call.method);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await boot(tester);
    expect(find.byType(TitleBarNavigation), findsWidgets);
    final gesture = await press(tester, at: const Offset(234, 5));
    await gesture.moveBy(const Offset(20, 0));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(calls, contains('startDrag'));
    expect(width(tester), 232);
  }, variant: mac);

  testWidgets('a saved width is used, and a bad one ignored', (tester) async {
    for (final (value, shown) in <(Object, double)>[
      (310.0, 310),
      (310, 310),
      (1000.0, 400),
      (10.0, 200),
      (double.nan, 232),
      (double.infinity, 232),
      ('wide', 232),
      (true, 232),
    ]) {
      SharedPreferences.setMockInitialValues({_key: value});
      final prefs = await SharedPreferences.getInstance();
      final notifier = SidebarWidthPreference(prefs);
      expect(notifier.state, shown, reason: '$value');
      // And replaced by the next choice.
      await notifier.set(260);
      expect(prefs.get(_key), 260.0, reason: '$value');
      notifier.dispose();
    }
  });

  testWidgets('a cut-off name shows in full in a tooltip', (tester) async {
    final semantics = tester.ensureSemantics();
    await boot(tester);
    final name = find.descendant(of: sidebar, matching: find.text(longName));
    expect(find.byTooltip(longName), findsOneWidget);
    expect(
      find.byTooltip('Calls to make from the office before noon'),
      findsOneWidget,
    );
    expect(find.byTooltip('Taxes'), findsNothing);
    expect(
      tester.renderObject<RenderParagraph>(name).didExceedMaxLines,
      isTrue,
    );
    // Once for screen readers: the row's name, no tooltip.
    final node = tester.getSemantics(name).getSemanticsData();
    expect(node.tooltip, isNot(contains(longName)));
    expect(longName.allMatches(node.label), hasLength(1));

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(name));
    addTearDown(mouse.removePointer);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text(longName), findsNWidgets(2));

    // The marker keeps its own tooltip, alone.
    final marker = find.byTooltip('No next action defined').first;
    await mouse.moveTo(tester.getCenter(marker));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('No next action defined'), findsOneWidget);
    expect(find.text(longName), findsOneWidget);

    // Wide enough for the whole name: no tooltip.
    await mouse.moveTo(const Offset(800, 400));
    await tester.pumpAndSettle();
    await drag(tester, 168);
    expect(
      find.byTooltip(longName).evaluate().isNotEmpty,
      tester.renderObject<RenderParagraph>(name).didExceedMaxLines,
    );
    semantics.dispose();
  }, variant: mac);

  testWidgets('an unsaved draft survives a drag that leaves the editor no room '
      'beside its list', (tester) async {
    final c = await boot(tester, size: const Size(1100, 800));
    c.read(routerProvider).go('/do');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Task 1'));
    await tester.pumpAndSettle();
    bool beside() => tester
        .widget<WorkspaceDetailScope>(find.byType(WorkspaceDetailScope))
        .sidePane;
    expect(beside(), isTrue);
    Finder field(String text) => find.byWidgetPredicate(
      (w) => w is EditableText && w.controller.text == text,
    );
    bool focused(String text) =>
        tester.widget<EditableText>(field(text)).focusNode.hasFocus;
    const notes = 'Bring the old one too';
    await tester.enterText(field('Task 1'), 'Task 1, half typed');
    await tester.enterText(field('').last, notes);
    final editor = tester.state(find.byType(ItemEditScreen));

    final gesture = await press(tester);
    await gesture.moveBy(const Offset(100, 0));
    await tester.pump();
    for (final (dx, shown) in [(100.0, false), (-200.0, true)]) {
      await gesture.moveBy(Offset(dx, 0));
      await tester.pump();
      await tester.pump();
      expect(beside(), shown);
      expect(tester.state(find.byType(ItemEditScreen)), same(editor));
      expect(field('Task 1, half typed'), findsOneWidget);
      expect(field(notes), findsOneWidget);
      // And typing goes on where it was.
      expect(focused(notes), isTrue);
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(field(notes), findsOneWidget);
    // The editor saves after a pause, then says so for a while.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    final item = await c.read(itemRepositoryProvider).getById('a1');
    expect((item!.title, item.notes), ('Task 1, half typed', notes));
  }, variant: mac);

  testWidgets('onboarding has no divider', (tester) async {
    await boot(tester, onboarded: false);
    expect(sidebar, findsNothing);
    expect(divider, findsNothing);
  }, variant: mac);

  testWidgets('a drag ends when the rail takes over, and saves nothing', (
    tester,
  ) async {
    final c = await boot(tester);
    final gesture = await press(tester);
    await gesture.moveBy(const Offset(60, 0));
    await tester.pump();
    expect(width(tester), 292);
    await resize(tester, const Size(700, 800));
    expect(divider, findsNothing);
    await gesture.moveBy(const Offset(20, 0));
    await resize(tester, const Size(1280, 800));
    expect(width(tester), 232);
    expect(line(tester), isNot(scheme(tester).primary));
    await gesture.moveBy(const Offset(20, 0));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(width(tester), 232);
    expect(saved(c), isNull);
    // And the divider works again.
    await drag(tester, 20);
    expect(saved(c), 252.0);
  }, variant: mac);

  group('the panes alone', () {
    Future<ProviderContainer> pump(
      WidgetTester tester, {
      TextDirection direction = TextDirection.ltr,
      VoidCallback? onPage,
      VoidCallback? onSidebar,
    }) async {
      SharedPreferences.setMockInitialValues({});
      final c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
        ],
      );
      addTearDown(c.dispose);
      Widget counted(String key, VoidCallback? onBuild) => Builder(
        key: ValueKey(key),
        builder: (_) {
          onBuild?.call();
          return const SizedBox.expand();
        },
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Directionality(
              textDirection: direction,
              child: ShellPanes(
                page: counted('page', onPage),
                rail: const SizedBox.shrink(),
                railInset: 0,
                sidebar: counted('side', onSidebar),
                maxSidebarWidth: desktopSidebarMaxWidth,
                scale: 1,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return c;
    }

    final side = find.byKey(const ValueKey('side'));
    final page = find.byKey(const ValueKey('page'));

    testWidgets('right to left, the edge follows the pointer and the arrows', (
      tester,
    ) async {
      await pump(tester, direction: TextDirection.rtl);
      expect(tester.getRect(side), const Rect.fromLTRB(568, 0, 800, 600));
      expect(tester.getRect(page), const Rect.fromLTRB(0, 0, 568, 600));
      // 3px over the sidebar, the rest over the page.
      expect(tester.getRect(divider).right, 571);
      await drag(tester, -40);
      expect(tester.getRect(side).left, 528);
      await drag(tester, 20);
      expect(tester.getRect(side).left, 548);
      await focusDivider(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(tester.getRect(side).left, 532);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pumpAndSettle();
      expect(tester.getSize(side).width, 200);
    }, variant: mac);

    testWidgets('a drag lays the panes out again without building them', (
      tester,
    ) async {
      var builds = 0;
      await pump(tester, onPage: () => builds++, onSidebar: () => builds++);
      builds = 0;
      await drag(tester, 60);
      expect(tester.getSize(side).width, 292);
      expect(builds, 0);
    }, variant: mac);
  });
}
