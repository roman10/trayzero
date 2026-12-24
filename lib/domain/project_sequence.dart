import 'entities/entities.dart';

/// Sequential projects: a read-time rule that never changes Item statuses.
///
/// A sequential project's *open steps* are its open next actions, waiting-for
/// and calendar Items, in project order. Each section of the project
/// (ADR 0015) is its own sequence, and the steps in no section form one more;
/// a project without sections is a single sequence. Only the first open step
/// of each sequence is current; every other next action is queued and waits
/// its turn. When a current step is a waiting-for, calendar or deferred Item,
/// the next actions behind it stay queued: that sequence is blocked on it.
///
/// Parallel projects (the default) have no current or queued steps; their
/// sections only group. In Phases mode, sections run in display order.
/// Within the first nonempty phase, all steps are current unless the user
/// selected one at a time. Unsectioned work runs independently.

/// The first nonempty section in display order. Unsectioned and recurring
/// work never holds up a phase. Only pass steps visible to the caller.
Section? activePhase(Iterable<Item> items, List<Section> sections) {
  final occupied = {
    for (final item in items.where(_isOpenStep)) item.sectionId,
  };
  return sections.where((s) => occupied.contains(s.id)).firstOrNull;
}

/// Where a next action sits in a sequential project.
enum ProjectStepState { current, queued }

/// Recurring Items never take part in a sequence: their next occurrence
/// moves on its own schedule, so they behave as in a parallel project.
bool isOpenProjectStep(Item item) => _isOpenStep(item);

bool _isOpenStep(Item item) =>
    item.completedAt == null &&
    item.recurrence == null &&
    switch (item.status) {
      ItemStatus.nextAction ||
      ItemStatus.waiting ||
      ItemStatus.calendar => true,
      _ => false,
    };

/// The project screen's order: manual `projectSortOrder`, then creation, then
/// id so two Items never tie and every surface agrees on the current step.
int compareProjectOrder(Item a, Item b) {
  final order = a.projectSortOrder.compareTo(b.projectSortOrder);
  if (order != 0) return order;
  final created = a.createdAt.compareTo(b.createdAt);
  return created != 0 ? created : a.id.compareTo(b.id);
}

/// The first open step of one sequence among one project's [items]: those in
/// section [sectionId], or in no section when it is null. Null when that
/// sequence has no open step.
Item? currentProjectStep(Iterable<Item> items, {String? sectionId}) {
  Item? first;
  for (final item in items) {
    if (item.sectionId != sectionId || !_isOpenStep(item)) continue;
    if (first == null || compareProjectOrder(item, first) < 0) first = item;
  }
  return first;
}

/// The current step of every sequence among one project's [items], keyed by
/// section id (null: the steps in no section).
Map<String?, Item> currentProjectSteps(Iterable<Item> items) {
  final current = <String?, Item>{};
  for (final item in items.where(_isOpenStep)) {
    final first = current[item.sectionId];
    if (first == null || compareProjectOrder(item, first) < 0) {
      current[item.sectionId] = item;
    }
  }
  return current;
}

/// The step state of every next action in one sequential project's [items].
/// Current steps appear only when they are next actions, unless [allSteps]
/// asks for waiting-for and calendar steps too.
Map<String, ProjectStepState> projectStepStates(
  Iterable<Item> items, {
  bool allSteps = false,
  // null means independent sequential sections (the original behavior).
  List<Section>? phases,
}) {
  final active = phases == null ? null : activePhase(items, phases);
  final known = phases?.map((s) => s.id).toSet();
  final current = {
    for (final step in currentProjectSteps(items).values) step.id,
  };
  bool isCurrent(Item item) {
    if (known == null) return current.contains(item.id);
    if (!known.contains(item.sectionId)) return true;
    return active != null &&
        item.sectionId == active.id &&
        (!active.oneAtATime || current.contains(item.id));
  }

  return {
    for (final item in items)
      if (_isOpenStep(item) &&
          (allSteps || item.status == ItemStatus.nextAction))
        item.id: isCurrent(item)
            ? ProjectStepState.current
            : ProjectStepState.queued,
  };
}

/// Ids of the queued next actions among [steps], the open Items of any
/// number of sequential projects (Items outside a project are ignored).
Set<String> queuedStepIds(
  Iterable<Item> steps, {
  Map<String, List<Section>> phases = const {},
}) {
  final byProject = <String, List<Item>>{};
  for (final item in steps) {
    final projectId = item.projectId;
    if (projectId != null) (byProject[projectId] ??= []).add(item);
  }
  return {
    for (final entry in byProject.entries)
      for (final MapEntry(:key, :value) in projectStepStates(
        entry.value,
        phases: phases[entry.key],
      ).entries)
        if (value == ProjectStepState.queued) key,
  };
}

/// A queued step still surfaces as a next action once the user has committed
/// it to Today. A deadline alone does not make a queued step actionable.
bool surfacesWhileQueued(Item item) => item.focusedAt != null;

/// [nextActions] without the queued steps in [queuedIds] that have no reason
/// of their own to surface. [todayEnabled] false ignores Today stamps, which
/// the user can neither see nor clear while Today is off.
List<Item> withoutQueuedSteps(
  List<Item> nextActions,
  Set<String> queuedIds, {
  required bool todayEnabled,
}) => queuedIds.isEmpty
    ? nextActions
    : [
        for (final item in nextActions)
          if (!queuedIds.contains(item.id) ||
              (todayEnabled && surfacesWhileQueued(item)))
            item,
      ];
