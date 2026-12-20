import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform_capabilities.dart';
import '../../app/theme.dart';
import '../../application/providers.dart';
import '../../domain/entities/entities.dart';
import '../../domain/project_next_step.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/localized_entity_labels.dart';
import '../common/project_display_labels.dart';
import 'project_table_controller.dart';

/// Least height of a phone project row: one line, and a full tap target.
const projectListRowHeight = 48.0;

/// From this text scale up (iOS accessibility sizes, Android's largest),
/// a phone project row puts its count under a two-line title rather than
/// beside a one-line one.
const projectListStackedTextScale = 1.6;

/// Side of the project mark that leads a row.
const _markSize = 10.0;

/// Open next actions in a project's items. Waiting, someday, reference and
/// calendar items are not actions the user can do now, so they are excluded
/// from the count shown on the project row.
int projectNextActionCount(Map<ItemStatus, int> counts) =>
    counts[ItemStatus.nextAction] ?? 0;

/// One project in the phone Projects list: a small mark in the project
/// colour, the title on one line, and a quiet count of next actions. A
/// project with nothing moving it ([ProjectNextState.stalled], as the
/// desktop table and sidebar decide it) has an outlined red mark and says
/// "No next action" instead; a project waiting on someone shows an
/// hourglass. The outcome is on the project's own page.
///
/// With [showStatus], a project that is not active names its status (on
/// hold, someday, done or dropped) in place of the count, for find results
/// listed outside their sections.
class ProjectListRow extends ConsumerWidget {
  const ProjectListRow({
    required this.project,
    required this.onTap,
    this.selected = false,
    this.showStatus = false,
    this.titleKey,
    super.key,
  });

  final Project project;
  final VoidCallback onTap;
  final bool selected;
  final bool showStatus;
  final Key? titleKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final active = project.status == ProjectStatus.active;
    // Active projects already sit beneath their Area heading.
    final title = active
        ? project.title
        : ref.watch(
                projectDisplayLabelsProvider(
                  l10n,
                ).select((labels) => labels[project.id]?.text),
              ) ??
              project.title;
    final counts =
        ref.watch(
          projectStatusCountsProvider.select(
            (all) => all.valueOrNull?[project.id],
          ),
        ) ??
        const <ItemStatus, int>{};
    final state = ref.watch(
      projectNextSummariesProvider.select(
        (all) => all.valueOrNull?[project.id]?.state,
      ),
    );
    final stalled = active && state == ProjectNextState.stalled;
    final nextCount = projectNextActionCount(counts);
    final waiting =
        active &&
        (state == ProjectNextState.awaiting ||
            (counts[ItemStatus.waiting] ?? 0) > 0);

