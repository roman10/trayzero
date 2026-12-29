import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../application/current_time.dart';
import '../../domain/entities/entities.dart';
import '../../domain/project_next_step.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/complete_with_undo.dart';
import '../common/desktop_item_actions.dart';
import '../common/localized_dates.dart';
import '../common/localized_entity_labels.dart';
import '../common/project_display_labels.dart';
import 'project_next_action_editor.dart';
import 'project_row_menu.dart';
import 'project_table_controller.dart';
import 'projects_table.dart';
import 'projects_table_state.dart';

/// One project in the desktop table: its title and outcome on one line, the
/// work that moves it (or a blank to write it), its due date when the table
/// has that column, and a menu to put the project aside.
class ProjectTableRow extends ConsumerStatefulWidget {
  const ProjectTableRow({
    required this.project,
    required this.onTap,
    required this.selected,
    required this.showDue,
    this.showStatus = false,
    this.titleKey,
    super.key,
  });
  final Project project;
  final VoidCallback onTap;
  final bool selected;
  final bool showDue;

  /// A project that is not active names its status in the Next action
  /// column, for find results listed outside their sections.
  final bool showStatus;
  final Key? titleKey;

  @override
  ConsumerState<ProjectTableRow> createState() => _ProjectTableRowState();
}

class _ProjectTableRowState extends ConsumerState<ProjectTableRow> {
  final _blankFocus = FocusNode(debugLabel: 'Add next action');
  final _rowFocus = FocusNode(debugLabel: 'Project row');
  bool _hover = false;
  bool _focusWithin = false;
  bool _menuOpen = false;

  /// The next-action field has been on screen for this row since it opened.
  bool _editorShown = false;

  Project get _project => widget.project;
  bool get _active => _project.status == ProjectStatus.active;

  @override
  void dispose() {
    _blankFocus.dispose();
    _rowFocus.dispose();
    super.dispose();
  }

  void _addNextAction() =>
      ref.read(projectsTableProvider.notifier).open(_project.id);

  void _editorClosed() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) _blankFocus.requestFocus();
  });

  /// The circle was pressed: complete the action. A project left without a
  /// next action opens its field here instead of asking in a sheet.
  void _complete(String actionId) => completeWithUndo(
    context,
    ref,
    actionId,
    onNeedsNextStep: (project) =>
        ref.read(projectsTableProvider.notifier).open(project.id),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final project = _project;
    final id = project.id;
    // Active projects already sit beneath their Area heading.
    final title = _active
        ? project.title
        : ref.watch(
                projectDisplayLabelsProvider(
                  l10n,
                ).select((labels) => labels[id]?.text),
              ) ??
              project.title;
    final summary = ref.watch(
      projectNextSummariesProvider.select((all) => all.valueOrNull?[id]),
    );
    final blank = summary?.state == ProjectNextState.stalled;
    final writing =
        blank &&
        ref.watch(projectsTableProvider.select((s) => s.editingId == id));
    // The field closes by itself when the project gets a next action some
    // other way (Undo of a completion, a sync) while it is open.
    if (writing) {
      _editorShown = true;
    } else if (_editorShown) {
      _editorShown = false;
      if (!blank && ref.read(projectsTableProvider).editingId == id) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) ref.read(projectsTableProvider.notifier).close(id);
        });
      }
    }
    final reveal = widget.selected || _hover || _focusWithin || _menuOpen;
    final outcome = project.outcome;

    final titleStyle = textTheme.bodyMedium?.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w600,
    );
    final outcomeStyle = textTheme.bodyMedium?.copyWith(
      fontSize: 12.5,
      color: scheme.onSurfaceVariant,
    );
    final hasOutcome = outcome != null && outcome.isNotEmpty;

    final Widget projectCell = writing
        ? Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, key: widget.titleKey, style: titleStyle),
                if (hasOutcome)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Text(outcome, style: outcomeStyle),
                    ),
                  ),
              ],
            ),
          )
        : Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text.rich(
              TextSpan(
                text: title,
                style: titleStyle,
                children: [
                  if (hasOutcome) ...[
                    const WidgetSpan(
                      alignment: PlaceholderAlignment.baseline,
                      baseline: TextBaseline.alphabetic,
                      child: SizedBox(width: 10),
                    ),
                    TextSpan(text: outcome, style: outcomeStyle),
                  ],
                ],
              ),
              key: widget.titleKey,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          );

    final Widget nextCell = writing
        ? ProjectNextActionEditor(project: project, onClosed: _editorClosed)
        : Padding(
            padding: const EdgeInsetsDirectional.only(start: projectsMarkInset),
            child: _NextCell(
              summary: summary,
              project: project,
              title: title,
              statusLabel: widget.showStatus && !_active
                  ? project.status.sectionLabel(l10n)
                  : null,
              reveal: reveal,
              blankFocus: _blankFocus,
              onAdd: _addNextAction,
              onComplete: _complete,
            ),
          );

    final due = widget.showDue ? _DueCell(project: project) : null;

    final menuButton = !_active
        ? const SizedBox.shrink()
        : Opacity(
            opacity: reveal ? 1 : 0,
            child: PopupMenuButton<VoidCallback>(
              icon: const Icon(Icons.more_horiz, size: 18),
              tooltip:
                  '${MaterialLocalizations.of(context).showMenuTooltip} · $title',
              requestFocus: true,
              style: IconButton.styleFrom(
                minimumSize: const Size.square(projectsMoreWidth),
                maximumSize: const Size.square(projectsMoreWidth),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                foregroundColor: scheme.onSurfaceVariant,
              ),
              padding: EdgeInsets.zero,
              onOpened: () => setState(() => _menuOpen = true),
              onCanceled: () => setState(() => _menuOpen = false),
              onSelected: (action) {
                setState(() => _menuOpen = false);
                action();
              },
              itemBuilder: (_) => projectRowMenuItems(
                context,
                ref,
                project,
                blank: blank,
                onAddNextAction: _addNextAction,
              ),
            ),
          );

    final background = writing
        ? scheme.surfaceContainer
        : widget.selected
        ? scheme.secondaryContainer
        : Colors.transparent;

    Widget row = Material(
      color: background,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        focusNode: _rowFocus,
        borderRadius: BorderRadius.circular(8),
        hoverColor: scheme.onSurface.withValues(alpha: 0.045),
        onTap: widget.selected || writing ? null : widget.onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: projectsTableRowHeight),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              12,
              writing ? 5 : 0,
              12,
              writing ? 10 : 0,
            ),
            child: ProjectsGridRow(
              crossAxisAlignment: writing
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.center,
              project: writing
                  ? InkWell(
                      borderRadius: BorderRadius.circular(4),
                      onTap: widget.onTap,
                      child: projectCell,
                    )
                  : projectCell,
              next: nextCell,
              due: due,
              trailing: menuButton,
            ),
          ),
        ),
      ),
    );
    if (_active) {
      row = DesktopItemActions(
        onComplete: null,
        onDelete: null,
        menuItems: () => projectRowMenuItems(
          context,
          ref,
          project,
          blank: blank,
          onAddNextAction: _addNextAction,
        ),
        child: row,
      );
    }
    return Semantics(
      selected: widget.selected,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: writing ? 2 : 0),
        child: MouseRegion(
          onEnter: (_) => setState(() => _hover = true),
          onExit: (_) => setState(() => _hover = false),
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onFocusChange: (focused) => setState(() => _focusWithin = focused),
            child: row,
          ),
        ),
      ),
    );
  }
}

