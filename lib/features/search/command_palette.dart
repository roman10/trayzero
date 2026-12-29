import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../application/appearance_controller.dart';
import '../../application/providers.dart';
import '../../application/sync/sync_controller.dart';
import '../../application/updates/update_controller.dart';
import '../../core/platform_capabilities.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../capture/capture_sheet.dart';
import '../common/item_list_keys.dart';
import '../common/item_list_selection.dart';
import '../common/keyboard_shortcut_actions.dart';
import '../common/leave_guard.dart';
import '../common/localized_entity_labels.dart';
import '../common/project_display_labels.dart';
import '../common/update_notice.dart';
import '../process/clarify_one_screen.dart' show focusClarifyWorkbench;
import '../projects/project_picker.dart';
import '../settings/settings_controller.dart';
import '../shell/app_shell.dart';
import '../shell/desktop_sidebar_controller.dart';
import '../shell/shell_destinations.dart';
import 'command_palette_controller.dart';
import 'search_controller.dart';
import 'search_screen.dart' show searchStatusLabel;

/// Finds the palette's text field in tests.
const commandPaletteFieldKey = ValueKey('command-palette-field');

/// Finds the palette's panel in tests.
const commandPalettePanelKey = ValueKey('command-palette-panel');

DialogRoute<PaletteChoice>? _paletteRoute;

/// A native shortcut can arrive while a different dialog covers the palette.
/// Only dismiss the palette itself, never the route above it.
bool dismissCurrentCommandPalette() {
  final route = _paletteRoute;
  if (route == null || !route.isCurrent) return false;
  route.navigator!.pop();
  return true;
}

/// A test that ends with the palette open leaves it flagged as open.
@visibleForTesting
void resetCommandPalette() => _paletteRoute = null;

/// Switches the window to the section at [path], as the sidebar does: the
/// pages it replaces save first, and nothing happens if they cannot (see
/// [readyToLeavePage]).
Future<void> goToDesktopTab(GoRouter router, String path) async {
  if (router.state.uri.toString() == path) return;
  await openShellDestination(router, path);
}

/// Opens the command palette (desktop) and runs what the user picks.
///
/// [ref] and [context] belong to a long-lived host (the shortcuts layer or
/// the toolbar), as the palette closes before its choice runs. Callers apply
/// the app-command guards (onboarding, a modal dialog above the page).
Future<void> openCommandPalette(
  BuildContext context,
  WidgetRef ref, {
  required GoRouter router,
}) async {
  if (!isDesktop || _paletteRoute != null) return;
  final navigator = Navigator.of(context, rootNavigator: true);
  final l = AppLocalizations.of(context);
  // The list under the palette, found now: once the palette is open its
  // page is no longer the current one.
  final selection = ItemListKeys.activeSelection();
  final selectedId = selection?.selectedId;
  final selected = selectedId == null
      ? const <PaletteItemAction>{}
      : _selectedItemActions(selection!.actionsFor(selectedId));
  final route = DialogRoute<PaletteChoice>(
    context: context,
    barrierLabel: l.commandPaletteTitle,
    barrierColor: const Color(0x47140F0A),
    useSafeArea: false,
    builder: (_) => _CommandPalette(
      selectedItemId: selected.isEmpty ? null : selectedId,
      selectedItemActions: selected,
    ),
  );
  PaletteChoice? choice;
  _paletteRoute = route;
  try {
    choice = await navigator.push(route);
    // Focus returns to the page once the dialog has left; acting earlier
    // would let that restore steal the focus a command asks for.
    await route.completed;
  } finally {
    _paletteRoute = null;
  }
  if (choice == null || !context.mounted) return;
  await runPaletteChoice(choice, context, ref, router, selection: selection);
}

Set<PaletteItemAction> _selectedItemActions(ItemListRowActions actions) => {
  if (actions.moveToProject != null) PaletteItemAction.moveToProject,
  if (actions.setDueDate != null) PaletteItemAction.setDueDate,
};

