import '../data/repositories/item_repository.dart';
import '../data/repositories/project_repository.dart';
import '../domain/entities/entities.dart';
import '../domain/project_sequence.dart';

/// Names the step a sequential Project moves on to when its current step is
/// completed, so completion feedback can say what is next.
final class FindNextProjectStep {
  FindNextProjectStep({
    required ItemRepository items,
    required ProjectRepository projects,
  }) : _items = items,
       _projects = projects;

  final ItemRepository _items;
  final ProjectRepository _projects;

  /// Call before completing [itemId]. The returned lookup, run after the
  /// completion, yields the next action that became current in the same
  /// section, or null when [itemId] was not a current step of a sequential
  /// Project or no next action follows it there.
  Future<Future<Item?> Function()> before(String itemId) async {
    final item = await _items.getById(itemId);
    final projectId = item?.projectId;
    if (projectId == null) return _none;
    final project = await _projects.getById(projectId);
    if (project == null || !project.sequential) return _none;
    Future<Item?> current() async => currentProjectStep(
      await _items.getForProject(projectId),
      sectionId: item!.sectionId,
    );
    if ((await current())?.id != itemId) return _none;
    return () async {
      final next = await current();
      return next?.status == ItemStatus.nextAction && next!.id != itemId
          ? next
          : null;
    };
  }

  static Future<Item?> _none() async => null;
}
