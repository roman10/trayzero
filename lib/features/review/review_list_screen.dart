import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../application/providers.dart';
import '../../core/platform_capabilities.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/complete_with_undo.dart';
import '../common/delete_with_undo.dart';
import '../common/empty_state.dart';
import '../common/focus_star.dart';
import '../common/item_list_batch_panel.dart';
import '../common/item_list_keys.dart';
import '../common/item_list_selection.dart';
import '../common/item_list_status_bar.dart';
import '../common/item_list_tile.dart';
import '../common/localized_entity_labels.dart';
import '../common/pick_due_date.dart';
import '../common/redecide_actions.dart';
import '../common/workspace_scroll_controller.dart';
import '../projects/project_picker.dart';
import '../shell/desktop_toolbar.dart' show ShellAppBar;
import 'someday_sections.dart';

/// The Review lists that have their own page on desktop, where the sidebar
/// lists the whole system. Phones and tablets keep them as Review buckets.
enum ReviewList { calendar, waiting, someday }

/// The list's location, also the `workspace` of an Item opened from it.
String reviewListPath(ReviewList list) => '/${list.name}';

/// Where phones and tablets open the Someday / Maybe list from Review: a
/// page inside the shell, so the navigation stays (ADR 0025). [section]
/// scrolls to that Someday section.
String somedayReviewPath({String? section}) => Uri(
  path: '/review/someday',
  queryParameters: section == null ? null : {'section': section},
).toString();

/// One Review list as a page: the same Items and row actions as its bucket on
/// the Review screen. With [onOpenItem] it is the list beside an open Item
/// (see `ItemWorkspace`): beside the desktop inspector its rows keep their
/// actions (see `ItemListSelection`); anywhere else they only select.
///
/// Someday / Maybe shows its sections as collapsible headings once it has
/// some (ADR 0025): the items in no section first, then each section. On a
/// phone its page also selects items to move them to a section.
class ReviewListScreen extends ConsumerStatefulWidget {
  const ReviewListScreen({
    required this.list,
    this.onOpenItem,
    this.selectedItemId,
    this.initialScrollOffset = 0,
    this.initialSection,
    super.key,
  });

  final ReviewList list;
  final ValueChanged<String>? onOpenItem;
  final String? selectedItemId;
  final double initialScrollOffset;

  /// The Someday section to show first, opened from its Review bucket row.
  final String? initialSection;

  @override
  ConsumerState<ReviewListScreen> createState() => _ReviewListScreenState();
}

class _ReviewListScreenState extends ConsumerState<ReviewListScreen> {
  late final _scroll = WorkspaceScrollController(
    initialScrollOffset: widget.initialScrollOffset,
  );

  /// The desktop list's own selection while no item is open; beside an open
  /// item the workspace's is found through [ItemListSelectionScope].
  late final ItemListSelection? _ownSelection =
      isDesktop && widget.onOpenItem == null
      ? ItemListSelection(
          list: widget.list.name,
          onOpen: (id) async => _open(id),
        )
      : null;

  /// Beside an open Item without the inspector's selection: rows only
  /// select, so no row action can fight the editor's draft.
  bool _readOnly(BuildContext context) =>
      widget.onOpenItem != null &&
      ItemListSelectionScope.maybeOf(context) == null;

  /// The items picked to move to a section (phones and tablets), or null
  /// while not picking. Desktop selects through [ItemListSelection].
  Set<String>? _picked;
  LocalHistoryEntry? _pickingHistory;

  /// Each Someday section heading, to scroll [ReviewListScreen.initialSection]
  /// into view.
  final _headingKeys = <String, GlobalKey>{};

  @override
  void initState() {
    super.initState();
    final section = widget.initialSection;
    if (section != null) {
      ref.read(somedayCollapsedSectionsProvider.notifier).expand(section);
      _revealSection(section, attempts: 30);
    }
  }

  /// Scrolls to the heading of [section] once the list has built it. The
  /// sections may still be loading on the first frames, and the list builds
  /// rows as they scroll into view, so it pages down until the heading is
  /// built.
  void _revealSection(String section, {required int attempts}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final heading = _headingKeys[section]?.currentContext;
      if (heading != null) {
        Scrollable.ensureVisible(heading);
        return;
      }
      if (attempts <= 1) return;
      final loaded =
          ref.read(somedaySectionsProvider).valueOrNull?.containsKey(section) ??
          false;
      if (loaded && _scroll.hasClients) {
        final position = _scroll.position;
        if (position.pixels >= position.maxScrollExtent) return;
        _scroll.jumpTo(
          (position.pixels + position.viewportDimension).clamp(
            0,
            position.maxScrollExtent,
          ),
        );
      }
      _revealSection(section, attempts: attempts - 1);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _ownSelection?.dispose();
    super.dispose();
  }