/// Runs [choice] as the palette does once it has closed. The macOS menu bar
/// runs its Process inbox, Weekly review and New project items through here
/// too, so each command has one implementation. [selection] is the list
/// under the palette, for [PaletteSelectedItem].
Future<void> runPaletteChoice(
  PaletteChoice choice,
  BuildContext context,
  WidgetRef ref,
  GoRouter router, {
  ItemListSelection? selection,
}) async {
  switch (choice) {
    case PaletteSelectedItem(:final itemId, :final action):
      // The list's own action, as published now (its draft-safe write).
      final actions = selection?.actionsFor(itemId);
      final run = switch (action) {
        PaletteItemAction.moveToProject => actions?.moveToProject,
        PaletteItemAction.setDueDate => actions?.setDueDate,
      };
      run?.call();
    case PaletteGoTo(:final location):
      await goToDesktopTab(router, location);
    case PaletteCapture():
      if (!focusDesktopCaptureField()) await showCaptureSheet(context);
    // Pages pushed over the current one keep it, but its drafts are saved
    // first all the same, as for any other place the palette opens.
    case PaletteClarifyInbox():
      // On desktop the Inbox is the Clarify workbench: from it this only
      // gives the workbench the keys; from elsewhere it opens the Inbox.
      // Where the window has no room for the workbench (or on `/process`
      // itself) Clarify is its own page, as the deep link opens it.
      if (focusClarifyWorkbench()) return;
      if (!await readyToLeavePage()) return;
      await goToDesktopTab(router, '/inbox');
      await WidgetsBinding.instance.endOfFrame;
      if (focusClarifyWorkbench()) return;
      unawaited(router.push('/process'));
    case PaletteWeeklyReview():
      if (!await readyToLeavePage()) return;
      final finished = await router.push<bool>('/review/weekly');
      if (finished == true && context.mounted) {
        final l = AppLocalizations.of(context);
        ScaffoldMessenger.maybeOf(
          context,
        )?.showSnackBar(SnackBar(content: Text(l.reviewCompleteSnackbar)));
      }
    case PaletteSyncNow():
      // A sync may have started while the palette was closing.
      if (!_canSync(ref.read(sidebarSyncStatusProvider))) return;
      final l = AppLocalizations.of(context);
      final messenger = ScaffoldMessenger.of(context);
      messenger.showSnackBar(
        SnackBar(
          content: Text(l.syncSyncing),
          duration: const Duration(seconds: 1),
        ),
      );
      await ref.read(syncControllerProvider.notifier).syncNow();
      if (!context.mounted || !messenger.mounted) return;
      final sync = ref.read(sidebarSyncProvider);
      if (sync == null) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(sidebarSyncLabel(l, sync)),
          persist: false,
          action: sync.state == SidebarSyncState.attention
              ? SnackBarAction(
                  label: l.syncTitle,
                  onPressed: () =>
                      openShellDestination(router, '/settings/sync'),
                )
              : null,
        ),
      );
    case PaletteCheckForUpdates():
      await runUpdateCheck(context, ref);
    case PaletteToggleKeyHints():
      await ref
          .read(showKeyHintsProvider.notifier)
          .set(!ref.read(showKeyHintsProvider));
    case PaletteTextSize(:final change):
      await ref.read(appearanceProvider.notifier).changeTextSize(change);
    case PaletteNewProject():
      if (!await readyToLeavePage() || !context.mounted) return;
      final project = await showNewProjectSheet(context, ref);
      if (project != null) {
        await openShellDestination(router, '/project/${project.id}');
      }
    case PaletteOpenProject(:final projectId):
      await openShellDestination(router, '/project/$projectId');
    case PaletteShowAllInSearch(:final query):
      if (!await readyToLeavePage() || !context.mounted) return;
      ref.read(searchFilterProvider.notifier).clear();
      ref.read(searchQueryProvider.notifier).state = query;
      if (router.state.uri.path == '/search') return;
      // Keep the query alive while the new Search route mounts.
      final subscription = ref.listenManual(searchQueryProvider, (_, _) {});
      try {
        await router.push<void>('/search');
      } finally {
        subscription.close();
      }
    case PaletteOpenItem(:final itemId):
      if (await readyToLeavePage()) {
        // As a search result opens: beside the search list.
        unawaited(
          router.push(
            Uri(
              path: '/item/$itemId',
              queryParameters: {'workspace': 'search'},
            ).toString(),
          ),
        );
      }
  }
}

