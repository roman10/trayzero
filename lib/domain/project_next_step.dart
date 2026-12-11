import 'entities/entities.dart';
import 'project_movement.dart';

/// What a project's row in the desktop Projects table says about its next
/// action. Derived from rules that already exist: the available next action
/// comes from Do's own list, and [stalled] reuses [projectMovementOfStatuses].
enum ProjectNextState {
  /// A next action is available now; see [ProjectNextSummary.actionTitle].
  action,

  /// No available next action, but waiting-for or scheduled work moves the
  /// project (including a sequence blocked on such a step).
  awaiting,

  /// Next actions exist but none is available yet (deferred to a later date).
  notStarted,

  /// Nothing moves the project: no next action, waiting or scheduled item.
  stalled,

  /// Not an active project: Do never lists its actions, so the table does not
  /// name one either.
  inactive,
}

class ProjectNextSummary {
  const ProjectNextSummary({
    required this.state,
    this.actionId,
    this.actionTitle,
    this.contextId,
    this.moreSteps = 0,
    this.waitingOn = const [],
    this.waitingCount = 0,
    this.scheduledCount = 0,
  });

  final ProjectNextState state;
  final String? actionId;
  final String? actionTitle;

  /// The context the named next action is filed under.
  final String? contextId;

  /// Open next actions beyond the one named (queued or parallel).
  final int moreSteps;

  /// Distinct people or item titles describing what the project waits on.
  final List<String> waitingOn;

  /// Open waiting-for items, named or not.
  final int waitingCount;

  /// Open calendar (scheduled) items.
  final int scheduledCount;

  @override
  bool operator ==(Object other) =>
      other is ProjectNextSummary &&
      other.state == state &&
      other.actionId == actionId &&
      other.actionTitle == actionTitle &&
      other.contextId == contextId &&
      other.moreSteps == moreSteps &&
      other.waitingCount == waitingCount &&
      other.scheduledCount == scheduledCount &&
      _sameNames(other.waitingOn, waitingOn);

  @override
  int get hashCode => Object.hash(
    state,
    actionId,
    actionTitle,
    contextId,
    moreSteps,
    waitingCount,
    scheduledCount,
    Object.hashAll(waitingOn),
  );

  static bool _sameNames(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Summarises one project from read models the app already keeps.
///
/// [available] is the project's first item in Do's order of available next
/// actions (started, not queued in a sequence, project active), or null.
/// [counts] are its open items per status. [waiting] are its open
/// waiting-for items.
ProjectNextSummary summarizeProjectNext({
  required Project project,
  required Item? available,
  required Map<ItemStatus, int> counts,
  required Iterable<Item> waiting,
}) {
  if (project.status != ProjectStatus.active) {
    return const ProjectNextSummary(state: ProjectNextState.inactive);
  }
  final names = <String>[];
  var waitingCount = 0;
  for (final item in waiting) {
    waitingCount++;
    final who = item.waitingOn?.trim();
    final label = who == null || who.isEmpty ? item.title.trim() : who;
    if (label.isNotEmpty && !names.contains(label)) names.add(label);
  }
  final nextCount = counts[ItemStatus.nextAction] ?? 0;
  final scheduledCount = counts[ItemStatus.calendar] ?? 0;
  if (available != null) {
    return ProjectNextSummary(
      state: ProjectNextState.action,
      actionId: available.id,
      actionTitle: available.title,
      contextId: available.contextId,
      moreSteps: nextCount > 0 ? nextCount - 1 : 0,
      waitingOn: names,
      waitingCount: waitingCount,
      scheduledCount: scheduledCount,
    );
  }
  final scheduledOrWaiting =
      (counts[ItemStatus.waiting] ?? 0) + scheduledCount;
  final state =
      projectMovementOfStatuses(counts.keys) == ProjectMovement.stalled
      ? ProjectNextState.stalled
      // Open next actions that Do does not list: a deferred step, or one
      // queued behind a waiting or scheduled step.
      : scheduledOrWaiting > 0
      ? ProjectNextState.awaiting
      : ProjectNextState.notStarted;
  return ProjectNextSummary(
    state: state,
    waitingOn: names,
    waitingCount: waitingCount,
    scheduledCount: scheduledCount,
  );
}
