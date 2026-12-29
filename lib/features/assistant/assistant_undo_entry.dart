import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/assistant/assistant_controller.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/delete_with_undo.dart';
import '../common/undo_snack_bar.dart';
import '../common/write_beside_editor.dart';

/// Undoes [entries] of the activity log, newest first, and says what stayed.
/// Captured Items go to Trash with its usual Undo. Safe to call when the
/// caller's page is gone by the time it finishes.
Future<void> undoAssistantEntries(
  BuildContext context,
  List<int> entries,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final writes = container.read(assistantWritesProvider);
  var done = false;
  var kept = 0;
  for (final entry in entries.reversed) {
    try {
      final undone = await writes.undo(
        entry,
        besideEditor: (id, write) => writeBesideEditor(container, id, write),
      );
      done |= undone.done;
      kept += undone.kept;
      if (undone.trashed.isNotEmpty && messenger.mounted) {
        offerTrashUndo(
          messenger,
          container,
          undone.trashed,
          onRestored: () => writes.restored(entry),
        );
      }
    } catch (e) {
      debugPrint('[assistant] undo FAILED: $e');
    }
  }
  if (!messenger.mounted || (done && kept == 0)) return;
  final l10n = AppLocalizations.of(messenger.context);
  messenger.showSnackBar(
    undoSnackBar(
      messenger.context,
      message: done
          ? l10n.assistantsChangesKept(kept)
          : l10n.assistantsActivityCantUndo,
    ),
  );
}
