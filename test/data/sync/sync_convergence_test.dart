import 'dart:io';
import 'dart:math';

import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/checklist_repository.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/project_section_repository.dart';
import 'package:cleartray/data/repositories/tag_repository.dart';
import 'package:cleartray/domain/context_names.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/recurrence/recurrence_policy.dart';
import 'package:cleartray/domain/recurrence/successor_id.dart';
import 'package:cleartray/domain/tags.dart';
import 'package:cleartray/domain/today_focus.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/sync_sim.dart';

/// Devices edit the same data offline in random ways, sync in random order
/// with skewed clocks, and must end with identical synced data that keeps
/// every invariant (ADR 0020).
///
/// `SYNC_SEEDS=1-320` in the environment runs every family over that range
/// of seeds instead, for a wider search; `--total-shards` and `--shard-index`
/// spread it over several processes.
void main() {
  for (final seed in _seeds(40)) {
    test('random edits on three devices converge (seed $seed)', () async {
      final space = SimSpace();
      addTearDown(space.close);
      final sim = _Simulation(Random(seed), space);
      await sim.run(steps: 150);
      await space.settle();
      await sim.expectConvergedAndWhole();
      await sim.expectDeletesForgotten();
    });
  }

  // Snapshots every few segments, so segments are pruned and devices start
  // from snapshots all through the run.
  for (final seed in _seeds(30)) {
    test('with snapshots and pruning (seed $seed)', () async {
      final space = SimSpace()..snapshotEvery = 3;
      addTearDown(space.close);
      final sim = _Simulation(Random(seed), space);
      await sim.run(steps: 200);
      await space.settle();
      await sim.expectConvergedAndWhole();
      await sim.expectDeletesForgotten();
    });
  }

  // One device edits offline for months while the others go on and prune
  // what it needs, then returns.
  for (final seed in _seeds(30)) {
    test('a device away for months returns (seed $seed)', () async {
      final space = SimSpace()..snapshotEvery = 3;
      addTearDown(space.close);
      final sim = _Simulation(Random(seed), space);
      await sim.run(steps: 220, awayFrom: 40, awayUntil: 160);
      for (var i = 0; i < 3; i++) {
        await space.settle();
      }
      await sim.expectConvergedAndWhole();
    });
  }

  // A handful of rows deleted, made again under the same ids and edited all
  // the time, so changes to one row keep crossing.
  for (final seed in _seeds(30)) {
    test('few rows fought over converge (seed $seed)', () async {
      final space = SimSpace();
      if (seed.isEven) space.snapshotEvery = 3;
      addTearDown(space.close);
      final sim = _Simulation(Random(seed), space, contested: true);
      await sim.run(steps: 150);
      await space.settle();
      await sim.expectConvergedAndWhole();
      await sim.expectDeletesForgotten();
    });
  }
}

/// Seeds 1 to [last], or the range in `SYNC_SEEDS`.
Iterable<int> _seeds(int last) {
  final range = Platform.environment['SYNC_SEEDS'];
  final [from, to] = range == null
      ? [1, last]
      : range.split('-').map(int.parse).toList();
  return [for (var seed = from; seed <= to; seed++) seed];
}

final class _Simulation {
  _Simulation(this.random, this.space, {this.contested = false});

  /// Whether devices fight over a few rows ([_contest]) half the time.
  final bool contested;

  final Random random;
  final SimSpace space;
  var _nextId = 0;

  static const _contextNames = ['@home', '@work', '@calls'];
  static const _tagNames = ['Errands', 'errands', 'Garden', 'Kids'];
  static const _statuses = [
    ItemStatus.inbox,
    ItemStatus.nextAction,
    ItemStatus.waiting,
    ItemStatus.someday,
    ItemStatus.reference,
    ItemStatus.trashed,
  ];

  String _id(String kind) => '$kind-${(_nextId++).toString().padLeft(4, '0')}';
  T _pick<T>(List<T> from) => from[random.nextInt(from.length)];

