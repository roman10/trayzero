import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/platform_capabilities.dart';
import '../../core/search_text.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/adaptive_sheet.dart';
import '../common/error_view.dart';
import '../common/item_list_selection.dart';
import '../common/localized_entity_labels.dart';
import 'project_preferences.dart';
import 'project_search.dart';
import 'projects_controller.dart';
import 'projects_find_field.dart';

/// Outcome of [showProjectPicker]. `null` from the future means the user
/// dismissed the sheet; an explicit [ProjectPickNone] means "detach from any
/// project", which is distinct from cancelling.
sealed class ProjectPick {
  const ProjectPick();
}

class ProjectPickNone extends ProjectPick {
  const ProjectPickNone();
}

class ProjectPickId extends ProjectPick {
  const ProjectPickId(this.id);
  final String id;
}

/// Bottom sheet to create a project. Persists it and returns the created
/// [Project], or `null` if cancelled. Single source for the new-project form
/// so the Projects list, the picker and the clarify flow stay in sync.
/// [initialTitle] fills the name, as when the picker's find text matched no
/// project. [initialAreaId] fills the Area, as for a project created for an
/// item with an Area of its own; an Area that is gone counts as none.
Future<Project?> showNewProjectSheet(
  BuildContext context,
  WidgetRef ref, {
  String initialTitle = '',
  String? initialAreaId,
}) async {
  final areas = ref.read(areasProvider).valueOrNull ?? const <Area>[];

  final result = await showAdaptiveSheet<_NewProjectResult>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _NewProjectSheet(
      areas: areas,
      initialTitle: initialTitle,
      // The dropdown rejects a value that is not one of its choices.
      initialAreaId: areas.any((a) => a.id == initialAreaId)
          ? initialAreaId
          : null,
    ),
  );
  if (result == null) return null;

  final created = await ref
      .read(createProjectProvider)
      .call(
        title: result.title,
        outcome: result.outcome.isEmpty ? null : result.outcome,
        areaId: result.areaId,
      );
  return created.project;
}

/// What [_NewProjectSheet] hands back on "Create". Carries plain values so the
/// sheet can own (and dispose) its own controllers — disposing them in the
/// async caller raced the route's dismiss animation, which rebuilt the
/// TextField against an already-disposed controller (use-after-dispose).
class _NewProjectResult {
  const _NewProjectResult({
    required this.title,
    required this.outcome,
    required this.areaId,
  });
  final String title;
  final String outcome;
  final String? areaId;
}

/// The new-project form. A StatefulWidget so its [TextEditingController]s are
/// disposed in [dispose] — after the route fully unmounts — not synchronously
/// when the sheet future resolves while the close animation is still running.
class _NewProjectSheet extends StatefulWidget {
  const _NewProjectSheet({
    required this.areas,
    this.initialTitle = '',
    this.initialAreaId,
  });
  final List<Area> areas;
  final String initialTitle;
  final String? initialAreaId;

  @override
  State<_NewProjectSheet> createState() => _NewProjectSheetState();
}

class _NewProjectSheetState extends State<_NewProjectSheet> {
  late final _titleCtrl = TextEditingController(text: widget.initialTitle);
  final _outcomeCtrl = TextEditingController();
  late String? _areaId = widget.initialAreaId;
  String? _titleError;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _outcomeCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      setState(
        () => _titleError = AppLocalizations.of(context).projectNameRequired,
      );
      return;
    }
    Navigator.pop(
      context,
      _NewProjectResult(
        title: title,
        outcome: _outcomeCtrl.text.trim(),
        areaId: _areaId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final areas = widget.areas;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.newProject,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleCtrl,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.projectName,
                hintText: l10n.projectNameHint,
                errorText: _titleError,
              ),
              onChanged: _titleError == null
                  ? null
                  : (_) => setState(() => _titleError = null),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _outcomeCtrl,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.outcomeSection,
                hintText: l10n.projectOutcomeHint,
              ),
            ),
            if (areas.isNotEmpty) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                isExpanded: true,
                itemHeight: null,
                initialValue: _areaId,
                decoration: InputDecoration(
                  labelText: l10n.areaOfFocusOptional,
                ),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(l10n.unfiledOption),
                  ),
                  for (final a in areas)
                    DropdownMenuItem<String?>(value: a.id, child: Text(a.name)),
                ],
                onChanged: (v) => setState(() => _areaId = v),
              ),
            ],
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 12,
              runSpacing: 8,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.cancel),
                ),
                FilledButton.icon(
                  icon: const Icon(Icons.add),
                  label: Text(l10n.createProject),
                  onPressed: _submit,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Prompts for a project and re-files [item] under it (or detaches it on
/// "No project"). Shared by every "move to project" affordance so the
/// pick → move → feedback sequence is identical everywhere. No-ops on
/// dismiss.
Future<void> pickAndMoveToProject(
  BuildContext context,
  WidgetRef ref,
  Item item,
) async {
  final pick = await showProjectPicker(
    context,
    currentId: item.projectId,
    newProjectAreaId: item.areaId,
  );
  if (pick == null) return;
  final projectId = switch (pick) {
    ProjectPickNone() => null,
    ProjectPickId(:final id) => id,
  };
  if (projectId == item.projectId) return;
  final move = ref.read(moveItemToProjectProvider);
  Future<void> write(Item? latest) => move.call(latest ?? item, projectId);
  // Beside the desktop inspector, a move of the open item goes through its
  // editor, which saves the draft first and then shows the move.
  await (context.mounted
      ? runItemListAction(context, ref, item.id, write)
      : write(null));
  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context);
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        projectId == null ? l10n.projectDetached : l10n.projectMoved,
      ),
    ),
  );
}

