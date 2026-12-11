import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../domain/entities/entities.dart';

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
  });
  final ProjectSectionKind kind;
  final List<Project> projects;

  /// The area's display name, set only when [kind] is
  /// [ProjectSectionKind.area].
  final String? areaName;

  /// Whether this section lists active projects (an area, the unfiled ones,
  /// or all of them when there are no areas) rather than parked or closed
  /// ones.
  bool get isActiveGroup =>
      kind == ProjectSectionKind.area ||
      kind == ProjectSectionKind.unfiled ||
      kind == ProjectSectionKind.active;
}

/// Pure grouping logic for the Projects screen. Active projects are grouped
/// by area (in the supplied area order, then an "Unfiled" bucket) when any
/// areas exist; otherwise under a single "Active" section. On-hold, someday,
/// completed and dropped projects follow as flat sections, dropped last so a
/// dropped project stays reachable to reactivate or delete (the page folds
/// these; see [projectListEntries]). Kept
/// Riverpod-free so it is unit-testable.
List<ProjectSection> groupProjects(
  List<Project> projects,
  List<Area> areas,
) {
  List<Project> byStatus(ProjectStatus s) =>
      projects.where((p) => p.status == s).toList();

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
      sections.add(ProjectSection(
        kind: ProjectSectionKind.area,
        areaName: area.name,
        projects: inArea,
      ));
    }
    // A Project whose Area no longer exists reads as unfiled rather than
    // vanishing from the screen.
    final areaIds = {for (final a in areas) a.id};
    final unfiled = active.where((p) => !areaIds.contains(p.areaId)).toList();
    if (unfiled.isNotEmpty) {
      sections.add(ProjectSection(
        kind: ProjectSectionKind.unfiled,
        projects: unfiled,
      ));
    }
  } else if (active.isNotEmpty) {
    sections.add(ProjectSection(
      kind: ProjectSectionKind.active,
      projects: active,
    ));
  }
  if (onHold.isNotEmpty) {
    sections.add(ProjectSection(
      kind: ProjectSectionKind.onHold,
      projects: onHold,
    ));
  }
  if (someday.isNotEmpty) {
    sections.add(ProjectSection(
      kind: ProjectSectionKind.someday,
      projects: someday,
    ));
  }
  if (done.isNotEmpty) {
    sections.add(ProjectSection(
      kind: ProjectSectionKind.completed,
      projects: done,
    ));
  }
  if (dropped.isNotEmpty) {
    sections.add(ProjectSection(
      kind: ProjectSectionKind.dropped,
      projects: dropped,
    ));
  }
  return sections;
}

extension ProjectSectionFolding on ProjectSectionKind {
  /// History sections (on hold, someday, completed, dropped) fold to one row
  /// on the Projects page, so a long history does not bury the active work.
  /// Active and Area sections never fold.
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

/// The heading of an active or Area section.
class ProjectListHeading extends ProjectListEntry {
  const ProjectListHeading(this.section);
  final ProjectSection section;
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

/// The lines the Projects list shows for [sections]: every active section
/// in full, and each history section as one fold row, followed by its
/// projects only when its kind is in [open].
List<ProjectListEntry> projectListEntries(
  List<ProjectSection> sections,
  Set<ProjectSectionKind> open,
) => [
  for (final section in sections)
    if (section.kind.folds) ...[
      ProjectListFold(section, open: open.contains(section.kind)),
      if (open.contains(section.kind))
        for (final project in section.projects) ProjectListProject(project),
    ] else ...[
      ProjectListHeading(section),
      for (final project in section.projects) ProjectListProject(project),
    ],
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

/// Read model the Projects screen watches: the project list grouped into
/// display sections. Keeps grouping out of the widget tree.
final projectSectionsProvider = Provider<AsyncValue<List<ProjectSection>>>(
  (ref) {
    final projects = ref.watch(projectsProvider);
    final areas = ref.watch(areasProvider).valueOrNull ?? const <Area>[];
    return projects.whenData((list) => groupProjects(list, areas));
  },
);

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
