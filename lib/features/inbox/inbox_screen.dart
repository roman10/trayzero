import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:go_router/go_router.dart';

import '../../application/backup_prompt.dart';
import '../../application/providers.dart';
import '../../core/platform_capabilities.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../capture/capture_sheet.dart';
import '../common/added_by_filter.dart';
import '../common/added_by_filter_bar.dart';
import '../common/complete_with_undo.dart';
import '../common/delete_with_undo.dart';
import '../common/empty_state.dart';
import '../common/error_view.dart';
import '../common/fab_clearance.dart';
import '../common/item_list_tile.dart';
import '../common/list_entrance.dart';
import '../common/localized_entity_labels.dart';
import '../common/keyboard_shortcut_actions.dart';
import '../common/workspace_scroll_controller.dart';
import '../process/clarify_one_screen.dart' show hasClarifyOneScreenRoom;
import '../process/process_inbox_screen.dart';
import '../settings/backup_prompt_card.dart';
import '../shell/desktop_toolbar.dart' show DesktopShellScope;
import 'inbox_filter_bar.dart';
import 'inbox_filter_controller.dart';
import 'inbox_selection.dart';
import '../common/item_selection.dart';

class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({
    this.onOpenItem,
    this.selectedItemId,
    this.initialScrollOffset = 0,
    super.key,
  });

  final ValueChanged<String>? onOpenItem;
  final String? selectedItemId;
  final double initialScrollOffset;

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  final _selection = ItemSelection();
  late final _scroll = WorkspaceScrollController(
    initialScrollOffset: widget.initialScrollOffset,
  );

  bool get _readOnly => widget.onOpenItem != null;
  late final bool _animateEntrance = !_readOnly && ListEntrance.claim('inbox');

  Widget _entrance(Widget scrollView) =>
      _animateEntrance ? AnimationLimiter(child: scrollView) : scrollView;

  @override
  void initState() {
    super.initState();
    _selection.addListener(_selectionChanged);
  }

  @override
  void dispose() {
    _selection
      ..removeListener(_selectionChanged)
      ..dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _selectionChanged() => setState(() {});

  void _openItem(String id) {
    final select = widget.onOpenItem;
    if (select != null) {
      select(id);
      return;
    }
    context.push(
      Uri(
        path: '/item/$id',
        queryParameters: {'workspace': 'inbox'},
      ).toString(),
      extra: _scroll.hasClients ? _scroll.offset : 0.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    // On desktop, beside the sidebar, the Inbox is where its items are
    // clarified: the list beside one-screen Clarify, when the page has room
    // for both. Otherwise it is the list, and Clarify a page of its own.
    if (_readOnly || !isDesktop) return _buildList(context);
    return LayoutBuilder(
      builder: (context, constraints) =>
          DesktopShellScope.isActive(context) &&
              hasClarifyOneScreenRoom(context, constraints)
          ? ProcessInboxScreen(inboxPage: true, selection: _selection)
          : _buildList(context),
    );
  }

  Widget _buildList(BuildContext context) {
    final view = ref.watch(inboxViewProvider);
    final list = view.valueOrNull?.items ?? const <Item>[];
    final showBackupPrompt =
        !_readOnly && ref.watch(backupPromptVisibleProvider);
    final selecting = _selection.active;
    return PopScope(
      // Back leaves selection first, rather than the app.
      canPop: !selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _selection.exit();
      },
      child: Scaffold(
        appBar: inboxAppBar(
          context,
          ref,
          selection: _selection,
          items: list,
          implyLeading: !_readOnly,
          showActions: !_readOnly,
        ),
        floatingActionButton: selecting || _readOnly
            ? null
            : CaptureShortcutButton(
                heroTag: 'inbox-fab',
                onPressed: () => showCaptureSheet(context),
                extended: true,
              ),
        bottomNavigationBar: selecting
            ? InboxSelectionActionBar(selection: _selection, items: list)
            : null,
        body: SafeArea(
          top: false,
          child: WorkspaceListViewport(
            controller: _scroll,
            child: _entrance(
              CustomScrollView(
                controller: _scroll,
                slivers: [
                  if (!selecting && showBackupPrompt)
                    const SliverToBoxAdapter(child: BackupPromptCard()),
                  ..._buildRows(context, view),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildRows(BuildContext context, AsyncValue<InboxView> view) {
    final l10n = AppLocalizations.of(context);
    return view.when(
      loading: () => const [
        SliverFillRemaining(child: Center(child: CircularProgressIndicator())),
      ],
      error: (e, st) => [
        SliverFillRemaining(
          child: ErrorView(
            error: e,
            stackTrace: st,
            onRetry: () => ref.invalidate(inboxItemsProvider),
          ),
        ),
      ],
      data: (view) {
        final list = view.items;
        if (_readOnly) {
          _scroll.prepare(
            widget.selectedItemId,
            list.map((item) => item.id).toList(),
          );
        }
        _selection.retain(list);
        final selecting = _selection.active;
        final filterBar = SliverToBoxAdapter(
          child: InboxFilterBar(selection: _readOnly ? null : _selection),
        );
        // Clarify takes the whole Inbox, whatever this page filters.
        final header = [
          if (!selecting && !_readOnly) ...[
            SliverToBoxAdapter(child: _ProcessHeader(count: view.total)),
            const SliverToBoxAdapter(child: Divider(height: 1)),
          ],
          filterBar,
        ];
        if (list.isEmpty && view.total > 0) {
          return [
            ...header,
            SliverToBoxAdapter(
              child: AddedByNoMatches(
                filter: view.filter,
                total: view.total,
                onShowAll: () => ref
                    .read(inboxAddedByFilterProvider.notifier)
                    .set(AddedByFilter.anyone),
              ),
            ),
          ];
        }
        if (list.isEmpty) {
          return [
            SliverFillRemaining(
              child: EmptyState(
                icon: Icons.inbox_outlined,
                title: l10n.inboxEmptyTitle,
                message: isDesktop
                    ? l10n.inboxEmptyMessageDesktop
                    : l10n.inboxEmptyMessage,
                action: _readOnly
                    ? null
                    : FilledButton.icon(
                        onPressed: () => showCaptureSheet(context),
                        icon: const Icon(Icons.add),
                        label: Text(l10n.inboxEmptyAction),
                      ),
              ),
            ),
          ];
        }
        final qualifiers = taskAreaQualifiers(
          list,
          ref.watch(projectsProvider).valueOrNull,
          ref.watch(areasProvider).valueOrNull,
          l10n,
        );
        final dense = ItemListTile.dense;
        final dueColumn = list.any((item) => item.dueAt != null);
        // Keep the prompt, Process action and items in one scroll viewport:
        // pinned headers can consume the whole window at large text sizes.
        return [
          ...header,
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              dense ? 8 : 16,
              dense ? 6 : 12,
              dense ? 8 : 16,
              _readOnly ? 16 : fabClearance(context),
            ),
            sliver: SliverList.separated(
              itemCount: list.length,
              separatorBuilder: (_, _) => SizedBox(height: ItemListTile.gap),
              itemBuilder: (context, i) {
                final item = list[i];
                final highlighted = widget.selectedItemId == item.id;
                final row = GestureDetector(
                  onLongPress: selecting || _readOnly
                      ? null
                      : () => _selection.enter(item.id),
                  child: ItemListTile(
                    key: _readOnly ? _scroll.itemKey(item.id) : null,
                    item: item,
                    areaQualifier: qualifiers[item.id],
                    dueColumn: dueColumn,
                    highlighted: highlighted,
                    selectionMode: selecting,
                    selected: _selection.contains(item.id),
                    onToggleSelected: () => _selection.toggle(item.id),
                    onStartSelection: _readOnly
                        ? null
                        : () => _selection.enter(item.id),
                    onTap: highlighted ? null : () => _openItem(item.id),
                    // For things already done before triage:
                    // completes in place, no clarify pass.
                    onComplete: _readOnly
                        ? null
                        : () => completeWithUndo(context, ref, item.id),
                    onDelete: _readOnly
                        ? null
                        : () => deleteWithUndo(context, ref, item.id),
                  ),
                );
                if (!_animateEntrance) return row;
                return AnimationConfiguration.staggeredList(
                  position: i.clamp(0, ListEntrance.maxStaggerPosition),
                  duration: const Duration(milliseconds: 250),
                  child: SlideAnimation(
                    verticalOffset: 20,
                    child: FadeInAnimation(child: row),
                  ),
                );
              },
            ),
          ),
        ];
      },
    );
  }
}

class _ProcessHeader extends StatelessWidget {
  const _ProcessHeader({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Material(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.push('/process'),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(10),
                  child: Icon(Icons.bolt, color: scheme.onPrimary, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.processInbox,
                        style: TextStyle(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        l10n.inboxItemsToClarify(count),
                        style: TextStyle(
                          color: scheme.onPrimaryContainer.withValues(
                            alpha: 0.75,
                          ),
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: scheme.onPrimaryContainer,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