/// Shows active destinations and the current assignment, including an inactive
/// one. Returns null when dismissed. [newProjectAreaId] fills the Area of a
/// project created from the picker: the own Area of the item being filed.
Future<ProjectPick?> showProjectPicker(
  BuildContext context, {
  String? currentId,
  String? newProjectAreaId,
  bool allowNone = true,
}) => showAdaptiveSheet<ProjectPick>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  // Full height with many projects: keep it below the status bar.
  useSafeArea: true,
  builder: (_) => _ProjectPickerSheet(
    currentId: currentId,
    newProjectAreaId: newProjectAreaId,
    allowNone: allowNone,
  ),
);

/// The Area every one of [items] has as its own, or null when they differ or
/// have none: what a project created for them all starts with.
String? sharedAreaId(Iterable<Item> items) {
  final ids = {for (final item in items) item.areaId};
  return ids.length == 1 ? ids.single : null;
}

/// More projects than this, and a phone's picker offers the find field and
/// the Recent group. Desktop always has the field.
const projectPickerFindThreshold = 8;

class _ProjectPickerSheet extends ConsumerStatefulWidget {
  const _ProjectPickerSheet({
    required this.currentId,
    required this.newProjectAreaId,
    required this.allowNone,
  });

  final String? currentId;
  final String? newProjectAreaId;
  final bool allowNone;

  @override
  ConsumerState<_ProjectPickerSheet> createState() =>
      _ProjectPickerSheetState();
}

class _ProjectPickerSheetState extends ConsumerState<_ProjectPickerSheet> {
  final _find = TextEditingController();
  final _findFocus = FocusNode(debugLabel: 'Find a project');

  /// What Return in the find field picks: the best match, or null to create
  /// a project named by the query.
  Project? _firstMatch;

  @override
  void initState() {
    super.initState();
    _find.addListener(_changed);
  }

