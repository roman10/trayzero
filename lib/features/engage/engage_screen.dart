import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../app/theme.dart';
import '../../application/providers.dart';
import '../../application/maybe_request_app_review.dart';
import '../../application/review_prompt_scheduler.dart';
import '../../application/current_time.dart';
import '../../core/due_status.dart';
import '../../core/platform_capabilities.dart';
import '../../domain/entities/entities.dart';
import '../../domain/time_estimate.dart';
import '../../l10n/gen/app_localizations.dart';
import '../capture/capture_sheet.dart';
import '../common/adaptive_sheet.dart';
import '../common/added_by_filter_bar.dart';
import '../common/area_picker.dart';
import '../common/complete_with_undo.dart';
import '../common/delete_with_undo.dart';
import '../common/empty_state.dart';
import '../common/error_view.dart';
import '../common/fab_clearance.dart';
import '../common/focus_star.dart';
import '../common/gtd_workflow_diagram.dart';
import '../common/item_card.dart';
import '../common/item_list_keys.dart';
import '../common/item_list_selection.dart';
import '../common/item_list_status_bar.dart';
import '../common/item_list_tile.dart';
import '../common/item_row.dart' show ItemRowLayout, itemRowHeight;
import '../common/item_row_labels.dart';
import '../common/item_selection.dart';
import '../common/item_selection_bars.dart';
import '../../domain/day_horizon.dart';
import '../common/localized_entity_labels.dart';
import '../common/manual_order.dart';
import '../common/localized_dates.dart';
import '../common/localized_due_label.dart';
import '../common/localized_duration.dart';
import '../common/keyboard_shortcut_actions.dart';
import '../common/pick_due_date.dart';
import '../common/workspace_scroll_controller.dart';
import '../common/redecide_actions.dart';
import 'day_line_controller.dart';
import 'do_desktop_layout.dart';
import '../common/tag_picker.dart';
import '../projects/project_picker.dart';
import 'day_line.dart';
import 'engage_controller.dart';
import 'inline_time_energy.dart';
import '../settings/settings_controller.dart';
import 'today_controller.dart';
import '../common/list_entrance.dart';
import '../shell/desktop_toolbar.dart' show DesktopShellScope, ShellAppBar;
import '../sync/missing_changes_note.dart';

/// Time-available chips (in minutes). null = any.
List<({String label, int? minutes})> _timeChips(AppLocalizations l) => [
  (label: l.filterAnyTime, minutes: null),
  (label: l.filterUnder5m, minutes: 5),
  (label: l.filterUnder15m, minutes: 15),
  (label: l.filterUnder30m, minutes: 30),
  (label: l.filterUnder1h, minutes: 60),
];

String _energyLabel(AppLocalizations l, Energy e) => switch (e) {
  Energy.low => l.energyLow,
  Energy.medium => l.energyMedium,
  Energy.high => l.energyHigh,
};

class EngageScreen extends ConsumerStatefulWidget {
  const EngageScreen({
    this.onOpenItem,
    this.selectedItemId,
    this.initialScrollOffset = 0,
    super.key,
  });
  final ValueChanged<String>? onOpenItem;
  final String? selectedItemId;
  final double initialScrollOffset;

  @override
  ConsumerState<EngageScreen> createState() => _EngageScreenState();
}

class _EngageScreenState extends ConsumerState<EngageScreen> {
  late final WorkspaceScrollController _todayScroll;
  late final WorkspaceScrollController _nextScroll;

  @override
  void initState() {
    super.initState();
    final view = ref.read(effectiveDoViewProvider);
    _todayScroll = WorkspaceScrollController(
      initialScrollOffset: view == DoView.today
          ? widget.initialScrollOffset
          : 0,
    );
    _nextScroll = WorkspaceScrollController(
      initialScrollOffset: view == DoView.nextActions
          ? widget.initialScrollOffset
          : 0,
    );
  }

  /// The list beside an open Item (see `ItemWorkspace`): no help, search or
  /// capture buttons, and the open row is kept in view.
  bool get _inWorkspace => widget.onOpenItem != null;

  /// Beside an open Item without the desktop inspector's selection, rows only
  /// select, so no row action can fight the editor's draft. Beside the
  /// inspector they keep their actions (see `ItemListSelection`).
  bool _readOnly(BuildContext context) =>
      _inWorkspace && ItemListSelectionScope.maybeOf(context) == null;

  // Claimed when the list is first built: Do may open on Today.
  bool? _animateNextEntrance;

  /// The Next actions picked together on phones and tablets. Desktop selects
  /// through [ItemListSelection].
  late final _selection = ItemSelection()..addListener(_selectionChanged);

  void _selectionChanged() => setState(() {});

  @override
  void dispose() {
    _selection
      ..removeListener(_selectionChanged)
      ..dispose();
    _todayScroll.dispose();
    _nextScroll.dispose();
    super.dispose();
  }

  /// On desktop with no item open, the list gets its own selection and
  /// keys; beside an open item the workspace provides them.
  Widget _listKeys(Widget list) => isDesktop && !_inWorkspace
      ? StandaloneItemListKeys(list: 'do', onOpen: _openItem, child: list)
      : list;

  void _openItem(String id) {
    final open = widget.onOpenItem;
    if (open != null) {
      open(id);
    } else {
      final scroll = ref.read(effectiveDoViewProvider) == DoView.today
          ? _todayScroll
          : _nextScroll;
      context.push(
        Uri(path: '/item/$id', queryParameters: {'workspace': 'do'}).toString(),
        extra: scroll.hasClients ? scroll.offset : 0.0,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(effectiveDoViewProvider);
    final todayEnabled = ref.watch(todayEnabledProvider);
    final l = AppLocalizations.of(context);
    final readOnly = _readOnly(context);
    // Leaving Next actions leaves its selection.
    ref.listen(effectiveDoViewProvider, (_, _) => _selection.exit());
    final canSelect = !isDesktop && !_inWorkspace && view == DoView.nextActions;
    final actions = canSelect
        ? ref.watch(filteredNextActionsProvider).valueOrNull
        : null;
    // While a changed filter loads, the picks wait for its rows.
    if (actions != null) _selection.retain(actions);
    final selecting = canSelect && _selection.active;

    final scaffold = Scaffold(
      appBar: selecting
          ? itemSelectionAppBar(
              context,
              selection: _selection,
              items: actions ?? const [],
            )
          : AppBar(
              title: Text(l.engageTitle),
              automaticallyImplyLeading: !_inWorkspace,
              actions: [
                if (actions != null && actions.isNotEmpty)
                  IconButton(
                    tooltip: l.select,
                    icon: const Icon(Icons.checklist),
                    onPressed: _selection.enter,
                  ),
                if (!_inWorkspace)
                  IconButton(
                    tooltip: l.howGtdWorks,
                    icon: const Icon(Icons.help_outline),
                    onPressed: () => showGtdWorkflowSheet(
                      context,
                      highlight: GtdStage.engage,
                    ),
                  ),
                if (!_inWorkspace)
                  SearchShortcutButton(
                    onPressed: () => context.push('/search'),
                  ),
              ],
            ).inShell(context),
      bottomNavigationBar: selecting
          ? ItemSelectionActionBar.of(_selection, actions ?? const [])
          : null,
      floatingActionButton: _inWorkspace || selecting
          ? null
          : CaptureShortcutButton(
              heroTag: 'engage-fab',
              onPressed: () => showCaptureSheet(context),
              // Match Inbox's labelled button where there is room to spare.
              extended: isDesktop,
            ),
      body: Column(
        children: [
          // One line per label at any text size: the switch scrolls
          // sideways rather than wrapping into a tall block that would
          // crowd out the list on small phones. With Today turned off the
          // Do tab is just Next actions, so there is nothing to switch; the
          // desktop sidebar lists both views, so it switches there.
          if (todayEnabled && !DesktopShellScope.isActive(context))
            LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: constraints.maxWidth - 32,
                  ),
                  child: SegmentedButton<DoView>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: DoView.today,
                        icon: const Icon(Icons.star_outline_rounded),
                        label: Text(l.doViewToday, softWrap: false),
                      ),
                      ButtonSegment(
                        value: DoView.nextActions,
                        icon: const Icon(Icons.checklist),
                        label: Text(l.doViewNextActions, softWrap: false),
                      ),
                    ],
                    selected: {view},
                    // Kept in place while picking, so no row moves.
                    onSelectionChanged: selecting
                        ? null
                        : (s) =>
                              ref.read(doViewProvider.notifier).set(s.single),
                  ),
                ),
              ),
            ),
          Expanded(
            child: _listKeys(switch (view) {
              DoView.today => _TodayView(
                scrollController: _todayScroll,
                onOpenItem: _openItem,
                selectedItemId: widget.selectedItemId,
                readOnly: readOnly,
                inWorkspace: _inWorkspace,
              ),
              DoView.nextActions => _NextActionsView(
                scrollController: _nextScroll,
                onOpenItem: _openItem,
                selectedItemId: widget.selectedItemId,
                readOnly: readOnly,
                inWorkspace: _inWorkspace,
                selection: canSelect ? _selection : null,
                animateEntrance: _animateNextEntrance ??=
                    !_inWorkspace && ListEntrance.claim('do'),
              ),
            }),
          ),
        ],
      ),
    );
    return PopScope(
      // Back leaves selection first, rather than the app.
      canPop: !selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _selection.exit();
      },
      child: scaffold,
    );
  }
}

