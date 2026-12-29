import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../application/sync/sync_controller.dart';
import '../../core/platform_capabilities.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/one_tab_stop.dart';
import '../projects/project_preferences.dart';
import 'desktop_sidebar_controller.dart';
import 'shell_destinations.dart';

/// Desktop navigation: the whole GTD system at a glance. The lists with live
/// counts, Next actions by context, active projects by area of focus, and at
/// the foot the Weekly Review and Settings.
class DesktopSidebar extends ConsumerWidget {
  const DesktopSidebar({
    required this.selection,
    required this.onNavigate,
    super.key,
  });

  final SidebarSelection selection;

  /// Opens a location (see [sidebarListLocation] and [contextLocation]).
  final ValueChanged<String> onNavigate;

  // One Tab stop, foot included: Tab enters the sidebar and the next Tab
  // leaves it for the page; ↑ and ↓ move between its rows.
  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      OneTabStop(child: _sidebar(context, ref));

  Widget _sidebar(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final counts = ref.watch(sidebarCountsProvider);
    final contexts = ref.watch(sidebarContextsProvider);
    final projectGroups = ref.watch(sidebarProjectGroupsProvider);
    final selectedProject = selection.projectId;
    final revealDismissed = ref.watch(sidebarRevealDismissedProvider);
    final savedFolds = ref.watch(sidebarAreaFoldsProvider);
    // The selected project's area is held open, unless the user folded it
    // again while that project was selected.
    final folded = sidebarFoldedAreas(
      projectGroups,
      saved: savedFolds,
      revealProjectId: selectedProject == revealDismissed
          ? null
          : selectedProject,
    );

    void toggleArea(String key) {
      final fold = !folded.contains(key);
      final holdsSelected = projectGroups.any(
        (g) =>
            g.foldKey == key &&
            g.projects.any((p) => p.project.id == selectedProject),
      );
      if (fold && holdsSelected) {
        ref.read(sidebarRevealDismissedProvider.notifier).state =
            selectedProject;
      }
      ref
          .read(sidebarAreaFoldsProvider.notifier)
          .setFolded(
            key,
            fold,
            current: sidebarDefaultFoldedAreas(projectGroups),
          );
    }

    int? countOf(SidebarList list) => switch (list) {
      SidebarList.inbox => counts.inbox,
      SidebarList.today => counts.today,
      SidebarList.nextActions => counts.nextActions,
      SidebarList.calendar => counts.calendar,
      SidebarList.waiting => counts.waiting,
      SidebarList.projects => counts.projects,
      SidebarList.someday => counts.someday,
      SidebarList.reference => null,
    };

    return Material(
      color: DesktopColors.of(context).sidebar,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: BorderDirectional(
            end: BorderSide(color: scheme.outlineVariant),
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(10, 12, 10, 8),
                  children: [
                    for (final list in sidebarLists(
                      todayEnabled: counts.today != null,
                    ))
                      _SidebarRow(
                        leading: Icon(
                          sidebarListIcon(list),
                          size: 18,
                          color: sidebarListColor(context, list),
                        ),
                        label: sidebarListLabel(l, list),
                        count: countOf(list),
                        hot: list == SidebarList.inbox,
                        selected: selection == SidebarSelection.list(list),
                        onTap: () => onNavigate(sidebarListLocation(list)),
                      ),
                    if (contexts.isNotEmpty) ...[
                      _SidebarHeading(l.contextsLabel),
                      for (final c in contexts)
                        _SidebarRow(
                          leading: const _AtSign(),
                          label: _contextName(c.context),
                          count: c.count,
                          selected:
                              selection ==
                              SidebarSelection.context(c.context.id),
                          onTap: () =>
                              onNavigate(contextLocation(c.context.id)),
                        ),
                    ],
                    if (projectGroups.isNotEmpty) ...[
                      _SidebarHeading(l.sidebarActiveProjects),
                      for (final group in projectGroups) ...[
                        if (group.foldKey case final key?)
                          _SidebarAreaHeading(
                            key: Key('sidebar-area-$key'),
                            label: group.areaName ?? l.projectSectionUnfiled,
                            count: group.projects.length,
                            open: !folded.contains(key),
                            onToggle: () => toggleArea(key),
                          ),
                        if (!folded.contains(group.foldKey))
                          for (final p in group.projects)
                            _ProjectRow(
                              project: p,
                              selected:
                                  selection ==
                                  SidebarSelection.project(p.project.id),
                              onTap: () =>
                                  onNavigate('/project/${p.project.id}'),
                            ),
                      ],
                    ],
                  ],
                ),
              ),
              _SidebarFoot(selection: selection, onNavigate: onNavigate),
            ],
          ),
        ),
      ),
    );
  }
}

