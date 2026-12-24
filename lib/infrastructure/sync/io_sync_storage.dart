import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../../core/sync_location.dart';
import '../../core/sync_storage.dart';
import 'sync_paths.dart';

/// A sync space in a folder reached through `dart:io`: desktop folders kept
/// in step by Syncthing, Nextcloud or iCloud Drive.
///
/// Writes go to a hidden temporary file that is renamed over the target, so
/// readers and folder sync tools see the whole file or none of it. Hidden
/// names (temporary files of this and other tools) are never listed.
final class IoSyncStorage implements SyncStorage {
  /// [root] is resolved on first use, and again after it failed: on macOS
  /// it starts access to a security-scoped bookmark.
  IoSyncStorage(Future<Directory> Function() root, {Random? random})
    : _resolveRoot = root,
      _random = random ?? Random();

  final Future<Directory> Function() _resolveRoot;
  final Random _random;
  Future<Directory>? _root;

  @override
  Future<List<String>> list(String folder) => _guard(() async {
    checkSyncPath(folder, allowRoot: true);
    final dir = Directory(await _path(folder));
    if (!await dir.exists()) return const [];
    return [
      await for (final entity in dir.list(followLinks: false))
        if (!p.basename(entity.path).startsWith('.')) p.basename(entity.path),
    ]..sort();
  });

  @override
  Future<Uint8List?> read(String path) => _guard(() async {
    checkSyncPath(path);
    try {
      return await File(await _path(path)).readAsBytes();
    } on PathNotFoundException {
      return null;
    } on FileSystemException catch (e) {
      // A folder where a file is expected, or a file where a folder is
      // (ENOTDIR, EISDIR): foreign entries, not records.
      final code = e.osError?.errorCode;
      if (!Platform.isWindows && (code == 20 || code == 21)) return null;
      rethrow;
    }
  });

  @override
  Future<void> write(String path, Uint8List bytes) => _guard(() async {
    checkSyncPath(path);
    final target = File(await _path(path));
    await target.parent.create(recursive: true);
    final suffix = _random.nextInt(1 << 32).toRadixString(16);
    final pending = File(
      p.join(target.parent.path, '.${p.basename(path)}.$suffix.partial'),
    );
    try {
      await pending.writeAsBytes(bytes, flush: true);
      await pending.rename(target.path);
    } finally {
      if (await pending.exists()) await pending.delete();
    }
  });

  @override
  Future<void> delete(String path) => _guard(() async {
    checkSyncPath(path);
    try {
      await File(await _path(path)).delete();
    } on PathNotFoundException {
      // Already gone.
    }
  });

  Future<String> _path(String relative) async {
    final root = await (_root ??= _resolveRoot());
    if (!await root.exists()) {
      throw SyncLocationUnavailable('${root.path} is missing');
    }
    return relative.isEmpty
        ? root.path
        : p.joinAll([root.path, ...relative.split('/')]);
  }

  /// Maps lost access to [SyncLocationUnavailable] and resolves the root
  /// again next time, in case it was only briefly away (an unmounted disk).
  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on SyncLocationUnavailable {
      _root = null;
      rethrow;
    } on FileSystemException catch (e) {
      final code = e.osError?.errorCode;
      // Access lost: EPERM/EACCES, or ERROR_ACCESS_DENIED on Windows. (On
      // Windows a file held open by another app also reports it; the next
      // sync resolves the folder again and goes on.)
      final denied = Platform.isWindows ? code == 5 : code == 1 || code == 13;
      if (denied) {
        _root = null;
        throw SyncLocationUnavailable(e.message);
      }
      rethrow;
    }
  }
}
