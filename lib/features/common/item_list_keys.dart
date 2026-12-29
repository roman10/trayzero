import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'desktop_capture_scope.dart';
import 'item_list_selection.dart';
import 'item_list_batch_panel.dart';
import 'keyboard_shortcut_actions.dart';

/// Keyboard control of a desktop list (idea 8 of the desktop workspace
/// proposal), around the list and, when an item is open, its inspector.
///
/// While no text field has focus and nothing is open over the page:
/// - J / K, and ↓ / ↑ when the page itself has focus, move the [selection]
///   through the visible rows, showing each in the inspector as a click
///   does. With nothing selected the first press selects the first row.
/// - Space (on the page) runs the selected row's completion, with its Undo.
/// - E, and Enter on the page, run [onEdit]: the cursor goes to the
///   inspector's title.
/// - M opens the selected row's "Move to project" picker.
/// - S, in a list with sections (Someday / Maybe, ADR 0025), moves the
///   selected row, or the rows selected together, to a section.
/// - Esc from a text field or control inside brings focus back to the page
///   (a field's own Esc, such as cancelling an input method's composition,
///   comes first); a second Esc is the app's (it closes the inspector).
///
/// Beside the sidebar a list can also select several rows (see
/// [ItemListSelection.batch]): ⌘A selects every visible row, Shift+↓ /
/// Shift+↑ extend the selection a row at a time, and Esc clears it. While
/// rows are selected together, J / K and the arrows go back to one row, and
/// Space, E and M (which act on one item) do nothing.
///
/// Command chords, key repeat for anything but moving, and keys typed into
/// a text field are left alone. The page takes focus when it appears, and
/// takes it back whenever focus falls to the route itself (a field let go of
/// it, a click outside a field).
class ItemListKeys extends StatefulWidget {
  const ItemListKeys({
    required this.selection,
    required this.child,
    this.onEdit,
    super.key,
  });

  final ItemListSelection selection;
  final Widget child;

  /// Puts the cursor in the inspector's title for the selected item. Null
  /// where nothing opens beside the list.
  final void Function(String id)? onEdit;

  /// The selection of the list on the page the window shows, if any (the
  /// command palette's "Selected item").
  static ItemListSelection? activeSelection() {
    for (final state in _mounted.reversed) {
      if (state.mounted && _onCurrentPage(state.context)) {
        return state.widget.selection;
      }
    }
    return null;
  }

  static final _mounted = <_ItemListKeysState>[];

  @override
  State<ItemListKeys> createState() => _ItemListKeysState();
}

/// A desktop list on its own, with no item open: gives [child] a selection
/// of its own (see [ItemListSelectionScope]), with nothing selected and
/// [onOpen] opening a row in the inspector, and its [ItemListKeys].
class StandaloneItemListKeys extends StatefulWidget {
  const StandaloneItemListKeys({
    required this.list,
    required this.onOpen,
    required this.child,
    super.key,
  });

  /// The list's name, as [ItemListSelection.list].
  final String list;
  final ValueChanged<String> onOpen;
  final Widget child;

  @override
  State<StandaloneItemListKeys> createState() => _StandaloneItemListKeysState();
}

class _StandaloneItemListKeysState extends State<StandaloneItemListKeys> {
  late final _selection = ItemListSelection(
    list: widget.list,
    onOpen: (id) async => widget.onOpen(id),
  );

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ItemListSelectionScope(
    selection: _selection,
    child: ItemListKeys(
      selection: _selection,
      // Rows selected together show their actions beside the list.
      child: ItemListBatchPane(selection: _selection, child: widget.child),
    ),
  );
}

/// Whether [context]'s route is current, and so on up through every
/// navigator: false behind a dialog, a menu, a sheet or a pushed page.
bool _onCurrentPage(BuildContext context) {
  var route = ModalRoute.of(context);
  if (route == null) return false;
  while (route != null) {
    if (!route.isCurrent) return false;
    final navigator = route.navigator;
    if (navigator == null) return false;
    route = ModalRoute.of(navigator.context);
  }
  return true;
}

