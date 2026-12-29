import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/backup_service.dart';
import '../../application/sync/safety_backup.dart';
import '../../application/sync/sync_providers.dart';
import '../../core/folder_backup.dart';
import '../../core/platform_capabilities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../settings/backup_io.dart';

/// Where the backup made before joining with Merge or restoring on a synced
/// device will go (ADR 0020 §9), in a line for the screen that asks first:
/// the backup folder when automatic backups are on, else a save dialog on
/// desktop or the share sheet on phones.
String safetyBackupWhere(AppLocalizations l10n, BackupFolder? folder) =>
    folder != null
    ? l10n.syncSafetyBackupFolder(folder.label)
    : isDesktop
    ? l10n.syncSafetyBackupFile
    : l10n.syncSafetyBackupShare;

/// Saves this device's data with [SafetyBackup] before something can
/// change it: to the backup folder when there is one, else where the person
/// chooses. After the share sheet, which cannot tell whether the file was
/// kept, the person says whether it was ([savedBody] says why it matters).
/// Throws [BackupNotSaved] when that did not happen, so nothing changes.
Future<BackupPlace> saveSafetyBackup(
  BuildContext context,
  WidgetRef ref, {
  required String savedBody,
}) async {
  if (!context.mounted) throw const BackupNotSaved();
  return ref.read(safetyBackupProvider)(
    saveAsFile: () async {
      if (!context.mounted) return false;
      if (isDesktop) {
        return saveDesktopBackup(context, ref, includeTrash: true);
      }
      final box = context.findRenderObject() as RenderBox?;
      final origin = box != null && box.hasSize
          ? box.localToGlobal(Offset.zero) & box.size
          : null;
      return ref
          .read(backupServiceProvider)
          .shareBackup(sharePositionOrigin: origin, includeTrash: true);
    },
    confirmSaved: isDesktop
        ? null
        : () => _confirmSaved(context, savedBody: savedBody),
  );
}

Future<bool> _confirmSaved(
  BuildContext context, {
  required String savedBody,
}) async {
  if (!context.mounted) return false;
  final l10n = AppLocalizations.of(context);
  return await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: Text(l10n.syncReplaceSavedTitle),
          content: Text(savedBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.syncReplaceSavedNo),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.syncReplaceSavedYes),
            ),
          ],
        ),
      ) ??
      false;
}
