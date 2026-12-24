import 'package:collection/collection.dart' show compareNatural;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/search_text.dart';
import '../../domain/entities/entities.dart';
import '../common/added_by_filter.dart';
import '../common/added_by_filter_controller.dart';
import 'project_preferences.dart';

/// The kind of a projects-screen section. Built-in kinds resolve their header
/// text from localizations at render time; [ProjectSectionKind.area] carries a
/// user-defined [ProjectSection.areaName] instead.
enum ProjectSectionKind {
  area,
  unfiled,
  active,
  onHold,
  someday,
  completed,
  dropped,
}

/// A group of projects rendered as one section on the Projects screen. The
/// header label is not stored here so grouping stays locale-independent and
/// unit-testable; the widget layer resolves [kind] (and [areaName]) to text.
class ProjectSection {
  const ProjectSection({
    required this.kind,
    required this.projects,
    this.areaName,
    this.areaId,
  });
  final ProjectSectionKind kind;
  final List<Project> projects;

  /// The area's display name, set only when [kind] is
  /// [ProjectSectionKind.area].
  final String? areaName;

  /// The area's id, set only when [kind] is [ProjectSectionKind.area].
  final String? areaId;

  /// What an Area or Unfiled heading's fold is saved under: the area's id,
  /// or [unfiledFoldKey]. Null for the other sections: a single Active list
  /// has no heading to fold, and history sections fold by kind (see
  /// [ProjectSectionFolding.folds]).
  String? get areaFoldKey => switch (kind) {
    ProjectSectionKind.area => areaId,
    ProjectSectionKind.unfiled => unfiledFoldKey,
    _ => null,
  };

  /// Whether this section lists active projects (an area, the unfiled ones,
  /// or all of them when there are no areas) rather than parked or closed
  /// ones.
  bool get isActiveGroup =>
      kind == ProjectSectionKind.area ||
      kind == ProjectSectionKind.unfiled ||
      kind == ProjectSectionKind.active;
}

/// The fold key of the Unfiled heading. Area ids are UUIDs, so it cannot
/// name an area.
const unfiledFoldKey = '_unfiled';

/// The order of projects within each section of the Projects page, the
/// sidebar's area groups and the project picker's.
enum ProjectSortOrder {
  /// Alphabetical, so a project stays where it is when edited.
  name,

  /// Most recently changed first: the repository's order.
  recentlyChanged,
}

/// Orders project titles as a person reads a list: case and accents folded
/// (so "école" sits with "Ecole", and "apple" before "Banana"), digit runs
/// compared as numbers ("Step 2" before "Step 10"). Ties fall to the exact
/// title, then the id, so the order never changes between rebuilds.
///
/// Dart has no locale collation, so scripts without Latin accents (CJK,
/// Cyrillic) order by code point after folding case.
int compareProjectsByName(Project a, Project b) =>
    _compareNameKeys(_nameKey(a), _nameKey(b));

typedef _NameKey = (String folded, String title, String id);

_NameKey _nameKey(Project p) =>
    (normalizeForSearch(p.title.trim()), p.title, p.id);

int _compareNameKeys(_NameKey a, _NameKey b) {
  final folded = compareNatural(a.$1, b.$1);
  if (folded != 0) return folded;
  final title = a.$2.compareTo(b.$2);
  if (title != 0) return title;
  return a.$3.compareTo(b.$3);
}

/// [projects] in [order]. [ProjectSortOrder.recentlyChanged] keeps the
/// given order, which is the repository's (most recently changed first
/// within a status).
List<Project> sortProjects(List<Project> projects, ProjectSortOrder order) {
  if (order == ProjectSortOrder.recentlyChanged) return projects;
  final keyed = [for (final p in projects) (_nameKey(p), p)]
    ..sort((a, b) => _compareNameKeys(a.$1, b.$1));
  return [for (final (_, p) in keyed) p];
}

