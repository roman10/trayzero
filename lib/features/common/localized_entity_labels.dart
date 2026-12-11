import '../../domain/effective_area.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';

extension LocalizedItemStatusLabel on ItemStatus {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
    ItemStatus.inbox => l10n.inbox,
    ItemStatus.nextAction => l10n.nextAction,
    ItemStatus.project => l10n.project,
    ItemStatus.waiting => l10n.waitingFor,
    ItemStatus.someday => l10n.somedayMaybe,
    ItemStatus.reference => l10n.reference,
    ItemStatus.calendar => l10n.calendar,
    ItemStatus.done => l10n.done,
    ItemStatus.trashed => l10n.trash,
  };
}

extension LocalizedPriorityLabel on ActionPriority {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
    ActionPriority.low => l10n.priorityLow,
    ActionPriority.medium => l10n.priorityMedium,
    ActionPriority.high => l10n.priorityHigh,
  };
}

extension LocalizedEnergyLabel on Energy {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
    Energy.low => l10n.energyLow,
    Energy.medium => l10n.energyMedium,
    Energy.high => l10n.energyHigh,
  };
}

extension LocalizedRecurrenceLabel on Recurrence {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
    Recurrence.daily => l10n.recurrenceDaily,
    Recurrence.weekly => l10n.recurrenceWeekly,
    Recurrence.monthly => l10n.recurrenceMonthly,
    Recurrence.yearly => l10n.recurrenceYearly,
  };
}

extension LocalizedProjectStatusLabel on ProjectStatus {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
    ProjectStatus.active => l10n.projectStatusActive,
    ProjectStatus.onHold => l10n.projectStatusOnHold,
    ProjectStatus.someday => l10n.projectStatusSomeday,
    ProjectStatus.done => l10n.projectStatusDone,
    ProjectStatus.dropped => l10n.projectStatusDropped,
  };
}

/// A project status in the words of the Projects page's section headings
/// ("Completed", not "Done"), for lists that sit beside those headings: the
/// Projects page's find results and the project picker. Elsewhere, such as
/// the project's own status menu, [LocalizedProjectStatusLabel] applies.
extension ProjectStatusSectionLabel on ProjectStatus {
  String sectionLabel(AppLocalizations l10n) => switch (this) {
    ProjectStatus.active => l10n.projectSectionActive,
    ProjectStatus.onHold => l10n.projectSectionOnHold,
    ProjectStatus.someday => l10n.someday,
    ProjectStatus.done => l10n.completed,
    ProjectStatus.dropped => l10n.projectSectionDropped,
  };
}

extension LocalizedProjectChoice on Project {
  String choiceLabel(AppLocalizations l10n) => status == ProjectStatus.active
      ? title
      : '$title · ${status.localizedLabel(l10n)}';
}

/// Add Area names only where a title alone cannot identify the destination.
Map<String, String> projectChoiceLabels(
  List<Project> projects,
  List<Area> areas,
  AppLocalizations l10n, {
  bool includeStatus = true,
}) {
  final seen = <String>{};
  final repeated = <String>{};
  for (final project in projects) {
    if (!seen.add(project.title)) repeated.add(project.title);
  }
  final areaNames = {for (final area in areas) area.id: area.name};
  return {
    for (final project in projects)
      project.id: [
        includeStatus ? project.choiceLabel(l10n) : project.title,
        if (repeated.contains(project.title))
          if (project.areaId == null)
            l10n.filterNoArea
          else
            ?areaNames[project.areaId],
      ].join(' · '),
  };
}

/// Qualify same-title rows in the same project when their effective Areas differ.
Map<String, String> taskAreaQualifiers(
  Iterable<Item> items,
  Iterable<Project>? projects,
  Iterable<Area>? areas,
  AppLocalizations l10n,
) {
  if (projects == null || areas == null) return const {};
  final projectAreas = projectAreaIds(projects);
  final names = {for (final area in areas) area.id: area.name};
  final firstArea = <(String, String?), String?>{};
  final ambiguous = <(String, String?)>{};
  String? areaOf(Item item) => effectiveAreaId(item, projectAreas);
  for (final item in items) {
    final key = (item.title, item.projectId);
    final area = areaOf(item);
    if (firstArea.putIfAbsent(key, () => area) != area) ambiguous.add(key);
  }
  return {
    for (final item in items)
      if (ambiguous.contains((item.title, item.projectId)))
        item.id: ?(areaOf(item) == null
            ? l10n.filterNoArea
            : names[areaOf(item)]),
  };
}
