import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/item_list_keys.dart';
import 'package:cleartray/features/common/item_list_status_bar.dart';
import 'package:cleartray/features/common/item_row.dart';
import 'package:cleartray/features/engage/engage_controller.dart';
import 'package:cleartray/features/process/clarify_one_screen.dart';
import 'package:cleartray/features/search/command_palette.dart';
import 'package:cleartray/features/settings/settings_controller.dart';
import 'package:cleartray/features/shell/desktop_sidebar.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';

const _mac = TargetPlatformVariant({TargetPlatform.macOS});
const _desktop = TargetPlatformVariant({
  TargetPlatform.macOS,
  TargetPlatform.windows,
  TargetPlatform.linux,
});
final _now = DateTime(2026, 5, 14, 9);

/// The app on desktop with three next actions, an appointment later today and
/// two items to clarify.
Future<ProviderContainer> _boot(
  WidgetTester tester, {
  String start = '/do',
  Size size = const Size(1280, 800),
  double textScale = 1,
  Map<String, Object> prefs = const {},
}) async {
  ReceiveSharingIntent.setMockValues(
    initialMedia: [],
    mediaStream: const Stream.empty(),
  );
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final env = await TestEnv.create(
    now: _now,
    prefsValues: {'onboarding_complete_v1': true, ...prefs},
  );
  addTearDown(env.dispose);
  final c = env.container();
  await c
      .read(contextRepositoryProvider)
      .upsert(
        const GtdContext(
          id: 'calls',
          name: 'Calls',
          icon: 'label',
          color: 0,
          sortOrder: 0,
        ),
      );
  await c
      .read(projectRepositoryProvider)
      .upsert(
        Project(
          id: 'site',
          title: 'Launch the new community website',
          status: ProjectStatus.active,
          createdAt: _now,
          updatedAt: _now,
        ),
      );
  final items = c.read(itemRepositoryProvider);
  for (final item in [
    for (final (id, title, minutes) in [
      ('a', 'Call Sam', 10),
      ('b', 'Call the bank', 45),
      ('c', 'Call the landlord about the lease', 30),
    ])
      anItem(
        id: id,
        title: title,
        status: ItemStatus.nextAction,
        contextId: 'calls',
        projectId: 'site',
      ).copyWith(timeEstimateMinutes: minutes, energy: Energy.low),
    anItem(
      id: 'sync',
      title: 'Team sync',
      status: ItemStatus.calendar,
      dueAt: DateTime(2026, 5, 14, 11),
    ),
    anItem(id: 'i1', title: 'Birthday gift idea for Mira', createdAt: _now),
    anItem(
      id: 'i2',
      title: 'Renew passport',
      createdAt: _now.subtract(const Duration(minutes: 1)),
    ),
  ]) {
    await items.upsert(item);
  }
  await tester.pumpWidget(
    UncontrolledProviderScope(container: c, child: const TrayzeroApp()),
  );
  await tester.pumpAndSettle();
  c.read(routerProvider).go(start);
  await tester.pumpAndSettle();
  return c;
}

Finder get _bar => find.byType(ItemListStatusBar);
Finder _inBar(String text) =>
    find.descendant(of: _bar, matching: find.text(text));
Finder get _close => find.byType(HideKeyHintsButton);