/// Context names usually start with "@"; the row shows its own.
String _contextName(GtdContext context) {
  final name = context.name.replaceFirst(RegExp(r'^@\s*'), '');
  return name.isEmpty ? context.name : name;
}

class _SidebarHeading extends StatelessWidget {
  const _SidebarHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 16, 8, 5),
    child: Semantics(
      header: true,
      child: Text(
        text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ),
  );
}

/// An area of focus under the projects heading, closer and lighter than a
/// heading: a button that folds its projects away, with how many it lists
/// and a chevron, as the Projects page's headings fold.
class _SidebarAreaHeading extends StatelessWidget {
  const _SidebarAreaHeading({
    required this.label,
    required this.count,
    required this.open,
    required this.onToggle,
    super.key,
  });

  final String label;
  final int count;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final material = MaterialLocalizations.of(context);
    final style = TextStyle(
      fontSize: 11.5,
      fontWeight: FontWeight.w500,
      color: scheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 1),
      child: Semantics(
        button: true,
        header: true,
        expanded: open,
        onTapHint: open
            ? material.expandedIconTapHint
            : material.collapsedIconTapHint,
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          hoverColor: scheme.onSurface.withValues(alpha: 0.05),
          onTap: onToggle,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 26),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(8, 4, 8, 4),
              child: Row(
                children: [
                  Expanded(child: _RowLabel(label, maxLines: 2, style: style)),
                  const SizedBox(width: 6),
                  Text(
                    '$count',
                    style: style.copyWith(
                      fontWeight: FontWeight.w400,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 2),
                  ExcludeSemantics(
                    child: Icon(
                      open ? Icons.expand_more : Icons.chevron_right,
                      size: 16,
                      color: scheme.onSurfaceVariant,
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

class _AtSign extends StatelessWidget {
  const _AtSign();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 18,
    child: Text(
      '@',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}

class _ProjectRow extends StatelessWidget {
  const _ProjectRow({
    required this.project,
    required this.selected,
    required this.onTap,
  });

  final SidebarProject project;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    // A project with no next action is drawn as an outline: a place still to
    // be filled, not a warning.
    final marker = Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: project.needsNextAction
            ? null
            : context.gtd.project.withValues(alpha: 0.85),
        border: project.needsNextAction
            ? Border.all(color: scheme.outline, width: 1.5)
            : null,
        borderRadius: BorderRadius.circular(3),
      ),
    );
    return _SidebarRow(
      indent: 6,
      leading: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: project.needsNextAction
            ? Tooltip(
                message: l.projectMissingNextAction,
                child: Semantics(
                  label: l.projectMissingNextAction,
                  child: marker,
                ),
              )
            : marker,
      ),
      label: project.project.title,
      count: project.needsNextAction ? null : project.openItems,
      selected: selected,
      onTap: onTap,
    );
  }
}

class _SidebarRow extends StatelessWidget {
  const _SidebarRow({
    required this.leading,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
    this.hot = false,
    this.indent = 0,
    this.labelLines = 1,
    this.below,
  });

  final Widget leading;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Shown when above zero.
  final int? count;

  /// Inbox: a waiting count is drawn in the list's colour.
  final bool hot;
  final double indent;
  final int labelLines;

  /// Under the label: the Weekly Review's progress and last finish.
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = DesktopColors.of(context);
    final background = selected ? colors.sidebarSelection : colors.sidebar;
    final below = this.below;
    final count = this.count;
    final showCount = count != null && count > 0;
    final trailing = showCount
        ? Text(
            '$count',
            style: TextStyle(
              fontSize: 12,
              fontWeight: hot ? FontWeight.w700 : FontWeight.w500,
              color: hot
                  ? context.gtd.inbox.foregroundOn(background)
                  : scheme.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          )
        : null;
    return Semantics(
      button: true,
      selected: selected,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 1),
        child: Material(
          color: selected ? background : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          child: InkWell(
            borderRadius: BorderRadius.circular(6),
            hoverColor: scheme.onSurface.withValues(alpha: 0.05),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 28),
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(8 + indent, 4, 8, 4),
                child: Row(
                  crossAxisAlignment: below == null
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    leading,
                    const SizedBox(width: 9),
                    Expanded(
                      child: _label(
                        below,
                        _RowLabel(
                          label,
                          maxLines: labelLines,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                    if (trailing != null) ...[
                      const SizedBox(width: 6),
                      trailing,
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

/// A row's name. One that is cut off shows in full in a tooltip.
class _RowLabel extends StatelessWidget {
  const _RowLabel(this.text, {required this.maxLines, required this.style});

  final String text;
  final int maxLines;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final label = Text(
        text,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: style,
      );
      if (!_isCutOff(context, constraints.maxWidth)) return label;
      return Tooltip(
        message: text,
        // Screen readers already read the whole name from the row.
        excludeFromSemantics: true,
        waitDuration: const Duration(milliseconds: 600),
        constraints: const BoxConstraints(minHeight: 24, maxWidth: 400),
        child: label,
      );
    },
  );

  bool _isCutOff(BuildContext context, double width) {
    var shown = DefaultTextStyle.of(context).style.merge(style);
    if (MediaQuery.boldTextOf(context)) {
      shown = shown.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    final painter = TextPainter(
      text: TextSpan(text: text, style: shown),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      maxLines: maxLines,
      ellipsis: '\u2026',
    )..layout(maxWidth: width);
    final cutOff = painter.didExceedMaxLines;
    painter.dispose();
    return cutOff;
  }
}

Widget _label(Widget? below, Widget label) => below == null
    ? label
    : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [label, below],
      );

/// The Weekly Review, with a saved session's progress and when the last one
/// finished, then device sync's state (while sync is on) and Settings.
class _SidebarFoot extends ConsumerWidget {
  const _SidebarFoot({required this.selection, required this.onNavigate});

  final SidebarSelection selection;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final review = ref.watch(sidebarWeeklyReviewProvider);
    final sync = ref.watch(sidebarSyncProvider);
    final step = review.resumeStep;
    final days = review.daysSinceFinished;
    final reviewSelected = selection == const SidebarSelection.review();
    final settingsSelected = selection == const SidebarSelection.settings();
    final detail = TextStyle(fontSize: 12, color: scheme.onSurfaceVariant);
    final totalSteps = WeeklyReviewStep.values.length;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SidebarRow(
              leading: Icon(Icons.refresh, size: 18, color: scheme.primary),
              label: l.weeklyReviewCardTitle,
              labelLines: 2,
              selected: reviewSelected,
              onTap: () => onNavigate('/review/weekly'),
              below: step == null && days == null
                  ? null
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (step != null)
                          Text(
                            l.reviewStepCounter(step.index + 1, totalSteps),
                            style: detail,
                          ),
                        if (days != null)
                          Text(
                            days <= 0
                                ? l.weeklyReviewLastFinishedToday
                                : days == 1
                                ? l.weeklyReviewLastFinishedYesterday
                                : l.weeklyReviewLastFinishedDaysAgo(days),
                            style: detail,
                          ),
                        if (step != null) ...[
                          const SizedBox(height: 6),
                          ExcludeSemantics(
                            child: _StepBar(
                              current: step.index,
                              total: totalSteps,
                            ),
                          ),
                          const SizedBox(height: 3),
                        ],
                      ],
                    ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                if (sync == null)
                  const Spacer()
                else ...[
                  Expanded(
                    child: _SyncLine(
                      sync: sync,
                      onPressed: () => onNavigate('/settings/sync'),
                    ),
                  ),
                  IconButton(
                    tooltip: l.syncNow,
                    icon: const Icon(Icons.sync, size: 18),
                    visualDensity: VisualDensity.compact,
                    onPressed: sync.state == SidebarSyncState.syncing
                        ? null
                        : () => ref
                              .read(syncControllerProvider.notifier)
                              .syncNow(),
                  ),
                ],
                const SizedBox(width: 4),
                _SettingsButton(
                  selected: settingsSelected,
                  onPressed: () => onNavigate('/settings'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Seven segments: done steps in the accent, the current one lighter.
class _StepBar extends StatelessWidget {
  const _StepBar({required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) const SizedBox(width: 3),
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                color: i < current
                    ? scheme.primary
                    : i == current
                    ? scheme.primary.withValues(alpha: 0.45)
                    : scheme.outlineVariant,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// "Synced 2 min ago" with a state dot; opens Sync devices.
class _SyncLine extends StatelessWidget {
  const _SyncLine({required this.sync, required this.onPressed});

  final SidebarSync sync;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final label = sidebarSyncLabel(l, sync);
    final dot = switch (sync.state) {
      SidebarSyncState.attention => scheme.error,
      // Amber: worth a look, but nothing is broken here.
      SidebarSyncState.stale => AppColors.seed,
      SidebarSyncState.notYet => scheme.outline,
      SidebarSyncState.synced => context.gtd.nextAction,
      SidebarSyncState.syncing || SidebarSyncState.ready => scheme.primary,
    };
    final attention = sync.state == SidebarSyncState.attention;
    final stale = sync.state == SidebarSyncState.stale;
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(5),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  label,
                  // A long device name must not cut off the date after it.
                  maxLines: stale ? 4 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: attention
                        ? scheme.error
                        : stale
                        ? scheme.onSurface
                        : scheme.onSurfaceVariant,
                    fontWeight: attention ? FontWeight.w600 : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Settings as an icon with its shortcut, so it fits beside the sync line
/// in every language; the tooltip and screen readers name it.
class _SettingsButton extends StatelessWidget {
  const _SettingsButton({required this.selected, required this.onPressed});

  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final mac = isDesktop && Theme.of(context).platform == TargetPlatform.macOS;
    final scale = math.max(
      1.0,
      MediaQuery.textScalerOf(context).scale(12) / 12,
    );
    return Tooltip(
      message: mac ? '${l.settings} (⌘,)' : l.settings,
      excludeFromSemantics: true,
      child: Semantics(
        selected: selected,
        label: l.settings,
        child: TextButton(
          style: TextButton.styleFrom(
            foregroundColor: selected
                ? scheme.primary
                : scheme.onSurfaceVariant,
            backgroundColor: selected
                ? DesktopColors.of(context).sidebarSelection
                : null,
            visualDensity: VisualDensity.compact,
            minimumSize: Size(28 * scale, 28 * scale),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            textStyle: const TextStyle(fontSize: 12),
          ),
          onPressed: onPressed,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.tune, size: 16),
              if (mac) ...[
                const SizedBox(width: 6),
                const ExcludeSemantics(
                  child: Text('⌘,', textDirection: TextDirection.ltr),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