  @override
  void dispose() {
    _find.removeListener(_changed);
    _find.dispose();
    _findFocus.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  void _pick(ProjectPick pick) {
    if (pick case ProjectPickId(:final id)) {
      ref.read(recentProjectPicksProvider.notifier).record(id);
    }
    Navigator.pop(context, pick);
  }

  Future<void> _create(String title) async {
    final created = await showNewProjectSheet(
      context,
      ref,
      initialTitle: title,
      initialAreaId: widget.newProjectAreaId,
    );
    if (created == null || !mounted) return;
    _pick(ProjectPickId(created.id));
  }

  void _submitted(String _) {
    final query = _find.text.trim();
    if (query.isEmpty) return;
    final match = _firstMatch;
    if (match != null) {
      _pick(ProjectPickId(match.id));
    } else {
      _create(query);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentId = widget.currentId;
    final choices = ref.watch(projectChoicesProvider(currentId));
    final areas = ref.watch(areasProvider);
    if (choices.hasError || areas.hasError) {
      return ErrorView(
        error: choices.error ?? areas.error,
        onRetry: () {
          if (choices.hasError) ref.invalidate(projectsProvider);
          if (areas.hasError) ref.invalidate(areasProvider);
        },
      );
    }
    if (!choices.hasValue || !areas.hasValue) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(heightFactor: 1, child: CircularProgressIndicator()),
      );
    }
    final projects = choices.requireValue;
    final areaList = areas.requireValue;
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final labels = projectChoiceLabels(projects, areaList, l10n);
    final long = projects.length > projectPickerFindThreshold;
    final showFind = isDesktop || long;
    final query = showFind ? _find.text.trim() : '';
    final recentIds = long
        ? ref.watch(recentProjectPicksProvider)
        : const <String>[];
    final groups = projectPickerGroups(
      projects,
      areaList,
      currentId: currentId,
      recentIds: recentIds,
      query: query,
      sort: ref.watch(projectSortOrderProvider),
      // Every project, so a find also shows the closed ones it matches.
      others: query.isEmpty
          ? const []
          : ref.watch(projectsProvider).valueOrNull ?? const [],
    );
    _firstMatch = groups
        .where((g) => g.kind == ProjectPickerGroupKind.matches)
        .expand((g) => g.projects)
        .firstOrNull;

    Widget tile(Project p) => ListTile(
      key: ValueKey('project-pick-${p.id}'),
      leading: const Icon(Icons.folder_outlined),
      selected: currentId == p.id,
      title: Text(labels[p.id]!),
      subtitle: (p.outcome != null && p.outcome!.isNotEmpty)
          ? Text(p.outcome!, maxLines: 1, overflow: TextOverflow.ellipsis)
          : null,
      trailing: currentId == p.id
          ? Icon(Icons.check, color: scheme.primary)
          : null,
      onTap: () => _pick(ProjectPickId(p.id)),
    );

    // A project that is not active cannot take items from here: its actions
    // would vanish from Do. Shown, disabled and with its status, so a find
    // does not create a second project of the same name unawares.
    Widget notActiveTile(Project p) => ListTile(
      key: ValueKey('project-pick-inactive-${p.id}'),
      enabled: false,
      leading: const Icon(Icons.folder_outlined),
      title: Text(p.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: Text(
        p.status.sectionLabel(l10n),
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
      ),
    );

    final hasAreas = areaList.isNotEmpty;
    final hasRecent = groups.any(
      (g) => g.kind == ProjectPickerGroupKind.recent,
    );
    String? heading(ProjectPickerGroup group) => switch (group.kind) {
      ProjectPickerGroupKind.current || ProjectPickerGroupKind.matches => null,
      ProjectPickerGroupKind.notActive => l10n.projectPickerNotActive,
      ProjectPickerGroupKind.recent => l10n.projectPickerRecent,
      ProjectPickerGroupKind.area => group.areaName,
      ProjectPickerGroupKind.unfiled =>
        hasAreas
            ? l10n.projectSectionUnfiled
            : hasRecent
            ? l10n.projectSectionActive
            : null,
    };

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        // One scrolling list, header included, so the title and New
        // project stay reachable at large text sizes.
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: 8),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    l10n.projectPickerTitle,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.add),
                    label: Text(l10n.newProject),
                    onPressed: () => _create(''),
                  ),
                ],
              ),
            ),
            if (showFind)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: ProjectsFindField(
                  fieldKey: const Key('project-picker-find'),
                  controller: _find,
                  focusNode: _findFocus,
                  compact: isDesktop,
                  // A phone keeps the list in view: the keyboard would
                  // cover most of it, and most picks are a scroll away.
                  autofocus: isDesktop,
                  escapeLeavesField: false,
                  onSubmitted: _submitted,
                ),
              ),
            if (widget.allowNone && query.isEmpty)
              ListTile(
                leading: const Icon(Icons.not_interested),
                selected: currentId == null,
                title: Text(l10n.noProject),
                trailing: currentId == null
                    ? Icon(Icons.check, color: scheme.primary)
                    : null,
                onTap: () => _pick(const ProjectPickNone()),
              ),
            if (projects.isEmpty && !widget.allowNone)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Text(l10n.noActiveProjects),
              ),
            for (final group in groups) ...[
              if (heading(group) case final text?) _PickerHeading(text),
              if (group.kind == ProjectPickerGroupKind.notActive) ...[
                _PickerNote(l10n.projectPickerNotActiveHint),
                for (final p in group.projects) notActiveTile(p),
              ] else
                for (final p in group.projects) tile(p),
            ],
            if (query.isNotEmpty && _firstMatch == null)
              ListTile(
                key: const Key('project-picker-create'),
                leading: Icon(
                  Icons.create_new_folder_outlined,
                  color: scheme.primary,
                ),
                title: Text(
                  l10n.projectPickerCreateNamed(query),
                  style: TextStyle(color: scheme.primary),
                ),
                onTap: () => _create(query),
              ),
          ],
        ),
      ),
    );
  }
}

