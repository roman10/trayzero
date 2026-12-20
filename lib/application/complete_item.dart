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

/// A saved completion: the item as it was before, and the next occurrence it
/// created when the item repeats.
typedef WrittenCompletion = ({Item original, Item? successor});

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
  ///
  /// A late repeating item skips the repeats that were missed (ADR 0030),
  /// unless [catchUp] is false.
  Future<ItemCompletion?> complete(
    String id, {
    DateTime? at,
    bool catchUp = true,
  }) async {
    final completion = await write(id, at: at, catchUp: catchUp);
    if (completion == null) return null;
    await reconcileReminders(completion);
    return ItemCompletion(spawnedRecurrenceId: completion.successor?.id);
  }

  /// [complete] without its reminders, for use in a larger transaction. Call
  /// [reconcileReminders] with the result once that commits.
  Future<WrittenCompletion?> write(
    String id, {
    DateTime? at,
    bool catchUp = true,
  }) {
    final now = _completionTime(at);
    return _items.completeWithSuccessor(
      id,
      now,
      (item) => _successor(item, now, catchUp: catchUp),
    );
  }

  /// [write] for all of [ids], in order, in one transaction: either all are
  /// completed or none. Skips the ids [write] returns null for. Call
  /// [reconcileManyReminders] with the result afterwards.
  Future<List<WrittenCompletion>> writeMany(Iterable<String> ids) =>
      _items.inTransaction(
        () async => [for (final id in ids) ?await write(id)],
      );

  Future<void> reconcileReminders(WrittenCompletion completion) =>
      reconcileManyReminders([completion]);

  /// Retires the reminders of the completed items and sets their next
  /// occurrences', in one pass.
  Future<void> reconcileManyReminders(
    Iterable<WrittenCompletion> completions,
  ) => _saveItem.reconcileStored([
    for (final (:original, :successor) in completions) ...[
      original.id,
      ?successor?.id,
    ],
  ]);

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
    // Android settles a widget tap's reminders while the app is closed (ADR
    // 0031): it cancels the item's and sets its next occurrence's, and an
    // Undo cancels those again. Whatever this tap did here, applied,
    // undone or rejected, make both follow the database.
    final reconcile = {
      ...affected,
      command.id,
      recurrenceSuccessorId(command.id),
    };
    for (final id in reconcile) {
      final item = await _items.getById(id);
      if (item == null) {
        await NotificationCanceller(_scheduler).cancelItem(id);
      } else {
        await _saveItem.reconcileReminders(item);
      }
    }
    return affected.isNotEmpty;
  }

  /// Makes the reminders of [completedId]'s next occurrence match the
  /// database: its own when it exists, none when it does not. For reminders
  /// a Done from a closed app set before the item was completed here
  /// (ADR 0031).
  Future<void> reconcileSuccessorReminders(String completedId) async {
    final id = recurrenceSuccessorId(completedId);
    final successor = await _items.getById(id);
    if (successor != null) return _saveItem.reconcileReminders(successor);
    await NotificationCanceller(_scheduler).cancelItem(id);
  }

  DateTime _completionTime(DateTime? at) {
    final current = _clock.now();
    return at != null && at.isBefore(current) ? at : current;
  }

  Item? _successor(Item item, DateTime at, {bool catchUp = true}) =>
      nextRecurrenceOf(
        item,
        completedAt: at,
        newId: recurrenceSuccessorId(item.id),
        catchUp: catchUp,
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
  UndoComplete({required ItemRepository items, required SaveItem saveItem})
    : _items = items,
      _saveItem = saveItem;
  final ItemRepository _items;
  final SaveItem _saveItem;

  Future<void> call(String id, {String? spawnedRecurrenceId}) async =>
      reconcileReminders(await writeMany({id: spawnedRecurrenceId}));

  /// Reverses several completions, given as each item's id and the id of the
  /// occurrence it spawned, if any, in one transaction. Returns the ids to
  /// pass to [reconcileReminders] once this completes.
  Future<List<String>> writeMany(Map<String, String?> completions) =>
      _items.inTransaction(() async {
        final touched = <String>[];
        for (final MapEntry(key: id, value: spawnedId) in completions.entries) {
          if (spawnedId != null) {
            await _items.delete(spawnedId);
            touched.add(spawnedId);
          }
          final current = await _items.getById(id);
          if (current == null) continue;
          final restored = current.previousStatus ?? ItemStatus.nextAction;
          await _saveItem.write(
            current.copyWith(
              status: restored,
              clearCompletedAt: true,
              clearPreviousStatus: true,
            ),
          );
          touched.add(id);
        }
        return touched;
      });

  /// Re-arms the reopened items. A removed occurrence may carry
  /// Due:/Soon:/Ready: reminders, which are cancelled so they don't fire for
  /// a record that no longer exists.
  Future<void> reconcileReminders(List<String> touched) =>
      _saveItem.reconcileStored(touched);
}
