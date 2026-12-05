import 'dart:developer' as developer;

import '../core/clock.dart';
import '../core/id_generator.dart';
import '../data/db/database.dart';
import '../data/repositories/item_repository.dart';
import '../data/repositories/project_repository.dart';
import '../domain/entities/entities.dart';
import 'save_item.dart';

/// Clarifies a capture into a Project without drafting a Next Action.
/// The original remains linked as the Project's umbrella Item so notes,
/// attachments, tags and action-specific metadata retain their original ID.
final class ConvertToProject {
  ConvertToProject({
    required AppDatabase database,
    required ProjectRepository projects,
    required ItemRepository items,
    required SaveItem saveItem,
    required Clock clock,
    required IdGenerator ids,
  }) : _database = database,
       _projects = projects,
       _items = items,
       _saveItem = saveItem,
       _clock = clock,
       _ids = ids;

  final AppDatabase _database;
  final ProjectRepository _projects;
  final ItemRepository _items;
  final SaveItem _saveItem;
  final Clock _clock;
  final IdGenerator _ids;

  Future<Project> call(String itemId) async {
    final (project, capture) = await _database.transaction(() async {
      final original = await _items.getById(itemId);
      if (original == null) throw StateError('Capture no longer exists');
      final sourceId = original.projectId;
      final source = sourceId == null
          ? null
          : await _projects.getById(sourceId);
      // A repeated conversion should reuse the Project already linked here.
      if (original.status == ItemStatus.project && source != null) {
        return (source, original);
      }
      if (original.status != ItemStatus.inbox) {
        throw StateError('Capture is no longer in the Inbox');
      }

      final now = _clock.now();
      final project = Project(
        id: _ids.newId(),
        title: original.title,
        outcome: original.notes,
        areaId: original.areaId ?? source?.areaId,
        dueAt: original.dueAt,
        status: ProjectStatus.active,
        createdAt: now,
        updatedAt: now,
      );
      await _projects.upsert(project);
      final capture = await _saveItem.write(
        original.copyWith(status: ItemStatus.project, projectId: project.id),
      );
      return (project, capture);
    });
    try {
      await _saveItem.reconcileReminders(capture);
    } catch (error, stackTrace) {
      // The conversion is already durable. The next reminder re-arm can
      // reconcile the archived capture without blocking project setup.
      developer.log(
        'Could not cancel reminders for converted capture',
        name: 'ConvertToProject',
        error: error,
        stackTrace: stackTrace,
      );
    }
    return project;
  }
}