bool _editingText() {
  final focus = FocusManager.instance.primaryFocus?.context;
  return focus != null &&
      (focus.widget is EditableText ||
          focus.findAncestorStateOfType<EditableTextState>() != null);
}

/// Whether the focused text field is in the middle of an input method's
/// composition, which Esc cancels.
bool _composingText() {
  final focus = FocusManager.instance.primaryFocus?.context;
  final composing = focus
      ?.findAncestorStateOfType<EditableTextState>()
      ?.textEditingValue
      .composing;
  return composing != null && composing.isValid && !composing.isCollapsed;
}

class _ItemListKeysState extends State<ItemListKeys> {
  final _focus = FocusNode(debugLabel: 'List keys');

  /// A move the inspector is still making; further moves wait for it.
  Future<void>? _moving;
  bool _refocusScheduled = false;

  ItemListSelection get _selection => widget.selection;

  @override
  void initState() {
    super.initState();
    ItemListKeys._mounted.add(this);
    FocusManager.instance.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    ItemListKeys._mounted.remove(this);
    FocusManager.instance.removeListener(_onFocusChange);
    _focus.dispose();
    super.dispose();
  }

  /// Focus that falls to an enclosing scope (the route) comes back here.
  bool _fellToScope(FocusNode? primary) =>
      primary == null ||
      (primary is FocusScopeNode && _focus.ancestors.contains(primary));

  void _onFocusChange() {
    if (_refocusScheduled ||
        !_fellToScope(FocusManager.instance.primaryFocus)) {
      return;
    }
    _refocusScheduled = true;
    scheduleMicrotask(() {
      _refocusScheduled = false;
      if (!mounted ||
          !_fellToScope(FocusManager.instance.primaryFocus) ||
          !_onCurrentPage(context)) {
        return;
      }
      _focus.requestFocus();
    });
  }

  /// Whether the list can select several rows: beside the sidebar.
  bool get _batchKeys =>
      _selection.supportsBatch && DesktopCaptureScope.activeOf(context) != null;

