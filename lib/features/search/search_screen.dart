import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/providers.dart';
import '../../core/platform_capabilities.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/area_picker.dart';
import '../common/empty_state.dart';
import '../common/error_view.dart';
import '../common/localized_entity_labels.dart';
import '../common/item_card.dart';
import '../common/item_selection.dart';
import '../common/item_selection_bars.dart';
import '../common/keyboard_shortcut_actions.dart';
import '../common/project_display_labels.dart';
import '../common/window_title_bar.dart';
import '../common/workspace_scroll_controller.dart';
import 'project_filter_sheet.dart';
import 'search_controller.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({
    this.onOpenItem,
    this.selectedItemId,
    this.initialScrollOffset = 0,
    this.focusNode,
    super.key,
  });
  final ValueChanged<String>? onOpenItem;
  final String? selectedItemId;
  final double initialScrollOffset;
  final FocusNode? focusNode;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  FocusNode? _ownedSearchFocus;

  /// The results picked together on phones and tablets.
  final _selection = ItemSelection();

  /// Whether rows were picked: the field then returns without the keyboard.
  bool _hasPicked = false;

  @override
  void initState() {
    super.initState();
    _selection.addListener(_selectionChanged);
  }

  void _selectionChanged() => setState(() => _hasPicked = true);

  void _startPicking([String? first]) {
    _searchFocus.unfocus();
    _selection.enter(first);
  }

  late final _scroll = WorkspaceScrollController(
    initialScrollOffset: widget.initialScrollOffset,
  );

  FocusNode get _searchFocus =>
      widget.focusNode ?? (_ownedSearchFocus ??= FocusNode());

  /// Desktop keyboard flow: one focus node per visible result, in display
  /// order (matching Projects first, then Items), keyed by `p:`/`i:` + id.
  final _resultFocus = <String, FocusNode>{};
  List<String> _resultOrder = const [];

  FocusNode _resultNode(String key) =>
      _resultFocus.putIfAbsent(key, () => FocusNode(debugLabel: key));

  void _setResultOrder(List<String> order) {
    _resultOrder = order;
    final keep = order.toSet();
    final stale = [
      for (final key in _resultFocus.keys)
        if (!keep.contains(key)) key,
    ];
    for (final key in stale) {
      final node = _resultFocus.remove(key)!;
      // A focused node may still be attached for this frame.
      WidgetsBinding.instance.addPostFrameCallback((_) => node.dispose());
    }
  }

  /// Focuses the result [index] places from the start, scrolling it in.
  bool _focusResult(int index) {
    if (index < 0 || index >= _resultOrder.length) return false;
    final node = _resultFocus[_resultOrder[index]];
    final target = _scroll.itemKey(_resultOrder[index]).currentContext;
    if (target == null &&
        index == 0 &&
        _scroll.hasClients &&
        _scroll.offset > 0) {
      final first = _resultOrder.first;
      _scroll.jumpTo(0);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            _searchFocus.hasFocus &&
            _resultOrder.firstOrNull == first) {
          _focusResult(0);
        }
      });
      return true;
    }
    if (node == null || target == null || !node.canRequestFocus) return false;
    node.requestFocus();
    Scrollable.ensureVisible(
      target,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    );
    Scrollable.ensureVisible(
      target,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    );
    return true;
  }

  /// ↑/↓ between results; ↑ on the first returns to the field.
  KeyEventResult _onResultsKey(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final focused = FocusManager.instance.primaryFocus;
    final index = _resultOrder.indexWhere((k) => _resultFocus[k] == focused);
    if (index < 0) return KeyEventResult.ignored;
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isShiftPressed ||
        keyboard.isMetaPressed ||
        keyboard.isControlPressed ||
        keyboard.isAltPressed) {
      return KeyEventResult.ignored;
    }
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        _focusResult(index + 1);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowUp:
        if (!_focusResult(index - 1)) _searchFocus.requestFocus();
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }

  @override
  void dispose() {
    _selection
      ..removeListener(_selectionChanged)
      ..dispose();
    _ownedSearchFocus?.dispose();
    for (final node in _resultFocus.values) {
      node.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  void _openItem(String id) {
    final open = widget.onOpenItem;
    if (open != null) {
      open(id);
    } else {
      context.push(
        Uri(
          path: '/item/$id',
          queryParameters: {'workspace': 'search'},
        ).toString(),
        extra: _scroll.hasClients ? _scroll.offset : 0.0,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final search = _buildSearch(context);
    return Shortcuts(
      shortcuts: {
        searchShortcut(Theme.of(context).platform): const FocusSearchIntent(),
      },
      child: Actions(
        actions: {
          FocusSearchIntent: CallbackAction<FocusSearchIntent>(
            onInvoke: (_) {
              if (ModalRoute.isCurrentOf(context) != true ||
                  !_searchFocus.canRequestFocus) {
                return false;
              }
              _searchFocus.requestFocus();
              return true;
            },
          ),
        },
        // Keep key handling active when the standalone page has no focused
        // field. In a workspace, use its existing cross-pane focus traversal.
        child: widget.onOpenItem == null
            ? FocusScope(autofocus: true, child: search)
            : search,
      ),
    );
  }

  Widget _buildSearch(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final canShowResults = ref.watch(effectiveSearchQueryProvider) != null;
    final filter = ref.watch(effectiveSearchFilterProvider);
    final results = ref.watch(filteredSearchResultsProvider);
    final l = AppLocalizations.of(context);

    final canSelect = !isDesktop && widget.onOpenItem == null;
    final found = canSelect && canShowResults
        ? results.valueOrNull ?? const <Item>[]
        : const <Item>[];
    // While results reload, the picks wait for their rows.
    if (results.hasValue && !results.isLoading) _selection.retain(found);
    final selecting = canSelect && _selection.active;

    final scaffold = Scaffold(
      bottomNavigationBar: selecting
          ? ItemSelectionActionBar.of(_selection, found)
          : null,
      appBar: selecting
          ? itemSelectionAppBar(context, selection: _selection, items: found)
          : AppBar(
              automaticallyImplyLeading: widget.onOpenItem == null,
              title: _SearchField(
                autofocus: widget.onOpenItem == null && !_hasPicked,
                focusNode: _searchFocus,
                onFocusFirstResult: isDesktop ? () => _focusResult(0) : null,
              ),
              actions: [
                if (found.isNotEmpty)
                  IconButton(
                    tooltip: l.select,
                    icon: const Icon(Icons.checklist),
                    onPressed: _startPicking,
                  ),
                if (filter.activeCount > 0)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Badge(
                      label: Text('${filter.activeCount}'),
                      child: IconButton(
                        tooltip: l.clearFilters,
                        icon: const Icon(Icons.filter_alt_off),
                        onPressed: () =>
                            ref.read(searchFilterProvider.notifier).clear(),
                      ),
                    ),
                  ),
                if (query.isNotEmpty)
                  IconButton(
                    tooltip: l.clearSearch,
                    icon: const Icon(Icons.close),
                    onPressed: () =>
                        ref.read(searchQueryProvider.notifier).state = '',
                  ),
              ],
            ).inTitleBar(context),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            const _SearchFilterBar(),
            const Divider(height: 1),
            Expanded(
              child: !canShowResults
                  ? _Hint(text: l.searchMinChars, icon: Icons.search)
                  : results.when(
                      skipLoadingOnReload: true,
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (e, st) => ErrorView(
                        error: e,
                        stackTrace: st,
                        onRetry: () => ref.invalidate(searchResultsProvider),
                      ),
                      data: (list) {
                        final projectResults = ref.watch(
                          searchProjectResultsProvider,
                        );
                        final hasProjects = projectResults.isNotEmpty;
                        if (list.isEmpty && !hasProjects) {
                          if (filter.isEmpty) {
                            return _Hint(
                              text: l.searchNoResults(query.trim()),
                              icon: Icons.search_off,
                            );
                          }
                          return EmptyState(
                            icon: Icons.filter_alt_off_outlined,
                            title: l.searchNoMatchTitle,
                            message: l.searchNoMatchMessage,
                            action: FilledButton(
                              onPressed: () => ref
                                  .read(searchFilterProvider.notifier)
                                  .clear(),
                              child: Text(l.clearFilters),
                            ),
                          );
                        }
                        final qualifiers = taskAreaQualifiers(
                          list,
                          ref.watch(projectsProvider).valueOrNull,
                          ref.watch(areasProvider).valueOrNull,
                          l,
                        );
                        final sections = ref
                            .watch(referenceSectionsProvider)
                            .valueOrNull;
                        final filings = ref
                            .watch(referenceFilingsProvider)
                            .valueOrNull;
                        final somedaySections = ref
                            .watch(somedaySectionsProvider)
                            .valueOrNull;
                        final somedayFilings = ref
                            .watch(somedayFilingsProvider)
                            .valueOrNull;
                        // A Someday item names its section only when it is
                        // in one (ADR 0025).
                        String? sectionOf(Item item) => switch (item.status) {
                          ItemStatus.reference
                              when sections != null && sections.isNotEmpty =>
                            sections[filings?[item.id]] ?? l.referenceUnfiled,
                          ItemStatus.someday =>
                            somedaySections?[somedayFilings?[item.id]],
                          _ => null,
                        };
                        final desktop = isDesktop;
                        final order = [
                          for (final p in projectResults) 'p:${p.id}',
                          for (final item in list) 'i:${item.id}',
                        ];
                        if (desktop) _setResultOrder(order);
                        final selected = widget.selectedItemId;
                        _scroll.prepare(
                          selected == null ? null : 'i:$selected',
                          order,
                        );
                        final projectEntries = hasProjects
                            ? projectResults.length + 1
                            : 0;
                        final listView = WorkspaceListViewport(
                          controller: _scroll,
                          child: ListView.builder(
                            controller: _scroll,
                            padding: const EdgeInsets.all(16),
                            itemCount: projectEntries + list.length,
                            itemBuilder: (_, index) {
                              if (hasProjects && index == 0) {
                                return const _ProjectResultsHeading();
                              }
                              if (index < projectEntries) {
                                final project = projectResults[index - 1];
                                final key = 'p:${project.id}';
                                return KeyedSubtree(
                                  key: _scroll.itemKey(key),
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      bottom: index == projectEntries - 1
                                          ? 16
                                          : 8,
                                    ),
                                    child: SelectionInactive(
                                      inactive: selecting,
                                      child: _ProjectResult(
                                        project: project,
                                        focusNode: desktop
                                            ? _resultNode(key)
                                            : null,
                                        onTap: () => context.push(
                                          '/project/${project.id}',
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }
                              final item = list[index - projectEntries];
                              return KeyedSubtree(
                                key: _scroll.itemKey('i:${item.id}'),
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    top: index == 0 ? 0 : 8,
                                  ),
                                  child: GestureDetector(
                                    onLongPress: !canSelect || selecting
                                        ? null
                                        : () => _startPicking(item.id),
                                    child: ItemCard(
                                      item: item,
                                      selectionMode: selecting,
                                      selected: _selection.contains(item.id),
                                      onToggleSelected: () =>
                                          _selection.toggle(item.id),
                                      areaQualifier: qualifiers[item.id],
                                      referenceSection: sectionOf(item),
                                      highlighted:
                                          item.id == widget.selectedItemId,
                                      focusNode: desktop
                                          ? _resultNode('i:${item.id}')
                                          : null,
                                      onTap: item.id == widget.selectedItemId
                                          ? null
                                          : () => _openItem(item.id),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                        return desktop
                            ? Focus(
                                canRequestFocus: false,
                                skipTraversal: true,
                                onKeyEvent: _onResultsKey,
                                child: listView,
                              )
                            : listView;
                      },
                    ),
            ),
          ],
        ),
      ),
    );
    return PopScope(
      // Back leaves selection first, rather than Search.
      canPop: !selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _selection.exit();
      },
      child: scaffold,
    );
  }
}

/// Owns the [TextEditingController] lifecycle and pushes edits into
/// [searchQueryProvider]. Kept as the screen's only stateful leaf so the
/// rest of the tree can be a [ConsumerWidget].
class _SearchField extends ConsumerStatefulWidget {
  const _SearchField({
    required this.autofocus,
    required this.focusNode,
    this.onFocusFirstResult,
  });
  final bool autofocus;
  final FocusNode focusNode;

  /// Desktop only: moves focus to the first result, returning false when
  /// there is none. Enables the field's ↓/Enter/Esc handling.
  final bool Function()? onFocusFirstResult;

  @override
  ConsumerState<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends ConsumerState<_SearchField> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: ref.read(searchQueryProvider));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Keep the field in sync when the query is cleared from elsewhere
    // (the AppBar clear button) without disturbing in-progress typing.
    ref.listen<String>(searchQueryProvider, (_, next) {
      if (next != _ctrl.text) {
        _ctrl.value = TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: next.length),
        );
      }
    });

    final field = TextField(
      controller: _ctrl,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: AppLocalizations.of(context).searchHint,
        border: InputBorder.none,
      ),
      onChanged: (q) => ref.read(searchQueryProvider.notifier).state = q,
    );
    if (widget.onFocusFirstResult == null) return field;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _onKey,
      child: field,
    );
  }

  /// ↓ or Enter moves to the first result; Esc clears a non-empty query.
  /// An empty-field Esc is left to the app's page-level handling.
  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    // Leave keys to the input method while it is composing text.
    if (_ctrl.value.composing.isValid) return KeyEventResult.ignored;
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isShiftPressed ||
        keyboard.isMetaPressed ||
        keyboard.isControlPressed ||
        keyboard.isAltPressed) {
      return KeyEventResult.ignored;
    }
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
      case LogicalKeyboardKey.enter:
      case LogicalKeyboardKey.numpadEnter:
        return widget.onFocusFirstResult!()
            ? KeyEventResult.handled
            : KeyEventResult.ignored;
      case LogicalKeyboardKey.escape:
        if (_ctrl.text.isEmpty) return KeyEventResult.ignored;
        ref.read(searchQueryProvider.notifier).state = '';
        _ctrl.clear();
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }
}