  void _startPicking([String? first]) {
    // Picking is a back step, closed by Back or the bar's close button.
    final entry = LocalHistoryEntry(
      onRemove: () {
        _pickingHistory = null;
        if (mounted) setState(() => _picked = null);
      },
    );
    ModalRoute.of(context)!.addLocalHistoryEntry(entry);
    _pickingHistory = entry;
    setState(() => _picked = {?first});
  }

  void _togglePicked(String id) {
    final picked = _picked;
    if (picked == null) return _startPicking(id);
    setState(() {
      if (!picked.remove(id)) picked.add(id);
    });
  }

  /// Moves [ids] to a Someday section, with Undo; picking ends once moved.
  void _moveToSection(List<String> ids, {String? current}) {
    final l = AppLocalizations.of(context);
    final title = ids.length == 1
        ? ref
              .read(somedayProvider)
              .valueOrNull
              ?.where((item) => item.id == ids.single)
              .firstOrNull
              ?.title
        : null;
    moveToSomedaySection(
      context,
      ref,
      ids,
      subtitle: title ?? l.selectionCountTitle(ids.length),
      current: current,
      onMoved: () => _pickingHistory?.remove(),
    );
  }

  void _open(String id) {
    final select = widget.onOpenItem;
    if (select != null) {
      select(id);
      return;
    }
    context.push(
      Uri(
        path: '/item/$id',
        queryParameters: {'workspace': widget.list.name},
      ).toString(),
      extra: _scroll.hasClients ? _scroll.offset : 0.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final gtd = context.gtd;
    final (title, icon, color, emptyMessage) = switch (widget.list) {
      ReviewList.calendar => (
        l.calendar,
        Icons.event_outlined,
        gtd.calendar,
        l.calendarEmpty,
      ),
      ReviewList.waiting => (
        l.waitingFor,
        Icons.hourglass_top_outlined,
        gtd.waiting,
        l.waitingForEmpty,
      ),
      ReviewList.someday => (
        l.somedayMaybe,
        Icons.cloud_outlined,
        gtd.someday,
        l.somedayEmpty,
      ),
    };
    // Calendar puts past-due Items first, as the Review screen does: each
    // needs a new decision before the rest of the hard landscape.
    final pastDue = widget.list == ReviewList.calendar
        ? ref.watch(pastDueItemsProvider)
        : const <Item>[];
    final items = switch (widget.list) {
      ReviewList.calendar => ref.watch(calendarItemsProvider),
      ReviewList.waiting =>
        ref.watch(waitingForProvider).valueOrNull ?? const <Item>[],
      ReviewList.someday =>
        ref.watch(somedayProvider).valueOrNull ?? const <Item>[],
    };
    final qualifiers = taskAreaQualifiers(
      [...pastDue, ...items],
      ref.watch(projectsProvider).valueOrNull,
      ref.watch(areasProvider).valueOrNull,
      l,
    );
    final readOnly = _readOnly(context);
    final dense = ItemListTile.dense;
    final selection = ItemListSelectionScope.maybeOf(context) ?? _ownSelection;
    // Someday's sections (ADR 0025): none, and the list is as it always was.
    final sections = widget.list == ReviewList.someday
        ? ref.watch(somedaySectionsProvider).valueOrNull ?? const {}
        : const <String, String>{};
    final filings = sections.isEmpty
        ? const <String, String>{}
        : ref.watch(somedayFilingsProvider).valueOrNull ?? const {};
    final collapsed = sections.isEmpty
        ? const <String>{}
        : ref.watch(somedayCollapsedSectionsProvider);
    final unsectioned = <Item>[];
    final bySection = {for (final id in sections.keys) id: <Item>[]};
    for (final item in items) {
      (bySection[filings[item.id]] ?? unsectioned).add(item);
    }
    final grouped = sections.isNotEmpty;
    // Rows in collapsed sections are out of view: J and K pass them by.
    final shown = grouped
        ? [
            ...unsectioned,
            for (final MapEntry(key: id, value: rows) in bySection.entries)
              if (!collapsed.contains(id)) ...rows,
          ]
        : items;
    final ids = [
      for (final item in [...pastDue, ...shown]) item.id,
    ];
    final total = pastDue.length + items.length;
    final picked = dense || !grouped ? null : _picked;
    // Past-due Calendar items need a new decision, not a key.
    final pastDueIds = {for (final item in pastDue) item.id};
    selection?.publishRows(
      ids,
      actions: {
        for (final item in [...pastDue, ...items])
          if (!pastDueIds.contains(item.id))
            item.id: ItemListRowActions(
              complete: () => completeWithUndo(context, ref, item.id),
              moveToProject: () => pickAndMoveToProject(context, ref, item),
              setDueDate: () => pickAndSetDueDate(context, ref, item),
            ),
      },
      moveToSection: grouped && !readOnly
          ? (ids) => _moveToSection(
              ids,
              current: ids.length == 1 ? filings[ids.single] ?? '' : null,
            )
          : null,
    );
    // Beside an open Item, keep the open row in view as it changes.
    final inWorkspace = widget.onOpenItem != null;
    if (inWorkspace) _scroll.prepare(widget.selectedItemId, ids);
    final secondary = switch (widget.list) {
      ReviewList.calendar => ItemRowSecondary.when,
      ReviewList.waiting => ItemRowSecondary.waitingOn,
      ReviewList.someday => ItemRowSecondary.project,
    };

    Widget row(Item item, {bool redecide = false}) {
      final highlighted = widget.selectedItemId == item.id;
      final Widget card = ItemListTile(
        item: item,
        areaQualifier: qualifiers[item.id],
        highlighted: highlighted,
        secondary: secondary,
        selectionMode: picked != null,
        selected: picked?.contains(item.id) ?? false,
        onToggleSelected: () => _togglePicked(item.id),
        onStartSelection: grouped && !dense && !readOnly
            ? () => _togglePicked(item.id)
            : null,
        // The desktop row's menu, as S does (see ItemListKeys).
        actions: [
          if (grouped && dense && !readOnly)
            (
              label: l.somedayMoveToSectionAction,
              onSelected: () =>
                  _moveToSection([item.id], current: filings[item.id] ?? ''),
            ),
        ],
        onTap: highlighted ? null : () => _open(item.id),
        onComplete: readOnly || redecide
            ? null
            : () => completeWithUndo(context, ref, item.id),
        onDelete: readOnly || redecide
            ? null
            : () => deleteWithUndo(context, ref, item.id),
        // The desktop row's menu, as M does (see ItemListKeys).
        onMoveToProject: readOnly || redecide || !dense
            ? null
            : () => pickAndMoveToProject(context, ref, item),
        onToggleFocus: readOnly || redecide
            ? null
            : () => toggleTodayFocus(context, ref, item),
      );
      final Widget tile = !redecide || readOnly
          ? grouped && !dense && !readOnly && picked == null
                // A long press starts picking items to move, as in the Inbox.
                ? GestureDetector(
                    onLongPress: () => _togglePicked(item.id),
                    child: card,
                  )
                : card
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                card,
                Padding(
                  // Under the row's title, past its completion circle.
                  padding: EdgeInsetsDirectional.only(start: dense ? 30 : 0),
                  child: ReDecideActions(
                    item: item,
                    areaQualifier: qualifiers[item.id],
                  ),
                ),
              ],
            );
      return inWorkspace
          ? KeyedSubtree(key: _scroll.itemKey(item.id), child: tile)
          : tile;
    }

