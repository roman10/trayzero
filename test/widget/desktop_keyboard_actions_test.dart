import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/features/common/item_card.dart';
import 'package:cleartray/features/common/undo_snack_bar.dart';
import 'package:cleartray/features/search/search_screen.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

const _desktop = TargetPlatformVariant({
  TargetPlatform.macOS,
  TargetPlatform.windows,
  TargetPlatform.linux,
});
const _mobile = TargetPlatformVariant({
  TargetPlatform.iOS,
  TargetPlatform.android,
});

bool get _mac => defaultTargetPlatform == TargetPlatform.macOS;

LogicalKeyboardKey get _command =>
    _mac ? LogicalKeyboardKey.metaLeft : LogicalKeyboardKey.controlLeft;

Future<void> _chord(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  LogicalKeyboardKey? modifier,
}) async {
  final mod = modifier ?? _command;
  await tester.sendKeyDownEvent(mod);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(mod);
  await tester.pump();
}

void main() {
  late TestEnv env;

  setUp(() async {
    env = await TestEnv.create(now: DateTime(2026, 5, 14, 9));
  });
  tearDown(() => env.dispose());

  group('item card', () {
    late int opened;
    late int completed;
    late int deleted;
    late int selections;

    Future<void> pumpCard(WidgetTester tester) {
      opened = completed = deleted = selections = 0;
      return pumpApp(
        tester,
        Scaffold(
          body: ItemCard(
            item: anItem(id: 'i1', title: 'Pay rent'),
            onTap: () => opened++,
            onComplete: () => completed++,
            onDelete: () => deleted++,
            onStartSelection: () => selections++,
          ),
        ),
        env: env,
      );
    }

    Future<void> focusCard(WidgetTester tester) async {
      final ink = tester.widget<InkWell>(
        find
            .descendant(
              of: find.byType(ItemCard),
              matching: find.byType(InkWell),
            )
            .first,
      );
      expect(ink.focusNode, isNull);
      // Tab reaches the card's tap target first.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<ItemCard>(),
        isNotNull,
      );
    }

    testWidgets('complete and trash shortcuts run the card actions', (
      tester,
    ) async {
      await pumpCard(tester);
      await focusCard(tester);

      await _chord(tester, LogicalKeyboardKey.enter);
      expect(completed, 1);

      await _chord(
        tester,
        _mac ? LogicalKeyboardKey.backspace : LogicalKeyboardKey.delete,
      );
      expect(deleted, 1);
      if (!_mac) {
        await _chord(tester, LogicalKeyboardKey.backspace);
        expect(deleted, 2);
      }
      // The other platform's modifier does nothing.
      await _chord(
        tester,
        LogicalKeyboardKey.enter,
        modifier: _mac
            ? LogicalKeyboardKey.controlLeft
            : LogicalKeyboardKey.metaLeft,
      );
      expect(completed, 1);
      expect(opened, 0);
    }, variant: _desktop);

    testWidgets('the menu shows the shortcut hints', (tester) async {
      await pumpCard(tester);
      await tester.tap(find.byIcon(Icons.more_horiz));
      await tester.pumpAndSettle();
      // ⏎, not ↩, which macOS draws from the emoji font.
      expect(find.text(_mac ? '⌘⏎' : 'Ctrl+Enter'), findsOneWidget);
      expect(find.text(_mac ? '⌘⌫' : 'Ctrl+Del'), findsOneWidget);

      await tester.tap(find.text('Trash'));
      await tester.pumpAndSettle();
      expect(deleted, 1);
    }, variant: _desktop);

    testWidgets('command-click starts a selection instead of opening', (
      tester,
    ) async {
      await pumpCard(tester);
      await tester.sendKeyDownEvent(_command);
      await tester.tap(find.text('Pay rent'));
      await tester.sendKeyUpEvent(_command);
      await tester.pump();
      expect(selections, 1);
      expect(opened, 0);

      await tester.tap(find.text('Pay rent'));
      await tester.pump();
      expect(opened, 1);
      expect(selections, 1);
    }, variant: _desktop);

    testWidgets('phones and tablets keep their behaviour', (tester) async {
      await pumpCard(tester);
      expect(find.byIcon(Icons.more_horiz), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      for (final modifier in [
        LogicalKeyboardKey.metaLeft,
        LogicalKeyboardKey.controlLeft,
      ]) {
        await _chord(tester, LogicalKeyboardKey.enter, modifier: modifier);
        await _chord(tester, LogicalKeyboardKey.backspace, modifier: modifier);
        await tester.sendKeyDownEvent(modifier);
        await tester.tap(find.text('Pay rent'));
        await tester.sendKeyUpEvent(modifier);
        await tester.pump();
      }
      expect(completed, 0);
      expect(deleted, 0);
      expect(selections, 0);
      expect(opened, 2);
    }, variant: _mobile);
  });

  group('undo shortcut', () {
    late int undone;
    late SnackBarClosedReason? closed;

    Future<void> pumpUndo(WidgetTester tester) {
      undone = 0;
      closed = null;
      // Mounted above the Navigator, as at the app root: focus usually sits
      // on the route's scope after the acted-on row disappears.
      return tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => AppUndoShortcuts(child: child!),
          home: Scaffold(
            body: Builder(
              builder: (context) => Column(
                children: [
                  const TextField(),
                  ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(
                            undoSnackBar(
                              context,
                              message: 'Completed',
                              onUndo: () => undone++,
                            ),
                          )
                          .closed
                          .then((reason) => closed = reason);
                    },
                    child: const Text('Act'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('runs the visible Undo once and closes it as an action', (
      tester,
    ) async {
      await pumpUndo(tester);
      await tester.tap(find.text('Act'));
      await tester.pumpAndSettle();
      expect(hasVisibleUndo, isTrue);

      await _chord(tester, LogicalKeyboardKey.keyZ);
      await tester.pumpAndSettle();
      expect(undone, 1);
      expect(closed, SnackBarClosedReason.action);
      expect(find.text('Completed'), findsNothing);
      expect(hasVisibleUndo, isFalse);

      await _chord(tester, LogicalKeyboardKey.keyZ);
      expect(undone, 1);
    }, variant: _desktop);

    testWidgets('leaves text fields their own undo', (tester) async {
      await pumpUndo(tester);
      await tester.tap(find.text('Act'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextField));
      await tester.pump();

      await _chord(tester, LogicalKeyboardKey.keyZ);
      expect(undone, 0);
      expect(find.text('Completed'), findsOneWidget);
    }, variant: _desktop);

    testWidgets(
      'the snackbar button still undoes once',
      (tester) async {
        await pumpUndo(tester);
        await tester.tap(find.text('Act'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Undo'));
        await tester.pumpAndSettle();
        expect(undone, 1);
        expect(hasVisibleUndo, isFalse);
      },
      variant: TargetPlatformVariant.all(),
    );

    testWidgets('does nothing on phones and tablets', (tester) async {
      await pumpUndo(tester);
      await tester.tap(find.text('Act'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      for (final modifier in [
        LogicalKeyboardKey.metaLeft,
        LogicalKeyboardKey.controlLeft,
      ]) {
        await _chord(tester, LogicalKeyboardKey.keyZ, modifier: modifier);
      }
      expect(undone, 0);
      // Let the snackbar time out so no offer outlives the test.
      await tester.pumpAndSettle(const Duration(seconds: 6));
    }, variant: _mobile);
  });

  group('search', () {
    Future<void> seedAndType(
      WidgetTester tester, {
      ValueChanged<String>? onOpenItem,
    }) async {
      final items = ItemRepository(env.db, env.clock);
      await items.upsert(anItem(id: 'a', title: 'Alpha report'));
      await items.upsert(anItem(id: 'b', title: 'Beta report'));
      await pumpApp(tester, SearchScreen(onOpenItem: onOpenItem), env: env);
      await tester.pump(const Duration(milliseconds: 100));
      if (onOpenItem != null) {
        await tester.tap(find.byType(TextField));
        await tester.pump();
      }
      await tester.enterText(find.byType(TextField), 'report');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(find.byType(ItemCard), findsNWidgets(2));
    }

    String? focusedTitle() => FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<ItemCard>()
        ?.item
        .title;

    FocusNode fieldFocus(WidgetTester tester) =>
        tester.widget<TextField>(find.byType(TextField)).focusNode!;

    testWidgets('arrows move between the field and results', (tester) async {
      await seedAndType(tester);
      expect(fieldFocus(tester).hasFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      final first = focusedTitle();
      expect(first, isNotNull);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      final second = focusedTitle();
      expect(second, isNotNull);
      expect(second, isNot(first));

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(focusedTitle(), first);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(fieldFocus(tester).hasFocus, isTrue);

      // Enter also moves to the first result.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(focusedTitle(), first);
    }, variant: _desktop);

    testWidgets('Enter on a result opens it', (tester) async {
      final opened = <String>[];
      await seedAndType(tester, onOpenItem: opened.add);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      final title = focusedTitle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(opened, hasLength(1));
      expect(title, opened.single == 'a' ? 'Alpha report' : 'Beta report');
    }, variant: _desktop);

    testWidgets('Esc clears the query, then leaves the field alone', (
      tester,
    ) async {
      await seedAndType(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
      expect(fieldFocus(tester).hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(find.byType(SearchScreen), findsOneWidget);
    }, variant: _desktop);

    testWidgets('phones and tablets keep the field in charge', (tester) async {
      await seedAndType(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(focusedTitle(), isNull);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'report',
      );
      for (final card in tester.widgetList<ItemCard>(find.byType(ItemCard))) {
        expect(card.focusNode, isNull);
      }
    }, variant: _mobile);
  });
}
