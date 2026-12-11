import 'dart:async';
import 'dart:io';
import 'dart:ui' show Rect;

import 'package:crypto/crypto.dart';
import 'package:cleartray/core/backup_files.dart';

/// Runs backup encoding in place: a background isolate never completes
/// under fake-async widget tests.
Future<R> runNow<R>(FutureOr<R> Function() computation) async => computation();

class MemoryBackupFiles implements BackupFiles {
  final Map<String, List<int>> attachments = {};
  final List<String> deleted = [];
  String? backupContents;
  int? failWriteAt;
  int _writes = 0;

  @override
  Future<List<int>> readAttachment(String path) async {
    final bytes = attachments[path];
    if (bytes == null) throw FileSystemException('Missing attachment', path);
    return List.of(bytes);
  }

  @override
  Future<AttachmentReader> attachmentReader() async =>
      MemoryAttachmentReader(Map.of(attachments));

  @override
  Future<String> writeAttachment(
    List<int> bytes, {
    required String extension,
  }) async {
    final n = ++_writes;
    if (n == failWriteAt) throw const FileSystemException('Disk full');
    final path = 'attachments/restored/$n$extension';
    attachments[path] = List.of(bytes);
    return path;
  }

  @override
  Future<void> deleteAttachment(String path) async {
    deleted.add(path);
    attachments.remove(path);
  }

  @override
  Future<File> writeBackup(String name, String contents) async {
    backupContents = contents;
    return File('/tmp/$name');
  }

  /// What the share sheet reports: false as if the person closed it. Null,
  /// there is no share sheet in headless tests and sharing throws.
  bool? shareCompletes;
  final List<String> shared = [];

  @override
  Future<bool> shareBackup(File file, {Rect? sharePositionOrigin}) async {
    final completes = shareCompletes;
    if (completes == null) {
      throw UnsupportedError('No share sheet in headless tests');
    }
    shared.add(backupContents ?? '');
    return completes;
  }
}

/// Reads a copy of in-memory attachment files; sendable to other isolates.
class MemoryAttachmentReader implements AttachmentReader {
  const MemoryAttachmentReader(this.files);
  final Map<String, List<int>> files;

  List<int> _bytes(String path) =>
      files[path] ?? (throw FileSystemException('Missing attachment', path));

  @override
  Future<List<int>> read(String path) async => List.of(_bytes(path));

  @override
  Future<String> stamp(String path) async {
    final bytes = _bytes(path);
    // Deterministic across runs (Object.hashAll is seeded per process).
    return '${bytes.length}:${sha256.convert(bytes)}';
  }
}
