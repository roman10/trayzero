import '../calendar_slot.dart';
import '../entities/entities.dart';
import '../item_invariants.dart';
import '../tags.dart';
import 'import_plan.dart';
import 'import_values.dart';

/// Turns an [ImportPlan] into the rows to write, against the user's
/// existing Contexts and Projects (ADR 0008). Pure: the use case runs it for
/// the preview and again inside the write transaction, so names created in
/// between still merge.
///
/// - Contexts and Projects merge by name, case-insensitively (a leading `@`
///   is ignored for Contexts). Mindwtr project names are scoped to an Area.
/// - A tag shaped `agenda: Name` (ADR 0010) becomes a person tag "Name".
/// - Otherwise a tag becomes the Item's Context when the source wrote it as
///   `@name`, when it matches an existing Context, or when it is a common
///   context word. Only the first such tag is used.
/// - Every other tag becomes a tag (without a leading `@`), merged with
///   existing tags by name, ignoring case.
/// - An open action with a due date becomes a Calendar Item, because a Next
///   Action cannot hold one (GTD Option A).
/// - A due date without a time stays a day: All day once on the Calendar.
/// - Sections (ADR 0015) merge by name within their Project. A new Project
///   gets every section of its plan; an existing one only those its new
///   actions use, after its own.
ResolvedImport resolveImport(
  ImportPlan plan, {
  required List<GtdContext> existingContexts,
  required List<Project> existingProjects,
  List<Section> existingSections = const [],
  List<Tag> existingTags = const [],
  List<Area> existingAreas = const [],
  required String Function() newId,
  required DateTime now,
  Map<String, int> lastProjectOrders = const {},
}) {
  final warnings = Map<ImportWarning, int>.of(plan.warnings);
  void warn(ImportWarning w) =>
      warnings.update(w, (n) => n + 1, ifAbsent: () => 1);

  final contextsByKey = {
    for (final c in existingContexts) normalizeContextName(c.name): c,
  };
  final existingContextKeys = contextsByKey.keys.toSet();
  final newContexts = <GtdContext>[];
  var nextSort =
      existingContexts.fold(-1, (m, c) => c.sortOrder > m ? c.sortOrder : m) +
      1;

  final areasByKey = {for (final a in existingAreas) normalizeName(a.name): a};
  final newAreas = <Area>[];
  String? areaIdFor(String? name) {
    if (name == null || name.trim().isEmpty) return null;
    return areasByKey.putIfAbsent(normalizeName(name), () {
      final area = Area(id: newId(), name: name.trim());
      newAreas.add(area);
      return area;
    }).id;
  }

  for (final name in plan.areas) {
    areaIdFor(name);
  }

  final scopeProjectsByArea = plan.source == ImportSourceApp.mindwtr;
  (String, String?) projectKey(String title, String? areaId) =>
      (normalizeName(title), scopeProjectsByArea ? areaId : null);
  final projectsByKey = {
    for (final p in existingProjects) projectKey(p.title, p.areaId): p,
  };
  final newProjects = <Project>[];
  final sectionsByKey = {
    for (final s in existingSections) (s.projectId, normalizeName(s.title)): s,
  };
  final nextSectionOrder = <String, int>{};
  for (final s in existingSections) {
    nextSectionOrder.update(
      s.projectId,
      (n) => n > s.sortOrder ? n : s.sortOrder + 1,
      ifAbsent: () => s.sortOrder + 1,
    );
  }
  final newSections = <Section>[];
  String sectionIdFor(String projectId, String title) =>
      sectionsByKey.putIfAbsent((projectId, normalizeName(title)), () {
        final order = nextSectionOrder[projectId] ?? 0;
        nextSectionOrder[projectId] = order + 1;
        final section = Section(
          id: newId(),
          projectId: projectId,
          title: title.trim(),
          sortOrder: order,
        );
        newSections.add(section);
        return section;
      }).id;
  for (final p in plan.projects) {
    final key = projectKey(
      p.title,
      scopeProjectsByArea ? areaIdFor(p.area) : null,
    );
    if (projectsByKey.containsKey(key)) continue;
    final created = Project(
      id: newId(),
      title: p.title,
      outcome: p.outcome,
      areaId: areaIdFor(p.area),
      dueAt: p.dueAt,
      status: p.status,
      sequential: p.sequential,
      createdAt: now,
      updatedAt: now,
    );
    projectsByKey[key] = created;
    newProjects.add(created);
    for (final title in p.sections) {
      sectionIdFor(created.id, title);
    }
  }

  final tagsByKey = {for (final t in existingTags) tagKey(t.name): t};
  final newTags = <Tag>[];
  String? tagIdFor(String raw, {bool isPerson = false}) {
    final name = cleanTagName(raw);
    if (name == null) return null;
    return tagsByKey.putIfAbsent(tagKey(name), () {
      final tag = Tag(id: newId(), name: name, isPerson: isPerson);
      newTags.add(tag);
      return tag;
    }).id;
  }

  // Mindwtr explicitly distinguishes contexts from ordinary tags.
  final inferTagTypes = plan.source != ImportSourceApp.mindwtr;
  final items = <Item>[];
  final itemTagIds = <String, List<String>>{};
  final checklists = <String, List<ChecklistItem>>{};
  final rowsByProject = <String, List<int>>{};
  for (final (index, src) in plan.items.indexed) {
    final notes = <String?>[src.notes];
    String? contextId;
    final tagIds = <String>{};
    for (final tag in src.tags) {
      final key = normalizeContextName(tag);
      if (key.isEmpty) continue;
      final person = inferTagTypes ? agendaPersonName(tag) : null;
      if (person != null) {
        final id = tagIdFor(person, isPerson: true);
        if (id != null) tagIds.add(id);
        continue;
      }
      final isContext =
          tag.startsWith('@') ||
          (inferTagTypes &&
              (existingContextKeys.contains(key) ||
                  commonContextWords.contains(key)));
      if (contextId != null || !isContext) {
        final id = tagIdFor(tag);
        if (id != null) tagIds.add(id);
        continue;
      }
      var ctx = contextsByKey[key];
      if (ctx == null) {
        ctx = GtdContext(
          id: newId(),
          name: '@${tag.replaceFirst(RegExp(r'^@+\s*'), '').trim()}',
          icon: 'label',
          color: 0xFF546E7A,
          sortOrder: nextSort++,
        );
        contextsByKey[key] = ctx;
        newContexts.add(ctx);
      }
      contextId = ctx.id;
    }

    var status = src.status;
    if (status == ItemStatus.nextAction && src.dueAt != null) {
      status = ItemStatus.calendar;
      warn(ImportWarning.datedToCalendar);
    }
    final due = src.dueAt;
    final dueIsDate = due != null && (src.dueIsDateOnly ?? isDateOnly(due));
    final dueAt = dueIsDate ? startOfDay(due) : due;
    final rowAreaId = areaIdFor(src.area);
    final projectId = src.project == null
        ? null
        : projectsByKey[projectKey(src.project!, rowAreaId)]?.id;
    if (projectId != null) (rowsByProject[projectId] ??= []).add(index);
    final repeat = (dueAt ?? src.deferUntil) == null ? null : src.repeat;
    // Later rows sort below earlier ones in lists ordered newest first.
    final created = now.subtract(Duration(milliseconds: index));
    final id = src.stableId ?? newId();
    if (tagIds.isNotEmpty) itemTagIds[id] = tagIds.toList();
    if (src.checklist.isNotEmpty) {
      checklists[id] = [
        for (final line in src.checklist)
          ChecklistItem(
            id: newId(),
            itemId: id,
            title: line.title,
            done: line.done,
          ),
      ];
    }
    items.add(
      enforceItemInvariants(
        Item(
          id: id,
          title: src.title,
          notes: joinNotes(notes),
          status: status,
          projectId: projectId,
          sectionId: projectId == null || src.section == null
              ? null
              : sectionIdFor(projectId, src.section!),
          areaId: scopeProjectsByArea && projectId != null ? null : rowAreaId,
          contextId: contextId,
          dueAt: dueAt,
          dueDateOnly: due == null ? null : dueIsDate,
          isAllDay: dueIsDate && status == ItemStatus.calendar,
          deferUntil: src.deferUntil,
          waitingOn: src.waitingOn,
          energy: src.energy,
          priority: src.priority,
          timeEstimateMinutes: src.timeEstimateMinutes,
          createdAt: src.createdAt ?? created,
          updatedAt: src.updatedAt ?? src.createdAt ?? created,
          completedAt: src.completedAt,
          recurrence: repeat?.frequency,
          recurrenceInterval: repeat?.interval ?? 1,
          recurrenceByWeekdays: repeat?.byWeekdays ?? const [],
          recurrenceMonthlyWeek: repeat?.monthlyWeek,
          recurrenceMonthlyWeekday: repeat?.monthlyWeekday,
          recurrenceUntil: repeat?.until,
          recurrenceCount: repeat?.count,
        ),
      ),
    );
  }

  // A Project's steps run section by section, as its screen lists them,
  // each section in the source's order (Mindwtr's `order`, else file order).
  final sectionOrder = {
    for (final s in sectionsByKey.values) s.id: s.sortOrder,
  };
  int sectionRank(int row) => sectionOrder[items[row].sectionId] ?? -1;
  for (final entry in rowsByProject.entries) {
    final rows = entry.value;
    rows.sort((a, b) {
      final bySection = sectionRank(a).compareTo(sectionRank(b));
      if (bySection != 0) return bySection;
      final first = plan.items[a].sourceOrder ?? double.infinity;
      final second = plan.items[b].sourceOrder ?? double.infinity;
      final byOrder = first.compareTo(second);
      return byOrder == 0 ? a.compareTo(b) : byOrder;
    });
    var order = (lastProjectOrders[entry.key] ?? -1) + 1;
    for (final row in rows) {
      items[row] = items[row].copyWith(projectSortOrder: order++);
    }
  }

  final usedProjectIds = rowsByProject.keys.toSet();
  final usedAreaIds = {
    for (final p in newProjects) ?p.areaId,
    if (scopeProjectsByArea)
      for (final p in existingProjects)
        if (usedProjectIds.contains(p.id)) ?p.areaId,
    for (final i in items) ?i.areaId,
  };
  final usedContextIds = {for (final i in items) ?i.contextId};
  final usedTagIds = {for (final ids in itemTagIds.values) ...ids};
  return ResolvedImport(
    mindwtrDetails: plan.mindwtrDetails,
    items: items,
    itemTagIds: itemTagIds,
    checklists: checklists,
    newAreas: newAreas,
    existingAreasUsed: [
      for (final a in existingAreas)
        if (usedAreaIds.contains(a.id)) a,
    ],
    newProjects: newProjects,
    newSections: newSections,
    newContexts: newContexts,
    newTags: newTags,
    existingTagsUsed: sortTags(
      existingTags.where((t) => usedTagIds.contains(t.id)),
    ),
    mergedProjects: [
      for (final p in existingProjects)
        if (usedProjectIds.contains(p.id)) p,
    ],
    existingContextsUsed: [
      for (final c in existingContexts)
        if (usedContextIds.contains(c.id)) c,
    ],
    warnings: Map.unmodifiable(warnings),
  );
}