  /// ⌘A, Shift+↓ / Shift+↑ and Esc for rows selected together; null for a
  /// key they leave alone.
  KeyEventResult? _onBatchKey(KeyEvent event) {
    if (!_batchKeys || !_onCurrentPage(context) || _editingText()) return null;
    final keyboard = HardwareKeyboard.instance;
    final key = event.logicalKey;
    final platform = Theme.of(context).platform;
    final command = isCommandModifierPressed(platform);
    final others =
        keyboard.isAltPressed ||
        (command && keyboard.isShiftPressed) ||
        (!command && (keyboard.isMetaPressed || keyboard.isControlPressed));
    if (others) return null;
    if (command && key == LogicalKeyboardKey.keyA) {
      if (event is! KeyRepeatEvent) _selection.selectAll();
      return KeyEventResult.handled;
    }
    if (command) return null;
    if (keyboard.isShiftPressed) {
      if (key == LogicalKeyboardKey.arrowDown) {
        _selection.extendBy(1);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowUp) {
        _selection.extendBy(-1);
        return KeyEventResult.handled;
      }
      return null;
    }
    if (key == LogicalKeyboardKey.escape && _selection.batching) {
      if (event is! KeyRepeatEvent) _selection.clearBatch();
      return KeyEventResult.handled;
    }
    return null;
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    if (_onBatchKey(event) case final handled?) return handled;
    final keyboard = HardwareKeyboard.instance;
    // Chords (⌘Z, ⌘K, Shift+Tab, …) belong to the app and the platform.
    if (keyboard.isMetaPressed ||
        keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isShiftPressed) {
      return KeyEventResult.ignored;
    }
    // Dialogs, menus, sheets and the palette over the page keep their keys.
    if (!_onCurrentPage(context)) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final repeat = event is KeyRepeatEvent;
    final onPage = FocusManager.instance.primaryFocus == _focus;
    if (key == LogicalKeyboardKey.escape) {
      // Esc leaves a text field for the page, unless it is cancelling an
      // input method's composition; on the page it is the app's (it closes
      // the inspector).
      if (onPage || repeat || _composingText()) return KeyEventResult.ignored;
      _focus.requestFocus();
      return KeyEventResult.handled;
    }
    if (_editingText()) return KeyEventResult.ignored;
    switch (key) {
      case LogicalKeyboardKey.keyJ:
        return _move(1);
      case LogicalKeyboardKey.keyK:
        return _move(-1);
      // On a focused button or row the arrows move focus instead.
      case LogicalKeyboardKey.arrowDown when onPage:
        return _move(1);
      case LogicalKeyboardKey.arrowUp when onPage:
        return _move(-1);
    }
    // Space and Enter activate a focused button or row instead.
    final activate =
        key == LogicalKeyboardKey.space ||
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter;
    if (activate && !onPage) return KeyEventResult.ignored;
    final selected = _selection.selectedId;
    if (key == LogicalKeyboardKey.keyS) {
      final move = _selection.moveToSection;
      if (move == null) return KeyEventResult.ignored;
      final ids = _selection.batching
          ? _selection.batch.value.toList()
          : [?selected];
      if (!repeat && ids.isNotEmpty) move(ids);
      return KeyEventResult.handled;
    }
    // Holding a key down never completes, opens or edits a run of items;
    // nor do keys for one item while several are selected.
    if (repeat || selected == null || _selection.batching) {
      return activate ? KeyEventResult.handled : KeyEventResult.ignored;
    }
    final actions = _selection.actionsFor(selected);
    VoidCallback? run;
    if (key == LogicalKeyboardKey.space) {
      run = actions.complete;
    } else if (activate || key == LogicalKeyboardKey.keyE) {
      final edit = widget.onEdit;
      if (edit != null) run = () => edit(selected);
    } else if (key == LogicalKeyboardKey.keyM) {
      run = actions.moveToProject;
    } else {
      return KeyEventResult.ignored;
    }
    run?.call();
    // Space and Enter are the page's even when the row offers nothing.
    return run != null || activate
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
  }

  KeyEventResult _move(int delta) {
    if (_moving != null) return KeyEventResult.handled;
    final Future<void> moving;
    if (_selection.batching) {
      // Back to one row: the one after (or before) the range's far end.
      final rows = _selection.rows;
      final from = _selection.cursor;
      final i = from == null ? -1 : rows.indexOf(from);
      if (rows.isEmpty) return KeyEventResult.handled;
      final next = i < 0
          ? rows.first
          : rows[(i + delta).clamp(0, rows.length - 1)];
      moving = _selection.openOnly(next);
    } else {
      final next = _selection.adjacent(delta);
      if (next == null || next == _selection.selectedId) {
        return KeyEventResult.handled;
      }
      moving = _selection.open(next);
    }
    // A list on its own opens the inspector on a new page; one frame lets
    // that page take over before another key could open a second one.
    _moving = Future.wait([moving, WidgetsBinding.instance.endOfFrame]);
    _moving!.whenComplete(() => _moving = null).ignore();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Actions(
    // Edit › Select All in the macOS menu bar, which sends the focused
    // widget this intent; a focused text field answers it first.
    actions: {SelectAllTextIntent: _SelectAllRows(this)},
    child: Focus(
      focusNode: _focus,
      autofocus: true,
      // Not a Tab stop: Tab moves through the rows and the inspector.
      skipTraversal: true,
      onKeyEvent: _onKey,
      child: widget.child,
    ),
  );
}

/// Selects every row, as ⌘A does, where the list can.
class _SelectAllRows extends Action<SelectAllTextIntent> {
  _SelectAllRows(this._keys);

  final _ItemListKeysState _keys;

  @override
  bool isEnabled(SelectAllTextIntent intent) =>
      _keys.mounted &&
      _keys._batchKeys &&
      _onCurrentPage(_keys.context) &&
      !_editingText();

  @override
  bool consumesKey(SelectAllTextIntent intent) => false;

  @override
  void invoke(SelectAllTextIntent intent) => _keys._selection.selectAll();
}
