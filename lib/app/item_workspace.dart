import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/platform_capabilities.dart';
import '../features/common/adaptive_workspace.dart';
import '../features/common/item_list_batch_panel.dart';
import '../features/common/item_list_keys.dart';
import '../features/common/item_list_selection.dart';
import '../features/common/keyboard_shortcut_actions.dart';
import '../features/item_edit/item_edit_controller.dart';
import '../features/item_edit/item_edit_screen.dart';
import '../features/projects/inspector_project_context.dart';
import '../l10n/gen/app_localizations.dart';
import 'router.dart';

/// The lists that keep working beside the desktop inspector, by the item
/// route's `workspace` parameter.
const inspectorWorkspaces = {
  'do',
  'calendar',
  'waiting',
  'someday',
  'reference',
  'project',
};

/// The desktop inspector's least width at 1x text, enough for its
/// property list; it grows with the window up to 1.3 times this (see
/// [AdaptiveWorkspace.inspectorWidth]).
const inspectorPaneWidth = 320.0;

/// The least width of a list beside the desktop inspector at 1x text, so a
/// row keeps its title readable beside its columns. With less room than
/// this and [inspectorPaneWidth] (a window under about 953px beside the
/// sidebar), the item opens on its own and Back returns to the list.
const inspectorListMinWidth = 400.0;

/// The least width of the editor beside its list elsewhere (see
/// [AdaptiveWorkspace]).
const itemEditorPaneWidth = 320.0;

/// Route-level composition keeps sibling feature dependencies out of screens.
///
/// On desktop, for the lists in [inspectorWorkspaces], the editor is a
/// persistent inspector: the list beside it stays live, and an
/// [ItemListSelection] (see [ItemListSelectionScope]) tells the list which
/// row is open and keeps its actions from fighting the editor's draft, and
/// [ItemListKeys] drives it from the keyboard. While several rows are
/// selected together the inspector shows their batch actions
/// ([ItemListBatchPanel]) instead of the editor, which saves its draft
/// first.
/// Elsewhere (phones, tablets, Inbox, Search) the list only selects.
class ItemWorkspace extends ConsumerStatefulWidget {
  const ItemWorkspace({
    required this.itemId,
    required this.queryParameters,
    required this.primaryBuilder,
    this.routeExtra,
    this.minPrimaryWidth = 240,
    this.navigationLocation,
    super.key,
  });
  final String itemId;
  final Map<String, String> queryParameters;
  final Widget Function(ValueChanged<String> onSelected, FocusNode? searchFocus)
  primaryBuilder;
  final Object? routeExtra;
  final double minPrimaryWidth;

  /// The list the workspace closes to when there is no page beneath it.
  final String? navigationLocation;

  @override
  ConsumerState<ItemWorkspace> createState() => _ItemWorkspaceState();
}

class _ItemWorkspaceState extends ConsumerState<ItemWorkspace> {
  bool _switching = false;
  FocusNode? _searchFocus;

  /// Set on desktop for the lists in [inspectorWorkspaces].
  ItemListSelection? _selection;

  /// Whether the inspector shows the batch panel rather than the editor.
  bool _batching = false;

  @override
  void initState() {
    super.initState();
    final list = widget.queryParameters['workspace'];
    if (isDesktop && inspectorWorkspaces.contains(list)) {
      _selection = ItemListSelection(
        list: list!,
        selectedId: widget.itemId,
        onOpen: _select,
        onClose: _close,
      )..addListener(_onSelectionChanged);
    }
  }

  /// Rows selected together replace the editor with their actions; the
  /// editor saves its draft before it goes.
  void _onSelectionChanged() {
    final batching = _selection?.batching ?? false;
    if (batching == _batching || !mounted) return;
    if (batching) _saveDraft();
    setState(() => _batching = batching);
  }

  void _saveDraft() {
    final provider = itemEditControllerProvider(widget.itemId);
    if (!ref.exists(provider)) return;
    final messenger = ScaffoldMessenger.of(context);
    final saveError = AppLocalizations.of(context).saveError;
    ref.read(provider.notifier).commit().catchError((Object _) {
      if (messenger.mounted) {
        messenger.showSnackBar(SnackBar(content: Text(saveError)));
      }
      return false;
    }).ignore();
  }

  @override
  void didUpdateWidget(ItemWorkspace oldWidget) {
    super.didUpdateWidget(oldWidget);
    _selection?.selectedId = widget.itemId;
  }

  @override
  void dispose() {
    _searchFocus?.dispose();
    _selection?.dispose();
    super.dispose();
  }

