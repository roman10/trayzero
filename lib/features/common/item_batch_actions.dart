import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/clock.dart';
import '../../domain/entities/entities.dart';
import '../../domain/item_invariants.dart';
import '../../l10n/gen/app_localizations.dart';
import '../item_edit/sections.dart';
import '../projects/project_picker.dart';
import 'batch_context_picker.dart';
import 'change_many_with_undo.dart';
import 'complete_with_undo.dart';
import 'delete_with_undo.dart';
import 'localized_dates.dart';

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

  /// A new day: Calendar items only.
  final bool reschedule;
  final bool someday;
  final bool nextActions;
}

/// One action on the rows selected together. [shortLabel] is for the phone's
/// bar, where [label] would push the next actions out of sight; an action that
/// [setsDate] comes early there, as the one most often wanted.
typedef ItemBatchAction = ({
  bool setsDate,
  IconData icon,
  String label,
  String shortLabel,
  bool destructive,
  Future<void> Function() onPressed,
});

/// What can be done to [items] at once, for the desktop's batch panel and the
/// phone's selection bar. Each action is offered only when every item's status
/// allows it ([BatchActionSet]); Delete asks first. Each change is one step
/// with one Undo for the whole batch.
class ItemBatchActions {
  const ItemBatchActions({
    required this.context,
    required this.ref,
    required this.items,
    required this.count,
    required this.run,
    this.moveToSection,
  });

  final BuildContext context;
  final WidgetRef ref;
  final List<Item> items;

  /// How many rows are selected; [items] may still be loading.
  final int count;

  /// Runs a change on the ids still selected when it starts, once any picker
  /// has closed.
  final Future<void> Function(Future<void> Function(List<String> ids) action)
  run;

  /// Files Someday items in a section, where the list has sections.
  final VoidCallback? moveToSection;

  List<ItemBatchAction> all() {
    final l = AppLocalizations.of(context);
    final can = BatchActionSet.of(items);
    ItemBatchAction action(
      IconData icon,
      String label,
      Future<void> Function() onPressed, {
      String? short,
      bool destructive = false,
      bool setsDate = false,
    }) => (
      setsDate: setsDate,
      icon: icon,
      label: label,
      shortLabel: short ?? label,
      destructive: destructive,
      onPressed: onPressed,
    );
    return [
      if (can.complete)
        action(Icons.check_circle_outline, l.complete, _complete),
      if (can.moveToProject)
        action(
          Icons.folder_outlined,
          l.projectPickerTitle,
          _moveToProject,
          short: l.project,
        ),
      if (moveToSection case final move?
          when items.isNotEmpty &&
              items.every((i) => i.status == ItemStatus.someday))
        action(
          Icons.drive_file_move_outlined,
          l.somedayMoveToSectionAction,
          () async => move(),
        ),
      if (can.setContext)
        action(
          Icons.alternate_email,
          l.batchSetContext,
          _setContext,
          short: l.contextSection,
        ),
      if (can.defer)
        action(
          Icons.event_available_outlined,
          l.deferUntilLabel,
          _defer,
          setsDate: true,
        ),
      if (can.reschedule)
        action(Icons.event_repeat, l.reschedule, _reschedule, setsDate: true),
      if (can.someday)
        action(
          Icons.cloud_outlined,
          l.batchMoveToSomeday,
          () => _file(ItemStatus.someday),
          short: l.someday,
        ),
      if (can.nextActions)
        action(
          Icons.checklist,
          l.batchMoveToNextActions,
          () => _file(ItemStatus.nextAction),
          short: l.nextAction,
        ),
      action(Icons.delete_outline, l.delete, _delete, destructive: true),
    ];
  }

  /// Saves [change] of every item in [items] as one step with one Undo,
  /// while the batch keeps the panel.
  Future<void> _changeAll(
    Item Function(Item item) change,
    String Function(int count) message,
  ) => run((ids) {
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

  Future<void> _complete() =>
      run((ids) => completeManyWithUndo(context, ref, ids));

  Future<void> _delete() async {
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
    await run((ids) => deleteManyWithUndo(context, ref, ids));
  }

  Future<void> _moveToProject() async {
    final pick = await showProjectPicker(
      context,
      newProjectAreaId: sharedAreaId(items),
    );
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
      (item) =>
          item.copyWith(projectId: projectId, clearProject: projectId == null),
      (count) => project == null
          ? l.batchDetachedSnackbar(count)
          : l.movedItemsSnackbar(count, project.title),
    );
  }

  Future<void> _setContext() async {
    final l = AppLocalizations.of(context);
    final picked = await pickBatchContext(context);
    if (picked == null || !context.mounted) return;
    final id = picked.id;
    await _changeAll(
      (item) => item.copyWith(contextId: id, clearContext: id == null),
      l.batchContextSetSnackbar,
    );
  }

  Future<void> _defer() async {
    final l = AppLocalizations.of(context);
    final picked = await pickDateOnly(context, ref);
    if (picked == null || !context.mounted) return;
    await _changeAll(
      (item) => item.copyWith(deferUntil: picked),
      l.batchDeferredSnackbar,
    );
  }

  /// Moves the batch to one day; each item keeps its own time, or stays all
  /// day.
  Future<void> _reschedule() async {
    final l = AppLocalizations.of(context);
    final day = await pickDateOnly(context, ref);
    if (day == null || !context.mounted) return;
    // Read again: a time changed while the picker was open is the one to
    // keep, and an item that left Calendar meanwhile is not moved.
    final stored = await ref.read(itemRepositoryProvider).getByIds([
      for (final item in items) item.id,
    ]);
    if (!context.mounted) return;
    final date = localizedDeferLabel(
      day,
      l,
      now: ref.read(clockProvider).now(),
    );
    await run((ids) {
      final picked = [
        for (final id in ids)
          if (stored[id] case final item?
              when item.status == ItemStatus.calendar)
            item,
      ];
      final timed = picked.any((item) => !item.dueIsDate);
      return changeManyWithUndo(
        context,
        ref,
        picked,
        change: (item) => moveCalendarItemToDay(item, day),
        message: (count) => timed
            ? l.batchRescheduledTimesKeptSnackbar(count, date)
            : l.batchRescheduledSnackbar(count, date),
      );
    });
  }

  Future<void> _file(ItemStatus status) {
    final l = AppLocalizations.of(context);
    final destination = status == ItemStatus.someday
        ? l.somedayMaybe
        : l.doViewNextActions;
    return _changeAll(
      (item) => changeItemStatus(item, status),
      (count) => l.movedItemsSnackbar(count, destination),
    );
  }
}
