import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../domain/calendar_slot.dart';
import '../../domain/entities/entities.dart';
import '../item_edit/sections.dart';
import 'item_list_selection.dart';

/// Asks for a new due date for [item] with the editor's own pickers (a day
/// alone for an all-day Calendar item, a day and a time otherwise) and saves
/// it. Beside the desktop inspector, a change to the open item goes through
/// its editor, so the draft is saved first and keeps the new date (see
/// [runItemListAction]). Does nothing when the picker is dismissed.
Future<void> pickAndSetDueDate(
  BuildContext context,
  WidgetRef ref,
  Item item,
) async {
  final picked = isAllDayCalendarItem(item)
      ? await pickDateOnly(
          context,
          ref,
          initial: item.dueAt,
          excludeId: item.id,
        )
      : await pickDateTime(
          context,
          ref,
          initial: item.dueAt,
          excludeId: item.id,
        );
  if (picked == null) return;
  final save = ref.read(saveItemProvider);
  Future<void> write(Item? latest) =>
      save((latest ?? item).copyWith(dueAt: picked));
  await (context.mounted
      ? runItemListAction(context, ref, item.id, write)
      : write(null));
}
