import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import '../app_data_directory.dart';
import 'space_cipher.dart' show BackgroundRunner, runOnIsolate;

/// Attachment files on this device, by their path relative to the app's
/// data folder (`attachments.path`), for device sync (ADR 0020 §5).
///
/// Files that arrive by sync are stored as `attachments/synced/<sha256><ext>`:
/// named by content, never by ids another device chose, so nothing it sends
/// can name a path outside that folder, and equal files are stored once.
class AttachmentFiles {
  AttachmentFiles({
    Future<Directory> Function()? root,
    BackgroundRunner background = runOnIsolate,
  }) : _root = root ?? getAppDataDirectory,
       _background = background;

  final Future<Directory> Function() _root;
  final BackgroundRunner _background;

  /// Files smaller than this are hashed on the calling isolate; larger
  /// ones, such as photos, on a background isolate.
  static const inlineHashLimit = 64 * 1024;

  static final _hash = RegExp(r'^[0-9a-f]{64}$');
  static final _extension = RegExp(r'^\.[A-Za-z0-9]{1,10}$');

  /// The file at [path], or null when it is not on this device.
  Future<Uint8List?> read(String path) async {
    if (path.isEmpty) return null;
    final file = File(p.join((await _root()).path, path));
    try {
      return await file.readAsBytes();
    } on FileSystemException {
      return null;
    }
  }

  /// The SHA-256 (hex) and size of the file at [path], read as a stream;
  /// null when it is not on this device.
  Future<({String hash, int size})?> hash(String path) async {
    if (path.isEmpty) return null;
    final file = p.join((await _root()).path, path);
    final int size;
    try {
      size = await File(file).length();
    } on FileSystemException {
      return null;
    }
    final hash = size < inlineHashLimit
        ? await _hashFile(file)
        : await _hashFileIn(_background, file);
    return hash == null ? null : (hash: hash, size: size);
  }

  // Static, so the closure sent to the isolate holds only the path.
  static Future<String?> _hashFileIn(BackgroundRunner run, String file) =>
      run(() => _hashFile(file));

  static Future<String?> _hashFile(String file) async {
    try {
      return (await sha256.bind(File(file).openRead()).first).toString();
    } on FileSystemException {
      return null;
    }
  }

  Future<bool> exists(String path) async =>
      path.isNotEmpty &&
      await File(p.join((await _root()).path, path)).exists();

  /// Stores [bytes], whose SHA-256 is [contentHash], and returns its path.
  /// Written to a temporary name, then renamed, so a reader never sees half
  /// a file.
  Future<String> store(
    String contentHash,
    String? extension,
    Uint8List bytes,
  ) async {
    if (!_hash.hasMatch(contentHash)) {
      throw ArgumentError.value(contentHash, 'contentHash');
    }
    final ext = extension != null && _extension.hasMatch(extension)
        ? extension
        : '';
    final path = p.join('attachments', 'synced', '$contentHash$ext');
    final target = File(p.join((await _root()).path, path));
    await target.parent.create(recursive: true);
    final temp = File('${target.path}.part');
    await temp.writeAsBytes(bytes, flush: true);
    await temp.rename(target.path);
    return path;
  }

  /// Deletes the file at [path] when it is inside the attachments folder.
  Future<void> delete(String path) async {
    final root = (await _root()).path;
    final file = p.normalize(p.join(root, path));
    if (!p.isWithin(p.join(root, 'attachments'), file)) return;
    try {
      await File(file).delete();
    } on FileSystemException {
      // Already gone.
    }
  }
}
