import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/item_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  late TestEnv env;

  setUp(() async {
    env = await TestEnv.create(now: DateTime(2026, 5, 14, 9));
  });
  tearDown(() => env.dispose());

  Future<void> pumpCards(WidgetTester tester, List<Item> items) => pumpApp(
    tester,
    Scaffold(
      body: ListView(
        children: [
          for (final item in items) ItemCard(item: item, onTap: () {}),
        ],
      ),
    ),
    env: env,
  );

  Finder text(String value) => find.textContaining(value, findRichText: true);

  testWidgets('a done Calendar item shows its date, never overdue', (
    tester,
  ) async {
    await pumpCards(tester, [
      anItem(
        id: 'done',
        title: 'Dentist',
        status: ItemStatus.done,
        previousStatus: ItemStatus.calendar,
        dueAt: DateTime(2026, 5, 12, 7),
        completedAt: DateTime(2026, 5, 12, 8),
      ),
    ]);

    expect(text('Tue, May 12'), findsOneWidget);
    expect(text('Overdue'), findsNothing);
    expect(find.byIcon(Icons.event_available), findsOneWidget);
    expect(find.byIcon(Icons.event_busy), findsNothing);
  });

  testWidgets('a done item from today does not read as due today', (
    tester,
  ) async {
    await pumpCards(tester, [
      anItem(
        id: 'done',
        title: 'Team offsite',
        status: ItemStatus.done,
        previousStatus: ItemStatus.calendar,
        dueAt: DateTime(2026, 5, 14, 7),
        completedAt: DateTime(2026, 5, 14, 8),
      ),
    ]);

    expect(text('Due today'), findsNothing);
    expect(text('Thu, May 14'), findsOneWidget);
  });

  testWidgets('an open Calendar item in the past still reads as overdue', (
    tester,
  ) async {
    await pumpCards(tester, [
      anItem(
        id: 'open',
        title: 'Call Bob',
        status: ItemStatus.calendar,
        dueAt: DateTime(2026, 5, 12, 7),
      ),
    ]);

    expect(text('Overdue'), findsOneWidget);
    expect(find.byIcon(Icons.event_busy), findsOneWidget);
  });
}