    Widget heading(String text, String detail, Color color) => dense
        ? ItemListHeader(label: text, detail: detail, color: color)
        : _Heading(text: text, detail: detail, color: color);
    final gap = SizedBox(height: ItemListTile.gap);

    // Built lazily: a long list (hundreds of Someday items) must not build
    // every row up front. Each entry builds its widget on demand.
    final entries = <Widget Function()>[
      if (pastDue.isNotEmpty) ...[
        () => heading(
          l.needsReDecision,
          l.pastDueCount(pastDue.length),
          Theme.of(context).colorScheme.error,
        ),
        for (final item in pastDue) ...[
          () => row(item, redecide: true),
          () => gap,
        ],
        if (items.isNotEmpty)
          () => heading(
            l.calendarTodayAndUpcoming,
            l.bucketCount(items.length),
            color,
          ),
      ],
      if (!grouped)
        for (final item in items) ...[() => row(item), () => gap]
      else ...[
        for (final item in unsectioned) ...[() => row(item), () => gap],
        for (final MapEntry(key: id, value: name) in sections.entries) ...[
          () => SomedaySectionHeading(
            key: _headingKeys.putIfAbsent(id, GlobalKey.new),
            id: id,
            name: name,
            count: bySection[id]!.length,
            collapsed: collapsed.contains(id),
            dense: dense,
            readOnly: readOnly || picked != null,
          ),
          if (!collapsed.contains(id))
            for (final item in bySection[id]!) ...[() => row(item), () => gap],
        ],
      ],
    ];

