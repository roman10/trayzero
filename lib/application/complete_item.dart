import '../core/clock.dart';
import '../core/home_widget_bridge.dart';
import '../core/notification_scheduler.dart';
import '../data/repositories/item_repository.dart';
import '../domain/entities/entities.dart';
import '../domain/recurrence/recurrence_policy.dart';
import '../domain/recurrence/successor_id.dart';
import 'save_item.dart';
import 'notification_canceller.dart';

final class ItemCompletion {
  const ItemCompletion({required this.spawnedRecurrenceId});

  final String? spawnedRecurrenceId;
}

/// Marks an item complete, cancels its outstanding reminders, and — when
/// the completed item is recurring — produces a fresh instance with the
/// dates advanced by the recurrence interval.
///
/// The completion and successor are persisted atomically before device
/// effects. [SaveItem] then reconciles the successor's reminders without
/// writing it a second time.
///
/// This is the only place "recurrence rollover" should live; everywhere
/// else, just call this use case.
final class CompleteItem {
  CompleteItem({
    required ItemRepository items,
    required NotificationScheduler scheduler,
    required Clock clock,
    required SaveItem saveItem,
  }) : _items = items,
       _scheduler = scheduler,
       _clock = clock,
       _saveItem = saveItem;

  final ItemRepository _items;
  final NotificationScheduler _scheduler;
  final Clock _clock;
  final SaveItem _saveItem;

  /// Returns the id of the freshly spawned recurrence instance, or `null`
  /// when the completed item was not recurring. Callers that offer an
  /// "undo" need this id so the spawned instance can be removed too.
  ///
  /// [at] backdates a completion that was queued earlier (a Today widget
  /// tap, ADR 0009) so recurrence advances from the tap, not from the
  /// drain. It is clamped to now.
  Future<String?> call(String id, {DateTime? at}) async =>
      (await complete(id, at: at))?.spawnedRecurrenceId;

  /// Returns null for a missing item, a completed item, or a project capture.
  Future<ItemCompletion?> complete(String id, {DateTime? at}) async {
    final completion = await write(id, at: at);
    if (completion == null) return null;
    await reconcileReminders(completion);
    return ItemCompletion(spawnedRecurrenceId: completion.successor?.id);
  }

  /// [complete] without its reminders, for use in a larger transaction. Call
  /// [reconcileReminders] with the result once that commits.
  Future<({Item original, Item? successor})?> write(String id, {DateTime? at}) {
    final now = _completionTime(at);
    return _items.completeWithSuccessor(
      id,
      now,
      (item) => _successor(item, now),
    );
  }

  Future<void> reconcileReminders(
    ({Item original, Item? successor}) completion,
  ) async {
    await NotificationCanceller(_scheduler).cancelAll([
      for (final salt in [1, 2, 3])
        notificationIdFor(completion.original.id, salt),
    ]);
    final next = completion.successor;
    if (next != null) await _saveItem.reconcileReminders(next);
  }

  Future<bool> applyWidgetAction(
    QueuedInboxAction command, {
    required bool today,
  }) async {
    final now = _completionTime(command.at);
    final affected = await _items.applyWidgetAction(
      today: today,
      command: command,
      completedAt: now,
      successorOf: (item) => _successor(item, now),
    );
    for (final id in affected) {
      final item = await _items.getById(id);
      if (item == null) {
        await NotificationCanceller(_scheduler).cancelAll([
          for (final salt in [1, 2, 3]) notificationIdFor(id, salt),
        ]);
      } else {
        await _saveItem.reconcileReminders(item);
      }
    }
    return affected.isNotEmpty;
  }

  DateTime _completionTime(DateTime? at) {
    final current = _clock.now();
    return at != null && at.isBefore(current) ? at : current;
  }

  Item? _successor(Item item, DateTime at) => nextRecurrenceOf(
    item,
    completedAt: at,
    newId: recurrenceSuccessorId(item.id),
  );
}

/// Deferred reopen of a previously completed item — e.g. from the item-edit
/// screen. Restores the item to the list it was on before completion and
/// persists through [SaveItem] so any due/defer reminders are re-armed. Any
/// recurrence instance spawned at completion time is intentionally left alone:
/// it has had time to become real work.
final class ReopenItem {
  ReopenItem({required ItemRepository items, required SaveItem saveItem})
    : _items = items,
      _saveItem = saveItem;
  final ItemRepository _items;
  final SaveItem _saveItem;

  Future<void> call(String id) async {
    final current = await _items.getById(id);
    if (current == null) return;
    final restored = current.previousStatus ?? ItemStatus.nextAction;
    await _saveItem(
      current.copyWith(
        status: restored,
        clearCompletedAt: true,
        clearPreviousStatus: true,
      ),
    );
  }
}

/// Immediate reversal of [CompleteItem], for the post-completion "Undo"
/// snackbar. Unlike [ReopenItem] this also removes the recurrence instance
/// that completion just spawned, so a misclick leaves no trace.
final class UndoComplete {
  UndoComplete({
    required ItemRepository items,
    required NotificationScheduler scheduler,
    required SaveItem saveItem,
  }) : _items = items,
       _scheduler = scheduler,
       _saveItem = saveItem;
  final ItemRepository _items;
  final NotificationScheduler _scheduler;
  final SaveItem _saveItem;

  Future<void> call(String id, {String? spawnedRecurrenceId}) async {
    if (spawnedRecurrenceId != null) {
      // The spawned instance was saved via SaveItem, so it may carry
      // Due:/Soon:/Ready: reminders. Cancel them before deleting the row, or
      // they'd fire for a record that no longer exists (mirrors DeleteItem).
      await NotificationCanceller(_scheduler).cancelAll([
        for (final salt in [1, 2, 3])
          notificationIdFor(spawnedRecurrenceId, salt),
      ]);
      await _items.delete(spawnedRecurrenceId);
    }
    final current = await _items.getById(id);
    if (current == null) return;
    final restored = current.previousStatus ?? ItemStatus.nextAction;
    await _saveItem(
      current.copyWith(
        status: restored,
        clearCompletedAt: true,
        clearPreviousStatus: true,
      ),
    );
  }
}
