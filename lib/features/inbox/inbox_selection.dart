import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/entities.dart';
import '../../domain/item_invariants.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/batch_context_picker.dart';
import '../common/change_many_with_undo.dart';
import '../common/complete_with_undo.dart';
import '../common/delete_with_undo.dart';
import '../common/gtd_workflow_diagram.dart';
import '../common/keyboard_shortcut_actions.dart';
import '../projects/project_picker.dart';
import '../shell/desktop_toolbar.dart' show ShellAppBar;

/// The Inbox rows picked for a bulk action, and whether picking is on.
///
/// The Inbox page owns one, so a selection survives the page changing
/// between its list and the desktop Clarify workbench as the window
/// resizes; the workbench at `/process` makes its own.
class InboxSelection extends ChangeNotifier {
  bool _active = false;
  final _ids = <String>{};

  /// Whether the rows show check circles and a click picks a row.
  bool get active => _active;

  /// The picked rows, in no order.
  Set<String> get ids => Set.unmodifiable(_ids);

  int get count => _ids.length;

  bool contains(String id) => _ids.contains(id);

  /// Starts picking, with [firstId] picked when given.
  void enter([String? firstId]) {
    _active = true;
    if (firstId != null) _ids.add(firstId);
    notifyListeners();
  }

  /// Starts picking with every row of [list] picked.
  void enterWith(List<Item> list) {
    _active = true;
    _ids
      ..clear()
      ..addAll(list.map((i) => i.id));
    notifyListeners();
  }

  void exit() {
    if (!_active && _ids.isEmpty) return;
    _active = false;
    _ids.clear();
    notifyListeners();
  }

  void toggle(String id) {
    if (!_ids.remove(id)) _ids.add(id);
    notifyListeners();
  }

  /// Picks every row of [list], or none when all are picked already.
  void toggleAll(List<Item> list) {
    if (allPicked(list)) {
      _ids.clear();
    } else {
      _ids
        ..clear()
        ..addAll(list.map((i) => i.id));
    }
    notifyListeners();
  }

  /// Whether every row of [list] is picked.
  bool allPicked(List<Item> list) => list.every((i) => _ids.contains(i.id));

  /// Drops picks for rows a filter now hides: only [list] shows.
  void keepOnly(List<Item> list) {
    final before = _ids.length;
    retain(list);
    if (_ids.length != before) notifyListeners();
  }

  /// Drops picks for rows that left the inbox, so the count and every bulk
  /// action stay in step with the list. Called while the list builds, so it
  /// does not notify.
  void retain(List<Item> list) {
    final ids = {for (final item in list) item.id};
    _ids.removeWhere((id) => !ids.contains(id));
  }

  /// The picked rows of [list], in its order.
  List<Item> pickedIn(List<Item> list) => [
    for (final item in list)
      if (_ids.contains(item.id)) item,
  ];
}

// Each bulk action leaves picking first, so a second click can't run the
// batch twice (a repeat completion spawns no successor, so its Undo would
// orphan the first run's recurrence instances). Each acts on the picked rows
// of the list shown, never on one that a filter hides.

Future<void> deleteInboxSelection(
  BuildContext context,
  WidgetRef ref,
  InboxSelection selection,
  List<Item> list,
) async {
  final ids = [for (final item in selection.pickedIn(list)) item.id];
  if (ids.isEmpty) return;
  selection.exit();
  await deleteManyWithUndo(context, ref, ids);
}

Future<void> completeInboxSelection(
  BuildContext context,
  WidgetRef ref,
  InboxSelection selection,
  List<Item> list,
) async {
  final ids = [for (final item in selection.pickedIn(list)) item.id];
  if (ids.isEmpty) return;
  selection.exit();
  await completeManyWithUndo(context, ref, ids);
}

/// Puts the picked rows under a project. They stay in the Inbox, still to
/// clarify.
Future<void> moveInboxSelection(
  BuildContext context,
  WidgetRef ref,
  InboxSelection selection,
  List<Item> list,
) async {
  final picked = selection.pickedIn(list);
  if (picked.isEmpty) return;
  final pick = await showProjectPicker(
    context,
    newProjectAreaId: sharedAreaId(picked),
    allowNone: false,
  );
  if (pick == null) return;
  final projectId = switch (pick) {
    ProjectPickNone() => null,
    ProjectPickId(:final id) => id,
  };
  if (projectId == null || !context.mounted) return;
  final l10n = AppLocalizations.of(context);
  selection.exit();
  await changeManyWithUndo(
    context,
    ref,
    picked,
    change: (i) => i.copyWith(projectId: projectId),
    message: l10n.linkedInboxItemsSnackbar,
  );
}

/// Sets one context on the picked rows, or clears it. They stay in the Inbox,
/// still to clarify.
Future<void> setInboxSelectionContext(
  BuildContext context,
  WidgetRef ref,
  InboxSelection selection,
  List<Item> list,
) async {
  final picked = selection.pickedIn(list);
  if (picked.isEmpty) return;
  final pick = await pickBatchContext(context);
  if (pick == null || !context.mounted) return;
  final id = pick.id;
  final l10n = AppLocalizations.of(context);
  selection.exit();
  await changeManyWithUndo(
    context,
    ref,
    picked,
    change: (i) => i.copyWith(contextId: id, clearContext: id == null),
    message: l10n.batchContextSetSnackbar,
  );
}

