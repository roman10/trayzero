import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/engage/engage_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';
import '../support/real_fonts.dart';

/// Needs real glyph widths (flutter_test's Ahem squares are wider than any
/// label cap), so it has a file, and a process, to itself.
void main() {
  var fonts = false;
  setUpAll(() async => fonts = await loadRealFonts());

  Item calendar(String title, DateTime due) => Item(
    id: title,
    title: title,
    status: ItemStatus.calendar,
    dueAt: due,
    timeEstimateMinutes: 30,
    createdAt: DateTime(2026, 5, 14, 9, 11),
    updatedAt: DateTime(2026, 5, 14, 9, 11),
  );

  testWidgets(
    'labels as wide as their text share one lane in a narrow page',
    (tester) async {
      if (!fonts) {
        markTestSkipped('The SDK fonts are not available.');
        return;
      }
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(700, 1000);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final env = await TestEnv.create(now: DateTime(2026, 5, 14, 9, 11));
      addTearDown(env.dispose);
      await ItemRepository(env.db, env.clock).upsertAll([
        calendar('Gym', DateTime(2026, 5, 14, 10)),
        calendar('Lunch', DateTime(2026, 5, 14, 13)),
        calendar('Call', DateTime(2026, 5, 14, 16)),
      ]);
      await pumpApp(tester, const EngageScreen(), env: env);
      await tester.pumpAndSettle();
      // The page beside an open inspector: the three labels fit side by
      // side, so none needs a lane above another.
      final tops = [
        for (final id in ['Gym', 'Lunch', 'Call'])
          tester.getRect(find.byKey(Key('day-line-event-$id'))).top,
      ];
      expect(tops.toSet(), hasLength(1));
      // A label is as wide as its text, not the 150px cap.
      expect(
        tester.getSize(find.byKey(const Key('day-line-event-Gym'))).width,
        lessThan(150),
      );
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({TargetPlatform.macOS}),
  );
}
