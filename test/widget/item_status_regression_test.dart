import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/features/common/calendar_aware_date_picker.dart';
import 'package:cleartray/features/item_edit/sections.dart';
import 'package:flutter_test/flutter_test.dart';
import '../support/harness.dart';
import '../support/item_edit_helpers.dart';

void main() {
  testWidgets('canceling Calendar date selection preserves the original list', (
    tester,
  ) async {
    final env = await TestEnv.create();
    addTearDown(env.dispose);
    final items = ItemRepository(env.db, env.clock);
    await items.upsert(anItem(id: 'a', status: ItemStatus.nextAction));
    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
    await tester.pumpAndSettle();
    await chooseStatus(tester, 'Calendar');
    expect(find.byType(CalendarAwareDatePickerDialog), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.status, ItemStatus.nextAction);
  });

  testWidgets('a Calendar item never keeps an empty date: clearing it '
      'takes the item off the calendar (issue #18)', (tester) async {
    final env = await TestEnv.create();
    addTearDown(env.dispose);
    final items = ItemRepository(env.db, env.clock);
    await items.upsert(
      anItem(
        id: 'a',
        status: ItemStatus.calendar,
        dueAt: env.clock.now().add(const Duration(days: 2)),
      ),
    );
    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
    await tester.pumpAndSettle();
    final dueTile = find.widgetWithText(DateTile, 'Scheduled');
    await reveal(tester, dueTile);
    await tester.tap(dueTile);
    await tester.pumpAndSettle();
    expect(find.byType(CalendarAwareDatePickerDialog), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.dueAt, isNotNull);

    await tester.tap(
      find.descendant(of: dueTile, matching: find.byTooltip('Unschedule')),
    );
    await tester.pumpAndSettle();
    final item = (await items.getById('a'))!;
    expect(item.status, ItemStatus.nextAction);
    expect(item.dueAt, isNull);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('filing completed work replaces Reopen with active work', (
    tester,
  ) async {
    final env = await TestEnv.create();
    addTearDown(env.dispose);
    final items = ItemRepository(env.db, env.clock);
    await items.upsert(
      anItem(
        id: 'a',
        status: ItemStatus.done,
        completedAt: env.clock.now(),
        previousStatus: ItemStatus.waiting,
      ),
    );
    await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
    await tester.pumpAndSettle();
    await chooseStatus(tester, 'Next action');
    final stored = (await items.getById('a'))!;
    expect(stored.status, ItemStatus.nextAction);
    expect(stored.completedAt, isNull);
    expect(stored.previousStatus, isNull);
    await tester.pump(const Duration(seconds: 3));
  });
}