  /// Runs [steps] random steps. With [awayFrom] and [awayUntil], device c
  /// only edits during those steps, and the others' clocks run a hundred
  /// days ahead, so they stop waiting for it.
  Future<void> run({
    required int steps,
    int? awayFrom,
    int? awayUntil,
  }) async {
    for (final name in ['a', 'b', 'c']) {
      final device = await space.device(name);
      // Skew each device's clock by up to a minute.
      device.clock.advance(Duration(seconds: random.nextInt(60)));
    }
    for (var step = 0; step < steps; step++) {
      _away = awayFrom != null && step >= awayFrom && step < awayUntil!;
      if (step == awayFrom) {
        for (final d in space.devices.where((d) => d.name != 'c')) {
          d.clock.advance(const Duration(days: 100));
        }
      }
      if (step == awayUntil) {
        space.devices.last.clock.advance(const Duration(days: 100));
      }
      final device = _pick(space.devices);
      device.clock.advance(Duration(milliseconds: random.nextInt(5000)));
      if (random.nextInt(5) == 0) {
        await _syncUnlessAway(device);
      } else if (contested && random.nextBool()) {
        await _contest(device);
      } else {
        await _edit(device);
      }
    }
    _away = false;
  }

  /// Whether device c is away: it edits but does not sync.
  var _away = false;

  Future<void> _syncUnlessAway(SimDevice d) async {
    if (!(_away && d.name == 'c')) await d.sync();
  }

  /// Once every device has read everything and said so, nothing keeps the
  /// record of a deleted row (ADR 0020 §11).
  Future<void> expectDeletesForgotten() async {
    for (var round = 0; round < 2; round++) {
      for (final d in space.devices) {
        await d.sync();
      }
    }
    for (final d in space.devices) {
      final remaining = await d.db
          .customSelect('SELECT COUNT(*) AS n FROM sync_rows WHERE deleted = 1')
          .getSingle();
      expect(remaining.read<int>('n'), 0, reason: '${d.name} keeps deletes');
    }
    await expectConvergedAndWhole();
  }

