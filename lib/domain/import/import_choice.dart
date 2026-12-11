import '../entities/entities.dart';
import 'import_plan.dart';

/// One row of the import checklist: a Project with its tasks, or the tasks
/// outside any Project that share a status.
final class ImportChoiceGroup {
  const ImportChoiceGroup._({required this.items, this.project, this.status});

  /// Index into [ImportPlan.projects], or null for a status group.
  final int? project;

  /// The source status of a group of loose tasks, or null for a Project.
  final ItemStatus? status;

  /// Indexes into [ImportPlan.items], in plan order.
  final List<int> items;
}

/// A group's tick: all of it imports, some of it, or none.
enum ImportChoiceState { all, some, none }

/// What the person chose to bring in from a plan before importing it
/// (issue #10). Everything starts ticked, so leaving the checklist alone
/// imports exactly what the plan holds.
///
/// A Project with tasks imports while at least one of its tasks does; a
/// Project without tasks has its own tick. An Area is left out once nothing
/// that referred to it imports; an Area nothing referred to always imports.
final class ImportChoice {
  ImportChoice(this.plan)
    : skippedItems = const {},
      skippedProjects = const {},
      groups = _groupsOf(plan);

  ImportChoice._(
    this.plan,
    this.groups, {
    required this.skippedItems,
    required this.skippedProjects,
  });

  final ImportPlan plan;
  final List<ImportChoiceGroup> groups;

  /// Unticked tasks, as indexes into [ImportPlan.items].
  final Set<int> skippedItems;

  /// Unticked Projects that have no tasks, as indexes into
  /// [ImportPlan.projects].
  final Set<int> skippedProjects;

  bool get skipsAny => skippedItems.isNotEmpty || skippedProjects.isNotEmpty;

  int get totalTasks => plan.items.length;
  int get chosenTasks => plan.items.length - skippedItems.length;

  bool isItemChosen(int item) => !skippedItems.contains(item);

  int chosenIn(ImportChoiceGroup group) =>
      group.items.where((i) => !skippedItems.contains(i)).length;

  ImportChoiceState stateOf(ImportChoiceGroup group) {
    if (group.items.isEmpty) {
      return skippedProjects.contains(group.project)
          ? ImportChoiceState.none
          : ImportChoiceState.all;
    }
    final chosen = chosenIn(group);
    if (chosen == group.items.length) return ImportChoiceState.all;
    return chosen == 0 ? ImportChoiceState.none : ImportChoiceState.some;
  }

  ImportChoice toggleItem(int item) {
    if (item < 0 || item >= plan.items.length) return this;
    final skipped = {...skippedItems};
    if (!skipped.remove(item)) skipped.add(item);
    return _with(items: skipped);
  }

  /// Unticks a group that is wholly or partly ticked; ticks it otherwise.
  ImportChoice toggleGroup(ImportChoiceGroup group) {
    final choose = stateOf(group) == ImportChoiceState.none;
    final projects = {...skippedProjects};
    if (group.items.isEmpty && group.project != null) {
      choose ? projects.remove(group.project) : projects.add(group.project!);
    }
    final items = {...skippedItems};
    choose ? items.removeAll(group.items) : items.addAll(group.items);
    return _with(items: items, projects: projects);
  }

  ImportChoice chooseAll(bool chosen) => chosen
      ? _with(items: const {}, projects: const {})
      : _with(
          items: {for (var i = 0; i < plan.items.length; i++) i},
          projects: {
            for (final g in groups)
              if (g.items.isEmpty && g.project != null) g.project!,
          },
        );

  ImportChoice _with({Set<int>? items, Set<int>? projects}) => ImportChoice._(
    plan,
    groups,
    skippedItems: Set.unmodifiable(items ?? skippedItems),
    skippedProjects: Set.unmodifiable(projects ?? skippedProjects),
  );

  /// The plan holding only what is ticked.
  late final ImportPlan chosenPlan = _chosenPlan();

