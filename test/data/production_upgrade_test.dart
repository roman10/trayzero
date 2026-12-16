import 'dart:io';

import 'package:cleartray/application/rearm_item_reminders.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/attachment_repository.dart';
import 'package:cleartray/data/repositories/calendar_mirror_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/infrastructure/device_backup_files.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import '../support/fakes.dart';

void main() {
  test('build 69 opens in place and preserves user and device data', () async {
    const fixtures = 'test/fixtures/migrations';
    final directory = await Directory.systemTemp.createTemp('build69_upgrade_');
    addTearDown(() => directory.delete(recursive: true));
    final file = await File(
      '$fixtures/v25.sqlite',
    ).copy(p.join(directory.path, 'cleartray.sqlite'));
    final oldFiles = Directory('$fixtures/v25_files');
    await for (final source in oldFiles.list(recursive: true)) {
      if (source is! File) continue;
      final relative = p.relative(source.path, from: oldFiles.path);
      final target = File(p.join(directory.path, relative));
      await target.parent.create(recursive: true);
      await source.copy(target.path);
    }

    final raw = sqlite3.open(file.path, mode: OpenMode.readOnly);
    addTearDown(raw.dispose);
    expect(raw.userVersion, 25);
    final legacyColumns = {
      for (final row in raw.select('''
        SELECT name FROM sqlite_master
        WHERE type = 'table' AND name NOT LIKE 'sqlite_%' ORDER BY name
      '''))
        row['name'] as String: [
          for (final column in raw.select(
            'PRAGMA table_info("${row['name']}")',
          ))
            '"${column['name']}"',
        ],
    };
    Map<String, List<Map<String, Object?>>> legacyRows() => {
      for (final entry in legacyColumns.entries)
        entry.key: [
          for (final row in raw.select(
            'SELECT ${entry.value.join(', ')} FROM "${entry.key}" ORDER BY rowid',
          ))
            Map.of(row),
        ],
    };
    final before = legacyRows();

    final upgrade = AppDatabase.forTesting(
      NativeDatabase.createInBackground(file),
    );
    try {
      await upgrade.customSelect('SELECT 1').get();
    } finally {
      await upgrade.close();
    }
    expect(raw.userVersion, upgrade.schemaVersion);
    expect(legacyRows(), before);
    expect(raw.select('PRAGMA foreign_key_check'), isEmpty);
    expect(raw.select('PRAGMA integrity_check').single.values.single, 'ok');

    final reopened = AppDatabase.forTesting(
      NativeDatabase.createInBackground(file),
    );
    addTearDown(reopened.close);
    final clock = FakeClock(DateTime.utc(2026, 12, 20, 10));
    final items = ItemRepository(reopened, clock);
    final route = (await items.search('CAFE')).single;
    expect(route.id, 'prepare-route');
    expect(route.projectId, 'garden-trip');
    expect(route.sectionId, 'itinerary');
    expect(route.areaId, 'work');
    expect(route.recurrenceByWeekdays, [DateTime.tuesday, DateTime.friday]);
    expect(route.recurrenceDoneCount, 2);
    expect(route.focusedAt?.toUtc(), DateTime.utc(2026, 12, 11, 9));
    expect(route.focusRank, isNull);
    expect(route.addedBy, isNull);
    expect(await items.trashedIds(), ['trash-draft']);
    expect(await reopened.select(reopened.somedayFilings).get(), isEmpty);
    expect(await reopened.select(reopened.syncState).get(), isEmpty);
    expect(await reopened.select(reopened.syncOutbox).get(), isEmpty);

    final appointment = (await items.getById('check-in'))!;
    expect(appointment.isAppointment, isTrue);
    expect(appointment.isAllDay, isFalse);
    expect((await items.getById('closure'))!.isAllDay, isTrue);
    expect(appointment.calendarEventId, 'tour-event');
    final mirrors = CalendarMirrorRepository(reopened);
    expect(
      (await mirrors.currentForItem(
        appointment.id,
        appointment.calendarEventId,
      ))?.calendarId,
      'personal-calendar',
    );
    expect(
      (await mirrors.all()).where((row) => !row.isCurrent).single.eventId,
      'old-tour-event',
    );

    final ids = FixedIdGenerator();
    final attachments = await AttachmentRepository(
      reopened,
      clock,
      ids,
    ).allForItems(['prepare-route', 'ref-permit']);
    final deviceFiles = DeviceBackupFiles(
      ids: ids,
      documentsDirectory: () async => directory,
    );
    expect(
      attachments.map((file) => file.kind),
      unorderedEquals([AttachmentKind.file, AttachmentKind.image]),
    );
    for (final attachment in attachments) {
      final bytes = await File(
        p.join(oldFiles.path, attachment.path),
      ).readAsBytes();
      expect(await deviceFiles.readAttachment(attachment.path), bytes);
      expect(attachment.sizeBytes, bytes.length);
    }
    for (final row in await reopened.select(reopened.attachments).get()) {
      expect(row.contentHash, isNull);
      expect(row.fileExtension, isNull);
      expect(row.localHash, isNull);
    }

    final scheduler = FakeNotificationScheduler();
    final readyId = notificationIdFor(route.id, 2);
    // A build 69 Android/iOS request can still be pending over the update.
    const snooze =
        '{"k":"ready","id":"prepare-route","t":"Ready: Confirm café '
        'route","b":"","snoozedUntil":"2026-12-21T09:37:00.000Z"}';
    scheduler.pending[961609361] =
        snooze; // Build 69 ID for this task and salt.
    await RearmItemReminders(
      items: items,
      scheduler: scheduler,
      clock: clock,
      leadTimeMinutes: 30,
      deferSurfaceMinutes: 9 * 60,
    )();
    expect(scheduler.pending[readyId], snooze);
    expect(scheduler.cancelled, isNot(contains(readyId)));
    expect(scheduler.scheduled, hasLength(3));
    expect(
      {
        for (final request in scheduler.scheduled)
          request.id: request.at.toUtc(),
      },
      {
        notificationIdFor(appointment.id, 1): DateTime.utc(
          2026,
          12,
          21,
          14,
          30,
        ),
        notificationIdFor(appointment.id, 3): DateTime.utc(2026, 12, 21, 14),
        notificationIdFor('closure', 1): isA<DateTime>(),
      },
    );
    expect(legacyRows(), before);
  });
}
