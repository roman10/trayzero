import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../domain/entities/entities.dart';
import '../../domain/project_next_step.dart';
import '../settings/settings_controller.dart';
import 'projects_controller.dart';

/// Per-project next-action summary for the desktop Projects table.
///
/// Built from providers the app already watches (the available next actions,
/// per-project status counts and waiting-for items), so one pass serves every
/// row and no row issues its own query. The available list is Do's own, so
/// deferred, queued and inactive-project actions never show up here.
final projectNextSummariesProvider =
    Provider.autoDispose<AsyncValue<Map<String, ProjectNextSummary>>>((ref) {
      final projects = ref.watch(projectsProvider);
      final available = ref.watch(nextActionsProvider);
      final counts = ref.watch(projectStatusCountsProvider);
      final waiting = ref.watch(waitingForProvider);
      final priorityFirst =
          ref.watch(actionPriorityModeProvider) ==
          ActionPriorityMode.highestFirst;
      for (final source in [projects, available, counts, waiting]) {
        if (source.hasError) {
          return AsyncError(source.error!, source.stackTrace!);
        }
      }
      if (!projects.hasValue ||
          !available.hasValue ||
          !counts.hasValue ||
          !waiting.hasValue) {
        return const AsyncLoading();
      }
      final ordered = priorityFirst
          ? highestPriorityFirst(available.value!)
          : available.value!;
      final first = <String, Item>{};
      for (final item in ordered) {
        final id = item.projectId;
        if (id != null) first.putIfAbsent(id, () => item);
      }
      final waitingBy = <String, List<Item>>{};
      for (final item in waiting.value!) {
        final id = item.projectId;
        if (id != null) (waitingBy[id] ??= []).add(item);
      }
      return AsyncData({
        for (final p in projects.value!)
          p.id: summarizeProjectNext(
            project: p,
            available: first[p.id],
            counts: counts.value![p.id] ?? const {},
            waiting: waitingBy[p.id] ?? const [],
          ),
      });
    });

/// How many projects the page has, under its "Added by" filter, and how many
/// active ones of those have no next action, or null while the summaries load. The Projects page's filter
/// shows both.
typedef ProjectsNextCounts = ({int total, int noNextAction});

final projectsNextCountsProvider = Provider.autoDispose<ProjectsNextCounts?>((
  ref,
) {
  final summaries = ref.watch(projectNextSummariesProvider).valueOrNull;
  if (summaries == null) return null;
  final sections = ref.watch(projectsPageSectionsProvider).valueOrNull;
  if (sections == null) return null;
  final listed = [for (final section in sections) ...section.projects];
  final blank = listed.where(
    (p) => summaries[p.id]?.state == ProjectNextState.stalled,
  );
  return (total: listed.length, noNextAction: blank.length);
});

/// The active projects without a next action, in the order the table lists
/// them: what Return, Up and Down step through in the row editor.
final projectBlankIdsProvider = Provider.autoDispose<List<String>>((ref) {
  final sections = ref.watch(projectsPageSectionsProvider).valueOrNull;
  final summaries = ref.watch(projectNextSummariesProvider).valueOrNull;
  if (sections == null || summaries == null) return const [];
  return [
    for (final section in sections)
      if (section.isActiveGroup)
        for (final project in section.projects)
          if (summaries[project.id]?.state == ProjectNextState.stalled)
            project.id,
  ];
});

/// Context names by id, for the context a row's next action is filed under.
final contextNamesProvider = Provider.autoDispose<Map<String, String>>(
  (ref) => {
    for (final c in ref.watch(contextsProvider).valueOrNull ?? const [])
      c.id: c.name,
  },
);
