import '../../core/search_text.dart';
import '../../data/db/database.dart';
import '../../data/repositories/area_repository.dart';
import '../../data/repositories/assistant_limits_repository.dart';
import '../../data/repositories/attachment_repository.dart';
import '../../data/repositories/checklist_repository.dart';
import '../../data/repositories/context_repository.dart';
import '../../data/repositories/item_repository.dart';
import '../../data/repositories/project_repository.dart';
import '../../data/repositories/project_section_repository.dart';
import '../../data/repositories/review_repository.dart';
import '../../data/repositories/tag_repository.dart';
import '../../domain/assistant/assistant_limits.dart';
import '../../domain/entities/entities.dart';

/// The person's data as AI assistants may see it (ADR 0023 §6).
///
/// Every assistant tool reads through here and holds no repository of its
/// own, so a tool cannot forget the limits. What is hidden is absent: an
/// unknown id and a hidden one give the same answer, and counts are made from
/// what is left.
final class AssistantLibrary {
  AssistantLibrary({
    required AppDatabase database,
    required ItemRepository items,
    required ProjectRepository projects,
    required ContextRepository contexts,
    required AreaRepository areas,
    required TagRepository tags,
    required ChecklistRepository checklists,
    required ProjectSectionRepository sections,
    required AttachmentRepository attachments,
    required ReviewRepository reviews,
    required AssistantLimitsRepository limits,
  }) : _database = database,
       _items = items,
       _projects = projects,
       _contexts = contexts,
       _areas = areas,
       _tags = tags,
       _checklists = checklists,
       _sections = sections,
       _attachments = attachments,
       _reviews = reviews,
       _limits = limits;

  final AppDatabase _database;
  final ItemRepository _items;
  final ProjectRepository _projects;
  final ContextRepository _contexts;
  final AreaRepository _areas;
  final TagRepository _tags;
  final ChecklistRepository _checklists;
  final ProjectSectionRepository _sections;
  final AttachmentRepository _attachments;
  final ReviewRepository _reviews;
  final AssistantLimitsRepository _limits;

  /// Runs [body] over one state of the database and its limits. A limit that
  /// cannot be read fails the call: nothing is shown.
  Future<T> read<T>(Future<T> Function(AssistantSight sight) body) =>
      _database.transaction(() async => body(await _open()));

  /// The limits alone, for checking a change again right before it is
  /// applied. Call it in the transaction that saves the change.
  Future<({AssistantVisibility visibility, bool includeNotes})> check() async {
    final limits = await _limits.get();
    return (
      visibility: AssistantVisibility(
        limits,
        areas: await _areas.all(),
        projects: await _projects.all(),
      ),
      includeNotes: limits.includeNotes,
    );
  }

  bool _sees(AssistantVisibility visibility, ItemPlace place) =>
      place.status != ItemStatus.trashed &&
      visibility.seesPlace(
        areaId: place.areaId,
        projectId: place.projectId,
        status: place.status,
      );

  Future<AssistantSight> _open() async {
    final limits = await _limits.get();
    final areas = await _areas.all();
    final projects = await _projects.all();
    final visibility = AssistantVisibility(
      limits,
      areas: areas,
      projects: projects,
    );
    var contexts = await _contexts.all();
    var tags = await _tags.all();
    final itemTags = await _tags.allItemTagIds();
    if (visibility.limited) {
      // The name of a tag or context can tell what it is used for, also after
      // the last hidden Item that used it is gone. So only those on an Item
      // assistants can see are left.
      final (usedContexts, usedTags) = (<String>{}, <String>{});
      for (final place in await _items.places()) {
        if (!_sees(visibility, place)) {
          itemTags.remove(place.id);
          continue;
        }
        if (place.contextId case final id?) usedContexts.add(id);
        usedTags.addAll(itemTags[place.id] ?? const []);
      }
      contexts = [
        for (final c in contexts)
          if (usedContexts.contains(c.id)) c,
      ];
      tags = [
        for (final t in tags)
          if (usedTags.contains(t.id)) t,
      ];
    }
    return AssistantSight._(
      this,
      visibility,
      includeNotes: limits.includeNotes,
      areas: {
        for (final a in areas)
          if (visibility.seesArea(a)) a.id: a,
      },
      projects: {
        for (final p in projects)
          if (visibility.seesProject(p))
            // An outcome is free text about the Project, as notes are.
            p.id: limits.includeNotes ? p : p.copyWith(clearOutcome: true),
      },
      contexts: {for (final c in contexts) c.id: c},
      tags: {for (final t in tags) t.id: t},
      itemTags: itemTags,
    );
  }
}

