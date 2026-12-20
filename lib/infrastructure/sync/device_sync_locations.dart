import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../../core/folder_backup.dart';
import '../../core/sync_location.dart';
import '../../core/sync_storage.dart';
import 'channel_sync_storage.dart';
import 'io_sync_storage.dart';

/// Sync folders on Android and iOS: chosen with the same system picker and
/// lasting grant as folder backups, read and written natively.
final class MobileSyncLocations implements SyncLocations {
  const MobileSyncLocations(this._folders);

  final FolderBackupFiles _folders;

  @override
  Future<FolderLocation?> chooseFolder() async {
    final folder = await _folders.chooseFolder();
    return folder == null
        ? null
        : FolderLocation(handle: folder.handle, label: folder.label);
  }

  @override
  SyncStorage open(SyncLocation location, {bool wifiOnly = false}) =>
      switch (location) {
        FolderLocation(:final handle) => ChannelSyncStorage(handle),
        _ => throw ArgumentError('Expected a folder sync location'),
      };

  @override
  Future<void> release(SyncLocation location) async {
    switch (location) {
      case FolderLocation(:final handle, :final label):
        await ChannelSyncStorage(handle).release();
        await _folders.releaseFolder(
          BackupFolder(handle: handle, label: label),
        );
      default:
        throw ArgumentError('Expected a folder sync location');
    }
  }
}

/// Sync folders on desktops, read and written with `dart:io`. On macOS the
/// sandbox keeps a chosen folder only until the app quits, so the handle is
/// a security-scoped bookmark resolved natively; elsewhere it is the path.
final class DesktopSyncLocations implements SyncLocations {
  const DesktopSyncLocations();

  static const _grants = MethodChannel('app.cleartray/folder_grant');

  static bool get _bookmarks => Platform.isMacOS;

  @override
  Future<FolderLocation?> chooseFolder() async {
    if (_bookmarks) {
      final raw = await _grants.invokeMapMethod<String, Object?>(
        'chooseFolder',
      );
      return raw == null
          ? null
          : FolderLocation(
              handle: raw['handle']! as String,
              label: raw['label']! as String,
            );
    }
    final path = await FilePicker.getDirectoryPath(lockParentWindow: true);
    return path == null
        ? null
        : FolderLocation(handle: path, label: p.basename(path));
  }

  @override
  SyncStorage open(SyncLocation location, {bool wifiOnly = false}) =>
      switch (location) {
        FolderLocation(:final handle) => IoSyncStorage(
          () async => Directory(_bookmarks ? await _access(handle) : handle),
        ),
        _ => throw ArgumentError('Expected a folder sync location'),
      };

  static Future<String> _access(String handle) async {
    try {
      return (await _grants.invokeMethod<String>('access', {
        'handle': handle,
      }))!;
    } on PlatformException catch (e) {
      throw SyncLocationUnavailable(e.message ?? 'Folder access was lost');
    }
  }

  @override
  Future<void> release(SyncLocation location) async {
    if (!_bookmarks) return;
    if (location case FolderLocation(:final handle)) {
      await _grants.invokeMethod<void>('release', {'handle': handle});
    }
  }
}