bool _canSync(SyncStatus? status) =>
    status != null &&
    status.loaded &&
    status.membership != null &&
    !status.running;

/// A row, or the heading above a group.
sealed class _Line {}

class _Heading extends _Line {
  _Heading(this.text);
  final String text;
}

class _Row extends _Line {
  _Row(this.entry);
  final PaletteEntry entry;
}

class _CommandPalette extends ConsumerStatefulWidget {
  const _CommandPalette({
    this.selectedItemId,
    this.selectedItemActions = const {},
  });

  /// The item selected in the desktop list under the palette, if any, and
  /// what its "Selected item" rows offer.
  final String? selectedItemId;
  final Set<PaletteItemAction> selectedItemActions;

  @override
  ConsumerState<_CommandPalette> createState() => _CommandPaletteState();
}

class _CommandPaletteState extends ConsumerState<_CommandPalette> {
  final _text = TextEditingController();
  final _focus = FocusNode(debugLabel: 'Command palette');
  final _scroll = ScrollController();
  final _rowKeys = <String, GlobalKey>{};
  Timer? _typingPause;

  /// What is typed, and what has been still for [searchTypingPause] (the
  /// text the item search runs on).
  String _query = '';
  String _searched = '';
  String? _highlightId;

  @override
  void dispose() {
    _typingPause?.cancel();
    _text.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {
      _query = value;
      _highlightId = null;
    });
    _typingPause?.cancel();
    if (value.trim() == _searched.trim()) return;
    _typingPause = Timer(searchTypingPause, () {
      if (mounted) setState(() => _searched = value);
    });
  }

  List<_Line> _lines(
    AppLocalizations l,
    TargetPlatform platform,
    PaletteItemResults? itemResults,
  ) {
    final todayEnabled = ref.watch(todayEnabledProvider);
    final mac = platform == TargetPlatform.macOS;
    final selectedId = widget.selectedItemId;
    final selected = selectedId == null
        ? const <PaletteEntry>[]
        : filterPaletteEntries(
            paletteSelectedItemEntries(
              l,
              itemId: selectedId,
              actions: widget.selectedItemActions,
            ),
            _query,
          );
    final goTo = filterPaletteEntries(
      paletteGoToEntries(l, todayEnabled: todayEnabled, showSectionKeys: mac),
      _query,
    );
    final actions = filterPaletteEntries(
      paletteActionEntries(
        l,
        reviewInProgress: ref.watch(resumableWeeklyReviewProvider) != null,
        captureShortcut: shortcutLabel(captureShortcut(platform)),
        canSync: ref.watch(sidebarSyncStatusProvider.select(_canSync)),
        canCheckForUpdates: ref.watch(
          updateControllerProvider.select((s) => s.mode != UpdateMode.none),
        ),
        keyHintsShown: ref.watch(showKeyHintsProvider),
        textSize: ref.watch(appearanceProvider.select((a) => a.textSize)),
        textSizeShortcut: (change) => textSizeShortcutLabel(change, platform),
      ),
      _query,
    );
    final labels = ref.watch(projectDisplayLabelsProvider(l));
    final projects = [
      for (final p in ref.watch(paletteProjectResultsProvider(_searched)))
        PaletteEntry(
          group: PaletteGroup.projects,
          id: 'project:${p.id}',
          label: labels[p.id]?.text ?? p.title,
          icon: Icons.folder_outlined,
          choice: PaletteOpenProject(p.id),
          trailing: p.status == ProjectStatus.active
              ? null
              : p.status.localizedLabel(l),
        ),
    ];
    final itemEntries = [
      for (final item in itemResults?.items ?? const <Item>[])
        PaletteEntry(
          group: PaletteGroup.items,
          id: 'item:${item.id}',
          label: item.title,
          icon: _statusIcon(item.status),
          choice: PaletteOpenItem(item.id),
          trailing: item.status == ItemStatus.calendar
              ? l.calendar
              : searchStatusLabel(l, item.status),
        ),
    ];
    List<_Line> group(String title, List<PaletteEntry> entries, int cap) => [
      if (entries.isNotEmpty) _Heading(title),
      for (final e in entries.take(cap)) _Row(e),
    ];
    return [
      ...group(
        l.commandPaletteSelectedItem,
        selected,
        paletteGroupCap[PaletteGroup.selected]!,
      ),
      ...group(l.commandPaletteGoTo, goTo, paletteGroupCap[PaletteGroup.goTo]!),
      ...group(
        l.commandPaletteActions,
        actions,
        paletteGroupCap[PaletteGroup.actions]!,
      ),
      ...group(
        l.projectsTitle,
        projects,
        paletteGroupCap[PaletteGroup.projects]!,
      ),
      ...group(
        l.commandPaletteItems,
        itemEntries,
        paletteGroupCap[PaletteGroup.items]!,
      ),
      if (itemResults?.hasMore == true && _searched.trim() == _query.trim())
        _Row(
          PaletteEntry(
            group: PaletteGroup.items,
            id: 'items:show-all',
            label: l.commandPaletteShowAllInSearch,
            icon: Icons.search,
            choice: PaletteShowAllInSearch(_searched.trim()),
          ),
        ),
    ];
  }

  int _highlightIndex(List<PaletteEntry> rows) {
    final i = rows.indexWhere((e) => e.id == _highlightId);
    return i < 0 ? 0 : i;
  }

  void _move(List<PaletteEntry> rows, int delta) {
    if (rows.isEmpty) return;
    final next = (_highlightIndex(rows) + delta) % rows.length;
    setState(() => _highlightId = rows[next].id);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _rowKeys[rows[next].id]?.currentContext;
      if (context != null && context.mounted) {
        Scrollable.ensureVisible(context);
      }
    });
  }

  void _choose(PaletteEntry entry) =>
      Navigator.of(context, rootNavigator: true).pop(entry.choice);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final platform = theme.platform;
    final items = ref.watch(paletteItemResultsProvider(_searched));
    final lines = _lines(l, platform, items.valueOrNull);
    final rows = [
      for (final line in lines)
        if (line is _Row) line.entry,
    ];
    final highlighted = rows.isEmpty ? null : rows[_highlightIndex(rows)].id;
    _rowKeys.removeWhere((id, _) => !rows.any((e) => e.id == id));
    final media = MediaQuery.of(context);
    final scale = math.max(1.0, media.textScaler.scale(14) / 14);
    final searching = _query.trim().isNotEmpty;
    // A search that is still typing or loading has no verdict yet.
    final settled = _searched.trim() == _query.trim() && !items.isLoading;
    final showNoResults = searching && rows.isEmpty && settled;

    KeyEventResult onKey(FocusNode _, KeyEvent event) {
      if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
        return KeyEventResult.ignored;
      }
      final keyboard = HardwareKeyboard.instance;
      final key = event.logicalKey;
      if (key == LogicalKeyboardKey.escape ||
          (event is KeyDownEvent &&
              commandPaletteShortcut(platform).accepts(event, keyboard))) {
        Navigator.of(context, rootNavigator: true).pop();
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowDown) {
        _move(rows, 1);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowUp) {
        _move(rows, -1);
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    final field = TextField(
      key: commandPaletteFieldKey,
      controller: _text,
      focusNode: _focus,
      autofocus: true,
      onChanged: _onChanged,
      onSubmitted: (_) {
        if (rows.isEmpty) {
          _focus.requestFocus();
          return;
        }
        _choose(rows[_highlightIndex(rows)]);
      },
      style: const TextStyle(fontSize: 16),
      decoration: InputDecoration(
        hintText: l.commandPaletteHint,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        filled: false,
        isDense: true,
        prefixIcon: Icon(
          Icons.search,
          size: 20,
          color: scheme.onSurfaceVariant,
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 32),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
      ),
    );

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: l.commandPaletteTitle,
      child: SafeArea(
        child: Align(
          alignment: AlignmentDirectional.topCenter,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              math.min(110, media.size.height * 0.12),
              16,
              24,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 580 * math.min(scale, 1.4),
                maxHeight: math.max(220, media.size.height - 160),
              ),
              child: Focus(
                canRequestFocus: false,
                skipTraversal: true,
                onKeyEvent: onKey,
                child: Material(
                  key: commandPalettePanelKey,
                  color: scheme.surface,
                  elevation: 12,
                  shadowColor: Colors.black,
                  surfaceTintColor: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: 16,
                          end: 16,
                        ),
                        child: Row(
                          children: [
                            Expanded(child: field),
                            ExcludeSemantics(
                              child: Text(
                                'Esc',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Divider(height: 1, color: scheme.outlineVariant),
                      Flexible(
                        child: showNoResults
                            ? Padding(
                                padding: const EdgeInsets.all(20),
                                child: Text(
                                  l.searchNoResults(_query.trim()),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              )
                            : ListView(
                                controller: _scroll,
                                shrinkWrap: true,
                                padding: const EdgeInsets.only(bottom: 8),
                                children: [
                                  for (final line in lines)
                                    switch (line) {
                                      _Heading(:final text) => Padding(
                                        padding:
                                            const EdgeInsetsDirectional.fromSTEB(
                                              16,
                                              10,
                                              16,
                                              4,
                                            ),
                                        child: Semantics(
                                          header: true,
                                          child: Text(
                                            text,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w600,
                                              color: scheme.onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                      ),
                                      _Row(:final entry) => _PaletteRow(
                                        key: _rowKeys.putIfAbsent(
                                          entry.id,
                                          GlobalKey.new,
                                        ),
                                        entry: entry,
                                        highlighted: entry.id == highlighted,
                                        onTap: () => _choose(entry),
                                        onHover: () => setState(
                                          () => _highlightId = entry.id,
                                        ),
                                      ),
                                    },
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

IconData _statusIcon(ItemStatus status) => switch (status) {
  ItemStatus.inbox => Icons.inbox_outlined,
  ItemStatus.nextAction => Icons.play_circle_outline,
  ItemStatus.waiting => Icons.hourglass_top_outlined,
  ItemStatus.someday => Icons.cloud_outlined,
  ItemStatus.reference => Icons.bookmark_outline,
  ItemStatus.calendar => Icons.event_outlined,
  ItemStatus.project => Icons.folder_outlined,
  _ => Icons.radio_button_unchecked,
};

class _PaletteRow extends StatelessWidget {
  const _PaletteRow({
    required this.entry,
    required this.highlighted,
    required this.onTap,
    required this.onHover,
    super.key,
  });

  final PaletteEntry entry;
  final bool highlighted;
  final VoidCallback onTap;
  final VoidCallback onHover;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(fontSize: 12, color: scheme.onSurfaceVariant);
    final list = entry.list;
    final iconColor = list != null
        ? sidebarListColor(context, list)
        : scheme.onSurfaceVariant;
    final shortcut = entry.shortcut;
    final trailing = entry.trailing;
    return Semantics(
      button: true,
      selected: highlighted,
      child: MouseRegion(
        onHover: (_) {
          if (!highlighted) onHover();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Material(
            color: highlighted ? scheme.secondaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(7),
            child: InkWell(
              borderRadius: BorderRadius.circular(7),
              canRequestFocus: false,
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 36),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      Icon(entry.icon, size: 18, color: iconColor),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          entry.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                      if (trailing != null) ...[
                        const SizedBox(width: 10),
                        Flexible(
                          flex: 0,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 130),
                            child: Text(
                              trailing,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: muted,
                            ),
                          ),
                        ),
                      ],
                      if (shortcut != null) ...[
                        const SizedBox(width: 10),
                        ExcludeSemantics(
                          child: Text(
                            shortcut,
                            textDirection: TextDirection.ltr,
                            style: muted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
