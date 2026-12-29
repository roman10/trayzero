import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/current_time.dart';
import '../../application/providers.dart';
import '../../domain/entities/entities.dart';
import '../../domain/project_availability.dart';
import '../../domain/project_movement.dart';

/// Progress is written before the displayed step changes. A failed write keeps
/// the current step available for retry; leaving never marks a Review complete.
class WeeklyReviewController extends AutoDisposeAsyncNotifier<ReviewLog> {
  bool _saving = false;

  @override
  Future<ReviewLog> build() => ref.read(startWeeklyReviewProvider).call();

  Future<bool> moveTo(WeeklyReviewStep step) async {
    final review = state.valueOrNull;
    if (_saving || review == null) return false;
    _saving = true;
    try {
      await ref.read(saveWeeklyReviewStepProvider).call(review.id, step);
      state = AsyncData(
        ReviewLog(
          id: review.id,
          type: review.type,
          startedAt: review.startedAt,
          notes: review.notes,
          currentStep: step,
        ),
      );
      return true;
    } finally {
      _saving = false;
    }
  }

  Future<bool> finish() async {
    final review = state.valueOrNull;
    if (_saving || review == null) return false;
    _saving = true;
    try {
      await ref.read(finishWeeklyReviewProvider).call(review.id);
      return true;
    } finally {
      _saving = false;
    }
  }
}

final weeklyReviewControllerProvider =
    AsyncNotifierProvider.autoDispose<WeeklyReviewController, ReviewLog>(
      WeeklyReviewController.new,
    );

class ReviewProject {
  const ReviewProject(this.project, this.movement, {this.inactive = false});
  final Project project;
  final ProjectMovement movement;

  /// Active, but no linked Item created, edited, or completed in
  /// [inactiveProjectDays] days (ADR 0007).
  final bool inactive;
}

/// Days without action activity after which an active Project is flagged.
const inactiveProjectDays = 14;

/// Whether an active Project has gone quiet: its latest Item activity (or,
/// when newer or absent, its own creation) is [inactiveProjectDays] or more
/// days before [now].
bool isProjectInactive(Project project, DateTime? lastActivity, DateTime now) {
  if (project.status != ProjectStatus.active) return false;
  final created = project.createdAt;
  final last = lastActivity == null || created.isAfter(lastActivity)
      ? created
      : lastActivity;
  return !last.isAfter(now.subtract(const Duration(days: inactiveProjectDays)));
}

/// The active Projects, for the Projects step: stalled ones (no next action)
/// at the top, then inactive ones, then the rest. Projects on hold or someday
/// wait for the Someday step (see [pausedReviewProjects]). Waiting and scheduled work count as
/// movement, matching the Project detail policy. The order ignores review
/// state so cards don't jump when the user marks one reviewed.
List<ReviewProject> reviewProjects(
  List<Project> projects,
  List<Item> items, {
  Map<String, DateTime> activity = const {},
  DateTime? now,
}) {
  final byProject = <String, List<Item>>{};
  for (final item in items) {
    if (item.projectId != null) (byProject[item.projectId!] ??= []).add(item);
  }
  final result = projects
      .where((p) => p.status == ProjectStatus.active)
      .map(
        (p) => ReviewProject(
          p,
          projectMovement(byProject[p.id] ?? const []),
          inactive: now != null && isProjectInactive(p, activity[p.id], now),
        ),
      )
      .toList();
  int priority(ReviewProject p) => p.movement == ProjectMovement.stalled
      ? 0
      : p.inactive
      ? 1
      : 2;
  result.sort((a, b) {
    final rank = priority(a).compareTo(priority(b));
    if (rank != 0) return rank;
    final title = a.project.title.toLowerCase().compareTo(
      b.project.title.toLowerCase(),
    );
    return title != 0 ? title : a.project.id.compareTo(b.project.id);
  });
  return result;
}

/// A Project on hold or someday, and how many open actions wait in it.
typedef PausedProject = ({Project project, int openActions});

/// The Projects the Someday step offers to make active again: Someday ones,
/// then On hold ones, each by title.
List<PausedProject> pausedReviewProjects(
  List<Project> projects,
  List<Item> items,
) {
  final open = <String, int>{};
  for (final item in items) {
    final id = item.projectId;
    if (id == null ||
        item.completedAt != null ||
        item.status == ItemStatus.done ||
        item.status == ItemStatus.reference) {
      continue;
    }
    open.update(id, (n) => n + 1, ifAbsent: () => 1);
  }
  List<PausedProject> withStatus(ProjectStatus status) =>
      [
        for (final p in projects)
          if (p.status == status) (project: p, openActions: open[p.id] ?? 0),
      ]..sort((a, b) {
        final title = a.project.title.toLowerCase().compareTo(
          b.project.title.toLowerCase(),
        );
        return title != 0 ? title : a.project.id.compareTo(b.project.id);
      });
  return [
    ...withStatus(ProjectStatus.someday),
    ...withStatus(ProjectStatus.onHold),
  ];
}

