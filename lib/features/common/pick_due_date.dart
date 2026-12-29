import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../domain/entities/entities.dart';
import '../item_edit/sections.dart';
import 'item_list_selection.dart';

/// Asks for a new due date for [item] with the editor's own picker
/// ([pickItemDue]) and saves it. Beside the desktop inspector, a change to
/// the open item goes through its editor, so the draft is saved first and
/// keeps the new date (see [runItemListAction]). Returns false, changing
/// nothing, when the picker is dismissed.
Future<bool> pickAndSetDueDate(
  BuildContext context,
  WidgetRef ref,
  Item item,
) async {
  final picked = await pickItemDue(context, ref, item);
  if (picked == null) return false;
  final save = ref.read(saveItemProvider);
  Future<void> write(Item? latest) => save(
    (latest ?? item).copyWith(dueAt: picked.at, dueDateOnly: picked.dateOnly),
  );
  await (context.mounted
      ? runItemListAction(context, ref, item.id, write)
      : write(null));
  return true;
}
