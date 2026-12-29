import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import 'adaptive_workspace.dart';
import 'item_batch_actions.dart';
import 'item_list_selection.dart';

/// The batch panel's width at 1x text: the desktop inspector's least width.
const itemListBatchPanelWidth = 320.0;

/// The least width of a list beside the batch panel at 1x text, as beside
/// the inspector.
const _listMinWidth = 400.0;

/// A desktop list on its own with the batch panel beside it while rows are
/// selected together (see [ItemListSelection.batch]); just the list
/// otherwise. The list keeps its place in the tree either way, so its
/// scroll position and focus survive. In a window too narrow for both the
/// panel shows alone, as the inspector does.
///
/// With an item open, `ItemWorkspace` shows the panel in the inspector's
/// place instead.
class ItemListBatchPane extends StatelessWidget {
  const ItemListBatchPane({
    required this.selection,
    required this.child,
    super.key,
  });

  final ItemListSelection selection;
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Set<String>>(
    valueListenable: selection.batch,
    builder: (context, batch, _) => LayoutBuilder(
      builder: (context, constraints) {
        final batching = batch.isNotEmpty;
        final scale = math.max(
          1.0,
          MediaQuery.textScalerOf(context).scale(14) / 14,
        );
        final wide = hasWorkspaceRoom(
          context,
          constraints,
          primaryWidth: _listMinWidth,
          detailWidth: itemListBatchPanelWidth,
        );
        final double listWidth;
        if (!batching) {
          listWidth = constraints.maxWidth;
        } else if (wide) {
          listWidth =
              constraints.maxWidth - itemListBatchPanelWidth * scale - 1;
        } else {
          listWidth = 0;
        }
        final hidden = listWidth == 0;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: listWidth,
              child: Offstage(
                offstage: hidden,
                child: ExcludeFocus(excluding: hidden, child: child),
              ),
            ),
            if (batching) ...[
              SizedBox(
                width: hidden ? 0 : 1,
                child: ColoredBox(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              Expanded(
                child: FocusTraversalGroup(
                  child: Material(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    child: ItemListBatchPanel(selection: selection),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    ),
  );
}

/// The inspector's content while two or more rows are selected together:
/// how many, and what to do to all of them at once. Each action is offered
/// only when every selected item's status allows it; Delete asks first.
/// Each change is one step with one Undo for the whole batch, as the
/// Inbox's bulk actions are.
class ItemListBatchPanel extends ConsumerWidget {
  const ItemListBatchPanel({required this.selection, super.key});

  final ItemListSelection selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ValueListenableBuilder<Set<String>>(
        valueListenable: selection.batch,
        builder: (context, batch, _) => _build(context, ref, batch.toList()),
      );

  Widget _build(BuildContext context, WidgetRef ref, List<String> ids) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = AppLocalizations.of(context);
    final byId = {
      for (final item
          in ref.watch(reviewItemsProvider).valueOrNull ?? const <Item>[])
        item.id: item,
    };
    final items = [for (final id in ids) ?byId[id]];
    final count = ids.length;
    final actions = ItemBatchActions(
      context: context,
      ref: ref,
      items: items,
      count: count,
      run: selection.runBatch,
      // The list's sections, where it has them (Someday / Maybe, ADR 0025).
      moveToSection: selection.moveToSection == null
          ? null
          : () => selection.moveToSection!(selection.batch.value.toList()),
    ).all();

    Widget action(
      IconData icon,
      String label,
      Future<void> Function() onPressed, {
      Color? color,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          alignment: AlignmentDirectional.centerStart,
          foregroundColor: color,
          minimumSize: const Size.fromHeight(40),
        ),
        onPressed: () => onPressed(),
        icon: Icon(icon, size: 18),
        label: Text(label),
      ),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l.batchActionsLabel(count),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                l.selectionCountTitle(count),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 20),
            for (final a in actions)
              action(
                a.icon,
                a.label,
                a.onPressed,
                color: a.destructive ? scheme.error : null,
              ),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: selection.clearBatch,
                child: Text(l.batchClearSelection),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
