import '../data/repositories/item_repository.dart';
import '../data/repositories/project_repository.dart';
import '../domain/entities/entities.dart';
import '../domain/project_movement.dart';

/// After the user completes an item, finds the active project that the
/// completion left with no open steps, so the UI can ask what comes next.
/// Returns it with the completed item, or null when the item has no project,
/// was not a step (next action, waiting-for or calendar), or the project
/// still moves.
final class FindProjectNeedingNextStep {
  FindProjectNeedingNextStep({
    required ItemRepository items,
    required ProjectRepository projects,
  }) : _items = items,
       _projects = projects;

  final ItemRepository _items;
  final ProjectRepository _projects;

  Future<({Project project, Item completed})?> call(
    String completedItemId,
  ) async {
    final completed = await _items.getById(completedItemId);
    final projectId = completed?.projectId;
    if (completed == null || projectId == null) return null;
    // Finishing a capture or a someday idea does not end a step, even in a
    // project that was already stalled.
    if (!_isStep(completed.previousStatus)) return null;
    final project = await _projects.getById(projectId);
    if (project == null) return null;
    final open = await _items.getForProject(projectId);
    return projectNeedsNextStep(project, open)
        ? (project: project, completed: completed)
        : null;
  }

  static bool _isStep(ItemStatus? status) => switch (status) {
    ItemStatus.nextAction || ItemStatus.waiting || ItemStatus.calendar => true,
    _ => false,
  };
}