/// A due date, in the error colour once it has passed for an active project.
class _DueCell extends ConsumerWidget {
  const _DueCell({required this.project});
  final Project project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final due = project.dueAt;
    if (due == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final today = ref.watch(
      currentTimeProvider.select((t) => DateTime(t.year, t.month, t.day)),
    );
    final overdue =
        project.status == ProjectStatus.active &&
        DateTime(due.year, due.month, due.day).isBefore(today);
    return Text(
      DateFormat.yMMMd(l10n.dateLocaleName).format(due),
      textAlign: TextAlign.end,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        fontSize: 12.5,
        color: overdue ? scheme.error : scheme.onSurfaceVariant,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

class _NextCell extends ConsumerWidget {
  const _NextCell({
    required this.summary,
    required this.project,
    required this.title,
    required this.reveal,
    required this.blankFocus,
    required this.onAdd,
    required this.onComplete,
    this.statusLabel,
  });

  final ProjectNextSummary? summary;
  final Project project;
  final String title;

  /// Shown for a project that is not active, when set.
  final String? statusLabel;
  final bool reveal;
  final FocusNode blankFocus;
  final VoidCallback onAdd;
  final void Function(String actionId) onComplete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = this.summary;
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodyMedium?.copyWith(
      fontSize: 13,
      color: scheme.onSurfaceVariant,
    );
    switch (summary?.state) {
      case null || ProjectNextState.inactive:
        final status = statusLabel;
        if (status == null || project.status == ProjectStatus.active) {
          return const SizedBox(height: projectsTableRowHeight);
        }
        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: projectsTableRowHeight),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: projectsNextTextInset - projectsMarkInset,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                status,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: muted,
              ),
            ),
          ),
        );
      case ProjectNextState.stalled:
        return _BlankCell(
          project: project,
          focusNode: blankFocus,
          reveal: reveal,
          onPressed: onAdd,
        );
      case ProjectNextState.action:
        return _ActionCell(
          summary: summary!,
          onComplete: () => onComplete(summary.actionId!),
        );
      case ProjectNextState.awaiting:
        return _MarkedLine(
          mark: Icon(
            Icons.hourglass_bottom_rounded,
            size: 16,
            color: context.gtd.waiting,
          ),
          child: Text(
            _waitingText(l10n, summary!),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: muted,
          ),
        );
      case ProjectNextState.notStarted:
        return _MarkedLine(
          mark: Icon(Icons.schedule, size: 16, color: scheme.outline),
          child: Text(
            l10n.projectNextActionLater,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: muted,
          ),
        );
    }
  }

  /// Who or what the project waits on, or, with no name to give, what is
  /// known: how many waiting items, or that a step is scheduled.
  static String _waitingText(AppLocalizations l10n, ProjectNextSummary s) {
    if (s.waitingOn.isNotEmpty) {
      return l10n.waitingOnPerson(s.waitingOn.join(', '));
    }
    if (s.waitingCount > 0) return l10n.projectWaitingOnItems(s.waitingCount);
    return l10n.projectScheduledStep;
  }
}