/// The open [items] a step lists. The Actions step leaves out those of
/// [inactiveProjects], as Do does. Waiting for and Calendar keep them: a reply
/// or a date can matter while its Project is paused.
List<Item> reviewStepItems(
  List<Item> items,
  WeeklyReviewStep step,
  DateTime now, {
  Set<String> inactiveProjects = const {},
}) {
  if (step == WeeklyReviewStep.actions) {
    items = withoutInactiveProjectItems(items, inactiveProjects);
  }
  final status = switch (step) {
    WeeklyReviewStep.capture || WeeklyReviewStep.inbox => ItemStatus.inbox,
    WeeklyReviewStep.actions => ItemStatus.nextAction,
    WeeklyReviewStep.waiting => ItemStatus.waiting,
    WeeklyReviewStep.calendar => ItemStatus.calendar,
    WeeklyReviewStep.someday => ItemStatus.someday,
    WeeklyReviewStep.projects => null,
  };
  final end = now.isUtc
      ? DateTime.utc(now.year, now.month, now.day + 15)
      : DateTime(now.year, now.month, now.day + 15);
  final result = items
      .where(
        (i) =>
            i.completedAt == null &&
            (step == WeeklyReviewStep.calendar
                ? (i.status == ItemStatus.calendar ||
                      i.status == ItemStatus.nextAction) &&
                    i.dueAt != null &&
                    i.dueAt!.isBefore(end)
                : i.status == status),
      )
      .toList();
  if (step == WeeklyReviewStep.calendar) {
    result.sort((a, b) => a.dueAt!.compareTo(b.dueAt!));
  }
  return result;
}

final weeklyReviewItemsProvider = Provider.autoDispose
    .family<AsyncValue<List<Item>>, WeeklyReviewStep>((ref, step) {
      final now = ref.watch(currentTimeProvider);
      final items = ref.watch(reviewItemsProvider);
      if (step != WeeklyReviewStep.actions) {
        return items.whenData((items) => reviewStepItems(items, step, now));
      }
      final inactive = ref.watch(inactiveProjectIdsProvider);
      if (inactive.hasError) {
        return AsyncError(inactive.error!, inactive.stackTrace!);
      }
      if (!inactive.hasValue) return const AsyncLoading();
      return items.whenData(
        (items) => reviewStepItems(
          items,
          step,
          now,
          inactiveProjects: inactive.value!,
        ),
      );
    });

final weeklyReviewPausedProjectsProvider =
    Provider.autoDispose<AsyncValue<List<PausedProject>>>((ref) {
      final projects = ref.watch(projectsProvider);
      final items = ref.watch(reviewItemsProvider);
      if (projects.hasError) {
        return AsyncError(projects.error!, projects.stackTrace!);
      }
      if (items.hasError) return AsyncError(items.error!, items.stackTrace!);
      if (!projects.hasValue || !items.hasValue) return const AsyncLoading();
      return AsyncData(pausedReviewProjects(projects.value!, items.value!));
    });

/// The Calendar step's look back (GTD's "review previous calendar data"):
/// Calendar items from the last seven days that are already done, including
/// appointments that completed themselves (ADR 0016). Open past items are
/// already in the step's main list.
final weeklyReviewPastCalendarProvider =
    StreamProvider.autoDispose<List<Item>>((ref) {
      final now = ref.watch(currentTimeProvider);
      final from = now.isUtc
          ? DateTime.utc(now.year, now.month, now.day - 7)
          : DateTime(now.year, now.month, now.day - 7);
      return ref
          .watch(itemRepositoryProvider)
          .watchCompletedCalendar(from: from, to: now);
    });

final weeklyReviewProjectsProvider =
    Provider.autoDispose<AsyncValue<List<ReviewProject>>>((ref) {
      final projects = ref.watch(projectsProvider);
      final items = ref.watch(reviewItemsProvider);
      final now = ref.watch(currentTimeProvider);
      // Activity only adds a flag; the list doesn't wait for it.
      final activity =
          ref.watch(projectActivityProvider).valueOrNull ?? const {};
      if (projects.hasError) {
        return AsyncError(projects.error!, projects.stackTrace!);
      }
      if (items.hasError) return AsyncError(items.error!, items.stackTrace!);
      if (!projects.hasValue || !items.hasValue) return const AsyncLoading();
      return AsyncData(
        reviewProjects(
          projects.value!,
          items.value!,
          activity: activity,
          now: now,
        ),
      );
    });
