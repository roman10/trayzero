import '../core/clock.dart';
import '../core/id_generator.dart';
import '../data/db/database.dart';
import '../data/repositories/project_repository.dart';
import '../domain/entities/entities.dart';
import 'save_item.dart';

/// Creates an active Project, optionally with its first next actions in
/// order, in one transaction. `addedBy` names the AI assistant that asked
/// for it (ADR 0023 §7); null when the person made it.
final class CreateProject {
  CreateProject({
    required AppDatabase database,
    required ProjectRepository projects,
    required SaveItem saveItem,
    required Clock clock,
    required IdGenerator ids,
  }) : _database = database,
       _projects = projects,
       _saveItem = saveItem,
       _clock = clock,
       _ids = ids;

  final AppDatabase _database;
  final ProjectRepository _projects;
  final SaveItem _saveItem;
  final Clock _clock;
  final IdGenerator _ids;

  /// Shared with planning so approved actions keep their preview ids.
  IdGenerator get ids => _ids;

  Future<({Project project, List<Item> actions})> call({
    required String title,
    String? outcome,
    String? areaId,
    List<String> actions = const [],
    String? addedBy,
  }) => _database.transaction(() async {
    final now = _clock.now();
    final project = Project(
      id: _ids.newId(),
      title: title,
      outcome: outcome,
      areaId: areaId,
      status: ProjectStatus.active,
      createdAt: now,
      updatedAt: now,
      addedBy: addedBy,
    );
    await _projects.upsert(project);
    final created = <Item>[];
    for (final action in actions) {
      // Undated, so there are no reminders to reconcile. SaveItem puts each
      // at the end of the Project's order.
      created.add(
        await _saveItem.write(
          Item(
            id: _ids.newId(),
            title: action,
            status: ItemStatus.nextAction,
            projectId: project.id,
            createdAt: now,
            updatedAt: now,
            addedBy: addedBy,
          ),
        ),
      );
    }
    return (project: project, actions: created);
  });
}
