import 'entities/entities.dart';

/// Whether an active project has movement defined, in the GTD sense.
///
/// - [healthy]: at least one next action exists (a step owned by the user
///   and parked on a context list).
/// - [awaiting]: no next action, but at least one waiting-for or scheduled
///   (calendar) item — the project is still in motion via another party
///   or a fixed date.
/// - [stalled]: nothing is moving the project forward. Someday/maybe and
///   reference items do not count, since they are explicitly deferred or
///   purely informational. Inbox items inside the project also don't count
///   — they haven't been clarified yet.
enum ProjectMovement { healthy, awaiting, stalled }

ProjectMovement projectMovement(Iterable<Item> items) =>
    projectMovementOfStatuses(items.map((i) => i.status));

/// [projectMovement] over just the statuses present, for read models that
/// aggregate in the database instead of loading every Item.
ProjectMovement projectMovementOfStatuses(Iterable<ItemStatus> statuses) {
  var hasAwaiting = false;
  for (final status in statuses) {
    switch (status) {
      case ItemStatus.nextAction:
        return ProjectMovement.healthy;
      case ItemStatus.waiting:
      case ItemStatus.calendar:
        hasAwaiting = true;
      case ItemStatus.inbox:
      case ItemStatus.project:
      case ItemStatus.someday:
      case ItemStatus.reference:
      case ItemStatus.done:
      case ItemStatus.trashed:
        break;
    }
  }
  return hasAwaiting ? ProjectMovement.awaiting : ProjectMovement.stalled;
}

/// Whether [project] is active yet none of its open [items] keeps it moving:
/// the moment GTD says to decide the next action, instead of letting the
/// project quietly stall until the Weekly Review.
bool projectNeedsNextStep(Project project, Iterable<Item> items) =>
    project.status == ProjectStatus.active &&
    projectMovement(items) == ProjectMovement.stalled;
