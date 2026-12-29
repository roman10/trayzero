import 'dart:async';

import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/change_many_with_undo.dart';
import 'package:cleartray/features/item_edit/item_edit_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

/// A button that files [items] as Someday.
class _Host extends ConsumerWidget {
  const _Host(this.items);
  final List<Item> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: Center(
      child: ElevatedButton(
        onPressed: () => changeManyWithUndo(
          context,
          ref,
          items,
          change: (i) => i.copyWith(status: ItemStatus.someday),
          message: (count) => 'Filed $count',
        ),
        child: const Text('File'),
      ),
    ),
  );
}

void main() {
  late TestEnv env;
  late ItemRepository items;
  late List<Item> batch;

  setUp(() async {
    env = await TestEnv.create(now: DateTime(2026, 5, 14, 9));
    items = ItemRepository(env.db, env.clock);
    batch = [
      for (final id in ['a', 'b', 'c'])
        anItem(
          id: id,
          title: 'Task $id',
          status: ItemStatus.nextAction,
          dueAt: DateTime(2026, 5, 20, 9),
        ),
    ];
    for (final item in batch) {
      await items.upsert(item);
    }
  });
  tearDown(() => env.dispose());

  testWidgets('Undo wins over the draft of an item open in an editor', (
    tester,
  ) async {
    await pumpApp(tester, _Host(batch), env: env);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(_Host)),
    );
    await tester.tap(find.text('File'));
    await tester.pumpAndSettle();
    expect((await items.getById('b'))!.status, ItemStatus.someday);

    final provider = itemEditControllerProvider('b');
    final open = container.listen(provider, (_, _) {});
    addTearDown(open.close);
    await container.read(provider.future);
    final controller = container.read(provider.notifier)
      ..updateDraft((i) => i.copyWith(notes: 'typed'));

    var emissions = 0;
    final sub = items
        .watchByStatus(ItemStatus.nextAction)
        .listen((_) => emissions++);
    await tester.pumpAndSettle();
    emissions = 0;
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    unawaited(sub.cancel());
    await tester.pump();

    expect(emissions, 1, reason: 'the batch comes back in one commit');
    for (final id in ['a', 'b', 'c']) {
      expect((await items.getById(id))!.status, ItemStatus.nextAction);
    }
    expect(open.read().value!.status, ItemStatus.nextAction);
    // A later save of the editor keeps what Undo restored.
    controller.updateDraft((i) => i.copyWith(title: 'Renamed'));
    await controller.commit();
    final b = (await items.getById('b'))!;
    expect((b.title, b.status), ('Renamed', ItemStatus.nextAction));
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });

  testWidgets('the snackbar does not wait for reminders, and Undo sets them '
      'after the pending pass', (tester) async {
    for (final item in batch) {
      env.scheduler.pending[notificationIdFor(item.id, 1)] = null;
    }
    final gate = Completer<void>();
    env.scheduler.gate = gate.future;
    await pumpApp(tester, _Host(batch), env: env);

    await tester.tap(find.text('File'));
    await tester.pumpAndSettle();
    expect(find.text('Filed 3'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.status, ItemStatus.nextAction);
    expect(env.scheduler.snapshots, 1);

    env.scheduler.gate = null;
    gate.complete();
    await tester.pumpAndSettle();
    expect(env.scheduler.snapshots, 2);
    expect(
      env.scheduler.pending.keys,
      containsAll([for (final item in batch) notificationIdFor(item.id, 1)]),
    );
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });
}
