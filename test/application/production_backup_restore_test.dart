import 'dart:convert';
import 'dart:io';

import 'package:cleartray/application/backup_service.dart';
import 'package:cleartray/application/import_backup.dart';
import 'package:cleartray/application/restore_item_reminders.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/attachment_repository.dart';
import 'package:cleartray/data/repositories/calendar_mirror_repository.dart';
import 'package:cleartray/data/repositories/checklist_repository.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/review_repository.dart';
import 'package:cleartray/data/repositories/tag_repository.dart';
import 'package:cleartray/infrastructure/device_backup_files.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  test(
    'a build 69 backup restores to a fresh database and re-exports',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'build69_restore_',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/cleartray.sqlite');
      final clock = FakeClock(DateTime(2026, 12, 19, 10));
      final ids = FixedIdGenerator();
      final files = DeviceBackupFiles(
        ids: ids,
        documentsDirectory: () async => directory,
      );
      final scheduler = FakeNotificationScheduler();
      AppDatabase open() =>
          AppDatabase.forTesting(NativeDatabase.createInBackground(file));
      BackupService backup(AppDatabase db) => BackupService(
        database: db,
        items: ItemRepository(db, clock),
        projects: ProjectRepository(db),
        contexts: ContextRepository(db),
        areas: AreaRepository(db),
        attachments: AttachmentRepository(db, clock, ids),
        reviews: ReviewRepository(db),
        tags: TagRepository(db),
        checklists: ChecklistRepository(db, FixedIdGenerator()),
        files: files,
        clock: clock,
      );

      final source = await File(
        'test/fixtures/backup/v11_build69.json',
      ).readAsString();
      final expected = jsonDecode(source) as Map<String, dynamic>;
      expect(expected.remove('version'), 11);
      expected.remove('exportedAt');

      final target = open();
      try {
        final importer = ImportBackup(
          backup: backup(target),
          reconcileReminders: RestoreItemReminders(
            items: ItemRepository(target, clock),
            scheduler: scheduler,
            clock: clock,
            leadTimeMinutes: 30,
            deferSurfaceMinutes: 9 * 60,
          ).call,
        );
        final preview = await importer.inspect(source);
        expect(preview.isOk, isTrue, reason: '${preview.errorOrNull}');
        expect(preview.valueOrNull?.items, 7);
        expect(preview.valueOrNull?.attachments, 2);
        expect(preview.valueOrNull?.reviews, 2);
        expect(preview.valueOrNull?.referenceSections, 1);
        final restored = await importer(source);
        expect(restored.valueOrNull, 19, reason: '${restored.errorOrNull}');
      } finally {
        await target.close();
      }

      expect(
        {for (final request in scheduler.scheduled) request.id: request.at},
        {
          notificationIdFor('prepare-route', 2): DateTime(2026, 12, 20, 9, 37),
          notificationIdFor('check-in', 1): DateTime(2026, 12, 21, 14, 30),
          notificationIdFor('check-in', 3): DateTime(2026, 12, 21, 14),
          notificationIdFor('closure', 1): DateTime(2026, 12, 22, 9),
        },
      );

      final reopened = open();
      addTearDown(reopened.close);
      expect(await CalendarMirrorRepository(reopened).all(), isEmpty);
      final items = ItemRepository(reopened, clock);
      expect((await items.getById('check-in'))?.calendarEventId, isNull);
      expect(await items.getById('trash-draft'), isNull);
      expect(
        await reopened.select(reopened.inboxWidgetReceipts).get(),
        isEmpty,
      );
      expect(await reopened.select(reopened.importBatches).get(), isEmpty);

      final actual =
          jsonDecode(await backup(reopened).exportJson())
              as Map<String, dynamic>;
      expect(actual.remove('version'), BackupService.formatVersion);
      actual.remove('exportedAt');
      expect(actual.remove('somedaySections'), isEmpty);
      for (final project in actual['projects'] as List) {
        expect((project as Map).remove('addedBy'), isNull);
        expect(project.remove('defaultContextId'), isNull);
        expect(project.remove('phased'), isFalse);
      }
      // Phases (v15) are off in a project from an older backup.
      for (final section in actual['projectSections'] as List) {
        expect((section as Map).remove('oneAtATime'), isFalse);
      }
      for (final item in actual['items'] as List) {
        final row = item as Map;
        expect(row.remove('checklist'), isEmpty);
        expect(row.remove('addedBy'), isNull);
        expect(row.remove('focusRank'), isNull);
        expect(row.remove('somedaySectionId'), isNull);
      }
      // Format 16 (ADR 0032): a date is its day, a moment its UTC instant.
      // Build 69 wrote both as local time, a date as midnight.
      for (final item in expected['items'] as List) {
        final row = item as Map;
        final allDay = row['status'] == 'calendar' && row['isAllDay'] == true;
        final timed = row['status'] == 'calendar' && !allDay;
        row['dueAt'] = _format16(row['dueAt'], midnightIsDate: !timed);
        row['deferUntil'] = _format16(row['deferUntil']);
        row['recurrenceUntil'] = _format16(row['recurrenceUntil']);
      }
      for (final project in expected['projects'] as List) {
        (project as Map)['dueAt'] = _format16(project['dueAt']);
      }
      for (final section in expected.keys) {
        expect(
          actual[section],
          unorderedEquals(expected[section] as List),
          reason: 'portable $section',
        );
      }
    },
  );
}

String? _format16(Object? local, {bool midnightIsDate = true}) {
  if (local == null) return null;
  final text = local as String;
  return midnightIsDate && text.endsWith('T00:00:00.000')
      ? text.substring(0, 10)
      : DateTime.parse(text).toUtc().toIso8601String();
}
