import 'package:cleartray/application/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/project_availability.dart';
import 'package:cleartray/features/engage/engage_controller.dart';
import 'package:cleartray/features/engage/today_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  late TestEnv env;
  late ProviderContainer c;
  setUp(() async {
    env = await TestEnv.create(prefsValues: {'today_enabled': true});
    c = env.container();
  });
  tearDown(() async {
    c.dispose();
    await env.dispose();
  });

  Future<void> project(String id, {bool sequential = false}) => c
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

  Future<void> setStatus(String id, ProjectStatus s) =>
      c.read(projectRepositoryProvider).changeStatus(id, s, env.clock.now());

  Future<void> action(
    String id, {
    String? projectId = 'p',
    DateTime? deferUntil,
    bool focused = false,
  }) => c
      .read(itemRepositoryProvider)
      .upsert(
        anItem(
          id: id,
          title: id,
          status: ItemStatus.nextAction,
          projectId: projectId,
          deferUntil: deferUntil,
          createdAt: env.clock.now(),
        ).copyWith(focusedAt: focused ? env.clock.now() : null),
      );

  Future<T> settled<T>(ProviderListenable<T> p) async {
    final sub = c.listen(p, (_, _) {});
    addTearDown(sub.close);
    await pumpEventQueue();
    return c.read(p);
  }

  Future<List<String>> available() async => [
    for (final i in (await settled(nextActionsProvider)).requireValue) i.id,
  ];

  final inactive = [
    ProjectStatus.onHold,
    ProjectStatus.someday,
    ProjectStatus.done,
    ProjectStatus.dropped,
  ];

  for (final status in inactive) {
    test(
      '${status.name} project actions are not available, then return',
      () async {
        await project('p');
        await action('mine');
        await action('loose', projectId: null);
        expect(await available(), unorderedEquals(['mine', 'loose']));

        await setStatus('p', status);
        expect(await available(), ['loose']);
        // Read-time rule: the Item itself is untouched.
        final item = await c.read(itemRepositoryProvider).getById('mine');
        expect(item!.status, ItemStatus.nextAction);

        await setStatus('p', ProjectStatus.active);
        expect(await available(), unorderedEquals(['mine', 'loose']));
      },
    );
  }

  test('upcoming actions of an inactive project are hidden', () async {
    await project('p');
    await action(
      'later',
      deferUntil: env.clock.now().add(const Duration(days: 2)),
    );
    expect(
      (await settled(upcomingNextActionsProvider)).requireValue,
      hasLength(1),
    );
    await setStatus('p', ProjectStatus.onHold);
    expect((await settled(upcomingNextActionsProvider)).requireValue, isEmpty);
  });

  test('inactive actions are not counted as hidden queued steps', () async {
    await project('p', sequential: true);
    await action('first');
    await action('second');
    await settled(nextActionsProvider);
    expect(c.read(hiddenQueuedStepCountProvider), 1);

    await setStatus('p', ProjectStatus.onHold);
    await settled(nextActionsProvider);
    expect(c.read(hiddenQueuedStepCountProvider), 0);
  });

  test('a starred action of an inactive project leaves Today', () async {
    await project('p');
    await action('starred', focused: true);
    await action('plain', projectId: null, focused: true);
    List<String> focused() => [
      for (final i in c.read(focusedItemsProvider).requireValue) i.id,
    ];
    await settled(focusedItemsProvider);
    expect(focused(), unorderedEquals(['starred', 'plain']));

    await setStatus('p', ProjectStatus.someday);
    await settled(focusedItemsProvider);
    expect(focused(), ['plain']);
    final view = (await settled(todayViewProvider)).requireValue;
    expect([for (final i in view.focused) i.id], ['plain']);

    await setStatus('p', ProjectStatus.active);
    await settled(focusedItemsProvider);
    expect(focused(), unorderedEquals(['starred', 'plain']));
  });

  test('Project detail still lists actions of an inactive project', () async {
    await project('p');
    await action('mine');
    await setStatus('p', ProjectStatus.onHold);
    final items = await c
        .read(itemRepositoryProvider)
        .watchForProject('p')
        .first;
    expect(items.map((i) => i.id), ['mine']);
  });

  test('inactiveProjectIds and withoutInactiveProjectItems', () {
    final now = DateTime(2026, 5, 14);
    Project p(String id, ProjectStatus s) =>
        Project(id: id, title: id, status: s, createdAt: now, updatedAt: now);
    final ids = inactiveProjectIds([
      p('a', ProjectStatus.active),
      p('b', ProjectStatus.onHold),
    ]);
    expect(ids, {'b'});
    final done = anItem(id: 'done', projectId: 'b', completedAt: now);
    final open = anItem(id: 'open', projectId: 'b');
    final other = anItem(id: 'other', projectId: 'a');
    expect(
      withoutInactiveProjectItems([done, open, other], ids).map((i) => i.id),
      ['done', 'other'],
    );
  });
}
