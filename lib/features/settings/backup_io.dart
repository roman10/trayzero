import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/backup_service.dart';
import '../../application/import_backup.dart';
import '../../application/providers.dart';
import '../../application/sync/sync_providers.dart';
import '../../core/clock.dart';
import '../../core/platform_capabilities.dart';
import '../../core/result.dart';
import '../../infrastructure/desktop_backup_picker.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/adaptive_sheet.dart';
import '../sync/safety_backup_prompt.dart';
import 'settings_controller.dart';
import 'settings_tiles.dart';

enum RestoreSource { folder, file, paste }

/// Runs [task] behind a non-dismissible progress dialog. A large import
/// (thousands of Google tasks) takes seconds; without this the screen looks
/// frozen. Keep the route so finishing the task dismisses its own dialog.
Future<T> withProgress<T>(
  BuildContext context,
  String label,
  Future<T> Function() task,
) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final route = DialogRoute<void>(
    context: context,
    themes: InheritedTheme.capture(from: context, to: navigator.context),
    barrierColor: DialogTheme.of(context).barrierColor ?? Colors.black54,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            const SizedBox(width: 20),
            Expanded(child: Text(label)),
          ],
        ),
      ),
    ),
  );
  unawaited(navigator.push(route));
  try {
    return await task();
  } finally {
    if (navigator.mounted && route.isActive) {
      if (route.isCurrent) {
        navigator.pop();
      } else {
        navigator.removeRoute(route);
      }
    }
  }
}

/// Bottom-sheet chooser for where a backup to restore lives. Nothing is
/// changed by choosing; every path previews before it restores. Returns null
/// if dismissed.
Future<RestoreSource?> chooseRestoreSource(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  final scheme = Theme.of(context).colorScheme;
  return showAdaptiveSheet<RestoreSource>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 4),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.backupRestoreTitle,
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                l10n.backupRestoreSheetBody,
                style: TextStyle(color: scheme.onSurfaceVariant, height: 1.35),
              ),
            ),
            ListTile(
              key: const ValueKey('restore_source_folder'),
              dense: isDesktop,
              minTileHeight: isDesktop ? 40 : 56,
              leading: const SettingsIconBadge(icon: Icons.folder_zip_outlined),
              title: Text(l10n.backupRestoreFromFolder),
              subtitle: Text(l10n.backupRestoreFromFolderHint),
              onTap: () => Navigator.of(sheetContext).pop(RestoreSource.folder),
            ),
            ListTile(
              key: const ValueKey('restore_source_file'),
              dense: isDesktop,
              minTileHeight: isDesktop ? 40 : 56,
              leading: const SettingsIconBadge(
                icon: Icons.insert_drive_file_outlined,
              ),
              title: Text(l10n.backupRestoreFromFile),
              subtitle: Text(l10n.backupRestoreFromFileHint),
              onTap: () => Navigator.of(sheetContext).pop(RestoreSource.file),
            ),
            ListTile(
              key: const ValueKey('restore_source_paste'),
              dense: isDesktop,
              minTileHeight: isDesktop ? 40 : 56,
              leading: const SettingsIconBadge(
                icon: Icons.content_paste_outlined,
              ),
              title: Text(l10n.backupRestorePaste),
              subtitle: Text(l10n.importFromPasteDescription),
              onTap: () => Navigator.of(sheetContext).pop(RestoreSource.paste),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ),
  );
}

/// Opens the OS file picker for a single `.json` backup and returns its
/// text, or null if the user cancelled. Malformed bytes are returned as-is
/// so the use case can surface a precise "not valid JSON" message.
Future<String?> readBackupFile() async {
  final result = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: const ['json'],
    withData: true,
  );
  if (result == null || result.files.isEmpty) return null;
  final bytes = result.files.first.bytes;
  if (bytes == null) return null;
  return utf8.decode(bytes, allowMalformed: true);
}

