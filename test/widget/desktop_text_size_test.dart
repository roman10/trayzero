import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/appearance_controller.dart';
import 'package:cleartray/data/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/capture/capture_sheet.dart';
import 'package:cleartray/features/search/command_palette.dart';
import 'package:cleartray/features/settings/text_size_settings.dart';
import 'package:cleartray/features/shell/desktop_sidebar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';
import '../support/menu_bar_recorder.dart';

/// The desktop text size (ADR 0035).
void main() {
  const mac = TargetPlatformVariant({TargetPlatform.macOS});
  const others = TargetPlatformVariant({
    TargetPlatform.windows,
    TargetPlatform.linux,
  });
  final now = DateTime(2026, 5, 14, 9);

  Future<ProviderContainer> boot(
    WidgetTester tester, {
    Size size = const Size(1200, 766),
    Map<String, Object> prefs = const {},
    double system = 1,
  }) async {
    ReceiveSharingIntent.setMockValues(
      initialMedia: [],
      mediaStream: const Stream.empty(),
    );
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = system;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final env = await TestEnv.create(
      now: now,
      prefsValues: {
        'onboarding_complete_v1': true,
        'reference_tab_enabled_v1': false,
        'today_enabled': true,
        ...prefs,
      },
    );
    addTearDown(env.dispose);
    final c = env.container();
    await c
        .read(projectRepositoryProvider)
        .upsert(
          Project(
            id: 'site',
            title: 'Relaunch the website',
            status: ProjectStatus.active,
            createdAt: now,
            updatedAt: now,
          ),
        );
    for (final item in [
      anItem(id: 'in', title: 'Ask about the parking permit'),
      anItem(
        id: 'a',
        title: 'Call the printer about the banner quote',
        status: ItemStatus.nextAction,
        projectId: 'site',
        dueAt: DateTime(2026, 5, 15),
      ),
      anItem(
        id: 'w',
        title: 'Logo files',
        status: ItemStatus.waiting,
        waitingOn: 'Ana',
      ),
      anItem(
        id: 'c',
        title: 'Team lunch',
        status: ItemStatus.calendar,
        dueAt: DateTime(2026, 5, 14, 12, 30),
      ),
    ]) {
      await c.read(itemRepositoryProvider).upsert(item);
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(container: c, child: const TrayzeroApp()),
    );
    await tester.pumpAndSettle();
    return c;
  }

  Future<void> press(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    LogicalKeyboardKey modifier = LogicalKeyboardKey.meta,
    bool shift = false,
    PhysicalKeyboardKey? physical,
  }) async {
    await tester.sendKeyDownEvent(modifier);
    if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
    await tester.sendKeyEvent(key, physicalKey: physical);
    if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
    await tester.sendKeyUpEvent(modifier);
    await tester.pumpAndSettle();
  }

  /// As the View menu does, whatever has focus.
  Future<void> openCommandPaletteFromMenu(WidgetTester tester) async {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'app.trayzero/desktop_commands',
      const StandardMethodCodec().encodeMethodCall(
        const MethodCall('commandPalette'),
      ),
      (_) {},
    );
    await tester.pumpAndSettle();
  }

  int size(ProviderContainer c) => c.read(appearanceProvider).textSize;
  double scale(WidgetTester tester) => MediaQuery.textScalerOf(
    tester.element(find.byType(Scaffold).first),
  ).scale(10);

  for (final percent in [100, 150, 200]) {
    testWidgets(
      'the bottom bar shows whole labels at $percent%',
      (tester) async {
        final c = await boot(
          tester,
          // At 100% a wider window has the rail instead.
          size: Size(percent == 100 ? 466 : 700, 766),
          prefs: {'text_size_percent': percent},
        );
        expect(size(c), percent);
        final bar = tester.getRect(find.byType(NavigationBar));
        expect(bar.bottom, 766);
        if (percent == 100) expect(bar.height, 64);
        for (final label in ['Inbox', 'Do', 'Projects', 'Review', 'Settings']) {
          final text = tester.getRect(
            find.descendant(
              of: find.byType(NavigationBar),
              matching: find.text(label),
            ),
          );
          expect(text.bottom, lessThanOrEqualTo(bar.bottom), reason: label);
          expect(text.top, greaterThan(bar.top), reason: label);
        }
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.macOS,
        TargetPlatform.linux,
      }),
    );
  }

  testWidgets('⌘+, ⌘− and ⌘0 change text and icons', (tester) async {
    final c = await boot(tester);
    final icon = find
        .descendant(
          of: find.byType(DesktopSidebar),
          matching: find.byIcon(Icons.tune),
        )
        .first;
    final before = tester.getSize(icon);
    await press(tester, LogicalKeyboardKey.equal);
    expect(size(c), 110);
    await press(tester, LogicalKeyboardKey.equal, shift: true);
    expect(size(c), 125);
    expect(scale(tester), 12.5);
    expect(tester.getSize(icon).width, closeTo(before.width * 1.25, .01));
    // A keyboard where + is a key of its own, such as a German one.
    await press(
      tester,
      LogicalKeyboardKey.add,
      physical: PhysicalKeyboardKey.bracketRight,
    );
    await press(tester, LogicalKeyboardKey.numpadAdd);
    expect(size(c), 175);
    await press(tester, LogicalKeyboardKey.minus);
    await press(tester, LogicalKeyboardKey.numpadSubtract);
    expect(size(c), 125);
    await press(tester, LogicalKeyboardKey.digit0);
    expect(size(c), 100);
    expect(tester.getSize(icon), before);
    // Plain keys, and other modifiers, are not the shortcut.
    await tester.sendKeyEvent(LogicalKeyboardKey.equal);
    await press(
      tester,
      LogicalKeyboardKey.equal,
      modifier: LogicalKeyboardKey.control,
    );
    expect(size(c), 100);
  }, variant: mac);

  testWidgets('Windows and Linux use Ctrl, on top of the system size', (
    tester,
  ) async {
    final c = await boot(tester, system: 1.2);
    expect(scale(tester), closeTo(12, .01));
    await press(
      tester,
      LogicalKeyboardKey.equal,
      modifier: LogicalKeyboardKey.control,
    );
    expect(size(c), 110);
    expect(scale(tester), closeTo(13.2, .01));
    await press(tester, LogicalKeyboardKey.equal);
    expect(size(c), 110);
  }, variant: others);

  testWidgets('it works while typing and keeps the text', (tester) async {
    final c = await boot(tester, size: const Size(700, 700));
    await press(tester, LogicalKeyboardKey.keyN);
    final field = find.descendant(
      of: find.byType(CaptureSheet),
      matching: find.byType(TextField),
    );
    await tester.enterText(field.first, 'Half a thought');
    await press(tester, LogicalKeyboardKey.equal);
    expect(size(c), 110);
    expect(find.text('Half a thought'), findsOneWidget);
  }, variant: mac);

  testWidgets('the View menu changes it and disables what does nothing', (
    tester,
  ) async {
    final bar = MenuBarRecorder(tester);
    final c = await boot(tester, prefs: {'text_size_percent': 175});
    await bar.select('Bigger text');
    await tester.pumpAndSettle();
    expect(size(c), 200);
    expect(bar.enabled('Bigger text'), isFalse);
    expect(bar.enabled('Smaller text'), isTrue);
    await bar.select('Default text size');
    await tester.pumpAndSettle();
    expect(size(c), 100);
    expect(bar.enabled('Default text size'), isFalse);
    expect(bar.enabled('Bigger text'), isTrue);
  }, variant: mac);

  testWidgets('the command palette finds it by "zoom", and only when asked', (
    tester,
  ) async {
    final c = await boot(tester);
    await press(tester, LogicalKeyboardKey.keyK);
    expect(find.text('Bigger text'), findsNothing);
    await tester.enterText(find.byKey(commandPaletteFieldKey), 'zoom');
    await tester.pumpAndSettle();
    expect(find.text('Smaller text'), findsOneWidget);
    expect(find.text('Default text size'), findsNothing);
    expect(find.text('⌘+'), findsOneWidget);
    await tester.tap(find.text('Bigger text'));
    await tester.pumpAndSettle();
    expect(size(c), 110);
  }, variant: mac);

  testWidgets('Settings: buttons, slider and Reset', (tester) async {
    final c = await boot(tester);
    c.read(routerProvider).go('/settings/appearance');
    await tester.pumpAndSettle();
    final group = find.byType(TextSizeSettings);
    expect(find.textContaining('press ⌘+ and ⌘−'), findsOneWidget);
    await tester.tap(find.tooltip('Bigger text'));
    await tester.pumpAndSettle();
    expect(size(c), 110);
    expect(find.text('110%'), findsOneWidget);

    // A drag shows its size, and applies it on release.
    final slider = find.descendant(of: group, matching: find.byType(Slider));
    final drag = await tester.startGesture(tester.getCenter(slider));
    await drag.moveTo(tester.getBottomRight(slider) - const Offset(2, 20));
    await tester.pump();
    expect(find.text('200%'), findsOneWidget);
    expect(size(c), 110);
    await drag.up();
    await tester.pumpAndSettle();
    expect(size(c), 200);

    await tester.tap(
      find.descendant(of: group, matching: find.text('Reset')),
    );
    await tester.pumpAndSettle();
    expect(size(c), 100);

    // The slider answers to the arrow keys as well.
    Focus.of(
      tester.element(
        find.descendant(of: slider, matching: find.byType(CompositedTransformTarget)),
      ),
    ).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(size(c), 110);
  }, variant: mac);

  testWidgets('phones follow the system alone', (tester) async {
    final c = await boot(
      tester,
      size: const Size(400, 800),
      prefs: {'text_size_percent': 200},
      system: 1.3,
    );
    expect(scale(tester), closeTo(13, .01));
    c.read(routerProvider).go('/settings/appearance');
    await tester.pumpAndSettle();
    expect(find.byType(TextSizeSettings), findsNothing);
  }, variant: TargetPlatformVariant.mobile());

  testWidgets('a wide, short window keeps its sidebar at 150%', (tester) async {
    await boot(tester, prefs: {'text_size_percent': 150});
    expect(find.byType(DesktopSidebar), findsOneWidget);
  }, variant: mac);

  for (final (window, percent, locale, theme) in [
    (const Size(1200, 766), 150, 'en', 'light'),
    (const Size(1700, 520), 200, 'en', 'light'),
    (const Size(1700, 1000), 200, 'de', 'dark'),
    (const Size(800, 600), 200, 'ru', 'light'),
    (const Size(480, 430), 200, 'de', 'dark'),
    (const Size(1120, 720), 80, 'en', 'light'),
  ]) {
    testWidgets('every page fits at $percent% in $window, $locale', (
      tester,
    ) async {
      final c = await boot(
        tester,
        size: window,
        prefs: {
          'text_size_percent': percent,
          'app_locale': locale,
          'theme_mode': theme,
        },
      );
      expect(size(c), percent);
      for (final page in [
        '/inbox',
        '/do?view=today',
        '/do?view=next',
        '/calendar',
        '/waiting',
        '/projects',
        '/project/site',
        '/review',
        '/someday',
        '/reference',
        '/settings',
        '/settings/appearance',
        '/settings/backup',
        '/search',
        '/review/weekly',
        '/item/a?workspace=do',
      ]) {
        c.read(routerProvider).go(page);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: page);
      }
      c.read(routerProvider).go('/inbox');
      await tester.pumpAndSettle();
      await openCommandPaletteFromMenu(tester);
      expect(tester.takeException(), isNull, reason: 'palette');
      await tester.enterText(find.byKey(commandPaletteFieldKey), 'zoom');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'palette search');
      // The app remembers an open palette; leave none to the next test.
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(commandPaletteFieldKey), findsNothing);
    }, variant: mac);
  }
}
