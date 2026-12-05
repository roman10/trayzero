import 'dart:io';

import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/infrastructure/device_backup_files.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late DeviceBackupFiles files;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('trayzero-backup-test-');
    files = DeviceBackupFiles(
      ids: FixedIdGenerator(['unique', 'unique']),
      documentsDirectory: () async => root,
      temporaryDirectory: () async => root,
    );
  });
  tearDown(() => root.delete(recursive: true));

  test(
    'restored media round-trips and exclusive creation preserves existing bytes',
    () async {
      final path = await files.writeAttachment([0, 255, 3], extension: '.png');
      expect(await files.readAttachment(path), [0, 255, 3]);
      await expectLater(
        files.writeAttachment([9], extension: '.png'),
        throwsA(isA<FileSystemException>()),
      );
      expect(await files.readAttachment(path), [0, 255, 3]);
      await files.deleteAttachment(path);
      expect(await File(p.join(root.path, path)).exists(), isFalse);
    },
  );

  test(
    'absolute, traversal and unsafe extension paths cannot reach outside attachments',
    () async {
      final outside = File(p.join(root.path, 'private.txt'));
      await outside.writeAsString('private');
      for (final path in [
        outside.path,
        'attachments/../private.txt',
        '../private.txt',
      ]) {
        await expectLater(files.readAttachment(path), throwsFormatException);
        await expectLater(files.deleteAttachment(path), throwsFormatException);
      }
      await expectLater(
        files.writeAttachment([1], extension: '/../private.txt'),
        throwsFormatException,
      );
      expect(await outside.readAsString(), 'private');
    },
  );

  test('a symlink to an external file is not exported', () async {
    final outside = File(p.join(root.path, 'private.txt'));
    await outside.writeAsString('private');
    await Directory(p.join(root.path, 'attachments')).create();
    await Link(
      p.join(root.path, 'attachments', 'link.txt'),
    ).create(outside.path);
    await expectLater(
      files.readAttachment('attachments/link.txt'),
      throwsFormatException,
    );
  });

  test('a linked subdirectory cannot redirect restore or cleanup', () async {
    final outside = await Directory(p.join(root.path, 'outside')).create();
    final original = await File(p.join(outside.path, 'existing.png')).create();
    await original.writeAsBytes([3]);
    await Directory(p.join(root.path, 'attachments')).create();
    final restored = p.join('attachments', 'restored');
    await Link(p.join(root.path, restored)).create(outside.path);

    await expectLater(
      files.writeAttachment([5], extension: '.png'),
      throwsFormatException,
    );
    await expectLater(
      files.deleteAttachment(p.join(restored, 'existing.png')),
      throwsFormatException,
    );
    expect(await File(p.join(outside.path, 'unique.png')).exists(), isFalse);
    expect(await original.readAsBytes(), [3]);
  });

  test('attachment root cannot escape the application data folder', () async {
    final dataDirectory = await Directory(p.join(root.path, 'data')).create();
    final outside = await Directory(p.join(root.path, 'outside')).create();
    final original = await File(p.join(outside.path, 'existing.png')).create();
    await original.writeAsBytes([3]);
    await Link(p.join(dataDirectory.path, 'attachments')).create(outside.path);
    files = DeviceBackupFiles(
      ids: FixedIdGenerator(['unique']),
      documentsDirectory: () async => dataDirectory,
    );
    final path = p.join('attachments', 'existing.png');

    await expectLater(files.readAttachment(path), throwsFormatException);
    await expectLater(files.deleteAttachment(path), throwsFormatException);
    await expectLater(
      files.writeAttachment([5], extension: '.png'),
      throwsFormatException,
    );
    expect(await Directory(p.join(outside.path, 'restored')).exists(), isFalse);
    expect(await original.readAsBytes(), [3]);
  });

  test('a linked app data path can hold attachments', () async {
    final actual = await Directory(p.join(root.path, 'actual')).create();
    final dataDirectory = Directory(p.join(root.path, 'app-data'));
    await Link(dataDirectory.path).create(actual.path);
    files = DeviceBackupFiles(
      ids: FixedIdGenerator(['unique']),
      documentsDirectory: () async => dataDirectory,
    );

    final path = await files.writeAttachment([3], extension: '.png');
    final stored = File(p.join(actual.path, path));
    expect(await stored.readAsBytes(), [3]);
    expect(await files.readAttachment(path), [3]);
    await files.deleteAttachment(path);
    expect(await stored.exists(), isFalse);
  });

  test('JSON is flushed to the requested backup file', () async {
    final backup = await files.writeBackup('snapshot.json', '{"version":5}');
    expect(await backup.readAsString(), '{"version":5}');
  });
}