  /// One change to one of a few rows with fixed ids: made, made again,
  /// deleted, or edited where another device may have deleted it.
  Future<void> _contest(SimDevice d) async {
    final items = ItemRepository(d.db, d.clock);
    final projects = ProjectRepository(d.db);
    final sections = ProjectSectionRepository(d.db);
    final tags = TagRepository(d.db);
    final now = d.clock.now();
    final id = 'item-x${random.nextInt(2)}';
    final projectId = 'proj-x${random.nextInt(2)}';
    final sectionId = 'sect-x${random.nextInt(2)}';
    final item = await items.getById(id);
    final project = await projects.getById(projectId);
    final section = await (d.db.select(
      d.db.projectSections,
    )..where((s) => s.id.equals(sectionId))).getSingleOrNull();
    if (item == null) {
      return items.upsert(
        Item(
          id: id,
          title: 'Again ${random.nextInt(1000)}',
          status: ItemStatus.nextAction,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    switch (random.nextInt(11)) {
      case 0:
        await items.delete(id);
      case 1:
        await items.delete(id);
        await items.upsert(item);
      case 2:
        await items.upsert(item.copyWith(title: 'Edited ${random.nextInt(9)}'));
      case 3:
        await items.upsert(item.copyWith(status: _pick(_statuses)));
      case 4 when canHoldFocus(item.status):
        await items.setFocusedAt({id: now});
      case 5:
        if (project == null) {
          await projects.upsert(
            Project(
              id: projectId,
              title: 'Project',
              status: ProjectStatus.active,
              createdAt: now,
              updatedAt: now,
            ),
          );
        } else if (random.nextInt(3) == 0) {
          await projects.delete(projectId);
        } else if (section == null) {
          await sections.create(projectId, 'Section', id: sectionId);
        }
      case 6 when section != null:
        await items.saveEdit(
          item.copyWith(projectId: section.projectId, sectionId: section.id),
        );
      case 9 || 10:
        await _editChecklist(d, id);
      case 7 when project != null:
        await items.saveEdit(item.copyWith(projectId: projectId));
      default:
        final name = _pick(_tagNames);
        final allTags = await tags.all();
        final existing = findTagByName(allTags, name);
        if (existing == null) {
          await tags.upsert(Tag(id: _id('tag'), name: name), createdAt: now);
        } else {
          await tags.replaceItemTags({
            id: random.nextInt(3) == 0 ? <String>[] : [existing.id],
          });
        }
    }
  }

  Future<void> _edit(SimDevice d) async {
    final items = ItemRepository(d.db, d.clock);
    final contexts = ContextRepository(d.db);
    final projects = ProjectRepository(d.db);
    final sections = ProjectSectionRepository(d.db);
    final tags = TagRepository(d.db);
    final now = d.clock.now();
    final allItems = (await items.allActive())
        .where((i) => i.status != ItemStatus.project)
        .toList();
    final allContexts = await contexts.all();
    final allProjects = await projects.watchAll().first;
    final allTags = await tags.all();

    final areas = AreaRepository(d.db);
    final allAreas = await areas.watchAll().first;
    switch (random.nextInt(15)) {
      case 0 || 1:
        await items.upsert(
          Item(
            id: _id('item'),
            title: 'Task ${random.nextInt(1000)}',
            status: _pick(_statuses.take(4).toList()),
            contextId: allContexts.isEmpty || random.nextBool()
                ? null
                : _pick(allContexts).id,
            createdAt: now,
            updatedAt: now,
            recurrence: random.nextInt(4) == 0 ? Recurrence.weekly : null,
            deferUntil: now,
          ),
        );
      case 2 when allItems.isNotEmpty:
        final item = _pick(allItems);
        await items.upsert(switch (random.nextInt(4)) {
          0 => item.copyWith(title: 'Edited ${random.nextInt(1000)}'),
          1 => item.copyWith(status: _pick(_statuses)),
          2 => item.copyWith(notes: 'Note ${random.nextInt(1000)}'),
          _ => item.copyWith(sortOrder: random.nextInt(10)),
        });
      case 3 when allItems.isNotEmpty:
        final item = _pick(allItems);
        if (allContexts.isNotEmpty) {
          await items.upsert(item.copyWith(contextId: _pick(allContexts).id));
        }
      case 4 when allItems.isNotEmpty && allProjects.isNotEmpty:
        final project = _pick(allProjects);
        final projectSections = await sections.getForProject(project.id);
        await items.saveEdit(
          _pick(allItems).copyWith(
            projectId: project.id,
            sectionId: projectSections.isEmpty
                ? null
                : _pick(projectSections).id,
          ),
        );
      case 5 when allItems.isNotEmpty:
        final item = _pick(allItems);
        if (canHoldFocus(item.status)) {
          await items.setFocusedAt({item.id: random.nextBool() ? now : null});
        }
      case 6 when allItems.isNotEmpty:
        await items.delete(_pick(allItems).id);
      case 7 when allItems.isNotEmpty:
        await items.completeWithSuccessor(
          _pick(allItems).id,
          now,
          (current) => nextRecurrenceOf(
            current,
            completedAt: now,
            newId: recurrenceSuccessorId(current.id),
          ),
        );
      case 8:
        final name = _pick(_contextNames);
        if (findContextByName(name, allContexts) == null) {
          await contexts.upsert(
            GtdContext(id: _id('ctx'), name: name, icon: 'label', color: 0),
          );
        } else if (random.nextInt(3) == 0) {
          await contexts.delete(findContextByName(name, allContexts)!.id);
        }
      case 9:
        if (allProjects.isEmpty || random.nextBool()) {
          await projects.upsert(
            Project(
              id: _id('proj'),
              title: 'Project ${random.nextInt(100)}',
              status: ProjectStatus.active,
              createdAt: now,
              updatedAt: now,
            ),
          );
        } else if (random.nextBool()) {
          await sections.create(
            _pick(allProjects).id,
            'Section ${random.nextInt(10)}',
            id: _id('sect'),
          );
        } else {
          await projects.delete(_pick(allProjects).id);
        }
      case 10:
        final name = _pick(_tagNames);
        final existing = findTagByName(allTags, name);
        if (existing == null) {
          await tags.upsert(
            Tag(id: _id('tag'), name: name),
            createdAt: now,
          );
        } else if (random.nextInt(4) == 0) {
          await tags.delete(existing.id);
        }
      case 11 when allItems.isNotEmpty && allTags.isNotEmpty:
        final item = _pick(allItems);
        await tags.replaceItemTags({
          item.id: [
            for (final t in allTags)
              if (random.nextBool()) t.id,
          ],
        });
      case 12:
        if (allAreas.isEmpty || random.nextInt(3) == 0) {
          await areas.upsert(Area(id: _id('area'), name: 'Area'));
        } else if (random.nextBool() && allItems.isNotEmpty) {
          await items.saveEdit(
            _pick(allItems).copyWith(areaId: _pick(allAreas).id),
          );
        } else if (random.nextBool() && allProjects.isNotEmpty) {
          await projects.upsert(
            _pick(allProjects).copyWith(areaId: _pick(allAreas).id),
          );
        } else {
          await areas.delete(_pick(allAreas).id);
        }
      case 13 || 14 when allItems.isNotEmpty:
        await _editChecklist(d, _pick(allItems).id);
      default:
        await _syncUnlessAway(d);
    }
  }

  Future<void> _editChecklist(SimDevice d, String itemId) async {
    final lists = ChecklistRepository(
      d.db,
      FixedIdGenerator([for (var i = 0; i < 3; i++) _id('line')]),
    );
    final lines = await lists.getForItem(itemId);
    if (lines.isEmpty) {
      await lists.add(itemId, [
        for (var i = 0; i < 3; i++) (title: 'Line $i', done: false),
      ]);
      return;
    }
    final line = _pick(lines);
    switch (random.nextInt(6)) {
      case 0:
        await lists.setDone(line.id, !line.done);
      case 1:
        await lists.rename(line.id, 'Line ${random.nextInt(100)}');
      case 2:
        await lists.remove([line.id]);
      case 3:
        await lists.reorder(itemId, [
          for (final l in [...lines]..shuffle(random)) l.id,
        ]);
      case 4:
        await lists.clearDone(itemId);
      default:
        await lists.add(itemId, [
          (title: 'New', done: false),
        ], afterId: line.id);
    }
  }

  Future<void> expectConvergedAndWhole() async {
    final first = space.devices.first;
    final content = await first.syncedContent();
    for (final d in space.devices.skip(1)) {
      expect(await d.syncedContent(), content, reason: '${d.name} differs');
    }
    for (final d in space.devices) {
      expect(await d.db.select(d.db.syncParked).get(), isEmpty);
      expect(await d.db.select(d.db.syncOutbox).get(), isEmpty);
    }

    final db = first.db;
    for (final check in [
      'SELECT id FROM items WHERE project_id IS NOT NULL '
          'AND project_id NOT IN (SELECT id FROM projects)',
      'SELECT id FROM items WHERE context_id IS NOT NULL '
          'AND context_id NOT IN (SELECT id FROM contexts)',
      'SELECT id FROM items WHERE section_id IS NOT NULL '
          'AND section_id NOT IN (SELECT id FROM project_sections)',
      'SELECT item_id FROM item_tags WHERE tag_id NOT IN (SELECT id FROM tags) '
          'OR item_id NOT IN (SELECT id FROM items)',
      'SELECT id FROM checklist_items '
          'WHERE item_id NOT IN (SELECT id FROM items)',
      'SELECT id FROM project_sections '
          'WHERE project_id NOT IN (SELECT id FROM projects)',
      'SELECT id FROM items WHERE section_id IS NOT NULL AND NOT EXISTS '
          '(SELECT 1 FROM project_sections s WHERE s.id = items.section_id '
          'AND s.project_id IS items.project_id)',
      'SELECT id FROM items WHERE area_id IS NOT NULL '
          'AND area_id NOT IN (SELECT id FROM areas)',
      'SELECT id FROM projects WHERE area_id IS NOT NULL '
          'AND area_id NOT IN (SELECT id FROM areas)',
    ]) {
      expect(await db.customSelect(check).get(), isEmpty, reason: check);
    }

    final contexts = await ContextRepository(db).all();
    expect(
      planDuplicateContextMerge(
        contexts,
        const {},
        survivor: DuplicateSurvivor.lowestId,
      ),
      isEmpty,
    );
    expect(planDuplicateTagMerge(await TagRepository(db).all()), isEmpty);
    for (final item in await ItemRepository(db, first.clock).allActive()) {
      if (item.focusedAt != null) {
        expect(canHoldFocus(item.status), isTrue, reason: item.id);
      }
      if (item.projectId == null) expect(item.sectionId, isNull);
    }
  }
}
