import '../core/clock.dart';
import '../core/id_generator.dart';
import '../data/db/database.dart';
import '../data/repositories/checklist_repository.dart';
import '../data/repositories/item_repository.dart';
import '../data/repositories/project_repository.dart';
import '../domain/entities/entities.dart';
import 'save_item.dart';
import 'settle_reminders.dart';

/// What the user chose for a new Project while clarifying: its name and
/// optional due date (issue #12). Replaces the capture's title and date.
typedef ProjectDraft = ({String title, DateTime? dueAt});

/// A task whose checklist became a Project (ADR 0037), with what Undo needs.
typedef ChecklistConversion = ({
  Project project,
  Item original,
  Checklist checklist,
  List<String> actionIds,
});

/// Clarifies a capture into a Project without drafting a Next Action.
/// The original remains linked as the Project's umbrella Item so notes,
/// attachments, tags and action-specific metadata retain their original ID.
///
/// The open lines of its checklist become the Project's next actions: left on
/// the umbrella Item, which no list shows, they would be lost (ADR 0037).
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
       _checklists = ChecklistRepository(database, ids),
       _saveItem = saveItem,
       _clock = clock,
       _ids = ids;

  final AppDatabase _database;
  final ProjectRepository _projects;
  final ItemRepository _items;
  final ChecklistRepository _checklists;
  final SaveItem _saveItem;
  final Clock _clock;
  final IdGenerator _ids;

  Future<Project> call(String itemId, {ProjectDraft? draft}) async {
    final project = await write(itemId, draft: draft);
    await settleReminders(() => _saveItem.reconcileStored([itemId]));
    return project;
  }

  /// Whether a task with a checklist can become a Project. A repeating task
  /// cannot: a Project does not repeat, so the repeat would be lost. Someday
  /// and Reference items are not being worked on.
  static bool canBecomeProject(Item item) =>
      const {
        ItemStatus.inbox,
        ItemStatus.nextAction,
        ItemStatus.waiting,
        ItemStatus.calendar,
      }.contains(item.status) &&
      item.recurrence == null;

  /// Turns a task from any list into a Project named after it, with each
  /// open checklist line as a next action. Null when the task no longer
  /// qualifies ([canBecomeProject]) or has no open line.
  Future<ChecklistConversion?> convertChecklist(String itemId) async {
    final done = await _database.transaction(() async {
      final original = await _items.getById(itemId);
      final checklist = await _checklists.getForItem(itemId);
      if (original == null ||
          !canBecomeProject(original) ||
          checklist.every((line) => line.done)) {
        return null;
      }
      final (project, actionIds) = await _create(original);
      return (
        project: project,
        original: original,
        checklist: checklist,
        actionIds: actionIds,
      );
    });
    if (done != null) {
      await settleReminders(
        () => _saveItem.reconcileStored([itemId, ...done.actionIds]),
      );
    }
    return done;
  }

  /// Puts the task and its checklist back as they were and removes the
  /// Project and the actions made from it.
  Future<void> undoChecklist(ChecklistConversion conversion) async {
    final (:project, :original, :checklist, :actionIds) = conversion;
    await _database.transaction(() async {
      await _items.deleteAll(actionIds);
      // Before the Project goes: deleting it also deletes the capture it was
      // made from, and with that the task's tags.
      await _saveItem.write(original);
      // Saving put it last in the project it was in before.
      if (original.projectId != null) {
        await _items.reorderProjectActions([
          (id: original.id, order: original.projectSortOrder),
        ], _clock.now());
      }
      await _projects.delete(project.id);
      // Saving never touches Today focus; becoming a Project cleared it.
      if (original.focusedAt case final at?) {
        await _items.setFocusedAt({original.id: at});
      }
      await _checklists.replaceAll({original.id: checklist});
    });
    await settleReminders(
      () => _saveItem.reconcileStored([original.id, ...actionIds]),
    );
  }

  /// Converts the capture without cancelling its reminders. Call
  /// [SaveItem.reconcileStored] with [itemId] afterwards.
  Future<Project> write(String itemId, {ProjectDraft? draft}) {
    return _database.transaction(() async {
      final original = await _items.getById(itemId);
      if (original == null) throw StateError('Capture no longer exists');
      final sourceId = original.projectId;
      final source = sourceId == null
          ? null
          : await _projects.getById(sourceId);
      // A repeated conversion should reuse the Project already linked here.
      if (original.status == ItemStatus.project && source != null) {
        return source;
      }
      if (original.status != ItemStatus.inbox) {
        throw StateError('Capture is no longer in the Inbox');
      }

      return (await _create(original, draft: draft)).$1;
    });
  }

  /// Writes the Project, links [original] to it and moves the open lines of
  /// its checklist into it. Returns the Project and the new actions' ids.
  Future<(Project, List<String>)> _create(
    Item original, {
    ProjectDraft? draft,
  }) async {
    final sourceId = original.projectId;
    final source = sourceId == null ? null : await _projects.getById(sourceId);
    final now = _clock.now();
    final project = Project(
      id: _ids.newId(),
      title: draft?.title ?? original.title,
      outcome: original.notes,
      areaId: original.areaId ?? source?.areaId,
      dueAt: draft == null ? original.dueAt : draft.dueAt,
      dueDateOnly: draft == null ? original.dueIsDate : null,
      status: ProjectStatus.active,
      createdAt: now,
      updatedAt: now,
    );
    await _projects.upsert(project);
    await _saveItem.write(
      original.copyWith(
        status: ItemStatus.project,
        projectId: project.id,
        clearSection: true,
      ),
    );
    final open = [
      for (final line in await _checklists.getForItem(original.id))
        if (!line.done) line,
    ];
    final actionIds = <String>[];
    for (final (index, line) in open.indexed) {
      final action = Item(
        id: _ids.newId(),
        title: line.title,
        status: ItemStatus.nextAction,
        projectId: project.id,
        contextId: original.contextId,
        priority: original.priority,
        // Not to be started before the task could be.
        deferUntil: original.deferUntil,
        deferDateOnly: original.deferUntil == null
            ? null
            : original.deferIsDate,
        projectSortOrder: index,
        createdAt: now,
        updatedAt: now,
      );
      await _saveItem.write(action);
      actionIds.add(action.id);
    }
    await _checklists.remove([for (final line in open) line.id]);
    return (project, actionIds);
  }
}