/// Files the picked rows as [status], named [destination] in the snackbar.
Future<void> fileInboxSelection(
  BuildContext context,
  WidgetRef ref,
  InboxSelection selection,
  List<Item> list,
  ItemStatus status,
  String destination,
) async {
  final picked = selection.pickedIn(list);
  if (picked.isEmpty) return;
  final l10n = AppLocalizations.of(context);
  selection.exit();
  await changeManyWithUndo(
    context,
    ref,
    picked,
    change: (i) => changeItemStatus(i, status),
    message: (count) => l10n.movedItemsSnackbar(count, destination),
  );
}

/// The Inbox page's bar: its title with Select, the GTD guide and Search,
/// or, while rows are picked, their count with Cancel, Delete and Select
/// all. [title] replaces "Inbox" (the workbench at `/process`), and
/// [implyLeading] keeps a Back button where the page was pushed.
PreferredSizeWidget inboxAppBar(
  BuildContext context,
  WidgetRef ref, {
  required InboxSelection selection,
  required List<Item> items,
  String? title,
  bool implyLeading = true,
  bool showActions = true,
}) {
  final l10n = AppLocalizations.of(context);
  if (selection.active) {
    final picked = selection.pickedIn(items).length;
    return AppBar(
      leading: IconButton(
        tooltip: l10n.cancel,
        icon: const Icon(Icons.close),
        onPressed: selection.exit,
      ),
      title: Text(l10n.selectionCountTitle(picked)),
      actions: [
        IconButton(
          tooltip: l10n.delete,
          icon: const Icon(Icons.delete_outline),
          onPressed: picked == 0
              ? null
              : () => deleteInboxSelection(context, ref, selection, items),
        ),
        TextButton(
          onPressed: () => selection.toggleAll(items),
          child: Text(
            selection.allPicked(items) ? l10n.selectNone : l10n.selectAll,
          ),
        ),
      ],
    ).inShell(context);
  }
  return AppBar(
    title: Text(title ?? l10n.inbox),
    automaticallyImplyLeading: implyLeading,
    actions: !showActions
        ? null
        : [
            if (items.isNotEmpty)
              IconButton(
                tooltip: l10n.select,
                icon: const Icon(Icons.checklist),
                onPressed: selection.enter,
              ),
            IconButton(
              tooltip: l10n.howGtdWorks,
              icon: const Icon(Icons.help_outline),
              onPressed: () =>
                  showGtdWorkflowSheet(context, highlight: GtdStage.capture),
            ),
            SearchShortcutButton(onPressed: () => context.push('/search')),
          ],
  ).inShell(context);
}

/// The bulk actions, each with its icon and label, in the order the bars
/// show them.
List<({IconData icon, String label, VoidCallback onPressed})> _bulkActions(
  BuildContext context,
  WidgetRef ref,
  InboxSelection selection,
  List<Item> list,
) {
  final l10n = AppLocalizations.of(context);
  return [
    (
      icon: Icons.task_alt,
      label: l10n.done,
      onPressed: () => completeInboxSelection(context, ref, selection, list),
    ),
    (
      icon: Icons.folder_outlined,
      label: l10n.project,
      onPressed: () => moveInboxSelection(context, ref, selection, list),
    ),
    (
      icon: Icons.alternate_email,
      label: l10n.contextSection,
      onPressed: () => setInboxSelectionContext(context, ref, selection, list),
    ),
    (
      icon: Icons.schedule,
      label: l10n.someday,
      onPressed: () => fileInboxSelection(
        context,
        ref,
        selection,
        list,
        ItemStatus.someday,
        l10n.someday,
      ),
    ),
    (
      icon: Icons.bolt_outlined,
      label: l10n.nextAction,
      onPressed: () => fileInboxSelection(
        context,
        ref,
        selection,
        list,
        ItemStatus.nextAction,
        l10n.nextAction,
      ),
    ),
  ];
}

/// The bulk actions as a bar under the Inbox list (phones, tablets, and
/// desktop windows without room for the Clarify workbench).
class InboxSelectionActionBar extends ConsumerWidget {
  const InboxSelectionActionBar({
    required this.selection,
    required this.items,
    super.key,
  });

  final InboxSelection selection;
  final List<Item> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = selection.pickedIn(items).isNotEmpty;
    return BottomAppBar(
      // Keep one readable line of enlarged text without taking most of a
      // short window. Horizontal scrolling preserves every action and label.
      height: 56 + MediaQuery.textScalerOf(context).scale(14) * 1.5,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final action in _bulkActions(context, ref, selection, items))
              TextButton.icon(
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: enabled ? action.onPressed : null,
                icon: Icon(action.icon, size: 22),
                label: Text(action.label),
              ),
          ],
        ),
      ),
    );
  }
}

/// The bulk actions where the desktop Clarify workbench shows the item being
/// clarified, while rows are picked: picking replaces clarifying until it
/// ends.
class InboxBulkActionsPanel extends ConsumerWidget {
  const InboxBulkActionsPanel({
    required this.selection,
    required this.items,
    super.key,
  });

  final InboxSelection selection;
  final List<Item> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final picked = selection.pickedIn(items).length;
    final enabled = picked > 0;
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 24, 32, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.selectionCountTitle(picked),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final action in _bulkActions(
                  context,
                  ref,
                  selection,
                  items,
                ))
                  OutlinedButton.icon(
                    onPressed: enabled ? action.onPressed : null,
                    icon: Icon(action.icon, size: 18),
                    label: Text(action.label),
                  ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: scheme.error,
                  ),
                  onPressed: enabled
                      ? () =>
                            deleteInboxSelection(context, ref, selection, items)
                      : null,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: Text(l10n.delete),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