/// Pure grouping logic for the Projects screen. Active projects are grouped
/// by area (in the supplied area order, then an "Unfiled" bucket) when any
/// areas exist; otherwise under a single "Active" section. On-hold, someday,
/// completed and dropped projects follow as flat sections, dropped last so a
/// dropped project stays reachable to reactivate or delete (the page folds
/// these; see [projectListEntries]). Within each section projects are in
/// [sort] order. Kept Riverpod-free so it is unit-testable.
List<ProjectSection> groupProjects(
  List<Project> projects,
  List<Area> areas, {
  ProjectSortOrder sort = ProjectSortOrder.name,
}) {
  final sorted = sortProjects(projects, sort);
  List<Project> byStatus(ProjectStatus s) =>
      sorted.where((p) => p.status == s).toList();

  final active = byStatus(ProjectStatus.active);
  final onHold = byStatus(ProjectStatus.onHold);
  final someday = byStatus(ProjectStatus.someday);
  final done = byStatus(ProjectStatus.done);
  final dropped = byStatus(ProjectStatus.dropped);

  final sections = <ProjectSection>[];

  if (areas.isNotEmpty && active.isNotEmpty) {
    for (final area in areas) {
      final inArea = active.where((p) => p.areaId == area.id).toList();
      if (inArea.isEmpty) continue;
      sections.add(
        ProjectSection(
          kind: ProjectSectionKind.area,
          areaName: area.name,
          areaId: area.id,
          projects: inArea,
        ),
      );
    }
    // A Project whose Area no longer exists reads as unfiled rather than
    // vanishing from the screen.
    final areaIds = {for (final a in areas) a.id};
    final unfiled = active.where((p) => !areaIds.contains(p.areaId)).toList();
    if (unfiled.isNotEmpty) {
      sections.add(
        ProjectSection(kind: ProjectSectionKind.unfiled, projects: unfiled),
      );
    }
  } else if (active.isNotEmpty) {
    sections.add(
      ProjectSection(kind: ProjectSectionKind.active, projects: active),
    );
  }
  if (onHold.isNotEmpty) {
    sections.add(
      ProjectSection(kind: ProjectSectionKind.onHold, projects: onHold),
    );
  }
  if (someday.isNotEmpty) {
    sections.add(
      ProjectSection(kind: ProjectSectionKind.someday, projects: someday),
    );
  }
  if (done.isNotEmpty) {
    sections.add(
      ProjectSection(kind: ProjectSectionKind.completed, projects: done),
    );
  }
  if (dropped.isNotEmpty) {
    sections.add(
      ProjectSection(kind: ProjectSectionKind.dropped, projects: dropped),
    );
  }
  return sections;
}

extension ProjectSectionFolding on ProjectSectionKind {
  /// History sections (on hold, someday, completed, dropped) fold to one row
  /// on the Projects page, so a long history does not bury the active work.
  /// Area and Unfiled headings fold too, but open by default and by Area
  /// (see [ProjectSection.areaFoldKey]); a single Active list never folds.
  bool get folds => switch (this) {
    ProjectSectionKind.onHold ||
    ProjectSectionKind.someday ||
    ProjectSectionKind.completed ||
    ProjectSectionKind.dropped => true,
    ProjectSectionKind.area ||
    ProjectSectionKind.unfiled ||
    ProjectSectionKind.active => false,
  };
}

/// One line of the Projects list: a section heading, a history section's
/// fold row, or a project.
sealed class ProjectListEntry {
  const ProjectListEntry();
}

/// The heading of an active or Area section. An Area or Unfiled heading
/// ([folds]) is a button that folds the section to the heading alone;
/// [open] says whether its projects follow.
class ProjectListHeading extends ProjectListEntry {
  const ProjectListHeading(this.section, {this.open = true});
  final ProjectSection section;
  final bool open;

  bool get folds => section.areaFoldKey != null;
}

/// A history section's one row: its name and count, [open] or folded.
class ProjectListFold extends ProjectListEntry {
  const ProjectListFold(this.section, {required this.open});
  final ProjectSection section;
  final bool open;
}

class ProjectListProject extends ProjectListEntry {
  const ProjectListProject(this.project);
  final Project project;
}

/// The lines the Projects list shows for [sections]: each active section's
/// heading, followed by its projects unless its [ProjectSection.areaFoldKey]
/// is in [foldedAreas]; and each history section as one fold row, followed
/// by its projects only when its kind is in [open].
List<ProjectListEntry> projectListEntries(
  List<ProjectSection> sections,
  Set<ProjectSectionKind> open, {
  Set<String> foldedAreas = const {},
}) => [
  for (final section in sections)
    if (section.kind.folds) ...[
      ProjectListFold(section, open: open.contains(section.kind)),
      if (open.contains(section.kind))
        for (final project in section.projects) ProjectListProject(project),
    ] else if (!foldedAreas.contains(section.areaFoldKey)) ...[
      ProjectListHeading(section),
      for (final project in section.projects) ProjectListProject(project),
    ] else
      ProjectListHeading(section, open: false),
];

