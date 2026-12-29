import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../application/providers.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/error_view.dart';
import '../common/project_display_labels.dart';
import 'weekly_review_controller.dart';
import 'weekly_review_project_actions.dart';

/// The Someday step's projects: the Someday ones, then those on hold, each to
/// be made active again or left as it is. A sliver that is empty when no
/// project is paused. [compact] is the phone's cards; otherwise desktop rows.
class WeeklyReviewPausedProjects extends ConsumerWidget {
  const WeeklyReviewPausedProjects({required this.compact, super.key});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    // The items above report their own loading and failure.
    final projects = ref.watch(projectsProvider);
    if (projects.hasError) {
      return SliverToBoxAdapter(
        child: ErrorView(
          error: projects.error!,
          stackTrace: projects.stackTrace,
          onRetry: () => ref.invalidate(projectsProvider),
        ),
      );
    }
    final paused =
        ref.watch(weeklyReviewPausedProjectsProvider).valueOrNull ?? const [];
    return SliverList.builder(
      itemCount: paused.length,
      itemBuilder: (context, i) {
        final entry = paused[i];
        final status = entry.project.status;
        final first = i == 0 || paused[i - 1].project.status != status;
        return Column(
          key: ValueKey('review-paused-${entry.project.id}'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (first)
              Padding(
                padding: const EdgeInsets.only(top: 20, bottom: 8),
                child: Semantics(
                  header: true,
                  child: Text(
                    '${l.projectsTitle} · ${status == ProjectStatus.onHold ? l.projectSectionOnHold : l.somedayMaybe}',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: context.gtd.someday,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              )
            else if (!compact)
              Divider(
                height: 1,
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            _PausedProject(entry: entry, compact: compact),
          ],
        );
      },
    );
  }
}

class _PausedProject extends ConsumerStatefulWidget {
  const _PausedProject({required this.entry, required this.compact});

  final PausedProject entry;
  final bool compact;

  @override
  ConsumerState<_PausedProject> createState() => _PausedProjectState();
}

class _PausedProjectState extends ConsumerState<_PausedProject> {
  bool _saving = false;

  Future<void> _makeActive() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await changeReviewProjectStatus(
        context,
        ref,
        widget.entry.project,
        ProjectStatus.active,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).weeklyReviewActionError),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = widget.entry.project;
    final compact = widget.compact;
    final projectLabel = ref.watch(
      projectDisplayLabelsProvider(l).select((labels) => labels[p.id]),
    );
    Text actionLabel(String action) => Text(
      action,
      semanticsLabel: projectLabel?.qualified == true
          ? '$action · ${projectLabel!.text}'
          : null,
    );
    final density = compact ? null : VisualDensity.compact;
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          projectLabel?.text ?? p.title,
          style: compact
              ? theme.textTheme.titleMedium
              : const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
        ),
        if (compact && p.outcome != null && p.outcome!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: Text(p.outcome!),
          ),
        Text(
          l.projectShareActionCount(widget.entry.openActions),
          style:
              (compact
                      ? theme.textTheme.bodyMedium
                      : const TextStyle(fontSize: 12.5))
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
    final actions = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilledButton.tonal(
          style: FilledButton.styleFrom(visualDensity: density),
          onPressed: _saving ? null : _makeActive,
          child: actionLabel(l.projectMakeActive),
        ),
        OutlinedButton(
          style: OutlinedButton.styleFrom(visualDensity: density),
          onPressed: _saving ? null : () => context.push('/project/${p.id}'),
          child: actionLabel(l.weeklyReviewOpenProject),
        ),
      ],
    );
    if (compact) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [heading, const SizedBox(height: 12), actions],
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
          return constraints.maxWidth >= 560 * scale
              ? Row(
                  children: [
                    Expanded(child: heading),
                    const SizedBox(width: 12),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth * .6,
                      ),
                      child: actions,
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [heading, const SizedBox(height: 6), actions],
                );
        },
      ),
    );
  }
}