    // A list with sections shows them even with nothing in them.
    Widget body = pastDue.isEmpty && items.isEmpty && !grouped
        ? EmptyState(icon: icon, title: title, message: emptyMessage)
        : WorkspaceListViewport(
            controller: _scroll,
            child: ListView.builder(
              controller: _scroll,
              padding: dense
                  ? const EdgeInsets.fromLTRB(8, 4, 8, 24)
                  : const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: entries.length,
              itemBuilder: (context, i) => entries[i](),
            ),
          );
    if (dense && !readOnly) {
      body = Column(
        children: [
          Expanded(child: body),
          ItemListStatusBar(
            summary: l.bucketCount(total),
            keys: const [
              ItemListKeyHint.move,
              ItemListKeyHint.complete,
              ItemListKeyHint.edit,
              ItemListKeyHint.moveToProject,
              ItemListKeyHint.moveToSection,
            ],
          ),
        ],
      );
    }
    if (_ownSelection case final own?) {
      // The rows find the selection to select several together; their
      // actions beside the list.
      body = ItemListSelectionScope(
        selection: own,
        child: ItemListKeys(
          selection: own,
          child: ItemListBatchPane(selection: own, child: body),
        ),
      );
    }

    final someday = widget.list == ReviewList.someday;
    final ownPage = widget.onOpenItem == null;
    final allPicked =
        picked != null && picked.isNotEmpty && picked.length == items.length;
    return PopScope(
      canPop: picked == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _pickingHistory?.remove();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: picked == null
              ? null
              : IconButton(
                  tooltip: l.cancel,
                  icon: const Icon(Icons.close),
                  onPressed: () => _pickingHistory?.remove(),
                ),
          title: Text(
            picked == null ? title : l.selectionCountTitle(picked.length),
          ),
          automaticallyImplyLeading: ownPage,
          actions: [
            if (picked != null) ...[
              TextButton(
                onPressed: () => setState(
                  () => _picked = allPicked
                      ? <String>{}
                      : {for (final item in items) item.id},
                ),
                child: Text(allPicked ? l.selectNone : l.selectAll),
              ),
              IconButton(
                key: const Key('someday-move-to-section'),
                tooltip: l.somedayMoveToSection,
                icon: const Icon(Icons.drive_file_move_outlined),
                onPressed: picked.isEmpty
                    ? null
                    : () => _moveToSection([
                        for (final item in items)
                          if (picked.contains(item.id)) item.id,
                      ]),
              ),
            ] else if (someday && ownPage) ...[
              if (grouped && !dense && items.isNotEmpty)
                TextButton(onPressed: _startPicking, child: Text(l.select)),
              if (dense)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 4),
                  child: TextButton.icon(
                    key: const Key('someday-new-section'),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      textStyle: const TextStyle(fontSize: 13),
                      side: BorderSide(
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
                    ),
                    icon: const Icon(
                      Icons.create_new_folder_outlined,
                      size: 16,
                    ),
                    label: Text(l.referenceNewSection),
                    onPressed: () => createSomedaySection(context, ref),
                  ),
                )
              else
                IconButton(
                  key: const Key('someday-new-section'),
                  tooltip: l.referenceNewSection,
                  icon: const Icon(Icons.create_new_folder_outlined),
                  onPressed: () => createSomedaySection(context, ref),
                ),
            ],
          ],
        ).inShell(context),
        body: body,
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({
    required this.text,
    required this.detail,
    required this.color,
  });

  final String text;
  final String detail;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
      child: Semantics(
        header: true,
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: text,
                style: TextStyle(color: color, fontWeight: FontWeight.w600),
              ),
              const TextSpan(text: '  '),
              TextSpan(
                text: detail,
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
          style: theme.textTheme.titleSmall,
        ),
      ),
    );
  }
}