/// The kind of the history section that lists [projectId], or null when an
/// active section lists it, or none does. The page unfolds that section so
/// an open project stays in view.
ProjectSectionKind? foldingSectionOf(
  List<ProjectSection> sections,
  String? projectId,
) {
  if (projectId == null) return null;
  for (final section in sections) {
    if (section.kind.folds &&
        section.projects.any((project) => project.id == projectId)) {
      return section.kind;
    }
  }
  return null;
}

/// The [ProjectSection.areaFoldKey] of the Area or Unfiled section that
/// lists [projectId], or null when none does. The page unfolds that section
/// so an open project stays in view.
String? areaFoldKeyOf(List<ProjectSection> sections, String? projectId) {
  if (projectId == null) return null;
  for (final section in sections) {
    final key = section.areaFoldKey;
    if (key != null && section.projects.any((p) => p.id == projectId)) {
      return key;
    }
  }
  return null;
}

/// Read model the Projects screen watches: the project list grouped into
/// display sections, in the user's sort order. Keeps grouping out of the
/// widget tree.
final projectSectionsProvider = Provider<AsyncValue<List<ProjectSection>>>((
  ref,
) {
  final projects = ref.watch(projectsProvider);
  final areas = ref.watch(areasProvider).valueOrNull ?? const <Area>[];
  final sort = ref.watch(projectSortOrderProvider);
  return projects.whenData((list) => groupProjects(list, areas, sort: sort));
});

/// The Projects page's "Added by" choice.
final projectsAddedByFilterProvider =
    NotifierProvider<AddedByFilterController<Project>, AddedByFilter>(
      () => AddedByFilterController(
        projectsProvider,
        (Project project) => project.addedBy,
      ),
    );

/// The AI assistants that added any project, whatever its status. Empty
/// hides the page's "Added by" filter.
final projectsAssistantsProvider = Provider.autoDispose<List<String>>(
  (ref) => assistantsIn([
    for (final p
        in ref.watch(projectsProvider).valueOrNull ?? const <Project>[])
      p.addedBy,
  ]),
);

/// [sections] with only the projects [filter] matches, history sections
/// included; a section left empty goes.
List<ProjectSection> projectSectionsAddedBy(
  List<ProjectSection> sections,
  AddedByFilter filter,
) {
  if (filter.isAnyone) return sections;
  return [
    for (final section in sections)
      if (section.projects.where((p) => filter.matches(p.addedBy)).toList()
          case final projects when projects.isNotEmpty)
        ProjectSection(
          kind: section.kind,
          areaName: section.areaName,
          areaId: section.areaId,
          projects: projects,
        ),
  ];
}

/// What the Projects page lists: [projectSectionsProvider] under the page's
/// "Added by" filter. The sidebar and the project picker keep every project.
final projectsPageSectionsProvider =
    Provider.autoDispose<AsyncValue<List<ProjectSection>>>((ref) {
      final sections = ref.watch(projectSectionsProvider);
      final filter = ref
          .watch(projectsAddedByFilterProvider)
          .within(ref.watch(projectsAssistantsProvider));
      return sections.whenData((all) => projectSectionsAddedBy(all, filter));
    });

/// Workspace context includes history so an editor opened from Completed still
/// has a selected entry. Repository ordering is retained within each group.
final projectWorkspaceItemsProvider = Provider.autoDispose
    .family<AsyncValue<List<Item>>, String>((ref, id) {
      final active = ref.watch(projectItemsProvider(id));
      final completed = ref.watch(completedProjectItemsProvider(id));
      return active.when(
        data: (items) => completed.whenData(
          (done) => [
            ...items.where((item) => item.status != ItemStatus.project),
            ...done,
          ],
        ),
        loading: () => const AsyncLoading(),
        error: (error, stack) => AsyncError(error, stack),
      );
    });

final workspaceProjectProvider = Provider.autoDispose.family<Project?, String>((
  ref,
  id,
) {
  final projects = ref.watch(projectsProvider).valueOrNull;
  return projects?.where((project) => project.id == id).firstOrNull;
});
