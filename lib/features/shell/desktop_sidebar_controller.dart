import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../application/current_time.dart';
import '../../application/providers.dart';
import '../../application/sync/stale_devices.dart';
import '../../application/sync/sync_controller.dart';
import '../../application/sync/sync_providers.dart';
import '../../core/clock.dart';
import '../../core/sync_location.dart';
import '../../domain/entities/entities.dart';
import '../../domain/project_next_step.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/localized_dates.dart';
import '../engage/today_controller.dart';
import '../projects/project_preferences.dart';
import '../projects/project_table_controller.dart';
import '../projects/projects_controller.dart';
import '../settings/settings_controller.dart';

/// Live counts beside the sidebar's GTD lists. [today] is null while Today
/// is turned off; otherwise it counts what Today lists: the Calendar band
/// (due today and overdue) and the starred items.
typedef SidebarCounts = ({
  int inbox,
  int? today,
  int nextActions,
  int calendar,
  int waiting,
  int projects,
  int someday,
});

final sidebarCountsProvider = Provider.autoDispose<SidebarCounts>((ref) {
  int count<T>(AsyncValue<List<T>> value) => value.valueOrNull?.length ?? 0;
  // Waiting and Someday only need how many, not the Items.
  final statusCounts =
      ref.watch(openItemCountsProvider).valueOrNull ?? const {};
  final today = ref.watch(todayEnabledProvider)
      ? ref.watch(engageCalendarBandProvider).length +
            (ref.watch(todayViewProvider).valueOrNull?.focused.length ?? 0)
      : null;
  return (
    inbox: ref.watch(inboxCountProvider).valueOrNull ?? 0,
    today: today,
    nextActions: count(ref.watch(nextActionsProvider)),
    // The same two lists the Review screen shows: past due, then today and
    // upcoming.
    calendar:
        ref.watch(pastDueItemsProvider).length +
        ref.watch(calendarItemsProvider).length,
    waiting: statusCounts[ItemStatus.waiting] ?? 0,
    projects: ref.watch(activeProjectCountProvider).valueOrNull ?? 0,
    someday: statusCounts[ItemStatus.someday] ?? 0,
  );
});

/// One context row: the context and its available next actions.
typedef SidebarContext = ({GtdContext context, int count});

/// Every context, in the user's order, with how many available next actions
/// it holds (the count Next actions shows when filtered to it).
List<SidebarContext> sidebarContexts(
  List<GtdContext> contexts,
  Iterable<Item> nextActions,
) {
  final counts = <String, int>{};
  for (final item in nextActions) {
    final id = item.contextId;
    if (id != null) counts[id] = (counts[id] ?? 0) + 1;
  }
  return [for (final c in contexts) (context: c, count: counts[c.id] ?? 0)];
}

final sidebarContextsProvider = Provider.autoDispose<List<SidebarContext>>(
  (ref) => sidebarContexts(
    ref.watch(contextsProvider).valueOrNull ?? const [],
    ref.watch(nextActionsProvider).valueOrNull ?? const [],
  ),
);

/// One active project row. [needsNextAction] is the Projects table's
/// "No next action defined" state ([ProjectNextState.stalled]), the same
/// check the Projects screen and Weekly Review use.
typedef SidebarProject = ({
  Project project,
  int openItems,
  bool needsNextAction,
});

/// Active projects under one heading: an area of focus ([areaName]), the
/// unfiled ones, or all of them when there are no areas ([areaName] null and
/// [unfiled] false). [foldKey] is what the group's fold is saved under
/// (see [ProjectSection.areaFoldKey]); null for the single list, which has
/// no heading to fold.
typedef SidebarProjectGroup = ({
  String? areaName,
  bool unfiled,
  String? foldKey,
  List<SidebarProject> projects,
});

/// Open Items of a project, from [counts] by status. The project's own
/// umbrella row is not one of its Items.
int openProjectItems(Map<ItemStatus, int> counts) => counts.entries
    .where((e) => e.key != ItemStatus.project)
    .fold(0, (sum, e) => sum + e.value);

