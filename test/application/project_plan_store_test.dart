import 'package:cleartray/application/assistant/assistant_tools.dart';
import 'package:cleartray/application/assistant/project_plan_store.dart';
import 'package:cleartray/application/delete_item.dart';
import 'package:cleartray/application/save_item.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/assistant_limits_repository.dart';
import 'package:cleartray/data/repositories/attachment_repository.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/project_section_repository.dart';
import 'package:cleartray/domain/assistant/assistant_client.dart';
import 'package:cleartray/domain/assistant/assistant_undo.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/assistant_fakes.dart';
import '../support/fakes.dart';

void main() {
  late AppDatabase db;
  late ProjectPlanStore store;
  late ProjectRepository projects;
  late ItemRepository items;
  late ProjectSectionRepository sections;
  final now = DateTime(2026, 12, 18, 10);
  const key = AssistantClientKey('codex-mcp-client');
  const args = {
    'projectId': 'p',
    'requestId': 'r1',
    'reason': 'Prepare experiments',
    'mode': 'phases',
    'sections': [
      {
        'title': 'Preparation',
        'actions': [
          {'title': 'Instrument', 'notes': 'Some notes'},
          {'id': 'existing'},
          {'title': 'Publish'},
        ],
      },
      {
        'id': 'tests',
        'title': 'Experiments',
        'oneAtATime': true,
        'actions': [
          {'title': 'Paywall'},
          {'title': 'Review'},
          {'title': 'Pricing'},
        ],
      },
    ],
  };
  Future<void> keep(AssistantUndoStep step) async {}
  final fails = throwsA(isA<AssistantToolException>());

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final clock = FakeClock(now);
    final scheduler = FakeNotificationScheduler();
    final ids = FixedIdGenerator();
    items = ItemRepository(db, clock);
    projects = ProjectRepository(db);
    sections = ProjectSectionRepository(db);
    store = ProjectPlanStore(
      database: db,
      items: items,
      projects: projects,
      sections: sections,
      saveItem: SaveItem(items: items, scheduler: scheduler, clock: clock),
      library: assistantLibraryFor(db, clock),
      clock: clock,
      todayEnabled: () => true,
      deleteItem: DeleteItem(
        items: items,
        attachments: AttachmentRepository(db, clock, ids),
        scheduler: scheduler,
      ),
      ids: ids,
    );
    await ContextRepository(db).upsert(
      const GtdContext(id: 'home', name: '@home', icon: 'home', color: 0),
    );
    await projects.upsert(
      Project(
        id: 'p',
        title: 'SpecSnap',
        status: ProjectStatus.active,
        createdAt: now,
        updatedAt: now,
        defaultContextId: 'home',
      ),
    );
    await sections.create('p', 'Tests', id: 'tests');
    await items.upsert(
      Item(
        id: 'existing',
        title: 'Prepare',
        status: ItemStatus.nextAction,
        projectId: 'p',
        sectionId: 'tests',
        projectSortOrder: 4,
        createdAt: now,
        updatedAt: now,
      ),
    );
  });

  tearDown(() => db.close());

  test(
    'phased plan persists ordered additions and moves, grouped Undo survives encoding',
    () async {
      final proposal = await store.read(args, key);
      expect(await items.getForProject('p'), hasLength(1));
      final result = await store.apply(proposal, keep);
      final added = (result.details['actionIds'] as List).cast<String>();
      expect(added, hasLength(5));
      final ordered = await items.getForProject('p');
      expect(ordered.map((a) => a.title), [
        'Instrument',
        'Prepare',
        'Publish',
        'Paywall',
        'Review',
        'Pricing',
      ]);
      expect(ordered.first.notes, 'Some notes');
      expect(ordered.first.addedBy, 'Codex');
      expect(ordered.first.contextId, 'home');
      final groups = await sections.getForProject('p');
      expect(groups.map((s) => s.title), ['Preparation', 'Experiments']);
      expect(groups.last.oneAtATime, isTrue);
      expect(ordered[1].sectionId, groups.first.id);
      expect((await projects.getById('p'))!.mode, ProjectMode.phases);
      final step =
          AssistantUndoStep.decode(result.step!.encode()) as AssistantPlanStep;
      expect(await store.undo(step), isTrue);
      expect((await projects.getById('p'))!.mode, ProjectMode.parallel);
      final group = (await sections.getForProject('p')).single;
      expect(
        (group.title, group.oneAtATime, group.sortOrder),
        ('Tests', false, 0),
      );
      final left = (await items.getForProject('p')).single;
      expect(
        (left.id, left.projectSortOrder, left.sectionId),
        ('existing', 4, 'tests'),
      );
      await expectLater(store.read(args, key), fails);
    },
  );

  test(
    'concurrent reviews and subsequent retries return original ids without mutating',
    () async {
      final a = await store.read(args, key);
      final b = await store.read(args, key);
      final saved = await store.apply(a, keep);
      final duplicate = await store.apply(
        b,
        (_) async => fail('duplicate Undo'),
      );
      expect(duplicate.step, isNull);
      expect(duplicate.details, {...saved.details, 'replayed': true});
      final retry = await store.read(args, key);
      expect(retry.replay, duplicate.details);
      expect(await items.getForProject('p'), hasLength(6));
      expect(
        (await store.read(args, const AssistantClientKey('another'))).replay,
        isNull,
      );
      await expectLater(
        store.read({...args, 'reason': 'Different'}, key),
        fails,
      );
      final receipt = (await db.select(db.assistantSettings).get()).single;
      expect(receipt.value, isNot(contains('Some notes')));
      expect(receipt.value, isNot(contains('Instrument')));
      expect(receipt.value, isNot(contains('Prepare experiments')));
    },
  );

  test('Undo record failure rolls back writes and retry key', () async {
    final a = await store.read(args, key);
    await expectLater(
      store.apply(a, (_) async => throw StateError('disk full')),
      throwsStateError,
    );
    expect((await projects.getById('p'))!.mode, ProjectMode.parallel);
    expect(await items.getForProject('p'), hasLength(1));
    expect((await sections.getForProject('p')).single.title, 'Tests');
    expect((await store.read(args, key)).replay, isNull);
  });

  const append = {
    'projectId': 'p',
    'requestId': 'append',
    'reason': 'Add follow-ups',
    'actions': [
      {'title': 'Follow up'},
      {'title': 'Check results'},
    ],
  };

  test('append Undo leaves unrelated completed work intact', () async {
    final saved = await store.apply(await store.read(append, key), keep);
    final existing = (await items.getById('existing'))!;
    await items.upsert(
      existing.copyWith(status: ItemStatus.done, completedAt: now),
    );
    final restored =
        AssistantUndoStep.decode(saved.step!.encode()) as AssistantPlanStep;
    expect(await store.undo(restored), isTrue);
    expect((await items.getById('existing'))!.status, ItemStatus.done);
    expect(await items.getForProject('p'), isEmpty);
    await expectLater(store.read(append, key), fails);
  });

  test('editing an appended action still protects the full batch', () async {
    final saved = await store.apply(await store.read(append, key), keep);
    final first = (await items.getById(saved.step!.newActions.first))!;
    await items.upsert(first.copyWith(notes: 'Keep my notes'));
    expect(await store.undo(saved.step!), isFalse);
    expect(await items.getForProject('p'), hasLength(3));
    expect((await items.getById(first.id))!.notes, 'Keep my notes');
  });

  test('later edits prevent the entire obsolete Undo', () async {
    final saved = await store.apply(await store.read(args, key), keep);
    final edited = (await items.getForProject(
      'p',
    )).last.copyWith(title: 'Edited');
    await items.upsert(edited);
    expect(await store.undo(saved.step!), isFalse);
    expect((await items.getForProject('p')).last.title, 'Edited');
    expect((await projects.getById('p'))!.mode, ProjectMode.phases);
  });

  test('stale proposal and visibility change stop the write', () async {
    final a = await store.read(args, key);
    await sections.rename('tests', 'Different');
    await expectLater(store.apply(a, keep), fails);
    final b = await store.read(args, key);
    const area = Area(id: 'private', name: 'Private');
    await AreaRepository(db).upsert(area);
    await AssistantLimitsRepository(db).hide(area);
    await expectLater(store.apply(b, keep), fails);
    expect(await items.getForProject('p'), hasLength(1));
  });

  test('receipt cannot leak actions moved to a hidden area', () async {
    final saved = await store.apply(await store.read(args, key), keep);
    const area = Area(id: 'private', name: 'Private');
    await AreaRepository(db).upsert(area);
    await AssistantLimitsRepository(db).hide(area);
    final first = (await items.getById(saved.step!.newActions.first))!;
    await items.upsert(first.copyWith(areaId: area.id));
    await expectLater(store.read(args, key), fails);
  });
}
