import 'package:cleartray/application/backup_service.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/attachment_repository.dart';
import 'package:cleartray/data/repositories/checklist_repository.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/review_repository.dart';
import 'package:cleartray/data/repositories/tag_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/backup_files_fake.dart';

// Backup format 16 (ADR 0032): a date is its day, a moment its UTC instant,
// so a restore in another zone keeps both. Older formats read as before.

void main() {
  late AppDatabase db;
  late BackupService backup;
  late ItemRepository items;
  late ProjectRepository projects;
  final now = DateTime(2026, 5, 1, 9);
  final may10 = DateTime(2026, 5, 10);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final clock = FakeClock(now);
    items = ItemRepository(db, clock);
    projects = ProjectRepository(db);
    backup = BackupService(
      database: db,
      attachments: AttachmentRepository(db, clock, FixedIdGenerator([])),
      reviews: ReviewRepository(db),
      files: MemoryBackupFiles(),
      items: items,
      projects: projects,
      contexts: ContextRepository(db),
      tags: TagRepository(db),
      checklists: ChecklistRepository(db, FixedIdGenerator()),
      areas: AreaRepository(db),
      clock: clock,
    );
  });
  tearDown(() => db.close());

  Item item(
    String id,
    ItemStatus status, {
    DateTime? dueAt,
    DateTime? deferUntil,
    bool isAllDay = false,
    DateTime? until,
  }) => Item(
    id: id,
    title: id,
    status: status,
    dueAt: dueAt,
    deferUntil: deferUntil,
    isAllDay: isAllDay,
    recurrence: until == null ? null : Recurrence.weekly,
    recurrenceUntil: until,
    createdAt: now,
    updatedAt: now,
  );

  Map<String, Object?> rowOf(Map<String, Object?> snapshot, String id) =>
      (snapshot['items']! as List)
          .cast<Map<String, Object?>>()
          .singleWhere((m) => m['id'] == id);

  Future<void> seed() async {
    await items.upsert(
      item('all-day', ItemStatus.calendar, dueAt: may10, isAllDay: true),
    );
    await items.upsert(
      item(
        'dates',
        ItemStatus.nextAction,
        dueAt: may10,
        deferUntil: DateTime(2026, 5, 8),
        until: DateTime(2026, 6, 30),
      ),
    );
    await items.upsert(
      item('timed', ItemStatus.calendar, dueAt: DateTime(2026, 5, 10, 15)),
    );
    // A moment that falls on midnight here, saved elsewhere.
    await items.upsert(
      item('midnight-moment', ItemStatus.nextAction, dueAt: may10),
    );
    await db.customUpdate(
      "UPDATE items SET due_date = NULL WHERE id = 'midnight-moment'",
    );
    await projects.upsert(
      Project(
        id: 'p',
        title: 'Move',
        status: ProjectStatus.active,
        dueAt: may10,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  test('writes a date as its day and a moment as its UTC instant', () async {
    await seed();
    final snapshot = await backup.export();
    expect(snapshot['version'], BackupService.formatVersion);
    expect(rowOf(snapshot, 'all-day')['dueAt'], '2026-05-10');
    final dates = rowOf(snapshot, 'dates');
    expect(
      [dates['dueAt'], dates['deferUntil'], dates['recurrenceUntil']],
      ['2026-05-10', '2026-05-08', '2026-06-30'],
    );
    expect(
      rowOf(snapshot, 'timed')['dueAt'],
      DateTime(2026, 5, 10, 15).toUtc().toIso8601String(),
    );
    expect(
      rowOf(snapshot, 'midnight-moment')['dueAt'],
      may10.toUtc().toIso8601String(),
    );
    expect(
      (snapshot['projects']! as List).cast<Map<String, Object?>>().single['dueAt'],
      '2026-05-10',
    );
  });

  test('restores what it wrote: days on their days, moments at their '
      'instants', () async {
    await seed();
    final snapshot = await backup.export();
    await db.delete(db.items).go();
    await db.delete(db.projects).go();
    await backup.import(snapshot);

    final allDay = (await items.getById('all-day'))!;
    expect((allDay.dueAt, allDay.dueIsDate), (may10, true));
    final dates = (await items.getById('dates'))!;
    expect(
      (dates.dueAt, dates.deferUntil, dates.recurrenceUntil),
      (may10, DateTime(2026, 5, 8), DateTime(2026, 6, 30)),
    );
    expect(dates.dueIsDate && dates.deferIsDate, isTrue);
    final moment = (await items.getById('midnight-moment'))!;
    expect((moment.dueAt, moment.dueIsDate), (may10, false));
    final raw = await db
        .customSelect(
          'SELECT due_date FROM items WHERE id = ?',
          variables: const [Variable<String>('midnight-moment')],
        )
        .getSingle();
    expect(raw.data['due_date'], isNull);
    expect((await projects.getById('p'))!.dueAt, may10);
  });

  test('a backup made in another zone keeps its days and its moments',
      () async {
    await seed();
    final snapshot = await backup.export();
    // As written in Singapore: the same days, and 3 pm there.
    rowOf(snapshot, 'timed')['dueAt'] = '2026-05-10T07:00:00.000Z';
    await db.delete(db.items).go();
    await backup.import(snapshot);
    expect((await items.getById('all-day'))!.dueAt, may10);
    expect(
      (await items.getById('timed'))!.dueAt,
      DateTime.utc(2026, 5, 10, 7).toLocal(),
    );
  });

  test('a format 15 backup reads as before: local wall-clock time, midnight '
      'a date', () async {
    await seed();
    final snapshot = await backup.export();
    snapshot['version'] = 15;
    rowOf(snapshot, 'all-day')['dueAt'] = '2026-05-10T00:00:00.000';
    final dates = rowOf(snapshot, 'dates')
      ..['dueAt'] = '2026-05-10T00:00:00.000'
      ..['deferUntil'] = '2026-05-08T00:00:00.000'
      ..['recurrenceUntil'] = '2026-06-30T00:00:00.000';
    expect(dates['id'], 'dates');
    rowOf(snapshot, 'timed')['dueAt'] = '2026-05-10T15:00:00.000';
    rowOf(snapshot, 'midnight-moment')['dueAt'] = '2026-05-10T00:00:00.000';
    await db.delete(db.items).go();
    await backup.import(snapshot);

    expect((await items.getById('all-day'))!.dueAt, may10);
    final restored = (await items.getById('dates'))!;
    expect(restored.dueIsDate && restored.deferIsDate, isTrue);
    expect(restored.recurrenceUntil, DateTime(2026, 6, 30));
    expect((await items.getById('timed'))!.dueAt, DateTime(2026, 5, 10, 15));
    // Format 15 could not say: midnight is a date, as the app read it then.
    expect((await items.getById('midnight-moment'))!.dueIsDate, isTrue);
  });

  test('a newer format is refused', () async {
    await seed();
    final snapshot = await backup.export();
    snapshot['version'] = BackupService.formatVersion + 1;
    await expectLater(backup.import(snapshot), throwsFormatException);
  });
}
