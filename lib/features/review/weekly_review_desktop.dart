import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../application/providers.dart';
import '../../domain/entities/entities.dart';
import '../../domain/new_action_context.dart';
import '../../domain/project_movement.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/desktop_menu.dart';
import '../common/error_view.dart';
import '../common/project_display_labels.dart';
import '../projects/typed_context.dart';
import 'weekly_review_controller.dart';
import 'weekly_review_labels.dart';
import 'weekly_review_project_actions.dart';

/// Content width the desktop Weekly Review needs beside the sidebar: its
/// step column and a working area.
const weeklyReviewDesktopWidth = 720.0;

const _stepsWidth = 300.0;
const _contentMaxWidth = 880.0;
const _gutter = 26.0;

double _textScale(BuildContext context) =>
    math.max(1.0, MediaQuery.textScalerOf(context).scale(14) / 14);

/// The Weekly Review inside the desktop shell: the seven steps down the left
/// with the current one open, and the step's work on the right under a header
/// (title, description, progress) and above a footer (Back, Next).
class WeeklyReviewDesktopFrame extends ConsumerWidget {
  const WeeklyReviewDesktopFrame({
    required this.step,
    required this.busy,
    required this.onNavigate,
    required this.onStartOver,
    required this.content,
    super.key,
  });

  final WeeklyReviewStep step;

  /// A save is in flight; navigation is disabled.
  final bool busy;

  /// Moves to [step], or finishes the review when [finish] is set.
  final void Function(WeeklyReviewStep step, {bool finish}) onNavigate;
  final VoidCallback onStartOver;

  /// The step's own slivers (checklist cards, capture field). The Projects
  /// step draws its own rows instead.
  final List<Widget> content;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = _textScale(context);
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: _stepsWidth * scale,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            border: BorderDirectional(
              end: BorderSide(color: scheme.outlineVariant),
            ),
          ),
          child: _StepsColumn(
            step: step,
            busy: busy,
            onSelected: onNavigate,
            onStartOver: onStartOver,
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _WorkHeader(step: step),
              Divider(height: 1, color: scheme.outlineVariant),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final side = math.max(
                      _gutter,
                      (constraints.maxWidth - _contentMaxWidth) / 2,
                    );
                    return CustomScrollView(
                      // Slivers, so a long step builds only the rows on
                      // screen.
                      key: PageStorageKey(step),
                      slivers: [
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(side, 16, side, 24),
                          sliver: SliverMainAxisGroup(
                            slivers: step == WeeklyReviewStep.projects
                                ? const [_ProjectRows()]
                                : content,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Divider(height: 1, color: scheme.outlineVariant),
              _Footer(step: step, busy: busy, onNavigate: onNavigate),
            ],
          ),
        ),
      ],
    );
  }
}

/// How many things a step has to look at; null where it has no list.
int? _stepCount(WidgetRef ref, WeeklyReviewStep step) => switch (step) {
  WeeklyReviewStep.capture => null,
  WeeklyReviewStep.projects =>
    ref.watch(weeklyReviewProjectsProvider).valueOrNull?.length,
  WeeklyReviewStep.someday => switch ((
    ref.watch(weeklyReviewItemsProvider(step)).valueOrNull,
    ref.watch(weeklyReviewPausedProjectsProvider).valueOrNull,
  )) {
    (final items?, final projects?) => items.length + projects.length,
    _ => null,
  },
  _ => ref.watch(weeklyReviewItemsProvider(step)).valueOrNull?.length,
};

class _StepsColumn extends StatelessWidget {
  const _StepsColumn({
    required this.step,
    required this.busy,
    required this.onSelected,
    required this.onStartOver,
  });

  final WeeklyReviewStep step;
  final bool busy;
  final void Function(WeeklyReviewStep step, {bool finish}) onSelected;
  final VoidCallback onStartOver;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // The shell's bar above names the review and its step.
    return ListView(
      key: const PageStorageKey('weekly-review-steps'),
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
      children: [
        for (final entry in WeeklyReviewStep.values)
          _StepTile(
            key: ValueKey('review-step-${entry.name}'),
            step: entry,
            current: step,
            onTap: busy ? null : () => onSelected(entry),
          ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: busy ? null : onStartOver,
            icon: const Icon(Icons.restart_alt, size: 18),
            label: Text(l.weeklyReviewStartOver),
          ),
        ),
      ],
    );
  }
}

class _StepTile extends ConsumerWidget {
  const _StepTile({
    required this.step,
    required this.current,
    required this.onTap,
    super.key,
  });