class _PickerHeading extends StatelessWidget {
  const _PickerHeading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
      child: Semantics(
        header: true,
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// A muted line under a heading, saying why its rows cannot be picked.
class _PickerNote extends StatelessWidget {
  const _PickerNote(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// What a group of the project picker holds.
enum ProjectPickerGroupKind {
  /// The current project when it is not active, so its checkmark shows.
  current,

  /// The projects most recently picked here.
  recent,
  area,

  /// Active projects without an Area, or all of them when there are no
  /// Areas.
  unfiled,

  /// What the find field matched, best first.
  matches,

  /// Projects the find field matched that are not active and so cannot be
  /// picked: listed so an existing project of that name is not duplicated
  /// unawares.
  notActive,
}

typedef ProjectPickerGroup = ({
  ProjectPickerGroupKind kind,
  String? areaName,
  List<Project> projects,
});

/// The project picker's list, kept pure so it is unit-testable.
///
/// With a [query], the [choices] it matches (title, outcome or Area; see
/// [projectsMatchingQuery]), then a [ProjectPickerGroupKind.notActive] group
/// of the [others] it matches that are neither active nor choices: those
/// titled exactly as the query first, then by status (on hold, someday,
/// completed, dropped). Otherwise: the current project when
/// it is not active, up to [projectPickerRecentLimit] of [recentIds] that
/// are still active choices, most recent first, then the other active
/// projects by Area in [areas] order and the unfiled ones last, each in
/// [sort] order as on the Projects page. A recent project is not listed
/// twice.
List<ProjectPickerGroup> projectPickerGroups(
  List<Project> choices,
  List<Area> areas, {
  String? currentId,
  List<String> recentIds = const [],
  String query = '',
  ProjectSortOrder sort = ProjectSortOrder.name,
  List<Project> others = const [],
}) {
  if (query.trim().isNotEmpty) {
    final matches = projectsMatchingQuery(choices, query, areas: areas);
    final choiceIds = {for (final p in choices) p.id};
    final otherMatches = projectsMatchingQuery(
      [
        for (final p in others)
          if (p.status != ProjectStatus.active && !choiceIds.contains(p.id)) p,
      ],
      query,
      areas: areas,
    );
    final needle = normalizeForSearch(query.trim());
    bool exact(Project p) => normalizeForSearch(p.title.trim()) == needle;
    return [
      if (matches.isNotEmpty)
        (
          kind: ProjectPickerGroupKind.matches,
          areaName: null,
          projects: matches,
        ),
      if (otherMatches.isNotEmpty)
        (
          kind: ProjectPickerGroupKind.notActive,
          areaName: null,
          projects: [
            ...otherMatches.where(exact),
            ...otherMatches.where((p) => !exact(p)),
          ],
        ),
    ];
  }
  final active = [
    for (final p in choices)
      if (p.status == ProjectStatus.active) p,
  ];
  final byId = {for (final p in active) p.id: p};
  final recent = [
    for (final id in recentIds) ?byId[id],
  ].take(projectPickerRecentLimit).toList();
  final recentSet = {for (final p in recent) p.id};
  final rest = sortProjects([
    for (final p in active)
      if (!recentSet.contains(p.id)) p,
  ], sort);
  final areaIds = {for (final a in areas) a.id};
  final groups = <ProjectPickerGroup>[
    (
      kind: ProjectPickerGroupKind.current,
      areaName: null,
      projects: [
        for (final p in choices)
          if (p.id == currentId && p.status != ProjectStatus.active) p,
      ],
    ),
    (kind: ProjectPickerGroupKind.recent, areaName: null, projects: recent),
    for (final area in areas)
      (
        kind: ProjectPickerGroupKind.area,
        areaName: area.name,
        projects: [
          for (final p in rest)
            if (p.areaId == area.id) p,
        ],
      ),
    (
      kind: ProjectPickerGroupKind.unfiled,
      areaName: null,
      projects: [
        for (final p in rest)
          if (!areaIds.contains(p.areaId)) p,
      ],
    ),
  ];
  return [
    for (final g in groups)
      if (g.projects.isNotEmpty) g,
  ];
}
