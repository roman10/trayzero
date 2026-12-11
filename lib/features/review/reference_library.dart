import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/providers.dart';
import '../../core/platform_capabilities.dart';
import '../../core/search_text.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/desktop_menu.dart';
import '../common/empty_state.dart';
import '../common/item_list_keys.dart';
import '../common/item_list_selection.dart';
import '../common/item_list_status_bar.dart';
import '../common/item_list_tile.dart';
import '../common/notes_text.dart';
import '../common/reference_section_picker.dart';
import '../common/section_name_dialog.dart';
import '../common/workspace_scroll_controller.dart';
import '../shell/desktop_toolbar.dart' show ShellAppBar;

const referenceReviewPath = '/review/reference';
const referenceTabPath = '/reference';

enum _SectionAction { rename, remove }

class ReferenceLibrary extends ConsumerStatefulWidget {
  const ReferenceLibrary({
    super.key,
    this.browseItems = false,
    this.sectionId,
    this.basePath = referenceReviewPath,
    this.onOpenItem,
    this.selectedItemId,
    this.initialScrollOffset = 0,
  });

  /// Where the library is mounted. The Reference tab lives inside the shell
  /// ([referenceTabPath]) so drilling into a section keeps the navigation;
  /// Review > Browse uses the root-level route.
  final String basePath;
  final bool browseItems;
  final String? sectionId;

  /// Set when the library is the list pane of the item workspace.
  final ValueChanged<String>? onOpenItem;
  final String? selectedItemId;
  final double initialScrollOffset;

  bool get inTab => basePath == referenceTabPath;

  @override
  ConsumerState<ReferenceLibrary> createState() => _ReferenceLibraryState();
}

class _ReferenceLibraryState extends ConsumerState<ReferenceLibrary> {
  String _query = '';

  late final _scroll = WorkspaceScrollController(
    initialScrollOffset: widget.initialScrollOffset,
  );

  /// The desktop Reference tab's own selection while no item is open; beside
  /// an open item the workspace's is found through [ItemListSelectionScope].
  late final ItemListSelection? _ownSelection =
      isDesktop && widget.inTab && widget.onOpenItem == null
      ? ItemListSelection(
          list: 'reference',
          onOpen: (id) async => _openItem(id),
        )
      : null;

  @override
  void dispose() {
    _scroll.dispose();
    _ownSelection?.dispose();
    super.dispose();
  }

  void _openItem(String id) {
    final open = widget.onOpenItem;
    if (open != null) {
      open(id);
    } else if (widget.inTab) {
      context.push(
        Uri(
          path: '/item/$id',
          queryParameters: {
            'workspace': 'reference',
            if (widget.sectionId != null) 'section': widget.sectionId!,
          },
        ).toString(),
        extra: _scroll.hasClients ? _scroll.offset : 0.0,
      );
    } else {
      context.push('/item/$id');
    }
  }

  Set<String>? _selected;

  LocalHistoryEntry? _selectionHistory;

  void _startSelection([String? first]) {
    FocusScope.of(context).unfocus();
    // Make selection a back step even on the first page of the tab navigator.
    final entry = LocalHistoryEntry(
      onRemove: () {
        _selectionHistory = null;
        if (mounted) setState(() => _selected = null);
      },
    );
    ModalRoute.of(context)!.addLocalHistoryEntry(entry);
    _selectionHistory = entry;
    setState(() => _selected = {?first});
  }

  void _toggle(String id) {
    final selected = _selected;
    if (selected == null) {
      _startSelection(id);
      return;
    }
    setState(() {
      if (!selected.remove(id)) selected.add(id);
    });
  }

  Future<String?> _askName(
    String title, {
    String initial = '',
    Set<String> taken = const {},
  }) => showSectionNameDialog(
    context,
    title: title,
    initial: initial,
    taken: taken,
  );

