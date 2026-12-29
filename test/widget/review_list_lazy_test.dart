import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/item_list_tile.dart';
import 'package:cleartray/features/review/review_list_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  testWidgets('a long Someday list builds only the rows in view', (
    tester,
  ) async {
    final env = await TestEnv.create(
      prefsValues: {'onboarding_complete_v1': true},
    );
    addTearDown(env.dispose);
    final items = ItemRepository(env.db, env.clock);
    for (var i = 0; i < 300; i++) {
      await items.upsert(
        anItem(
          id: 'some-$i',
          title: 'Maybe $i',
          status: ItemStatus.someday,
          createdAt: env.clock.now().subtract(Duration(minutes: i)),
        ),
      );
    }
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 800);
    addTearDown(tester.view.reset);

    await pumpApp(
      tester,
      const ReviewListScreen(list: ReviewList.someday),
      env: env,
    );
    await tester.pumpAndSettle();

    final built = find.byType(ItemListTile).evaluate().length;
    expect(built, greaterThan(0));
    expect(built, lessThan(60));

    // Scrolling far down builds other rows, still only a window of them.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -20000));
    await tester.pumpAndSettle();
    expect(find.byType(ItemListTile).evaluate().length, lessThan(60));
  });
}
