import 'package:cleartray/features/common/adaptive_sheet.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Material's drag handle widget is private; match it by type name.
  final dragHandle = find.byWidgetPredicate(
    (w) => w.runtimeType.toString() == '_DragHandle',
  );
  String? result;

  Future<void> open(WidgetTester tester) async {
    result = 'unset';
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  result = await showAdaptiveSheet<String>(
                    context: context,
                    isScrollControlled: true,
                    showDragHandle: true,
                    builder: (sheet) => ListView(
                      shrinkWrap: true,
                      children: [
                        ListTile(
                          title: const Text('Pick me'),
                          onTap: () => Navigator.pop(sheet, 'picked'),
                        ),
                      ],
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'desktop shows a bounded dialog without a drag handle',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await open(tester);

      expect(find.byType(Dialog), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      expect(dragHandle, findsNothing);
      final size = tester.getSize(
        find
            .descendant(
              of: find.byType(Dialog),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(size.width, lessThanOrEqualTo(adaptiveSheetDialogMaxWidth));

      await tester.tap(find.text('Pick me'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(result, 'picked');
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'desktop dialog closes on Esc with a null result',
    (tester) async {
      await open(tester);
      expect(find.byType(Dialog), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(result, isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'phones and tablets keep the bottom sheet at every window size',
    (tester) async {
      for (final size in const [Size(390, 844), Size(1366, 1024)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await open(tester);

        expect(find.byType(BottomSheet), findsOneWidget);
        expect(find.byType(Dialog), findsNothing);
        expect(dragHandle, findsOneWidget);

        await tester.tap(find.text('Pick me'));
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsNothing);
        expect(result, 'picked');
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  test('platform default is restored', () {
    expect(debugDefaultTargetPlatformOverride, isNull);
  });
}
