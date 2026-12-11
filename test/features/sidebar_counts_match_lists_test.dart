import 'package:cleartray/application/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/shell/desktop_sidebar_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  test('Waiting, Someday and Projects counts match their lists', () async {
    final env = await TestEnv.create();
    addTearDown(env.dispose);
    final c = env.container();
    final t = DateTime(2026, 5, 14, 9);
    Project project(String id, ProjectStatus status) =>
        Project(id: id, title: id, status: status, createdAt: t, updatedAt: t);
    await c.read(projectRepositoryProvider).upsertAll([
      project('a', ProjectStatus.active),
      project('b', ProjectStatus.active),
      project('c', ProjectStatus.someday),
    ]);
    await c.read(itemRepositoryProvider).upsertAll([
      anItem(status: ItemStatus.waiting),
      anItem(status: ItemStatus.waiting),
      anItem(status: ItemStatus.waiting, completedAt: t),
      anItem(status: ItemStatus.someday),
      anItem(status: ItemStatus.someday, completedAt: t),
      anItem(status: ItemStatus.nextAction),
      anItem(status: ItemStatus.inbox),
    ]);
    final sub = c.listen(sidebarCountsProvider, (_, _) {});
    addTearDown(sub.close);
    final waiting = await c.read(waitingForProvider.future);
    final someday = await c.read(somedayProvider.future);
    final active = await c.read(activeProjectsProvider.future);
    await c.read(openItemCountsProvider.future);
    await c.read(activeProjectCountProvider.future);
    await Future<void>.delayed(Duration.zero);

    final counts = c.read(sidebarCountsProvider);
    expect(counts.waiting, waiting.length);
    expect(counts.someday, someday.length);
    expect(counts.projects, active.length);
    expect((counts.waiting, counts.someday, counts.projects), (2, 1, 2));
  });

  test('context counts match Next actions filtered to each context, '
      'leaving out deferred and queued steps', () async {
    final t = DateTime(2026, 5, 14, 9);
    final env = await TestEnv.create(now: t);
    addTearDown(env.dispose);
    final c = env.container();
    await c.read(contextRepositoryProvider).upsertAll([
      const GtdContext(id: 'calls', name: 'Calls', icon: 'l', color: 0),
      const GtdContext(id: 'home', name: 'Home', icon: 'l', color: 0),
    ]);
    await c
        .read(projectRepositoryProvider)
        .upsert(
          Project(
            id: 'seq',
            title: 'seq',
            status: ProjectStatus.active,
            sequential: true,
            createdAt: t,
            updatedAt: t,
          ),
        );
    Item action(String id, String? context, {DateTime? defer, String? p}) =>
        anItem(
          id: id,
          status: ItemStatus.nextAction,
          contextId: context,
          projectId: p,
          deferUntil: defer,
        );
    await c.read(itemRepositoryProvider).upsertAll([
      action('a', 'calls'),
      action('b', 'calls'),
      action('later', 'calls', defer: t.add(const Duration(days: 2))),
      action('s1', 'home', p: 'seq').copyWith(sortOrder: 0),
      action('s2', 'home', p: 'seq').copyWith(sortOrder: 1),
      action('none', null),
    ]);
    final sub = c.listen(sidebarContextsProvider, (_, _) {});
    addTearDown(sub.close);
    final sub2 = c.listen(nextActionsProvider, (_, _) {});
    addTearDown(sub2.close);
    for (var i = 0; i < 20; i++) {
      if (c.read(nextActionsProvider).hasValue) break;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    final actions = c.read(nextActionsProvider).value!;
    final rows = c.read(sidebarContextsProvider);
    for (final row in rows) {
      expect(
        row.count,
        actions.where((i) => i.contextId == row.context.id).length,
        reason: row.context.name,
      );
    }
    expect(
      {for (final r in rows) r.context.id: r.count},
      {'calls': 2, 'home': 1},
    );
  });
}