/// The context/energy/time-filtered Next Actions list, with the hard
/// landscape on top. The Do tab's original view.
class _NextActionsView extends ConsumerWidget {
  const _NextActionsView({
    required this.scrollController,
    required this.onOpenItem,
    this.selectedItemId,
    this.readOnly = false,
    this.inWorkspace = false,
    this.animateEntrance = false,
    this.selection,
  });
  final WorkspaceScrollController scrollController;
  final ValueChanged<String> onOpenItem;
  final String? selectedItemId;
  final bool readOnly;
  final bool inWorkspace;
  final bool animateEntrance;

  /// Picks rows to change together, on phones and tablets.
  final ItemSelection? selection;

  bool get _selecting => selection?.active ?? false;

  Widget _actionCard(
    BuildContext context,
    WidgetRef ref,
    Item item,
    bool showPriority,
    String? areaQualifier, {
    bool showContext = true,
  }) => GestureDetector(
    onLongPress: selection == null || _selecting
        ? null
        : () => selection!.enter(item.id),
    child: ItemListTile(
      key: inWorkspace ? scrollController.itemKey(item.id) : null,
      item: item,
      areaQualifier: areaQualifier,
      showPriority: showPriority,
      showContext: showContext,
      highlighted: item.id == selectedItemId,
      onTap: item.id == selectedItemId ? null : () => onOpenItem(item.id),
      onComplete: readOnly
          ? null
          : () => completeWithUndo(context, ref, item.id),
      onDelete: readOnly ? null : () => deleteWithUndo(context, ref, item.id),
      onMoveToProject: readOnly
          ? null
          : () => pickAndMoveToProject(context, ref, item),
      onToggleFocus: readOnly
          ? null
          : () => toggleTodayFocus(context, ref, item),
      selectionMode: _selecting,
      selected: selection?.contains(item.id) ?? false,
      onToggleSelected: () => selection?.toggle(item.id),
    ),
  );

  SliverList _actionsSliver(
    BuildContext context,
    WidgetRef ref,
    List<_ActionEntry> entries,
    bool showPriority,
    bool grouped, {
    bool onContextPage = false,
  }) {
    final qualifiers = taskAreaQualifiers(
      [for (final e in entries) ?e.item],
      ref.watch(projectsProvider).valueOrNull,
      ref.watch(areasProvider).valueOrNull,
      AppLocalizations.of(context),
    );
    final indexById = {
      for (var i = 0; i < entries.length; i++) entries[i].key: i,
    };
    final gap = ItemListTile.gap;
    return SliverList.builder(
      itemCount: entries.length,
      findChildIndexCallback: (key) =>
          indexById[(key as ValueKey<String>).value],
      itemBuilder: (_, i) {
        final entry = entries[i];
        final item = entry.item;
        if (item == null) {
          return ItemListHeader(
            key: ValueKey(entry.key),
            label: entry.header!,
            count: entry.count,
          );
        }
        final card = _actionCard(
          context,
          ref,
          item,
          showPriority,
          qualifiers[item.id],
          // A group's header or the context's own page names the context.
          showContext: !grouped && !onContextPage,
        );
        return Padding(
          key: ValueKey(entry.key),
          padding: EdgeInsets.only(top: i == 0 ? 0 : gap),
          child: !animateEntrance
              ? card
              : AnimationConfiguration.staggeredList(
                  // The first built row can have a large index after restoring
                  // the scroll position. Cap the initial animation delay.
                  position: i.clamp(0, ListEntrance.maxStaggerPosition),
                  duration: const Duration(milliseconds: 250),
                  child: SlideAnimation(
                    verticalOffset: 16,
                    child: FadeInAnimation(child: card),
                  ),
                ),
        );
      },
    );
  }

