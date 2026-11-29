import '../core/clock.dart';
import '../core/id_generator.dart';
import '../data/db/database.dart';
import '../data/repositories/project_repository.dart';
import '../domain/entities/entities.dart';
import 'save_item.dart';

/// Turns a captured inbox row into a project plus its first next-action.
///
/// The original item is reshaped (status → nextAction, retitled to the
/// caller's `firstActionTitle`, e.g. "Define next action for …" in the app
/// language) and attached to a new project carrying the captured title as the
/// outcome shell. The project and the reshaped item
/// are written in one transaction, so a failure leaves no orphan project and
/// a retry cannot duplicate it. The item save goes through [SaveItem], and
/// its reminders are reconciled only after the transaction commits.
final class ConvertToProject {
  ConvertToProject({
    required AppDatabase database,
    required ProjectRepository projects,
    required SaveItem saveItem,
    required Clock clock,
    required IdGenerator ids,
  })  : _database = database,
        _projects = projects,
        _saveItem = saveItem,
        _clock = clock,
        _ids = ids;

  final AppDatabase _database;
  final ProjectRepository _projects;
  final SaveItem _saveItem;
  final Clock _clock;
  final IdGenerator _ids;

  /// [firstActionTitle] is saved as user data, so the caller supplies it
  /// already localized for the app language.
  Future<({Project project, Item firstAction})> call(
    Item original, {
    required String firstActionTitle,
  }) async {
    final now = _clock.now();
    final result = await _database.transaction(() async {
      final sourceId = original.projectId;
      var areaId = original.areaId;
      if (areaId == null && sourceId != null) {
        areaId = (await _projects.getById(sourceId))?.areaId;
      }
      final project = Project(
        id: _ids.newId(),
        title: original.title,
        outcome: original.notes,
        areaId: areaId,
        status: ProjectStatus.active,
        createdAt: now,
        updatedAt: now,
      );
      await _projects.upsert(project);
      final firstAction = await _saveItem.write(original.copyWith(
        title: firstActionTitle,
        status: ItemStatus.nextAction,
        projectId: project.id,
      ));
      return (project: project, firstAction: firstAction);
    });
    await _saveItem.reconcileReminders(result.firstAction);
    return result;
  }
}