/// Active projects grouped and ordered as on the Projects screen
/// ([groupProjects]).
List<SidebarProjectGroup> sidebarProjectGroups(
  List<Project> projects,
  List<Area> areas,
  Map<String, Map<ItemStatus, int>> counts,
  Map<String, ProjectNextSummary> summaries, {
  ProjectSortOrder sort = ProjectSortOrder.name,
}) => [
  for (final section in groupProjects(projects, areas, sort: sort))
    if (section.isActiveGroup)
      (
        areaName: section.areaName,
        unfiled: section.kind == ProjectSectionKind.unfiled,
        foldKey: section.areaFoldKey,
        projects: [
          for (final project in section.projects)
            (
              project: project,
              openItems: openProjectItems(counts[project.id] ?? const {}),
              needsNextAction:
                  summaries[project.id]?.state == ProjectNextState.stalled,
            ),
        ],
      ),
];

final sidebarProjectGroupsProvider =
    Provider.autoDispose<List<SidebarProjectGroup>>(
      (ref) => sidebarProjectGroups(
        ref.watch(projectsProvider).valueOrNull ?? const [],
        ref.watch(areasProvider).valueOrNull ?? const [],
        ref.watch(projectStatusCountsProvider).valueOrNull ?? const {},
        ref.watch(projectNextSummariesProvider).valueOrNull ?? const {},
        sort: ref.watch(projectSortOrderProvider),
      ),
    );

/// Up to this many active projects, the sidebar lists every area open by
/// default; past it, the areas start folded so the sidebar stays short.
const sidebarUnfoldedProjectLimit = 12;

/// The area groups the sidebar folds before the user has chosen: none for
/// up to [sidebarUnfoldedProjectLimit] active projects, otherwise all.
Set<String> sidebarDefaultFoldedAreas(List<SidebarProjectGroup> groups) {
  final total = groups.fold(0, (sum, g) => sum + g.projects.length);
  if (total <= sidebarUnfoldedProjectLimit) return const {};
  return {for (final g in groups) ?g.foldKey};
}

/// The area groups the sidebar shows folded: the user's [saved] choice, or
/// until there is one the default ([sidebarDefaultFoldedAreas]); except the
/// group listing [revealProjectId], the selected project, which is shown
/// open without changing the saved choice. A single list without areas has
/// no folds.
Set<String> sidebarFoldedAreas(
  List<SidebarProjectGroup> groups, {
  Set<String>? saved,
  String? revealProjectId,
}) {
  final keys = {for (final g in groups) ?g.foldKey};
  if (keys.isEmpty) return const {};
  final reveal = revealProjectId == null
      ? null
      : groups
            .where(
              (g) => g.projects.any((p) => p.project.id == revealProjectId),
            )
            .firstOrNull
            ?.foldKey;
  return {
    for (final key in saved ?? sidebarDefaultFoldedAreas(groups))
      if (keys.contains(key) && key != reveal) key,
  };
}

/// The selected project whose area the user folded again in the sidebar,
/// so the sidebar no longer holds that area open for it. Not saved: a
/// different selection is revealed afresh.
final sidebarRevealDismissedProvider = StateProvider<String?>((ref) => null);

/// The Weekly Review at the sidebar's foot: the step a saved review resumes
/// at, and how many calendar days ago the last one finished.
typedef SidebarWeeklyReview = ({
  WeeklyReviewStep? resumeStep,
  int? daysSinceFinished,
});