/// Desktop "Save backup…": asks where to save, writes the export, and records
/// the time so the Backup screen and the nudge know how fresh the copy is.
/// Returns whether a file was saved; cancelling the dialog is quiet.
Future<bool> saveDesktopBackup(
  BuildContext context,
  WidgetRef ref, {
  bool includeTrash = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final backup = ref.read(backupServiceProvider);
  try {
    final file = await ref
        .read(desktopBackupPickerProvider)
        .save(
          title: l10n.backupDesktopSave,
          fileName: backup.suggestedFileName,
        );
    if (file == null || !context.mounted) return false;
    await withProgress(context, l10n.backupDesktopSaving, () async {
      final json = await backup.exportJson(includeTrash: includeTrash);
      await file.writeAsString(json, flush: true);
    });
    await ref
        .read(desktopBackupLastSavedProvider.notifier)
        .set(ref.read(clockProvider).now());
    if (context.mounted) showBackupMessage(context, l10n.backupDesktopSaved);
    return true;
  } on Object catch (error) {
    debugPrint('Backup file save failed: ${error.runtimeType}');
    if (context.mounted) {
      showBackupMessage(context, l10n.backupDesktopSaveError);
    }
    return false;
  }
}

/// "Last saved …" for the desktop manual backup, by calendar day.
String desktopBackupLastSavedLabel(
  AppLocalizations l10n,
  DateTime? lastSaved,
  DateTime now,
) {
  if (lastSaved == null) return l10n.backupDesktopNeverSaved;
  DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);
  final days = (day(now).difference(day(lastSaved)).inHours / 24).round();
  if (days <= 0) return l10n.backupDesktopLastSavedToday;
  if (days == 1) return l10n.backupDesktopLastSavedYesterday;
  return l10n.backupDesktopLastSavedDaysAgo(days);
}

Future<int?> restoreFromDesktopFile(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final String raw;
  try {
    final file = await ref
        .read(desktopBackupPickerProvider)
        .open(title: l10n.backupDesktopOpen);
    if (file == null || !context.mounted) return null;
    raw = await withProgress(context, l10n.backupDesktopReading, () async {
      return utf8.decode(await file.readAsBytes());
    });
  } on FormatException {
    if (context.mounted) showBackupMessage(context, l10n.backupErrInvalidJson);
    return null;
  } on Object catch (error) {
    debugPrint('Backup file open failed: ${error.runtimeType}');
    if (context.mounted) {
      showBackupMessage(context, l10n.backupDesktopOpenError);
    }
    return null;
  }
  if (!context.mounted) return null;
  return restoreBackupText(context, ref, raw);
}

/// Runs the same preview and restore for file, paste, and onboarding.
Future<int?> restoreBackupText(
  BuildContext context,
  WidgetRef ref,
  String raw,
) async {
  final l10n = AppLocalizations.of(context);
  final importer = ref.read(importBackupProvider);
  final inspected = await importer.inspect(raw);
  if (!context.mounted) return null;
  switch (inspected) {
    case Err(:final error):
      debugPrint('Backup import rejected: $error');
      showBackupMessage(context, backupImportErrorMessage(l10n, error));
      return null;
    case Ok(:final value):
      if (value.isEmpty) {
        showBackupMessage(context, l10n.moreBackupEmpty);
        return null;
      }
      if (!await confirmRestore(context, ref, value)) return null;
      if (!context.mounted) return null;
  }

  final result = await withProgress(
    context,
    l10n.importingProgress,
    () => importer.call(raw),
  );
  if (!context.mounted) return null;
  switch (result) {
    case Ok(:final value):
      return value;
    case Err(:final error):
      debugPrint('Backup import failed: $error');
      showBackupMessage(context, backupImportErrorMessage(l10n, error));
      return null;
  }
}

void showBackupMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

/// Localized, user-facing text for a [BackupImportError].
String backupImportErrorMessage(AppLocalizations l10n, BackupImportError e) =>
    switch (e.failure) {
      BackupImportFailure.empty => l10n.backupErrEmpty,
      BackupImportFailure.invalidJson => l10n.backupErrInvalidJson,
      BackupImportFailure.notBackup => l10n.backupErrNotBackup,
      BackupImportFailure.newerVersion => l10n.backupErrNewerVersion,
      BackupImportFailure.unrecognized => l10n.backupErrUnrecognized,
      BackupImportFailure.invalidData => l10n.backupErrInvalidData,
      BackupImportFailure.remindersNotRefreshed => l10n.backupErrReminders,
      BackupImportFailure.restoreFailed => l10n.backupErrRestoreFailed,
    };

