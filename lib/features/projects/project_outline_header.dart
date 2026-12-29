import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/desktop_menu.dart';
import '../common/localized_dates.dart';
import '../common/localized_entity_labels.dart';
import 'project_outline.dart' show projectOutlineMaxWidth;

/// The top of a project in the desktop outline: the outcome as a readable
/// line (editable in place), then one quiet row with the status, mode, Area
/// and due date, a progress bar, and the project's actions.
class ProjectOutlineHeader extends StatelessWidget {
  const ProjectOutlineHeader({
    required this.project,
    required this.outcome,
    required this.onOutcomeChanged,
    required this.done,
    required this.total,
    required this.onPickStatus,
    required this.onSetMode,
    required this.sectionCount,
    required this.currentPhase,
    required this.onPickDue,
    required this.onClearDue,
    required this.onEdit,
    required this.onAddAction,
    required this.addActionFocus,
    required this.onAddSection,
    required this.onShare,
    required this.overflow,
    this.areaName,
    super.key,
  });

  final Project project;
  final TextEditingController outcome;
  final ValueChanged<String> onOutcomeChanged;

  /// Finished steps and all steps, for the progress bar.
  final int done;
  final int total;
  final String? areaName;
  final VoidCallback onPickStatus;
  final ValueChanged<ProjectMode> onSetMode;
  final int sectionCount;
  final int? currentPhase;
  final VoidCallback onPickDue;
  final VoidCallback onClearDue;
  final VoidCallback onEdit;
  final VoidCallback? onAddAction;
  final FocusNode addActionFocus;
  final VoidCallback onAddSection;
  final VoidCallback onShare;
  final Widget overflow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final due = project.dueAt;
    final statusColor = project.status == ProjectStatus.active
        ? (Theme.of(context).extension<GtdColors>() ?? GtdColors.light)
              .nextAction
        : scheme.outline;

    final facts = Wrap(
      spacing: 10,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _Pill(
          key: const Key('project-outline-status'),
          dot: statusColor,
          label: project.status.localizedLabel(l10n),
          onTap: onPickStatus,
        ),
        PopupMenuButton<ProjectMode>(
          key: const Key('project-outline-mode'),
          tooltip: project.phased
              ? l10n.projectPhasesHint
              : project.sequential
              ? sectionCount == 0
                    ? l10n.projectSequentialHint
                    : l10n.projectSequentialSectionsHint
              : l10n.projectModeParallel,
          onSelected: onSetMode,
          position: PopupMenuPosition.under,
          itemBuilder: (_) => [
            for (final mode in ProjectMode.values)
              if (mode != ProjectMode.phases ||
                  sectionCount >= 2 ||
                  project.phased)
                appCheckedMenuItem(
                  value: mode,
                  checked: project.mode == mode,
                  child: Text(projectModeLabel(l10n, mode)),
                ),
          ],
          child: _Pill(
            label: projectModeLabel(l10n, project.mode),
            trailing: Icons.expand_more,
          ),
        ),
        if (currentPhase case final number?)
          Text(
            l10n.projectPhaseProgress(number, sectionCount),
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
        if (areaName != null) _Pill(label: areaName!, onTap: onEdit),
        _Pill(
          key: const Key('project-outline-due'),
          icon: Icons.event_outlined,
          label: due == null
              ? l10n.dueDate
              : l10n.projectDueOn(
                  DateFormat.yMMMd(l10n.dateLocaleName).format(due),
                ),
          onTap: onPickDue,
          onClear: due == null ? null : onClearDue,
          clearTooltip: l10n.clearDate,
        ),
        if (total > 0)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: SizedBox(
                  width: 84,
                  height: 5,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: (done / total).clamp(0.0, 1.0),
                      backgroundColor: scheme.outlineVariant,
                      color:
                          (Theme.of(context).extension<GtdColors>() ??
                                  GtdColors.light)
                              .project,
                      minHeight: 5,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.projectProgressDone(done, total),
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
      ],
    );

    final actions = Wrap(
      spacing: 2,
      runSpacing: 4,
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        TextButton.icon(
          key: const Key('project-outline-add-action'),
          style: _ghost,
          onPressed: onAddAction,
          focusNode: addActionFocus,
          icon: const Icon(Icons.add, size: 16),
          label: Text(l10n.addActionFab),
        ),
        TextButton.icon(
          key: const Key('project-outline-add-section'),
          style: _ghost,
          onPressed: onAddSection,
          icon: const Icon(Icons.add, size: 16),
          label: Text(l10n.projectAddSection),
        ),
        IconButton(
          key: const Key('project-outline-share'),
          tooltip: l10n.projectShare,
          visualDensity: VisualDensity.compact,
          iconSize: 18,
          onPressed: onShare,
          icon: const Icon(Icons.ios_share),
        ),
        overflow,
      ],
    );

