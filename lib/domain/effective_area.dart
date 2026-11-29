import 'entities/entities.dart';

/// Project id → Area id, for Projects that have an Area.
Map<String, String> projectAreaIds(Iterable<Project> projects) => {
  for (final project in projects) project.id: ?project.areaId,
};

/// The Area an [item] belongs to: its own, else its Project's, else none.
/// [projectAreas] is the result of [projectAreaIds].
String? effectiveAreaId(Item item, Map<String, String> projectAreas) =>
    item.areaId ?? projectAreas[item.projectId];
