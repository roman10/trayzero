import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../item_edit/item_edit_controller.dart';

/// What the keyboard can do to one row of a desktop list: the row's own
/// actions, so a key acts exactly as the row's circle or menu does. Null
/// where the row does not offer the action (a past-due Calendar item cannot
/// be completed, a Reference item has no circle).
@immutable
class ItemListRowActions {
  const ItemListRowActions({
    this.complete,
    this.moveToProject,
    this.setDueDate,
  });

  /// Space: the row's completion circle, with its Undo.
  final VoidCallback? complete;

  /// M and the command palette: the "Move to project" picker.
  final VoidCallback? moveToProject;

  /// The command palette: pick a new due date.
  final VoidCallback? setDueDate;
}

/// Which item is selected in which desktop list, and the rows it can move
/// between.
///
/// Every desktop list has one. With an item open, `ItemWorkspace` makes it
/// and the selection is that item; a list on its own makes its own, with
/// nothing selected, whose [open] opens the inspector. A list finds it
/// through [ItemListSelectionScope] (or holds its own) and publishes its
/// visible rows in display order with [publishRows] each time it builds;
/// [open] shows a row in the inspector. Keyboard navigation drives the same
/// model (see `ItemListKeys`): [adjacent] gives the row before or after the
/// selection and [actionsFor] what a key can do to it.
///
/// It also keeps the list's actions safe while the inspector edits one of
/// its rows: see [run]. With nothing selected every action runs directly.
///
/// On desktop beside the sidebar a list can also select several rows at
/// once (⌘-click, Shift-click, ⌘A, Shift+↑/↓): the [batch]. One selected
/// row is the inspector's, as before; with two or more the inspector shows
/// the batch's actions instead of one item (see `ItemListBatchPanel`). The
/// batch is only ever empty or two rows and more: narrowing it to one row
/// opens that row, and to none closes the inspector.
class ItemListSelection extends ChangeNotifier {
  ItemListSelection({
    required this.list,
    required Future<void> Function(String id) onOpen,
    Future<void> Function()? onClose,
    String? selectedId,
  }) : _onOpen = onOpen,
       _onClose = onClose,
       _selectedId = selectedId;

  /// The list's name, as the item route's `workspace` parameter spells it:
  /// `do`, `calendar`, `waiting`, `someday` or `reference`.
  final String list;
  final Future<void> Function(String id) _onOpen;
  final Future<void> Function()? _onClose;

  String? _selectedId;
  List<String> _rows = const [];
  List<String> _batchRows = const [];
  Set<String> _batchRowSet = const {};
  Map<String, ItemListRowActions> _actions = const {};
  void Function(List<String> ids)? _moveToSection;
  String? _neighbour;

  final _batch = ValueNotifier<Set<String>>(const {});

  /// Where a Shift-click or Shift+↑/↓ range starts, and where it now ends.
  String? _anchor;
  String? _cursor;

  /// What the published rows show (the view and its filters): when it
  /// changes the batch clears. See [publishRows].
  Object? _rowsScope;

  /// Set while a batch action runs: rows the action takes off the list
  /// leave the batch, but the batch does not collapse until it ends.
  bool _batchBusy = false;
  bool _reconcileScheduled = false;
  bool _clearOnReconcile = false;
  bool _disposed = false;

  /// Whether this list can select several rows at once. Reference keeps
  /// its own picking for filing.
  bool get supportsBatch => list != 'reference';

  /// The rows selected together, in list order: empty, or two and more.
  /// Rows listen to it to show their selected state.
  ValueListenable<Set<String>> get batch => _batch;

  /// Whether two or more rows are selected, and the inspector shows the
  /// batch's actions.
  bool get batching => _batch.value.isNotEmpty;

  /// Whether [id] is one of the published rows that can be selected
  /// together (see [publishRows]).
  bool hasRow(String id) => _batchRowSet.contains(id);

  /// The item open in the inspector, if any.
  String? get selectedId => _selectedId;

  /// The list's rows in display order, as last published.
  List<String> get rows => _rows;

  /// What the keyboard can do to row [id], as last published. Empty for a
  /// row that offers nothing (or is not in the list).
  ItemListRowActions actionsFor(String id) =>
      _actions[id] ?? const ItemListRowActions();