/// One state of the [AssistantLibrary]. Items come without what the person
/// keeps from assistants, so never save one: changes start from
/// [itemToChange].
final class AssistantSight {
  AssistantSight._(
    this._library,
    this._visibility, {
    required this.includeNotes,
    required this.areas,
    required this.projects,
    required this.contexts,
    required this.tags,
    required this.itemTags,
  });

  final AssistantLibrary _library;
  final AssistantVisibility _visibility;

  /// False: Items have no notes or attachments, and Projects no outcome.
  final bool includeNotes;

  /// By id, in the app's order.
  final Map<String, Area> areas;
  final Map<String, Project> projects;
  final Map<String, GtdContext> contexts;
  final Map<String, Tag> tags;

  /// Tag ids by Item id.
  final Map<String, List<String>> itemTags;

  ItemRepository get _items => _library._items;

  bool _sees(Item item) =>
      item.status != ItemStatus.trashed && _visibility.seesItem(item);

  Item _shown(Item item) =>
      includeNotes ? item : item.copyWith(clearNotes: true);

  List<Item> _shownOf(Iterable<Item> items) => [
    for (final item in items)
      if (_sees(item)) _shown(item),
  ];

  Future<List<Item>> inbox() async => _shownOf(await _items.watchInbox().first);

  Future<List<Item>> withStatus(ItemStatus status) async =>
      _shownOf(await _items.watchByStatus(status).first);

  Future<List<Item>> calendar({bool includeDeadlines = false}) async =>
      _shownOf(
        await _items.watchCalendar(includeDeadlines: includeDeadlines).first,
      );

  Future<List<Item>> focused({required DateTime since}) async =>
      _shownOf(await _items.getFocused(since: since));

  /// The open steps of sequential Projects. A step behind a hidden one counts
  /// as first in line: waiting for nothing visible would give it away.
  Future<List<Item>> sequentialSteps() async =>
      _shownOf(await _items.watchSequentialProjectSteps().first);

  /// The open Items of a Project in [projects].
  Future<List<Item>> ofProject(String projectId) async =>
      projects.containsKey(projectId)
      ? _shownOf(await _items.getForProject(projectId))
      : const [];

  Future<Item?> item(String id) async {
    final item = await itemToChange(id);
    return item == null ? null : _shown(item);
  }

  /// The whole stored Item, to base a change on and show to the person. It
  /// must not reach an assistant.
  Future<Item?> itemToChange(String id) async {
    final item = await _items.getById(id);
    return item != null && _sees(item) ? item : null;
  }

  /// The app's search. Without notes only titles and tags match: a hit would
  /// tell what the notes say.
  Future<List<Item>> search(String query) async {
    final needle = normalizeForSearch(query);
    final tagIds = {
      for (final tag in tags.values)
        if (normalizeForSearch(tag.name).contains(needle)) tag.id,
    };
    return [
      for (final item in _shownOf(await _items.search(query, tagIds: tagIds)))
        if (includeNotes ||
            normalizeForSearch(item.title).contains(needle) ||
            (itemTags[item.id] ?? const []).any(tagIds.contains))
          item,
    ];
  }

  /// Names and kinds of an Item's files. They go with the notes: a file's
  /// name says as much.
  Future<List<Attachment>> attachments(Item item) async =>
      includeNotes && _sees(item)
      ? await _library._attachments.getForItem(item.id)
      : const [];

  /// An Item's checklist. It is free text about the task, so it goes with
  /// the notes too (ADR 0037).
  Future<Checklist> checklist(Item item) async => includeNotes && _sees(item)
      ? await _library._checklists.getForItem(item.id)
      : Checklist.empty;

  /// The sections of a Project in [projects]. While anything is hidden, only
  /// those with an Item assistants can see, for the same reason as tags.
  Future<List<Section>> sections(String projectId) async {
    if (!projects.containsKey(projectId)) return const [];
    final sections = await _library._sections.getForProject(projectId);
    if (!_visibility.limited || sections.isEmpty) return sections;
    final used = {
      for (final place in await _items.places(projectId: projectId))
        if (_library._sees(_visibility, place)) place.sectionId,
    };
    return [
      for (final s in sections)
        if (used.contains(s.id)) s,
    ];
  }

  /// Open Items per status for each Project.
  Future<Map<String, Map<ItemStatus, int>>> projectCounts() async {
    final counts = <String, Map<ItemStatus, int>>{};
    for (final place in await _items.places()) {
      final projectId = place.projectId;
      if (projectId == null ||
          !place.open ||
          !_library._sees(_visibility, place)) {
        continue;
      }
      final byStatus = counts[projectId] ??= {};
      byStatus[place.status] = (byStatus[place.status] ?? 0) + 1;
    }
    return counts;
  }

  Future<DateTime?> lastWeeklyReview() async =>
      (await _library._reviews.watchLatestCompletedWeekly().first)?.completedAt;
}
