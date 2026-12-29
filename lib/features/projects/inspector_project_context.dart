import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../application/current_time.dart';
import '../../application/providers.dart';
import '../../domain/entities/entities.dart';
import '../../domain/project_sequence.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/item_row_labels.dart';
import '../common/localized_dates.dart';
import 'project_detail_screen.dart'
    show StepListItem, reorderableSteps, stepListRows;

/// How many of the project's other open steps the inspector lists before
/// "N more".
const inspectorProjectStepLimit = 5;

/// Below the desktop inspector's fields for an item in a project: the
/// project's name (opens it), its outcome, and its other open steps with
/// where each stands (Next, Queued, Waiting on someone, or its date), in the
/// project screen's order.
class InspectorProjectContext extends ConsumerWidget {
  const InspectorProjectContext({
    required this.item,
    required this.onOpenProject,
    super.key,
  });

  final Item item;
  final ValueChanged<String> onOpenProject;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectId = item.projectId;
    if (projectId == null) return const SizedBox.shrink();
    final project = ref
        .watch(projectsProvider)
        .valueOrNull
        ?.where((p) => p.id == projectId)
        .firstOrNull;
    if (project == null) return const SizedBox.shrink();
    final items =
        ref.watch(projectItemsProvider(projectId)).valueOrNull ??
        const <Item>[];
    final sections =
        ref.watch(projectSectionListProvider(projectId)).valueOrNull ??
        const <Section>[];
    final now = ref.watch(currentTimeProvider);
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final steps = projectInspectorSteps(project, items, sections);
    final others = [
      for (final step in steps)
        if (step.item.id != item.id) step,
    ];
    final shown = others.take(inspectorProjectStepLimit).toList();
    final outcome = project.outcome?.trim() ?? '';

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(height: 1),
          const SizedBox(height: 10),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Tooltip(
              message: l.itemRowOpenProject,
              child: TextButton(
                key: const Key('inspector-open-project'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  foregroundColor: scheme.onSurface,
                  textStyle: theme.textTheme.titleSmall,
                ),
                onPressed: () => onOpenProject(projectId),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.folder_outlined,
                      size: 16,
                      color: context.gtd.project,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        project.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(Icons.chevron_right, size: 16),
                  ],
                ),
              ),
            ),
          ),
          if (outcome.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 2, 6, 8),
              child: Text(
                outcome,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
            ),
          for (final step in shown)
            _StepRow(
              key: ValueKey('inspector-step-${step.item.id}'),
              step: step,
              label: projectStepLabel(
                step,
                now,
                l,
                use24h: use24HourOf(context),
              ),
            ),
          if (others.length > shown.length)
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 4, 6, 0),
              child: Text(
                l.projectMoreSteps(others.length - shown.length),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One open step of a project, for the inspector.
typedef ProjectInspectorStep = ({Item item, ProjectStepState? state});

/// A project's open steps in its screen's order: the step list (section by
/// section), then recurring next actions outside a sequential project's
/// sequence, then waiting-fors and Calendar items outside the step list.
/// [ProjectStepState] is set for a sequential project's sequenced steps.
List<ProjectInspectorStep> projectInspectorSteps(
  Project project,
  List<Item> items,
  List<Section> sections,
) {
  final sequenced = [
    for (final row in stepListRows(
      reorderableSteps(items, sequential: project.sequential),
      sections,
    ))
      if (row is StepListItem) row.item,
  ];
  final states = project.sequential
      ? projectStepStates(
          sequenced,
          allSteps: true,
          phases: project.phased ? sections : null,
        )
      : const <String, ProjectStepState>{};
  final inList = {for (final step in sequenced) step.id};
  bool outside(Item i, ItemStatus status) =>
      i.status == status && i.completedAt == null && !inList.contains(i.id);
  return [
    for (final step in sequenced) (item: step, state: states[step.id]),
    for (final i in items)
      if (outside(i, ItemStatus.nextAction)) (item: i, state: null),
    for (final i in items)
      if (outside(i, ItemStatus.waiting)) (item: i, state: null),
    for (final i in items)
      if (outside(i, ItemStatus.calendar)) (item: i, state: null),
  ];
}

/// Where a step stands: who it waits on, when it happens, when it starts,
/// or whether it is next or queued.
String projectStepLabel(
  ProjectInspectorStep step,
  DateTime now,
  AppLocalizations l, {
  bool use24h = false,
}) {
  final item = step.item;
  switch (item.status) {
    case ItemStatus.waiting:
      final who = item.waitingOn?.trim() ?? '';
      return who.isEmpty ? l.waitingFor : l.waitingOnPerson(who);
    case ItemStatus.calendar:
      return itemRowWhen(item, now, l, use24h: use24h);
    default:
      if (step.state == ProjectStepState.queued) return l.projectStepQueued;
      final start = item.deferUntil;
      if (start != null && start.isAfter(now)) {
        return l.startsOnDate(
          localizedDeferLabel(start.toLocal(), l, now: now, use24h: use24h),
        );
      }
      return l.projectStepNext;
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step, required this.label, super.key});

  final ProjectInspectorStep step;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final gtd = context.gtd;
    final color = switch (step.item.status) {
      ItemStatus.waiting => gtd.waiting,
      ItemStatus.calendar => gtd.calendar,
      _ => gtd.nextAction,
    };
    final queued = step.state == ProjectStepState.queued;
    final style = theme.textTheme.bodySmall;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 28),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        child: Row(
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: color.withValues(alpha: queued ? 0.35 : 1),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                step.item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style?.copyWith(color: scheme.onSurface, fontSize: 12.5),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: style?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
