import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/gen/app_localizations.dart';
import '../shell/desktop_toolbar.dart' show DesktopShellScope;
import 'project_table_controller.dart';
import 'projects_table_filter.dart';

/// Narrowest list pane that has room for the table's columns. Narrower
/// panes (a phone, or the list beside an open project) keep the card list.
const projectsTableMinWidth = 640.0;

/// Height of one table row at normal text size; rows grow with larger text.
const projectsTableRowHeight = 36.0;

/// Room between the table's columns.
const projectsColumnGap = 20.0;

/// The Next action column starts this far inside its cell, so the editor's
/// box can reach back past the circle to it, and the header and rows share
/// one left edge.
const projectsNextInset = 10.0;

/// What leads a next action: a tap target for the circle that completes it,
/// the plus of a blank or the hourglass of a wait (the 16px mark sits in the
/// middle of it), then a small gap. A next action's text starts
/// [projectsNextTextInset] into the column in the row, the field and the
/// header alike.
const projectsMarkBox = 28.0;
const projectsMarkGap = 5.0;
const projectsMarkInset = projectsNextInset - (projectsMarkBox - 16) / 2;
const projectsNextTextInset =
    projectsMarkInset + projectsMarkBox + projectsMarkGap;

/// Width of the "more" button at the end of a row.
const projectsMoreWidth = 28.0;

/// The columns of the table, shared by its header and rows: project and
/// outcome, next action, the optional due date, and the row's menu button.
class ProjectsGridRow extends StatelessWidget {
  const ProjectsGridRow({
    required this.project,
    required this.next,
    required this.trailing,
    this.due,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    super.key,
  });

  final Widget project;
  final Widget next;

  /// The due date, or null for a table without that column.
  final Widget? due;
  final Widget trailing;
  final CrossAxisAlignment crossAxisAlignment;

  /// Width of the due column: a date such as "Dec 31, 2026" at the text size.
  static double dueWidth(BuildContext context) =>
      96 * math.min(1.6, math.max(1.0, _scale(context)));

  static double _scale(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(14) / 14;

  @override
  Widget build(BuildContext context) {
    final due = this.due;
    return Row(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Expanded(flex: 100, child: project),
        const SizedBox(width: projectsColumnGap - projectsNextInset),
        Expanded(flex: 102, child: next),
        if (due != null) ...[
          const SizedBox(width: projectsColumnGap),
          SizedBox(width: dueWidth(context), child: due),
        ],
        const SizedBox(width: projectsColumnGap),
        SizedBox(width: projectsMoreWidth, child: trailing),
      ],
    );
  }
}

/// The table's column labels, above the list so they stay in view; and,
/// where the page has no bar of its own, the filter.
class ProjectsTableHeader extends StatelessWidget {
  const ProjectsTableHeader({required this.showDue, super.key});

  /// Whether a listed project has a due date.
  final bool showDue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: scheme.onSurfaceVariant,
      fontWeight: FontWeight.w500,
    );
    Text label(String text, {TextAlign? align}) => Text(
      text,
      style: style,
      textAlign: align,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Beside the desktop sidebar, the page's bar has the filter.
        if (!DesktopShellScope.isActive(context))
          const _FilterLine(key: Key('projects-table-summary')),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 9, 12, 8),
          child: ProjectsGridRow(
            project: label(l10n.project),
            next: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: projectsNextTextInset,
              ),
              child: label(l10n.nextAction),
            ),
            due: showDue ? label(l10n.dueDate, align: TextAlign.end) : null,
            trailing: const SizedBox.shrink(),
          ),
        ),
        Divider(height: 1, color: scheme.outlineVariant),
      ],
    );
  }
}

/// The filter in the table's own header: where there is no page bar.
class _FilterLine extends ConsumerWidget {
  const _FilterLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = ref.watch(projectsNextCountsProvider);
    if (counts == null || counts.total == 0) return const SizedBox.shrink();
    return const Padding(
      padding: EdgeInsets.fromLTRB(4, 4, 12, 4),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: ProjectsFilter(),
      ),
    );
  }
}

/// An area's name as the user wrote it, with how many projects it lists.
class ProjectsAreaHeading extends StatelessWidget {
  const ProjectsAreaHeading({
    required this.label,
    required this.count,
    super.key,
  });
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: scheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 4),
      child: Semantics(
        header: true,
        child: Text.rich(
          TextSpan(
            text: label,
            children: [
              TextSpan(
                text: '  $count',
                style: const TextStyle(
                  fontWeight: FontWeight.w400,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          style: style,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
