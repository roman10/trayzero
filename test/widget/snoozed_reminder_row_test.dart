import 'package:cleartray/core/notification_intent.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/features/item_edit/snoozed_reminder_row.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  late TestEnv env;
  final id = notificationIdFor('call', 1);

  setUp(() async {
    env = await TestEnv.create(now: DateTime(2027, 1, 4, 15, 2));
    await ItemRepository(env.db, env.clock).upsert(
      anItem(
        id: 'call',
        title: 'Call the clinic',
        status: ItemStatus.nextAction,
        dueAt: DateTime(2027, 1, 4, 15),
      ),
    );
  });
  tearDown(() => env.dispose());

  void snooze() => env.scheduler.pending[id] = NotificationPayload(
    kind: NotificationKind.due,
    itemId: 'call',
    title: 'Due: Call the clinic',
    body: '',
    snoozedUntil: DateTime(2027, 1, 4, 15, 12),
  ).encode();

  Future<void> pump(WidgetTester tester) async {
    await pumpApp(tester, const ItemEditScreen(itemId: 'call'), env: env);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byIcon(Icons.event),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  final row = find.byKey(const Key('snoozed-reminder'));

  testWidgets('shows when the reminder returns and can cancel it', (
    tester,
  ) async {
    snooze();
    await pump(tester);
    await tester.scrollUntilVisible(
      row,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.descendant(of: row, matching: find.textContaining('3:12')),
      findsOneWidget,
    );
    await tester.ensureVisible(find.tooltip('Cancel snooze'));
    await tester.pumpAndSettle();
    await tester.tap(find.tooltip('Cancel snooze'));
    await tester.pumpAndSettle();
    expect(env.scheduler.cancelled, [id]);
    expect(row, findsNothing);
  });

  testWidgets('the inspector offers the cancel without a pointer', (
    tester,
  ) async {
    snooze();
    final item = (await ItemRepository(env.db, env.clock).getById('call'))!;
    await pumpApp(
      tester,
      Scaffold(body: SnoozedReminderRow(item: item, inspector: true)),
      env: env,
    );
    await tester.pumpAndSettle();
    // hitTestable: a button kept invisible for hover would not be found.
    await tester.tap(find.tooltip('Cancel snooze').hitTestable());
    await tester.pumpAndSettle();
    expect(env.scheduler.cancelled, [id]);
    expect(find.byKey(const Key('inspector-row-snoozed')), findsNothing);
  });

  testWidgets('a Snooze made over the open app appears on return', (
    tester,
  ) async {
    await pump(tester);
    expect(row, findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    // The background isolate finishes just after the app is back.
    snooze();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(
      find.byKey(const Key('snoozed-reminder'), skipOffstage: false),
      findsOneWidget,
    );
  });
}
