import 'dart:io';

import 'package:cleartray/features/common/desktop_menu.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Desktop menus and settings tiles are compact; phones keep Material sizes.
void main() {
  const mac = TargetPlatformVariant({TargetPlatform.macOS});
  const phone = TargetPlatformVariant({TargetPlatform.iOS});

  /// Opens a menu with a checked and an unchecked entry and returns the
  /// height of each.
  Future<List<double>> checkedItemHeights(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: PopupMenuButton<int>(
              itemBuilder: (_) => [
                appCheckedMenuItem(value: 1, checked: true, child: const Text('One')),
                appCheckedMenuItem(
                  value: 2,
                  checked: false,
                  child: const Text('Two'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(PopupMenuButton<int>));
    await tester.pumpAndSettle();
    return [
      for (final label in ['One', 'Two'])
        tester
            .getSize(
              find.ancestor(
                of: find.text(label),
                matching: find.byWidgetPredicate(
                  (w) => w is PopupMenuItem || w is CheckedPopupMenuItem,
                ),
              ),
            )
            .height,
    ];
  }

  testWidgets('a checked menu item is compact on desktop', (tester) async {
    final heights = await checkedItemHeights(tester);
    expect(heights, everyElement(lessThanOrEqualTo(desktopMenuItemHeight)));
    // The check is drawn beside the label, and only on the current choice.
    expect(find.byIcon(Icons.check), findsOneWidget);
  }, variant: mac);

  testWidgets('a checked menu item keeps its Material size on a phone', (
    tester,
  ) async {
    final heights = await checkedItemHeights(tester);
    expect(heights, everyElement(greaterThanOrEqualTo(48)));
    expect(find.byType(CheckedPopupMenuItem<int>), findsNWidgets(2));
  }, variant: phone);

  test('no popup menu in the app is built from the 48px Material items', () {
    final offenders = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      if (file.path.endsWith('common/desktop_menu.dart')) continue;
      final source = file.readAsStringSync();
      for (final match in RegExp(
        r'(?<![\w.])(PopupMenuItem|CheckedPopupMenuItem|PopupMenuDivider)\b'
        r'(?![\w])\s*(<[^>(]*>)?\s*\(',
      ).allMatches(source)) {
        final line = source.substring(0, match.start).split('\n').length;
        offenders.add('${file.path}:$line ${match.group(1)}');
      }
    }
    expect(offenders, isEmpty, reason: 'Use AppMenuItem/AppMenuDivider.');
  });

  test(
    'list tiles in settings, sync and calendar pages are dense on desktop',
    () {
      final files = [
        for (final dir in ['settings', 'sync', 'calendar_sync'])
          ...Directory(
            'lib/features/$dir',
          ).listSync().whereType<File>().where((f) => f.path.endsWith('.dart')),
        File('lib/features/tags/tags_screen.dart'),
      ];
      final tile = RegExp(
        r'(?<![\w.])((?:Switch|Radio|Checkbox)ListTile(?:<\w+>|\.adaptive)?|'
        r'ListTile)\(',
      );
      final offenders = <String>[];
      for (final file in files) {
        final source = file.readAsStringSync();
        for (final match in tile.allMatches(source)) {
          // `dense: isDesktop` is among the first arguments.
          final head = source.substring(
            match.end,
            (match.end + 300).clamp(0, source.length),
          );
          if (!head.contains('dense: isDesktop')) {
            final line = source.substring(0, match.start).split('\n').length;
            offenders.add('${file.path}:$line ${match.group(1)}');
          }
        }
      }
      expect(offenders, isEmpty, reason: 'Add dense: isDesktop.');
    },
  );
}
