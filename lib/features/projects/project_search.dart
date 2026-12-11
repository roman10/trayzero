import '../../core/search_text.dart';
import '../../domain/entities/entities.dart';

/// Projects that match [query]: the one matcher behind Search, the command
/// palette, the Projects page's find field and the project picker.
///
/// A project matches when its title, its outcome or its Area's name contains
/// the query, folded like item search (case- and accent-insensitive). Active
/// projects come first, then on hold, someday, done and dropped. Within each
/// status, projects whose title starts with the query lead, then those whose
/// title contains it, then those found only by outcome or Area; otherwise
/// [projects] order is kept. A blank query matches nothing.
///
/// Pass [areas] to match Area names; a project whose Area is not among them
/// is matched by its title and outcome alone.
List<Project> projectsMatchingQuery(
  List<Project> projects,
  String query, {
  List<Area> areas = const [],
}) {
  final needle = normalizeForSearch(query.trim());
  if (needle.isEmpty) return const [];
  final areaNames = {
    for (final area in areas) area.id: normalizeForSearch(area.name),
  };
  final ranked = <(Project, int)>[];
  for (final p in projects) {
    final rank = _rank(p, needle, areaNames);
    if (rank != null) ranked.add((p, rank));
  }
  return [
    for (final status in ProjectStatus.values)
      for (var rank = 0; rank < 3; rank++)
        for (final (project, r) in ranked)
          if (r == rank && project.status == status) project,
  ];
}

/// 0: the title starts with [needle]; 1: the title contains it; 2: only the
/// outcome or the Area name does; null: no match.
int? _rank(Project p, String needle, Map<String, String> areaNames) {
  final title = normalizeForSearch(p.title);
  if (title.startsWith(needle)) return 0;
  if (title.contains(needle)) return 1;
  final outcome = p.outcome;
  if (outcome != null && normalizeForSearch(outcome).contains(needle)) {
    return 2;
  }
  final area = areaNames[p.areaId];
  if (area != null && area.contains(needle)) return 2;
  return null;
}
