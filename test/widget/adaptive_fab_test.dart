import 'package:cleartray/features/common/adaptive_fab.dart';
import 'package:cleartray/features/projects/projects_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  late TestEnv env;
  setUp(() async => env = await TestEnv.create(now: DateTime(2026, 5, 14, 9)));
  tearDown(() => env.dispose());

  void expectOnScreen(WidgetTester tester, Size size, double scale) {
    final rect = tester.getRect(find.byType(FloatingActionButton));
    expect(rect.left, greaterThanOrEqualTo(0));
    expect(rect.right, lessThanOrEqualTo(size.width));
    expect(rect.top, greaterThanOrEqualTo(0));
    expect(rect.bottom, lessThanOrEqualTo(size.height));
    expect(rect.width, lessThanOrEqualTo(size.width - 32));
    if (scale > 1.3) expect(rect.width, lessThanOrEqualTo(96));
  }

  testWidgets('keeps the extended look at default text size', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          floatingActionButton: AdaptiveExtendedFab(
            onPressed: () {},
            icon: const Icon(Icons.add),
            label: 'New project',
          ),
        ),
      ),
    );
    expect(find.text('New project'), findsOneWidget);
    expect(tester.getSize(find.byType(FloatingActionButton)).height, 56);
  });

  for (final size in [const Size(320, 568), const Size(375, 667)]) {
    for (final scale in [1.0, 2.0, 3.0]) {
      testWidgets('stays on screen with its label at ${scale}x on $size', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: Scaffold(
              floatingActionButton: AdaptiveExtendedFab(
                onPressed: () {},
                icon: const Icon(Icons.add),
                label: 'Assign',
              ),
            ),
          ),
        );
        expectOnScreen(tester, size, scale);
        expect(find.bySemanticsLabel('Assign'), findsOneWidget);
        handle.dispose();
      });

      testWidgets('Projects screen button fits at ${scale}x on $size', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final handle = tester.ensureSemantics();
        await pumpApp(
          tester,
          const ProjectsScreen(),
          env: env,
          textScaler: TextScaler.linear(scale),
        );
        await tester.pumpAndSettle();
        expectOnScreen(tester, size, scale);
        expect(find.bySemanticsLabel('New project'), findsWidgets);
        expect(tester.takeException(), isNull);
        handle.dispose();
      });
    }
  }
}
