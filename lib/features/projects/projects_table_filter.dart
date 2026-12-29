import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/gen/app_localizations.dart';
import '../common/error_view.dart';
import 'project_table_controller.dart';
import 'projects_table_state.dart';

/// The Projects page's two-choice filter: "All 21" and "No next action 20".
/// Quiet counts instead of a warning; the second choice narrows the table to
/// the projects that still need one.
class ProjectsFilter extends ConsumerWidget {
  const ProjectsFilter({super.key});

  /// The filter's width on one line for [counts], so the desktop page bar
  /// can keep room for it beside the title.
  static double width(BuildContext context, ProjectsNextCounts counts) {
    final l10n = AppLocalizations.of(context);
    double choice(String label, int count) {
      final painter = TextPainter(
        text: TextSpan(
          text: '$label $count',
          style: DefaultTextStyle.of(context).style.merge(
            const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width + 2 * 10;
    }

    return choice(l10n.projectsFilterAll, counts.total) +
        2 +
        choice(l10n.projectsFilterNoNextAction, counts.noNextAction) +
        1;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final counts = ref.watch(projectsNextCountsProvider);
    if (counts == null) return const SizedBox.shrink();
    final (narrowed, saving) = ref.watch(
      projectsTableProvider.select((s) => (s.noNextActionOnly, s.saving)),
    );
    final controller = ref.read(projectsTableProvider.notifier);
    return Semantics(
      container: true,
      label: l10n.projectsFilterLabel,
      child: Wrap(
        spacing: 2,
        runSpacing: 2,
        children: [
          _FilterChoice(
            key: const Key('projects-filter-all'),
            label: l10n.projectsFilterAll,
            count: counts.total,
            selected: !narrowed,
            onPressed: saving ? null : () => controller.setFilter(false),
          ),
          _FilterChoice(
            key: const Key('projects-filter-none'),
            label: l10n.projectsFilterNoNextAction,
            count: counts.noNextAction,
            selected: narrowed,
            onPressed: saving ? null : () => controller.setFilter(true),
          ),
        ],
      ),
    );
  }
}

class _FilterChoice extends StatelessWidget {
  const _FilterChoice({
    required this.label,
    required this.count,
    required this.selected,
    required this.onPressed,
    super.key,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = TextStyle(
      fontSize: 13,
      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
    );
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: selected
            ? scheme.onSurface.withValues(alpha: 0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(7),
        child: InkWell(
          borderRadius: BorderRadius.circular(7),
          hoverColor: scheme.onSurface.withValues(alpha: 0.05),
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 28),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Center(
                widthFactor: 1,
                child: Text.rich(
                  TextSpan(
                    text: label,
                    children: [
                      TextSpan(
                        text: ' $count',
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  style: base,
                  maxLines: 1,
                  softWrap: false,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What the table says when the filter leaves nothing: every active project
/// has something moving it.
class ProjectsAllMoving extends ConsumerWidget {
  const ProjectsAllMoving({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final summaries = ref.watch(projectNextSummariesProvider);
    if (summaries.hasError) {
      return Column(
        children: [
          ErrorView(error: summaries.error, stackTrace: summaries.stackTrace),
          TextButton(
            onPressed: () =>
                ref.read(projectsTableProvider.notifier).setFilter(false),
            child: Text(l10n.projectsShowAll),
          ),
        ],
      );
    }
    if (!summaries.hasValue) {
      return const Center(child: CircularProgressIndicator());
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 96, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.projectsAllMovingTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.projectsAllMovingMessage,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            key: const Key('projects-show-all'),
            onPressed: () =>
                ref.read(projectsTableProvider.notifier).setFilter(false),
            child: Text(l10n.projectsShowAll),
          ),
        ],
      ),
    );
  }
}
