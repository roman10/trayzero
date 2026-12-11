import 'package:flutter/services.dart';

import '../../core/sync_location.dart';
import '../../core/sync_storage.dart';
import 'sync_paths.dart';

/// A sync space in a folder the platform grants through [channel] (Android's
/// Storage Access Framework, an iOS bookmark). The native side resolves the
/// grant [handle], keeps reads coordinated with file providers (downloading
/// iCloud Drive files) and publishes writes by rename.
final class ChannelSyncStorage implements SyncStorage {
  ChannelSyncStorage(this.handle, {this.channel = defaultChannel});

  static const defaultChannel = MethodChannel('app.cleartray/sync_folder');

  final String handle;
  final MethodChannel channel;

  @override
  Future<List<String>> list(String folder) async {
    checkSyncPath(folder, allowRoot: true);
    final names = await _call<List<Object?>>('list', {'folder': folder});
    return [...?names?.cast<String>()]..sort();
  }

  @override
  Future<Uint8List?> read(String path) {
    checkSyncPath(path);
    return _call<Uint8List>('read', {'path': path});
  }

  @override
  Future<void> write(String path, Uint8List bytes) {
    checkSyncPath(path);
    return _call<void>('write', {'path': path, 'bytes': bytes});
  }

  @override
  Future<void> delete(String path) {
    checkSyncPath(path);
    return _call<void>('delete', {'path': path});
  }

  /// Ends the native side's access to the folder (iOS security scope,
  /// Android cached document ids).
  Future<void> release() => _call<void>('release', const {});

  Future<T?> _call<T>(String method, Map<String, Object?> args) async {
    try {
      return await channel.invokeMethod<T>(method, {'handle': handle, ...args});
    } on PlatformException catch (e) {
      if (e.code == 'unavailable') {
        throw SyncLocationUnavailable(e.message ?? 'Folder access was lost');
      }
      rethrow;
    }
  }
}
