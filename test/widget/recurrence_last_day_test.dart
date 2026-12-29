import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/localized_recurrence.dart';
import 'package:cleartray/features/item_edit/item_field_edits.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  late TestEnv env;
  late Item item;
  setUp(() async => env = await TestEnv.create());
  tearDown(() => env.dispose());

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    TextScaler textScaler = TextScaler.noScaling,
  }) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(
      tester,
      Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => ListView(
            padding: const EdgeInsets.all(16),
            children: recurrenceEditorFields(
              context,
              ItemFieldEdits(
                item: item,
                update: (change) => setState(() => item = change(item)),
                commit: () async {},
              ),
            ),
          ),
        ),
      ),
      env: env,
      locale: locale,
      textScaler: textScaler,
    );
    await tester.pumpAndSettle();
  }

  bool selected(WidgetTester tester, String label) => tester
      .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label))
      .selected;

  Future<void> choose(WidgetTester tester, String label) async {
    final chip = find.widgetWithText(ChoiceChip, label);
    await tester.ensureVisible(chip);
    await tester.tap(chip);
    await tester.pumpAndSettle();
  }

  testWidgets('Last day moves a mid-month date and shows where it lands', (
    tester,
  ) async {
    item = anItem(
      recurrence: Recurrence.monthly,
      dueAt: DateTime(2027, 2, 10, 9, 30),
    );
    await pump(tester);
    expect(selected(tester, 'On day 10'), isTrue);
    expect(find.text('Dates: Feb 10, Mar 10, Apr 10'), findsOneWidget);

    await choose(tester, 'Last day');
    expect(item.dueAt, DateTime(2027, 2, 28, 9, 30));
    expect(selected(tester, 'Last day'), isTrue);
    expect(selected(tester, 'On day 28'), isFalse);
    expect(find.text('Dates: Feb 28, Mar 31, Apr 30'), findsOneWidget);
    final l = AppLocalizations.of(tester.element(find.byType(ListView)));
    expect(item.localizedRecurrenceSummary(l), 'Every month on the last day');

    await choose(tester, 'On day 28');
    expect(selected(tester, 'Last day'), isFalse);
    expect(find.text('Dates: Feb 28, Mar 28, Apr 28'), findsOneWidget);
  });

  testWidgets('Last day replaces a weekday pattern', (tester) async {
    item = anItem(
      recurrence: Recurrence.monthly,
      deferUntil: DateTime(2027, 4, 5),
    ).copyWith(recurrenceMonthlyWeek: 1, recurrenceMonthlyWeekday: 1);
    await pump(tester);
    await choose(tester, 'Last day');
    expect(item.recurrenceMonthlyWeek, isNull);
    expect(item.dueAt, isNull);
    expect(item.deferUntil, DateTime(2027, 4, 30));
  });

  testWidgets('the 31st is the last day, not a chip of its own', (
    tester,
  ) async {
    item = anItem(recurrence: Recurrence.monthly, dueAt: DateTime(2027, 1, 31));
    await pump(tester);
    expect(find.text('On day 31'), findsNothing);
    expect(selected(tester, 'Last day'), isTrue);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('$locale fits a compact phone at 3x', (tester) async {
      item = anItem(
        recurrence: Recurrence.monthly,
        dueAt: DateTime(2027, 1, 28),
      );
      await pump(
        tester,
        locale: locale,
        textScaler: const TextScaler.linear(3),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