  /// S, and the batch's "Move to section…": moves rows of the list to one
  /// of its sections (Someday / Maybe's, ADR 0025). Null where the list has
  /// no sections to move to.
  void Function(List<String> ids)? get moveToSection => _moveToSection;

  /// Moves the selection without navigating; the inspector's route calls
  /// this when it shows another item.
  set selectedId(String? id) {
    if (id == _selectedId) return;
    _selectedId = id;
    _neighbour = _neighbourIn(_rows, id);
    notifyListeners();
  }

  /// Records the visible rows, and what the keyboard can do to each
  /// ([actions], by row id). Called while the list builds, so it does not
  /// notify. Remembers where the selection sat, so when the selected row
  /// leaves the list the row that took its place can be selected.
  ///
  /// [scope] names what the rows show (the view and its filters): when it
  /// changes, the batch clears, as it does when the list leaves. Rows that
  /// leave the list (completed, moved, deleted) leave the batch.
  /// [batchRows], in display order, are the rows that can be selected
  /// together (the dense rows), when not all of [ids] are. [moveToSection]
  /// is [ItemListSelection.moveToSection].
  void publishRows(
    List<String> ids, {
    Map<String, ItemListRowActions> actions = const {},
    Object? scope,
    List<String>? batchRows,
    void Function(List<String> ids)? moveToSection,
  }) {
    _moveToSection = moveToSection;
    _rows = List.unmodifiable(ids);
    _batchRows = batchRows == null ? _rows : List.unmodifiable(batchRows);
    _batchRowSet = _batchRows.toSet();
    _actions = actions;
    final selected = _selectedId;
    if (selected != null && ids.contains(selected)) {
      _neighbour = _neighbourIn(ids, selected);
    }
    final scopeChanged = scope != _rowsScope;
    _rowsScope = scope;
    if (_batch.value.isEmpty) return;
    if (scopeChanged || !_batch.value.every(_batchRowSet.contains)) {
      _scheduleReconcile(clear: scopeChanged);
    }
  }

