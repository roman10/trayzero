import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/providers.dart';
import '../../core/clock.dart';
import '../../core/platform_capabilities.dart';
import '../../core/result.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/readable_page_body.dart';
import '../shell/desktop_toolbar.dart' show ShellAppBar;
import 'backup_io.dart';
import 'backup_status_card.dart';
import 'folder_backup_controls.dart';
import 'settings_controller.dart';
import 'settings_tiles.dart';

/// Backup status, automatic folder backup, one-off export, and restore.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _desktopActionInProgress = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final desktop = isDesktop;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.moreBackupRestore)).inShell(context),
      body: ReadablePageBody(
        top: false,
        child: ListView(
          padding: const EdgeInsets.only(top: 4, bottom: 32),
          children: [
            if (!desktop) const BackupStatusCard(),
            SettingsGroup(
              label: l10n.backupGroupBackUp,
              children: [
                if (desktop)
                  SettingsRow(
                    icon: Icons.save_alt_outlined,
                    title: l10n.backupDesktopSave,
                    subtitle: desktopBackupLastSavedLabel(
                      l10n,
                      ref.watch(desktopBackupLastSavedProvider),
                      ref.watch(clockProvider).now(),
                    ),
                    chevron: false,
                    onTap: _desktopActionInProgress
                        ? null
                        : () => _runDesktopAction(
                            () => saveDesktopBackup(context, ref),
                          ),
                  )
                else ...[
                  const FolderBackupControls(),
                  // The iOS share sheet needs a non-empty origin in the root
                  // view. Read it from the tapped row rather than the list.
                  Builder(
                    builder: (tileContext) => SettingsRow(
                      icon: Icons.ios_share,
                      title: l10n.backupExportTitle,
                      subtitle: l10n.backupExportSubtitle,
                      chevron: false,
                      onTap: () async {
                        final box =
                            tileContext.findRenderObject() as RenderBox?;
                        final origin = (box != null && box.hasSize)
                            ? box.localToGlobal(Offset.zero) & box.size
                            : null;
                        final res = await ref
                            .read(exportBackupProvider)
                            .call(sharePositionOrigin: origin);
                        if (!tileContext.mounted) return;
                        if (res case Err(:final error)) {
                          ScaffoldMessenger.of(tileContext).showSnackBar(
                            SnackBar(
                              content: Text(l10n.exportBackupError(error)),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ],
            ),
            SettingsGroup(
              label: l10n.backupGroupRestore,
              children: [
                SettingsRow(
                  key: const ValueKey('backup_restore'),
                  icon: desktop
                      ? Icons.folder_open_outlined
                      : Icons.cloud_download_outlined,
                  title: desktop
                      ? l10n.backupDesktopOpen
                      : l10n.backupRestoreTitle,
                  subtitle: desktop
                      ? l10n.backupRestoreFromFileHint
                      : l10n.backupRestoreRowSubtitle,
                  chevron: !desktop,
                  onTap: desktop
                      ? _desktopActionInProgress
                            ? null
                            : () => _runDesktopAction(_openDesktopBackup)
                      : _onMobileRestore,
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
              child: Text(
                desktop ? l10n.backupDesktopFootnote : l10n.backupFootnote,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            if (!desktop)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: TextButton(
                    onPressed: () => showBackupHowItWorks(context),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    child: Text(l10n.backupHowItWorks),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _runDesktopAction(Future<void> Function() action) async {
    if (_desktopActionInProgress) return;
    setState(() => _desktopActionInProgress = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _desktopActionInProgress = false);
    }
  }

  Future<void> _openDesktopBackup() async {
    final count = await restoreFromDesktopFile(context, ref);
    if (count != null && mounted) {
      showBackupMessage(
        context,
        AppLocalizations.of(context).moreRestoredEntries(count),
      );
    }
  }

  Future<void> _onMobileRestore() async {
    final source = await chooseRestoreSource(context);
    if (source == null || !mounted) return;

    final String? raw;
    switch (source) {
      case RestoreSource.folder:
        // The folder screen lists, previews and confirms on its own.
        await context.push('/settings/backup/restore');
        return;
      case RestoreSource.file:
        raw = await readBackupFile();
      case RestoreSource.paste:
        raw = await showDialog<String>(
          context: context,
          builder: (_) => const PasteBackupDialog(),
        );
    }
    if (raw == null || !mounted) return;
    final count = await restoreBackupText(
      context,
      ref.read(importBackupProvider),
      raw,
    );
    if (count != null && mounted) {
      showBackupMessage(
        context,
        AppLocalizations.of(context).moreRestoredEntries(count),
      );
    }
  }
}
