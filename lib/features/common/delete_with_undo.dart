import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../application/settle_reminders.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import 'item_list_selection.dart';
import 'undo_snack_bar.dart';

/// Moves [itemId] to the trash and shows an "Undo" snackbar. Undo restores the
/// item exactly as it was and re-arms its reminders; once the snackbar closes
/// without Undo the item (and its attachment files) is permanently deleted.
///
/// Use this from list screens in place of calling `deleteItemProvider`
/// directly, so a delete is never silent and never instantly irreversible.
///
/// Beside the desktop inspector, deleting the open item first moves the
/// inspector on (see [runItemListAction]).
Future<void> deleteWithUndo(
  BuildContext context,
  WidgetRef ref,
  String itemId,
) => runItemListAction(
  context,
  ref,
  itemId,
  (_) => deleteManyWithUndo(context, ref, [itemId]),
  removesItem: true,
);

/// Batch variant of [deleteWithUndo]: one snackbar, one Undo for all [itemIds].
Future<void> deleteManyWithUndo(
  BuildContext context,
  WidgetRef ref,
  List<String> itemIds,
) async {
  if (itemIds.isEmpty) return;
  final messenger = ScaffoldMessenger.of(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final trash = ref.read(trashItemProvider);
  final purge = ref.read(purgeTrashProvider);
  final save = ref.read(saveItemProvider);

  final snapshots = await trash.writeMany(itemIds);
  if (snapshots.isEmpty) return;
  if (!context.mounted) {
    // Nowhere to show Undo; finish the delete now, reminders included.
    await purge(ids: [for (final s in snapshots) s.id]);
    return;
  }
  offerTrashUndo(
    messenger,
    container,
    snapshots,
    reconcileReminders: () =>
        save.reconcileStored([for (final s in snapshots) s.id]),
  );
}

/// Shows the "Undo" snackbar for items just moved to Trash, given as they were
/// before, and deletes them for good once it closes without Undo. Calls
/// [onRestored] after an Undo.
///
/// [reconcileReminders] is the reminder work the trashing still owes. The
/// snackbar does not wait for it; an Undo and the purge do.
void offerTrashUndo(
  ScaffoldMessengerState messenger,
  ProviderContainer container,
  List<Item> snapshots, {
  Future<void> Function()? onRestored,
  Future<void> Function()? reconcileReminders,
}) {
  final reminders = reconcileReminders == null
      ? Future<void>.value()
      : settleReminders(reconcileReminders);
  // The snackbar can outlive the screen that showed it: resolve everything
  // the callbacks need up front.
  final restore = container.read(restoreTrashedItemProvider);
  final purge = container.read(purgeTrashProvider);
  final context = messenger.context;
  final l10n = AppLocalizations.of(context);
  final trashedIds = [for (final s in snapshots) s.id];
  messenger.hideCurrentSnackBar();
  unawaited(
    messenger
        .showSnackBar(
          undoSnackBar(
            context,
            message: l10n.deletedItemsSnackbar(snapshots.length),
            onUndo: () async {
              final restored = await restore.writeMany(snapshots);
              await reminders;
              await settleReminders(() => restore.reconcileReminders(restored));
              await onRestored?.call();
            },
          ),
        )
        .closed
        .then((reason) async {
          // Purge only re-checks `trashed`, so an Undone item is never touched.
          if (reason != SnackBarClosedReason.action) {
            await reminders;
            await purge(ids: trashedIds);
          }
        })
        .catchError((Object _) {
          // Best effort: leftovers are swept on next launch.
        }),
  );
}
