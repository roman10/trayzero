import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cleartray/application/automatic_folder_backup.dart';
import 'package:cleartray/application/backup_service.dart';
import 'package:cleartray/application/import_backup.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/core/result.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/mappers.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/attachment_repository.dart';
import 'package:cleartray/data/repositories/checklist_repository.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/list_section_repository.dart';
import 'package:cleartray/data/repositories/review_repository.dart';
import 'package:cleartray/data/repositories/tag_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/backup_files_fake.dart';

/// Backups written before export and restore moved their encoding off the UI
/// isolate. The new path must write them byte for byte and still read them.
const _golden = 'test/fixtures/backup/v17_with_attachments.json';
const _folderGolden = 'test/fixtures/backup/v17_with_attachments.folder.json';

/// The same content written by format 12, before Someday sections, and 13,
/// before Projects had a default context, 14, before phases, 15, before dates
/// were written as days, and 16, before checklists.
const _oldGoldens = [
  'test/fixtures/backup/v12_with_attachments.json',
  'test/fixtures/backup/v13_with_attachments.json',
  'test/fixtures/backup/v14_with_attachments.json',
  'test/fixtures/backup/v15_with_attachments.json',
  'test/fixtures/backup/v16_with_attachments.json',
];

void main() {
  final clock = FakeClock(DateTime(2026, 12, 9, 9, 30));
  late AppDatabase db;
  late MemoryBackupFiles files;

  BackupService service(AppDatabase db, MemoryBackupFiles files) =>
      BackupService(
        database: db,
        items: ItemRepository(db, clock),
        projects: ProjectRepository(db),
        contexts: ContextRepository(db),
        tags: TagRepository(db),
        checklists: ChecklistRepository(db, FixedIdGenerator()),
        areas: AreaRepository(db),
        attachments: AttachmentRepository(db, clock, FixedIdGenerator([])),
        reviews: ReviewRepository(db),
        files: files,
        clock: clock,
      );

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    files = MemoryBackupFiles();
    final now = clock.now();
    await ContextRepository(db).upsert(
      const GtdContext(id: 'ctx', name: '@café', icon: 'home', color: 1),
    );
    await AreaRepository(db).upsert(const Area(id: 'area', name: 'Família'));
    await ProjectRepository(db).upsert(
      Project(
        id: 'p',
        title: 'Trip ✈️',
        status: ProjectStatus.active,
        areaId: 'area',
        createdAt: now,
        updatedAt: now,
      ),
    );
    await TagRepository(db).upsert(
      const Tag(id: 'ana', name: 'Ana', isPerson: true),
      createdAt: now,
    );
    for (final (id, title) in [('a', 'Book "flights"\n日本'), ('b', 'Pack')]) {
      await ItemRepository(db, clock).upsert(
        Item(
          id: id,
          title: title,
          status: ItemStatus.nextAction,
          projectId: 'p',
          contextId: 'ctx',
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    await TagRepository(db).replaceItemTags({
      'a': ['ana'],
    });
    await ChecklistRepository(db, FixedIdGenerator(['line-1', 'line-2'])).add(
      'b',
      const [(title: 'Passport ✈️', done: true), (title: 'Socks', done: false)],
    );
    await ReferenceSectionRepository(db).create('Receipts');
    await SomedaySectionRepository(db).create('Travel');
    var n = 0;
    for (final kind in AttachmentKind.values) {
      n++;
      // Every byte value, at a length that exercises base64 padding.
      final bytes = [for (var i = 0; i < 700 * n + n; i++) (i * 7 + n) % 256];
      final a = Attachment(
        id: 'att-${kind.name}',
        itemId: n.isEven ? 'a' : 'b',
        kind: kind,
        path: 'attachments/x/${kind.name}.jpeg',
        name: '${kind.name} ü',
        sizeBytes: bytes.length,
        createdAt: now,
      );
      files.attachments[a.path] = bytes;
      await db.into(db.attachments).insert(a.toCompanion());
    }
    await ReviewRepository(db).insert(
      ReviewLog(
        id: 'r',
        type: ReviewType.weekly,
        startedAt: now,
        notes: 'Weekly ✓',
      ),
    );
  });
  tearDown(() => db.close());

  test('exportJson writes the same bytes as before', () async {
    final json = await service(db, files).exportJson();
    if (Platform.environment['UPDATE_BACKUP_GOLDEN'] == '1') {
      File(_golden)
        ..createSync(recursive: true)
        ..writeAsStringSync(json);
    }
    expect(json, File(_golden).readAsStringSync());
  });

  test('export still returns the base64 map of the same backup', () async {
    final raw = await service(db, files).export();
    expect(
      const JsonEncoder.withIndent('  ').convert(raw),
      File(_golden).readAsStringSync(),
    );
  });

  // The fingerprint stands in file stamps for attachment bytes since 2026-12
  // (an older stored fingerprint mismatches once); the snapshot it writes is
  // unchanged.
  test('automatic folder snapshot is unchanged', () async {
    final backup = service(db, files);
    final encoded = await encodeSnapshot(await _folderExport(backup), null);
    final expected = '${encoded.fingerprint}\n${encoded.json}';
    if (Platform.environment['UPDATE_BACKUP_GOLDEN'] == '1') {
      File(_folderGolden).writeAsStringSync(expected);
    }
    expect(expected, File(_folderGolden).readAsStringSync());
  });

  test('encoding and decoding run through the background runner', () async {
    var runs = 0;
    Future<R> counting<R>(FutureOr<R> Function() computation) async {
      runs++;
      return computation();
    }

    final backup = BackupService(
      database: db,
      items: ItemRepository(db, clock),
      projects: ProjectRepository(db),
      contexts: ContextRepository(db),
      tags: TagRepository(db),
      checklists: ChecklistRepository(db, FixedIdGenerator()),
      areas: AreaRepository(db),
      attachments: AttachmentRepository(db, clock, FixedIdGenerator([])),
      reviews: ReviewRepository(db),
      files: files,
      clock: clock,
      runInBackground: counting,
    );
    final json = await backup.exportJson();
    expect(runs, 1);
    // The pending backup names attachment files instead of holding bytes.
    final pending = await backup.exportPending();
    final media = (pending.content['attachments']! as List).first as Map;
    expect(media, isNot(contains('data')));
    expect(media[PendingBackup.pathKey], startsWith('attachments/'));
    expect(runs, 1);
    final importer = ImportBackup(backup: backup);
    expect(await importer.inspect(json), isA<Ok<BackupPreview, Object>>());
    expect(runs, 2);
    expect(await importer(json), isA<Ok<int, BackupImportError>>());
    // Parse and validate, then decode for the restore itself.
    expect(runs, 4);
  });

  test('a missing attachment file still fails the export', () async {
    files.attachments.remove('attachments/x/image.jpeg');
    await expectLater(
      service(db, files).exportJson(),
      throwsA(isA<FileSystemException>()),
    );
  });

  for (final golden in _oldGoldens) {
    test('an old-format backup restores onto a fresh device: $golden', () async {
    final target = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(target.close);
    final targetFiles = MemoryBackupFiles();
    final importer = ImportBackup(backup: service(target, targetFiles));
    final old = File(golden).readAsStringSync();

    final preview =
        (await importer.inspect(old) as Ok<BackupPreview, BackupImportError>)
            .value;
    expect(preview.attachments, AttachmentKind.values.length);
    expect(preview.items, 2);
    expect(
      (await importer(old) as Ok<int, BackupImportError>).value,
      greaterThan(0),
    );

    for (final a in await AttachmentRepository(
      target,
      clock,
      FixedIdGenerator([]),
    ).allForItems(['a', 'b'])) {
      expect(
        targetFiles.attachments[a.path],
        files.attachments['attachments/x/${a.kind.name}.jpeg'],
      );
      expect(a.sizeBytes, targetFiles.attachments[a.path]!.length);
    }
    expect(
      (await ItemRepository(target, clock).getById('a'))!.title,
      'Book "flights"\n日本',
    );
    // The restored device exports the same content.
    final again =
        jsonDecode(await service(target, targetFiles).exportJson()) as Map;
    final before = jsonDecode(old) as Map;
    expect(
      [for (final m in again['attachments'] as List) (m as Map)['data']],
      [for (final m in before['attachments'] as List) (m as Map)['data']],
    );
  });

  }

  test('a corrupt attachment is still rejected with the same error', () async {
    final raw = jsonDecode(File(_golden).readAsStringSync()) as Map;
    ((raw['attachments'] as List).first as Map)['sizeBytes'] = 1;
    await db.close();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final importer = ImportBackup(backup: service(db, MemoryBackupFiles()));
    final result = await importer.inspect(jsonEncode(raw));
    expect(
      (result as Err<BackupPreview, BackupImportError>).error.failure,
      BackupImportFailure.invalidData,
    );
    expect(
      result.error.detail,
      contains('Attachment bytes do not match the stored size'),
    );
  });
}

/// What the automatic folder backup hands to its encoder.
Future<PendingBackup> _folderExport(BackupService backup) =>
    backup.exportPending();
