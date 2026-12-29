import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/platform_capabilities.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import 'checklist_box.dart';

/// Items whose checklist is open under their row or card. Kept for the visit
/// and shared by the lists, so scrolling or switching lists does not close it.
final openChecklistsProvider = StateProvider<Set<String>>((ref) => const {});

void toggleChecklist(WidgetRef ref, String itemId) => ref
    .read(openChecklistsProvider.notifier)
    .update(
      (open) => open.contains(itemId)
          ? {...open}.difference({itemId})
          : {...open, itemId},
    );

/// `1/3` on a card or row: how much of the checklist is ticked. A press opens
/// it in place; without [onPressed] it only shows the count.
class ChecklistPill extends StatelessWidget {
  const ChecklistPill({
    required this.checklist,
    required this.open,
    required this.onPressed,
    this.dense = false,
    super.key,
  });

  final Checklist checklist;
  final bool open;
  final VoidCallback? onPressed;

  /// The desktop row's size.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final color = checklist.allDone ? scheme.primary : scheme.onSurfaceVariant;
    final pill = Container(
      padding: EdgeInsetsDirectional.fromSTEB(
        dense ? 6 : 9,
        dense ? 1 : 4,
        onPressed == null ? (dense ? 6 : 9) : (dense ? 2 : 5),
        dense ? 1 : 4,
      ),
      decoration: BoxDecoration(
        color: checklist.allDone
            ? scheme.primary.withValues(alpha: .12)
            : scheme.onSurfaceVariant.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.checklist_rounded, size: dense ? 13 : 15, color: color),
          const SizedBox(width: 4),
          Text(
            '${checklist.doneCount}/${checklist.length}',
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              fontSize: dense ? 11 : 12,
              height: 1.3,
              color: color,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (onPressed != null)
            Icon(
              open ? Icons.expand_less : Icons.expand_more,
              size: dense ? 14 : 16,
              color: color,
            ),
        ],
      ),
    );
    final label =
        '${l10n.checklistTitle}, '
        '${l10n.checklistProgress(checklist.doneCount, checklist.length)}';
    if (onPressed == null) {
      return Semantics(label: label, excludeSemantics: true, child: pill);
    }
    return Semantics(
      label: label,
      button: true,
      expanded: open,
      onTap: onPressed,
      excludeSemantics: true,
      child: Tooltip(
        message: open ? l10n.checklistHide : l10n.checklistShow,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onPressed,
            child: Padding(
              // Reaches past the pill, for a thumb.
              padding: dense
                  ? EdgeInsets.zero
                  : const EdgeInsetsDirectional.fromSTEB(0, 8, 8, 8),
              child: pill,
            ),
          ),
        ),
      ),
    );
  }
}

/// A checklist to tick without opening its task: under a card or row, and
/// beside a capture being clarified.
class ChecklistInline extends ConsumerWidget {
  const ChecklistInline({required this.itemId, this.onComplete, super.key});

  final String itemId;

  /// Completes the task. Offered once everything is ticked, never done by
  /// itself: a finished list is not always a finished task.
  final VoidCallback? onComplete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final checklist = ref.watch(checklistOfProvider(itemId));
    if (checklist.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final item in checklist)
          _InlineItem(
            key: ValueKey('checklist-inline-${item.id}'),
            item: item,
            onToggle: () => _toggle(context, ref, item),
          ),
        if (checklist.allDone && onComplete != null)
          ChecklistAllTicked(onComplete: onComplete!),
      ],
    );
  }

  Future<void> _toggle(
    BuildContext context,
    WidgetRef ref,
    ChecklistItem item,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = AppLocalizations.of(context).saveError;
    try {
      await ref.read(checklistRepositoryProvider).setDone(item.id, !item.done);
    } on Object {
      if (messenger.mounted) {
        messenger.showSnackBar(SnackBar(content: Text(error)));
      }
    }
  }
}

class _InlineItem extends StatelessWidget {
  const _InlineItem({required this.item, required this.onToggle, super.key});

  final ChecklistItem item;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final dense = isDesktop;
    final base = TextStyle(
      fontSize: dense ? 12.5 : 14.5,
      height: 1.35,
      color: Theme.of(context).colorScheme.onSurface,
    );
    return Semantics(
      checked: item.done,
      label: item.title,
      onTap: onToggle,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onToggle,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: dense ? 26 : 44),
            child: Padding(
              // The box sits under the card's round button, level with the
              // first line of the text.
              padding: EdgeInsets.fromLTRB(
                dense ? 4 : 2,
                dense ? 5 : 12,
                dense ? 4 : 2,
                dense ? 4 : 12,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ChecklistBox(done: item.done, size: dense ? 15 : 20),
                  SizedBox(width: dense ? 9 : 12),
                  Expanded(
                    child: Text(
                      item.title,
                      style: checklistItemStyle(context, base, done: item.done),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "All ticked. Mark complete", after the last item.
class ChecklistAllTicked extends StatelessWidget {
  const ChecklistAllTicked({required this.onComplete, super.key});

  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.only(start: isDesktop ? 4 : 2),
      child: Wrap(
        key: const Key('checklist-all-ticked'),
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 2,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.checklistAllTicked,
              style: TextStyle(
                fontSize: isDesktop ? 12.5 : 14,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          TextButton(
            style: isDesktop
                ? TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    minimumSize: const Size(0, 28),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    textStyle: theme.textTheme.labelLarge?.copyWith(
                      fontSize: 12.5,
                    ),
                  )
                : null,
            onPressed: () {
              // Pressed once: the row leaves the list with the completion.
              unawaited(Future.sync(onComplete));
            },
            child: Text(l10n.markComplete),
          ),
        ],
      ),
    );
  }
}
