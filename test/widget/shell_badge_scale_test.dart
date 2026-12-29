import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/features/shell/app_shell.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  late TestEnv env;
  late ItemRepository items;
  setUp(() async {
    env = await TestEnv.create();
    items = ItemRepository(env.db, env.clock);
  });
  tearDown(() => env.dispose());

  for (final scale in [1.0, 2.0, 3.0, 3.5]) {
    testWidgets('inbox badge stays anchored to its icon at ${scale}x text', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(375, 667));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      for (var i = 0; i < 12; i++) {
        await items.upsert(anItem(id: 'i$i'));
      }
      await pumpApp(
        tester,
        const AppShell(location: '/inbox', child: SizedBox()),
        env: env,
        textScaler: TextScaler.linear(scale),
      );
      await tester.pumpAndSettle();
      final icon = tester.getRect(
        find.descendant(of: find.byType(Badge), matching: find.byType(Icon)),
      );
      final label = tester.getRect(
        find.descendant(of: find.byType(Badge), matching: find.text('12')),
      );
      // Anchored on the icon's top-right corner, and never taller than the
      // icon: it must not grow over the glyph with the text scale.
      expect(label.height, lessThanOrEqualTo(icon.height));
      expect(label.top, lessThanOrEqualTo(icon.top + 1));
      expect(label.center.dx, greaterThanOrEqualTo(icon.right - 4));
      expect(label.center.dy, lessThanOrEqualTo(icon.top + 4));
    });
  }
}