/// A mark in its tap-target-sized slot, then a line of text.
class _MarkedLine extends StatelessWidget {
  const _MarkedLine({required this.mark, required this.child});
  final Widget mark;
  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: projectsTableRowHeight),
    child: Row(
      children: [
        SizedBox(
          width: projectsMarkBox,
          child: Center(child: mark),
        ),
        const SizedBox(width: projectsMarkGap),
        Expanded(child: child),
      ],
    ),
  );
}

/// The project's next action with the circle that completes it, how many
/// more follow, and its context at the end of the line.
class _ActionCell extends ConsumerWidget {
  const _ActionCell({required this.summary, required this.onComplete});
  final ProjectNextSummary summary;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final title = summary.actionTitle ?? '';
    final contextId = summary.contextId;
    final contextName = contextId == null
        ? null
        : ref.watch(contextNamesProvider.select((names) => names[contextId]));
    final meta = textTheme.bodyMedium?.copyWith(
      fontSize: 12.5,
      color: scheme.onSurfaceVariant,
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: projectsTableRowHeight),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            _CompleteCircle(title: title, onPressed: onComplete),
            const SizedBox(width: projectsMarkGap),
            Expanded(
              child: LayoutBuilder(
                builder: (context, room) => Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                      ),
                    ),
                    if (summary.moreSteps > 0) ...[
                      const SizedBox(width: 11),
                      // Gives way to the title once the room is short.
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: room.maxWidth * 0.45,
                        ),
                        child: Text(
                          l10n.projectMoreSteps(summary.moreSteps),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: meta,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (contextName != null)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth * 0.4,
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 11),
                  child: Text(
                    atContext(contextName),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: meta,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The circle that completes an action: empty, with a check on hover and
/// focus, in a larger tap target.
class _CompleteCircle extends StatefulWidget {
  const _CompleteCircle({required this.title, required this.onPressed});
  final String title;
  final VoidCallback onPressed;

  @override
  State<_CompleteCircle> createState() => _CompleteCircleState();
}

class _CompleteCircleState extends State<_CompleteCircle> {
  bool _lit = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final color = _lit ? context.gtd.nextAction : scheme.outline;
    return Tooltip(
      message: l10n.complete,
      excludeFromSemantics: true,
      child: Semantics(
        container: true,
        button: true,
        label: '${l10n.complete}: ${widget.title}',
        excludeSemantics: true,
        onTap: widget.onPressed,
        child: SizedBox.square(
          dimension: projectsMarkBox,
          child: InkResponse(
            onTap: widget.onPressed,
            radius: projectsMarkBox / 2,
            onHover: (hover) => setState(() => _lit = hover),
            onFocusChange: (focused) => setState(() => _lit = focused),
            child: Center(
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 1.5),
                ),
                child: _lit ? Icon(Icons.check, size: 11, color: color) : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A project with no next action: a plus and a ruled line to write on, and
/// "Add next action" on hover and focus. Half-typed text shows on the line.
class _BlankCell extends ConsumerWidget {
  const _BlankCell({
    required this.project,
    required this.focusNode,
    required this.reveal,
    required this.onPressed,
  });
  final Project project;
  final FocusNode focusNode;
  final bool reveal;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final draft = ref.watch(
      projectsTableProvider.select((s) => s.drafts[project.id]),
    );
    final hasDraft = draft != null && draft.trim().isNotEmpty;
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontSize: 13,
      color: scheme.onSurfaceVariant,
    );
    return Semantics(
      container: true,
      button: true,
      label: l10n.projectAddNextActionFor(project.title),
      value: hasDraft ? draft : null,
      excludeSemantics: true,
      onTap: onPressed,
      child: InkWell(
        focusNode: focusNode,
        borderRadius: BorderRadius.circular(4),
        onTap: onPressed,
        mouseCursor: SystemMouseCursors.text,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: projectsTableRowHeight),
          child: Row(
            children: [
              SizedBox(
                width: projectsMarkBox,
                child: Center(
                  child: Icon(Icons.add, size: 14, color: scheme.outline),
                ),
              ),
              const SizedBox(width: projectsMarkGap),
              Expanded(
                child: Stack(
                  alignment: AlignmentDirectional.centerStart,
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 7,
                      child: Container(
                        height: 1,
                        color: reveal ? scheme.outline : scheme.outlineVariant,
                      ),
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: projectsTableRowHeight,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: hasDraft
                            ? Text(
                                draft,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: style,
                              )
                            : Opacity(
                                opacity: reveal ? 1 : 0,
                                child: Text(
                                  l10n.addNextActionTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: style,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
