import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/providers.dart';
import '../../core/platform_capabilities.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/adaptive_fab.dart';
import '../common/added_by_filter.dart';
import '../common/added_by_filter_bar.dart';
import '../common/workspace_scroll_controller.dart';
import '../common/fab_clearance.dart';
import '../common/leave_guard.dart';
import '../common/localized_entity_labels.dart';
import '../common/empty_state.dart';
import '../common/error_view.dart';
import '../shell/desktop_toolbar.dart' show DesktopShellScope, ShellAppBar;
import 'new_project_bar_button.dart';
import 'project_picker.dart';
import 'project_preferences.dart';
import 'project_search.dart';
import 'project_table_controller.dart';
import 'projects_controller.dart';
import 'projects_find_field.dart';
import 'projects_list_row.dart';
import 'projects_sort_menu.dart';
import 'projects_table.dart';
import 'projects_table_filter.dart';
import 'projects_table_row.dart';
import 'projects_table_state.dart';

/// Resolves a section's localized header. Area sections use the user-defined
/// area name; built-in kinds map to translated strings.
String _sectionLabel(AppLocalizations l10n, ProjectSection s) {
  return switch (s.kind) {
    ProjectSectionKind.area => s.areaName ?? '',
    ProjectSectionKind.unfiled => l10n.projectSectionUnfiled,
    // The same words name a status in find results ([sectionLabel]).
    ProjectSectionKind.active => ProjectStatus.active.sectionLabel(l10n),
    ProjectSectionKind.onHold => ProjectStatus.onHold.sectionLabel(l10n),
    ProjectSectionKind.someday => ProjectStatus.someday.sectionLabel(l10n),
    ProjectSectionKind.completed => ProjectStatus.done.sectionLabel(l10n),
    ProjectSectionKind.dropped => ProjectStatus.dropped.sectionLabel(l10n),
  };
}

/// What the Projects page's find field holds. Kept in memory only while a
/// Projects page is open, so it survives opening a project beside the list
/// but a later visit starts with the whole list.
final projectsFindQueryProvider = StateProvider.autoDispose<String>(
  (ref) => '',
);

class ProjectsScreen extends ConsumerStatefulWidget {
  const ProjectsScreen({
    this.selectedProjectId,
    this.showBackButton = true,
    this.initialScrollOffset = 0,
    super.key,
  });

  final String? selectedProjectId;
  final bool showBackButton;
  final double initialScrollOffset;

