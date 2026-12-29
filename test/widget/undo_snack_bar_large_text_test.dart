import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/complete_circle.dart';
import 'package:cleartray/features/common/undo_snack_bar.dart';
import 'package:cleartray/features/engage/engage_screen.dart';
import 'package:cleartray/features/shell/app_shell.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

const _phone = Size(360, 640);

void main() {
  late TestEnv env;
  late ItemRepository items;
  setUp(() async {
    env = await TestEnv.create();
    items = ItemRepository(env.db, env.clock);
  });
  tearDown(() => env.dispose());

  final snackBar = find.byType(SnackBar);
  Finder inSnackBar(Finder matching) =>
      find.descendant(of: snackBar, matching: matching);

  Finder closeButton(WidgetTester tester) => find.tooltip(
    MaterialLocalizations.of(tester.element(snackBar)).closeButtonTooltip,
  );

  /// Undo and close are whole, on screen, apart, and take taps.
  void expectButtonsUsable(WidgetTester tester) {
    expect(tester.takeException(), isNull);
    final undo = inSnackBar(find.byType(SnackBarAction));
    final close = closeButton(tester);
    for (final button in [undo, close]) {
      expect(button.hitTestable(), findsOneWidget);
      final rect = tester.getRect(button);
      expect(
        (Offset.zero & _phone).expandToInclude(rect),
        Offset.zero & _phone,
      );
    }
    expect(tester.getRect(undo).overlaps(tester.getRect(close)), isFalse);
    expect(tester.getRect(snackBar).top, greaterThanOrEqualTo(0));
  }

  Future<void> pumpEngage(
    WidgetTester tester,
    Locale locale, {
    bool inShell = false,
    Size size = _phone,
  }) async {
    // The view, not setSurfaceSize: that leaves MediaQuery.size at 800x600.
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await items.upsert(anItem(id: 'a', status: ItemStatus.nextAction));
    await pumpApp(
      tester,
      inShell
          ? const AppShell(location: '/engage', child: EngageScreen())
          : const EngageScreen(),
      env: env,
      locale: locale,
      textScaler: const TextScaler.linear(3),
    );
    await tester.pumpAndSettle();
  }

  Future<void> complete(WidgetTester tester) async {
    await tester.ensureVisible(find.byType(CompleteCircle));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CompleteCircle));
    await tester.pumpAndSettle();
  }

  for (final locale in AppLocalizations.supportedLocales) {
    for (final inShell in [false, true]) {
      testWidgets('completion snackbar is usable at 3x in $locale'
          '${inShell ? ' above the navigation bar' : ''}', (tester) async {
        await pumpEngage(tester, locale, inShell: inShell);
        await complete(tester);
        expectButtonsUsable(tester);
        final l = AppLocalizations.of(tester.element(snackBar));
        final message = inSnackBar(find.text(l.completed));
        expect(message.hitTestable(), findsOneWidget);
        // Shown whole, not cut off by the scroll view around it.
        final viewport = tester.getRect(
          inSnackBar(find.byType(SingleChildScrollView)),
        );
        expect(viewport.expandToInclude(tester.getRect(message)), viewport);

        await tester.tap(inSnackBar(find.text(l.undo)));
        await tester.pumpAndSettle();
        expect(snackBar, findsNothing);
        expect((await items.getById('a'))!.status, ItemStatus.nextAction);

        await complete(tester);
        await tester.tap(closeButton(tester));
        await tester.pumpAndSettle();
        expect(snackBar, findsNothing);
        expect((await items.getById('a'))!.status, ItemStatus.done);
      });
    }
  }

  testWidgets('a long message scrolls and leaves the buttons in place', (
    tester,
  ) async {
    await pumpEngage(tester, const Locale('de'), inShell: true);
    final context = tester.element(find.byType(EngageScreen));
    final message = List.filled(30, 'Steuerunterlagen').join(' ');
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(undoSnackBar(context, message: message, onUndo: () {}));
    await tester.pumpAndSettle();
    expectButtonsUsable(tester);
    final text = inSnackBar(find.text(message));
    final before = tester.getTopLeft(text).dy;
    await tester.drag(
      inSnackBar(find.byType(SingleChildScrollView)),
      const Offset(0, -100),
    );
    await tester.pump();
    expect(tester.getTopLeft(text).dy, lessThan(before));
    expectButtonsUsable(tester);
  });

  testWidgets('a wide window keeps the buttons beside the message', (
    tester,
  ) async {
    await pumpEngage(tester, const Locale('de'), size: const Size(1200, 900));
    final context = tester.element(find.byType(EngageScreen));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(undoSnackBar(context, message: 'Erledigt', onUndo: () {}));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final message = tester.getRect(inSnackBar(find.text('Erledigt')));
    final undo = tester.getRect(inSnackBar(find.byType(SnackBarAction)));
    expect(undo.left, greaterThanOrEqualTo(message.right));
    expect(undo.center.dy, closeTo(message.center.dy, 1));
  });

  for (final scale in [1.0, 1.3]) {
    testWidgets('text at ${scale}x keeps the standard snackbar layout', (
      tester,
    ) async {
      late SnackBar bar;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: MediaQuery(
            data: MediaQueryData(
              size: _phone,
              textScaler: TextScaler.linear(scale),
            ),
            child: Builder(
              builder: (context) {
                bar = undoSnackBar(context, message: 'Done', onUndo: () {});
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      expect(bar.action?.label, 'Undo');
      expect(bar.showCloseIcon, isTrue);
      expect(bar.padding, isNull);
    });
  }
}
