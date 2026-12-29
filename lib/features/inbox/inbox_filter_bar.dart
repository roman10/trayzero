import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../common/added_by_filter_bar.dart';
import '../common/item_selection.dart';
import 'inbox_filter_controller.dart';

/// The Inbox page's "Added by" filter, above its rows. Nothing while no AI
/// assistant added any of them.
///
/// A choice drops the picks in [selection] it hides, so a bulk action only
/// ever reaches rows the person can see. While only assistants' items show,
/// it offers to pick them all ([selection] null: this list cannot pick).
class InboxFilterBar extends ConsumerWidget {
  const InboxFilterBar({required this.selection, super.key});

  final ItemSelection? selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(inboxViewProvider).valueOrNull;
    if (view == null) return const SizedBox.shrink();
    final selection = this.selection;
    return AddedByFilterBar(
      filter: view.filter,
      assistants: view.assistants,
      counts: (shown: view.items.length, total: view.total),
      onPick: (choice) {
        ref.read(inboxAddedByFilterProvider.notifier).set(choice);
        final shown = ref.read(inboxViewProvider).valueOrNull;
        if (shown != null) selection?.keepOnly(shown.items);
      },
      onSelectShown: selection == null || selection.active
          ? null
          : () => selection.enterWith(view.items),
    );
  }
}
