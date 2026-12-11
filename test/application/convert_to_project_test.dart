import 'package:cleartray/application/convert_to_project.dart';
import 'package:cleartray/application/save_item.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/attachment_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/tag_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/project_movement.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

class _FailingItems extends ItemRepository {
  _FailingItems(super.db, super.clock);

  @override
  Future<void> upsert(Item item) async => throw StateError('disk full');
}

class _UnavailableNotifications extends FakeNotificationScheduler {
  @override
  Future<void> cancel(int id) async => throw StateError('unavailable');
}

void main() {
  late AppDatabase db;
  late ItemRepository items;
  late ProjectRepository projects;
  late FakeNotificationScheduler scheduler;
  late FakeClock clock;
  late FixedIdGenerator ids;
  late ConvertToProject convertToProject;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    clock = FakeClock(DateTime(2026, 5, 14, 12));
    ids = FixedIdGenerator(['proj-1', 'proj-2']);
    items = ItemRepository(db, clock);
    projects = ProjectRepository(db);
    scheduler = FakeNotificationScheduler();
    convertToProject = ConvertToProject(
      database: db,
      projects: projects,
      items: items,
      saveItem: SaveItem(items: items, scheduler: scheduler, clock: clock),
      clock: clock,
      ids: ids,
    );
  });

  tearDown(() async => db.close());

  Item captured() => Item(
    id: 'i1',
    title: 'Plan offsite',
    notes: 'Everyone aligned and booked',
    status: ItemStatus.inbox,
    createdAt: DateTime(2026, 5, 14, 10),
    updatedAt: DateTime(2026, 5, 14, 10),
  );

  test('reminder cleanup failure still returns the committed project', () async {
    await items.upsert(captured());
    final convert = ConvertToProject(
      database: db,
      projects: projects,
      items: items,
      saveItem: SaveItem(
        items: items,
        scheduler: _UnavailableNotifications(),
        clock: clock,
      ),
      clock: clock,
      ids: ids,
    );

    final project = await convert('i1');

    expect((await projects.watchAll().first).single.id, project.id);
    expect((await items.getById('i1'))!.projectId, project.id);
  });

  test(
    'creates a stalled Project carrying the captured outcome and due date',
    () async {
      final dueAt = DateTime(2026, 5, 20, 9);
      await items.upsert(captured().copyWith(dueAt: dueAt));
      // The capture's dated alarms, armed when it was saved.
      for (final salt in [1, 2, 3]) {
        scheduler.pending[notificationIdFor('i1', salt)] = null;
      }

      final project = await convertToProject('i1');

      expect(project.id, 'proj-1');
      expect(project.title, 'Plan offsite');
      expect(project.outcome, 'Everyone aligned and booked');
      expect(project.status, ProjectStatus.active);
      expect(project.createdAt, clock.now());
      expect((await projects.getById(project.id))!.dueAt, dueAt);

      final capture = (await items.getById('i1'))!;
      expect(capture.status, ItemStatus.project);
      expect(capture.projectId, project.id);
      expect(capture.title, 'Plan offsite');
      expect(capture.updatedAt, clock.now());
      expect(
        projectMovement(await items.getForProject(project.id)),
        ProjectMovement.stalled,
      );
      expect(await items.watchInbox().first, isEmpty);
      expect(scheduler.scheduled, isEmpty);
      expect(scheduler.cancelled, hasLength(3));
      expect(scheduler.pending, isEmpty);
    },
  );

  for (final directArea in [null, 'Home']) {
    test(
      'preserves the effective Area on conversion (override: $directArea)',
      () async {
        final areas = AreaRepository(db);
        for (final name in ['Home', 'School']) {
          await areas.upsert(Area(id: name, name: name));
        }
        await projects.upsert(
          Project(
            id: 'source',
            title: 'School fair',
            areaId: 'School',
            status: ProjectStatus.active,
            createdAt: clock.now(),
            updatedAt: clock.now(),
          ),
        );
        await items.upsert(
          captured().copyWith(projectId: 'source', areaId: directArea),
        );

        final project = await convertToProject('i1');

        expect(project.areaId, directArea ?? 'School');
        expect((await items.getById('i1'))!.areaId, directArea);
      },
    );
  }

  test(
    'preserves capture metadata, attachment and tag even after deletion',
    () async {
      final attachments = AttachmentRepository(db, clock, ids);
      final tags = TagRepository(db);
      await items.upsert(captured().copyWith(timeEstimateMinutes: 45));
      await attachments.upsertAll([
        Attachment(
          id: 'photo',
          itemId: 'i1',
          kind: AttachmentKind.image,
          path: 'photo.jpg',
          createdAt: clock.now(),
        ),
      ]);
      await tags.upsert(
        const Tag(id: 'team', name: 'Team'),
        createdAt: clock.now(),
      );
      await tags.replaceItemTags({
        'i1': ['team'],
      });

      final project = await convertToProject('i1');

      expect((await items.getById('i1'))!.timeEstimateMinutes, 45);
      expect((await items.search('aligned')).single.id, 'i1');
      expect((await items.search('team', tagIds: ['team'])).single.id, 'i1');
      await projects.delete(project.id);
      final detached = (await items.search('offsite')).single;
      expect(detached.projectId, isNull);
      expect(detached.id, 'i1');
      expect(await tags.tagIdsFor('i1'), ['team']);
      expect((await attachments.getForItem('i1')).single.id, 'photo');
    },
  );

  test('a draft names the Project and sets or clears its due date', () async {
    await items.upsert(captured().copyWith(dueAt: DateTime(2026, 5, 20, 9)));
    final project = await convertToProject(
      'i1',
      draft: (title: 'Offsite booked', dueAt: null),
    );

    final stored = (await projects.getById(project.id))!;
    expect(stored.title, 'Offsite booked');
    expect(stored.dueAt, isNull);
    // The capture keeps its own words as the project's original capture.
    expect((await items.getById('i1'))!.title, 'Plan offsite');
  });

  test('a retry reuses the Project that already owns the capture', () async {
    await items.upsert(captured());
    final first = await convertToProject('i1');
    final retry = await convertToProject('i1');

    expect(retry.id, first.id);
    expect(await projects.watchAll().first, hasLength(1));
  });

  test(
    'a stale decision cannot move a capture already filed elsewhere',
    () async {
      await items.upsert(captured().copyWith(status: ItemStatus.reference));
      await expectLater(convertToProject('i1'), throwsStateError);
      expect(await projects.watchAll().first, isEmpty);
    },
  );

  test(
    'a failed item write rolls back the Project, leaving the Inbox intact',
    () async {
      await items.upsert(captured());
      final failing = ConvertToProject(
        database: db,
        projects: projects,
        items: items,
        saveItem: SaveItem(
          items: _FailingItems(db, clock),
          scheduler: scheduler,
          clock: clock,
        ),
        clock: clock,
        ids: ids,
      );

      await expectLater(failing('i1'), throwsStateError);

      expect(await projects.watchAll().first, isEmpty);
      expect((await items.getById('i1'))!.status, ItemStatus.inbox);
      expect(scheduler.cancelled, isEmpty);
    },
  );
}