/// Asks before a restore, and on a device that syncs saves a backup of what
/// is here first: the restored rows are written as new changes, so they
/// reach every synced device and win there (ADR 0020 §9). Returns whether to
/// go on; false when the person declined, or the backup was not saved (they
/// are told, and nothing changed).
Future<bool> confirmRestore(
  BuildContext context,
  WidgetRef ref,
  BackupPreview preview,
) async {
  final l10n = AppLocalizations.of(context);
  var synced = true; // Ask for the backup when it cannot be told.
  try {
    synced = await ref.read(syncStoreProvider).state() != null;
  } on Object {
    // The safe answer stands.
  }
  if (!context.mounted) return false;
  final note = synced
      ? '${l10n.syncRestoreAllDevices}\n\n'
            '${safetyBackupWhere(l10n, ref.read(safetyBackupProvider).folder)}'
      : null;
  final confirmed = await confirmImport(context, preview, syncNote: note);
  if (confirmed != true || !context.mounted) return false;
  if (!synced) return true;
  try {
    await saveSafetyBackup(
      context,
      ref,
      savedBody: l10n.syncSafetyBackupSavedBody,
    );
    return context.mounted;
  } on Object catch (error) {
    debugPrint('Backup before restore failed: ${error.runtimeType}');
    if (context.mounted) showBackupMessage(context, l10n.syncReplaceNoBackup);
    return false;
  }
}

/// [syncNote], when the device syncs, says the restore reaches every synced
/// device and where the backup made first goes.
Future<bool?> confirmImport(
  BuildContext context,
  BackupPreview p, {
  String? syncNote,
}) {
  final l10n = AppLocalizations.of(context);
  final parts = <String>[
    if (p.items > 0) l10n.backupCountItems(p.items),
    if (p.projects > 0) l10n.backupCountProjects(p.projects),
    if (p.contexts > 0) l10n.backupCountContexts(p.contexts),
    if (p.areas > 0) l10n.backupCountAreas(p.areas),
    if (p.attachments > 0) l10n.backupCountAttachments(p.attachments),
    if (p.referenceSections > 0)
      l10n.backupReferenceSections(p.referenceSections),
    if (p.somedaySections > 0) l10n.backupSomedaySections(p.somedaySections),
    if (p.reviews > 0) l10n.backupCountReviews(p.reviews),
  ];
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.importConfirmTitle),
      content: Text(
        [
          l10n.importConfirmBody(parts.join(', ')),
          ?syncNote,
        ].join('\n\n'),
      ),
      actions: [
        TextButton(
          autofocus: isDesktop,
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.importButton),
        ),
      ],
    ),
  );
}

/// Stateful so the Import button stays disabled until there is non-blank
/// text, and so dismissal uses the dialog's own Navigator (not the shell
/// route's, which previously caused a black screen).
class PasteBackupDialog extends StatefulWidget {
  const PasteBackupDialog({super.key});
  @override
  State<PasteBackupDialog> createState() => _PasteBackupDialogState();
}

class _PasteBackupDialogState extends State<PasteBackupDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasText = _ctrl.text.trim().isNotEmpty;
    return AlertDialog(
      title: Text(l10n.importFromPasteTitle),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        minLines: 6,
        maxLines: 10,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(hintText: l10n.pasteBackupHint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: hasText
              ? () => Navigator.of(context).pop(_ctrl.text)
              : null,
          child: Text(l10n.importButton),
        ),
      ],
    );
  }
}

/// A short, offline explanation of what folder backup does and how to move
/// to another device with it.
Future<void> showBackupHowItWorks(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  final scheme = Theme.of(context).colorScheme;
  return showAdaptiveSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.backupHowTitle,
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
            ),
            for (final text in [
              l10n.backupHowSaves,
              l10n.backupHowSync,
              l10n.backupHowMove,
            ]) ...[
              const SizedBox(height: 12),
              Text(
                text,
                style: TextStyle(color: scheme.onSurfaceVariant, height: 1.35),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
