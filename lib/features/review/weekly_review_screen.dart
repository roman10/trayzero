import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../application/providers.dart';
import '../../core/haptic_feedback.dart';
import '../../core/platform_capabilities.dart';
import '../../domain/entities/entities.dart';
import '../../domain/project_sequence.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/project_display_labels.dart';
import '../common/complete_with_undo.dart';
import '../common/adaptive_workspace.dart';
import '../common/error_view.dart';
import '../common/item_card.dart';
import '../common/leave_guard.dart';
import '../common/localized_entity_labels.dart';
import '../common/play_haptic.dart';
import '../common/localized_dates.dart';
import '../shell/desktop_toolbar.dart' show DesktopShellScope, ShellAppBar;
import 'open_weekly_review.dart';
import 'weekly_review_controller.dart';
import 'weekly_review_desktop.dart';
import 'weekly_review_labels.dart';
import 'weekly_review_project_actions.dart';

/// The Weekly Review. On desktop, beside the sidebar with room for its step
/// list, it shows the desktop frame (see [WeeklyReviewDesktopFrame]);
/// otherwise the step-by-step pages.
class WeeklyReviewScreen extends ConsumerStatefulWidget {
  const WeeklyReviewScreen({super.key});

  @override
  ConsumerState<WeeklyReviewScreen> createState() => _WeeklyReviewScreenState();
}

class _WeeklyReviewScreenState extends ConsumerState<WeeklyReviewScreen> {
  bool _finished = false;

  /// A step move, the finish or a fresh start is being saved.
  bool _saving = false;

  /// The capture step's lines are being saved.
  bool _capturing = false;

  bool get _busy => _saving || _capturing;

  /// The capture step's unsent text. Held here, above the layout switch, so
  /// resizing between the desktop frame and the step pages keeps it.
  final _captureDraft = TextEditingController();

  /// Opening another place waits for what is being saved.
  final _leaveGuard = BusyLeaveGuard();

