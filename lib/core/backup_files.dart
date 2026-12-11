import 'dart:io';
import 'dart:ui' show Rect;

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Reads attachment files on any isolate. Implementations hold only
/// sendable state (paths, or bytes in tests), so a backup can send the reader
/// to a background isolate and read, encode and hash files there: their
/// bytes never pass through the UI isolate.
abstract interface class AttachmentReader {
  /// The bytes of the attachment file at [path]. Throws when it is missing.
  Future<List<int>> read(String path);

  /// Identifies the current content of the file at [path] without reading
  /// it. Throws when it is missing.
  Future<String> stamp(String path);
}

/// Device file access used by backups. Restored attachments always receive a
/// new path, so a failed restore cannot overwrite an existing attachment.
abstract class BackupFiles {
  Future<List<int>> readAttachment(String path);

  /// A reader for the same files as [readAttachment], for another isolate.
  Future<AttachmentReader> attachmentReader();
  Future<String> writeAttachment(List<int> bytes, {required String extension});
  Future<void> deleteAttachment(String path);
  Future<File> writeBackup(String name, String contents);

  /// Opens the share sheet for [file]. False when the person closed it
  /// without choosing where it goes; true otherwise, also where the platform
  /// cannot tell.
  Future<bool> shareBackup(File file, {Rect? sharePositionOrigin});
}

final backupFilesProvider = Provider<BackupFiles>((ref) {
  throw UnimplementedError('backupFilesProvider must be overridden');
});
