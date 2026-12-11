import '../entities/entities.dart';

/// An Area hidden from every AI assistant, with the name it last had.
typedef HiddenArea = ({String id, String name});

/// What no AI assistant may see on this device (ADR 0023 §6).
final class AssistantLimits {
  const AssistantLimits({
    this.hiddenAreas = const [],
    this.includeNotes = true,
  });

  final List<HiddenArea> hiddenAreas;
  final bool includeNotes;
}

/// Which Areas, Projects and Items assistants can see. Where the data leaves
/// a doubt, the answer is no.
///
/// * An Area is hidden by its id or its name, so it stays hidden when a
///   restore or sync brings it back under another id.
/// * A Project is hidden with its Area.
/// * An Item is hidden if its own Area **or** its Project is: one the person
///   gave a visible Area inside a hidden Project stays hidden with the rest
///   of that Project.
/// * Once a hidden Area is gone ([lost]), what was in it has no Area any more
///   and cannot be told from the rest. Everything without an Area of its own,
///   also in a visible Project, is then hidden until the person decides.
final class AssistantVisibility {
  AssistantVisibility(
    AssistantLimits limits, {
    required Iterable<Area> areas,
    required Iterable<Project> projects,
  }) : limited = limits.hiddenAreas.isNotEmpty,
       lost = lostAreas(limits.hiddenAreas, areas),
       _visibleAreas = {
         for (final a in areas)
           if (!isAreaHidden(a, limits.hiddenAreas)) a.id,
       } {
    _visibleProjects = {
      for (final p in projects)
        if (_seesArea(p.areaId)) p.id,
    };
  }

  /// Whether anything is hidden at all.
  final bool limited;

  /// Hidden Areas that no longer exist under their id.
  final List<HiddenArea> lost;

  final Set<String> _visibleAreas;
  late final Set<String> _visibleProjects;

  bool seesArea(Area area) => _visibleAreas.contains(area.id);

  bool seesProject(Project project) => _visibleProjects.contains(project.id);

  bool seesItem(Item item) => seesPlace(
    areaId: item.areaId,
    projectId: item.projectId,
    status: item.status,
  );

  /// [seesItem] for an Item of which only its place was read.
  bool seesPlace({
    required String? areaId,
    required String? projectId,
    required ItemStatus status,
  }) {
    if (!limited) return true;
    // What is left of a deleted Project carries its title and notes.
    return (projectId == null
            ? status != ItemStatus.project
            : _visibleProjects.contains(projectId)) &&
        _seesArea(areaId);
  }

  /// An id that names no known Area is not visible while anything is hidden.
  bool _seesArea(String? id) =>
      !limited || (id == null ? lost.isEmpty : _visibleAreas.contains(id));
}

String _key(String name) =>
    name.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

bool isAreaHidden(Area area, Iterable<HiddenArea> hidden) =>
    hidden.any((h) => h.id == area.id || _key(h.name) == _key(area.name));

/// Those of [hidden] whose own Area is gone. One of the same name does not
/// count: what the old one held need not be in it.
List<HiddenArea> lostAreas(Iterable<HiddenArea> hidden, Iterable<Area> areas) =>
    [
      for (final h in hidden)
        if (!areas.any((a) => a.id == h.id)) h,
    ];