  /// Brings the batch in step with the rows after a build: never during
  /// one, since it notifies (and may open or close the inspector).
  void _scheduleReconcile({bool clear = false}) {
    if (clear) _clearOnReconcile = true;
    if (_reconcileScheduled) return;
    _reconcileScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _reconcileScheduled = false;
      if (_disposed) return;
      final clearAll = _clearOnReconcile;
      _clearOnReconcile = false;
      if (clearAll) {
        clearBatch();
      } else {
        _reconcile();
      }
    });
  }

  void _reconcile() {
    if (_batch.value.isEmpty) return;
    final kept = {
      for (final id in _batch.value)
        if (_batchRowSet.contains(id)) id,
    };
    if (kept.length == _batch.value.length) return;
    // While an action runs the panel stays; the batch settles once it ends.
    if (_batchBusy) {
      if (kept.length >= 2) _setBatch(kept);
      return;
    }
    _apply(kept);
  }

  static String? _neighbourIn(List<String> ids, String? id) {
    final i = id == null ? -1 : ids.indexOf(id);
    if (i < 0) return null;
    if (i + 1 < ids.length) return ids[i + 1];
    return i > 0 ? ids[i - 1] : null;
  }

  /// The row to select once [id] leaves the list: the one after it, or
  /// before it at the end. Null when none is left.
  String? neighbourOf(String id) {
    final now = _neighbourIn(_rows, id);
    if (now != null) return now;
    final remembered = _neighbour;
    return id == _selectedId &&
            remembered != null &&
            remembered != id &&
            _rows.contains(remembered)
        ? remembered
        : null;
  }

  /// The row [delta] places after the selection (before it when negative),
  /// clamped to the list. The first row when nothing is selected.
  String? adjacent(int delta) {
    if (_rows.isEmpty) return null;
    final i = _selectedId == null ? -1 : _rows.indexOf(_selectedId!);
    if (i < 0) return _rows.first;
    return _rows[(i + delta).clamp(0, _rows.length - 1)];
  }

  /// The rows selected now: the batch, or the open row alone.
  Set<String> get _current => _batch.value.isNotEmpty
      ? _batch.value
      : {if (_selectedId case final id? when _batchRowSet.contains(id)) id};

  void _setBatch(Set<String> ids) {
    final wanted = ids.length >= 2 ? ids : const <String>{};
    // In list order.
    final next = {
      for (final id in _batchRows)
        if (wanted.contains(id)) id,
    };
    if (setEquals(next, _batch.value)) return;
    _batch.value = Set.unmodifiable(next);
    notifyListeners();
  }

  /// Makes [ids] the selection: two or more become the batch, one opens in
  /// the inspector, none closes it.
  void _apply(Set<String> ids) {
    final wasSelected = _batch.value.isNotEmpty || _selectedId != null;
    if (ids.length >= 2) {
      _setBatch(ids);
      return;
    }
    _setBatch(const {});
    if (ids.length == 1) {
      final id = ids.single;
      if (id != _selectedId) open(id).ignore();
    } else if (wasSelected) {
      close().ignore();
    }
  }

  /// ⌘-click: adds [id] to the selection, or takes it out.
  void toggle(String id) {
    if (!_batchRowSet.contains(id)) return;
    final next = {..._current};
    if (!next.remove(id)) next.add(id);
    _anchor = _cursor = id;
    _apply(next);
  }

  /// The rows from [from] to [to], both included.
  Set<String> _range(String from, String to) {
    final a = _batchRows.indexOf(from);
    final b = _batchRows.indexOf(to);
    if (a < 0 || b < 0) return {to};
    final start = a < b ? a : b;
    final end = a < b ? b : a;
    return {for (var i = start; i <= end; i++) _batchRows[i]};
  }

  /// The row a range starts from: the last row clicked, or the open row.
  String? get _rangeAnchor {
    final anchor = _anchor;
    if (anchor != null && _batchRowSet.contains(anchor)) return anchor;
    final selected = _selectedId;
    return selected != null && _batchRowSet.contains(selected)
        ? selected
        : null;
  }

  /// Shift-click: selects the rows from the last row clicked (or the open
  /// row) to [id].
  void extendTo(String id) {
    if (!_batchRowSet.contains(id)) return;
    final anchor = _rangeAnchor;
    if (anchor == null) {
      _anchor = _cursor = id;
      _apply({id});
      return;
    }
    _anchor = anchor;
    _cursor = id;
    _apply(_range(anchor, id));
  }

  /// Shift+↓ / Shift+↑: moves the far end of the range [delta] rows. With
  /// nothing selected, selects the first row.
  void extendBy(int delta) {
    if (_batchRows.isEmpty) return;
    final anchor = _rangeAnchor;
    if (anchor == null) {
      final first = _batchRows.first;
      _anchor = _cursor = first;
      _apply({first});
      return;
    }
    final cursor = _cursor;
    final from = cursor != null && _batchRowSet.contains(cursor)
        ? cursor
        : anchor;
    final i = (_batchRows.indexOf(from) + delta).clamp(
      0,
      _batchRows.length - 1,
    );
    _anchor = anchor;
    _cursor = _batchRows[i];
    _apply(_range(anchor, _batchRows[i]));
  }

  /// ⌘A: selects every visible row.
  void selectAll() {
    if (_batchRows.isEmpty) return;
    _anchor = _batchRows.first;
    _cursor = _batchRows.last;
    _apply(_batchRows.toSet());
  }

  /// Esc and "Clear selection": nothing selected, the inspector closed.
  void clearBatch() {
    if (_batch.value.isEmpty) return;
    _anchor = _cursor = null;
    _apply(const {});
  }

  /// A plain click while rows are selected together: just [id], open in
  /// the inspector.
  Future<void> openOnly(String id) {
    _anchor = _cursor = id;
    _setBatch(const {});
    return id == _selectedId ? Future<void>.value() : open(id);
  }

  /// The row J and K move from while rows are selected together: the end
  /// of the range last extended, or the open row.
  String? get cursor {
    final cursor = _cursor;
    if (cursor != null && _batchRowSet.contains(cursor)) return cursor;
    return _selectedId;
  }

  /// Runs [action] on the batch's rows, keeping the batch (and so the
  /// panel) until it ends; the rows it took off the list then leave the
  /// batch, which opens the last one left or closes the inspector.
  Future<void> runBatch(Future<void> Function(List<String> ids) action) async {
    final ids = _batch.value.toList();
    if (ids.isEmpty) return;
    _batchBusy = true;
    try {
      await action(ids);
    } finally {
      _batchBusy = false;
      if (!_disposed) _reconcile();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _batch.dispose();
    super.dispose();
  }

  /// Shows [id] in the inspector. Completes once the inspector has switched,
  /// after saving the previous item's draft.
  Future<void> open(String id) => _onOpen(id);

  /// Closes the inspector, leaving the list.
  Future<void> close() => _onClose?.call() ?? Future<void>.value();

  /// Runs a list action on item [itemId] so it cannot fight the inspector.
  ///
  /// An action on another row runs at once. On the open item:
  /// - one that takes the item off the list ([removesItem]: complete,
  ///   delete) first moves the inspector to the neighbouring row, saving the
  ///   draft, and then acts on an item no editor holds. When it was the last
  ///   row, the inspector stays on it while the action runs and closes after.
  /// - any other action runs through the editor's
  ///   [ItemEditController.writeBeside], which saves the draft first, gives
  ///   [write] the saved row and reloads the editor afterwards, so the draft
  ///   neither drops nor later reverts the change.
  ///
  /// [write] receives that saved row, or null when the caller's own copy of
  /// the item is current. Undo keeps working: in the inspector layout the
  /// feedback goes to the app's messenger, which outlives the inspector.
  Future<void> run(
    BuildContext context,
    WidgetRef ref,
    String itemId,
    Future<void> Function(Item? latest) write, {
    bool removesItem = false,
  }) async {
    // With rows selected together no editor is open.
    if (itemId != _selectedId || batching) return write(null);
    final messenger = ScaffoldMessenger.of(context);
    final saveError = AppLocalizations.of(context).saveError;
    if (removesItem) {
      final next = neighbourOf(itemId);
      if (next != null) {
        await open(next);
        if (_selectedId != itemId) return write(null);
      }
    }
    final provider = itemEditControllerProvider(itemId);
    if (!ref.exists(provider)) return write(null);
    final ItemEditController controller;
    try {
      await ref.read(provider.future);
      controller = ref.read(provider.notifier);
    } on StateError {
      return write(null);
    }
    try {
      await controller.commit();
    } on Object {
      // The draft could not be saved: acting now would lose it.
      if (messenger.mounted) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(saveError)));
      }
      return;
    }
    // The action's own failures reach the caller, as without an inspector.
    await controller.writeBeside(write);
    if (removesItem && _selectedId == itemId) await close();
  }
}

