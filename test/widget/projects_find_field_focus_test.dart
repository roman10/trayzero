import 'package:cleartray/features/projects/projects_find_field.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<FocusNode> pumpField(WidgetTester tester) async {
    final focus = FocusNode();
    final controller = TextEditingController();
    addTearDown(focus.dispose);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ProjectsFindField(controller: controller, focusNode: focus),
        ),
      ),
    );
    return focus;
  }

  testWidgets(
    'on a phone, hiding the keyboard lets go of the field, so a closing '
    'menu does not raise the keyboard again',
    (tester) async {
      addTearDown(tester.view.resetViewInsets);
      final focus = await pumpField(tester);

      await tester.tap(find.byType(TextField));
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pump();
      expect(focus.hasFocus, isTrue);

      // Back on Android: the keyboard goes, the field keeps focus.
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pump();
      expect(focus.hasFocus, isFalse);
    },
  );

  testWidgets('the field keeps focus while the keyboard stays up', (
    tester,
  ) async {
    addTearDown(tester.view.resetViewInsets);
    final focus = await pumpField(tester);

    await tester.tap(find.byType(TextField));
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pump();
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.pump();
    expect(focus.hasFocus, isTrue);
  });

  testWidgets(
    'on desktop the field keeps focus with no on-screen keyboard',
    (tester) async {
      final focus = await pumpField(tester);
      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(focus.hasFocus, isTrue);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
}
