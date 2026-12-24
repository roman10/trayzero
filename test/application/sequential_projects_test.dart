import 'package:cleartray/application/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/project_sequence.dart';
import 'package:cleartray/features/engage/engage_controller.dart';
import 'package:cleartray/features/settings/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  late TestEnv env;
  late ProviderContainer c;
  setUp(() async {
    env = await TestEnv.create();
    c = env.container();
  });
  tearDown(() async {
    c.dispose();
    await env.dispose();
  });

  Future<void> project(String id, {bool sequential = true}) => c
      .read(projectRepositoryProvider)
      .upsert(
        Project(
          id: id,
          title: id,
          status: ProjectStatus.active,
          sequential: sequential,
          createdAt: env.clock.now(),
          updatedAt: env.clock.now(),
        ),
      );

  var minute = 0;
  Future<void> step(
    String id, {
    String? projectId = 'p',
    String? sectionId,
    ItemStatus status = ItemStatus.nextAction,
    DateTime? deferUntil,
  }) => c
      .read(itemRepositoryProvider)
      .upsert(
        anItem(
          id: id,
          title: id,
          status: status,
          projectId: projectId,
          deferUntil: deferUntil,
          createdAt: env.clock.now().add(Duration(minutes: minute++)),
        ).copyWith(sectionId: sectionId),
      );

  Future<List<String>> available() async {
    final sub = c.listen(nextActionsProvider, (_, _) {});
    addTearDown(sub.close);
    await pumpEventQueue();
    return [for (final i in c.read(nextActionsProvider).requireValue) i.id];
  }

  test(
    'phases advance together, then singly, then together, with live edits',
    () async {
      await project('p');
      final sections = c.read(projectSectionRepositoryProvider);
      final projects = c.read(projectRepositoryProvider);
      for (final id in ['a', 'empty', 'b', 'c']) {
        await sections.create('p', id, id: id);
        if (id == 'empty') continue;
        for (var i = 1; i <= 3; i++) {
          await step('$id$i', sectionId: id);
        }
      }
      await step('loose');
      await sections.setOneAtATime('b', true);
      await projects.setMode('p', ProjectMode.phases, env.clock.now());
      expect(await available(), unorderedEquals(['loose', 'a1', 'a2', 'a3']));
      Future<void> finish(String id) async {
        final repo = c.read(itemRepositoryProvider);
        final item = (await repo.getById(id))!;
        await repo.upsert(
          item.copyWith(status: ItemStatus.done, completedAt: env.clock.now()),
        );
      }

      await finish('a2');
      await finish('a1');
      expect(await available(), unorderedEquals(['loose', 'a3']));
      await finish('a3');
      for (var i = 1; i <= 3; i++) {
        expect(await available(), unorderedEquals(['loose', 'b$i']));
        await finish('b$i');
      }
      expect(await available(), unorderedEquals(['loose', 'c1', 'c2', 'c3']));
      await sections.setOneAtATime('c', true);
      expect(await available(), unorderedEquals(['loose', 'c1']));
      await step('new', sectionId: 'a');
      expect(await available(), unorderedEquals(['loose', 'new']));
      await sections.reorder(['c', 'a', 'b', 'empty']);
      expect(await available(), unorderedEquals(['loose', 'c1']));
      await projects.setSequential('p', true, env.clock.now());
      expect(await available(), unorderedEquals(['loose', 'new', 'c1']));
    },
  );

  group('nextActionsProvider', () {
    test('offers only the current step of a sequential project', () async {
      await project('p');
      await step('first');
      await step('second');
      await step('third');
      await step('loose', projectId: null);

      expect(await available(), unorderedEquals(['first', 'loose']));
      expect(c.read(hiddenQueuedStepCountProvider), 2);
    });

    test('hint counts only queued steps matching the Do filters', () async {
      final repo = c.read(itemRepositoryProvider);
      for (final id in ['a', 'b']) {
        await c
            .read(contextRepositoryProvider)
            .upsert(GtdContext(id: id, name: id, icon: 'home', color: 0));
      }
      await project('p');
      await step('first');
      await step('second');
      await step('third');
      for (final (id, ctx) in [('second', 'a'), ('third', 'b')]) {
        await repo.upsert((await repo.getById(id))!.copyWith(contextId: ctx));
      }
      expect(await available(), ['first']);
      expect(c.read(hiddenQueuedStepCountProvider), 2);

      c.read(engageFilterProvider.notifier).setContext('b');
      await pumpEventQueue();
      expect(c.read(hiddenQueuedStepCountProvider), 1);

      c.read(engageFilterProvider.notifier).setContext(null);
      expect(c.read(hiddenQueuedStepCountProvider), 2);
    });

    test('parallel projects offer every next action', () async {
      await project('p', sequential: false);
      await step('first');
      await step('second');

      expect(await available(), unorderedEquals(['first', 'second']));
      expect(c.read(hiddenQueuedStepCountProvider), 0);
    });

    test('switching modes takes effect without touching statuses', () async {
      await project('p', sequential: false);
      await step('first');
      await step('second');
      expect(await available(), hasLength(2));

      await c
          .read(projectRepositoryProvider)
          .setSequential('p', true, env.clock.now());
      expect(await available(), ['first']);
      final second = await c.read(itemRepositoryProvider).getById('second');
      expect(second!.status, ItemStatus.nextAction);
    });

    test('a waiting or deferred first step keeps later steps queued', () async {
      await project('p');
      await step('waiting', status: ItemStatus.waiting);
      await step('blocked');
      await project('q');
      await step(
        'deferred',
        projectId: 'q',
        deferUntil: env.clock.now().add(const Duration(days: 2)),
      );
      await step('behind', projectId: 'q');

      expect(await available(), isEmpty);
      expect(c.read(hiddenQueuedStepCountProvider), 2);
    });

    test(
      'a deferred current step is upcoming; steps behind it stay hidden',
      () async {
        await project('p');
        await step(
          'deferred',
          deferUntil: env.clock.now().add(const Duration(days: 2)),
        );
        await step('behind');
        await step(
          'behind-deferred',
          deferUntil: env.clock.now().add(const Duration(days: 1)),
        );

        final sub = c.listen(upcomingNextActionsProvider, (_, _) {});
        addTearDown(sub.close);
        expect(await available(), isEmpty);
        expect(
          [
            for (final i in c.read(upcomingNextActionsProvider).requireValue)
              i.id,
          ],
          ['deferred'],
        );
        expect(c.read(hiddenQueuedStepCountProvider), 2);
      },
    );

    test('a queued step focused for Today still shows', () async {
      await project('p');
      await step('first');
      await step('focused');
      await step('queued');
      await c.read(itemRepositoryProvider).setFocusedAt({
        'focused': env.clock.now(),
      });
      await c.read(todayEnabledProvider.notifier).set(true);

      expect(await available(), unorderedEquals(['first', 'focused']));
      expect(c.read(hiddenQueuedStepCountProvider), 1);
    });

    test(
      'a Today stamp does not surface a queued step while Today is off',
      () async {
        await project('p');
        await step('first');
        await step('focused');
        await c.read(itemRepositoryProvider).setFocusedAt({
          'focused': env.clock.now(),
        });

        expect(await available(), ['first']);
        expect(c.read(hiddenQueuedStepCountProvider), 1);
      },
    );

    test('completing the current step promotes the next one', () async {
      await project('p');
      await step('first');
      await step('second');
      expect(await available(), ['first']);

      await c.read(completeItemProvider).complete('first');
      expect(await available(), ['second']);
    });
  });

  group('FindNextProjectStep', () {
    Future<String?> completeAndFind(String id) async {
      final find = await c.read(findNextProjectStepProvider).before(id);
      await c.read(completeItemProvider).complete(id);
      return (await find())?.title;
    }

    test('names the step that becomes current', () async {
      await project('p');
      await step('first');
      await step('second');
      expect(await completeAndFind('first'), 'second');
    });

    test('is silent for a step that was not current', () async {
      await project('p');
      await step('first');
      await step('second');
      await step('third');
      expect(await completeAndFind('second'), isNull);
    });

    test('is silent for parallel projects and loose actions', () async {
      await project('p', sequential: false);
      await step('first');
      await step('second');
      await step('loose', projectId: null);
      expect(await completeAndFind('first'), isNull);
      expect(await completeAndFind('loose'), isNull);
    });

    test('is silent when a waiting step comes next', () async {
      await project('p');
      await step('first');
      await step('waiting', status: ItemStatus.waiting);
      await step('later');
      expect(await completeAndFind('first'), isNull);
    });

    test('is silent after the last step', () async {
      await project('p');
      await step('only');
      expect(await completeAndFind('only'), isNull);
    });
  });

  group('step order', () {
    Future<void> reorder(List<String> ids) =>
        c.read(reorderProjectActionsProvider).call('p', ids);

    Future<List<String>> projectOrder() async => [
      for (final i in await c.read(itemRepositoryProvider).getForProject('p'))
        i.id,
    ];

    test('reordering every open step puts a moved next action ahead of a '
        'waiting step', () async {
      await project('p');
      await step('a');
      await step('w', status: ItemStatus.waiting);
      await step('b');
      expect(await available(), ['a']);

      await reorder(['b', 'a', 'w']);
      expect(await projectOrder(), ['b', 'a', 'w']);
      expect(await available(), ['b']);
    });

    test('a step added after a reorder queues at the end', () async {
      await project('p');
      await step('a');
      await step('b');
      await step('c');
      await reorder(['c', 'a', 'b']);
      await c.read(completeItemProvider).complete('c');

      await c
          .read(saveItemProvider)
          .call(
            anItem(
              id: 'd',
              title: 'd',
              status: ItemStatus.nextAction,
              projectId: 'p',
              createdAt: env.clock.now(),
            ),
          );
      expect(await available(), ['a']);
    });

    test('a step moved in from another project queues at the end', () async {
      await project('p');
      await project('q');
      await step('a');
      await step('b');
      await step('moved', projectId: 'q');
      await reorder(['b', 'a']);

      final moved = (await c.read(itemRepositoryProvider).getById('moved'))!;
      await c.read(moveItemToProjectProvider).call(moved, 'p');
      expect(await projectOrder(), ['b', 'a', 'moved']);
      expect(await available(), ['b']);
    });

    test(
      'a capture that named its project queues at the end once clarified',
      () async {
        await project('p');
        await step('a');
        await step('b');
        await reorder(['b', 'a']);
        // Quick capture `#p` writes the Inbox Item with its project already
        // set, bypassing SaveItem, so its order is still the default 0.
        await c
            .read(itemRepositoryProvider)
            .upsert(
              anItem(
                id: 'captured',
                title: 'captured',
                status: ItemStatus.inbox,
                projectId: 'p',
                createdAt: env.clock.now(),
              ),
            );
        final captured = (await c
            .read(itemRepositoryProvider)
            .getById('captured'))!;
        await c
            .read(saveItemProvider)
            .call(captured.copyWith(status: ItemStatus.nextAction));
        expect(await projectOrder(), ['b', 'a', 'captured']);
        expect(await available(), ['b']);
      },
    );

    test('an edit that keeps the project keeps the position', () async {
      await project('p');
      await step('a');
      await step('b');
      await reorder(['b', 'a']);
      final a = (await c.read(itemRepositoryProvider).getById('a'))!;
      await c.read(saveItemProvider).call(a.copyWith(title: 'renamed'));
      expect(await projectOrder(), ['b', 'a']);
    });

    test('Items with equal order and creation time tie-break on id', () async {
      await project('p');
      final at = env.clock.now();
      for (final id in ['z', 'm', 'a']) {
        await c
            .read(itemRepositoryProvider)
            .upsert(
              anItem(
                id: id,
                title: id,
                status: ItemStatus.nextAction,
                projectId: 'p',
                createdAt: at,
              ),
            );
      }
      expect(await projectOrder(), ['a', 'm', 'z']);
      expect(await available(), ['a']);
      final steps = await c
          .read(itemRepositoryProvider)
          .watchSequentialProjectSteps()
          .first;
      expect([for (final i in steps) i.id], ['a', 'm', 'z']);
    });
  });

  group('recurring steps', () {
    test('are never current or queued and do not block the sequence', () async {
      await project('p');
      final start = env.clock.now().add(const Duration(days: 3));
      await c
          .read(itemRepositoryProvider)
          .upsert(
            anItem(
              id: 'daily',
              title: 'daily',
              status: ItemStatus.nextAction,
              projectId: 'p',
              deferUntil: start,
              recurrence: Recurrence.daily,
              createdAt: env.clock.now(),
            ),
          );
      await step('first');
      await step('second');

      final items = await c.read(itemRepositoryProvider).getForProject('p');
      expect(currentProjectStep(items)?.id, 'first');
      expect(projectStepStates(items).containsKey('daily'), isFalse);
      expect(queuedStepIds(items), {'second'});
      expect(await available(), ['first']);
    });

    test('completing one does not change which step is current', () async {
      await project('p');
      await c
          .read(itemRepositoryProvider)
          .upsert(
            anItem(
              id: 'daily',
              title: 'daily',
              status: ItemStatus.nextAction,
              projectId: 'p',
              deferUntil: env.clock.now(),
              recurrence: Recurrence.daily,
              createdAt: env.clock.now(),
            ),
          );
      await step('first');
      await step('second');
      await c.read(completeItemProvider).complete('daily');

      final items = await c.read(itemRepositoryProvider).getForProject('p');
      expect(currentProjectStep(items)?.id, 'first');
      expect(await available(), contains('first'));
      expect(await available(), isNot(contains('second')));
    });
  });

  group('sections (ADR 0015)', () {
    Future<void> section(String id, {String projectId = 'p'}) =>
        c.read(projectSectionRepositoryProvider).create(projectId, id, id: id);

    Future<String?> sectionOf(String id) async =>
        (await c.read(itemRepositoryProvider).getById(id))!.sectionId;

    test('Do offers the current step of each section', () async {
      await project('p');
      await step('loose1');
      await step('loose2');
      for (final s in ['a', 'b', 'c']) {
        await section(s);
        for (final n in [1, 2, 3]) {
          await step('$s$n', sectionId: s);
        }
      }
      expect((await available())..sort(), ['a1', 'b1', 'c1', 'loose1']);
      expect(c.read(hiddenQueuedStepCountProvider), 7);
    });

    test('in a parallel project sections only group', () async {
      await project('p', sequential: false);
      await section('a');
      await step('a1', sectionId: 'a');
      await step('a2', sectionId: 'a');
      expect((await available())..sort(), ['a1', 'a2']);
    });

    test('completion names the next step of the same section', () async {
      await project('p');
      await section('a');
      await section('b');
      await step('a1', sectionId: 'a');
      await step('b1', sectionId: 'b');
      await step('b2', sectionId: 'b');
      await step('a2', sectionId: 'a');
      final find = await c.read(findNextProjectStepProvider).before('a1');
      await c.read(completeItemProvider).complete('a1');
      expect((await find())?.id, 'a2');
    });

    test('a reorder can move a step into another section', () async {
      await project('p');
      await section('a');
      await step('a1', sectionId: 'a');
      await step('loose');
      await c
          .read(reorderProjectActionsProvider)
          .call('p', ['a1', 'loose'], sectionIds: {'loose': 'a'});
      expect(await sectionOf('loose'), 'a');
      expect(await available(), ['a1']);
    });

    test('deleting a section ungroups its Items; undo regroups them', () async {
      await project('p');
      await section('a');
      await step('first');
      await step('a1', sectionId: 'a');
      expect((await available())..sort(), ['a1', 'first']);

      final sections = c.read(projectSectionRepositoryProvider);
      final removal = (await sections.delete('a'))!;
      expect(removal.itemIds, ['a1']);
      expect(await sectionOf('a1'), isNull);
      expect(await available(), ['first']);

      await sections.restore(removal);
      expect(await sectionOf('a1'), 'a');
      expect((await available())..sort(), ['a1', 'first']);
    });

    test('moving to another project leaves the section behind', () async {
      await project('p');
      await project('q');
      await section('a');
      await step('a1', sectionId: 'a');
      final item = (await c.read(itemRepositoryProvider).getById('a1'))!;
      await c.read(moveItemToProjectProvider).call(item, 'q');
      expect(await sectionOf('a1'), isNull);
    });

    test('a save naming a section of another project drops it', () async {
      await project('p');
      await project('q');
      await section('qs', projectId: 'q');
      await step('a1');
      final item = (await c.read(itemRepositoryProvider).getById('a1'))!;
      await c.read(saveItemProvider).call(item.copyWith(sectionId: 'qs'));
      expect(await sectionOf('a1'), isNull);
      await c.read(saveItemProvider).call(item.copyWith(sectionId: 'missing'));
      expect(await sectionOf('a1'), isNull);
    });

    test(
      'a save moving a step to another section queues it last there',
      () async {
        await project('p', sequential: true);
        await section('a');
        await section('b');
        await step('a1', sectionId: 'a');
        await step('b1', sectionId: 'b');
        await step('b2', sectionId: 'b');
        final items = c.read(itemRepositoryProvider);
        await items.reorderProjectActions([
          (id: 'a1', order: 0),
          (id: 'b1', order: 1),
          (id: 'b2', order: 2),
        ], env.clock.now());
        final a1 = (await items.getById('a1'))!;

        final moved = await c
            .read(saveItemProvider)
            .call(a1.copyWith(sectionId: 'b'));
        expect(moved.sectionId, 'b');
        expect(moved.projectSortOrder, 3);
        // b1 stays the current step of section b; a is empty now.
        expect((await available())..sort(), ['b1']);
      },
    );

    test('a save naming a missing section keeps the step in place', () async {
      await project('p');
      await section('a');
      await step('a1', sectionId: 'a');
      await step('a2', sectionId: 'a');
      final items = c.read(itemRepositoryProvider);
      final a1 = (await items.getById('a1'))!;
      await c.read(projectSectionRepositoryProvider).delete('a');

      final saved = await c
          .read(saveItemProvider)
          .call(a1.copyWith(title: 'Renamed'));
      expect(saved.sectionId, isNull);
      expect(saved.projectSortOrder, a1.projectSortOrder);
    });

    test('a new action can start in a section', () async {
      await project('p');
      await section('a');
      await c
          .read(saveItemProvider)
          .call(
            anItem(
              id: 'new',
              status: ItemStatus.nextAction,
              projectId: 'p',
            ).copyWith(sectionId: 'a'),
          );
      expect(await sectionOf('new'), 'a');
    });

    test('deleting the project deletes its sections', () async {
      await project('p');
      await section('a');
      await step('a1', sectionId: 'a');
      await c.read(projectRepositoryProvider).delete('p');
      expect(await c.read(projectSectionRepositoryProvider).all(), isEmpty);
      final item = (await c.read(itemRepositoryProvider).getById('a1'))!;
      expect(item.projectId, isNull);
      expect(item.sectionId, isNull);
    });
  });
}