/// Puts an [ItemListSelection] in reach of a list and its rows.
class ItemListSelectionScope extends InheritedWidget {
  const ItemListSelectionScope({
    required this.selection,
    required super.child,
    super.key,
  });

  final ItemListSelection selection;

  /// The enclosing selection, or null outside a desktop list (phones,
  /// tablets, and lists that only select beside an editor). Does not rebuild
  /// the caller when the selection moves; listen to the selection for that.
  static ItemListSelection? maybeOf(BuildContext context) => context
      .getInheritedWidgetOfExactType<ItemListSelectionScope>()
      ?.selection;

  @override
  bool updateShouldNotify(ItemListSelectionScope oldWidget) =>
      selection != oldWidget.selection;
}

/// Runs a list action on item [itemId]: through the enclosing
/// [ItemListSelection] beside the desktop inspector (see
/// [ItemListSelection.run]), and directly everywhere else, exactly as before.
/// [write] gets the editor's saved row when it went through the editor, and
/// null when the caller's own copy of the item is current. A [context] no
/// longer mounted (the list left while a picker was open) writes directly.
Future<void> runItemListAction(
  BuildContext context,
  WidgetRef ref,
  String itemId,
  Future<void> Function(Item? latest) write, {
  bool removesItem = false,
}) {
  if (!context.mounted) return write(null);
  final selection = ItemListSelectionScope.maybeOf(context);
  if (selection == null) return write(null);
  return selection.run(context, ref, itemId, write, removesItem: removesItem);
}
