import 'dart:io';
import 'dart:ui' show Rect;

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../core/backup_files.dart';
import '../core/id_generator.dart';
import '../data/app_data_directory.dart';

class DeviceBackupFiles implements BackupFiles {
  DeviceBackupFiles({
    required IdGenerator ids,
    Future<Directory> Function()? documentsDirectory,
    Future<Directory> Function()? temporaryDirectory,
  }) : _ids = ids,
       _documentsDirectory = documentsDirectory ?? getAppDataDirectory,
       _temporaryDirectory = temporaryDirectory ?? getTemporaryDirectory;

  final IdGenerator _ids;
  final Future<Directory> Function() _documentsDirectory;
  final Future<Directory> Function() _temporaryDirectory;

  Future<({File file, Directory root})> _attachmentLocation(
    String path,
  ) async => _locate((await _documentsDirectory()).path, path);

  @override
  Future<List<int>> readAttachment(String path) async =>
      (await attachmentReader()).read(path);

  @override
  Future<AttachmentReader> attachmentReader() async =>
      _DeviceAttachmentReader((await _documentsDirectory()).path);

  @override
  Future<String> writeAttachment(
    List<int> bytes, {
    required String extension,
  }) async {
    if (extension.isNotEmpty &&
        !RegExp(r'^\.[a-zA-Z0-9]{1,10}$').hasMatch(extension)) {
      throw const FormatException('Invalid attachment extension');
    }
    final id = _ids.newId();
    if (!RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(id)) {
      throw StateError('Invalid generated attachment id');
    }
    final path = p.join('attachments', 'restored', '$id$extension');
    final (:file, :root) = await _attachmentLocation(path);
    if (!await root.exists()) await root.create(recursive: true);
    final resolvedRoot = await _resolvedAttachmentRoot(root);
    await file.parent.create(recursive: true);
    await _verifyAttachmentLocation(resolvedRoot, file.parent);
    // Exclusive creation also protects against a broken/replayed id generator.
    await file.create(exclusive: true);
    try {
      await file.writeAsBytes(bytes, flush: true);
    } catch (_) {
      await file.delete();
      rethrow;
    }
    return path;
  }

  @override
  Future<void> deleteAttachment(String path) async {
    final (:file, :root) = await _attachmentLocation(path);
    if (!await file.exists()) return;
    await _verifyAttachmentLocation(
      await _resolvedAttachmentRoot(root),
      file.parent,
    );
    await file.delete();
  }

  @override
  Future<File> writeBackup(String name, String contents) async {
    final dir = await _temporaryDirectory();
    final file = File(p.join(dir.path, name));
    await file.writeAsString(contents, flush: true);
    return file;
  }

  @override
  Future<bool> shareBackup(File file, {Rect? sharePositionOrigin}) async {
    final result = await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Trayzero backup',
      sharePositionOrigin: sharePositionOrigin,
    );
    return result.status != ShareResultStatus.dismissed;
  }
}

/// Holds only the data directory's path, so it can be sent to and used on a
/// background isolate (path_provider itself cannot run there).
class _DeviceAttachmentReader implements AttachmentReader {
  const _DeviceAttachmentReader(this._docs);
  final String _docs;

  Future<File> _verified(String path) async {
    final (:file, :root) = _locate(_docs, path);
    await _verifyAttachmentLocation(await _resolvedAttachmentRoot(root), file);
    return file;
  }

  @override
  Future<List<int>> read(String path) async =>
      (await _verified(path)).readAsBytes();

  /// Size and modification time. Attachment files are written once under a
  /// new unique name and never rewritten in place, so the path (which the
  /// caller also compares) already changes with the content; size and mtime
  /// additionally catch a file replaced behind the app's back.
  @override
  Future<String> stamp(String path) async {
    final stat = await (await _verified(path)).stat();
    if (stat.type == FileSystemEntityType.notFound) {
      throw FileSystemException('Missing attachment', path);
    }
    return '${stat.size}:${stat.modified.microsecondsSinceEpoch}';
  }
}

({File file, Directory root}) _locate(String docs, String path) {
  final root = Directory(p.join(docs, 'attachments'));
  final absolute = p.normalize(p.join(docs, path));
  if (p.isAbsolute(path) || !p.isWithin(root.path, absolute)) {
    throw const FormatException('Invalid attachment path');
  }
  return (file: File(absolute), root: root);
}

Future<String> _resolvedAttachmentRoot(Directory root) async {
  final dataDirectory = await root.parent.resolveSymbolicLinks();
  final resolvedRoot = await root.resolveSymbolicLinks();
  if (!p.isWithin(dataDirectory, resolvedRoot)) {
    throw const FormatException('Attachment folder is outside app data');
  }
  return resolvedRoot;
}

Future<void> _verifyAttachmentLocation(
  String resolvedRoot,
  FileSystemEntity entity,
) async {
  final resolved = await entity.resolveSymbolicLinks();
  if (!p.isWithin(resolvedRoot, resolved) &&
      !(entity is Directory && p.equals(resolvedRoot, resolved))) {
    throw const FormatException('Attachment points outside its folder');
  }
}
