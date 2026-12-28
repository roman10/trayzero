import 'dart:convert';

import 'package:cleartray/application/backup_service.dart';
import 'package:cleartray/application/sync/safety_backup.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/folder_backup.dart';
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
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/backup_files_fake.dart';
import '../support/folder_backup_fake.dart';

/// The backup made before a device's data is replaced (ADR 0020 §9).
void main() {
  late AppDatabase db;
  late BackupService backup;
  late MemoryFolderBackupPreferences preferences;
  late MemoryFolderBackupFiles folders;
  late SafetyBackup safety;
  late MemoryBackupFiles files;
  const folder = BackupFolder(handle: 'handle', label: 'Backups');

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final clock = FakeClock(DateTime(2026, 12, 6, 9));
    files = MemoryBackupFiles();
    backup = BackupService(
      database: db,
      attachments: AttachmentRepository(db, clock, FixedIdGenerator([])),
      reviews: ReviewRepository(db),
      files: files,
      items: ItemRepository(db, clock),
      projects: ProjectRepository(db),
      contexts: ContextRepository(db),
      tags: TagRepository(db),
      checklists: ChecklistRepository(db, FixedIdGenerator()),
      areas: AreaRepository(db),
      clock: clock,
    );
    await ItemRepository(db, clock).upsert(
      Item(
        id: 'i1',
        title: 'Only on this device',
        status: ItemStatus.nextAction,
        createdAt: DateTime(2026, 12, 1),
        updatedAt: DateTime(2026, 12, 1),
      ),
    );
    preferences = MemoryFolderBackupPreferences();
    folders = MemoryFolderBackupFiles();
    safety = SafetyBackup(
      backup: backup,
      preferences: preferences,
      folders: folders,
    );
  });
  tearDown(() => db.close());

  Future<bool> neverAsked() async => throw StateError('Nobody was asked');

  test('goes to the backup folder when automatic backups are on', () async {
    preferences.settings = const FolderBackupSettings(
      folder: folder,
      enabled: true,
    );
    final place = await safety(saveAsFile: neverAsked);

    expect(
      place,
      isA<BackupInFolder>().having((p) => p.label, 'label', 'Backups'),
    );
    final saved = jsonDecode(folders.snapshots.single) as Map<String, Object?>;
    expect(
      [for (final i in saved['items']! as List) (i as Map)['title']],
      ['Only on this device'],
    );
  });

  test('asks the person where to save it when there is no folder', () async {
    preferences.settings = const FolderBackupSettings(folder: folder);
    var asked = 0;
    final place = await safety(
      saveAsFile: () async {
        asked++;
        return true;
      },
    );
    expect(place, isA<BackupSavedByPerson>());
    expect(asked, 1);
    expect(folders.snapshots, isEmpty);
  });

  test('is not made when the person closes the share sheet', () async {
    await expectLater(
      safety(saveAsFile: () async => false),
      throwsA(isA<BackupNotSaved>()),
    );
  });

  test('is not made when the folder cannot be written', () async {
    preferences.settings = const FolderBackupSettings(
      folder: folder,
      enabled: true,
    );
    folders.fail = true;
    await expectLater(safety(saveAsFile: neverAsked), throwsStateError);
  });

  group('trash and sharing', () {
    final clock = FakeClock(DateTime(2026, 12, 6, 9));

    Future<void> trashItemWithPhoto() async {
      await ItemRepository(db, clock).upsert(
        Item(
          id: 'gone',
          title: 'In the trash',
          status: ItemStatus.trashed,
          createdAt: DateTime(2026, 12, 1),
          updatedAt: DateTime(2026, 12, 1),
        ),
      );
      files.attachments['attachments/gone.jpg'] = [1, 2, 3];
      await AttachmentRepository(db, clock, FixedIdGenerator([])).upsertAll([
        Attachment(
          id: 'photo',
          itemId: 'gone',
          kind: AttachmentKind.image,
          path: 'attachments/gone.jpg',
          createdAt: DateTime(2026, 12, 1),
        ),
      ]);
    }

    test(
      'holds trashed items and their attachments, and restores them',
      () async {
        await trashItemWithPhoto();
        preferences.settings = const FolderBackupSettings(
          folder: folder,
          enabled: true,
        );
        await safety(saveAsFile: neverAsked);
        final saved =
            jsonDecode(folders.snapshots.single) as Map<String, Object?>;
        expect([
          for (final i in saved['items']! as List) (i as Map)['title'],
        ], containsAll(['In the trash', 'Only on this device']));
        expect(
          [for (final a in saved['attachments']! as List) (a as Map)['id']],
          ['photo'],
        );

        // What Replace removes comes back from that file.
        await db.customStatement('DELETE FROM attachments');
        await db.customStatement('DELETE FROM items');
        files.attachments.clear();
        await backup.import(
          jsonDecode(folders.snapshots.single) as Map<String, Object?>,
        );
        final restored = await ItemRepository(db, clock).getById('gone');
        expect(restored?.status, ItemStatus.trashed);
        final photos = await AttachmentRepository(
          db,
          clock,
          FixedIdGenerator([]),
        ).allForItems(['gone']);
        expect(photos, hasLength(1));
        expect(files.attachments[photos.single.path], [1, 2, 3]);
      },
    );

    test('an ordinary backup still leaves the trash out', () async {
      await trashItemWithPhoto();
      final json = await backup.exportJson();
      expect(json, isNot(contains('In the trash')));
    });

    test('a shared backup counts only once the person confirms it', () async {
      var asked = 0;
      final place = await safety(
        saveAsFile: () async => true,
        confirmSaved: () async {
          asked++;
          return true;
        },
      );
      expect(place, isA<BackupSavedByPerson>());
      expect(asked, 1);
    });

    test('a shared backup the person cannot confirm is not a backup', () async {
      await expectLater(
        safety(saveAsFile: () async => true, confirmSaved: () async => false),
        throwsA(isA<BackupNotSaved>()),
      );
    });

    test('a folder backup needs no confirmation', () async {
      preferences.settings = const FolderBackupSettings(
        folder: folder,
        enabled: true,
      );
      final place = await safety(
        saveAsFile: neverAsked,
        confirmSaved: () async => throw StateError('Nobody was asked'),
      );
      expect(place, isA<BackupInFolder>());
    });
  });
}
