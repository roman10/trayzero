import '../core/clock.dart';
import '../core/id_generator.dart';
import '../data/repositories/project_repository.dart';
import '../domain/entities/entities.dart';
import '../domain/new_action_context.dart';
import 'save_item.dart';

/// Adds a next action to a Project. The one way to do it in the app, so the
/// Project's default context (ADR 0027) applies everywhere alike.
final class AddProjectNextAction {
  AddProjectNextAction({
    required this.projects,
    required this.saveItem,
    required this.clock,
    required this.ids,
  });
  final ProjectRepository projects;
  final SaveItem saveItem;
  final Clock clock;
  final IdGenerator ids;

  /// [context] says which context was chosen for the action, if any; the
  /// Project's default context is copied otherwise. [sectionId] files the
  /// action in a section of the Project.
  Future<Item> call(
    String projectId,
    String title, {
    NewActionContext context = const NewActionContext.byDefault(),
    String? sectionId,
    String? notes,
    String? addedBy,
    String? reservedId,
  }) async {
    final text = title.trim();
    if (text.isEmpty) throw ArgumentError('An action needs a title');
    final project = await projects.getById(projectId);
    if (project == null) throw StateError('Project no longer exists');
    final now = clock.now();
    // An undated action has no reminders. Report the result of the write
    // itself, so an error after it can't lead to a duplicate retry.
    return saveItem.write(
      Item(
        id: reservedId ?? ids.newId(),
        notes: notes,
        addedBy: addedBy,
        title: text,
        status: ItemStatus.nextAction,
        projectId: projectId,
        sectionId: sectionId,
        contextId: context.resolve(project.defaultContextId),
        createdAt: now,
        updatedAt: now,
      ),
    );
  }
}