/// Calendar days from [finished] to [now], in local time.
int calendarDaysSince(DateTime finished, DateTime now) {
  DateTime day(DateTime d) {
    final local = d.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  return (day(now).difference(day(finished)).inHours / 24).round();
}

final sidebarWeeklyReviewProvider = Provider.autoDispose<SidebarWeeklyReview>((
  ref,
) {
  final finished = ref.watch(latestWeeklyReviewProvider).valueOrNull;
  final completedAt = finished?.completedAt;
  return (
    resumeStep: ref.watch(resumableWeeklyReviewProvider)?.currentStep,
    daysSinceFinished: completedAt == null
        ? null
        : calendarDaysSince(completedAt, ref.watch(currentTimeProvider)),
  );
});

/// Device sync, as the sidebar's foot reports it. [stale]: sync works here,
/// but another device has not synced for days.
enum SidebarSyncState { synced, syncing, notYet, attention, stale, ready }

/// When [state] is [SidebarSyncState.synced], [at] is when the last sync
/// finished and [since] how long ago that was. [stale] are the devices
/// [SidebarSyncState.stale] is about.
typedef SidebarSync = ({
  SidebarSyncState state,
  DateTime? at,
  Duration? since,
  List<DeviceContact> stale,
});

SidebarSync _sidebarSync(
  SidebarSyncState state, {
  DateTime? at,
  Duration? since,
  List<DeviceContact> stale = const [],
}) => (state: state, at: at, since: since, stale: stale);

String sidebarSyncLabel(AppLocalizations l, SidebarSync sync) {
  final since = sync.since;
  final at = sync.at;
  return switch (sync.state) {
    SidebarSyncState.attention => l.syncSidebarNeedsAttention,
    SidebarSyncState.syncing => l.syncSyncing,
    SidebarSyncState.notYet => l.syncNotYet,
    SidebarSyncState.ready => l.syncLanReady,
    SidebarSyncState.stale => switch (sync.stale) {
      [final device] => l.syncSidebarDeviceLastSynced(
        device.name,
        DateFormat.MMMd(l.dateLocaleName).format(device.lastSynced.toLocal()),
      ),
      // Naming one would hide the others.
      final devices => l.syncSidebarDevicesSilent(devices.length),
    },
    SidebarSyncState.synced =>
      since == null || since.inMinutes < 1
          ? l.syncSyncedJustNow
          : since.inHours < 1
          ? l.syncSyncedMinutesAgo(since.inMinutes)
          : since.inDays < 1 || at == null
          ? l.syncSyncedHoursAgo(since.inHours)
          : l.syncLastSynced(
              DateFormat.MMMd(l.dateLocaleName).format(at.toLocal()),
            ),
  };
}

/// Device sync's status as the sidebar reads it; null while the sync
/// settings are hidden.
final sidebarSyncStatusProvider = Provider.autoDispose<SyncStatus?>(
  (ref) => syncPreviewEnabled ? ref.watch(syncControllerProvider) : null,
);

/// The sidebar's sync line, or null while device sync is off (or not yet
/// read). An idle device shows its last problem. "Synced 2 min ago" moves on
/// by itself: the provider wakes when the label would change.
final sidebarSyncProvider = Provider.autoDispose<SidebarSync?>((ref) {
  final status = ref.watch(sidebarSyncStatusProvider);
  if (status == null || !status.loaded || status.membership == null) {
    return null;
  }
  // Watched whatever shows now, so a sync does not make it start over.
  final stale = ref.watch(staleSyncDevicesProvider);
  if (status.running) return _sidebarSync(SidebarSyncState.syncing);
  if (status.issue != null) return _sidebarSync(SidebarSyncState.attention);
  if (stale.isNotEmpty) {
    return _sidebarSync(SidebarSyncState.stale, stale: stale);
  }
  if (status.membership?.location is LanHostLocation) {
    return _sidebarSync(SidebarSyncState.ready);
  }
  final last = status.lastSuccess;
  if (last == null) return _sidebarSync(SidebarSyncState.notYet);
  final clock = ref.watch(clockProvider);
  final since = clock.now().difference(last);
  final next = since < const Duration(hours: 1)
      ? last.add(Duration(minutes: since.inMinutes + 1))
      : last.add(Duration(hours: since.inHours + 1));
  ref.onDispose(clock.scheduleAt(next, ref.invalidateSelf));
  return _sidebarSync(SidebarSyncState.synced, at: last, since: since);
});