  @override
  ConsumerState<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends ConsumerState<ProjectsScreen> {
  final _selectedTitle = GlobalKey();
  late final _scroll = WorkspaceScrollController(
    initialScrollOffset: widget.initialScrollOffset,
    selectedAnchor: _selectedTitle,
  );
  late final _find = TextEditingController(
    text: ref.read(projectsFindQueryProvider),
  );
  final _findFocus = FocusNode(debugLabel: 'Find a project');

  /// History sections unfolded for this page only, because the open project
  /// is in them. Not saved: the user's own choice is
  /// [projectSectionFoldsProvider].
  final _revealedFolds = <ProjectSectionKind>{};

  /// The project and section [_revealedFolds] last unfolded for, so a
  /// section the user folds again stays folded.
  (String, ProjectSectionKind)? _revealedFor;

  /// Area and Unfiled headings unfolded for this page only, because the
  /// open project, or the one whose next action is being edited, is in
  /// them. Not saved: the user's own choice is [projectAreaFoldsProvider].
  final _revealedAreas = <String>{};

  /// The open project and its area, then the edited project and its area,
  /// that [_revealedAreas] last unfolded for, so an area the user folds
  /// again stays folded.
  final _revealedAreasFor = <(String, String)?>[null, null];

  /// Leaving waits for a next action being saved from a row (see
  /// `readyToLeavePage`).
  Future<bool> _settleSave() =>
      ref.read(projectsTableProvider.notifier).settle();

  @override
  void initState() {
    super.initState();
    addLeaveGuard(_settleSave);
    _find.addListener(_findChanged);
    // A field left open on the way out is a draft, not an open field.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final table = ref.read(projectsTableProvider);
      final id = table.editingId;
      if (id != null) ref.read(projectsTableProvider.notifier).close(id);
    });
  }

  @override
  void dispose() {
    removeLeaveGuard(_settleSave);
    _scroll.dispose();
    _find.removeListener(_findChanged);
    _find.dispose();
    _findFocus.dispose();
    super.dispose();
  }

  void _findChanged() {
    final notifier = ref.read(projectsFindQueryProvider.notifier);
    if (notifier.state != _find.text) notifier.state = _find.text;
  }

  /// Filters by who added the projects. A row open for writing closes, as
  /// it may be hidden; its text stays as a draft. Waits out a save.
  void _setAddedBy(AddedByFilter choice) {
    final table = ref.read(projectsTableProvider);
    if (table.saving) return;
    if (table.editingId case final id?) {
      ref.read(projectsTableProvider.notifier).close(id);
    }
    ref.read(projectsAddedByFilterProvider.notifier).set(choice);
  }

  /// Turns the page's filters off.
  void _showAll() {
    _setAddedBy(AddedByFilter.anyone);
    ref.read(projectsTableProvider.notifier).setFilter(false);
  }

  void _openProject(String id) {
    final offset = _scroll.hasClients ? _scroll.offset : 0.0;
    if (widget.selectedProjectId == null) {
      context.push('/project/$id', extra: offset);
    } else {
      context.replace('/project/$id', extra: offset);
    }
  }

  void _toggleFold(ProjectSectionKind kind, bool open) {
    setState(() => _revealedFolds.remove(kind));
    ref.read(projectSectionFoldsProvider.notifier).setOpen(kind, !open);
  }

  void _toggleArea(String key, bool open) {
    setState(() => _revealedAreas.remove(key));
    ref.read(projectAreaFoldsProvider.notifier).setFolded(key, open);
  }

  /// The Area and Unfiled headings shown folded: the user's, less the ones
  /// holding the open project or the row being edited.
  Set<String> _foldedAreas(List<ProjectSection> sections, String? editingId) {
    for (final (i, id) in [widget.selectedProjectId, editingId].indexed) {
      final key = areaFoldKeyOf(sections, id);
      if (id != null && key != null && _revealedAreasFor[i] != (id, key)) {
        _revealedAreasFor[i] = (id, key);
        _revealedAreas.add(key);
      }
    }
    return ref.watch(projectAreaFoldsProvider).difference(_revealedAreas);
  }

  /// The history sections shown unfolded: the user's, and the one holding
  /// the open project.
  Set<ProjectSectionKind> _openFolds(List<ProjectSection> sections) {
    final selected = widget.selectedProjectId;
    final fold = foldingSectionOf(sections, selected);
    if (selected != null && fold != null && _revealedFor != (selected, fold)) {
      _revealedFor = (selected, fold);
      _revealedFolds.add(fold);
    }
    return {...ref.watch(projectSectionFoldsProvider), ..._revealedFolds};
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final projects = ref.watch(projectsProvider);
    final sections = ref.watch(projectsPageSectionsProvider);
    final assistants = ref.watch(projectsAssistantsProvider);
    final addedBy = ref.watch(projectsAddedByFilterProvider).within(assistants);
    final query = ref.watch(projectsFindQueryProvider).trim();
    final noNextActionOnly = ref.watch(
      projectsTableProvider.select((s) => s.noNextActionOnly),
    );
    final editingId = ref.watch(
      projectsTableProvider.select((s) => s.editingId),
    );
    final kept = noNextActionOnly
        ? ref.watch(projectsTableProvider.select((s) => s.kept))
        : const <String>{};
    // A String so the screen rebuilds only when the set changes.
    final blankKey = noNextActionOnly
        ? ref.watch(projectBlankIdsProvider.select((ids) => ids.join('\n')))
        : '';
    final blankIds = blankKey.isEmpty
        ? const <String>{}
        : blankKey.split('\n').toSet();
    // Beside the desktop sidebar, New project is in the page's bar, as the
    // other pages' actions are, rather than floating over the table.
    final newProjectInBar = isDesktop && DesktopShellScope.isActive(context);
    final hasProjects = projects.valueOrNull?.isNotEmpty ?? false;
    Widget findField({required bool compact}) => ProjectsFindField(
      fieldKey: const Key('projects-find'),
      controller: _find,
      focusNode: _findFocus,
      compact: compact,
      findShortcut: isDesktop,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.projectsTitle),
        automaticallyImplyLeading: widget.showBackButton,
        actions: [
          if (newProjectInBar && hasProjects) ...[
            const ProjectsSortMenu(compact: true),
            const SizedBox(width: 6),
            SizedBox(
              width: projectsFindBarWidth,
              child: findField(compact: true),
            ),
          ],
          if (!newProjectInBar && hasProjects) const ProjectsSortMenu(),
          if (newProjectInBar) const NewProjectBarButton(),
          IconButton(
            tooltip: l10n.organizeLooseActionsTooltip,
            icon: const Icon(Icons.drive_file_move_outlined),
            onPressed: () => context.push('/organize'),
          ),
        ],
      ).inShell(context),
      // On desktop the empty state's own New project button is enough.
      floatingActionButton:
          newProjectInBar ||
              (isDesktop && (projects.valueOrNull?.isEmpty ?? false))
          ? null
          : AdaptiveExtendedFab(
              heroTag: 'projects-fab',
              onPressed: () => showNewProjectSheet(context, ref),
              icon: const Icon(Icons.add),
              label: l10n.newProject,
            ),
      body: projects.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => ErrorView(
          error: e,
          stackTrace: st,
          onRetry: () => ref.invalidate(projectsProvider),
        ),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.folder_outlined,
              title: l10n.projectsEmptyTitle,
              message: l10n.projectsEmptyMessage,
              action: FilledButton.icon(
                onPressed: () => showNewProjectSheet(context, ref),
                icon: const Icon(Icons.add),
                label: Text(l10n.newProject),
              ),
            );
          }

          final secs = sections.valueOrNull ?? const <ProjectSection>[];
          final open = _openFolds(secs);
          final foldedAreas = _foldedAreas(secs, editingId);
          // Finding searches every project, folded or not, in match order.
          final matches = query.isEmpty
              ? const <Project>[]
              : projectsMatchingQuery(
                  list,
                  query,
                  areas: ref.watch(areasProvider).valueOrNull ?? const [],
                ).where((p) => addedBy.matches(p.addedBy)).toList();
          return LayoutBuilder(
            builder: (context, constraints) {
              final table =
                  isDesktop && constraints.maxWidth >= projectsTableMinWidth;
              final selected = widget.selectedProjectId;
              final narrowed = table && noNextActionOnly;
              bool listed(Project p) =>
                  blankIds.contains(p.id) || kept.contains(p.id);
              final List<ProjectListEntry> lines = query.isNotEmpty
                  ? [
                      for (final p in matches)
                        if (!narrowed || listed(p)) ProjectListProject(p),
                    ]
                  : projectListEntries(
                      narrowed ? _filtered(secs, true, blankIds, kept) : secs,
                      open,
                      foldedAreas: foldedAreas,
                    );
              final shown = [
                for (final line in lines)
                  if (line is ProjectListProject) line.project,
              ];
              final revealId = table ? editingId ?? selected : selected;
              _scroll.prepare(revealId, [
                if (revealId != null)
                  for (final project in shown) project.id,
              ]);
              final showDue = shown.any((p) => p.dueAt != null);
              final finding = query.isNotEmpty;
              Widget row(Project project) => KeyedSubtree(
                key: _scroll.itemKey(project.id),
                child: table
                    ? ProjectTableRow(
                        project: project,
                        titleKey: project.id == revealId
                            ? _selectedTitle
                            : null,
                        selected: project.id == selected,
                        showDue: showDue,
                        showStatus: finding,
                        onTap: () => _openProject(project.id),
                      )
                    : ProjectListRow(
                        project: project,
                        titleKey: project.id == selected
                            ? _selectedTitle
                            : null,
                        selected: project.id == selected,
                        showStatus: finding,
                        onTap: () => _openProject(project.id),
                      ),
              );
              final entries = <WidgetBuilder>[
                if (finding && shown.isEmpty)
                  (_) => _NoMatches(
                    query: query,
                    onShowAll: narrowed || !addedBy.isAnyone ? _showAll : null,
                  )
                else if (lines.isEmpty && !addedBy.isAnyone)
                  (_) => AddedByNoMatches(
                    filter: addedBy,
                    total: list.length,
                    otherFilters: narrowed,
                    onShowAll: _showAll,
                  )
                else if (table && shown.isEmpty && narrowed)
                  (_) => const ProjectsAllMoving(),
                for (final (i, line) in lines.indexed)
                  switch (line) {
                    ProjectListProject(:final project) => (_) => row(project),
                    ProjectListHeading(:final section, :final open)
                        when line.folds =>
                      (_) => Padding(
                        // Area headings keep their room above, folded or
                        // not, so the list reads as groups.
                        padding: EdgeInsets.only(
                          top: i == 0 ? (table ? 4 : 0) : (table ? 8 : 10),
                        ),
                        child: ProjectsFoldHeading(
                          key: Key('projects-area-${section.areaFoldKey}'),
                          label: _sectionLabel(l10n, section),
                          count: section.projects.length,
                          open: open,
                          table: table,
                          onToggle: () =>
                              _toggleArea(section.areaFoldKey!, open),
                        ),
                      ),
                    ProjectListHeading(:final section) =>
                      table
                          ? (_) => ProjectsAreaHeading(
                              label: _sectionLabel(l10n, section),
                              count: section.projects.length,
                            )
                          : (_) => _SectionHeading(
                              label: _sectionLabel(l10n, section),
                              first: i == 0,
                            ),
                    ProjectListFold(:final section, :final open) =>
                      (_) => Padding(
                        // Room between the last active row and the folds.
                        padding: EdgeInsets.only(
                          top: i > 0 && lines[i - 1] is ProjectListProject
                              ? (table ? 8 : 12)
                              : 0,
                        ),
                        child: ProjectsFoldHeading(
                          key: Key('projects-fold-${section.kind.name}'),
                          label: _sectionLabel(l10n, section),
                          count: section.projects.length,
                          open: open,
                          table: table,
                          onToggle: () => _toggleFold(section.kind, open),
                        ),
                      ),
                  },
              ];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!newProjectInBar)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      child: findField(compact: false),
                    ),
                  AddedByFilterBar(
                    filter: addedBy,
                    assistants: assistants,
                    onPick: _setAddedBy,
                    // The other narrowings say their own counts.
                    counts: narrowed || finding
                        ? null
                        : (
                            shown: secs.fold(
                              0,
                              (sum, s) => sum + s.projects.length,
                            ),
                            total: list.length,
                          ),
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
                  ),
                  if (table)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ProjectsTableHeader(showDue: showDue),
                    ),
                  Expanded(
                    child: WorkspaceListViewport(
                      controller: _scroll,
                      child: ListView.builder(
                        controller: _scroll,
                        padding: EdgeInsets.fromLTRB(
                          16,
                          table ? 0 : 4,
                          16,
                          newProjectInBar ? 16 : fabClearance(context),
                        ),
                        itemCount: entries.length,
                        itemBuilder: (context, index) =>
                            entries[index](context),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

/// The sections the "No next action" filter leaves: active projects still
/// without one, and those just filled, which stay until the filter changes.
/// Parked and closed projects are hidden.
List<ProjectSection> _filtered(
  List<ProjectSection> sections,
  bool noNextActionOnly,
  Set<String> blankIds,
  Set<String> kept,
) {
  if (!noNextActionOnly) return sections;
  return [
    for (final section in sections)
      if (section.isActiveGroup)
        if (section.projects
                .where((p) => blankIds.contains(p.id) || kept.contains(p.id))
                .toList()
            case final projects when projects.isNotEmpty)
          ProjectSection(
            kind: section.kind,
            areaName: section.areaName,
            areaId: section.areaId,
            projects: projects,
          ),
  ];
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.label, required this.first});
  final String label;
  final bool first;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: first ? 6 : 18, bottom: 4),
    child: Semantics(
      header: true,
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 11.5,
          letterSpacing: 0.6,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ),
  );
}

/// The find field matched no project. With a filter on, offers to find among
/// all projects ([onShowAll]).
class _NoMatches extends StatelessWidget {
  const _NoMatches({required this.query, required this.onShowAll});
  final String query;
  final VoidCallback? onShowAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      key: const Key('projects-find-empty'),
      padding: const EdgeInsets.fromLTRB(20, 48, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.search_off,
            size: 32,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 10),
          Text(
            l10n.searchNoResults(query),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (onShowAll case final showAll?) ...[
            const SizedBox(height: 12),
            TextButton(onPressed: showAll, child: Text(l10n.projectsShowAll)),
          ],
        ],
      ),
    );
  }
}
