import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Scrolls the form (a lazily built list) until [target] is built and in
/// view, clear of the pinned bottom bar.
Future<void> reveal(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(
    target,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}

/// Picks [label] from the editor's one-row Status field.
Future<void> chooseStatus(WidgetTester tester, String label) async {
  final field = find.byKey(const Key('status-field'));
  await reveal(tester, field);
  await tester.tap(field);
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(ListTile, label).last);
  await tester.pumpAndSettle();
}

/// Opens "More details", where unset optional fields are folded.
Future<void> openMoreDetails(WidgetTester tester) async {
  final toggle = find.byKey(const Key('more-details-toggle'));
  await reveal(tester, toggle);
  await tester.tap(toggle);
  await tester.pumpAndSettle();
}

/// Opens the editor's folded Repeat row.
Future<void> openRepeat(WidgetTester tester) async {
  final row = find.byKey(const Key('repeat-field'));
  await reveal(tester, row);
  await tester.tap(row);
  await tester.pumpAndSettle();
}