/// English context words recognized without an `@` (ADR 0008).
const commonContextWords = {
  'phone',
  'calls',
  'computer',
  'email',
  'errands',
  'home',
  'office',
  'online',
  'agenda',
  'anywhere',
};

/// The person named by an agenda tag such as `agenda: Alice`,
/// `Agendas/Alice`, or `@agenda-alice` (ADR 0010), else null. OmniFocus
/// writes nested tags as `Agendas : Alice`.
String? agendaPersonName(String tag) {
  final m = _agendaTag.firstMatch(tag.trim());
  return m == null ? null : cleanTagName(m.group(1)!);
}

final _agendaTag = RegExp(
  r'^@*\s*agendas?\s*[:/\-_.]\s*(.+)$',
  caseSensitive: false,
);

final class ResolvedImport {
  const ResolvedImport({
    this.mindwtrDetails,
    required this.items,
    this.itemTagIds = const {},
    this.checklists = const {},
    this.newAreas = const [],
    this.existingAreasUsed = const [],
    required this.newProjects,
    this.newSections = const [],
    required this.newContexts,
    this.newTags = const [],
    this.existingTagsUsed = const [],
    required this.mergedProjects,
    required this.existingContextsUsed,
    required this.warnings,
  });

  final MindwtrImportDetails? mindwtrDetails;
  final List<Item> items;
  final List<Area> newAreas;
  final List<Area> existingAreasUsed;