/// Always-visible filter strip below the AppBar. Row 1: status multi-select
/// + a "Completed" toggle + the project picker chip. Row 2: the Area picker
/// (only when Areas exist), then context chips.
/// Styled to match the Engage screen's `_FilterStrip`.
class _SearchFilterBar extends ConsumerWidget {
  const _SearchFilterBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(effectiveSearchFilterProvider);
    final controller = ref.read(searchFilterProvider.notifier);
    final contexts = ref.watch(contextsProvider).valueOrNull ?? const [];
    final projects = ref.watch(projectsProvider).valueOrNull ?? const [];
    final l = AppLocalizations.of(context);

    // Self-heal a dangling project filter: if the selected project no
    // longer exists, drop the constraint instead of silently showing
    // nothing.
    ref.listen(projectsProvider, (_, next) {
      final id = filter.projectId;
      final list = next.valueOrNull;
      if (id != null && list != null && !list.any((p) => p.id == id)) {
        controller.setProject(null);
      }
    });

    final areas = ref.watch(areasProvider).valueOrNull ?? const [];
    // Likewise drop an Area filter whose Area was deleted.
    ref.listen(areasProvider, (_, next) {
      final id = filter.area.id;
      final list = next.valueOrNull;
      if (id != null && list != null && !list.any((a) => a.id == id)) {
        controller.setArea(const SearchAreaFilter.all());
      }
    });
    final projectLabels = projectChoiceLabels(projects, areas, l);
    final selectedArea = areas.where((a) => a.id == filter.area.id).firstOrNull;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final s in searchStatusChips) ...[
                  FilterChip(
                    selected: filter.statuses.contains(s),
                    label: Text(searchStatusLabel(l, s)),
                    onSelected: (_) => controller.toggleStatus(s),
                  ),
                  const SizedBox(width: 6),
                ],
                const SizedBox(width: 6),
                FilterChip(
                  selected: filter.includeCompleted,
                  avatar: const Icon(Icons.check_circle_outline, size: 16),
                  label: Text(l.filterCompleted),
                  onSelected: controller.setIncludeCompleted,
                ),
                const SizedBox(width: 12),
                Builder(
                  builder: (chipContext) => FilterChip(
                    selected: filter.projectId != null,
                    avatar: const Icon(Icons.folder_outlined, size: 16),
                    label: Text(
                      projectLabels[filter.projectId] ?? l.filterAllProjects,
                    ),
                    onSelected: (_) async {
                      final pick = await showProjectFilterPicker(
                        chipContext,
                        projects: projects,
                        labels: projectLabels,
                        selectedId: filter.projectId,
                      );
                      if (pick == null || !chipContext.mounted) return;
                      switch (pick) {
                        case ProjectFilterAll():
                          controller.setProject(null);
                        case ProjectFilterId(:final id):
                          controller.setProject(id);
                      }
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (chipContext.mounted) {
                          Scrollable.ensureVisible(chipContext, alignment: 1);
                        }
                      });
                    },
                  ),
                ),
                const SizedBox(width: 6),
              ],
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 48,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: contexts.length + 1,
              itemBuilder: (_, index) {
                if (index == 0) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (areas.isNotEmpty) ...[
                        Builder(
                          builder: (chipContext) => FilterChip(
                            key: const Key('search-filter-area'),
                            selected: !filter.area.isAll,
                            showCheckmark: false,
                            avatar: const Icon(Icons.flag_outlined, size: 16),
                            label: Text(
                              selectedArea?.name ??
                                  (filter.area.isUnassigned
                                      ? l.filterNoArea
                                      : l.filterAllAreas),
                            ),
                            onSelected: (_) async {
                              final picked = await pickArea(
                                chipContext,
                                areas: areas,
                                currentId: filter.area.id,
                                defaultLabel: l.filterAllAreas,
                                unassignedLabel: l.filterNoArea,
                                unassignedSelected: filter.area.isUnassigned,
                              );
                              if (picked == null) return;
                              controller.setArea(
                                picked.unassigned
                                    ? const SearchAreaFilter.unassigned()
                                    : picked.id == null
                                    ? const SearchAreaFilter.all()
                                    : SearchAreaFilter.assigned(picked.id!),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      FilterChip(
                        selected: filter.context.isAll,
                        label: Text(l.filterAllContexts),
                        onSelected: (_) => controller.setContext(
                          const SearchContextFilter.all(),
                        ),
                      ),
                      const SizedBox(width: 6),
                      FilterChip(
                        selected: filter.context.isUnassigned,
                        label: Text(l.filterNoContext),
                        onSelected: (selected) => controller.setContext(
                          selected
                              ? const SearchContextFilter.unassigned()
                              : const SearchContextFilter.all(),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                  );
                }
                final c = contexts[index - 1];
                return Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: FilterChip(
                    selected: filter.context.id == c.id,
                    label: Text(c.name),
                    onSelected: (selected) => controller.setContext(
                      selected
                          ? SearchContextFilter.assigned(c.id)
                          : const SearchContextFilter.all(),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Short status labels for the filter chips (the enum's own `label` is too
/// long for a chip strip, e.g. "Someday / Maybe").
String searchStatusLabel(AppLocalizations l, ItemStatus s) => switch (s) {
  ItemStatus.inbox => l.statusInbox,
  ItemStatus.nextAction => l.statusNext,
  ItemStatus.waiting => l.statusWaiting,
  ItemStatus.someday => l.statusSomeday,
  ItemStatus.reference => l.statusReference,
  _ => s.label,
};

class _ProjectResultsHeading extends StatelessWidget {
  const _ProjectResultsHeading();

  @override
  Widget build(BuildContext context) => Padding(
    key: const Key('search-project-results'),
    padding: const EdgeInsets.only(bottom: 6),
    child: Semantics(
      header: true,
      child: Text(
        AppLocalizations.of(context).projectsTitle.toUpperCase(),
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

class _ProjectResult extends ConsumerWidget {
  const _ProjectResult({
    required this.project,
    required this.focusNode,
    required this.onTap,
  });
  final Project project;
  final FocusNode? focusNode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final title = ref.watch(
      projectDisplayLabelsProvider(
        l,
      ).select((labels) => labels[project.id]?.text),
    );
    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        focusNode: focusNode,
        leading: Icon(Icons.folder_outlined, color: scheme.primary),
        title: Text(title ?? project.title),
        subtitle: project.status == ProjectStatus.active
            ? null
            : Text(project.status.localizedLabel(l)),
        onTap: onTap,
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.text, required this.icon});
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 36, color: scheme.onSurfaceVariant),
          const SizedBox(height: 8),
          Text(text, style: TextStyle(color: scheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}