  /// Desktop beside the sidebar (design ideas 7 and 9): the flat day line
  /// and one filter bar over the list; the Calendar items the line cannot
  /// hold as a group of ordinary rows at the top of the list; a readable
  /// column on wide windows. The sidebar's context rows are the context
  /// filter, so the context is the page: the counts and Reset stay within it.
  Widget _besideSidebar(BuildContext context, WidgetRef ref) {
    final actions = ref.watch(filteredNextActionsProvider);
    final actionListKey = GlobalObjectKey(scrollController);
    final priorityMode = ref.watch(actionPriorityModeProvider);
    final showPriority = priorityMode != ActionPriorityMode.disabled;
    final filter = ref.watch(effectiveEngageFilterProvider);
    final contextId = filter.contextId;
    int onPage(List<Item>? items) => items == null
        ? 0
        : contextId == null
        ? items.length
        : items.where((i) => i.contextId == contextId).length;
    final pageTotal =
        onPage(ref.watch(nextActionsProvider).valueOrNull) +
        onPage(ref.watch(upcomingNextActionsProvider).valueOrNull);
    final queuedHidden = ref.watch(hiddenQueuedStepCountProvider);
    final band = ref.watch(engageCalendarBandProvider);
    final horizon = ref.watch(dayHorizonProvider);
    // The Due group moves with the clock: a timed item joins it as its start
    // passes.
    final minute = ref.watch(minuteClockProvider);
    final contexts = ref.watch(contextsProvider).valueOrNull ?? const [];
    final expanded = ref.watch(doCalendarGroupExpandedProvider);
    final upcoming = ref.watch(filteredUpcomingActionsProvider).valueOrNull;
    final upcomingCount = upcoming?.length ?? 0;
    final scheme = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    final now = ref.watch(currentTimeProvider);
    final clear = ref.read(engageFilterProvider.notifier).clearKeepingContext;
    void complete(String id) => completeWithUndo(context, ref, id);
    void openUpcoming() => _UpcomingActionsSheet.open(context, onOpenItem);

    return LayoutBuilder(
      builder: (context, constraints) {
        final column = DoColumn.of(context, constraints.maxWidth);
        final lineWidth = column.content - doHeaderStart - doHeaderEnd;
        final rulerShown = DayLineHeader.rulerFits(horizon, lineWidth);
        // The Due group (and the day line) ignore the context filter on
        // purpose: Calendar items are GTD's hard landscape, due at their
        // time wherever the person is, so choosing @computer must not hide
        // a missed appointment or today's deadline. Only next actions are
        // narrowed to the context.
        final group = buildDueGroup(
          band,
          horizon,
          minute,
          rulerShown: rulerShown,
        );
        final calendarRows = group.items;
        final dueLabels = dueGroupLabels(
          group,
          minute,
          l,
          use24h: use24HourOf(context),
        );
        final inGroup = {for (final item in calendarRows) item.id};
        // The day line's open items the Due group does not list.
        final onLine = [
          if (rulerShown)
            for (final e in horizon.events)
              if (!e.done && !inGroup.contains(e.item.id)) e.item,
        ];
        final shown = actions.valueOrNull;
        Widget? statusBar;
        if (!readOnly && shown != null) {
          final hidden = pageTotal - shown.length - upcomingCount;
          statusBar = ItemListStatusBar(
            hidden: hidden > 0 ? l.statusBarHiddenByFilters(hidden) : null,
            onClearFilters: hidden > 0 ? clear : null,
            keys: const [
              ItemListKeyHint.move,
              ItemListKeyHint.complete,
              ItemListKeyHint.edit,
              ItemListKeyHint.moveToProject,
            ],
          );
        }
        return Column(
          children: [
            if (DayLineHeader.showsAnything(horizon, lineWidth, minute)) ...[
              column.box(
                DayLineHeader(
                  onOpenItem: onOpenItem,
                  onComplete: readOnly ? null : complete,
                  selectedItemId: selectedItemId,
                ),
              ),
              const Divider(height: 1),
            ],
            column.box(
              EngageFilterBar(
                onHighestFirst: () =>
                    scrollController.revealSection(actionListKey),
              ),
            ),
            const Divider(height: 1),
            // Over the list, not in it: it stays in view beside late items,
            // and the list keeps its scroll position when it goes.
            column.box(
              const MissingChangesNote(
                padding: EdgeInsetsDirectional.fromSTEB(
                  doHeaderStart,
                  6,
                  doHeaderEnd,
                  0,
                ),
              ),
            ),
            Expanded(
              child: actions.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, st) => ErrorView(
                  error: e,
                  stackTrace: st,
                  onRetry: () => ref.invalidate(nextActionsProvider),
                ),
                data: (filtered) {
                  // A chosen context heads its rows ("@calls  4"); otherwise
                  // the usual order groups the rows by context.
                  final grouped =
                      filtered.isNotEmpty &&
                      (contextId != null ||
                          (priorityMode != ActionPriorityMode.highestFirst &&
                              filtered.any((item) => item.contextId != null)));
                  final entries = grouped
                      ? _groupByContext(filtered, contexts, l, at: true)
                      : [for (final item in filtered) _ActionEntry.item(item)];
                  final shownIds = [
                    for (final item in onLine) item.id,
                    if (expanded)
                      for (final item in calendarRows) item.id,
                    for (final e in entries) ?e.item?.id,
                  ];
                  ItemListSelectionScope.maybeOf(context)?.publishRows(
                    shownIds,
                    // A new view or filter clears rows selected together.
                    scope: ('next', filter),
                    // The day line's events are not rows.
                    batchRows: shownIds.sublist(onLine.length),
                    actions: {
                      // A past-due item's re-decisions: Space completes it,
                      // the palette reschedules it, ⌘⌫ drops it.
                      for (final item in [...onLine, ...calendarRows])
                        item.id: ItemListRowActions(
                          complete: () => complete(item.id),
                          setDueDate: () =>
                              pickAndSetDueDate(context, ref, item),
                        ),
                      for (final e in entries)
                        if (e.item case final item?)
                          item.id: ItemListRowActions(
                            complete: () => complete(item.id),
                            moveToProject: () =>
                                pickAndMoveToProject(context, ref, item),
                            setDueDate: () =>
                                pickAndSetDueDate(context, ref, item),
                          ),
                    },
                  );
                  if (selectedItemId != null) {
                    scrollController.prepare(selectedItemId, shownIds);
                  }
                  final actionsEmpty = filtered.isEmpty;
                  final hiddenCount =
                      pageTotal - filtered.length - upcomingCount;
                  final showUpcomingRow = !actionsEmpty && upcomingCount > 0;
                  Widget? upcomingSummary;
                  if (actionsEmpty && upcoming != null && upcoming.isNotEmpty) {
                    upcomingSummary = _UpcomingActionsSummary(
                      count: upcoming.length,
                      firstStart: localizedDeferLabel(
                        upcoming.first.deferUntil!.toLocal(),
                        l,
                        now: now,
                        use24h: use24HourOf(context),
                      ),
                      onViewUpcoming: openUpcoming,
                      inline: calendarRows.isNotEmpty,
                    );
                  }
                  if (calendarRows.isEmpty && actionsEmpty) {
                    if (upcomingSummary != null) return upcomingSummary;
                    if (pageTotal == 0) {
                      return EmptyState(
                        icon: Icons.task_alt,
                        title: l.engageEmptyTitle,
                        message: queuedHidden > 0
                            ? l.engageQueuedStepsHidden(queuedHidden)
                            : l.engageEmptyMessage,
                        action: inWorkspace
                            ? null
                            : FilledButton(
                                onPressed: () => context.go('/inbox'),
                                child: Text(l.engageOpenInbox),
                              ),
                      );
                    }
                    return EmptyState(
                      icon: Icons.filter_alt_off_outlined,
                      title: l.engageNoMatchTitle,
                      message: l.engageHiddenByFilters(hiddenCount),
                      action: FilledButton(
                        onPressed: clear,
                        child: Text(l.clearFilters),
                      ),
                    );
                  }

                  const bottomGap = 24.0;
                  final note = TextStyle(
                    fontSize: 12,
                    color: scheme.onSurfaceVariant,
                  );
                  final scrollView = CustomScrollView(
                    key: const PageStorageKey('do-next-actions'),
                    controller: scrollController,
                    semanticChildCount: filtered.length,
                    slivers: [
                      if (calendarRows.isNotEmpty)
                        SliverPadding(
                          key: const ValueKey('do-calendar-group-rows'),
                          padding: column.listPadding(top: 2),
                          sliver: _CalendarGroupSliver(
                            group: group,
                            labels: dueLabels,
                            expanded: expanded,
                            now: minute,
                            selectedItemId: selectedItemId,
                            readOnly: readOnly,
                            onOpenItem: onOpenItem,
                            onComplete: complete,
                            itemKey: inWorkspace
                                ? scrollController.itemKey
                                : null,
                          ),
                        ),
                      SliverPadding(
                        key: actionsEmpty
                            ? const ValueKey('do-empty-actions')
                            : actionListKey,
                        padding: column.listPadding(
                          top: calendarRows.isEmpty && !grouped ? 6 : 0,
                          bottom: showUpcomingRow || queuedHidden > 0
                              ? 0
                              : bottomGap,
                        ),
                        sliver: actionsEmpty
                            ? SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 24,
                                  ),
                                  child:
                                      upcomingSummary ??
                                      Column(
                                        children: [
                                          Text(
                                            pageTotal == 0
                                                ? l.engageInlineEmpty
                                                : l.engageHiddenByFilters(
                                                    hiddenCount,
                                                  ),
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: scheme.onSurfaceVariant,
                                            ),
                                          ),
                                          if (pageTotal > 0)
                                            TextButton(
                                              onPressed: clear,
                                              child: Text(l.clearFilters),
                                            ),
                                        ],
                                      ),
                                ),
                              )
                            : _actionsSliver(
                                context,
                                ref,
                                entries,
                                showPriority,
                                grouped,
                                onContextPage: contextId != null,
                              ),
                      ),
                      if (showUpcomingRow)
                        SliverPadding(
                          padding: column.listPadding(
                            top: 8,
                            bottom: queuedHidden > 0 ? 0 : bottomGap,
                          ),
                          sliver: SliverToBoxAdapter(
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: TextButton.icon(
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  textStyle: const TextStyle(fontSize: 12.5),
                                ),
                                icon: const Icon(
                                  Icons.schedule_outlined,
                                  size: 16,
                                ),
                                label: Text(
                                  [
                                    l.engageUpcomingCount(upcomingCount),
                                    if (upcoming?.first.deferUntil
                                        case final start?)
                                      l.engageUpcomingStarts(
                                        _shortDay(start.toLocal(), now, l),
                                      ),
                                  ].join(' · '),
                                  key: const Key('do-upcoming-link'),
                                ),
                                onPressed: openUpcoming,
                              ),
                            ),
                          ),
                        ),
                      // Sequential projects' later steps are out of the list
                      // by design; say so, so they never seem lost.
                      if (queuedHidden > 0)
                        SliverPadding(
                          key: const ValueKey('do-queued-hint'),
                          padding: column.listPadding(
                            top: 12,
                            bottom: bottomGap,
                          ),
                          sliver: SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: 10,
                              ),
                              child: Text(
                                l.engageQueuedStepsHidden(queuedHidden),
                                style: note,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                  return WorkspaceListViewport(
                    controller: scrollController,
                    child: ItemRowLayout(
                      detailsBelow: true,
                      markUnsetEstimate: true,
                      dueWidth: _dueColumnWidth(
                        context,
                        group,
                        dueLabels,
                        filtered,
                        minute,
                        l,
                      ),
                      child: animateEntrance
                          ? AnimationLimiter(child: scrollView)
                          : scrollView,
                    ),
                  );
                },
              ),
            ),
            ?statusBar,
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (DesktopShellScope.isActive(context)) {
      return _besideSidebar(context, ref);
    }
    final actions = ref.watch(filteredNextActionsProvider);
    final actionListKey = GlobalObjectKey(scrollController);
    final priorityMode = ref.watch(actionPriorityModeProvider);
    final showPriority = priorityMode != ActionPriorityMode.disabled;
    final totalActions =
        (ref.watch(nextActionsProvider).valueOrNull?.length ?? 0) +
        (ref.watch(upcomingNextActionsProvider).valueOrNull?.length ?? 0);
    final queuedHidden = ref.watch(hiddenQueuedStepCountProvider);
    final band = ref.watch(engageCalendarBandProvider);
    final contexts = ref.watch(contextsProvider).valueOrNull ?? const [];
    final filter = ref.watch(effectiveEngageFilterProvider);
    final scheme = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    final now = ref.watch(currentTimeProvider);

    // Desktop: how many the filters hide, and the keys.
    Widget? statusBar;
    final shown = actions.valueOrNull;
    if (ItemListTile.dense && !readOnly && shown != null) {
      final hidden =
          totalActions -
          shown.length -
          (ref.watch(filteredUpcomingActionsProvider).valueOrNull?.length ?? 0);
      statusBar = ItemListStatusBar(
        hidden: hidden > 0 ? l.statusBarHiddenByFilters(hidden) : null,
        onClearFilters: hidden > 0
            ? ref.read(engageFilterProvider.notifier).clear
            : null,
        keys: const [
          ItemListKeyHint.move,
          ItemListKeyHint.complete,
          ItemListKeyHint.edit,
          ItemListKeyHint.moveToProject,
        ],
      );
    }