  /// Item id → tag ids for imported Items that carry tags.
  final Map<String, List<String>> itemTagIds;

  /// Item id → its checklist, in order (ADR 0037).
  final Map<String, List<ChecklistItem>> checklists;
  final List<Project> newProjects;

  /// Sections this import creates, in new and existing Projects.
  final List<Section> newSections;
  final List<GtdContext> newContexts;

  /// Tags this import creates, and existing tags it reuses (ADR 0010).
  final List<Tag> newTags;
  final List<Tag> existingTagsUsed;

  /// Existing Projects that receive imported actions.
  final List<Project> mergedProjects;

  /// Existing Contexts assigned to imported Items.
  final List<GtdContext> existingContextsUsed;
  final Map<ImportWarning, int> warnings;

  /// True when applying this would add no task, Project or Area.
  bool get writesNothing =>
      items.isEmpty && newProjects.isEmpty && newAreas.isEmpty;

  ImportPreview get preview {
    final byStatus = <ItemStatus, int>{};
    final perProject = <String, int>{};
    for (final i in items) {
      byStatus.update(i.status, (n) => n + 1, ifAbsent: () => 1);
      if (i.projectId != null) {
        perProject.update(i.projectId!, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    final areaNames = {
      for (final a in [...newAreas, ...existingAreasUsed]) a.id: a.name,
    };
    return ImportPreview(
      mindwtrDetails: mindwtrDetails,
      total: items.length,
      newAreas: [for (final a in newAreas) a.name],
      existingAreas: [for (final a in existingAreasUsed) a.name],
      byStatus: byStatus,
      projects: [
        for (final p in newProjects)
          (
            title: p.title,
            area: areaNames[p.areaId],
            actions: perProject[p.id] ?? 0,
            isNew: true,
          ),
        for (final p in mergedProjects)
          (
            title: p.title,
            area: areaNames[p.areaId],
            actions: perProject[p.id] ?? 0,
            isNew: false,
          ),
      ],
      newContexts: [for (final c in newContexts) c.name],
      existingContexts: [for (final c in existingContextsUsed) c.name],
      newTags: [for (final t in sortTags(newTags)) t.name],
      existingTags: [for (final t in existingTagsUsed) t.name],
      warnings: warnings,
    );
  }
}

/// What the preview screen shows before anything is written.
final class ImportPreview {
  const ImportPreview({
    this.mindwtrDetails,
    required this.total,
    this.newAreas = const [],
    this.existingAreas = const [],
    required this.byStatus,
    required this.projects,
    required this.newContexts,
    required this.existingContexts,
    this.newTags = const [],
    this.existingTags = const [],
    required this.warnings,
  });

  final MindwtrImportDetails? mindwtrDetails;
  final int total;
  final List<String> newAreas;
  final List<String> existingAreas;
  final Map<ItemStatus, int> byStatus;
  final List<PreviewProject> projects;
  final List<String> newContexts;
  final List<String> existingContexts;
  final List<String> newTags;
  final List<String> existingTags;
  final Map<ImportWarning, int> warnings;

  /// True when importing would add no task, Project or Area.
  bool get writesNothing =>
      total == 0 && newAreas.isEmpty && !projects.any((p) => p.isNew);
}

typedef PreviewProject = ({
  String title,
  String? area,
  int actions,
  bool isNew,
});
