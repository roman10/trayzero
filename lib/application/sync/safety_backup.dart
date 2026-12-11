import '../../core/folder_backup.dart';
import '../backup_service.dart';

/// Where a safety backup went.
sealed class BackupPlace {
  const BackupPlace();
}

/// Into the folder automatic backups use: Restore from that folder gets it
/// back.
final class BackupInFolder extends BackupPlace {
  const BackupInFolder(this.label);

  /// The folder's name, as the person chose it.
  final String label;
}

/// To where the person chose when the share sheet or save dialog opened.
final class BackupSavedByPerson extends BackupPlace {
  const BackupSavedByPerson();
}

/// The person closed the share sheet or save dialog without saving, so no
/// backup was made and nothing may be discarded.
final class BackupNotSaved implements Exception {
  const BackupNotSaved();

  @override
  String toString() => 'The backup was not saved';
}

/// Backs this device's data up right before something discards it (ADR 0020
/// §9, Replace this device's data), with the machinery backups already have:
///
/// - with automatic folder backups on, a complete backup is written to that
///   folder, silently, and the person is told which folder;
/// - otherwise the export flow asks the person where to save it: the share
///   sheet on phones, a save dialog on desktop ([saveAsFile], which returns
///   whether a file was saved).
///
/// The backup holds everything about to go, trash included. A share sheet
/// reports success when a target was picked, not when the target kept the
/// file, so after one the person must say it is saved ([confirmSaved]);
/// a folder write and a save dialog return a written path and need none.
///
/// Throws when the backup could not be made or the person backed out, so the
/// caller discards nothing.
final class SafetyBackup {
  const SafetyBackup({
    required BackupService backup,
    required FolderBackupPreferences preferences,
    required FolderBackupFiles folders,
  }) : _backup = backup,
       _preferences = preferences,
       _folders = folders;

  final BackupService _backup;
  final FolderBackupPreferences _preferences;
  final FolderBackupFiles _folders;

  /// The folder a backup would go to without asking, if any.
  BackupFolder? get folder {
    final settings = _preferences.load();
    return settings.enabled ? settings.folder : null;
  }

  Future<BackupPlace> call({
    required Future<bool> Function() saveAsFile,
    Future<bool> Function()? confirmSaved,
  }) async {
    final folder = this.folder;
    if (folder != null) {
      await _folders.writeSnapshot(
        folder,
        await _backup.exportJson(includeTrash: true),
      );
      return BackupInFolder(folder.label);
    }
    if (!await saveAsFile()) throw const BackupNotSaved();
    if (confirmSaved != null && !await confirmSaved()) {
      throw const BackupNotSaved();
    }
    return const BackupSavedByPerson();
  }
}
