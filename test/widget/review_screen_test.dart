import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/review/review_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  late TestEnv env;
  late ItemRepository items;

  setUp(() async {
    env = await TestEnv.create(now: DateTime(2026, 5, 14, 9));
    items = ItemRepository(env.db, env.clock);
  });
  tearDown(() => env.dispose());

  testWidgets('renders all buckets empty with the weekly-review card',
      (tester) async {
    await pumpApp(tester, const ReviewScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Weekly review'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('Waiting for'), findsOneWidget);
    expect(find.text('Someday / Maybe'), findsOneWidget);
    expect(find.text('Reference'), findsOneWidget);
    expect(find.text('Completed this week'), findsOneWidget);
    // Every bucket shows a "0 items" subtitle.
    expect(find.text('0 items'), findsNWidgets(5));
  });

  testWidgets('counts items per bucket', (tester) async {
    await items.upsert(anItem(
      id: 'w1',
      title: 'Awaiting reply',
      status: ItemStatus.waiting,
    ));
    await items.upsert(anItem(
      id: 's1',
      title: 'Learn sailing',
      status: ItemStatus.someday,
    ));
    await items.upsert(anItem(
      id: 's2',
      title: 'Visit Japan',
      status: ItemStatus.someday,
    ));

    await pumpApp(tester, const ReviewScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('1 item'), findsOneWidget); // waiting
    expect(find.text('2 items'), findsOneWidget); // someday
  });

  testWidgets('reference preview shows three rows and the full library count',
      (tester) async {
    for (var i = 0; i < 5; i++) {
      await items.upsert(anItem(
        id: 'ref$i',
        title: 'Saved reference $i',
        status: ItemStatus.reference,
      ));
    }
    await pumpApp(tester, const ReviewScreen(), env: env);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Reference'));
    await tester.tap(find.text('Reference'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Saved reference'), findsNWidgets(3));
    expect(find.text('Browse all 5 references'), findsOneWidget);
  });

  testWidgets('Review distinguishes same-title tasks within each bucket',
      (tester) async {
    final areas = AreaRepository(env.db);
    for (final area in ['Home', 'School']) {
      await areas.upsert(Area(id: area, name: area));
      await items.upsertAll([
        anItem(
          title: 'Review budget',
          status: ItemStatus.calendar,
          dueAt: DateTime(2026, 5, 13),
        ).copyWith(areaId: area),
        anItem(title: 'Confirm quote', status: ItemStatus.waiting)
            .copyWith(areaId: area),
      ]);
    }

    await pumpApp(tester, const ReviewScreen(), env: env);
    await tester.pumpAndSettle();
    for (final area in ['Home', 'School']) {
      expect(find.text(area), findsOneWidget);
      for (final action in ['Reschedule', 'Complete', 'Drop']) {
        expect(find.bySemanticsLabel('$action · Review budget · $area'),
            findsOneWidget);
      }
    }

    await tester.tap(find.text('Needs re-decision'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Waiting for'));
    await tester.tap(find.text('Waiting for'));
    await tester.pumpAndSettle();
    for (final area in ['Home', 'School']) {
      expect(find.text(area), findsOneWidget);
      expect(find.bySemanticsLabel('Mark Confirm quote · $area done'),
          findsOneWidget);
    }
  });

  testWidgets('expanding a bucket reveals its items', (tester) async {
    await items.upsert(anItem(
      id: 'w1',
      title: 'Awaiting Sara reply',
      status: ItemStatus.waiting,
    ));

    await pumpApp(tester, const ReviewScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Awaiting Sara reply'), findsNothing);

    await tester.tap(find.text('Waiting for'));
    await tester.pumpAndSettle();

    expect(find.text('Awaiting Sara reply'), findsOneWidget);
  });
}
