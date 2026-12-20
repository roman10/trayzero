import 'package:cleartray/application/providers.dart';
import 'package:cleartray/application/process_inbox_decision.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/process/process_inbox_controller.dart';
import 'package:cleartray/features/settings/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

/// Regression: the clarify flow is per-item. Reaching the last step on one
/// item must not leak that step pointer onto the next item — the reset is
/// driven off the inbox stream, so the list and the step never disagree
/// about which item is on screen.
void main() {
  late TestEnv env;

  setUp(() async => env = await TestEnv.create());
  tearDown(() => env.dispose());

  test('next inbox item restarts at step 1, session tally preserved', () async {
    final container = env.container();
    final repo = container.read(itemRepositoryProvider);
    await repo.upsert(anItem(id: 'a', title: 'A').copyWith(sortOrder: 0));
    await repo.upsert(anItem(id: 'b', title: 'B').copyWith(sortOrder: 1));

    // Reading the notifier wires the build-time stream listener; pump so the
    // first emission binds the head item ('a') before we drive the wizard.
    final notifier = container.read(processInboxControllerProvider.notifier);
    container.listen(inboxItemsProvider, (_, _) {});
    await pumpEventQueue();

    final itemA = container.read(inboxItemsProvider).valueOrNull!.first;
    expect(itemA.id, 'a');

    // Walk 'a' to the final step (step 6 of 6).
    for (var i = 0; i < ProcessStep.values.length - 1; i++) {
      notifier.advance();
    }
    expect(
      container.read(processInboxControllerProvider).step,
      ProcessStep.detail,
    );

    await notifier.decide(itemA, const TrashDecision());
    await pumpEventQueue();

    final state = container.read(processInboxControllerProvider);
    expect(
      state.step,
      ProcessStep.actionable,
      reason: 'next item must start from step 1',
    );
    expect(state.canGoBack, isFalse);
    expect(state.trashed, 1, reason: 'session tally survives the reset');
    expect(
      container.read(inboxItemsProvider).valueOrNull!.single.id,
      'b',
      reason: 'inbox head advanced to the next item',
    );
  });

  test('skipping the only inbox item still restarts at step 1', () async {
    final container = env.container();
    final repo = container.read(itemRepositoryProvider);
    await repo.upsert(anItem(id: 'solo', title: 'Solo').copyWith(sortOrder: 0));

    final notifier = container.read(processInboxControllerProvider.notifier);
    container.listen(inboxItemsProvider, (_, _) {});
    await pumpEventQueue();

    final solo = container.read(inboxItemsProvider).valueOrNull!.single;
    notifier.advance();
    notifier.advance();
    expect(container.read(processInboxControllerProvider).step,
        ProcessStep.delegate);

    // Skip only re-queues the item — it stays the inbox head, so the stream
    // listener never fires. Skip must reset on its own or it looks dead.
    await notifier.skip(solo);
    await pumpEventQueue();

    final state = container.read(processInboxControllerProvider);
    expect(state.step, ProcessStep.actionable,
        reason: 'skip restarts the flow even when the head is unchanged');
    expect(container.read(inboxItemsProvider).valueOrNull!.single.id, 'solo',
        reason: 'the lone item is still there to clarify later');
  });

  test('enabling skip on delegation advances and survives an item restart',
      () async {
    final container = env.container();
    final repo = container.read(itemRepositoryProvider);
    await repo.upsert(anItem(id: 'solo', title: 'Solo'));
    final notifier = container.read(processInboxControllerProvider.notifier);
    await pumpEventQueue();

    notifier.advance();
    notifier.advance();
    expect(container.read(processInboxControllerProvider).step,
        ProcessStep.delegate);

    await container.read(skipDelegationProvider.notifier).set(true);
    final state = container.read(processInboxControllerProvider);
    expect(state.step, ProcessStep.singleStep);
    expect(state.stepIndex, 2);

    final solo = container.read(inboxItemsProvider).valueOrNull!.single;
    await notifier.skip(solo);
    expect(container.read(processInboxControllerProvider).step,
        ProcessStep.actionable);
    notifier.advance();
    notifier.advance();
    expect(container.read(processInboxControllerProvider).step,
        ProcessStep.singleStep);
  });

  test('captured context and project are preselected per item (ADR 0007)',
      () async {
    final container = env.container();
    final repo = container.read(itemRepositoryProvider);
    await repo.upsert(
      anItem(id: 'a', title: 'A', contextId: 'c1', projectId: 'p1')
          .copyWith(sortOrder: 0),
    );
    await repo.upsert(anItem(id: 'b', title: 'B').copyWith(sortOrder: 1));
    final notifier = container.read(processInboxControllerProvider.notifier);
    container.listen(inboxItemsProvider, (_, _) {});
    await pumpEventQueue();

    var state = container.read(processInboxControllerProvider);
    expect(state.selectedContextId, 'c1');
    expect(state.selectedProjectId, 'p1');

    final itemA = container.read(inboxItemsProvider).valueOrNull!.first;
    await notifier.decide(itemA, const TrashDecision());
    await pumpEventQueue();
    state = container.read(processInboxControllerProvider);
    expect(state.selectedContextId, isNull);
    expect(state.selectedProjectId, isNull);
  });

  group('choosing from the queue (desktop one-screen Clarify)', () {
    late ProviderContainer container;
    late ProcessInboxController notifier;

    ProcessInboxState state() => container.read(processInboxControllerProvider);
    List<Item> inbox() => container.read(inboxItemsProvider).valueOrNull!;
    Item item(String id) => inbox().singleWhere((i) => i.id == id);

    setUp(() async {
      container = env.container();
      final repo = container.read(itemRepositoryProvider);
      for (final (index, id) in ['a', 'b', 'c'].indexed) {
        await repo.upsert(anItem(id: id, title: id).copyWith(sortOrder: index));
      }
      notifier = container.read(processInboxControllerProvider.notifier);
      container.listen(inboxItemsProvider, (_, _) {});
      await pumpEventQueue();
    });

    test('follows the head until an item is chosen', () async {
      expect(state().itemId, 'a');
      notifier.choose(item('b'));
      expect(state().itemId, 'b');
      expect(state().step, ProcessStep.actionable);
    });

    test('choosing the item on screen keeps its choices', () async {
      notifier.advance();
      notifier.choose(item('a'));
      expect(state().step, ProcessStep.twoMin);
    });

    test('keeps to the chosen item while a new capture becomes the head',
        () async {
      notifier.choose(item('b'));
      notifier.advance();
      await container
          .read(itemRepositoryProvider)
          .upsert(anItem(id: 'new', title: 'new').copyWith(sortOrder: -1));
      await pumpEventQueue();
      expect(inbox().first.id, 'new');
      expect(state().itemId, 'b');
      expect(state().step, ProcessStep.twoMin);
    });

    test('filing moves to the next item in the queue, else the previous',
        () async {
      notifier.choose(item('b'));
      await notifier.decide(item('b'), const SomedayDecision());
      await pumpEventQueue();
      expect(state().itemId, 'c');
      expect(state().filed, 1);

      await notifier.decide(item('c'), const SomedayDecision());
      await pumpEventQueue();
      expect(state().itemId, 'a');
    });

    test('Undo returns to the restored item', () async {
      notifier.choose(item('b'));
      final original = item('b');
      await notifier.decide(original, const TrashDecision());
      await pumpEventQueue();
      expect(state().itemId, 'c');

      await notifier.undoDecision(original, const TrashDecision());
      await pumpEventQueue();
      expect(state().itemId, 'b');
      expect(state().trashed, 0);
    });
  });

  group('a project\'s default context', () {
    late ProviderContainer container;
    late ProcessInboxController notifier;
    final now = DateTime(2026, 5, 14);

    ProcessInboxState state() => container.read(processInboxControllerProvider);

    /// Projects `errands` and `phone` with that default, `plain` with none.
    Future<void> start(Item item) async {
      container = env.container();
      for (final id in ['errands', 'phone', 'home']) {
        await container
            .read(contextRepositoryProvider)
            .upsert(GtdContext(id: id, name: '@$id', icon: 'label', color: 1));
      }
      for (final (id, contextId) in [
        ('errands', 'errands'),
        ('phone', 'phone'),
        ('plain', null),
      ]) {
        await container
            .read(projectRepositoryProvider)
            .upsert(
              Project(
                id: id,
                title: id,
                status: ProjectStatus.active,
                defaultContextId: contextId,
                createdAt: now,
                updatedAt: now,
              ),
            );
      }
      await container.read(itemRepositoryProvider).upsert(item);
      notifier = container.read(processInboxControllerProvider.notifier);
      container.listen(inboxItemsProvider, (_, _) {});
      await pumpEventQueue();
    }

    test('is filled in on choosing a project and follows the project', () async {
      await start(anItem(id: 'a'));
      notifier.setSelectedProject('errands');
      expect(state().selectedContextId, 'errands');
      notifier.setSelectedProject('phone');
      expect(state().selectedContextId, 'phone');
      notifier.setSelectedProject('plain');
      expect(state().selectedContextId, isNull);
      notifier.setSelectedProject('errands');
      expect(state().selectedContextId, 'errands');
      notifier.setSelectedProject(null);
      expect(state().selectedContextId, isNull);
    });

    test('never replaces a context the user chose', () async {
      await start(anItem(id: 'a'));
      notifier.setSelectedContext('home');
      notifier.setSelectedProject('errands');
      expect(state().selectedContextId, 'home');
      notifier.setSelectedProject('phone');
      expect(state().selectedContextId, 'home');
    });

    test('stays cleared until another project is chosen', () async {
      await start(anItem(id: 'a'));
      notifier.setSelectedProject('errands');
      notifier.setSelectedContext(null);
      notifier.setSelectedProject('errands');
      expect(state().selectedContextId, isNull);
      notifier.setSelectedProject(null);
      notifier.setSelectedProject('errands');
      expect(state().selectedContextId, isNull);
      notifier.setSelectedProject('phone');
      expect(state().selectedContextId, 'phone');
      notifier.setSelectedProject('errands');
      expect(state().selectedContextId, 'errands');
    });

    test('is filled in for an item that arrives with a project', () async {
      await start(anItem(id: 'a', projectId: 'errands'));
      expect(state().selectedContextId, 'errands');
      final item = container.read(inboxItemsProvider).valueOrNull!.single;
      await notifier.decide(item, state().detailDecision());
      expect(
        (await container.read(itemRepositoryProvider).getById('a'))!.contextId,
        'errands',
      );
    });

    test('leaves the context an item arrives with', () async {
      await start(anItem(id: 'a', projectId: 'errands', contextId: 'home'));
      expect(state().selectedContextId, 'home');
      notifier.setSelectedProject('phone');
      expect(state().selectedContextId, 'home');
    });
  });
}
