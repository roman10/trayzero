import 'package:material_ui/material_ui.dart';

import '../../application/sync/merge_join_reports.dart';
import '../../application/sync/safety_backup.dart';
import '../../l10n/gen/app_localizations.dart';

/// What joining with Merge did here (ADR 0020 §9): how many of this
/// device's items went to the other devices, how many here now have the
/// other devices' copy because it differed, and where the backup made
/// first is. A count of zero says nothing; with nothing to say it is empty.
class MergeJoinSummary extends StatelessWidget {
  const MergeJoinSummary({super.key, this.counts, this.backup});

  /// What the first sync counted; null while it runs, or when it could not
  /// run.
  final JoinCounts? counts;

  /// Where the backup went; null when none was needed.
  final BackupPlace? backup;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final counts = this.counts;
    final lines = [
      if (counts != null && counts.added > 0) l10n.syncMergeAdded(counts.added),
      if (counts != null && counts.replaced > 0)
        l10n.syncMergeReplaced(counts.replaced),
      if (backup case final backup?)
        switch (backup) {
          BackupInFolder(:final label) => l10n.syncMergeBackupInFolder(label),
          BackupSavedByPerson() => l10n.syncMergeBackupSaved,
        },
    ];
    if (lines.isEmpty) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final line in lines) ...[const SizedBox(height: 12), Text(line)],
        ],
      ),
    );
  }
}
