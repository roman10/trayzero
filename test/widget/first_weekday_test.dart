import 'package:cleartray/core/first_weekday.dart';
import 'package:cleartray/features/common/calendar_aware_date_picker.dart';
import 'package:cleartray/features/settings/settings_controller.dart';
import 'package:cleartray/features/settings/settings_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  late TestEnv env;

  setUp(() async => env = await TestEnv.create(now: DateTime(2027, 1, 4, 9)));
  tearDown(() => env.dispose());

  Future<void> openPicker(WidgetTester tester) async {
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showCalendarAwareDatePicker(
            context: context,
            firstDate: DateTime(2027),
            lastDate: DateTime(2028),
            initialDate: DateTime(2027, 1, 4),
          ),
          child: const Text('open'),
        ),
      ),
      env: env,
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  /// Column of 1 January 2027, a Friday, and the header's first letter.
  (int, String) layout(WidgetTester tester) {
    final grid = find.byType(GridView);
    final cells = tester
        .widgetList<Text>(
          find.descendant(of: grid, matching: find.byType(Text)),
        )
        .map((text) => text.data!)
        .toList();
    final left = tester.getTopLeft(grid).dx;
    final width = tester.getSize(grid).width / 7;
    final first = tester.getCenter(
      find.descendant(of: grid, matching: find.text('1')),
    );
    return ((first.dx - left) ~/ width, cells.first);
  }

  for (final (locale, column, header) in [
    (const Locale('en', 'GB'), 4, 'M'),
    (const Locale('en', 'US'), 5, 'S'),
    (const Locale('ar', 'EG'), 6, 'S'),
    // No region: the app language's own week.
    (const Locale('en'), 5, 'S'),
  ]) {
    testWidgets('date pickers follow the device region: $locale', (
      tester,
    ) async {
      tester.platformDispatcher.localesTestValue = [locale];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await openPicker(tester);
      expect(layout(tester), (column, header));
    });
  }

  testWidgets('the chosen day wins over the region', (tester) async {
    await env.prefs.setString('first_weekday', FirstWeekday.monday.name);
    tester.platformDispatcher.localesTestValue = [const Locale('en', 'US')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await openPicker(tester);
    expect(layout(tester), (4, 'M'));
  });

  testWidgets('Settings shows and changes the first day', (tester) async {
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = [const Locale('en', 'GB')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await pumpApp(tester, const SettingsScreen(), env: env);
    await tester.pumpAndSettle();
    expect(find.text('Monday, from your device’s region'), findsOneWidget);

    await tester.tap(find.text('First day of the week'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sunday'));
    await tester.pumpAndSettle();
    expect(find.text('Sunday'), findsOneWidget);
    expect(FirstWeekdayController(env.prefs).state, FirstWeekday.sunday);
  });
}