  final WeeklyReviewStep step;
  final WeeklyReviewStep current;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isCurrent = step == current;
    // Position, not a claim the earlier steps were worked through: a tick
    // marks the steps passed on the way here.
    final passed = step.index < current.index;
    final count = passed ? null : _stepCount(ref, step);
    return Semantics(
      button: true,
      selected: isCurrent,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: Material(
          color: isCurrent ? scheme.surface : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: isCurrent
                ? BorderSide(color: scheme.outlineVariant)
                : BorderSide.none,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _StepNumber(
                    number: step.index + 1,
                    passed: passed,
                    current: isCurrent,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          weeklyReviewStepTitle(l, step),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isCurrent
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: isCurrent
                                ? scheme.onSurface
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                        if (isCurrent)
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(
                              weeklyReviewStepBody(l, step),
                              style: TextStyle(
                                fontSize: 12.5,
                                height: 1.4,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (count != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      '$count',
                      key: ValueKey('review-step-count-${step.name}'),
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StepNumber extends StatelessWidget {
  const _StepNumber({
    required this.number,
    required this.passed,
    required this.current,
  });

  final int number;
  final bool passed;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tick = context.gtd.nextAction;
    return ExcludeSemantics(
      child: Container(
        width: 22,
        height: 22,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: passed ? tick : null,
          border: passed
              ? null
              : Border.all(
                  color: current ? scheme.primary : scheme.outline,
                  width: 1.5,
                ),
        ),
        child: passed
            ? Icon(
                Icons.check,
                size: 13,
                color:
                    ThemeData.estimateBrightnessForColor(tick) ==
                        Brightness.dark
                    ? Colors.white
                    : Colors.black,
              )
            : Text(
                '$number',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: current ? scheme.primary : scheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
      ),
    );
  }
}

class _WorkHeader extends ConsumerWidget {
  const _WorkHeader({required this.step});

  final WeeklyReviewStep step;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final projects = step == WeeklyReviewStep.projects
        ? ref.watch(weeklyReviewProjectsProvider).valueOrNull
        : null;
    final startedAt = ref
        .watch(weeklyReviewControllerProvider)
        .valueOrNull
        ?.startedAt;
    final reviewed = projects
        ?.where((e) => projectReviewedInSession(e.project, startedAt))
        .length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(_gutter, 20, _gutter, 14),
      // The heading wraps beside the progress rather than pushing it onto a
      // line of its own, where it would sit at the left under the heading.
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      weeklyReviewStepTitle(l, step),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      weeklyReviewStepBody(l, step),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (projects != null && projects.isNotEmpty) ...[
            const SizedBox(width: 20),
            Semantics(
              liveRegion: true,
              child: SizedBox(
                width: 170,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      l.weeklyReviewReviewedProgress(
                        reviewed!,
                        projects.length,
                      ),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: reviewed / projects.length,
                        minHeight: 5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.step,
    required this.busy,
    required this.onNavigate,
  });

  final WeeklyReviewStep step;
  final bool busy;
  final void Function(WeeklyReviewStep step, {bool finish}) onNavigate;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final index = step.index;
    final isLast = step == WeeklyReviewStep.someday;
    final following = isLast ? null : WeeklyReviewStep.values[index + 1];
    final note = Text(
      l.weeklyReviewProgressSaved,
      style: Theme.of(
        context,
      ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
    );
    final back = index > 0
        ? OutlinedButton(
            onPressed: busy
                ? null
                : () => onNavigate(WeeklyReviewStep.values[index - 1]),
            child: Text(l.back),
          )
        : null;
    final forward = FilledButton.icon(
      onPressed: busy
          ? null
          : () => onNavigate(following ?? step, finish: isLast),
      icon: Icon(isLast ? Icons.check : Icons.arrow_forward, size: 18),
      label: Text(
        following == null
            ? l.finishReview
            : l.reviewNextStep(weeklyReviewStepTitle(l, following)),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _gutter, vertical: 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 560) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                note,
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (back != null) ...[back, const SizedBox(width: 8)],
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: forward,
                      ),
                    ),
                  ],
                ),
              ],
            );
          }
          // Next keeps its one-line label when it can; the note gives way
          // first, then Next wraps once it would take most of the row.
          return Row(
            children: [
              Expanded(child: note),
              const SizedBox(width: 12),
              if (back != null) ...[back, const SizedBox(width: 10)],
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth * 0.6,
                ),
                child: forward,
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The Projects step: one compact row per project.
class _ProjectRows extends ConsumerWidget {
  const _ProjectRows();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final startedAt = ref
        .watch(weeklyReviewControllerProvider)
        .valueOrNull
        ?.startedAt;
    return ref
        .watch(weeklyReviewProjectsProvider)
        .when(
          loading: () => const SliverToBoxAdapter(
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, st) => SliverToBoxAdapter(
            child: ErrorView(
              error: e,
              stackTrace: st,
              onRetry: () {
                ref.invalidate(projectsProvider);
                ref.invalidate(reviewItemsProvider);
              },
            ),
          ),
          data: (projects) => projects.isEmpty
              ? SliverToBoxAdapter(child: Text(l.weeklyReviewListEmpty))
              : SliverList.separated(
                  itemCount: projects.length,
                  separatorBuilder: (_, _) => Divider(
                    height: 1,
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                  itemBuilder: (context, i) => _ProjectRow(
                    key: ValueKey(projects[i].project.id),
                    entry: projects[i],
                    reviewed: projectReviewedInSession(
                      projects[i].project,
                      startedAt,
                    ),
                  ),
                ),
        );
  }
}

class _ProjectRow extends ConsumerStatefulWidget {
  const _ProjectRow({required this.entry, required this.reviewed, super.key});

  final ReviewProject entry;
  final bool reviewed;

  @override
  ConsumerState<_ProjectRow> createState() => _ProjectRowState();
}

class _ProjectRowState extends ConsumerState<_ProjectRow> {
  final _nextAction = TextEditingController();
  bool _saving = false;
  bool _addFailed = false;

  @override
  void dispose() {
    _nextAction.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await action();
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

  Future<void> _addNextAction() async {
    final draft = readNextActionDraft(ref, _nextAction.text);
    if (_saving || draft.title.isEmpty) return;
    setState(() {
      _saving = true;
      _addFailed = false;
    });
    try {
      await ref
          .read(addProjectNextActionProvider)
          .call(
            widget.entry.project.id,
            draft.title,
            context: const NewActionContext.byDefault().orTyped(
              draft.contextId,
            ),
          );
      if (mounted) _nextAction.clear();
    } catch (_) {
      if (mounted) setState(() => _addFailed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final entry = widget.entry;
    final p = entry.project;
    final projectLabel = ref.watch(
      projectDisplayLabelsProvider(l).select((labels) => labels[p.id]),
    );
    Text actionLabel(String action) => Text(
      action,
      semanticsLabel: projectLabel?.qualified == true
          ? '$action · ${projectLabel!.text}'
          : null,
    );
    final state = weeklyReviewProjectState(l, entry);
    final dot = state.stalled
        ? scheme.error
        : entry.inactive
        ? context.gtd.inbox
        : entry.movement == ProjectMovement.awaiting
        ? context.gtd.waiting
        : context.gtd.nextAction;
    final stateText = entry.inactive
        ? '${state.text} · ${l.weeklyReviewProjectInactive(inactiveProjectDays)}'
        : state.text;
    const compact = VisualDensity.compact;
    final scale = math.max(
      1.0,
      MediaQuery.textScalerOf(context).scale(14) / 14,
    );
    final reviewedMark = Semantics(
      container: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check, size: 15, color: context.gtd.nextAction),
          const SizedBox(width: 6),
          Text(
            l.weeklyReviewReviewed,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12.5,
              color: context.gtd.nextAction,
            ),
          ),
        ],
      ),
    );
    final onHold = actionLabel(l.projectSectionOnHold);
    final done = actionLabel(l.done);
    void setStatus(ProjectStatus status) =>
        _run(() => changeReviewProjectStatus(context, ref, p, status));
    // The row's actions, Open and Mark reviewed first. A stalled project's
    // On hold and Done join them while the line has room, and otherwise
    // wait behind one More button. Either way they stay beside the last
    // action, never on a line of their own.
    Widget actions({required bool statusInline}) {
      final status = <Widget>[
        if (state.stalled && statusInline) ...[
          TextButton(
            key: const Key('review-project-on-hold'),
            style: TextButton.styleFrom(visualDensity: compact),
            onPressed: _saving ? null : () => setStatus(ProjectStatus.onHold),
            child: onHold,
          ),
          TextButton(
            key: const Key('review-project-done'),
            style: TextButton.styleFrom(visualDensity: compact),
            onPressed: _saving ? null : () => setStatus(ProjectStatus.done),
            child: done,
          ),
        ] else if (state.stalled)
          PopupMenuButton<ProjectStatus>(
            key: const Key('review-project-more'),
            enabled: !_saving,
            tooltip: projectLabel?.qualified == true
                ? '${MaterialLocalizations.of(context).showMenuTooltip} · '
                      '${projectLabel!.text}'
                : MaterialLocalizations.of(context).showMenuTooltip,
            icon: const Icon(Icons.more_horiz),
            style: IconButton.styleFrom(visualDensity: compact),
            onSelected: setStatus,
            itemBuilder: (_) => [
              AppMenuItem(value: ProjectStatus.onHold, child: onHold),
              AppMenuItem(value: ProjectStatus.done, child: done),
            ],
          ),
      ];
      final last = widget.reviewed
          ? reviewedMark
          : OutlinedButton(
              style: OutlinedButton.styleFrom(visualDensity: compact),
              onPressed: _saving
                  ? null
                  : () => _run(
                      () => ref.read(markProjectReviewedProvider).call(p.id),
                    ),
              child: actionLabel(l.weeklyReviewMarkReviewed),
            );
      return Wrap(
        spacing: 8,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.end,
        children: [
          if (!widget.reviewed)
            OutlinedButton(
              style: OutlinedButton.styleFrom(visualDensity: compact),
              onPressed: _saving
                  ? null
                  : () => context.push('/project/${p.id}'),
              child: actionLabel(l.weeklyReviewOpenProject),
            ),
          Row(
            key: const Key('review-project-last-actions'),
            mainAxisSize: MainAxisSize.min,
            children: [
              // In the narrowest rows its label wraps instead.
              Flexible(child: last),
              for (final control in status) ...[
                const SizedBox(width: 8),
                control,
              ],
            ],
          ),
        ],
      );
    }

    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          projectLabel?.text ?? p.title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
        ),
        Text(
          stateText,
          style: TextStyle(
            fontSize: 12.5,
            color: state.stalled ? scheme.error : scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final first = widget.reviewed
              ? _labelWidth(context, l.weeklyReviewReviewed) + 21
              : _buttonWidth(context, l.weeklyReviewOpenProject, 24) +
                    8 +
                    _buttonWidth(context, l.weeklyReviewMarkReviewed, 24);
          final status = state.stalled
              ? 8 +
                    _buttonWidth(context, l.projectSectionOnHold, 12) +
                    8 +
                    _buttonWidth(context, l.done, 12)
              : 0.0;
          final more = state.stalled ? 8 + 40 * scale : 0.0;
          // The actions sit beside the heading while it keeps a readable
          // width, and on a line under it otherwise.
          final beside =
              constraints.maxWidth - 32 - _projectHeadingMinWidth * scale;
          final wide = constraints.maxWidth >= 640 && first + more <= beside;
          final room = wide ? beside : constraints.maxWidth - 20;
          final row = actions(statusInline: first + status <= room);
          final head = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: ExcludeSemantics(
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: dot,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: heading),
              if (wide) ...[
                const SizedBox(width: 12),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: math.max(0, room)),
                  child: row,
                ),
              ],
            ],
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              head,
              if (!wide)
                Padding(
                  padding: const EdgeInsets.only(left: 20, top: 6),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: row,
                  ),
                ),
              if (state.stalled && !widget.reviewed)
                Padding(
                  padding: const EdgeInsets.only(left: 20, top: 9),
                  child: _InlineNextAction(
                    controller: _nextAction,
                    saving: _saving,
                    failed: _addFailed,
                    // Enlarged text needs a wider row for the field and
                    // its button side by side.
                    narrow: constraints.maxWidth < 520 * scale,
                    onSubmit: _addNextAction,
                    projectName: projectLabel?.qualified == true
                        ? projectLabel!.text
                        : null,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// The least width a project's name and state keep beside its actions, at
/// 1x text.
const _projectHeadingMinWidth = 180.0;

/// The width [label] takes in a button's text style.
double _labelWidth(BuildContext context, String label) {
  final painter = TextPainter(
    text: TextSpan(text: label, style: Theme.of(context).textTheme.labelLarge),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

/// A compact button's width with [label] and [padding] on each side, at
/// least its minimum width.
double _buttonWidth(BuildContext context, String label, double padding) =>
    math.max(56, _labelWidth(context, label) + 2 * padding + 2);

class _InlineNextAction extends StatelessWidget {
  const _InlineNextAction({
    required this.controller,
    required this.saving,
    required this.failed,
    required this.narrow,
    required this.onSubmit,
    this.projectName,
  });

  final TextEditingController controller;
  final bool saving;
  final bool failed;
  final bool narrow;
  final VoidCallback onSubmit;
  final String? projectName;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final typed = TypedContextLabel(
      controller: controller,
      padding: const EdgeInsets.only(top: 4),
    );
    final field = TextField(
      controller: controller,
      enabled: !saving,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        isDense: true,
        hintText: l.addNextActionHint,
        errorText: failed ? l.weeklyReviewActionError : null,
        errorMaxLines: 2,
        border: const OutlineInputBorder(),
      ),
      onSubmitted: (_) => onSubmit(),
    );
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final button = FilledButton(
          style: FilledButton.styleFrom(visualDensity: VisualDensity.compact),
          onPressed: saving || controller.text.trim().isEmpty ? null : onSubmit,
          child: Text(
            l.addNextActionTitle,
            semanticsLabel: projectName == null
                ? null
                : '${l.addNextActionTitle} · $projectName',
          ),
        );
        if (narrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              field,
              typed,
              const SizedBox(height: 8),
              Align(alignment: AlignmentDirectional.centerEnd, child: button),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [field, typed],
              ),
            ),
            const SizedBox(width: 8),
            Padding(padding: const EdgeInsets.only(top: 2), child: button),
          ],
        );
      },
    );
  }
}
