import 'package:cleartray/application/providers.dart';
import 'package:cleartray/domain/checklist_text.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

/// Checklists through the app's use cases (ADR 0037).
void main() {
  final now = DateTime(2026, 5, 14, 9);
  late TestEnv env;
  late ProviderContainer c;

  setUp(() async {
    env = await TestEnv.create(now: now);
    c = env.container();
  });
  tearDown(() => env.dispose());

  Future<void> put(Item item, List<ChecklistLine> lines) async {
    await c.read(itemRepositoryProvider).upsert(item);
    await c.read(checklistRepositoryProvider).add(item.id, lines);
  }

  Future<List<String>> shown(String id) async => [
    for (final i in await c.read(checklistRepositoryProvider).getForItem(id))
      '${i.done ? 'x' : '-'} ${i.title}',
  ];
  Future<Item?> stored(String id) => c.read(itemRepositoryProvider).getById(id);

  const pack = [
    (title: 'Passport', done: true),
    (title: 'Tickets', done: false),
    (title: 'Adapter', done: false),
  ];

  test('completing with open lines keeps them; Undo removes the next '
      'occurrence with its checklist', () async {
    await put(
      anItem(
        id: 'pack',
        title: 'Pack',
        status: ItemStatus.nextAction,
        deferUntil: now,
        recurrence: Recurrence.weekly,
      ),
      pack,
    );
    final done = await c.read(completeItemProvider).write('pack');
    final next = done!.successor!.id;
    expect(await shown('pack'), ['x Passport', '- Tickets', '- Adapter']);
    expect(await shown(next), ['- Passport', '- Tickets', '- Adapter']);

    await c.read(undoCompleteProvider).writeMany({'pack': next});
    expect(await stored(next), isNull);
    expect(await shown(next), isEmpty);
    expect(await shown('pack'), ['x Passport', '- Tickets', '- Adapter']);
  });

  test(
    'moves the boxed lines of the notes over, and Undo puts them back',
    () async {
      const notes = 'For Lisbon\n[x] Passport\n[ ] Tickets';
      await put(anItem(id: 'pack', notes: notes), [
        (title: 'Socks', done: false),
      ]);
      final convert = c.read(checklistFromNotesProvider);
      final done = await convert('pack');
      expect((await stored('pack'))!.notes, 'For Lisbon');
      expect(await shown('pack'), ['- Socks', 'x Passport', '- Tickets']);
      expect(await convert('pack'), isNull);

      await convert.undo(done!);
      expect((await stored('pack'))!.notes, notes);
      expect(await shown('pack'), ['- Socks']);
    },
  );

  test('undoing notes edited since keeps the edit', () async {
    await put(anItem(id: 'pack', notes: '[ ] Tickets'), const []);
    final convert = c.read(checklistFromNotesProvider);
    final done = await convert('pack');
    final items = c.read(itemRepositoryProvider);
    await items.upsert((await stored('pack'))!.copyWith(notes: 'New'));
    await convert.undo(done!);
    expect((await stored('pack'))!.notes, 'New');
    expect(await shown('pack'), ['- Tickets']);
  });

  group('turn into project', () {
    test(
      'open lines become its actions, and Undo restores everything',
      () async {
        final task = anItem(
          id: 'pack',
          title: 'Pack for Lisbon',
          status: ItemStatus.nextAction,
          notes: 'Ready by Friday',
          dueAt: DateTime(2026, 5, 20),
        );
        await put(task, pack);
        final items = c.read(itemRepositoryProvider);
        await items.setFocusedAt({'pack': now});
        final tags = c.read(tagRepositoryProvider);
        await tags.upsert(
          const Tag(id: 't', name: 'Trips'),
          createdAt: now,
        );
        await tags.replaceItemTags({
          'pack': ['t'],
        });
        final before = (await stored('pack'))!;
        final convert = c.read(convertToProjectProvider);
        final done = (await convert.convertChecklist('pack'))!;
        final project = (await c
            .read(projectRepositoryProvider)
            .getById(done.project.id))!;
        expect(project.title, 'Pack for Lisbon');
        expect(project.outcome, 'Ready by Friday');
        expect(project.dueAt, DateTime(2026, 5, 20));
        final actions = [for (final id in done.actionIds) (await stored(id))!];
        expect(actions.map((a) => (a.title, a.status, a.projectId)), [
          ('Tickets', ItemStatus.nextAction, project.id),
          ('Adapter', ItemStatus.nextAction, project.id),
        ]);
        expect((await stored('pack'))!.status, ItemStatus.project);

        await convert.undoChecklist(done);
        final after = (await stored('pack'))!;
        expect(after.status, ItemStatus.nextAction);
        expect(after.projectId, isNull);
        expect(after.dueAt, before.dueAt);
        expect(after.focusedAt, before.focusedAt);
        expect(await tags.tagIdsFor('pack'), ['t']);
        expect(await shown('pack'), ['x Passport', '- Tickets', '- Adapter']);
        expect(
          await c.read(projectRepositoryProvider).getById(project.id),
          isNull,
        );
        expect(await stored(done.actionIds.first), isNull);
      },
    );

    test('Undo puts a project step back in its place', () async {
      await c
          .read(projectRepositoryProvider)
          .upsert(
            Project(
              id: 'trip',
              title: 'Trip',
              status: ProjectStatus.active,
              createdAt: now,
              updatedAt: now,
            ),
          );
      Item step(String id, int order) => anItem(
        id: id,
        status: ItemStatus.nextAction,
        projectId: 'trip',
      ).copyWith(projectSortOrder: order);
      await put(step('pack', 0), pack);
      await put(step('book', 1), const []);
      final convert = c.read(convertToProjectProvider);
      final done = (await convert.convertChecklist('pack'))!;
      await convert.undoChecklist(done);
      final steps = await c.read(itemRepositoryProvider).getForProject('trip');
      expect(steps.map((i) => i.id), ['pack', 'book']);
      expect((await stored('pack'))!.projectSortOrder, 0);
    });

    test('not for a repeating task, or with nothing open', () async {
      final convert = c.read(convertToProjectProvider);
      await put(
        anItem(
          id: 'a',
          status: ItemStatus.nextAction,
          deferUntil: now,
          recurrence: Recurrence.daily,
        ),
        pack,
      );
      await put(anItem(id: 'b', status: ItemStatus.nextAction), [pack.first]);
      expect(await convert.convertChecklist('a'), isNull);
      expect(await convert.convertChecklist('b'), isNull);
    });

    test(
      'clarifying a capture as a project takes its open lines along',
      () async {
        await put(anItem(id: 'pack', title: 'Pack'), pack);
        final project = await c.read(convertToProjectProvider)('pack');
        final actions = (await c.read(itemRepositoryProvider).allActive())
            .where((i) => i.projectId == project.id && i.id != 'pack');
        expect(actions.map((i) => i.title).toSet(), {'Tickets', 'Adapter'});
        expect(await shown('pack'), ['x Passport']);
      },
    );
  });
}