  Future<void> _select(String nextId) async {
    if (nextId == widget.itemId) return;
    await _leaveEditor(() {
      // Replace the visit so repeated selections do not accumulate stale
      // editors or change where Back/completion returns.
      context.replace(
        Uri(
          path: '/item/$nextId',
          queryParameters: widget.queryParameters,
        ).toString(),
        extra: widget.routeExtra,
      );
      _selection?.selectedId = nextId;
    });
  }

  /// Closes the inspector, back to the list on its own.
  Future<void> _close() => _leaveEditor(() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      context.go(widget.navigationLocation ?? '/do');
    }
  });

  /// The open item was completed, reopened or deleted in the inspector:
  /// show the row that took its place, or close when none is left.
  void _onEditorLeave() {
    final next = _selection?.neighbourOf(widget.itemId);
    if (next != null) {
      _select(next);
    } else {
      _close();
    }
  }

  Future<void> _leaveEditor(VoidCallback navigate) async {
    // The batch panel holds no draft: its editor saved on the way in, and
    // just after the batch ends no editor may be open yet.
    if (_batching ||
        (_selection != null &&
            !ref.exists(itemEditControllerProvider(widget.itemId)))) {
      if (mounted && ModalRoute.of(context)?.isCurrent == true) navigate();
      return;
    }
    if (_switching) return;
    _switching = true;
    final previousId = widget.itemId;
    try {
      await ref.read(itemEditControllerProvider(previousId).notifier).commit();
      if (mounted &&
          previousId == widget.itemId &&
          ModalRoute.of(context)?.isCurrent == true) {
        navigate();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).saveError)),
        );
      }
    } finally {
      _switching = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchFocus =
        isDesktop && widget.queryParameters['workspace'] == 'search'
        ? _searchFocus ??= FocusNode(debugLabel: 'Search workspace')
        : null;
    final selection = _selection;
    final inspector = selection != null;
    // Beside its own project's outline, which already shows the project.
    final besideProject = widget.queryParameters['workspace'] == 'project'
        ? widget.queryParameters['project']
        : null;
    final primary = widget.primaryBuilder(_select, searchFocus);
    Widget workspace = AdaptiveWorkspace(
      minPrimaryWidth: inspector
          ? math.max(widget.minPrimaryWidth, inspectorListMinWidth)
          : widget.minPrimaryWidth,
      scrollablePanes: true,
      inspectorWidth: inspector ? inspectorPaneWidth : null,
      primary: inspector
          ? ItemListSelectionScope(selection: selection, child: primary)
          : primary,
      detail: _batching && selection != null
          ? ItemListBatchPanel(selection: selection)
          : ItemEditScreen(
              key: ValueKey(widget.itemId),
              itemId: widget.itemId,
              projectId: widget.queryParameters['project'],
              // Without a route to pop, keep the default (no leading button).
              // The inspector can always close, even opened with nothing beneath.
              leading: inspector
                  ? _DesktopEditorLeading(onClose: _close)
                  : isDesktop &&
                        (ModalRoute.of(context)?.impliesAppBarDismissal ??
                            false)
                  ? const _DesktopEditorLeading()
                  : null,
              onLeave: inspector ? _onEditorLeave : null,
              // Not the next row: typing would go on as shortcuts there.
              onDeleted: inspector ? _close : null,
              inspector: inspector,
              footerBuilder: inspector
                  ? (item) =>
                        item.projectId == null ||
                            item.projectId == besideProject
                        ? null
                        : InspectorProjectContext(
                            item: item,
                            // Saves the draft before it leaves.
                            onOpenProject: (id) => unawaited(
                              openShellDestination(
                                GoRouter.of(context),
                                '/project/$id',
                              ),
                            ),
                          )
                  : null,
            ),
    );
    if (selection != null) {
      // Around the list and the inspector: J and K move from either, E
      // goes to the title and Esc comes back (see ItemListKeys).
      workspace = ItemListKeys(
        selection: selection,
        onEdit: ItemEditScreen.focusTitle,
        child: workspace,
      );
    }
    if (searchFocus != null) {
      workspace = Actions(
        actions: {
          FocusSearchIntent: CallbackAction<FocusSearchIntent>(
            onInvoke: (_) {
              // Compact workspaces exclude the hidden search pane from focus.
              if (!searchFocus.canRequestFocus) return false;
              searchFocus.requestFocus();
              return true;
            },
          ),
        },
        child: workspace,
      );
    }
    return workspace;
  }
}

/// Desktop editor leading: × closes the editor pane beside the list; a lone
/// editor keeps the back arrow. Both pop the route, like the default button,
/// or run [onClose] (the inspector's close, which saves first).
class _DesktopEditorLeading extends StatelessWidget {
  const _DesktopEditorLeading({this.onClose});

  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) => WorkspaceDetailScope.sidePaneOf(context)
      ? CloseButton(onPressed: onClose)
      : BackButton(onPressed: onClose);
}
