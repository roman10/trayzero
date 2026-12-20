import '../data/repositories/item_repository.dart';
import '../data/repositories/project_repository.dart';
import '../data/repositories/project_section_repository.dart';
import '../domain/entities/entities.dart';
import '../domain/project_sequence.dart';

/// Names the step a sequential Project moves on to when its current step is
/// completed, so completion feedback can say what is next.
final class FindNextProjectStep {
  FindNextProjectStep({
    required ItemRepository items,
    required ProjectRepository projects,
    required ProjectSectionRepository sections,
  }) : _items = items,
       _sections = sections,
       _projects = projects;

  final ItemRepository _items;
  final ProjectRepository _projects;
  final ProjectSectionRepository _sections;

  /// Call before completing [itemId]. The returned lookup, run after the
  /// completion, yields a single next action newly made current, either
  /// in the same sequence or as the next phase opens.
  Future<Future<Item?> Function()> before(String itemId) async {
    final item = await _items.getById(itemId);
    final projectId = item?.projectId;
    if (projectId == null) return _none;
    final project = await _projects.getById(projectId);
    if (project == null || !project.sequential) return _none;
    // Only announce a unique newly available action. A parallel phase
    // may have several current actions, including ones already available.
    if (project.phased) {
      Future<Set<String>> queued() async => queuedStepIds(
        await _items.getForProject(projectId),
        phases: {projectId: await _sections.getForProject(projectId)},
      );
      final before = await queued();
      if (before.isEmpty ||
          before.contains(itemId) ||
          !isOpenProjectStep(item!)) {
        return _none;
      }
      return () async {
        final unlocked = before.difference(await queued());
        if (unlocked.length != 1) return null;
        final next = await _items.getById(unlocked.single);
        return next?.status == ItemStatus.nextAction &&
                next?.projectId == projectId
            ? next
            : null;
      };
    }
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
