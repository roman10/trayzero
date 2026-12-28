import 'dart:convert';

import 'package:drift/native.dart';
import 'package:cleartray/data/repositories/assistant_activity_repository.dart';
import 'package:cleartray/data/repositories/assistant_limits_repository.dart';
import 'package:cleartray/domain/assistant/assistant_activity.dart';
import 'package:cleartray/domain/assistant/assistant_client.dart';
import 'package:cleartray/domain/assistant/assistant_limits.dart';
import 'package:cleartray/data/repositories/list_section_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/db/merge_duplicate_contexts.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/checklist_repository.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/tag_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/project_section_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/application/backup_service.dart';
import 'package:cleartray/application/import_backup.dart';
import 'package:cleartray/core/result.dart';
import 'package:cleartray/data/repositories/attachment_repository.dart';
import 'package:cleartray/data/repositories/review_repository.dart';
import 'package:cleartray/core/id_generator.dart';
import '../support/backup_files_fake.dart';

void main() {
  late AppDatabase db;
  late BackupService backup;
  late Clock clock;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    clock = FakeClock(DateTime(2026, 5, 14));
    backup = BackupService(
      database: db,
      attachments: AttachmentRepository(db, clock, FixedIdGenerator([])),
      reviews: ReviewRepository(db),
      files: MemoryBackupFiles(),
      items: ItemRepository(db, clock),
      projects: ProjectRepository(db),
      contexts: ContextRepository(db),
      tags: TagRepository(db),
      checklists: ChecklistRepository(db, FixedIdGenerator()),
      areas: AreaRepository(db),
      clock: clock,
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('leaves out a synced file that has not arrived yet', () async {
    await db.customStatement(
      'INSERT INTO items (id, title, status, created_at, updated_at) '
      "VALUES ('i1', 'Plan', 'inbox', 0, 0)",
    );
    await db.customStatement(
      'INSERT INTO attachments (id, item_id, kind, path, created_at, '
      "content_hash) VALUES ('x1', 'i1', 'image', '', 0, 'abc')",
    );
    final exported = await backup.export();
    expect(exported['attachments'], isEmpty);
    expect(exported['items'], hasLength(1));
  });

  test('holds no assistant limits or activity, and a restore keeps them',
      () async {
    const health = Area(id: 'h', name: 'Health');
    await AreaRepository(db).upsert(health);
    final before = await backup.exportJson();
    final limits = AssistantLimitsRepository(db);
    await limits.hide(health);
    await limits.setIncludeNotes(false);
    final activity = AssistantActivityRepository(db);
    await activity.add(
      const AssistantClientKey('Codex'),
      'search',
      at: clock.now(),
      state: AssistantActivityState.read,
    );
    expect(await backup.exportJson(), before);

    await AreaRepository(db).delete('h');
    await backup.import(jsonDecode(before) as Map<String, Object?>);
    final kept = await limits.get();
    expect(isAreaHidden(health, kept.hiddenAreas), isTrue);
    expect(kept.includeNotes, isFalse);
    expect(await activity.watch(since: DateTime(2000)).first, hasLength(1));
  });

  test('a checklist round-trips in order; an older backup keeps the '
      "device's", () async {
    final now = DateTime(2026, 5, 14);
    await ItemRepository(db, clock).upsert(
      Item(
        id: 'i1',
        title: 'Pack',
        status: ItemStatus.nextAction,
        createdAt: now,
        updatedAt: now,
      ),
    );
    final lists = ChecklistRepository(db, FixedIdGenerator());
    await lists.add('i1', const [
      (title: 'Passport', done: true),
      (title: 'Socks', done: false),
    ]);
    Future<List<(String, bool)>> shown() async => [
      for (final i in await lists.getForItem('i1')) (i.title, i.done),
    ];
    final snapshot = await backup.export();
    final lines = await lists.getForItem('i1');
    await lists.reorder('i1', [lines[1].id, lines[0].id]);
    await lists.rename(lines[0].id, 'Changed');
    await lists.add('i1', const [(title: 'Added since', done: false)]);

    final older = jsonDecode(jsonEncode(snapshot)) as Map<String, Object?>;
    older['version'] = 16;
    ((older['items']! as List).single as Map).remove('checklist');
    await backup.import(older);
    expect(await shown(), hasLength(3));

    await backup.import(snapshot);
    expect(await shown(), [('Passport', true), ('Socks', false)]);

    ((snapshot['items']! as List).single as Map)['checklist'] = [
      {'id': 'x', 'title': 7},
    ];
    await expectLater(backup.import(snapshot), throwsFormatException);
    expect(await shown(), hasLength(2));
  });

  test('round-trips items, projects, and contexts', () async {
    final items = ItemRepository(db, clock);
    final projects = ProjectRepository(db);
    final contexts = ContextRepository(db);

    final now = DateTime(2026, 5, 14);
    await contexts.upsert(const GtdContext(
      id: 'c1',
      name: '@home',
      icon: 'home',
      color: 0xFF43A047,
    ));
    await projects.upsert(Project(
      id: 'p1',
      title: 'Demo',
      status: ProjectStatus.active,
      createdAt: now,
      updatedAt: now,
    ));
    await items.upsert(Item(
      id: 'i1',
      title: 'Buy milk',
      status: ItemStatus.nextAction,
      contextId: 'c1',
      projectId: 'p1',
      projectSortOrder: 3,
      priority: ActionPriority.high,
      createdAt: now,
      updatedAt: now,
    ));

    final snapshot = await backup.export();

    // wipe everything and reimport
    await items.delete('i1');
    await projects.delete('p1');
    await contexts.delete('c1');
    expect(await items.allActive(), isEmpty);

    final count = await backup.import(snapshot);
    expect(count, 3);
    final restored = await items.getById('i1');
    expect(restored?.title, 'Buy milk');
    expect(restored?.contextId, 'c1');
    expect(restored?.projectId, 'p1');
    expect(restored?.projectSortOrder, 3);
    expect(restored?.priority, ActionPriority.high);
    final row = (snapshot['items']! as List).single as Map;
    row.remove('priority');
    await backup.import(snapshot);
    expect((await items.getById('i1'))?.priority, ActionPriority.high);
    row['priority'] = null;
    await backup.import(snapshot);
    expect((await items.getById('i1'))?.priority, isNull);
  });

  group('contexts restored onto a device', () {
    late ItemRepository items;
    late ContextRepository contexts;
    final now = DateTime(2026, 5, 14);

    setUp(() async {
      items = ItemRepository(db, clock);
      contexts = ContextRepository(db);
      await contexts.upsertAll(const [
        GtdContext(id: 'c1', name: '@home', icon: 'cottage', color: 1),
        GtdContext(id: 'c2', name: '@phone', icon: 'phone', color: 2),
      ]);
      await items.upsert(Item(
        id: 'i1',
        title: 'Fix the gate',
        status: ItemStatus.nextAction,
        contextId: 'c1',
        createdAt: now,
        updatedAt: now,
      ));
    });

    test('a fresh install\'s seeded contexts take the backup\'s instead of '
        'listing each name twice', () async {
      final snapshot = await backup.export();
      await items.delete('i1');
      await contexts.delete('c1');
      await contexts.delete('c2');
      // A fresh install seeds the same names under its own ids.
      await contexts.upsertAll(const [
        GtdContext(id: 'seed-home', name: '@Home', icon: 'home', color: 9),
        GtdContext(id: 'seed-phone', name: '@phone', icon: 'phone', color: 9),
        GtdContext(id: 'seed-office', name: '@office', icon: 'work', color: 9),
      ]);

      await backup.import(snapshot);

      final restored = {for (final c in await contexts.all()) c.id: c};
      expect(restored.keys.toSet(), {'seed-home', 'seed-phone', 'seed-office'});
      expect(restored['seed-home']?.name, '@home');
      expect(restored['seed-home']?.icon, 'cottage');
      expect(restored['seed-home']?.color, 1);
      expect((await items.getById('i1'))?.contextId, 'seed-home');
    });

    test('a context the backup renamed frees its name for another', () async {
      final snapshot = await backup.export();
      final rows = (snapshot['contexts']! as List).cast<Map<String, Object?>>();
      rows.firstWhere((m) => m['id'] == 'c1')['name'] = '@house';
      rows.add({...rows.first, 'id': 'c3', 'name': '@home'});
      (snapshot['items']! as List).cast<Map>().single['contextId'] = 'c3';

      await backup.import(snapshot);

      final names = {for (final c in await contexts.all()) c.id: c.name};
      expect(names, {'c1': '@house', 'c2': '@phone', 'c3': '@home'});
      expect((await items.getById('i1'))?.contextId, 'c3');
    });

    // A device that hit the 1.0.10 restore bug lists @home twice: the
    // backup's copy and the fresh install's seeded one.
    Future<void> listHomeTwice() async {
      await contexts.upsert(const GtdContext(
          id: 'c1-seed', name: '@home', icon: 'home', color: 9));
      await items.upsertAll([
        Item(
          id: 'i2',
          title: 'Water the plants',
          status: ItemStatus.nextAction,
          contextId: 'c1',
          createdAt: now,
          updatedAt: now,
        ),
        Item(
          id: 'i3',
          title: 'Filed under the seeded copy',
          status: ItemStatus.nextAction,
          contextId: 'c1-seed',
          createdAt: now,
          updatedAt: now,
        ),
      ]);
    }

    test('a backup that lists a context twice restores it once', () async {
      await listHomeTwice();
      final snapshot = await backup.export();
      for (final id in ['i1', 'i2', 'i3']) {
        await items.delete(id);
      }
      for (final id in ['c1', 'c1-seed', 'c2']) {
        await contexts.delete(id);
      }
      await contexts.upsertAll(const [
        GtdContext(id: 'seed-home', name: '@home', icon: 'home', color: 9),
        GtdContext(id: 'seed-phone', name: '@phone', icon: 'phone', color: 9),
      ]);

      await backup.import(snapshot);

      final restored = await contexts.all();
      expect(restored.map((c) => c.name), unorderedEquals(['@home', '@phone']));
      // The copy holding most of the user's Items keeps its customizations.
      final home = restored.firstWhere((c) => c.name == '@home');
      expect([home.icon, home.color], ['cottage', 1]);
      for (final id in ['i1', 'i2', 'i3']) {
        expect((await items.getById(id))?.contextId, home.id);
      }
    });

    test('restoring a backup from before the merge keeps one context',
        () async {
      await listHomeTwice();
      final snapshot = await backup.export();
      await mergeDuplicateContexts(db);
      expect((await contexts.all()).map((c) => c.id), ['c1', 'c2']);

      await backup.import(snapshot);

      expect((await contexts.all()).map((c) => c.id), ['c1', 'c2']);
      for (final id in ['i1', 'i2', 'i3']) {
        expect((await items.getById(id))?.contextId, 'c1');
      }
    });
  });

  group('a project\'s default context (format v14)', () {
    final now = DateTime(2026, 5, 13);
    late ProjectRepository projects;
    late ContextRepository contexts;

    Project project(String? defaultContextId) => Project(
      id: 'p',
      title: 'Paint the hallway',
      status: ProjectStatus.active,
      defaultContextId: defaultContextId,
      createdAt: now,
      updatedAt: now,
    );
    Future<String?> restored() async =>
        (await projects.getById('p'))!.defaultContextId;

    setUp(() async {
      projects = ProjectRepository(db);
      contexts = ContextRepository(db);
      await contexts.upsert(
        const GtdContext(id: 'c', name: '@errands', icon: 'label', color: 1),
      );
      await projects.upsert(project('c'));
    });

    test('round-trips, and follows its context to a fresh install\'s',
        () async {
      final snapshot = await backup.export();
      await projects.upsert(project(null));
      await backup.import(snapshot);
      expect(await restored(), 'c');

      await projects.delete('p');
      await contexts.delete('c');
      await contexts.upsert(
        const GtdContext(id: 'seed', name: '@Errands', icon: 'x', color: 2),
      );
      await backup.import(snapshot);
      expect((await contexts.all()).map((c) => c.id), ['seed']);
      expect(await restored(), 'seed');
    });

    test('follows the survivor when the restore merges duplicates', () async {
      await contexts.upsert(
        const GtdContext(id: 'copy', name: '@errands', icon: 'x', color: 2),
      );
      await projects.upsert(project('copy'));
      await ItemRepository(db, clock).upsert(
        Item(
          id: 'i',
          title: 'Buy tape',
          status: ItemStatus.nextAction,
          contextId: 'c',
          createdAt: now,
          updatedAt: now,
        ),
      );
      final snapshot = await backup.export();
      await backup.import(snapshot);
      expect((await contexts.all()).map((c) => c.id), ['c']);
      expect(await restored(), 'c');
    });

    test('an older backup keeps this device\'s; a missing context is none',
        () async {
      final snapshot = await backup.export();
      final row = (snapshot['projects']! as List).single as Map;
      final legacy = {
        ...snapshot,
        'version': 13,
        'projects': [
          Map<String, Object?>.from(row)..remove('defaultContextId'),
        ],
      };
      await backup.import(legacy);
      expect(await restored(), 'c');
      await projects.delete('p');
      await backup.import(legacy);
      expect(await restored(), isNull);

      await backup.import({
        ...snapshot,
        'projects': [
          {...row.cast<String, Object?>(), 'defaultContextId': 'gone'},
        ],
      });
      expect(await restored(), isNull);
    });
  });

  test('round-trips Today focus and project review (format v7)', () async {
    final items = ItemRepository(db, clock);
    final projects = ProjectRepository(db);
    final now = DateTime(2026, 5, 14);
    final focusedAt = DateTime(2026, 5, 14, 8, 30);
    final reviewedAt = DateTime(2026, 5, 10, 18);
    await projects.upsert(Project(
      id: 'p1',
      title: 'Demo',
      status: ProjectStatus.active,
      createdAt: now,
      updatedAt: now,
    ));
    await projects.markReviewed('p1', reviewedAt);
    await items.upsert(Item(
      id: 'i1',
      title: 'Call Bob',
      status: ItemStatus.nextAction,
      createdAt: now,
      updatedAt: now,
    ));
    await items.setFocusedAt({'i1': focusedAt});

    final snapshot = await backup.export();
    expect(snapshot['version'], BackupService.formatVersion);
    await items.delete('i1');
    await projects.delete('p1');
    await backup.import(snapshot);

    expect((await items.getById('i1'))!.focusedAt, focusedAt);
    expect((await projects.getById('p1'))!.lastReviewedAt, reviewedAt);
  });

  test('round-trips the manual Today order; a backup without it '
      'restores Today as starred', () async {
    final items = ItemRepository(db, clock);
    final now = DateTime(2026, 5, 14);
    for (final id in ['a', 'b']) {
      await items.upsert(Item(
        id: id,
        title: id,
        status: ItemStatus.nextAction,
        createdAt: now,
        updatedAt: now,
      ));
    }
    await items.setFocusedAt({
      'a': DateTime(2026, 5, 14, 8),
      'b': DateTime(2026, 5, 14, 9),
    });
    await items.setFocusRanks(['b', 'a']);
    Future<List<String>> today() async => [
      for (final i in await items.getFocused(since: now)) i.id,
    ];

    final snapshot = await backup.export();
    expect(snapshot['version'], greaterThanOrEqualTo(11));
    await items.delete('a');
    await items.delete('b');
    await backup.import(snapshot);
    expect((await items.getById('b'))!.focusRank, 0);
    expect(await today(), ['b', 'a']);

    for (final m in (snapshot['items'] as List).cast<Map>()) {
      m.remove('focusRank');
    }
    await items.delete('a');
    await items.delete('b');
    await backup.import(snapshot);
    expect((await items.getById('b'))!.focusRank, isNull);
    expect(await today(), ['a', 'b']);
  });

  test('round-trips who added an Item or Project (format v12); a v11 '
      'backup restores as added by the person', () async {
    final items = ItemRepository(db, clock);
    final projects = ProjectRepository(db);
    final now = DateTime(2026, 5, 14);
    await items.upsert(Item(
      id: 'a',
      title: 'Book flights',
      status: ItemStatus.inbox,
      addedBy: 'Claude Code',
      createdAt: now,
      updatedAt: now,
    ));
    await projects.upsert(Project(
      id: 'p',
      title: 'Trip',
      status: ProjectStatus.active,
      addedBy: 'Codex',
      createdAt: now,
      updatedAt: now,
    ));

    final snapshot = await backup.export();
    expect(snapshot['version'], BackupService.formatVersion);
    await items.delete('a');
    await projects.delete('p');
    await backup.import(snapshot);
    expect((await items.getById('a'))!.addedBy, 'Claude Code');
    expect((await projects.getById('p'))!.addedBy, 'Codex');

    // A v11 backup has no addedBy fields.
    snapshot['version'] = 11;
    for (final m in [
      ...(snapshot['items'] as List).cast<Map>(),
      ...(snapshot['projects'] as List).cast<Map>(),
    ]) {
      m.remove('addedBy');
    }
    await items.delete('a');
    await projects.delete('p');
    await backup.import(snapshot);
    expect((await items.getById('a'))!.addedBy, isNull);
    expect((await projects.getById('p'))!.addedBy, isNull);
  });

  test('round-trips appointments; an older backup reads as actions', () async {
    final items = ItemRepository(db, clock);
    final now = DateTime(2026, 5, 14);
    await items.upsert(Item(
      id: 'dentist',
      title: 'Dentist',
      status: ItemStatus.calendar,
      dueAt: DateTime(2026, 5, 20, 10),
      isAppointment: true,
      createdAt: now,
      updatedAt: now,
    ));

    final snapshot = await backup.export();
    await items.delete('dentist');
    await backup.import(snapshot);
    expect((await items.getById('dentist'))!.isAppointment, isTrue);

    for (final m in (snapshot['items'] as List).cast<Map>()) {
      m.remove('isAppointment');
    }
    await items.delete('dentist');
    await backup.import(snapshot);
    expect((await items.getById('dentist'))!.isAppointment, isFalse);
  });

  test('round-trips all-day items; an older backup reads as timed', () async {
    final items = ItemRepository(db, clock);
    final now = DateTime(2026, 5, 14);
    await items.upsert(Item(
      id: 'holiday',
      title: 'Holiday',
      status: ItemStatus.calendar,
      dueAt: DateTime(2026, 5, 20),
      isAllDay: true,
      createdAt: now,
      updatedAt: now,
    ));

    final snapshot = await backup.export();
    await items.delete('holiday');
    await backup.import(snapshot);
    expect((await items.getById('holiday'))!.isAllDay, isTrue);

    for (final m in (snapshot['items'] as List).cast<Map>()) {
      m.remove('isAllDay');
    }
    await items.delete('holiday');
    await backup.import(snapshot);
    expect((await items.getById('holiday'))!.isAllDay, isFalse);
  });

  test('round-trips project sequential mode (format v10)', () async {
    final projects = ProjectRepository(db);
    final now = DateTime(2026, 5, 14);
    for (final (id, sequential) in [('seq', true), ('par', false)]) {
      await projects.upsert(Project(
        id: id,
        title: id,
        status: ProjectStatus.active,
        sequential: sequential,
        createdAt: now,
        updatedAt: now,
      ));
    }

    final snapshot = await backup.export();
    expect(snapshot['version'], BackupService.formatVersion);
    await projects.delete('seq');
    await projects.delete('par');
    await backup.import(snapshot);

    expect((await projects.getById('seq'))!.sequential, isTrue);
    expect((await projects.getById('par'))!.sequential, isFalse);
  });

  test('restore clears a Project Area missing from backup and device',
      () async {
    final projects = ProjectRepository(db);
    final now = DateTime(2026, 5, 14);
    await AreaRepository(db).upsert(const Area(id: 'kept', name: 'Kept'));
    for (final (id, area) in [('p1', 'kept'), ('p2', 'ghost')]) {
      await projects.upsert(Project(
        id: id,
        title: id,
        status: ProjectStatus.active,
        areaId: area,
        createdAt: now,
        updatedAt: now,
      ));
    }
    final snapshot = await backup.export();

    await backup.import(snapshot);

    expect((await projects.getById('p1'))!.areaId, 'kept');
    expect((await projects.getById('p2'))!.areaId, isNull);
  });

  test('restores a pre-v10 backup without the field as parallel', () async {
    final projects = ProjectRepository(db);
    final now = DateTime(2026, 5, 14);
    await projects.upsert(Project(
      id: 'p1',
      title: 'Demo',
      status: ProjectStatus.active,
      sequential: true,
      createdAt: now,
      updatedAt: now,
    ));
    final snapshot = await backup.export();
    snapshot['version'] = 9;
    for (final m in (snapshot['projects'] as List).cast<Map>()) {
      m.remove('sequential');
    }
    await projects.delete('p1');

    await backup.import(snapshot);

    expect((await projects.getById('p1'))!.sequential, isFalse);
  });

  group('project sections (format v11)', () {
    late ProjectRepository projects;
    late ProjectSectionRepository sections;
    final now = DateTime(2026, 5, 14);
    Item action(String id, {String? sectionId}) => Item(
      id: id,
      title: id,
      status: ItemStatus.nextAction,
      projectId: 'p',
      sectionId: sectionId,
      createdAt: now,
      updatedAt: now,
    );

    setUp(() async {
      projects = ProjectRepository(db);
      sections = ProjectSectionRepository(db);
      await projects.upsert(Project(
        id: 'p',
        title: 'Room',
        status: ProjectStatus.active,
        sequential: true,
        createdAt: now,
        updatedAt: now,
      ));
      await sections.create('p', 'Paint', id: 's1');
      await sections.create('p', 'Shelves', id: 's2');
      await backup.items.upsert(action('a', sectionId: 's2'));
      await backup.items.upsert(action('b'));
    });

    test('v15 restores both project and section execution settings', () async {
      await projects.setMode('p', ProjectMode.phases, now);
      await sections.setOneAtATime('s2', true);
      final snapshot = await backup.export();
      await projects.setSequential('p', false, now);
      await sections.setOneAtATime('s2', false);
      await backup.import(snapshot);
      expect((await projects.getById('p'))!.mode, ProjectMode.phases);
      expect((await sections.getForProject('p')).map((s) => s.oneAtATime), [false, true]);
    });

    test('round-trip sections and Item sections', () async {
      final snapshot = await backup.export();
      expect(snapshot['version'], greaterThanOrEqualTo(11));
      await projects.delete('p');
      await backup.items.delete('a');
      await backup.items.delete('b');

      await backup.import(snapshot);

      expect(
        [for (final s in await sections.getForProject('p')) (s.id, s.title)],
        [('s1', 'Paint'), ('s2', 'Shelves')],
      );
      expect((await backup.items.getById('a'))!.sectionId, 's2');
      expect((await backup.items.getById('b'))!.sectionId, isNull);
    });

    test('an older backup restores with no new sections', () async {
      final snapshot = await backup.export();
      snapshot['version'] = 10;
      snapshot.remove('projectSections');
      for (final m in (snapshot['items'] as List).cast<Map>()) {
        m.remove('sectionId');
      }
      await projects.delete('p');
      await backup.items.delete('a');

      await backup.import(snapshot);

      expect(await sections.all(), isEmpty);
      expect((await backup.items.getById('a'))!.sectionId, isNull);
    });

    test('an older backup keeps this device\'s section in place', () async {
      final snapshot = await backup.export();
      snapshot.remove('projectSections');
      for (final m in (snapshot['items'] as List).cast<Map>()) {
        m.remove('sectionId');
      }

      await backup.import(snapshot);

      expect((await backup.items.getById('a'))!.sectionId, 's2');
    });

    test('rejects an Item in a section of another Project', () async {
      final snapshot = await backup.export();
      final items = (snapshot['items'] as List).cast<Map>();
      items.firstWhere((m) => m['id'] == 'a')['projectId'] = null;
      expect(() => validateBackup(snapshot), throwsFormatException);

      final orphan = await backup.export();
      (orphan['projectSections'] as List).cast<Map>().first['projectId'] =
          'missing';
      expect(() => validateBackup(orphan), throwsFormatException);
    });

    test('rejects a format newer than this app knows', () async {
      final snapshot = await backup.export();
      snapshot['version'] = BackupService.formatVersion + 1;
      expect(() => validateBackup(snapshot), throwsFormatException);
    });
  });

  test('section backups round-trip and older imports preserve filing', () async {
    final library = ReferenceSectionRepository(db);
    final now = clock.now();
    await backup.items.upsert(Item(
      id: 'r',
      title: 'Music',
      status: ItemStatus.reference,
      createdAt: now,
      updatedAt: now,
    ));
    await library.create(' Songs ');
    await library.create('songs');
    await library.create('Books');
    await library.file('r', 'books');
    await expectLater(
      library.moveWithUndo(['r', 'missing'], newName: 'Draft'),
      throwsA(isA<Exception>()),
    );
    expect(await library.watchFilings().first, {'r': 'books'});
    expect((await library.watchSections().first).containsKey('draft'), isFalse);
    await library.rename('songs', 'Songss');
    await library.file('r', 'songss');
    await library.rename('songss', 'Songs');
    final snapshot = await backup.export();
    await db.delete(db.referenceSections).go();
    await backup.import(snapshot);
    expect(await library.watchSections().first, {'songs': 'Songs', 'books': 'Books'});
    expect(await library.watchFilings().first, {'r': 'songs'});
    final legacy = Map<String, Object?>.from(snapshot)
      ..remove('referenceSections')
      ..['version'] = 8;
    final row = Map<String, Object?>.from(
      (snapshot['items']! as List).single as Map,
    )..remove('referenceSectionId');
    legacy['items'] = [row];
    await backup.import(legacy);
    expect(await library.watchFilings().first, {'r': 'songs'});
    row['referenceSectionId'] = null;
    await backup.import(legacy);
    expect(await library.watchFilings().first, isEmpty);
  });

  test('Someday sections round-trip apart from Reference\'s, and older '
      'backups keep this device\'s filings', () async {
    final someday = SomedaySectionRepository(db);
    final reference = ReferenceSectionRepository(db);
    final now = clock.now();
    for (final (id, status) in [
      ('s', ItemStatus.someday),
      ('t', ItemStatus.someday),
      ('r', ItemStatus.reference),
    ]) {
      await backup.items.upsert(Item(
        id: id,
        title: id,
        status: status,
        createdAt: now,
        updatedAt: now,
      ));
    }
    await someday.create('Books');
    await someday.create('Travel');
    await reference.create('Books');
    await someday.file('s', 'books');
    await reference.file('r', 'books');

    final snapshot = await backup.export();
    expect(snapshot['version'], BackupService.formatVersion);
    expect(snapshot['somedaySections'], [
      {'id': 'books', 'name': 'Books'},
      {'id': 'travel', 'name': 'Travel'},
    ]);
    await db.delete(db.somedaySections).go();
    await db.delete(db.referenceSections).go();
    await backup.import(snapshot);
    expect(await someday.watchSections().first,
        {'books': 'Books', 'travel': 'Travel'});
    expect(await someday.watchFilings().first, {'s': 'books'});
    expect(await reference.watchFilings().first, {'r': 'books'});
    final preview = await ImportBackup(backup: backup)
        .inspect(jsonEncode(snapshot));
    expect(
      (preview as Ok<BackupPreview, BackupImportError>).value.somedaySections,
      2,
    );

    // A v12 backup knows no Someday sections: filings on this device stay.
    final legacy = Map<String, Object?>.from(snapshot)
      ..remove('somedaySections')
      ..['version'] = 12;
    legacy['items'] = [
      for (final row in (snapshot['items']! as List).cast<Map>())
        Map<String, Object?>.from(row)..remove('somedaySectionId'),
    ];
    await backup.import(legacy);
    expect(await someday.watchFilings().first, {'s': 'books'});

    // A v13 row in no section takes the item out of its section.
    (snapshot['items']! as List).cast<Map>().firstWhere(
      (row) => row['id'] == 's',
    )['somedaySectionId'] = null;
    await backup.import(snapshot);
    expect(await someday.watchFilings().first, isEmpty);

    // A filing must name a section in the backup.
    (snapshot['items']! as List).cast<Map>().firstWhere(
      (row) => row['id'] == 's',
    )['somedaySectionId'] = 'missing';
    expect(() => validateBackup(snapshot), throwsFormatException);
  });

  group('tags (format v8)', () {
    late ItemRepository items;
    late TagRepository tags;
    final now = DateTime(2026, 5, 14);

    setUp(() async {
      items = ItemRepository(db, clock);
      tags = TagRepository(db);
      for (final id in ['i1', 'i2']) {
        await items.upsert(Item(
          id: id,
          title: id,
          status: ItemStatus.nextAction,
          createdAt: now,
          updatedAt: now,
        ));
      }
      await tags.upsertAll(const [
        Tag(id: 't1', name: 'Alice', isPerson: true),
        Tag(id: 't2', name: 'Kitchen'),
      ], createdAt: now);
      await tags.replaceItemTags({
        'i1': ['t1', 't2'],
      });
    });

    test('round-trips tags, people, and item links', () async {
      final snapshot = await backup.export();
      expect(snapshot['version'], BackupService.formatVersion);
      await items.deleteAll(['i1', 'i2']);
      await tags.delete('t1');
      await tags.delete('t2');

      await backup.import(snapshot);

      expect(await tags.all(), const [
        Tag(id: 't1', name: 'Alice', isPerson: true),
        Tag(id: 't2', name: 'Kitchen'),
      ]);
      expect((await tags.tagIdsFor('i1')).toSet(), {'t1', 't2'});
      expect(await tags.tagIdsFor('i2'), isEmpty);
    });

    test('a tag with a local name merges instead of duplicating', () async {
      final snapshot = await backup.export();
      for (final m in (snapshot['tags'] as List).cast<Map>()) {
        m['id'] = 'other-${m['id']}';
      }
      for (final m in (snapshot['items'] as List).cast<Map>()) {
        m['tagIds'] = [for (final id in m['tagIds'] as List) 'other-$id'];
      }
      await tags.replaceItemTags({'i1': []});

      await backup.import(snapshot);

      expect((await tags.all()).map((t) => t.id), ['t1', 't2']);
      expect((await tags.tagIdsFor('i1')).toSet(), {'t1', 't2'});
    });

    test('a backup that renamed a tag and reused its name restores both',
        () async {
      // In the backup: Kitchen was renamed Workshop, then a new Kitchen made.
      await tags.upsertAll(const [
        Tag(id: 't2', name: 'Workshop'),
        Tag(id: 't3', name: 'Kitchen'),
      ], createdAt: now);
      await tags.replaceItemTags({
        'i2': ['t3'],
      });
      final snapshot = await backup.export();
      // This device still has the old name and no new tag.
      await tags.delete('t3');
      await tags.upsertAll(const [Tag(id: 't2', name: 'Kitchen')],
          createdAt: now);

      await backup.import(snapshot);

      expect(await tags.all(), unorderedEquals(const [
        Tag(id: 't1', name: 'Alice', isPerson: true),
        Tag(id: 't2', name: 'Workshop'),
        Tag(id: 't3', name: 'Kitchen'),
      ]));
      expect((await tags.tagIdsFor('i1')).toSet(), {'t1', 't2'});
      expect(await tags.tagIdsFor('i2'), ['t3']);
    });

    test('a backup that swapped two tag names restores the swap', () async {
      await tags.upsertAll(const [
        Tag(id: 't1', name: 'Kitchen', isPerson: true),
        Tag(id: 't2', name: 'Alice'),
      ], createdAt: now);
      final snapshot = await backup.export();
      await tags.upsertAll(const [
        Tag(id: 't1', name: 'Alice', isPerson: true),
        Tag(id: 't2', name: 'Kitchen'),
      ], createdAt: now);

      await backup.import(snapshot);

      expect(await tags.all(), unorderedEquals(const [
        Tag(id: 't1', name: 'Kitchen', isPerson: true),
        Tag(id: 't2', name: 'Alice'),
      ]));
      expect((await tags.tagIdsFor('i1')).toSet(), {'t1', 't2'});
    });

    test('a v7 backup imports and leaves current tags alone', () async {
      final snapshot = await backup.export();
      snapshot['version'] = 7;
      snapshot.remove('tags');
      for (final m in (snapshot['items'] as List).cast<Map>()) {
        m.remove('tagIds');
      }

      await backup.import(snapshot);

      expect(await tags.all(), hasLength(2));
      expect((await tags.tagIdsFor('i1')).toSet(), {'t1', 't2'});
    });

    test('an item linked to a tag not in the backup is rejected', () async {
      final snapshot = await backup.export();
      (snapshot['tags'] as List).removeWhere((m) => (m as Map)['id'] == 't2');
      await items.deleteAll(['i1', 'i2']);

      await expectLater(backup.import(snapshot), throwsFormatException);
      expect(await items.getById('i1'), isNull);
    });
  });

  test('imports a v6 backup without focus or review fields', () async {
    final items = ItemRepository(db, clock);
    final projects = ProjectRepository(db);
    final now = DateTime(2026, 5, 14);
    await projects.upsert(Project(
      id: 'p1',
      title: 'Demo',
      status: ProjectStatus.active,
      createdAt: now,
      updatedAt: now,
    ));
    await items.upsert(Item(
      id: 'i1',
      title: 'Call Bob',
      status: ItemStatus.nextAction,
      createdAt: now,
      updatedAt: now,
    ));
    final snapshot = await backup.export();
    snapshot['version'] = 6;
    for (final m in (snapshot['items'] as List).cast<Map>()) {
      m.remove('focusedAt');
    }
    for (final m in (snapshot['projects'] as List).cast<Map>()) {
      m.remove('lastReviewedAt');
    }
    await items.delete('i1');
    await projects.delete('p1');

    await backup.import(snapshot);

    expect((await items.getById('i1'))!.focusedAt, isNull);
    expect((await projects.getById('p1'))!.lastReviewedAt, isNull);
    expect((await items.getById('i1'))!.title, 'Call Bob');
  });

  test('imports a legacy backup with no projectSortOrder field as 0',
      () async {
    final items = ItemRepository(db, clock);
    final now = DateTime(2026, 5, 14);
    await items.upsert(Item(
      id: 'i1',
      title: 'Old item',
      status: ItemStatus.nextAction,
      projectId: 'p1',
      projectSortOrder: 7,
      createdAt: now,
      updatedAt: now,
    ));
    final snapshot = await backup.export();
    // Simulate a pre-v9 backup: strip the new key from every item map.
    for (final m in (snapshot['items'] as List).cast<Map>()) {
      m.remove('projectSortOrder');
    }
    await items.delete('i1');

    await backup.import(snapshot);

    expect((await items.getById('i1'))!.projectSortOrder, 0);
  });

  test('round-trips recurrence end conditions (format v3)', () async {
    final items = ItemRepository(db, clock);
    final now = DateTime(2026, 5, 14);
    await items.upsert(Item(
      id: 'r1',
      title: 'Pay rent',
      status: ItemStatus.nextAction,
      createdAt: now,
      updatedAt: now,
      dueAt: now,
      recurrence: Recurrence.monthly,
      recurrenceInterval: 2,
      recurrenceUntil: DateTime(2026, 12, 31),
      recurrenceCount: 6,
      recurrenceDoneCount: 2,
    ));

    final snapshot = await backup.export();
    expect(snapshot['version'], BackupService.formatVersion);

    await items.delete('r1');
    await backup.import(snapshot);

    final restored = await items.getById('r1');
    expect(restored?.recurrence, Recurrence.monthly);
    expect(restored?.recurrenceInterval, 2);
    expect(restored?.recurrenceUntil, DateTime(2026, 12, 31));
    expect(restored?.recurrenceCount, 6);
    expect(restored?.recurrenceDoneCount, 2);
  });

  test('round-trips completed items so backup preserves history', () async {
    final items = ItemRepository(db, clock);
    final now = DateTime(2026, 5, 14, 9);
    final completedAt = DateTime(2026, 5, 15, 17);
    await items.upsert(
      Item(
        id: 'done-1',
        title: 'Ship release',
        status: ItemStatus.done,
        previousStatus: ItemStatus.nextAction,
        completedAt: completedAt,
        createdAt: now,
        updatedAt: completedAt,
      ),
    );

    final snapshot = await backup.export();
    final exportedItems = (snapshot['items'] as List).cast<Map>();
    expect(exportedItems.map((m) => m['id']), contains('done-1'));

    await items.delete('done-1');
    await backup.import(snapshot);

    final restored = await items.getById('done-1');
    expect(restored?.status, ItemStatus.done);
    expect(restored?.completedAt, completedAt);
    expect(restored?.previousStatus, ItemStatus.nextAction);
  });

  test('round-trips structured recurrence qualifiers (format v4)', () async {
    final items = ItemRepository(db, clock);
    final now = DateTime(2026, 5, 14);
    await items.upsert(Item(
      id: 's1',
      title: 'Team sync',
      status: ItemStatus.nextAction,
      createdAt: now,
      updatedAt: now,
      recurrence: Recurrence.weekly,
      recurrenceByWeekdays: const [1, 3, 5],
    ));
    await items.upsert(Item(
      id: 's2',
      title: 'Pay invoice',
      status: ItemStatus.nextAction,
      createdAt: now,
      updatedAt: now,
      recurrence: Recurrence.monthly,
      recurrenceMonthlyWeek: -1,
      recurrenceMonthlyWeekday: DateTime.friday,
    ));

    final snapshot = await backup.export();
    expect(snapshot['version'], BackupService.formatVersion);

    await items.delete('s1');
    await items.delete('s2');
    await backup.import(snapshot);

    final s1 = await items.getById('s1');
    expect(s1?.recurrenceByWeekdays, const [1, 3, 5]);
    expect(s1?.recurrenceRule?.byWeekdays, {1, 3, 5});
    final s2 = await items.getById('s2');
    expect(s2?.recurrenceMonthlyWeek, -1);
    expect(s2?.recurrenceMonthlyWeekday, DateTime.friday);
    expect(s2?.recurrenceRule?.monthlyMode, MonthlyMode.nthWeekday);
  });

  test('round-trips a month-end series day in the monthly-weekday field',
      () async {
    final items = ItemRepository(db, clock);
    final now = DateTime(2027, 2, 28);
    await items.upsert(Item(
      id: 'rent',
      title: 'Rent',
      status: ItemStatus.calendar,
      createdAt: now,
      updatedAt: now,
      dueAt: now,
      recurrence: Recurrence.monthly,
      recurrenceMonthDay: 31,
    ));

    final snapshot = await backup.export();
    final row = (snapshot['items']! as List)
        .cast<Map<String, Object?>>()
        .singleWhere((m) => m['id'] == 'rent');
    // The value an older version reads as a plain day-of-month rule.
    expect(row['recurrenceMonthlyWeek'], isNull);
    expect(row['recurrenceMonthlyWeekday'], 3);
    expect(row.containsKey('recurrenceMonthDay'), isFalse);

    await items.delete('rent');
    await backup.import(snapshot);
    final restored = (await items.getById('rent'))!;
    expect(restored.recurrenceMonthDay, 31);
    expect(restored.recurrenceMonthlyWeekday, isNull);
    expect(restored.recurrenceRule!.nextAfter(now), DateTime(2027, 3, 31));

    // A backup from before the month day restores as before.
    row['recurrenceMonthlyWeekday'] = null;
    await items.delete('rent');
    await backup.import(snapshot);
    expect((await items.getById('rent'))!.recurrenceMonthDay, isNull);
  });

  test('imports a pre-v3 backup with no end-condition fields', () async {
    final items = ItemRepository(db, clock);
    // Simulate an old (v2) export: recurrence present, end fields absent.
    final legacy = {
      'version': 2,
      'contexts': <Object?>[],
      'areas': <Object?>[],
      'projects': <Object?>[],
      'items': [
        {
          'id': 'old1',
          'title': 'Legacy weekly',
          'status': 'nextAction',
          'createdAt': '2026-05-14T00:00:00.000',
          'updatedAt': '2026-05-14T00:00:00.000',
          'recurrence': 'weekly',
          'recurrenceInterval': 1,
        },
      ],
    };

    await backup.import(legacy);

    final restored = await items.getById('old1');
    expect(restored?.recurrence, Recurrence.weekly);
    expect(restored?.recurrenceUntil, isNull);
    expect(restored?.recurrenceCount, isNull);
    expect(restored?.recurrenceDoneCount, 0);
  });
}
