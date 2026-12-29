import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../application/settle_reminders.dart';
import '../../domain/entities/entities.dart';
import 'undo_snack_bar.dart';
import 'write_beside_editor.dart';

/// Saves each of [items] as [change] returns it and shows one "Undo" snackbar
/// with [message] (given the batch size) that reverses the whole batch.
///
/// The batch is one save: all of it happens, or none. The snackbar does not
/// wait for the reminders; Undo waits for them before it sets its own.
///
/// Undo saves each item back as it was before the change, so fields that the
/// change cleared through the persistence invariants (such as Today focus)
/// come back too.
Future<void> changeManyWithUndo(
  BuildContext context,
  WidgetRef ref,
  List<Item> items, {
  required Item Function(Item item) change,
  required String Function(int count) message,
}) async {
  if (items.isEmpty) return;
  final messenger = ScaffoldMessenger.of(context);
  // Resolved up front so Undo still works if this screen is gone by then.
  final save = ref.read(saveItemProvider);
  final container = ProviderScope.containerOf(context);
  late final Future<void> reminders;
  final snackBar = undoSnackBar(
    context,
    message: message(items.length),
    onUndo: () async {
      // An item open in the desktop inspector reloads instead of keeping
      // a draft that would write the change back.
      var restored = const <String>[];
      await writeBesideEditors(container, [
        for (final original in items) original.id,
      ], () async => restored = await save.restoreMany(items));
      await reminders;
      await settleReminders(() => save.reconcileStored(restored));
    },
  );
  final changed = await save.writeMany([for (final i in items) change(i)]);
  reminders = settleReminders(() => save.reconcileStored(changed));
  if (!messenger.mounted) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(snackBar);
}
