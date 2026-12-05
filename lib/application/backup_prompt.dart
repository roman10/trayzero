import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../core/folder_backup.dart';
import '../core/platform_capabilities.dart';
import '../features/settings/settings_controller.dart';
import 'automatic_folder_backup.dart';
import 'providers.dart';

/// Kept (non-trashed) items needed before offering automatic backups. The
/// seeded sample adds a handful, so 20 means the user has captured real
/// material. Unlike "first inbox zero" it fires for people who never empty
/// the inbox, and it does not compete with the store-review prompt, which
/// already claims inbox zero as its moment.
const backupPromptMinItems = 20;

/// Pure gate for the one-time prompt. A folder that was ever chosen counts as
/// "already decided", even if automatic backups were later switched off.
bool shouldShowBackupPrompt({
  required bool done,
  required BackupFolder? folder,
  required int keptItems,
}) => !done && folder == null && keptItems >= backupPromptMinItems;

/// How stale a desktop manual backup may get before the nudge returns, and
/// how long dismissing the nudge snoozes it.
const desktopBackupPromptInterval = Duration(days: 7);

/// Pure gate for the recurring desktop nudge. Desktop has no automatic folder
/// backups, so it asks for a manual "Save backup…" when the library holds
/// real material and was never saved, or not within
/// [desktopBackupPromptInterval]. Dismissing snoozes for the same interval.
bool shouldShowDesktopBackupPrompt({
  required DateTime? lastSaved,
  required DateTime? snoozedAt,
  required int keptItems,
  required DateTime now,
}) {
  bool recent(DateTime? at) =>
      at != null && now.difference(at) < desktopBackupPromptInterval;
  return keptItems >= backupPromptMinItems &&
      !recent(lastSaved) &&
      !recent(snoozedAt);
}

final backupPromptVisibleProvider = Provider<bool>((ref) {
  if (isDesktop) {
    return shouldShowDesktopBackupPrompt(
      lastSaved: ref.watch(desktopBackupLastSavedProvider),
      snoozedAt: ref.watch(desktopBackupPromptSnoozedProvider),
      keptItems: ref.watch(keptItemCountProvider).valueOrNull ?? 0,
      now: ref.watch(clockProvider).now(),
    );
  }
  return shouldShowBackupPrompt(
    done: ref.watch(backupPromptDoneProvider),
    folder: ref.watch(automaticFolderBackupProvider).settings.folder,
    keptItems: ref.watch(keptItemCountProvider).valueOrNull ?? 0,
  );
});