    return Column(
      children: [
        _FilterStrip(
          contexts: contexts,
          filter: filter,
          onHighestFirst: () => scrollController.revealSection(actionListKey),
        ),
        const Divider(height: 1),
        Expanded(
          child: actions.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) => ErrorView(
              error: e,
              stackTrace: st,
              onRetry: () => ref.invalidate(nextActionsProvider),
            ),
            data: (filtered) {
              // Desktop groups the list by context, as small headers, unless
              // one context is picked or the list is sorted by priority.
              final grouped =
                  ItemListTile.dense &&
                  filter.contextId == null &&
                  priorityMode != ActionPriorityMode.highestFirst &&
                  filtered.any((item) => item.contextId != null);
              final entries = grouped
                  ? _groupByContext(filtered, contexts, l)
                  : [for (final item in filtered) _ActionEntry.item(item)];
              final shownIds = [
                ...band.map((item) => item.id),
                for (final e in entries) ?e.item?.id,
              ];
              ItemListSelectionScope.maybeOf(context)?.publishRows(
                shownIds,
                // A new view or filter clears rows selected together.
                scope: ('next', filter),
                actions: {
                  // As the band's rows: an overdue item needs a new
                  // decision instead.
                  for (final item in band)
                    if (!_overdue(item, now))
                      item.id: ItemListRowActions(
                        complete: () => completeWithUndo(context, ref, item.id),
                        setDueDate: () => pickAndSetDueDate(context, ref, item),
                      ),
                  for (final e in entries)
                    if (e.item case final item?)
                      item.id: ItemListRowActions(
                        complete: () => completeWithUndo(context, ref, item.id),
                        moveToProject: () =>
                            pickAndMoveToProject(context, ref, item),
                        setDueDate: () => pickAndSetDueDate(context, ref, item),
                      ),
                },
              );
              if (selectedItemId != null) {
                scrollController.prepare(selectedItemId, shownIds);
              }
              final actionsEmpty = filtered.isEmpty;

              final upcoming = ref
                  .watch(filteredUpcomingActionsProvider)
                  .valueOrNull;
              final upcomingCount = upcoming?.length ?? 0;
              final hiddenCount =
                  totalActions - filtered.length - upcomingCount;
              final showUpcomingRow = filtered.isNotEmpty && upcomingCount > 0;
              void openUpcoming() =>
                  _UpcomingActionsSheet.open(context, onOpenItem);

              Widget? upcomingSummary;
              if (actionsEmpty && upcoming != null && upcoming.isNotEmpty) {
                upcomingSummary = _UpcomingActionsSummary(
                  count: upcoming.length,
                  firstStart: localizedDeferLabel(
                    upcoming.first.deferUntil!.toLocal(),
                    l,
                    now: ref.watch(currentTimeProvider),
                    use24h: use24HourOf(context),
                  ),
                  onViewUpcoming: openUpcoming,
                  inline: band.isNotEmpty,
                );
              }

              // Only take over the whole screen when there is nothing at
              // all — never let an empty next-actions list hide the hard
              // landscape.
              if (band.isEmpty && actionsEmpty) {
                if (upcomingSummary != null) return upcomingSummary;
                if (totalActions == 0) {
                  return EmptyState(
                    icon: Icons.task_alt,
                    title: l.engageEmptyTitle,
                    message: queuedHidden > 0
                        ? l.engageQueuedStepsHidden(queuedHidden)
                        : l.engageEmptyMessage,
                    action: inWorkspace
                        ? null
                        : FilledButton(
                            onPressed: () => context.go('/inbox'),
                            child: Text(l.engageOpenInbox),
                          ),
                  );
                }
                return EmptyState(
                  icon: Icons.filter_alt_off_outlined,
                  title: l.engageNoMatchTitle,
                  message: l.engageHiddenByFilters(hiddenCount),
                  action: FilledButton(
                    onPressed: ref.read(engageFilterProvider.notifier).clear,
                    child: Text(l.clearFilters),
                  ),
                );
              }

              final scrollView = CustomScrollView(
                key: const PageStorageKey('do-next-actions'),
                controller: scrollController,
                semanticChildCount: filtered.length,
                slivers: [
                  if (band.isNotEmpty)
                    SliverPadding(
                      key: const ValueKey('do-calendar-band'),
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                      sliver: SliverToBoxAdapter(
                        child: isDesktop
                            ? DayLineSection(
                                band: band,
                                onOpenItem: onOpenItem,
                                onComplete: readOnly
                                    ? null
                                    : (id) =>
                                          completeWithUndo(context, ref, id),
                                selectedItemId: selectedItemId,
                                bandBuilder: (items) => _HardLandscapeBand(
                                  items: items,
                                  onOpenItem: onOpenItem,
                                  selectedItemId: selectedItemId,
                                  readOnly: readOnly,
                                  inWorkspace: inWorkspace,
                                  scrollController: scrollController,
                                ),
                              )
                            : SelectionInactive(
                                inactive: _selecting,
                                child: _HardLandscapeBand(
                                  items: band,
                                  onOpenItem: onOpenItem,
                                  selectedItemId: selectedItemId,
                                  readOnly: readOnly,
                                  inWorkspace: inWorkspace,
                                  scrollController: scrollController,
                                ),
                              ),
                      ),
                    ),
                  SliverPadding(
                    key: actionsEmpty
                        ? const ValueKey('do-empty-actions')
                        : actionListKey,
                    padding: EdgeInsets.fromLTRB(
                      ItemListTile.dense ? 8 : 16,
                      band.isEmpty && !grouped ? 12 : 0,
                      ItemListTile.dense ? 8 : 16,
                      showUpcomingRow || queuedHidden > 0
                          ? 0
                          : fabClearance(context),
                    ),
                    sliver: actionsEmpty
                        ? SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 24),
                              child:
                                  upcomingSummary ??
                                  Column(
                                    children: [
                                      Text(
                                        totalActions == 0
                                            ? l.engageInlineEmpty
                                            : l.engageHiddenByFilters(
                                                hiddenCount,
                                              ),
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                      if (totalActions > 0)
                                        TextButton(
                                          onPressed: ref
                                              .read(
                                                engageFilterProvider.notifier,
                                              )
                                              .clear,
                                          child: Text(l.clearFilters),
                                        ),
                                    ],
                                  ),
                            ),
                          )
                        : _actionsSliver(
                            context,
                            ref,
                            entries,
                            showPriority,
                            grouped,
                          ),
                  ),
                  if (showUpcomingRow)
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        8,
                        16,
                        queuedHidden > 0 ? 0 : fabClearance(context),
                      ),
                      sliver: SliverToBoxAdapter(
                        child: ListTile(
                          leading: const Icon(Icons.schedule_outlined),
                          title: Text(l.engageUpcomingCount(upcomingCount)),
                          trailing: const Icon(Icons.chevron_right),
                          enabled: !_selecting,
                          onTap: openUpcoming,
                        ),
                      ),
                    ),
                  // Sequential projects' later steps are out of the list by
                  // design; say so, so they never seem lost.
                  if (queuedHidden > 0)
                    SliverPadding(
                      key: const ValueKey('do-queued-hint'),
                      padding: EdgeInsets.fromLTRB(
                        16,
                        4,
                        16,
                        fabClearance(context),
                      ),
                      sliver: SliverToBoxAdapter(
                        child: Text(
                          l.engageQueuedStepsHidden(queuedHidden),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                ],
              );
              return WorkspaceListViewport(
                controller: scrollController,
                child: animateEntrance
                    ? AnimationLimiter(child: scrollView)
                    : scrollView,
              );
            },
          ),
        ),
        ?statusBar,
      ],
    );
  }
}

/// A Calendar band item past its time: it needs a new decision (see
/// [ReDecideActions]), so no key completes it.
bool _overdue(Item item, DateTime now) =>
    dueStatusOf(item.dueAt!, now).phase == DuePhase.overdue;

/// What the due column says on each row of [group], by item id: "Now" or
/// "in 20m" on the pinned row, how late a late row is ("5 days late",
/// "since yesterday", "since 9:00 AM"). Null where the row shows its day.
Map<String, ItemRowDueLabel?> dueGroupLabels(
  DueGroup group,
  DateTime now,
  AppLocalizations l, {
  bool use24h = false,
}) {
  final time = localizedTimeFormat(l, use24h: use24h);
  final pinned = group.pinned;
  ItemRowDueLabel? pinnedLabel(DayLineEvent event) {
    if (group.pin == DuePin.now) {
      return (
        text: l.doPinnedNow,
        tooltip: l.doPinnedNowUntil(time.format(event.end)),
        tone: ItemRowDateTone.soon,
      );
    }
    final seconds = event.start.difference(now).inSeconds;
    final minutes = ((seconds + 59) ~/ 60).clamp(1, 24 * 60);
    return (
      text: l.doPinnedNextIn(localizedDurationCompact(minutes, l)),
      tooltip: l.dueTodayAt(time.format(event.start)),
      tone: ItemRowDateTone.soon,
    );
  }

  ItemRowDueLabel? lateLabel(Item item) {
    final late = localizedLatenessLabel(item, now, l, use24h: use24h);
    if (late == null) return null;
    final due = item.dueAt!;
    final day = DateFormat.MMMEd(l.dateLocaleName);
    // The whole label, should the column still cut it, then when it was due.
    return (
      text: late,
      tooltip:
          '$late · ${(item.dueIsDate ? day : dayWithTime(day, use24h: use24h)).format(due)}',
      tone: ItemRowDateTone.late,
    );
  }

  return {
    if (pinned != null) pinned.item.id: pinnedLabel(pinned),
    for (final item in group.rows) item.id: lateLabel(item),
  };
}

/// [day] as "Dec 12" (with the year when it is not this year's).
String _shortDay(DateTime day, DateTime now, AppLocalizations l) =>
    (day.year == now.year
            ? DateFormat.MMMd(l.dateLocaleName)
            : DateFormat.yMMMd(l.dateLocaleName))
        .format(day);

/// The due column's width, at 1x text, for a Do list showing [group] (with
/// its [labels]) and [rows]: as wide as the widest text it will hold, so
/// "со вчерашнего дня" or "просрочено на 5 дней" fit whole (see
/// [doDueColumnWidthFor]). Every row under it shares the width, so the
/// columns stay aligned.
double _dueColumnWidth(
  BuildContext context,
  DueGroup group,
  Map<String, ItemRowDueLabel?> labels,
  Iterable<Item> rows,
  DateTime now,
  AppLocalizations l,
) => doDueColumnWidthFor(context, [
  for (final item in group.items)
    labels[item.id]?.text ??
        (item.dueAt == null ? '' : itemRowDay(item.dueAt!, now, l)),
  for (final item in rows)
    if (item.dueAt case final due?) itemRowDay(due, now, l),
]);

/// Desktop beside the sidebar: Do's Due group (see [buildDueGroup]) as a
/// foldable group of ordinary dense rows at the top of the list: the pinned
/// Now/Next row, then the items past due, due today or missed today. Every
/// row has a completion ring in the Calendar colour; a late row says how
/// late it is ("5 days late", "since 9:00 AM") and keeps Reschedule in its
/// menu.
class _CalendarGroupSliver extends ConsumerWidget {
  const _CalendarGroupSliver({
    required this.group,
    required this.expanded,
    required this.now,
    required this.onOpenItem,
    required this.onComplete,
    required this.labels,
    this.selectedItemId,
    this.readOnly = false,
    this.itemKey,
  });

