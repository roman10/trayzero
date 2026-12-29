import 'dart:async';

import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/image_viewer.dart';
import 'package:cleartray/features/common/window_title_bar.dart';
import 'package:cleartray/features/onboarding/onboarding_screen.dart';
import 'package:cleartray/features/search/command_palette.dart';
import 'package:cleartray/features/shell/desktop_sidebar.dart';
import 'package:cleartray/features/shell/desktop_toolbar.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';

/// The title bar merged with the app's own bar on macOS (ADR 0029): what
/// each layout keeps free for the traffic lights, and what moves the window.
void main() {
  const mac = TargetPlatformVariant({TargetPlatform.macOS});
  const channel = MethodChannel('app.trayzero/title_bar');

  // What the window answers: the zoom button ends 79 points from its left.
  const buttonsEnd = 79.0;
  final lights = Offset.zero & const Size(buttonsEnd, 40);
  late List<String> calls;

  Future<void> sendState(
    WidgetTester tester, {
    required bool fullScreen,
  }) async {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      channel.name,
      const StandardMethodCodec().encodeMethodCall(
        MethodCall('stateChanged', {
          'fullScreen': fullScreen,
          'buttonsEnd': buttonsEnd,
        }),
      ),
      (_) {},
    );
    await tester.pumpAndSettle();
  }

  Future<ProviderContainer> boot(
    WidgetTester tester, {
    Size size = const Size(1280, 800),
    bool fullScreen = false,
    bool onboarded = true,
    double textScale = 1,
  }) async {
    calls = [];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'getState') {
        return {'fullScreen': fullScreen, 'buttonsEnd': buttonsEnd};
      }
      calls.add(call.method);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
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
      now: DateTime(2026, 5, 14, 9),
      prefsValues: {
        'onboarding_complete_v1': onboarded,
        'reference_tab_enabled_v1': false,
      },
    );
    addTearDown(env.dispose);
    final c = env.container();
    await c
        .read(itemRepositoryProvider)
        .upsert(
          anItem(id: 'a', title: 'Sweep porch', status: ItemStatus.nextAction),
        );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: c, child: const TrayzeroApp()),
    );
    await tester.pumpAndSettle();
    return c;
  }

  Future<void> open(
    WidgetTester tester,
    ProviderContainer c,
    String location,
  ) async {
    c.read(routerProvider).go(location);
    await tester.pumpAndSettle();
  }

  Future<void> push(
    WidgetTester tester,
    ProviderContainer c,
    String location,
  ) async {
    unawaited(c.read(routerProvider).push(location));
    await tester.pumpAndSettle();
  }

  Future<void> dragFrom(WidgetTester tester, Offset from) async {
    final gesture = await tester.startGesture(
      from,
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveBy(const Offset(12, 0));
    await gesture.moveBy(const Offset(12, 0));
    await gesture.up();
    await tester.pumpAndSettle();
  }

  /// No button, field or title on screen is under the traffic lights.
  void expectLightsClear(String reason) {
    final widgets = find.byWidgetPredicate(
      (w) =>
          w is ButtonStyleButton ||
          w is IconButton ||
          w is InkWell ||
          w is EditableText ||
          w is ListTile ||
          w is Text,
    );
    for (final element in widgets.hitTestable().evaluate()) {
      final box = element.renderObject! as RenderBox;
      final rect = box.localToGlobal(Offset.zero) & box.size;
      expect(
        rect.overlaps(lights),
        isFalse,
        reason: '$reason: ${element.widget} at $rect',
      );
    }
  }

  testWidgets('the sidebar starts below the lights, the page at the top', (
    tester,
  ) async {
    await boot(tester);
    expect(
      tester.getTopLeft(find.byType(DesktopToolbar)),
      const Offset(232, 0),
    );
    expect(tester.getTopLeft(find.byType(DesktopSidebar)), Offset.zero);
    final first = find
        .descendant(
          of: find.byType(DesktopSidebar),
          matching: find.byType(InkWell),
        )
        .first;
    expect(tester.getTopLeft(first).dy, closeTo(titleBarHeight, 1));
    expectLightsClear('sidebar');

    await dragFrom(tester, const Offset(150, 20));
    expect(calls, ['startDrag']);
  }, variant: mac);

  testWidgets('full screen gives the room back, and leaving takes it', (
    tester,
  ) async {
    await boot(tester);
    double firstRow() => tester
        .getTopLeft(
          find
              .descendant(
                of: find.byType(DesktopSidebar),
                matching: find.byType(InkWell),
              )
              .first,
        )
        .dy;
    final windowed = firstRow();
    await sendState(tester, fullScreen: true);
    expect(firstRow(), windowed - 40);
    await sendState(tester, fullScreen: false);
    expect(firstRow(), windowed);
  }, variant: mac);

  testWidgets('a window already in full screen is asked at start', (
    tester,
  ) async {
    await boot(tester, fullScreen: true, size: const Size(460, 700));
    final title = find.descendant(
      of: find.byType(AppBar),
      matching: find.text('Inbox'),
    );
    expect(tester.getTopLeft(find.byType(AppBar)), Offset.zero);
    expect(tester.getTopLeft(title).dx, lessThan(buttonsEnd));
  }, variant: mac);

  for (final (name, size, scale) in [
    ('labelled rail', const Size(760, 700), 1.0),
    ('compact rail', const Size(600, 700), 1.0),
    ('compact rail in a short window', const Size(600, 462), 1.0),
    ('no navigation', const Size(460, 700), 1.0),
    ('no navigation, large text', const Size(600, 700), 1.6),
    ('sidebar, large text', const Size(1400, 900), 1.6),
  ]) {
    testWidgets('$name: every page keeps clear and can move the window', (
      tester,
    ) async {
      final c = await boot(tester, size: size, textScale: scale);
      for (final location in [
        '/inbox',
        '/do',
        '/projects',
        '/review',
        '/settings',
        '/search',
        '/review/weekly',
        '/settings/appearance',
        '/item/a?workspace=do',
      ]) {
        await open(tester, c, '/inbox');
        if (location != '/inbox') await push(tester, c, location);
        expectLightsClear('$name $location');
        final bars = find.byType(WindowDragArea).hitTestable();
        expect(bars, findsWidgets, reason: location);
        final top = find.byType(AppBar).hitTestable();
        if (top.evaluate().isNotEmpty) {
          expect(tester.getTopLeft(top.first).dy, 0, reason: location);
        }
        calls.clear();
        // Between the lights and the top edge: always empty.
        await dragFrom(tester, const Offset(40, 4));
        expect(calls, ['startDrag'], reason: location);
      }
      expect(tester.takeException(), isNull);
    }, variant: mac);
  }

  testWidgets("the rail's colour reaches the top, behind the lights", (
    tester,
  ) async {
    await boot(tester, size: const Size(600, 700));
    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    final behind = find.ancestor(
      of: find.byType(NavigationRail),
      matching: find.byWidgetPredicate(
        (w) => w is ColoredBox && w.color == rail.backgroundColor,
      ),
    );
    expect(tester.getTopLeft(behind.first), Offset.zero);
  }, variant: mac);

  testWidgets('without navigation Back sits beside the lights', (tester) async {
    final c = await boot(tester, size: const Size(460, 700));
    await push(tester, c, '/settings/appearance');
    final back = tester.getRect(find.byType(BackButton));
    expect(back.left, greaterThan(buttonsEnd));
    expect(back.center.dy, closeTo(titleBarHeight / 2, 2));
    await tester.tap(find.byType(BackButton), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(find.byType(BackButton), findsNothing);
    expect(calls, isEmpty);
  }, variant: mac);

  testWidgets('an editor beside its list has no room kept for the lights', (
    tester,
  ) async {
    final c = await boot(tester, size: const Size(1280, 800));
    await push(tester, c, '/item/a?workspace=do');
    expect(find.byType(ItemEditScreen), findsOneWidget);
    for (final bar in find.byType(DesktopToolbar).evaluate()) {
      final box = bar.renderObject! as RenderBox;
      expect(box.localToGlobal(Offset.zero).dy, 0);
    }
  }, variant: mac);

  testWidgets('onboarding starts below the lights and moves the window', (
    tester,
  ) async {
    await boot(tester, onboarded: false, size: const Size(600, 700));
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Trayzero')).dy,
      greaterThan(titleBarHeight),
    );
    expectLightsClear('onboarding');
    await dragFrom(tester, const Offset(300, 20));
    expect(calls, ['startDrag']);
  }, variant: mac);

  testWidgets('a page over the whole window puts its bar beside the lights', (
    tester,
  ) async {
    await boot(tester);
    unawaited(
      showImageViewer(
        tester.element(find.byType(DesktopToolbar)),
        images: const [ViewerImage(path: '/none.png', heroTag: 'x', name: 'x')],
      ),
    );
    await tester.pumpAndSettle();
    final close = find.tooltip('Close');
    expect(tester.getTopLeft(close).dx, greaterThan(buttonsEnd));
    expect(tester.getCenter(close).dy, lessThan(titleBarHeight));
    await dragFrom(tester, const Offset(700, 20));
    expect(calls, ['startDrag']);
    await tester.tap(close);
    await tester.pumpAndSettle();
    expect(close, findsNothing);
  }, variant: mac);

  testWidgets('a dialog keeps below the lights; above it the window moves', (
    tester,
  ) async {
    await boot(tester, size: const Size(1000, 700));
    unawaited(
      showDialog<void>(
        context: tester.element(find.byType(DesktopToolbar)),
        builder: (_) =>
            const Dialog(child: SizedBox(key: Key('tall'), height: 2000)),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(const Key('tall'))).dy,
      greaterThanOrEqualTo(titleBarHeight),
    );
    await dragFrom(tester, const Offset(600, 20));
    expect(calls, ['startDrag']);
    expect(find.byKey(const Key('tall')), findsOneWidget);

    // The barrier itself still closes it, and the bar is itself again.
    await tester.tapAt(const Offset(10, 650));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tall')), findsNothing);
    await tester.tap(find.byKey(desktopCaptureFieldKey));
    await tester.pumpAndSettle();
    expect(calls, ['startDrag']);
  }, variant: mac);

  testWidgets('a page changing under a dialog leaves the dialog in front', (
    tester,
  ) async {
    final c = await boot(tester);
    expect(macMenuPageContext(), isNotNull);
    unawaited(
      showDialog<void>(
        context: tester.element(find.byType(DesktopToolbar)),
        builder: (_) => const Dialog(child: SizedBox(key: Key('dialog'))),
      ),
    );
    await tester.pumpAndSettle();
    expect(macMenuPageContext(), isNull);

    await open(tester, c, '/settings/appearance');
    expect(find.byKey(const Key('dialog')), findsOneWidget);
    expect(macMenuPageContext(), isNull);
    await dragFrom(tester, const Offset(600, 20));
    expect(calls, ['startDrag']);
  }, variant: mac);

  testWidgets("the bar's title and empty parts move the window", (
    tester,
  ) async {
    final c = await boot(tester);
    await open(tester, c, '/review');
    await dragFrom(tester, const Offset(500, 4));
    await dragFrom(
      tester,
      tester.getCenter(
        find.descendant(
          of: find.byType(DesktopToolbar),
          matching: find.text('Review'),
        ),
      ),
    );
    expect(calls, ['startDrag', 'startDrag']);

    // The window counts the clicks and acts on a double-click.
    calls.clear();
    await tester.tapAt(const Offset(500, 4), kind: PointerDeviceKind.mouse);
    await tester.tapAt(const Offset(500, 4), kind: PointerDeviceKind.mouse);
    await tester.tapAt(
      const Offset(500, 4),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryButton,
    );
    expect(calls, ['click', 'click']);
  }, variant: mac);

  testWidgets("the bar's controls keep their clicks and drags", (tester) async {
    await boot(tester);
    final field = find.byKey(desktopCaptureFieldKey);
    await tester.enterText(field, 'Buy oat milk');
    await tester.pumpAndSettle();
    final text = find.descendant(
      of: field,
      matching: find.byType(EditableText),
    );
    final from = tester.getTopLeft(text) + const Offset(2, 8);
    final gesture = await tester.startGesture(
      from,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    await gesture.moveBy(const Offset(20, 0));
    await gesture.moveBy(const Offset(40, 0));
    await gesture.up();
    await tester.pumpAndSettle();
    final selection = tester.widget<EditableText>(text).controller.selection;
    expect(selection.isCollapsed, isFalse);

    final palette = find.byKey(desktopPaletteButtonKey);
    await dragFrom(tester, tester.getCenter(palette));
    expect(calls, isEmpty);

    // One click, one frame: no wait for a possible double-click.
    await tester.tap(palette, kind: PointerDeviceKind.mouse);
    await tester.pump();
    await tester.pump();
    expect(find.byKey(commandPalettePanelKey), findsOneWidget);
    expect(calls, isEmpty);
  }, variant: mac);

  testWidgets(
    'nothing changes where the window has a title bar',
    (tester) async {
      await boot(tester);
      if (isDesktopVariant(defaultTargetPlatform)) {
        final first = find
            .descendant(
              of: find.byType(DesktopSidebar),
              matching: find.byType(InkWell),
            )
            .first;
        expect(tester.getTopLeft(first).dy, closeTo(12, 1));
        await dragFrom(tester, const Offset(500, 4));
      }
      expect(
        MediaQuery.paddingOf(tester.element(find.byType(Scaffold).last)).top,
        0,
      );
      await sendState(tester, fullScreen: false);
      expect(
        MediaQuery.paddingOf(tester.element(find.byType(Scaffold).last)).top,
        0,
      );
      expect(calls, isEmpty);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.linux,
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );
}

bool isDesktopVariant(TargetPlatform platform) =>
    platform == TargetPlatform.windows || platform == TargetPlatform.linux;
