import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../domain/calendar_slot.dart';
import '../../domain/entities/entities.dart';
import '../../domain/item_invariants.dart';
import '../../l10n/gen/app_localizations.dart';
import '../item_edit/sections.dart';
import '../projects/project_picker.dart';
import 'adaptive_workspace.dart';
import 'change_many_with_undo.dart';
import 'complete_with_undo.dart';
import 'delete_with_undo.dart';
import 'item_list_selection.dart';

/// The batch panel's width at 1x text: the desktop inspector's least width.
const itemListBatchPanelWidth = 320.0;

/// The least width of a list beside the batch panel at 1x text, as beside
/// the inspector.
const _listMinWidth = 400.0;

/// A desktop list on its own with the batch panel beside it while rows are
/// selected together (see [ItemListSelection.batch]); just the list
/// otherwise. The list keeps its place in the tree either way, so its
/// scroll position and focus survive. In a window too narrow for both the
/// panel shows alone, as the inspector does.
///
/// With an item open, `ItemWorkspace` shows the panel in the inspector's
/// place instead.
class ItemListBatchPane extends StatelessWidget {
  const ItemListBatchPane({
    required this.selection,
    required this.child,
    super.key,
  });

  final ItemListSelection selection;
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Set<String>>(
    valueListenable: selection.batch,
    builder: (context, batch, _) => LayoutBuilder(
      builder: (context, constraints) {
        final batching = batch.isNotEmpty;
        final scale = math.max(
          1.0,
          MediaQuery.textScalerOf(context).scale(14) / 14,
        );
        final wide = hasWorkspaceRoom(
          context,
          constraints,
          primaryWidth: _listMinWidth,
          detailWidth: itemListBatchPanelWidth,
        );
        final double listWidth;
        if (!batching) {
          listWidth = constraints.maxWidth;
        } else if (wide) {
          listWidth =
              constraints.maxWidth - itemListBatchPanelWidth * scale - 1;
        } else {
          listWidth = 0;
        }
        final hidden = listWidth == 0;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: listWidth,
              child: Offstage(
                offstage: hidden,
                child: ExcludeFocus(excluding: hidden, child: child),
              ),
            ),
            if (batching) ...[
              SizedBox(
                width: hidden ? 0 : 1,
                child: ColoredBox(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              Expanded(
                child: FocusTraversalGroup(
                  child: Material(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    child: ItemListBatchPanel(selection: selection),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    ),
  );
}

/// What a batch can do, from the statuses of every item in it: an action
/// shows only when it is valid for all of them.
@immutable
class BatchActionSet {
  const BatchActionSet._({
    required this.complete,
    required this.moveToProject,
    required this.setContext,
    required this.defer,
    required this.reschedule,
    required this.someday,
    required this.nextActions,
  });

  factory BatchActionSet.of(List<Item> items) {
    bool all(Set<ItemStatus> statuses) =>
        items.isNotEmpty && items.every((i) => statuses.contains(i.status));
    return BatchActionSet._(
      complete: all(const {
        ItemStatus.nextAction,
        ItemStatus.waiting,
        ItemStatus.calendar,
        ItemStatus.someday,
      }),
      moveToProject: all(const {
        ItemStatus.nextAction,
        ItemStatus.waiting,
        ItemStatus.calendar,
        ItemStatus.someday,
      }),
      setContext: all(const {
        ItemStatus.nextAction,
        ItemStatus.waiting,
        ItemStatus.calendar,
        ItemStatus.someday,
      }),
      defer: all(const {ItemStatus.nextAction}),
      reschedule: all(const {ItemStatus.calendar}),
      someday: all(const {ItemStatus.nextAction, ItemStatus.waiting}),
      nextActions: all(const {ItemStatus.waiting, ItemStatus.someday}),
    );
  }

  final bool complete;
  final bool moveToProject;
  final bool setContext;

  /// Defer until a date: Next actions only.
  final bool defer;

  /// A new date and time: Calendar items only.
  final bool reschedule;
  final bool someday;
  final bool nextActions;
}

/// The inspector's content while two or more rows are selected together:
/// how many, and what to do to all of them at once. Each action is offered
/// only when every selected item's status allows it; Delete asks first.
/// Each change is one step with one Undo for the whole batch, as the
/// Inbox's bulk actions are.
class ItemListBatchPanel extends ConsumerWidget {
  const ItemListBatchPanel({required this.selection, super.key});

  final ItemListSelection selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ValueListenableBuilder<Set<String>>(
        valueListenable: selection.batch,
        builder: (context, batch, _) => _build(context, ref, batch.toList()),
      );

  Widget _build(BuildContext context, WidgetRef ref, List<String> ids) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = AppLocalizations.of(context);
    final byId = {
      for (final item
          in ref.watch(reviewItemsProvider).valueOrNull ?? const <Item>[])
        item.id: item,
    };
    final items = [for (final id in ids) ?byId[id]];
    final can = BatchActionSet.of(items);
    final count = ids.length;
    // The list's sections, where it has them (Someday / Maybe, ADR 0025).
    final moveToSection = selection.moveToSection;

    Widget action(
      IconData icon,
      String label,
      Future<void> Function() onPressed, {
      Color? color,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          alignment: AlignmentDirectional.centerStart,
          foregroundColor: color,
          minimumSize: const Size.fromHeight(40),
        ),
        onPressed: () => onPressed(),
        icon: Icon(icon, size: 18),
        label: Text(label),
      ),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l.batchActionsLabel(count),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                l.selectionCountTitle(count),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (can.complete)
              action(
                Icons.check_circle_outline,
                l.complete,
                () => _complete(context, ref),
              ),
            if (can.moveToProject)
              action(
                Icons.folder_outlined,
                l.projectPickerTitle,
                () => _moveToProject(context, ref, items),
              ),
            if (moveToSection != null &&
                items.isNotEmpty &&
                items.every((i) => i.status == ItemStatus.someday))
              action(
                Icons.drive_file_move_outlined,
                l.somedayMoveToSectionAction,
                () async => moveToSection(selection.batch.value.toList()),
              ),
            if (can.setContext)
              action(
                Icons.alternate_email,
                l.batchSetContext,
                () => _setContext(context, ref, items),
              ),
            if (can.defer)
              action(
                Icons.event_available_outlined,
                l.deferUntilLabel,
                () => _defer(context, ref, items),
              ),
            if (can.reschedule)
              action(
                Icons.event_repeat,
                l.reschedule,
                () => _reschedule(context, ref, items),
              ),
            if (can.someday)
              action(
                Icons.cloud_outlined,
                l.batchMoveToSomeday,
                () => _file(context, ref, items, ItemStatus.someday),
              ),
            if (can.nextActions)
              action(
                Icons.checklist,
                l.batchMoveToNextActions,
                () => _file(context, ref, items, ItemStatus.nextAction),
              ),
            action(
              Icons.delete_outline,
              l.delete,
              () => _delete(context, ref),
              color: scheme.error,
            ),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: selection.clearBatch,
                child: Text(l.batchClearSelection),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Saves [change] of every item in [items] as one step with one Undo,
  /// while the batch keeps the panel.
  Future<void> _changeAll(
    BuildContext context,
    WidgetRef ref,
    List<Item> items,
    Item Function(Item item) change,
    String Function(int count) message,
  ) => selection.runBatch((ids) {
    final picked = [
      for (final item in items)
        if (ids.contains(item.id)) item,
    ];
    return changeManyWithUndo(
      context,
      ref,
      picked,
      change: change,
      message: message,
    );
  });

  Future<void> _complete(BuildContext context, WidgetRef ref) =>
      selection.runBatch((ids) => completeManyWithUndo(context, ref, ids));

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final count = selection.batch.value.length;
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.deleteItemsConfirmTitle(count)),
        content: Text(l.batchDeleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await selection.runBatch((ids) => deleteManyWithUndo(context, ref, ids));
  }

  Future<void> _moveToProject(
    BuildContext context,
    WidgetRef ref,
    List<Item> items,
  ) async {
    final pick = await showProjectPicker(context);
    if (pick == null || !context.mounted) return;
    final projectId = switch (pick) {
      ProjectPickNone() => null,
      ProjectPickId(:final id) => id,
    };
    final l = AppLocalizations.of(context);
    final project = projectId == null
        ? null
        : ref
              .read(projectsProvider)
              .valueOrNull
              ?.where((p) => p.id == projectId)
              .firstOrNull;
    await _changeAll(
      context,
      ref,
      items,
      (item) =>
          item.copyWith(projectId: projectId, clearProject: projectId == null),
      (count) => project == null
          ? l.batchDetachedSnackbar(count)
          : l.movedItemsSnackbar(count, project.title),
    );
  }

  Future<void> _setContext(
    BuildContext context,
    WidgetRef ref,
    List<Item> items,
  ) async {
    final l = AppLocalizations.of(context);
    final contexts = ref.read(contextsProvider).valueOrNull ?? const [];
    final picked = await showDialog<({String? id})>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(l.batchSetContext),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(dialogContext, (id: null)),
            child: Text(l.filterNoContext),
          ),
          for (final c in contexts)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, (id: c.id)),
              child: Text(c.name),
            ),
        ],
      ),
    );
    if (picked == null || !context.mounted) return;
    final id = picked.id;
    await _changeAll(
      context,
      ref,
      items,
      (item) => item.copyWith(contextId: id, clearContext: id == null),
      l.batchContextSetSnackbar,
    );
  }

  Future<void> _defer(
    BuildContext context,
    WidgetRef ref,
    List<Item> items,
  ) async {
    final l = AppLocalizations.of(context);
    final picked = await pickDateOnly(context, ref);
    if (picked == null || !context.mounted) return;
    await _changeAll(
      context,
      ref,
      items,
      (item) => item.copyWith(deferUntil: picked),
      l.batchDeferredSnackbar,
    );
  }

  Future<void> _reschedule(
    BuildContext context,
    WidgetRef ref,
    List<Item> items,
  ) async {
    final l = AppLocalizations.of(context);
    // All-day items keep their days; any timed item asks for a time too.
    final allDay = items.every(isAllDayCalendarItem);
    final picked = allDay
        ? await pickDateOnly(context, ref)
        : await pickDateTime(context, ref);
    if (picked == null || !context.mounted) return;
    await _changeAll(
      context,
      ref,
      items,
      (item) => item.copyWith(dueAt: picked, isAllDay: allDay),
      l.batchRescheduledSnackbar,
    );
  }

  Future<void> _file(
    BuildContext context,
    WidgetRef ref,
    List<Item> items,
    ItemStatus status,
  ) {
    final l = AppLocalizations.of(context);
    final destination = status == ItemStatus.someday
        ? l.somedayMaybe
        : l.doViewNextActions;
    return _changeAll(
      context,
      ref,
      items,
      (item) => changeItemStatus(item, status),
      (count) => l.movedItemsSnackbar(count, destination),
    );
  }
}