  final DueGroup group;

  /// The due column's text per row ([dueGroupLabels]).
  final Map<String, ItemRowDueLabel?> labels;
  final bool expanded;

  /// The current minute: lateness and the pinned row follow it.
  final DateTime now;
  final ValueChanged<String> onOpenItem;
  final ValueChanged<String> onComplete;
  final String? selectedItemId;
  final bool readOnly;

  /// Beside an open Item: the key that keeps a row revealable.
  final GlobalKey Function(String id)? itemKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final items = group.items;
    final qualifiers = taskAreaQualifiers(
      items,
      ref.watch(projectsProvider).valueOrNull,
      ref.watch(areasProvider).valueOrNull,
      l,
    );
    final pinned = group.pinned;
    return SliverList.list(
      children: [
        DoCalendarGroupHeader(count: group.count, late: group.late),
        if (expanded) ...[
          if (pinned != null)
            _calendarRow(
              context,
              ref,
              l,
              pinned.item,
              qualifiers[pinned.item.id],
              labels[pinned.item.id],
            ),
          for (final item in group.rows)
            _calendarRow(
              context,
              ref,
              l,
              item,
              qualifiers[item.id],
              labels[item.id],
            ),
        ],
      ],
    );
  }

  Widget _calendarRow(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l,
    Item item,
    String? areaQualifier,
    ItemRowDueLabel? dueLabel,
  ) {
    final late = isLateCalendarItem(item, now);
    final selected = item.id == selectedItemId;
    return ItemListTile(
      key: itemKey?.call(item.id) ?? ValueKey('do-calendar-${item.id}'),
      item: item,
      areaQualifier: areaQualifier,
      highlighted: selected,
      dueLabel: dueLabel,
      ringColor: context.gtd.calendar,
      onTap: selected ? null : () => onOpenItem(item.id),
      // Calendar items due today are on Today by definition: no star.
      onComplete: readOnly ? null : () => onComplete(item.id),
      onDelete: readOnly ? null : () => deleteWithUndo(context, ref, item.id),
      actions: readOnly || !late
          ? const []
          : [
              (
                label: l.reschedule,
                onSelected: () => rescheduleItem(context, ref, item),
              ),
            ],
    );
  }
}

/// One entry of the Next actions list: an item, or a context's header.
class _ActionEntry {
  const _ActionEntry.item(Item this.item)
    : header = null,
      count = null,
      _id = null;
  const _ActionEntry.header(String this.header, int this.count, this._id)
    : item = null;

  final Item? item;
  final String? header;
  final int? count;
  final String? _id;

  /// Stable across rebuilds, for the sliver's child lookup.
  String get key => item?.id ?? 'context-header-$_id';
}

/// [actions] under a header per context, in the contexts' order, keeping
/// each one's order; actions without a known context come last. With [at],
/// a context's header carries the "@" its name may leave out, as the
/// sidebar's rows show it.
List<_ActionEntry> _groupByContext(
  List<Item> actions,
  List<GtdContext> contexts,
  AppLocalizations l, {
  bool at = false,
}) {
  final known = {for (final c in contexts) c.id};
  final byContext = <String?, List<Item>>{};
  for (final item in actions) {
    final id = known.contains(item.contextId) ? item.contextId : null;
    (byContext[id] ??= []).add(item);
  }
  String name(GtdContext c) =>
      at && !c.name.startsWith('@') ? '@${c.name}' : c.name;
  final groups = [
    for (final c in contexts)
      if (byContext[c.id] case final items?) (c.id, name(c), items),
    if (byContext[null] case final rest?) ('', l.filterNoContext, rest),
  ];
  return [
    for (final (id, name, items) in groups) ...[
      _ActionEntry.header(name, items.length, id),
      for (final item in items) _ActionEntry.item(item),
    ],
  ];
}

class _UpcomingActionsSummary extends StatelessWidget {
  const _UpcomingActionsSummary({
    required this.count,
    required this.firstStart,
    required this.onViewUpcoming,
    required this.inline,
  });

  final int count;
  final String firstStart;
  final VoidCallback onViewUpcoming;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final title = l.engageUpcomingCount(count);
    final message = l.engageNextAvailable(firstStart);
    final action = FilledButton(
      onPressed: onViewUpcoming,
      child: Text(l.engageViewUpcoming),
    );
    if (inline) {
      return Column(
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          action,
        ],
      );
    }
    return EmptyState(
      icon: Icons.schedule_outlined,
      title: title,
      message: message,
      action: action,
    );
  }
}

class _UpcomingActionsSheet extends ConsumerWidget {
  const _UpcomingActionsSheet();

  static Future<void> open(
    BuildContext context,
    ValueChanged<String> onOpenItem,
  ) async {
    final id = await showAdaptiveSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const _UpcomingActionsSheet(),
    );
    if (id != null && context.mounted) onOpenItem(id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final upcoming = ref.watch(filteredUpcomingActionsProvider);
    final now = ref.watch(currentTimeProvider);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l.engageUpcomingTitle,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ),
                  CloseButton(onPressed: () => Navigator.pop(context)),
                ],
              ),
            ),
            Flexible(
              child: upcoming.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) =>
                    ErrorView(error: error, stackTrace: stack),
                data: (items) => items.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(l.engageUpcomingCount(0)),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        itemCount: items.length,
                        itemBuilder: (context, i) {
                          final item = items[i];
                          final due = item.dueAt;
                          return ListTile(
                            title: Text(item.title),
                            subtitle: Text(
                              [
                                l.startsOnDate(
                                  localizedDeferLabel(
                                    item.deferUntil!.toLocal(),
                                    l,
                                    now: now,
                                    use24h: use24HourOf(context),
                                  ),
                                ),
                                if (due != null)
                                  localizedDueChipLabel(
                                    due.toLocal(),
                                    now,
                                    l,
                                    dateOnly: item.dueIsDate,
                                    deadline: true,
                                    use24h: use24HourOf(context),
                                  ),
                              ].join('\n'),
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.pop(context, item.id),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// GTD Engage is "calendar first, then next actions". This band puts the
/// Calendar (the hard landscape: overdue + due-today calendar items) at the top of the Do
/// screen, on a distinct surface so it reads as separate from — and is not
/// touched by — the context/energy/time filters below. Overdue items carry
/// the explicit re-decide actions; today's items support tap + swipe like
/// any card.
class _HardLandscapeBand extends ConsumerWidget {
  const _HardLandscapeBand({
    required this.items,
    required this.onOpenItem,
    this.selectedItemId,
    this.readOnly = false,
    this.inWorkspace = false,
    this.onComplete,
    required this.scrollController,
  });
  final WorkspaceScrollController scrollController;
  final ValueChanged<String> onOpenItem;
  final String? selectedItemId;
  final bool readOnly;
  final bool inWorkspace;
  final ValueChanged<String>? onComplete;
  final List<Item> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final calendar = context.gtd.calendar;
    final now = ref.watch(currentTimeProvider);
    final l = AppLocalizations.of(context);
    final qualifiers = taskAreaQualifiers(
      items,
      ref.watch(projectsProvider).valueOrNull,
      ref.watch(areasProvider).valueOrNull,
      l,
    );
    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: calendar.withValues(alpha: 0.25)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // One line: icon, title + muted subtitle (wraps/ellipsizes at
          // large text sizes), and the count pill pinned at the end.
          Row(
            children: [
              Icon(Icons.event_outlined, color: calendar, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: l.hardLandscape,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(
                        text: ' · ${l.hardLandscapeSubtitle}',
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  style: const TextStyle(fontSize: 14),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: calendar.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${items.length}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final item in items)
            _BandTile(
              item: item,
              areaQualifier: qualifiers[item.id],
              onOpenItem: onOpenItem,
              selected: item.id == selectedItemId,
              readOnly: readOnly,
              onComplete: onComplete,
              itemKey: inWorkspace ? scrollController.itemKey(item.id) : null,
              overdue: dueStatusOf(item.dueAt!, now).phase == DuePhase.overdue,
            ),
        ],
      ),
    );
  }
}

/// One row of the Calendar band. No Today star: calendar items due today or
/// overdue are on Today by definition. Overdue items re-decide via the
/// explicit [ReDecideActions]; today's items keep the normal
/// swipe-to-complete affordance.
class _BandTile extends ConsumerWidget {
  const _BandTile({
    required this.item,
    required this.overdue,
    required this.areaQualifier,
    required this.onOpenItem,
    this.selected = false,
    this.readOnly = false,
    this.onComplete,
    this.itemKey,
  });
  final Key? itemKey;
  final ValueChanged<String> onOpenItem;
  final bool selected;
  final bool readOnly;
  final ValueChanged<String>? onComplete;
  final Item item;
  final bool overdue;
  final String? areaQualifier;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dense = ItemListTile.dense;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ItemListTile(
          key: itemKey,
          item: item,
          areaQualifier: areaQualifier,
          highlighted: selected,
          secondary: ItemRowSecondary.when,
          onTap: selected ? null : () => onOpenItem(item.id),
          onComplete: overdue || readOnly
              ? null
              : () => onComplete != null
                    ? onComplete!(item.id)
                    : completeWithUndo(context, ref, item.id),
        ),
        if (overdue && !readOnly)
          Padding(
            padding: EdgeInsetsDirectional.only(
              bottom: dense ? 2 : 6,
              // Under the row's title, past its completion circle.
              start: dense ? 30 : 0,
            ),
            child: ReDecideActions(item: item, areaQualifier: areaQualifier),
          ),
        SizedBox(height: dense ? 0 : 6),
      ],
    );
  }
}