    return Container(
      key: const Key('project-outline-header'),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Labelled above rather than before, so a long outcome wraps
          // flush with the facts below it.
          ExcludeSemantics(
            child: Text(
              l10n.outcomeSection,
              style: TextStyle(
                fontSize: 12,
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Semantics(
              label: l10n.outcomeSection,
              child: TextField(
                key: const Key('project-outline-outcome'),
                controller: outcome,
                minLines: 1,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                onChanged: onOutcomeChanged,
                style: TextStyle(fontSize: 13.5, color: scheme.onSurface),
                decoration: InputDecoration(
                  isDense: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 4),
                  hintText: l10n.projectOutcomeHint,
                  hintStyle: TextStyle(
                    fontSize: 13.5,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // The actions end the facts' line, and take a line of their own
          // only when the two do not fit side by side. The line ends where
          // the steps below end.
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: projectOutlineMaxWidth(context) - 40,
            ),
            child: SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 4,
                children: [facts, actions],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static final _ghost = TextButton.styleFrom(
    visualDensity: VisualDensity.compact,
    textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
    padding: const EdgeInsets.symmetric(horizontal: 8),
  );
}

/// A small outlined fact in the header row; tapping it changes the fact.
class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    this.dot,
    this.icon,
    this.trailing,
    this.onTap,
    this.onClear,
    this.clearTooltip,
    super.key,
  });

  final String label;
  final Color? dot;
  final IconData? icon;
  final IconData? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onClear;
  final String? clearTooltip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: 12, color: scheme.onSurface),
    );
    final content = Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 3, 8, 3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot != null) ...[
            DecoratedBox(
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
              child: const SizedBox.square(dimension: 7),
            ),
            const SizedBox(width: 6),
          ],
          if (icon != null) ...[
            Icon(icon, size: 14, color: scheme.onSurfaceVariant),
            const SizedBox(width: 5),
          ],
          Flexible(child: text),
          if (trailing != null) ...[
            const SizedBox(width: 2),
            Icon(trailing, size: 16, color: scheme.onSurfaceVariant),
          ],
          if (onClear != null) ...[
            const SizedBox(width: 4),
            InkResponse(
              onTap: onClear,
              radius: 12,
              child: Tooltip(
                message: clearTooltip ?? '',
                child: Icon(
                  Icons.close,
                  size: 14,
                  semanticLabel: clearTooltip,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ],
      ),
    );
    const radius = BorderRadius.all(Radius.circular(6));
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 260),
      child: Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: scheme.outlineVariant),
        ),
        child: onTap == null
            ? content
            : InkWell(borderRadius: radius, onTap: onTap, child: content),
      ),
    );
  }
}

String projectModeLabel(AppLocalizations l10n, ProjectMode mode) =>
    switch (mode) {
      ProjectMode.parallel => l10n.projectModeParallel,
      ProjectMode.sequential => l10n.projectModeSequential,
      ProjectMode.phases => l10n.projectModePhases,
    };