    // The GTD colours, or the scheme's where a theme has none.
    final gtd = Theme.of(context).extension<GtdColors>();
    final muted = textTheme.bodySmall?.copyWith(
      fontSize: 12.5,
      color: scheme.onSurfaceVariant,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    Widget? trailing;
    if (!active) {
      if (showStatus) {
        trailing = Text(project.status.sectionLabel(l10n), style: muted);
      }
    } else if (stalled) {
      trailing = Text(
        l10n.projectsFilterNoNextAction,
        style: muted?.copyWith(
          color: scheme.error,
          fontWeight: FontWeight.w500,
        ),
      );
    } else if (waiting || nextCount > 0) {
      trailing = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (waiting)
            Tooltip(
              message: l10n.projectAwaitingTooltip,
              child: Icon(
                Icons.hourglass_bottom_rounded,
                size: 14,
                color: gtd?.waiting ?? scheme.tertiary,
              ),
            ),
          if (waiting && nextCount > 0) const SizedBox(width: 6),
          if (nextCount > 0)
            Flexible(
              child: Text(
                l10n.projectNextShort(nextCount),
                style: muted,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      );
    }

    // A project with no next action is drawn as an outline: a place still
    // to be filled.
    final mark = Container(
      width: _markSize,
      height: _markSize,
      decoration: BoxDecoration(
        color: stalled
            ? null
            : active
            ? (gtd?.project ?? scheme.primary).withValues(alpha: 0.85)
            : scheme.outlineVariant,
        border: stalled ? Border.all(color: scheme.error, width: 1.5) : null,
        borderRadius: BorderRadius.circular(3),
      ),
    );

    final size = isDesktop ? 13.0 : 15.0;
    final titleStyle = textTheme.bodyLarge?.copyWith(
      fontSize: size,
      fontWeight: FontWeight.w500,
      color: selected
          ? scheme.onSecondaryContainer
          : active
          ? null
          : scheme.onSurfaceVariant,
    );
    Widget titleText({required int maxLines}) => Text(
      title,
      key: titleKey,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: titleStyle,
    );
    // At accessibility text sizes one line cannot hold a title beside its
    // count: the title gets two lines of its own, the count goes under it.
    final scaler = MediaQuery.textScalerOf(context);
    final stacked = scaler.scale(size) / size >= projectListStackedTextScale;
    final markTop = math.max(
      0.0,
      (scaler.scale(size) * (titleStyle?.height ?? 1.4) - _markSize) / 2,
    );

    return Semantics(
      selected: selected,
      button: !selected,
      child: Material(
        color: selected ? scheme.secondaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: selected ? null : onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: isDesktop ? 34 : projectListRowHeight,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: isDesktop ? 5 : 8,
              ),
              child: stacked
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Level with the title's first line.
                        Padding(
                          padding: EdgeInsets.only(top: markTop),
                          child: ExcludeSemantics(child: mark),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              titleText(maxLines: 2),
                              if (trailing != null) ...[
                                const SizedBox(height: 2),
                                DefaultTextStyle.merge(
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  child: trailing,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) => Row(
                        children: [
                          ExcludeSemantics(child: mark),
                          const SizedBox(width: 12),
                          Expanded(child: titleText(maxLines: 1)),
                          if (trailing != null) ...[
                            const SizedBox(width: 12),
                            // The title takes the rest of the row; a long
                            // translation is cut short instead of crowding
                            // the title out.
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: constraints.maxWidth * 0.4,
                              ),
                              child: DefaultTextStyle.merge(
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                child: trailing,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A history section (On hold, Someday, Completed, Dropped) folded to one
/// row: its name, how many projects it holds, and a chevron. Tapping it
/// unfolds the section in place, or folds it again.
///
/// [table] is the desktop table's form, in its heading style; otherwise the
/// phone list's.
class ProjectsFoldHeading extends StatelessWidget {
  const ProjectsFoldHeading({
    required this.label,
    required this.count,
    required this.open,
    required this.onToggle,
    this.table = false,
    super.key,
  });

  final String label;
  final int count;
  final bool open;
  final VoidCallback onToggle;
  final bool table;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final material = MaterialLocalizations.of(context);
    final color = scheme.onSurfaceVariant;
    final TextStyle labelStyle = table
        ? TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)
        : TextStyle(
            fontSize: 11.5,
            letterSpacing: 0.6,
            fontWeight: FontWeight.w600,
            color: color,
          );
    return Padding(
      padding: table
          ? const EdgeInsets.fromLTRB(0, 10, 0, 0)
          : const EdgeInsets.only(top: 2),
      child: Semantics(
        button: true,
        header: true,
        expanded: open,
        onTapHint: open
            ? material.expandedIconTapHint
            : material.collapsedIconTapHint,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onToggle,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: table ? 32 : 44),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: table ? 12 : 0),
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      table ? label : label.toUpperCase(),
                      style: labelStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$count',
                    style: labelStyle.copyWith(
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 2),
                  ExcludeSemantics(
                    child: Icon(
                      open ? Icons.expand_more : Icons.chevron_right,
                      size: 18,
                      color: color,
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