Future<void> _hide(WidgetTester tester) async {
  await tester.tap(_close);
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetCommandPalette);

  testWidgets('✕ hides the hints on every list, for good', (tester) async {
    final c = await _boot(tester);
    expect(_inBar('J'), findsOneWidget);
    expect(_inBar('3 next actions'), findsNothing);
    expect(
      tester.getSemantics(_close),
      matchesSemantics(
        tooltip: 'Hide key hints',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    expect(tester.getSize(_close).shortestSide, greaterThanOrEqualTo(28));

    await _hide(tester);
    // Nothing left to say: the strip itself goes.
    expect(tester.getSize(_bar).height, 0);
    expect(_close, findsNothing);
    final prefs = c.read(sharedPreferencesProvider);
    expect(prefs.getBool('show_key_hints_v1'), isFalse);
    // The keys still work, at once.
    await tester.sendKeyEvent(LogicalKeyboardKey.keyJ);
    await tester.pumpAndSettle();
    expect(ItemListKeys.activeSelection()!.selectedId, isNotNull);

    for (final path in ['/calendar', '/waiting', '/someday', '/reference']) {
      c.read(routerProvider).go(path);
      await tester.pumpAndSettle();
      expect(tester.getSize(_bar).height, 0, reason: path);
    }
    c.read(routerProvider).go('/inbox');
    await tester.pumpAndSettle();
    expect(find.byType(ClarifyOneScreen), findsOneWidget);
    expect(_close, findsNothing);
    expect(find.text('Skip to another item'), findsNothing);
    await tester.pump(const Duration(seconds: 10));
  }, variant: _desktop);

  testWidgets('a saved choice holds on the next launch', (tester) async {
    await _boot(tester, prefs: {'show_key_hints_v1': false});
    expect(tester.getSize(_bar).height, 0);
    expect(_close, findsNothing);
  }, variant: _desktop);

  testWidgets('✕ takes the keyboard', (tester) async {
    final c = await _boot(tester);
    final button = find.descendant(of: _close, matching: find.byType(InkWell));
    for (var i = 0; i < 40; i++) {
      if (Focus.of(tester.element(find.byIcon(Icons.close_rounded))).hasFocus) {
        break;
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    }
    expect(button, findsOneWidget);
    expect(
      Focus.of(tester.element(find.byIcon(Icons.close_rounded))).hasFocus,
      isTrue,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(c.read(showKeyHintsProvider), isFalse);
    // Focus does not die with the button: the list still has its keys.
    await tester.sendKeyEvent(LogicalKeyboardKey.keyJ);
    await tester.pumpAndSettle();
    expect(ItemListKeys.activeSelection()!.selectedId, isNotNull);
    await tester.pump(const Duration(seconds: 10));
  }, variant: _mac);

  testWidgets('without hints, hidden items and Clear filters still show', (
    tester,
  ) async {
    final c = await _boot(tester, prefs: {'show_key_hints_v1': false});
    c.read(engageFilterProvider.notifier).setMaxTime(15);
    await tester.pumpAndSettle();
    expect(_inBar('2 hidden by filters'), findsOneWidget);
    expect(_inBar('J'), findsNothing);
    await tester.tap(_inBar('Clear filters'));
    await tester.pumpAndSettle();
    expect(c.read(engageFilterProvider).maxTimeMinutes, isNull);
    expect(tester.getSize(_bar).height, 0);
  }, variant: _desktop);

  testWidgets('without hints, rows selected together are still counted', (
    tester,
  ) async {
    await _boot(tester, prefs: {'show_key_hints_v1': false});
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    for (final title in ['Call Sam', 'Call the bank']) {
      await tester.tap(
        find.ancestor(of: find.text(title), matching: find.byType(ItemRow)),
      );
      await tester.pumpAndSettle();
    }
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();
    expect(_inBar('2 selected'), findsOneWidget);
    expect(_inBar('J'), findsNothing);
    await tester.pump(const Duration(seconds: 10));
  }, variant: _mac);

  testWidgets('a narrow list keeps the first hints that fit, and the ✕', (
    tester,
  ) async {
    await _boot(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyJ);
    await tester.pumpAndSettle();
    // Beside the inspector.
    expect(_inBar('J'), findsOneWidget);
    expect(_close, findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  }, variant: _mac);

  testWidgets('Clarify has one hint row; its choices keep their letters', (
    tester,
  ) async {
    final c = await _boot(tester, start: '/inbox');
    expect(_bar, findsNothing);
    expect(find.text('J'), findsOneWidget);
    expect(find.text('Skip to another item'), findsOneWidget);
    await _hide(tester);
    expect(c.read(showKeyHintsProvider), isFalse);
    expect(find.text('J'), findsNothing);
    for (final outcome in ClarifyOutcome.values) {
      expect(
        find.descendant(
          of: find.byKey(ValueKey(outcome)),
          matching: find.text(outcome.keyLabel),
        ),
        findsOneWidget,
        reason: outcome.name,
      );
    }
    // Clarify keeps the keys.
    await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
    await tester.pumpAndSettle();
    expect(
      (await c.read(itemRepositoryProvider).getById('i1'))!.status,
      isNot(ItemStatus.inbox),
    );
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  }, variant: _desktop);

  testWidgets('the command palette brings the hints back', (tester) async {
    final c = await _boot(tester, prefs: {'show_key_hints_v1': false});
    Future<void> choose(String label) async {
      final mac =
          Theme.of(tester.element(_bar)).platform == TargetPlatform.macOS;
      final modifier = mac
          ? LogicalKeyboardKey.metaLeft
          : LogicalKeyboardKey.controlLeft;
      await tester.sendKeyDownEvent(modifier);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(modifier);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(commandPaletteFieldKey), 'key hints');
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await choose('Show key hints');
    expect(c.read(showKeyHintsProvider), isTrue);
    expect(_inBar('J'), findsOneWidget);
    await choose('Hide key hints');
    expect(c.read(showKeyHintsProvider), isFalse);
    expect(tester.getSize(_bar).height, 0);
  }, variant: _desktop);

  // The released languages with long words, at the system's large text sizes: an
  // overflow fails the test. The sidebar and Clarify's one screen need a
  // wider window as text grows, so each size is tried with room and without.
  for (final locale in ['de', 'ru', 'fr', 'es', 'pt']) {
    for (final (scale, size) in [
      (1.0, const Size(1000, 640)),
      (1.5, const Size(1280, 800)),
      (2.0, const Size(1280, 800)),
      (2.0, const Size(2600, 1700)),
    ]) {
      testWidgets('$locale at ${scale}x in ${size.width.toInt()} px: Next '
          'actions and Clarify fit', (tester) async {
        final l = lookupAppLocalizations(Locale(locale));
        final c = await _boot(
          tester,
          size: size,
          textScale: scale,
          prefs: {'app_locale': locale},
        );
        c.read(engageFilterProvider.notifier).setMaxTime(15);
        await tester.pumpAndSettle();
        expect(find.text('Call Sam'), findsOneWidget);
        c.read(routerProvider).go('/inbox');
        await tester.pumpAndSettle();
        if (size.width > 2000) {
          expect(find.byType(DesktopSidebar).hitTestable(), findsOneWidget);
          expect(find.byType(ClarifyOneScreen), findsOneWidget);
          expect(find.text(l.clarifyMoveHint), findsOneWidget);
        }
        await tester.pump(const Duration(seconds: 10));
      }, variant: _mac);
    }
  }

  test('the free-time line says its action last in every language', () {
    // The line draws its action, the text after the free time, as a link.
    for (final locale in AppLocalizations.supportedLocales) {
      final l = lookupAppLocalizations(locale);
      const title = 'Dr. Lee. Room 2';
      final free = l.dayLineFreeUntil('45', title);
      final line = l.dayLineFitButton('45', title);
      expect(line, startsWith(free), reason: '$locale');
      expect(
        line.substring(free.length),
        matches(RegExp(r'^[.。]\s*\S+')),
        reason: '$locale',
      );
    }
  });
}
