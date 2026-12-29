import 'entities/entities.dart';

/// Actions of a Project that is not active are not available: a Project on
/// hold, someday, done or dropped means "not now". A read-time rule that never
/// changes Item statuses; re-activating the Project brings its actions back.
///
/// Project detail, Search, Project card counts and the Weekly Review's Waiting
/// for and Calendar steps keep showing these Items; every "what can I do now"
/// surface and the Weekly Review's Actions step filter them.

/// Ids of the Projects in [projects] that are not [ProjectStatus.active].
Set<String> inactiveProjectIds(Iterable<Project> projects) => {
  for (final project in projects)
    if (project.status != ProjectStatus.active) project.id,
};

/// [items] without the open Items of the Projects in [inactiveIds]. Completed
/// Items stay, so "done today" counts are unaffected. This includes Items the
/// user starred for Today: putting a Project on hold is the more deliberate,
/// later decision, and the star survives to reappear on re-activation.
List<Item> withoutInactiveProjectItems(
  List<Item> items,
  Set<String> inactiveIds,
) => inactiveIds.isEmpty
    ? items
    : [
        for (final item in items)
          if (item.projectId == null ||
              !inactiveIds.contains(item.projectId) ||
              item.completedAt != null ||
              item.status == ItemStatus.done)
            item,
      ];
