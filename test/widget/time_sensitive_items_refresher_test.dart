import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/time_sensitive_items_refresher.dart';
import 'package:material_ui/material_ui.dart';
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

  Item appointment(String id, DateTime due) => anItem(
    id: id,
    title: 'Appointment $id',
    status: ItemStatus.calendar,
    dueAt: due,
  ).copyWith(isAppointment: true);

  Future<void> settle(WidgetTester tester) => tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );

  testWidgets(
    'completes ended appointments on launch and on resume (ADR 0016)',
    (tester) async {
      await items.upsert(appointment('past', DateTime(2026, 5, 13, 10)));
      await items.upsert(appointment('soon', DateTime(2026, 5, 14, 10)));
      await items.upsert(
        anItem(
          id: 'call',
          title: 'Call Bob',
          status: ItemStatus.calendar,
          dueAt: DateTime(2026, 5, 13, 9),
        ),
      );

      await pumpApp(
        tester,
        const TimeSensitiveItemsRefresher(child: SizedBox.shrink()),
        env: env,
      );
      await settle(tester);
      await tester.pump();

      expect((await items.getById('past'))!.status, ItemStatus.done);
      expect((await items.getById('soon'))!.status, ItemStatus.calendar);
      // A day-specific action still waits to be checked off.
      expect((await items.getById('call'))!.status, ItemStatus.calendar);

      env.clock.setTo(DateTime(2026, 5, 14, 12));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await settle(tester);
      await tester.pump();

      expect((await items.getById('soon'))!.status, ItemStatus.done);
      expect((await items.getById('call'))!.status, ItemStatus.calendar);
    },
  );
}
