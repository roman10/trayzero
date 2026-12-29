import 'package:material_ui/material_ui.dart';

import '../../core/platform_capabilities.dart';
import '../../domain/entities/entities.dart';
import '../../domain/project_sequence.dart';
import 'item_card.dart';
import 'item_row.dart';

export 'item_row.dart'
    show ItemRowAction, ItemRowDueLabel, ItemRowSecondary;

/// One item in a list: the dense [ItemRow] on desktop, the [ItemCard] on
/// phones and tablets. The one place lists switch between the two; the
/// row-only settings ([secondary], [actions], [dueColumn]) do nothing on a
/// card.
class ItemListTile extends StatelessWidget {
  const ItemListTile({
    required this.item,
    this.onTap,
    this.tapLabel,
    this.onComplete,
    this.onDelete,
    this.onMoveToProject,
    this.showPriority = false,
    this.showContext = true,
    this.showProject = true,
    this.areaQualifier,
    this.selectionMode = false,
    this.highlighted = false,
    this.selected = false,
    this.onToggleSelected,
    this.onStartSelection,
    this.onToggleFocus,
    this.hiddenTagId,
    this.projectStep,
    this.referenceSection,
    this.secondary = ItemRowSecondary.project,
    this.actions = const [],
    this.dueColumn = true,
    this.dueLabel,
    this.ringColor,
    this.fixedHeight = false,
    this.focusNode,
    super.key,
  });

  final Item item;
  final VoidCallback? onTap;

  /// See [ItemRow.tapLabel]; rows only.
  final String? tapLabel;
  final VoidCallback? onComplete;
  final VoidCallback? onDelete;
  final VoidCallback? onMoveToProject;
  final bool showPriority;
  final bool showContext;
  final bool showProject;
  final String? areaQualifier;
  final bool selectionMode;
  final bool highlighted;
  final bool selected;
  final VoidCallback? onToggleSelected;
  final VoidCallback? onStartSelection;
  final VoidCallback? onToggleFocus;
  final String? hiddenTagId;
  final ProjectStepState? projectStep;
  final String? referenceSection;
  final ItemRowSecondary secondary;
  final List<ItemRowAction> actions;

  /// See [ItemRow.dueColumn].
  final bool dueColumn;

  /// See [ItemRow.dueLabel]; rows only.
  final ItemRowDueLabel? dueLabel;

  /// See [ItemRow.ringColor]; rows only.
  final Color? ringColor;

  /// See [ItemRow.fixedHeight]; rows only.
  final bool fixedHeight;
  final FocusNode? focusNode;

  /// Whether lists show dense rows (desktop) rather than cards.
  static bool get dense => isDesktop;

  /// The space between two items: cards stand apart, rows sit together.
  static double get gap => dense ? 0 : 8;

  @override
  Widget build(BuildContext context) => dense
      ? ItemRow(
          item: item,
          onTap: onTap,
          tapLabel: tapLabel,
          onComplete: onComplete,
          onDelete: onDelete,
          onMoveToProject: onMoveToProject,
          showPriority: showPriority,
          showContext: showContext,
          showProject: showProject,
          areaQualifier: areaQualifier,
          selectionMode: selectionMode,
          highlighted: highlighted,
          selected: selected,
          onToggleSelected: onToggleSelected,
          onStartSelection: onStartSelection,
          onToggleFocus: onToggleFocus,
          hiddenTagId: hiddenTagId,
          projectStep: projectStep,
          referenceSection: referenceSection,
          secondary: secondary,
          actions: actions,
          dueColumn: dueColumn,
          dueLabel: dueLabel,
          ringColor: ringColor,
          fixedHeight: fixedHeight,
          focusNode: focusNode,
        )
      : ItemCard(
          item: item,
          onTap: onTap,
          onComplete: onComplete,
          onDelete: onDelete,
          onMoveToProject: onMoveToProject,
          showPriority: showPriority,
          showContext: showContext,
          showProject: showProject,
          areaQualifier: areaQualifier,
          selectionMode: selectionMode,
          highlighted: highlighted,
          selected: selected,
          onToggleSelected: onToggleSelected,
          onStartSelection: onStartSelection,
          onToggleFocus: onToggleFocus,
          hiddenTagId: hiddenTagId,
          projectStep: projectStep,
          referenceSection: referenceSection,
          focusNode: focusNode,
        );
}

/// A small group header in a dense desktop list ("@phone 3", "Overdue 2"):
/// the group's name, then its count, quieter.
class ItemListHeader extends StatelessWidget {
  const ItemListHeader({
    required this.label,
    this.count,
    this.detail,
    this.color,
    super.key,
  });

  final String label;

  /// Shown as a plain number after the label.
  final int? count;

  /// Shown instead of [count] when the number needs words ("2 past due").
  final String? detail;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final trailing = detail ?? count?.toString();
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(10, 12, 10, 4),
      child: Semantics(
        header: true,
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: label,
                style: TextStyle(
                  color: color ?? scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (trailing != null) ...[
                const TextSpan(text: '  '),
                TextSpan(
                  text: trailing,
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ],
          ),
          style: const TextStyle(fontSize: 12),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
