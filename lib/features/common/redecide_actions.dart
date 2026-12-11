import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../item_edit/sections.dart';
import 'complete_with_undo.dart';
import 'delete_with_undo.dart';
import 'item_list_selection.dart';
import 'reminder_delivery_recovery.dart';

/// Reschedule, the first re-decision: pick a new date and time for [item],
/// keeping its status. Also the desktop Do list's row menu entry.
Future<void> rescheduleItem(
  BuildContext context,
  WidgetRef ref,
  Item item,
) async {
  final picked = await pickDateTime(
    context,
    ref,
    initial: item.dueAt,
    excludeId: item.id,
  );
  if (picked == null) return;
  final save = ref.read(saveItemProvider);
  Future<void> write(Item? latest) =>
      save.call((latest ?? item).copyWith(dueAt: picked));
  // Beside the desktop inspector, rescheduling the open item goes through
  // its editor: the saved draft gets the new date, and keeps it.
  await (context.mounted
      ? runItemListAction(context, ref, item.id, write)
      : write(null));
  if (!context.mounted) return;
  await ensureReminderDeliveryReachable(context, ref);
}

/// The three GTD re-decisions for a past-due hard-landscape item:
/// reschedule (renegotiate the date), complete (it's done), or drop
/// (the commitment is no longer real). A missed date is a decision, not a
/// passive badge — so these are explicit buttons, never a swipe.
///
/// Reschedule updates the date while retaining the item’s existing status.
///
/// Shared by the Review › "Needs re-decision" bucket and the Do screen's
/// hard-landscape band so both surfaces stay behaviourally identical.
class ReDecideActions extends ConsumerWidget {
  const ReDecideActions({super.key, required this.item, this.areaQualifier});

  final Item item;
  final String? areaQualifier;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    Text actionLabel(String action) => Text(
      action,
      semanticsLabel: [action, item.title, ?areaQualifier].join(' · '),
    );
    return Wrap(
      spacing: 4,
      children: [
        TextButton.icon(
          icon: const Icon(Icons.event_repeat, size: 18),
          label: actionLabel(l10n.reschedule),
          onPressed: () => rescheduleItem(context, ref, item),
        ),
        TextButton.icon(
          icon: const Icon(Icons.check_circle_outline, size: 18),
          label: actionLabel(l10n.complete),
          onPressed: () => completeWithUndo(context, ref, item.id),
        ),
        TextButton.icon(
          icon: const Icon(Icons.delete_outline, size: 18),
          label: actionLabel(l10n.drop),
          style: TextButton.styleFrom(foregroundColor: scheme.error),
          onPressed: () => deleteWithUndo(context, ref, item.id),
        ),
      ],
    );
  }
}