class _FilterStrip extends ConsumerWidget {
  const _FilterStrip({
    required this.contexts,
    required this.filter,
    required this.onHighestFirst,
  });
  final VoidCallback onHighestFirst;
  final List<GtdContext> contexts;
  final EngageFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(engageFilterProvider.notifier);
    final l = AppLocalizations.of(context);
    final tags = ref.watch(tagsProvider).valueOrNull ?? const [];
    final tag = ref.watch(engageFilterTagProvider);
    final areas = ref.watch(areasProvider).valueOrNull ?? const [];
    final area = areas.where((a) => a.id == filter.area?.id).firstOrNull;
    final mode = ref.watch(actionPriorityModeProvider);
    final assistants =
        ref.watch(engageAssistantsProvider).valueOrNull ?? const <String>[];
    final contextChips = [
      if (mode != ActionPriorityMode.disabled)
        FilterChip(
          avatar: const Icon(Icons.sort, size: 16),
          showCheckmark: false,
          selected: mode == ActionPriorityMode.highestFirst,
          label: Text(
            mode == ActionPriorityMode.highestFirst
                ? l.highestPriorityFirst
                : l.usualOrder,
          ),
          onSelected: (selected) {
            ref
                .read(actionPriorityModeProvider.notifier)
                .set(
                  selected
                      ? ActionPriorityMode.highestFirst
                      : ActionPriorityMode.usualOrder,
                );
            if (selected) onHighestFirst();
          },
        ),
      if (!filter.isEmpty)
        ActionChip(
          key: const Key('engage-filter-reset'),
          avatar: const Icon(Icons.filter_alt_off_outlined, size: 16),
          label: Text(l.filterReset),
          onPressed: controller.clear,
        ),
      if (areas.isNotEmpty)
        FilterChip(
          key: const Key('engage-filter-area'),
          selected: filter.area != null,
          showCheckmark: false,
          avatar: const Icon(Icons.flag_outlined, size: 16),
          label: Text(
            area?.name ??
                (filter.area == null ? l.filterAllAreas : l.filterNoArea),
          ),
          onSelected: (_) async {
            final picked = await pickArea(
              context,
              areas: areas,
              currentId: area?.id,
              defaultLabel: l.filterAllAreas,
              unassignedLabel: l.filterNoArea,
              unassignedSelected:
                  filter.area != null && filter.area?.id == null,
            );
            if (context.mounted && picked != null) {
              controller.setArea(
                picked.unassigned || picked.id != null ? (id: picked.id) : null,
              );
            }
          },
        ),
      if (assistants.isNotEmpty)
        AddedByFilterChip(
          filter: filter.addedBy,
          assistants: assistants,
          onPick: controller.setAddedBy,
          compact: false,
        ),
      FilterChip(
        selected: filter.contextId == null,
        label: Text(l.filterAllContexts),
        onSelected: (_) => controller.setContext(null),
      ),
      for (final c in contexts)
        FilterChip(
          selected: filter.contextId == c.id,
          label: Text(c.name),
          onSelected: (sel) => controller.setContext(sel ? c.id : null),
        ),
      if (tags.isNotEmpty)
        FilterChip(
          selected: tag != null,
          showCheckmark: false,
          avatar: Icon(
            tag == null ? Icons.sell_outlined : tagIcon(tag),
            size: 16,
          ),
          label: Text(tag?.name ?? l.filterTag),
          onSelected: (_) => _pickTag(context, ref, tags, tag),
        ),
    ];
    final timeEnergyChip = FilterChip(
      key: const Key('engage-filter-time-energy'),
      selected: filter.maxTimeMinutes != null || filter.energy != null,
      showCheckmark: false,
      avatar: const Icon(Icons.tune, size: 16),
      label: Text(
        _timeEnergySummary(l, filter),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onSelected: (_) => _showTimeEnergySheet(context),
    );
    if (isDesktop) {
      // A mouse wheel cannot scroll a sideways strip, and a pinned chip
      // would hide the ones under it: wrap so every chip stays reachable.
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              key: const Key('engage-filter-wrap'),
              spacing: 6,
              runSpacing: 6,
              children: contextChips,
            ),
            const SizedBox(height: 8),
            InlineTimeEnergy(filter: filter),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Keep enough space for both the control and several context chips.
          // Use the pane's width so a narrow editor sidebar stays scrollable.
          final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
          final pinTimeEnergy =
              constraints.maxWidth >=
              480 * textScale.clamp(1.0, double.infinity);
          return Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsetsDirectional.only(
                    start: 12,
                    end: pinTimeEnergy ? 0 : 12,
                  ),
                  child: Row(
                    spacing: 6,
                    children: [
                      ...contextChips,
                      if (!pinTimeEnergy) timeEnergyChip,
                    ],
                  ),
                ),
              ),
              if (pinTimeEnergy)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 6, end: 12),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth * .4,
                    ),
                    child: timeEnergyChip,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// "Time & energy" summary for the strip chip: the active choices, or the
/// generic label when neither is set.
String _timeEnergySummary(AppLocalizations l, EngageFilter filter) {
  final parts = [
    if (filter.maxTimeMinutes != null)
      _timeChips(l).firstWhere((t) => t.minutes == filter.maxTimeMinutes).label,
    if (filter.energy != null) _energyLabel(l, filter.energy!),
  ];
  return parts.isEmpty ? l.filterTimeEnergy : parts.join(' · ');
}

/// Time and energy filters, applied live; Done just closes the sheet.
Future<void> _showTimeEnergySheet(BuildContext context) =>
    showAdaptiveSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => const _TimeEnergySheet(),
    );

class _TimeEnergySheet extends ConsumerWidget {
  const _TimeEnergySheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final filter = ref.watch(engageFilterProvider);
    final controller = ref.read(engageFilterProvider.notifier);
    final headerStyle = Theme.of(context).textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w700,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            header: true,
            child: Text(l.timeEstimateSection, style: headerStyle),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in _timeChips(l))
                FilterChip(
                  selected: filter.maxTimeMinutes == t.minutes,
                  label: Text(t.label),
                  onSelected: (_) => controller.setMaxTime(t.minutes),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Semantics(
            header: true,
            child: Text(l.energySection, style: headerStyle),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final e in [null, ...Energy.values])
                FilterChip(
                  selected: filter.energy == e,
                  avatar: e == null
                      ? null
                      : Icon(switch (e) {
                          Energy.low => Icons.battery_2_bar,
                          Energy.medium => Icons.battery_4_bar,
                          Energy.high => Icons.battery_full,
                        }, size: 16),
                  label: Text(
                    e == null ? l.filterAnyEnergy : _energyLabel(l, e),
                  ),
                  onSelected: (_) => controller.setEnergy(e),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FilledButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l.done),
            ),
          ),
        ],
      ),
    );
  }
}

/// Single-choice tag filter: *Any tag* or one tag.
Future<void> _pickTag(
  BuildContext context,
  WidgetRef ref,
  List<Tag> tags,
  Tag? current,
) async {
  final picked = await showAdaptiveSheet<(String?,)>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext);
      final check = Icon(
        Icons.check,
        color: Theme.of(sheetContext).colorScheme.primary,
      );
      return ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: 8),
        children: [
          ListTile(
            leading: const Icon(Icons.clear_all),
            title: Text(l10n.filterAnyTag),
            trailing: current == null ? check : null,
            onTap: () => Navigator.pop(sheetContext, (null,)),
          ),
          for (final t in tags)
            ListTile(
              leading: Icon(tagIcon(t)),
              title: Text(t.name),
              trailing: current?.id == t.id ? check : null,
              onTap: () => Navigator.pop(sheetContext, (t.id,)),
            ),
        ],
      );
    },
  );
  if (picked == null) return;
  ref.read(engageFilterProvider.notifier).setTag(picked.$1);
}

/// Today (ADR 0007): the plan card (with any carry-over awaiting a decision)
/// until today is planned, the Calendar band, then the Items committed to today.
class _TodayView extends ConsumerWidget {
  const _TodayView({
    required this.scrollController,
    required this.onOpenItem,
    this.selectedItemId,
    this.readOnly = false,
    this.inWorkspace = false,
  });
  final WorkspaceScrollController scrollController;
  final ValueChanged<String> onOpenItem;
  final String? selectedItemId;
  final bool readOnly;
  final bool inWorkspace;

  void _complete(BuildContext context, WidgetRef ref, String id) {
    final route = ModalRoute.of(context);
    completeWithUndo(
      context,
      ref,
      id,
      onCompleted: (settled) {
        ref
            .read(reviewPromptSchedulerProvider)
            .schedule(
              ReviewMoment.todayFinished,
              settled: settled,
              isRelevant: () {
                if (!context.mounted ||
                    !(route?.isCurrent ?? false) ||
                    ref.read(effectiveDoViewProvider) != DoView.today ||
                    inWorkspace) {
                  return false;
                }
                final view = ref.read(todayViewProvider).valueOrNull;
                return ref.read(plannedTodayProvider) &&
                    view != null &&
                    view.doneToday >= 3 &&
                    view.focused.isEmpty &&
                    view.carriedOver.isEmpty &&
                    ref.read(engageCalendarBandProvider).isEmpty;
              },
            );
      },
    );
  }