  Future<void> _create() async {
    final l = AppLocalizations.of(context);
    final result = await _askName(l.referenceNewSection);
    if (result == null || !mounted) return;
    try {
      await ref.read(referenceSectionRepositoryProvider).create(result);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.saveError)));
    }
  }

  Future<void> _manage(
    _SectionAction action,
    String id,
    Map<String, String> sections,
  ) async {
    final l = AppLocalizations.of(context);
    final repo = ref.read(referenceSectionRepositoryProvider);
    try {
      if (action == _SectionAction.rename) {
        final name = await _askName(
          l.referenceRename,
          initial: sections[id]!,
          taken: sections.keys.toSet()..remove(id),
        );
        if (name == null || !mounted) return;
        final destination = await repo.rename(id, name);
        if (mounted && destination != id) {
          context.replace(
            Uri(
              path: '${widget.basePath}/list',
              queryParameters: {'section': destination},
            ).toString(),
          );
        }
      } else {
        final filings = ref.read(referenceFilingsProvider).requireValue;
        final count = ref
            .read(referenceProvider)
            .requireValue
            .where((item) => filings[item.id] == id)
            .length;
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
            title: Text(l.referenceRemoveTitle(sections[id]!)),
            content: Text(l.referenceRemoveBody(count)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog, false),
                child: Text(l.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialog, true),
                child: Text(l.remove),
              ),
            ],
          ),
        );
        if (confirmed != true || !mounted) return;
        await repo.remove(id);
        if (mounted) context.pop();
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.saveError)));
    }
  }

  Future<void> _file(
    List<String> ids,
    String subtitle,
    Map<String, String> sections, {
    String? current,
  }) async {
    final l = AppLocalizations.of(context);
    final choice = await showReferenceSectionPicker(
      context,
      sections: sections,
      subtitle: subtitle,
      includeUnfiled: true,
      current: current,
    );
    if (choice == null || !mounted) return;
    final repo = ref.read(referenceSectionRepositoryProvider);
    try {
      final destination = choice.id;
      final name = destination == null
          ? choice.newName ?? await _askName(l.referenceNewSection)
          : null;
      if (!mounted || (destination == null && name == null)) return;
      final move = await repo.moveWithUndo(
        ids,
        sectionId: destination == '' ? null : destination,
        newName: name,
      );
      if (!mounted) return;
      _selectionHistory?.remove();
      if (move.previous.isEmpty) return;
      final label = sections[move.destination] ?? name ?? l.referenceUnfiled;
      final messenger = ScaffoldMessenger.of(context);
      messenger.removeCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(l.movedItemsSnackbar(move.previous.length, label)),
          persist: false,
          action: SnackBarAction(
            label: l.undo,
            onPressed: () async {
              try {
                await repo.undoMove(move);
              } catch (_) {
                if (messenger.mounted) {
                  messenger.showSnackBar(SnackBar(content: Text(l.saveError)));
                }
              }
            },
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.saveError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = ref.watch(referenceProvider);
    final sections = ref.watch(referenceSectionsProvider);
    final filings = ref.watch(referenceFilingsProvider);
    Iterable<String> matchingIds = const [];
    Widget body;
    if (items.hasError || sections.hasError || filings.hasError) {
      body = Center(child: Text(l.referenceLoadError));
    } else if (!items.hasValue || !sections.hasValue || !filings.hasValue) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      final allItems = items.requireValue;
      final assignments = filings.requireValue;
      final needle = normalizeForSearch(_query.trim());
      final scope = widget.sectionId;
      final visible = allItems
          .where(
            (item) =>
                (scope == null || (assignments[item.id] ?? '') == scope) &&
                (needle.isEmpty ||
                    searchTextFor(item.title, item.notes).contains(needle)),
          )
          .toList();
      final showSections =
          !widget.browseItems &&
          sections.requireValue.isNotEmpty &&
          needle.isEmpty;
      if (!showSections) matchingIds = visible.map((item) => item.id);
      body = _library(
        allItems,
        sections.requireValue,
        assignments,
        visible,
        showSections,
      );
    }
    final title = switch ((widget.browseItems, widget.sectionId)) {
      (false, _) => l.reference,
      (true, '') => l.referenceUnfiled,
      (true, final id) => sections.valueOrNull?[id] ?? l.referenceAll,
    };
    final selected = _selected == null
        ? null
        : matchingIds.where(_selected!.contains).toSet();
    final allSelected =
        selected != null &&
        selected.isNotEmpty &&
        selected.length == matchingIds.length;
    final sectionId = widget.sectionId;
    // Report the back action to Android predictive back. The local history
    // entry also lets go_router find this tab's nested navigator.
    return PopScope(
      canPop: selected == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _selectionHistory?.remove();
      },
      child: Scaffold(
        appBar:
            AppBar(
              leading: selected == null
                  ? null
                  : IconButton(
                      tooltip: l.cancel,
                      icon: const Icon(Icons.close),
                      onPressed: () => _selectionHistory?.remove(),
                    ),
              title: Text(
                selected == null
                    ? title
                    : l.selectionCountTitle(selected.length),
              ),
              actions: [
                if (selected != null) ...[
                  TextButton(
                    onPressed: matchingIds.isEmpty
                        ? null
                        : () => setState(
                            () => _selected = allSelected
                                ? <String>{}
                                : matchingIds.toSet(),
                          ),
                    child: Text(allSelected ? l.selectNone : l.selectAll),
                  ),
                  IconButton(
                    tooltip: l.referenceFile,
                    icon: const Icon(Icons.drive_file_move_outlined),
                    onPressed: selected.isEmpty || !sections.hasValue
                        ? null
                        : () => _file(
                            selected.toList(),
                            l.selectionCountTitle(selected.length),
                            sections.requireValue,
                          ),
                  ),
                ] else if (matchingIds.isNotEmpty)
                  TextButton(onPressed: _startSelection, child: Text(l.select)),
                if (selected == null &&
                    sectionId != null &&
                    sections.valueOrNull?.containsKey(sectionId) == true)
                  PopupMenuButton<_SectionAction>(
                    onSelected: (action) =>
                        _manage(action, sectionId, sections.requireValue),
                    itemBuilder: (_) => [
                      AppMenuItem(
                        value: _SectionAction.rename,
                        child: Text(l.referenceRename),
                      ),
                      AppMenuItem(
                        value: _SectionAction.remove,
                        child: Text(l.referenceRemove),
                      ),
                    ],
                  ),
                if (!widget.browseItems && selected == null)
                  TextButton.icon(
                    icon: const Icon(Icons.create_new_folder_outlined),
                    label: Text(l.referenceNewSection),
                    onPressed: _create,
                  ),
              ],
            ).inShell(
              context,
              subtitle: selected == null && matchingIds.isNotEmpty
                  ? Text(l.bucketCount(matchingIds.length))
                  : null,
            ),
        body: switch (_ownSelection) {
          final own? => ItemListKeys(
            selection: own,
            child: SafeArea(child: body),
          ),
          null => SafeArea(child: body),
        },
      ),
    );
  }

  Widget _library(
    List<Item> items,
    Map<String, String> sections,
    Map<String, String> filings,
    List<Item> visible,
    bool showSections,
  ) {
    final l = AppLocalizations.of(context);
    final counts = <String, int>{};
    for (final item in items) {
      final id = filings[item.id] ?? '';
      counts.update(id, (n) => n + 1, ifAbsent: () => 1);
    }
    final scopes = <String?, String>{
      null: l.referenceAll,
      ...sections,
      if (counts.containsKey('')) '': l.referenceUnfiled,
    };
    final needle = normalizeForSearch(_query.trim());
    final folders = scopes.entries
        .where(
          (entry) =>
              showSections ||
              (!widget.browseItems &&
                  _selected == null &&
                  needle.isNotEmpty &&
                  entry.key != null &&
                  normalizeForSearch(entry.value).contains(needle)),
        )
        .toList();
    final itemCount = showSections ? 0 : visible.length;
    final ids = [
      if (!showSections)
        for (final item in visible) item.id,
    ];
    // Reference rows have no circle or project move: only J, K and E.
    (ItemListSelectionScope.maybeOf(context) ?? _ownSelection)?.publishRows(
      ids,
    );
    // Beside an open Item, keep the open row in view as it changes.
    final inWorkspace = widget.onOpenItem != null;
    if (inWorkspace) _scroll.prepare(widget.selectedItemId, ids);
    final dense = ItemListTile.dense;
    final statusBar =
        dense && !showSections && (inWorkspace || _ownSelection != null);
    return Column(
      children: [
        Padding(
          padding: isDesktop
              ? const EdgeInsets.fromLTRB(16, 10, 16, 6)
              : const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: TextField(
            canRequestFocus: _selected == null,
            readOnly: _selected != null,
            style: isDesktop ? const TextStyle(fontSize: 13) : null,
            decoration: InputDecoration(
              // A compact field on desktop, like the bar's, not a tall pill.
              isDense: isDesktop,
              contentPadding: isDesktop
                  ? const EdgeInsets.symmetric(horizontal: 10, vertical: 8)
                  : null,
              border: isDesktop
                  ? OutlineInputBorder(borderRadius: BorderRadius.circular(8))
                  : null,
              prefixIcon: const Icon(Icons.search),
              prefixIconConstraints: isDesktop
                  ? const BoxConstraints(minWidth: 34, minHeight: 30)
                  : null,
              hintText: !widget.browseItems && sections.isNotEmpty
                  ? l.referenceSearchHint
                  : l.searchHint,
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        Expanded(
          child: itemCount == 0 && folders.isEmpty
              ? _query.trim().isEmpty
                    ? EmptyState(
                        icon: Icons.bookmarks_outlined,
                        title: l.referenceEmpty,
                        message: l.referenceEmptyMessage,
                      )
                    : Center(child: Text(l.searchNoResults(_query)))
              : WorkspaceListViewport(
                  controller: _scroll,
                  child: ListView.builder(
                    controller: _scroll,
                    padding: dense
                        ? const EdgeInsets.symmetric(horizontal: 8)
                        : null,
                    itemCount: folders.length + itemCount,
                    itemBuilder: (_, i) {
                      if (i < folders.length) {
                        final entry = folders[i];
                        // Desktop: a compact row like the lists beside it.
                        return ListTile(
                          dense: dense,
                          minTileHeight: dense ? 34 : null,
                          minLeadingWidth: dense ? 20 : null,
                          contentPadding: dense
                              ? const EdgeInsetsDirectional.only(
                                  start: 12,
                                  end: 8,
                                )
                              : null,
                          leading: Icon(
                            entry.key == null
                                ? Icons.bookmarks_outlined
                                : Icons.folder_outlined,
                            size: dense ? 18 : null,
                          ),
                          title: Text(
                            entry.value,
                            style: dense
                                ? const TextStyle(fontSize: 13.5)
                                : null,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${entry.key == null ? items.length : counts[entry.key] ?? 0}',
                              ),
                              Icon(
                                Icons.chevron_right,
                                size: dense ? 18 : null,
                              ),
                            ],
                          ),
                          onTap: () => context.push(
                            Uri(
                              path: '${widget.basePath}/list',
                              queryParameters: entry.key == null
                                  ? null
                                  : {'section': entry.key!},
                            ).toString(),
                          ),
                        );
                      }
                      final item = visible[i - folders.length];
                      final section =
                          widget.sectionId == null && sections.isNotEmpty
                          ? sections[filings[item.id]] ?? l.referenceUnfiled
                          : null;
                      final hasNotes = item.notes?.trim().isNotEmpty == true;
                      final selecting = _selected != null;
                      if (dense) {
                        // Desktop's dense row: the section is its secondary
                        // text, filing is in its menu, and a ⌘-click, the
                        // menu's Select or a secondary click starts selecting.
                        return ItemListTile(
                          key: inWorkspace
                              ? _scroll.itemKey(item.id)
                              : ValueKey(item.id),
                          item: item,
                          showContext: false,
                          referenceSection: section,
                          highlighted: widget.selectedItemId == item.id,
                          selectionMode: selecting,
                          selected: _selected?.contains(item.id) ?? false,
                          onToggleSelected: () => _toggle(item.id),
                          onStartSelection: () => _toggle(item.id),
                          onTap: widget.selectedItemId == item.id
                              ? null
                              : () => _openItem(item.id),
                          actions: [
                            if (sections.isNotEmpty)
                              (
                                label: l.referenceFile,
                                onSelected: () => _file(
                                  [item.id],
                                  item.title,
                                  sections,
                                  current: filings[item.id] ?? '',
                                ),
                              ),
                          ],
                        );
                      }
                      return ListTile(
                        title: ReferenceTitle(
                          item.title,
                          enableLinks: _selected == null,
                        ),
                        subtitle: section == null && !hasNotes
                            ? null
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (section != null)
                                    Text(
                                      section,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.labelMedium,
                                    ),
                                  if (hasNotes)
                                    NotesText(
                                      text: item.notes!,
                                      enableLinks: _selected == null,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                ],
                              ),
                        selected: widget.selectedItemId == item.id,
                        onTap: _selected == null
                            ? widget.selectedItemId == item.id
                                  ? null
                                  : () => _openItem(item.id)
                            : () => _toggle(item.id),
                        onLongPress: () => _toggle(item.id),
                        leading: _selected == null
                            ? null
                            : Checkbox(
                                value: _selected!.contains(item.id),
                                onChanged: (_) => _toggle(item.id),
                              ),
                        trailing: sections.isEmpty || _selected != null
                            ? null
                            : IconButton(
                                icon: const Icon(
                                  Icons.drive_file_move_outlined,
                                ),
                                tooltip: l.referenceFile,
                                onPressed: () => _file(
                                  [item.id],
                                  item.title,
                                  sections,
                                  current: filings[item.id] ?? '',
                                ),
                              ),
                      );
                    },
                  ),
                ),
        ),
        if (statusBar)
          ItemListStatusBar(
            summary: l.bucketCount(itemCount),
            keys: const [ItemListKeyHint.move, ItemListKeyHint.edit],
          ),
      ],
    );
  }
}