  ImportPlan _chosenPlan() {
    if (!skipsAny) return plan;
    final projectOf = _projectIndexes(plan);
    final itemsPerProject = <int, int>{};
    final keptPerProject = <int, int>{};
    final items = <ImportedItem>[];
    for (final (index, item) in plan.items.indexed) {
      final project = projectOf(item);
      final kept = !skippedItems.contains(index);
      if (project != null) {
        itemsPerProject.update(project, (n) => n + 1, ifAbsent: () => 1);
        if (kept) {
          keptPerProject.update(project, (n) => n + 1, ifAbsent: () => 1);
        }
      }
      if (kept) items.add(item);
    }
    final projects = [
      for (final (index, project) in plan.projects.indexed)
        if (itemsPerProject.containsKey(index)
            ? keptPerProject.containsKey(index)
            : !skippedProjects.contains(index))
          project,
    ];
    final before = _areasUsedBy(plan.projects, plan.items);
    final after = _areasUsedBy(projects, items);
    return ImportPlan(
      source: plan.source,
      projects: List.unmodifiable(projects),
      items: List.unmodifiable(items),
      areas: List.unmodifiable([
        for (final area in plan.areas)
          if (!before.contains(normalizeName(area)) ||
              after.contains(normalizeName(area)))
            area,
      ]),
      // Each kept task brings its own warnings back in.
      warnings: plan.fileWarnings,
      fingerprint: plan.fingerprint,
      mindwtrDetails: plan.mindwtrDetails?.forItems(items),
    );
  }

  static List<ImportChoiceGroup> _groupsOf(ImportPlan plan) {
    final projectOf = _projectIndexes(plan);
    final byProject = <int, List<int>>{};
    final byStatus = <ItemStatus, List<int>>{};
    for (final (index, item) in plan.items.indexed) {
      final project = projectOf(item);
      if (project != null) {
        (byProject[project] ??= []).add(index);
      } else {
        (byStatus[item.status] ??= []).add(index);
      }
    }
    return List.unmodifiable([
      for (var p = 0; p < plan.projects.length; p++)
        ImportChoiceGroup._(
          project: p,
          items: List.unmodifiable(byProject[p] ?? const <int>[]),
        ),
      for (final status in ItemStatus.values)
        if (byStatus[status] case final items?)
          ImportChoiceGroup._(status: status, items: List.unmodifiable(items)),
    ]);
  }
}

/// Matches a task to its Project the way [ImportPlanBuilder] keyed it:
/// by name, and for Mindwtr by name within its Area.
int? Function(ImportedItem) _projectIndexes(ImportPlan plan) {
  final scoped = plan.source == ImportSourceApp.mindwtr;
  (String, String) key(String title, String? area) =>
      (normalizeName(title), scoped ? normalizeName(area ?? '') : '');
  final indexes = <(String, String), int>{};
  for (final (index, project) in plan.projects.indexed) {
    indexes.putIfAbsent(key(project.title, project.area), () => index);
  }
  return (item) =>
      item.project == null ? null : indexes[key(item.project!, item.area)];
}

Set<String> _areasUsedBy(
  List<ImportedProject> projects,
  List<ImportedItem> items,
) => {
  for (final p in projects)
    if (p.area case final area? when area.trim().isNotEmpty)
      normalizeName(area),
  for (final i in items)
    if (i.area case final area? when area.trim().isNotEmpty)
      normalizeName(area),
};

/// Limits a plan re-read at write time to what [chosen] still holds, so the
/// tasks left out in the checklist stay out (Mindwtr re-reads its file to
/// skip tasks imported since the preview). Re-reading only ever removes, so
/// with nothing left out this returns [reparsed] unchanged.
ImportPlan limitToChosen(ImportPlan reparsed, ImportPlan chosen) {
  final ids = {for (final i in chosen.items) ?i.stableId};
  final untracked = {
    for (final i in chosen.items)
      if (i.stableId == null) (i.title, i.project),
  };
  final scoped = reparsed.source == ImportSourceApp.mindwtr;
  (String, String) key(ImportedProject p) =>
      (normalizeName(p.title), scoped ? normalizeName(p.area ?? '') : '');
  final projects = {for (final p in chosen.projects) key(p)};
  final areas = {for (final a in chosen.areas) normalizeName(a)};
  final items = List<ImportedItem>.unmodifiable([
    for (final i in reparsed.items)
      if (i.stableId == null
          ? untracked.contains((i.title, i.project))
          : ids.contains(i.stableId))
        i,
  ]);
  return ImportPlan(
    source: reparsed.source,
    projects: List.unmodifiable([
      for (final p in reparsed.projects)
        if (projects.contains(key(p))) p,
    ]),
    items: items,
    areas: List.unmodifiable([
      for (final a in reparsed.areas)
        if (areas.contains(normalizeName(a))) a,
    ]),
    warnings: reparsed.fileWarnings,
    fingerprint: chosen.fingerprint,
    mindwtrDetails: reparsed.mindwtrDetails?.forItems(items),
  );
}
