import 'package:cleartray/application/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/project_next_step.dart';
import 'package:cleartray/features/projects/project_table_controller.dart';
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

  Future<void> project(
    String id, {
    bool sequential = false,
    ProjectStatus status = ProjectStatus.active,
  }) => c
      .read(projectRepositoryProvider)
      .upsert(
        Project(
          id: id,
          title: id,
          status: status,
          sequential: sequential,
          createdAt: env.clock.now(),
          updatedAt: env.clock.now(),
        ),
      );

  var minute = 0;
  Future<void> step(
    String id, {
    String projectId = 'p',
    String? sectionId,
    ItemStatus status = ItemStatus.nextAction,
    DateTime? deferUntil,
    String? waitingOn,
    int order = 0,
  }) => c
      .read(itemRepositoryProvider)
      .upsert(
        anItem(
          id: id,
          title: id,
          status: status,
          projectId: projectId,
          deferUntil: deferUntil,
          waitingOn: waitingOn,
          createdAt: env.clock.now().add(Duration(minutes: minute++)),
        ).copyWith(sectionId: sectionId, projectSortOrder: order),
      );

  Future<Map<String, ProjectNextSummary>> summaries() async {
    final sub = c.listen(projectNextSummariesProvider, (_, _) {});
    addTearDown(sub.close);
    await pumpEventQueue();
    return c.read(projectNextSummariesProvider).requireValue;
  }

  test('the named action carries its context; scheduled work is counted', () async {
    await project('p');
    await c
        .read(itemRepositoryProvider)
        .upsert(
          anItem(
            id: 'ctx',
            title: 'ctx',
            status: ItemStatus.nextAction,
            projectId: 'p',
            contextId: 'phone',
          ),
        );
    await project('q');
    await step('cal', projectId: 'q', status: ItemStatus.calendar);
    final all = await summaries();
    expect(all['p']!.contextId, 'phone');
    expect(all['q']!.state, ProjectNextState.awaiting);
    expect(all['q']!.scheduledCount, 1);
    expect(all['q']!.waitingCount, 0);
  });

  test('a sequential project names its first open step', () async {
    await project('p', sequential: true);
    await step('first', order: 0);
    await step('second', order: 1);
    await step('third', order: 2);

    final s = (await summaries())['p']!;
    expect(s.state, ProjectNextState.action);
    expect(s.actionTitle, 'first');
    expect(s.moreSteps, 2);
  });

  test('a parallel project names the action Do lists first', () async {
    await project('p');
    // Do orders by the Item's own sortOrder, not the project order.
    await c
        .read(itemRepositoryProvider)
        .upsert(
          anItem(
            id: 'later',
            title: 'later',
            status: ItemStatus.nextAction,
            projectId: 'p',
          ).copyWith(sortOrder: 5, projectSortOrder: 0),
        );
    await c
        .read(itemRepositoryProvider)
        .upsert(
          anItem(
            id: 'sooner',
            title: 'sooner',
            status: ItemStatus.nextAction,
            projectId: 'p',
          ).copyWith(sortOrder: 1, projectSortOrder: 9),
        );

    final doFirst = await () async {
      final sub = c.listen(nextActionsProvider, (_, _) {});
      addTearDown(sub.close);
      await pumpEventQueue();
      return c.read(nextActionsProvider).requireValue.first.title;
    }();
    final s = (await summaries())['p']!;
    expect(s.actionTitle, doFirst);
    expect(s.actionTitle, 'sooner');
    expect(s.moreSteps, 1);
  });

  test('per-section sequencing names only an available step', () async {
    await project('p', sequential: true);
    await c.read(projectSectionRepositoryProvider).create('p', 'a', id: 'a');
    await step('a1', sectionId: 'a', order: 0);
    await step('a2', sectionId: 'a', order: 1);

    final s = (await summaries())['p']!;
    expect(s.actionTitle, 'a1');
    expect(s.moreSteps, 1);
  });

  test('a waiting step blocks the sequence behind it', () async {
    await project('p', sequential: true);
    await step('ask', status: ItemStatus.waiting, waitingOn: 'Priya', order: 0);
    await step('then', order: 1);

    final s = (await summaries())['p']!;
    expect(s.state, ProjectNextState.awaiting);
    expect(s.actionTitle, isNull);
    expect(s.waitingOn, ['Priya']);
  });

  test('waiting work beside a next action is listed under it', () async {
    await project('p');
    await step('call');
    await step('draft');
    await step('reply', status: ItemStatus.waiting, waitingOn: 'Priya');
    await step('quote', status: ItemStatus.waiting, waitingOn: 'Priya');

    final s = (await summaries())['p']!;
    expect(s.state, ProjectNextState.action);
    expect(s.moreSteps, 1);
    expect(s.waitingOn, ['Priya']);
    expect(s.waitingCount, 2);
  });

  test('only waiting or scheduled work is awaiting, not stalled', () async {
    await project('p');
    await step('reply', status: ItemStatus.waiting);
    await project('q');
    await step('visit', projectId: 'q', status: ItemStatus.calendar);

    final all = await summaries();
    expect(all['p']!.state, ProjectNextState.awaiting);
    expect(all['q']!.state, ProjectNextState.awaiting);
  });

  test('a project without open steps is stalled', () async {
    await project('p');
    await step('someday idea', status: ItemStatus.someday);
    await project('empty');

    final all = await summaries();
    expect(all['p']!.state, ProjectNextState.stalled);
    expect(all['empty']!.state, ProjectNextState.stalled);
  });

  test('a deferred step is not named', () async {
    await project('p');
    await step(
      'later',
      deferUntil: env.clock.now().add(const Duration(days: 3)),
    );

    final s = (await summaries())['p']!;
    expect(s.state, ProjectNextState.notStarted);
    expect(s.actionTitle, isNull);
  });

  test('a started step replaces a deferred one in the parallel list', () async {
    await project('p');
    await step(
      'later',
      deferUntil: env.clock.now().add(const Duration(days: 3)),
    );
    await step('now');

    final s = (await summaries())['p']!;
    expect(s.actionTitle, 'now');
    // The deferred action is still an open next action of the project.
    expect(s.moreSteps, 1);
  });

  test('inactive projects name no action', () async {
    await project('hold', status: ProjectStatus.onHold);
    await step('pending', projectId: 'hold');

    final s = (await summaries())['hold']!;
    expect(s.state, ProjectNextState.inactive);
    expect(s.actionTitle, isNull);
  });

  test('the state follows an item being completed', () async {
    await project('p');
    await step('only');
    final sub = c.listen(projectNextSummariesProvider, (_, _) {});
    addTearDown(sub.close);
    await pumpEventQueue();
    expect(
      c.read(projectNextSummariesProvider).requireValue['p']!.state,
      ProjectNextState.action,
    );

    final item = (await c.read(itemRepositoryProvider).getById('only'))!;
    await c
        .read(itemRepositoryProvider)
        .upsert(item.copyWith(completedAt: env.clock.now()));
    await pumpEventQueue();
    expect(
      c.read(projectNextSummariesProvider).requireValue['p']!.state,
      ProjectNextState.stalled,
    );
  });
}