  /// Desktop beside the sidebar: Next actions' flat day line (its free time
  /// as text: Today is not filtered by time), the plan entry as one bar,
  /// and the Calendar group and focused items as dense rows in a readable
  /// column.
  Widget _besideSidebar(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayViewProvider);
    final priorityMode = ref.watch(actionPriorityModeProvider);
    final band = ref.watch(engageCalendarBandProvider);
    final horizon = ref.watch(dayHorizonProvider);
    final minute = ref.watch(minuteClockProvider);
    final planned = ref.watch(plannedTodayProvider);
    final expanded = ref.watch(doCalendarGroupExpandedProvider);
    final scheme = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    void complete(String id) => _complete(context, ref, id);

    return LayoutBuilder(
      builder: (context, constraints) {
        final column = DoColumn.of(context, constraints.maxWidth);
        final lineWidth = column.content - doHeaderStart - doHeaderEnd;
        final rulerShown = DayLineHeader.rulerFits(horizon, lineWidth);
        final group = buildDueGroup(
          band,
          horizon,
          minute,
          rulerShown: rulerShown,
        );
        final calendarRows = group.items;
        final dueLabels = dueGroupLabels(
          group,
          minute,
          l,
          use24h: use24HourOf(context),
        );
        final inGroup = {for (final item in calendarRows) item.id};
        // The day line's open items the Due group does not list.
        final onLine = [
          if (rulerShown)
            for (final e in horizon.events)
              if (!e.done && !inGroup.contains(e.item.id)) e.item,
        ];
        final view = today.valueOrNull;
        // Carry-over only exists before the day is planned (Start my day
        // resolves it), so the bar carries it; should it remain once
        // planned, the bar stays so it is never hidden.
        final showPlanBar =
            !readOnly &&
            view != null &&
            (!planned || view.carriedOver.isNotEmpty);
        final list = today.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => ErrorView(
            error: e,
            stackTrace: st,
            onRetry: () => ref.invalidate(todayViewProvider),
          ),
          data: (view) {
            final focused = priorityMode == ActionPriorityMode.highestFirst
                ? highestPriorityFirst(view.focused)
                : view.focused;
            final qualifiers = taskAreaQualifiers(
              focused,
              ref.watch(projectsProvider).valueOrNull,
              ref.watch(areasProvider).valueOrNull,
              l,
            );
            final shownIds = [
              for (final item in onLine) item.id,
              if (expanded)
                for (final item in calendarRows) item.id,
              for (final item in focused) item.id,
            ];
            ItemListSelectionScope.maybeOf(context)?.publishRows(
              shownIds,
              // A new view or filter clears rows selected together.
              scope: 'today',
              // The day line's events are not rows.
              batchRows: shownIds.sublist(onLine.length),
              actions: {
                for (final item in [...onLine, ...calendarRows, ...focused])
                  item.id: ItemListRowActions(
                    complete: () => complete(item.id),
                    setDueDate: () => pickAndSetDueDate(context, ref, item),
                  ),
              },
            );
            if (selectedItemId != null) {
              scrollController.prepare(selectedItemId, shownIds);
            }
            final note = TextStyle(
              fontSize: 12.5,
              color: scheme.onSurfaceVariant,
            );
            if (calendarRows.isEmpty &&
                view.focused.isEmpty &&
                planned &&
                view.carriedOver.isEmpty &&
                view.doneToday == 0) {
              return EmptyState(
                icon: Icons.star_outline_rounded,
                title: l.todayEmptyTitle,
                message: l.todayEmptyMessage,
                action: readOnly
                    ? null
                    : OutlinedButton(
                        onPressed: () => context.push('/today/plan'),
                        child: Text(l.todayPlanAction),
                      ),
              );
            }
            final estimate = estimateTotalLabel(totalEstimate(focused), l);
            return WorkspaceListViewport(
              controller: scrollController,
              child: ItemRowLayout(
                detailsBelow: true,
                markUnsetEstimate: true,
                dueWidth: _dueColumnWidth(
                  context,
                  group,
                  dueLabels,
                  focused,
                  minute,
                  l,
                ),
                child: CustomScrollView(
                  key: const PageStorageKey('do-today'),
                  controller: scrollController,
                  slivers: [
                    if (calendarRows.isNotEmpty)
                      SliverPadding(
                        key: const ValueKey('do-calendar-group-rows'),
                        padding: column.listPadding(top: 2),
                        sliver: _CalendarGroupSliver(
                          group: group,
                          labels: dueLabels,
                          expanded: expanded,
                          now: minute,
                          selectedItemId: selectedItemId,
                          readOnly: readOnly,
                          onOpenItem: onOpenItem,
                          onComplete: complete,
                          itemKey: inWorkspace
                              ? scrollController.itemKey
                              : null,
                        ),
                      ),
                    SliverPadding(
                      padding: column.listPadding(bottom: 24),
                      sliver: SliverList.list(
                        children: [
                          if (focused.isNotEmpty) ...[
                            Semantics(
                              label: estimate?.spoken,
                              child: ItemListHeader(
                                key: const ValueKey('today-focus-header'),
                                label: l.todayFocusHeader,
                                detail: [
                                  '${focused.length}',
                                  ?estimate?.text,
                                ].join('  ·  '),
                              ),
                            ),
                            if (readOnly)
                              for (final item in focused)
                                ItemListTile(
                                  key: scrollController.itemKey(item.id),
                                  item: item,
                                  areaQualifier: qualifiers[item.id],
                                  showPriority:
                                      priorityMode !=
                                      ActionPriorityMode.disabled,
                                  highlighted: item.id == selectedItemId,
                                  onTap: item.id == selectedItemId
                                      ? null
                                      : () => onOpenItem(item.id),
                                )
                            else
                              _TodayFocusList(
                                dense: true,
                                items: focused,
                                qualifiers: qualifiers,
                                showPriority:
                                    priorityMode != ActionPriorityMode.disabled,
                                selectedItemId: selectedItemId,
                                onOpenItem: onOpenItem,
                                onComplete: complete,
                                itemKey: inWorkspace
                                    ? scrollController.itemKey
                                    : null,
                              ),
                          ],
                          if (view.focused.isEmpty && view.doneToday == 0)
                            Padding(
                              padding: const EdgeInsetsDirectional.fromSTEB(
                                10,
                                16,
                                10,
                                0,
                              ),
                              child: Text(l.todayEmptyMessage, style: note),
                            ),
                          if (view.doneToday > 0)
                            Padding(
                              padding: const EdgeInsetsDirectional.fromSTEB(
                                10,
                                14,
                                10,
                                0,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.task_alt,
                                    size: 16,
                                    color: scheme.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      l.todayDoneCount(view.doneToday),
                                      style: note,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
        return Column(
          children: [
            if (DayLineHeader.showsAnything(horizon, lineWidth, minute)) ...[
              column.box(
                DayLineHeader(
                  showFitButton: false,
                  onOpenItem: onOpenItem,
                  onComplete: readOnly ? null : complete,
                  selectedItemId: selectedItemId,
                ),
              ),
              const Divider(height: 1),
            ],
            if (showPlanBar) ...[
              column.box(TodayPlanBar(carryOverCount: view.carriedOver.length)),
              const Divider(height: 1),
            ],
            Expanded(child: list),
            if (!readOnly)
              ItemListStatusBar(
                keys: const [
                  ItemListKeyHint.move,
                  ItemListKeyHint.complete,
                  ItemListKeyHint.edit,
                ],
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (DesktopShellScope.isActive(context)) {
      return _besideSidebar(context, ref);
    }
    final today = ref.watch(todayViewProvider);
    final priorityMode = ref.watch(actionPriorityModeProvider);
    final band = ref.watch(engageCalendarBandProvider);
    final planned = ref.watch(plannedTodayProvider);
    final scheme = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);

    return today.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => ErrorView(
        error: e,
        stackTrace: st,
        onRetry: () => ref.invalidate(todayViewProvider),
      ),
      data: (view) {
        final focused = priorityMode == ActionPriorityMode.highestFirst
            ? highestPriorityFirst(view.focused)
            : view.focused;
        final qualifiers = taskAreaQualifiers(
          focused,
          ref.watch(projectsProvider).valueOrNull,
          ref.watch(areasProvider).valueOrNull,
          l,
        );
        final shownIds = [
          ...band.map((item) => item.id),
          ...focused.map((item) => item.id),
        ];
        final now = ref.watch(currentTimeProvider);
        ItemListSelectionScope.maybeOf(context)?.publishRows(
          shownIds,
          // A new view or filter clears rows selected together.
          scope: 'today',
          actions: {
            for (final item in band)
              if (!_overdue(item, now))
                item.id: ItemListRowActions(
                  complete: () => _complete(context, ref, item.id),
                  setDueDate: () => pickAndSetDueDate(context, ref, item),
                ),
            for (final item in focused)
              item.id: ItemListRowActions(
                complete: () => _complete(context, ref, item.id),
                setDueDate: () => pickAndSetDueDate(context, ref, item),
              ),
          },
        );
        if (selectedItemId != null) {
          scrollController.prepare(selectedItemId, shownIds);
        }
        // Desktop: the keys (Today rows have no move).
        Widget withStatusBar(Widget list) => ItemListTile.dense && !readOnly
            ? Column(
                children: [
                  Expanded(child: list),
                  ItemListStatusBar(
                    keys: const [
                      ItemListKeyHint.move,
                      ItemListKeyHint.complete,
                      ItemListKeyHint.edit,
                    ],
                  ),
                ],
              )
            : list;
        // Carry-over only exists before the day is planned (Start my day
        // resolves it), so the card carries it. Should it ever exist while
        // planned, the card comes back so it is never hidden.
        final showPlanCard =
            !inWorkspace && (!planned || view.carriedOver.isNotEmpty);
        final nothing = band.isEmpty && view.focused.isEmpty;
        if (nothing &&
            planned &&
            view.carriedOver.isEmpty &&
            view.doneToday == 0) {
          return withStatusBar(
            EmptyState(
              icon: Icons.star_outline_rounded,
              title: l.todayEmptyTitle,
              message: l.todayEmptyMessage,
              action: inWorkspace
                  ? null
                  : OutlinedButton(
                      onPressed: () => context.push('/today/plan'),
                      child: Text(l.todayPlanAction),
                    ),
            ),
          );
        }
        return withStatusBar(
          WorkspaceListViewport(
            controller: scrollController,
            child: ListView(
              key: const PageStorageKey('do-today'),
              controller: scrollController,
              padding: EdgeInsets.fromLTRB(16, 12, 16, fabClearance(context)),
              children: [
                if (showPlanCard) ...[
                  _PlanCard(carryOverCount: view.carriedOver.length),
                  const SizedBox(height: 12),
                ],
                if (band.isNotEmpty) ...[
                  _HardLandscapeBand(
                    items: band,
                    onComplete: (id) => _complete(context, ref, id),
                    onOpenItem: onOpenItem,
                    selectedItemId: selectedItemId,
                    readOnly: readOnly,
                    inWorkspace: inWorkspace,
                    scrollController: scrollController,
                  ),
                  const SizedBox(height: 20),
                ],
                if (view.focused.isNotEmpty) ...[
                  Semantics(
                    header: true,
                    child: Text(
                      l.todayFocusHeader,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  if (estimateTotalLabel(totalEstimate(view.focused), l)
                      case final estimate?)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Semantics(
                        label: estimate.spoken,
                        excludeSemantics: true,
                        child: Text(
                          estimate.text,
                          key: const ValueKey('today-estimate-total'),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  if (readOnly)
                    for (final item in focused) ...[
                      ItemCard(
                        key: scrollController.itemKey(item.id),
                        item: item,
                        areaQualifier: qualifiers[item.id],
                        showPriority:
                            priorityMode != ActionPriorityMode.disabled,
                        highlighted: item.id == selectedItemId,
                        onTap: item.id == selectedItemId
                            ? null
                            : () => onOpenItem(item.id),
                      ),
                      const SizedBox(height: 8),
                    ]
                  else
                    _TodayFocusList(
                      items: focused,
                      qualifiers: qualifiers,
                      showPriority: priorityMode != ActionPriorityMode.disabled,
                      selectedItemId: selectedItemId,
                      onOpenItem: onOpenItem,
                      onComplete: (id) => _complete(context, ref, id),
                      itemKey: inWorkspace ? scrollController.itemKey : null,
                    ),
                ],
                if (!showPlanCard &&
                    view.focused.isEmpty &&
                    view.doneToday == 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      l.todayEmptyMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ),
                if (view.doneToday > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.task_alt, size: 18, color: scheme.primary),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            l.todayDoneCount(view.doneToday),
                            style: TextStyle(color: scheme.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Today's focused Items, in an order the user sets by dragging (ADR 0021).
/// Dragging while Highest priority first is on turns that sort off, so the
/// order the user made is the order that shows, here and on the widget.
class _TodayFocusList extends ConsumerStatefulWidget {
  const _TodayFocusList({
    required this.items,
    required this.qualifiers,
    required this.showPriority,
    required this.onOpenItem,
    required this.onComplete,
    this.selectedItemId,
    this.itemKey,
    this.dense = false,
  });
  final List<Item> items;
  final Map<String, String> qualifiers;
  final bool showPriority;
  final ValueChanged<String> onOpenItem;
  final ValueChanged<String> onComplete;
  final String? selectedItemId;

  /// Desktop beside the sidebar: dense rows with a slim drag handle, in
  /// place of cards.
  final bool dense;

  /// Beside an open Item: the key that keeps a row revealable.
  final Key Function(String id)? itemKey;

  @override
  ConsumerState<_TodayFocusList> createState() => _TodayFocusListState();
}

class _TodayFocusListState extends ConsumerState<_TodayFocusList> {
  /// The order just dragged, shown until the saved order reaches the
  /// stream so the dropped row does not jump back for a frame.
  List<String>? _pendingIds;

  @override
  void didUpdateWidget(_TodayFocusList oldWidget) {
    super.didUpdateWidget(oldWidget);
    final pending = _pendingIds;
    if (pending == null) return;
    final liveIds = [for (final i in widget.items) i.id];
    // Drop the override once the write has landed, or once Today itself
    // changed (a star, a completion), so it never masks a later change.
    if (listEquals(liveIds, pending) ||
        !setEquals(liveIds.toSet(), pending.toSet())) {
      _pendingIds = null;
    }
  }

  Future<void> _onReorder(List<Item> shown, int oldIndex, int newIndex) async {
    if (oldIndex == newIndex) return;
    final ids = reorderedActionIds(
      [for (final i in shown) i.id],
      oldIndex,
      newIndex,
    );
    setState(() => _pendingIds = ids);
    final priority = ref.read(actionPriorityModeProvider.notifier);
    final sortedByPriority =
        ref.read(actionPriorityModeProvider) == ActionPriorityMode.highestFirst;
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context).todayReorderPriorityOff;
    final setFocus = ref.read(setTodayFocusProvider);
    // The new order is part of each row. Beside the desktop inspector, the
    // open one goes through its editor so the draft cannot undo the move.
    final open = ItemListSelectionScope.maybeOf(context)?.selectedId;
    await runItemListAction(
      context,
      ref,
      open != null && ids.contains(open) ? open : '',
      (_) => setFocus.reorder(ids),
    );
    if (sortedByPriority) {
      await priority.set(ActionPriorityMode.usualOrder);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Widget _denseList(
    List<Item> items,
    bool draggable,
    AppLocalizations l,
    ColorScheme scheme,
  ) => ReorderableListView(
    key: const Key('today-focus-list'),
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    buildDefaultDragHandles: false,
    onReorderItem: (oldIndex, newIndex) =>
        _onReorder(items, oldIndex, newIndex),
    children: [
      for (final (index, item) in items.indexed)
        Row(
          key: ValueKey('today-row-${item.id}'),
          // Beside the title, also with a checklist open below it.
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _keyed(
                item.id,
                ItemListTile(
                  key: ValueKey('today-${item.id}'),
                  item: item,
                  areaQualifier: widget.qualifiers[item.id],
                  showPriority: widget.showPriority,
                  highlighted: item.id == widget.selectedItemId,
                  onTap: item.id == widget.selectedItemId
                      ? null
                      : () => widget.onOpenItem(item.id),
                  onComplete: () => widget.onComplete(item.id),
                  onToggleFocus: () => toggleTodayFocus(context, ref, item),
                ),
              ),
            ),
            if (draggable)
              ReorderableDragStartListener(
                index: index,
                child: MouseRegion(
                  cursor: SystemMouseCursors.grab,
                  child: Semantics(
                    label: l.reorderHandle,
                    child: SizedBox(
                      key: ValueKey('today-drag-${item.id}'),
                      width: 22,
                      height: itemRowHeight,
                      child: Icon(
                        Icons.drag_indicator,
                        size: 16,
                        color: scheme.outline,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
    ],
  );

  Widget _keyed(String id, Widget card) => switch (widget.itemKey) {
    final key? => KeyedSubtree(key: key(id), child: card),
    null => card,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final items = applyManualOrder(widget.items, _pendingIds);
    final draggable = items.length > 1;
    if (widget.dense) return _denseList(items, draggable, l, scheme);
    return ReorderableListView(
      key: const Key('today-focus-list'),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      onReorderItem: (oldIndex, newIndex) =>
          _onReorder(items, oldIndex, newIndex),
      children: [
        for (final (index, item) in items.indexed)
          Padding(
            key: ValueKey('today-row-${item.id}'),
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: _keyed(
                    item.id,
                    ItemCard(
                      key: ValueKey('today-${item.id}'),
                      item: item,
                      areaQualifier: widget.qualifiers[item.id],
                      showPriority: widget.showPriority,
                      highlighted: item.id == widget.selectedItemId,
                      onTap: item.id == widget.selectedItemId
                          ? null
                          : () => widget.onOpenItem(item.id),
                      onComplete: () => widget.onComplete(item.id),
                      onToggleFocus: () => toggleTodayFocus(context, ref, item),
                    ),
                  ),
                ),
                if (draggable)
                  ReorderableDragStartListener(
                    index: index,
                    child: Semantics(
                      label: l.reorderHandle,
                      child: SizedBox(
                        key: ValueKey('today-drag-${item.id}'),
                        width: kMinInteractiveDimension,
                        height: kMinInteractiveDimension,
                        child: Icon(
                          Icons.drag_handle,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Invites the short daily plan until one is finished today, and says how
/// many carried-over Items wait for a keep-or-clear decision there.
class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.carryOverCount});

  /// Items focused on an earlier day that still need a keep-or-clear
  /// decision; 0 hides the line.
  final int carryOverCount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    return Card(
      margin: EdgeInsets.zero,
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.todayPlanCardTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l.todayPlanCardBody,
              style: TextStyle(color: scheme.onPrimaryContainer),
            ),
            if (carryOverCount > 0) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.history,
                    size: 18,
                    color: scheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l.todayCarryOverLine(carryOverCount),
                      style: TextStyle(color: scheme.onPrimaryContainer),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton(
                onPressed: () => context.push('/today/plan'),
                child: Text(l.todayPlanAction),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