  // [_saving] and [_capturing] change only inside setState: keep the guard
  // in step at once, not at the next build.
  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    _leaveGuard.busy = _busy;
  }

  @override
  void initState() {
    super.initState();
    addLeaveGuard(_leaveGuard.call);
  }

  @override
  void dispose() {
    removeLeaveGuard(_leaveGuard.call);
    _leaveGuard.dispose();
    _captureDraft.dispose();
    super.dispose();
  }

  Future<void> _navigate(WeeklyReviewStep step, {bool finish = false}) async {
    if (_busy) return;
    setState(() => _saving = true);
    final l = AppLocalizations.of(context);
    try {
      final controller = ref.read(weeklyReviewControllerProvider.notifier);
      final saved = finish
          ? await controller.finish()
          : await controller.moveTo(step);
      if (!mounted) return;
      if (saved && finish) {
        // Let the completed route pop after PopScope rebuilds, while keeping
        // Finish disabled so a second tap cannot submit the same session.
        setState(() => _finished = true);
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted) return;
        playHaptic(ref, HapticCue.reviewFinished);
        context.pop(true);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l.weeklyReviewSaveError)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Starts a fresh session after a confirmation, from the desktop frame.
  Future<void> _startOver() async {
    if (_busy) return;
    final l = AppLocalizations.of(context);
    if (!await confirmWeeklyReviewStartOver(context) || !mounted) return;
    setState(() => _saving = true);
    try {
      await ref.read(startWeeklyReviewProvider).call(startOver: true);
      // The controller restarts from the new session's first step.
      ref.invalidate(weeklyReviewControllerProvider);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l.weeklyReviewActionError)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// The step's own working content, below its heading.
  List<Widget> _stepSlivers(WeeklyReviewStep step, {required bool compact}) => [
    SliverList.list(
      children: [
        if (step == WeeklyReviewStep.capture)
          _CapturePanel(
            controller: _captureDraft,
            onSavingChanged: (saving) => setState(() => _capturing = saving),
          ),
        if (step == WeeklyReviewStep.inbox)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: FilledButton.icon(
              onPressed: () => context.push('/process'),
              icon: const Icon(Icons.inbox_outlined),
              label: Text(AppLocalizations.of(context).processInbox),
            ),
          ),
        if (step == WeeklyReviewStep.projects && compact)
          const _ProjectsPanel(),
      ],
    ),
    if (step != WeeklyReviewStep.projects) _ItemsPanel(step: step),
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final session = ref.watch(weeklyReviewControllerProvider);
    return PopScope(
      canPop: !_busy || _finished,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Beside the desktop sidebar, with room for the step list, the
          // review is a desktop page in the shell's bar. Otherwise it is the
          // step-by-step pages.
          final inShell =
              isDesktop &&
              DesktopShellScope.isActive(context) &&
              hasNavigationRailRoom(
                context,
                constraints,
                railWidth: 0,
                detailWidth: weeklyReviewDesktopWidth,
              );
          // The shell's bar names the review and its step; the sidebar and
          // the review's own Back and Next do the navigating.
          Widget hosted(Widget body, {WeeklyReviewStep? step}) => Scaffold(
            appBar:
                AppBar(
                  automaticallyImplyLeading: false,
                  title: Text(l.weeklyReviewCardTitle),
                ).inShell(
                  context,
                  subtitle: step == null
                      ? null
                      : Text(
                          l.reviewStepCounter(
                            step.index + 1,
                            WeeklyReviewStep.values.length,
                          ),
                        ),
                ),
            body: body,
          );
          return session.when(
            loading: () => inShell
                ? hosted(const Center(child: CircularProgressIndicator()))
                : Scaffold(
                    appBar: AppBar(
                      title: Text(l.weeklyReviewCardTitle),
                    ).inShell(context),
                    body: const Center(child: CircularProgressIndicator()),
                  ),
            error: (e, st) {
              final view = ErrorView(
                error: e,
                stackTrace: st,
                onRetry: () => ref.invalidate(weeklyReviewControllerProvider),
              );
              return inShell
                  ? hosted(view)
                  : Scaffold(
                      appBar: AppBar(
                        title: Text(l.weeklyReviewCardTitle),
                      ).inShell(context),
                      body: view,
                    );
            },
            data: (review) {
              final step = review.currentStep;
              if (inShell) {
                return hosted(
                  WeeklyReviewDesktopFrame(
                    step: step,
                    busy: _busy,
                    onNavigate: (to, {bool finish = false}) =>
                        _navigate(to, finish: finish),
                    onStartOver: _startOver,
                    content: _stepSlivers(step, compact: false),
                  ),
                  step: step,
                );
              }
              final index = step.index;
              final isLast = step == WeeklyReviewStep.someday;
              return Scaffold(
                appBar: AppBar(
                  title: Text(
                    l.reviewStepCounter(
                      index + 1,
                      WeeklyReviewStep.values.length,
                    ),
                  ),
                ).inShell(context),
                bottomNavigationBar: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: Row(
                      children: [
                        if (index > 0)
                          TextButton(
                            onPressed: _busy
                                ? null
                                : () => _navigate(
                                    WeeklyReviewStep.values[index - 1],
                                  ),
                            child: Text(l.back),
                          ),
                        const Spacer(),
                        Flexible(
                          child: FilledButton.icon(
                            onPressed: _busy
                                ? null
                                : () => _navigate(
                                    isLast
                                        ? step
                                        : WeeklyReviewStep.values[index + 1],
                                    finish: isLast,
                                  ),
                            icon: Icon(
                              isLast ? Icons.check : Icons.arrow_forward,
                            ),
                            label: Text(isLast ? l.finishReview : l.next),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                body: SafeArea(
                  top: false,
                  child: AdaptiveWorkspace(
                    primary: WeeklyReviewSteps(
                      step: step,
                      onSelected: _busy ? null : _navigate,
                    ),
                    detail: Column(
                      children: [
                        LinearProgressIndicator(
                          value: (index + 1) / WeeklyReviewStep.values.length,
                        ),
                        Expanded(
                          // Slivers, so a long step (every Next Action or
                          // Someday item) builds only the cards on screen.
                          child: CustomScrollView(
                            key: PageStorageKey(step),
                            slivers: [
                              SliverPadding(
                                padding: const EdgeInsets.all(20),
                                sliver: SliverMainAxisGroup(
                                  slivers: [
                                    SliverList.list(
                                      children: [
                                        Text(
                                          weeklyReviewStepTitle(l, step),
                                          style: Theme.of(
                                            context,
                                          ).textTheme.headlineSmall,
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          weeklyReviewStepBody(l, step),
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodyLarge,
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          l.weeklyReviewProgressSaved,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodySmall,
                                        ),
                                        const SizedBox(height: 20),
                                      ],
                                    ),
                                    ..._stepSlivers(step, compact: true),
                                  ],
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
            },
          );
        },
      ),
    );
  }
}

/// Shared with the route composition when a task is opened above the review.
/// The selected step is position, not a claim that earlier steps are complete.
class WeeklyReviewSteps extends StatelessWidget {
  const WeeklyReviewSteps({required this.step, this.onSelected, super.key});
  final WeeklyReviewStep step;
  final ValueChanged<WeeklyReviewStep>? onSelected;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListView(
      key: const PageStorageKey('weekly-review-steps'),
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l.weeklyReviewCardTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        const SizedBox(height: 16),
        for (final entry in WeeklyReviewStep.values)
          ListTile(
            key: ValueKey('review-step-${entry.name}'),
            selected: entry == step,
            leading: Text('${entry.index + 1}'),
            title: Text(weeklyReviewStepTitle(l, entry)),
            onTap: onSelected == null ? null : () => onSelected!(entry),
          ),
      ],
    );
  }
}

class _CapturePanel extends ConsumerStatefulWidget {
  const _CapturePanel({
    required this.controller,
    required this.onSavingChanged,
  });
  final TextEditingController controller;
  final ValueChanged<bool> onSavingChanged;
  @override
  ConsumerState<_CapturePanel> createState() => _CapturePanelState();
}

class _CapturePanelState extends ConsumerState<_CapturePanel>
    with AutomaticKeepAliveClientMixin {
  // The checklist is lazy. Scrolling or resizing must not dispose a draft or
  // interrupt the parent's capture-in-flight guard.
  @override
  bool get wantKeepAlive => true;
  TextEditingController get _title => widget.controller;
  bool _saving = false;

  Future<void> _capture() async {
    final title = _title.text.trim();
    if (_saving || title.isEmpty) return;
    setState(() => _saving = true);
    widget.onSavingChanged(true);
    try {
      await ref.read(captureItemProvider).call(title: title);
      if (mounted) _title.clear();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).weeklyReviewActionError),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
        widget.onSavingChanged(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _title,
            enabled: !_saving,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l.captureHint),
            onSubmitted: (_) => _capture(),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _saving ? null : _capture,
            icon: const Icon(Icons.add),
            label: Text(l.captureSubmit),
          ),
        ],
      ),
    );
  }
}

class _ItemsPanel extends ConsumerWidget {
  const _ItemsPanel({required this.step});
  final WeeklyReviewStep step;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final items = ref.watch(weeklyReviewItemsProvider(step));
    // The review covers every next action; queued steps say they wait.
    final queued = step == WeeklyReviewStep.actions
        ? ref.watch(queuedStepIdsProvider).valueOrNull ?? const <String>{}
        : const <String>{};
    // A sliver: the card list builds lazily inside the step's scroll view.
    return items.when(
      loading: () => const SliverToBoxAdapter(
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, st) => SliverToBoxAdapter(
        child: ErrorView(
          error: e,
          stackTrace: st,
          onRetry: () => ref.invalidate(reviewItemsProvider),
        ),
      ),
      data: (list) {
        final qualifiers = taskAreaQualifiers(
          list,
          ref.watch(projectsProvider).valueOrNull,
          ref.watch(areasProvider).valueOrNull,
          l,
        );
        return SliverMainAxisGroup(
          slivers: [
            SliverList.list(
              children: [
                if (step == WeeklyReviewStep.calendar) ...[
                  const _PastCalendarSection(),
                  Text(
                    l.reviewCalendarAhead,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  l.bucketCount(list.length),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 12),
                if (list.isEmpty) Text(l.weeklyReviewListEmpty),
              ],
            ),
            SliverList.builder(
              itemCount: list.length,
              itemBuilder: (context, i) {
                final item = list[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ItemCard(
                    key: ValueKey(item.id),
                    item: item,
                    areaQualifier: qualifiers[item.id],
                    projectStep: queued.contains(item.id)
                        ? ProjectStepState.queued
                        : null,
                    onTap: () => context.push('/item/${item.id}?review=weekly'),
                    onComplete:
                        step == WeeklyReviewStep.capture ||
                            step == WeeklyReviewStep.inbox
                        ? null
                        : () async {
                            try {
                              await completeWithUndo(context, ref, item.id);
                            } catch (_) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(l.weeklyReviewActionError),
                                  ),
                                );
                              }
                            }
                          },
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

/// Read-only look back at last week's calendar (ADR 0016). Tapping an item
/// opens it, so a follow-up can be captured.
class _PastCalendarSection extends ConsumerWidget {
  const _PastCalendarSection();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final past =
        ref.watch(weeklyReviewPastCalendarProvider).valueOrNull ?? const [];
    if (past.isEmpty) return const SizedBox.shrink();
    return Column(
      key: const Key('review-past-calendar'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.reviewCalendarLookBack,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        for (final item in past)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ItemCard(
              key: ValueKey('past-${item.id}'),
              item: item,
              onTap: () => context.push('/item/${item.id}?review=weekly'),
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _ProjectsPanel extends ConsumerWidget {
  const _ProjectsPanel();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final startedAt = ref
        .watch(weeklyReviewControllerProvider)
        .valueOrNull
        ?.startedAt;
    bool reviewed(Project p) => projectReviewedInSession(p, startedAt);
    return ref
        .watch(weeklyReviewProjectsProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => ErrorView(
            error: e,
            stackTrace: st,
            onRetry: () {
              ref.invalidate(projectsProvider);
              ref.invalidate(reviewItemsProvider);
            },
          ),
          data: (projects) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (projects.isEmpty)
                Text(l.weeklyReviewListEmpty)
              else
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      l.weeklyReviewReviewedProgress(
                        projects.where((e) => reviewed(e.project)).length,
                        projects.length,
                      ),
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                ),
              for (final project in projects)
                _ReviewProjectCard(
                  key: ValueKey(project.project.id),
                  entry: project,
                  reviewed: reviewed(project.project),
                ),
            ],
          ),
        );
  }
}

class _ReviewProjectCard extends ConsumerStatefulWidget {
  const _ReviewProjectCard({
    required this.entry,
    required this.reviewed,
    super.key,
  });
  final ReviewProject entry;

  /// Marked reviewed during this Weekly Review session.
  final bool reviewed;
  @override
  ConsumerState<_ReviewProjectCard> createState() => _ReviewProjectCardState();
}

class _ReviewProjectCardState extends ConsumerState<_ReviewProjectCard> {
  bool _saving = false;
  Future<void> _changeStatus(ProjectStatus status) => _run(
    () => changeReviewProjectStatus(context, ref, widget.entry.project, status),
  );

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

  Future<void> _markReviewed() => _run(
    () => ref.read(markProjectReviewedProvider).call(widget.entry.project.id),
  );

  Future<void> _addAction() async {
    final add = ref.read(addProjectNextActionProvider);
    final projectId = widget.entry.project.id;
    await showDialog<void>(
      context: context,
      builder: (_) =>
          _NextActionDialog(onSave: (title) => add(projectId, title)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = widget.entry.project;
    final projectLabel = ref.watch(
      projectDisplayLabelsProvider(l).select((labels) => labels[p.id]),
    );
    Text actionLabel(String action) => Text(
      action,
      semanticsLabel: projectLabel?.qualified == true
          ? '$action · ${projectLabel!.text}'
          : null,
    );
    final state = weeklyReviewProjectState(l, widget.entry);
    final stalled = state.stalled;
    final status = state.text;
    final scheme = Theme.of(context).colorScheme;
    final lastReviewed = p.lastReviewedAt;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              projectLabel?.text ?? p.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (p.outcome != null && p.outcome!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(p.outcome!),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  stalled ? Icons.warning_amber_rounded : Icons.folder_outlined,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(status)),
              ],
            ),
            if (widget.entry.inactive) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.hourglass_empty, size: 20, color: scheme.error),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l.weeklyReviewProjectInactive(inactiveProjectDays),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 6),
            Text(
              lastReviewed == null
                  ? l.weeklyReviewNeverReviewed
                  : l.weeklyReviewLastReviewed(
                      DateFormat.yMMMd(l.dateLocaleName).format(lastReviewed),
                    ),
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (widget.reviewed)
                  // Not a button: the project is done for this session.
                  Semantics(
                    container: true,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 12,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle, color: scheme.primary),
                          const SizedBox(width: 6),
                          Flexible(child: Text(l.weeklyReviewReviewed)),
                        ],
                      ),
                    ),
                  )
                else
                  FilledButton.tonalIcon(
                    onPressed: _saving ? null : _markReviewed,
                    icon: const Icon(Icons.check),
                    label: actionLabel(l.weeklyReviewMarkReviewed),
                  ),
                OutlinedButton(
                  onPressed: _saving
                      ? null
                      : () => context.push('/project/${p.id}'),
                  child: actionLabel(l.weeklyReviewOpenProject),
                ),
                if (stalled) ...[
                  FilledButton.icon(
                    onPressed: _saving ? null : _addAction,
                    icon: const Icon(Icons.add),
                    label: actionLabel(l.addNextActionTitle),
                  ),
                  TextButton(
                    onPressed: _saving
                        ? null
                        : () => _changeStatus(ProjectStatus.onHold),
                    child: actionLabel(l.projectSectionOnHold),
                  ),
                  TextButton(
                    onPressed: _saving
                        ? null
                        : () => _changeStatus(ProjectStatus.done),
                    child: actionLabel(l.done),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NextActionDialog extends StatefulWidget {
  const _NextActionDialog({required this.onSave});
  final Future<void> Function(String title) onSave;
  @override
  State<_NextActionDialog> createState() => _NextActionDialogState();
}

class _NextActionDialogState extends State<_NextActionDialog> {
  final _title = TextEditingController();
  bool _saving = false;
  bool _failed = false;
  bool _saved = false;
  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _title.text.trim();
    if (_saving || title.isEmpty) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await widget.onSave(title);
      if (!mounted) return;
      setState(() => _saved = true);
      await WidgetsBinding.instance.endOfFrame;
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PopScope(
      canPop: !_saving || _saved,
      child: AlertDialog(
        title: Text(l.addNextActionTitle),
        content: TextField(
          controller: _title,
          enabled: !_saving,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: l.addNextActionHint,
            errorText: _failed ? l.weeklyReviewActionError : null,
            errorMaxLines: 3,
          ),
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _submit(),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: _saving || _title.text.trim().isEmpty ? null : _submit,
            child: Text(l.add),
          ),
        ],
      ),
    );
  }
}
