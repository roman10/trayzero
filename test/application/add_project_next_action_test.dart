import 'package:cleartray/application/providers.dart';
import 'package:cleartray/data/repositories/project_section_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/new_action_context.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  late TestEnv env;
  late ProviderContainer c;
  final now = DateTime(2026, 5, 14, 9);

  setUp(() async {
    env = await TestEnv.create(now: now);
    c = env.container();
    for (final id in ['errands', 'phone']) {
      await c
          .read(contextRepositoryProvider)
          .upsert(GtdContext(id: id, name: '@$id', icon: 'label', color: 1));
    }
    await c
        .read(projectRepositoryProvider)
        .upsert(
          Project(
            id: 'p',
            title: 'Paint the hallway',
            status: ProjectStatus.active,
            defaultContextId: 'errands',
            createdAt: now,
            updatedAt: now,
          ),
        );
  });
  tearDown(() => env.dispose());

  Future<Item?> stored(String id) =>
      c.read(itemRepositoryProvider).getById(id);

  test('copies the default context and keeps it when the default changes',
      () async {
    final add = c.read(addProjectNextActionProvider);
    final tape = await add('p', 'Buy masking tape');
    expect(tape.contextId, 'errands');

    await c
        .read(projectRepositoryProvider)
        .updateDetails(
          'p',
          title: 'Paint the hallway',
          areaId: null,
          dueAt: null,
          now: now,
          defaultContextId: () => 'phone',
        );
    expect((await stored(tape.id))!.contextId, 'errands');
    expect((await add('p', 'Call the decorator')).contextId, 'phone');
  });

  test('an explicit context or an explicit none wins', () async {
    final add = c.read(addProjectNextActionProvider);
    final call = await add(
      'p',
      'Call the decorator',
      context: const NewActionContext.chosen('phone'),
    );
    final sand = await add(
      'p',
      'Sand the walls',
      context: const NewActionContext.chosen(null),
    );
    expect((await stored(call.id))!.contextId, 'phone');
    expect((await stored(sand.id))!.contextId, isNull);
  });

  test('files in a section, at the end of the order, without reminders',
      () async {
    await ProjectSectionRepository(env.db).create('p', 'Shopping', id: 's');
    final add = c.read(addProjectNextActionProvider);
    final first = await add('p', 'Buy masking tape');
    final second = await add('p', 'Buy rollers', sectionId: 's');
    final saved = (await stored(second.id))!;
    expect(saved.sectionId, 's');
    expect(saved.contextId, 'errands');
    expect(saved.projectSortOrder, greaterThan(first.projectSortOrder));
    expect(env.scheduler.scheduled, isEmpty);
  });

  test('moving an action in, and projects with first actions, get none',
      () async {
    await c
        .read(itemRepositoryProvider)
        .upsert(anItem(id: 'loose', status: ItemStatus.nextAction));
    await c
        .read(moveItemToProjectProvider)
        .call((await stored('loose'))!, 'p');
    expect((await stored('loose'))!.projectId, 'p');
    expect((await stored('loose'))!.contextId, isNull);

    final made = await c
        .read(createProjectProvider)
        .call(title: 'Trip', actions: ['Book'], addedBy: 'Claude Code');
    expect(made.actions.single.contextId, isNull);
  });
}
