import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../shell/desktop_toolbar.dart' show ShellAppBar;
import 'item_batch_actions.dart';
import 'item_selection.dart';

/// The app bar while rows of a phone or tablet list are picked, as the
/// Inbox's: how many, Close, and Select all.
PreferredSizeWidget itemSelectionAppBar(
  BuildContext context, {
  required ItemSelection selection,
  required List<Item> items,
}) {
  final l = AppLocalizations.of(context);
  final allPicked = items.isNotEmpty && selection.count == items.length;
  final toggleAllLabel = allPicked ? l.selectNone : l.selectAll;
  return AppBar(
    leading: IconButton(
      tooltip: l.cancel,
      icon: const Icon(Icons.close),
      onPressed: selection.exit,
    ),
    title: Text(l.selectionCountTitle(selection.count)),
    actions: [
      // At large text the label would push the count out of the bar.
      if (MediaQuery.textScalerOf(context).scale(14) > 14 * 1.5)
        IconButton(
          tooltip: toggleAllLabel,
          icon: Icon(allPicked ? Icons.deselect : Icons.select_all),
          onPressed: () => selection.toggleAll(items),
        )
      else
        TextButton(
          onPressed: () => selection.toggleAll(items),
          child: Text(toggleAllLabel),
        ),
    ],
  ).inShell(context);
}

/// Content beside the rows being picked: still in place, so nothing moves
/// under the finger, but dimmed and out of reach until picking ends.
class SelectionInactive extends StatelessWidget {
  const SelectionInactive({
    required this.inactive,
    required this.child,
    super.key,
  });

  final bool inactive;
  final Widget child;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    excluding: inactive,
    child: ExcludeFocus(
      excluding: inactive,
      child: IgnorePointer(
        ignoring: inactive,
        child: Opacity(opacity: inactive ? 0.4 : 1, child: child),
      ),
    ),
  );
}

/// What to do to the [picked] rows of a phone or tablet list: the desktop
/// batch panel's actions as a bar in thumb reach, labelled as the Inbox's.
/// It scrolls sideways, so large text and long lists of actions fit.
class ItemSelectionActionBar extends ConsumerWidget {
  const ItemSelectionActionBar({
    required this.picked,
    required this.onDone,
    this.moveToSection,
    super.key,
  });

  /// The bar of [selection] over the rows of [items].
  ItemSelectionActionBar.of(
    ItemSelection selection,
    List<Item> items, {
    super.key,
  }) : picked = selection.pickedIn(items),
       onDone = selection.exit,
       moveToSection = null;

  final List<Item> picked;

  /// Ends picking. Called before an action writes, so a second tap can't run
  /// it twice; a cancelled picker or dialog keeps the rows picked.
  final VoidCallback onDone;
  final VoidCallback? moveToSection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final actions = ItemBatchActions(
      context: context,
      ref: ref,
      items: picked,
      count: picked.length,
      run: (action) async {
        final ids = [for (final item in picked) item.id];
        onDone();
        await action(ids);
      },
      moveToSection: moveToSection,
    ).all();
    final ordered = [
      ...actions.take(1),
      ...actions.skip(1).where((a) => a.setsDate),
      ...actions.skip(1).where((a) => !a.setsDate),
    ];
    return BottomAppBar(
      height: 56 + MediaQuery.textScalerOf(context).scale(14) * 1.5,
      child: picked.isEmpty
          ? Center(
              child: Text(
                l.selectItemsHint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final action in ordered)
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        foregroundColor: action.destructive
                            ? scheme.error
                            : null,
                      ),
                      onPressed: action.onPressed,
                      icon: Icon(action.icon, size: 22),
                      label: Text(action.shortLabel),
                    ),
                ],
              ),
            ),
    );
  }
}
