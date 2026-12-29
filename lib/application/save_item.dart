import '../core/clock.dart';
import '../core/notification_intent.dart';
import '../core/notification_scheduler.dart';
import '../core/notification_strings.dart';
import '../data/repositories/item_repository.dart';
import '../domain/entities/entities.dart';
import '../domain/item_draft.dart';
import '../domain/item_invariants.dart';
import '../domain/sectioned_list.dart';
import '../domain/today_focus.dart';
import 'next_occurrence_reminders.dart';
import 'notification_canceller.dart';
import 'pending_snoozed_reminders.dart';
import 'reconcile_item_reminders.dart';
import 'reminder_inputs.dart';
import 'settle_reminders.dart';

/// The item a draft belongs to is deleted or in the Trash, for example by
/// another device while it was being edited. Saving again cannot succeed.
class ItemDeletedException implements Exception {
  const ItemDeletedException(this.itemId);

  final String itemId;

  @override
  String toString() => 'Item $itemId was deleted';
}

/// Persists an edited item and reconciles its due/defer reminders.
///
/// Schedules a notification when `dueAt` / `deferUntil` is set, cancels the
/// matching reminder when those fields are cleared. This is the single
/// authority for "item edits → scheduled reminders"; the reminder logic
/// itself lives in [reconcileItemReminders] so the launch re-arm
/// (`RearmItemReminders`) applies exactly the same rules.
final class SaveItem {
  SaveItem({
    required ItemRepository items,
    required NotificationScheduler scheduler,
    required Clock clock,
    int leadTimeMinutes = 0,
    int deferSurfaceMinutes = 540,
    NotificationStrings strings = NotificationStrings.english,
  }) : _items = items,
       _scheduler = scheduler,
       _clock = clock,
       _leadTimeMinutes = leadTimeMinutes,
       _deferSurfaceMinutes = deferSurfaceMinutes,
       _strings = strings;

  final ItemRepository _items;
  final NotificationScheduler _scheduler;
  final Clock _clock;
  final NotificationStrings _strings;

  /// Minutes before `dueAt` to fire an extra "Soon:" tickler. 0 = off.
  final int _leadTimeMinutes;

  /// Minutes-since-midnight at which a no-time (start-of-day) `deferUntil`
  /// fires its "Ready:" reminder (see `deferReminderAt`).
  final int _deferSurfaceMinutes;

  Future<Item> call(Item updated) async {
    // A save that changes nothing the reminders read skips the reconcile:
    // each schedule/cancel rewrites the plugin's whole schedule. No previous
    // version (new item) or a failed read keeps the full reconcile.
    Item? previous;
    try {
      previous = await _items.getById(updated.id);
    } catch (_) {
      previous = null;
    }
    final stamped = await write(updated);
    return _afterWrite(previous, stamped);
  }

  /// Existing rows only: throws [ItemDeletedException] for one deleted or
  /// trashed meanwhile. Sync cannot land between the read and the write.
  /// Keep device notification work outside the transaction.
  Future<Item> saveDraft(Item base, Item draft) async {
    final (previous, saved) = await _items.inTransaction(() async {
      final current = await _items.getById(base.id);
      if (current == null || current.status == ItemStatus.trashed) {
        throw ItemDeletedException(base.id);
      }
      final merged = rebaseItemDraft(base, draft, current);
      return (current, await write(merged));
    });
    return _afterWrite(previous, saved);
  }

  Future<Item> _afterWrite(Item? previous, Item stamped) async {
    if (previous != null && !reminderInputsChanged(previous, stamped)) {
      return stamped;
    }
    if (previous == null || reminderDatesChanged(previous, stamped)) {
      await reconcileReminders(stamped);
    } else {
      await _reconcileKeepingSnoozes(stamped);
    }
    return stamped;
  }

  /// Reconciles [item], whose dates did not change, without losing a Snooze:
  /// noting something on a task must not silence the reminder the user just
  /// asked to have again. The Snooze is set again with the new words and
  /// repeat (ADR 0034). A finished Item still loses it.
  Future<void> _reconcileKeepingSnoozes(Item item) async {
    if (item.dueAt == null && item.deferUntil == null) {
      return reconcileReminders(item);
    }
    Future<List<(int, NotificationPayload)>> read() async => snoozedRemindersOf(
      item.id,
      await _scheduler.getPendingNotifications(),
      now: _clock.now(),
    );
    final List<(int, NotificationPayload)> snoozed;
    try {
      snoozed = await read();
    } catch (_) {
      // Unreadable is treated as none, as before.
      return reconcileReminders(item);
    }
    await _reconcile(item, null, {for (final (id, _) in snoozed) id});
    if (snoozed.isEmpty || !canRemind(item)) return;
    // Read again: one the user cancelled meanwhile must not come back.
    for (final (id, old) in await read()) {
      final due = old.kind == NotificationKind.due;
      final payload = NotificationPayload(
        kind: old.kind,
        itemId: item.id,
        title: due
            ? _strings.dueTitle(item.title)
            : _strings.readyTitle(item.title),
        body: due ? item.notes ?? '' : _strings.readyBody,
        snoozedUntil: old.snoozedUntil,
        next: due
            ? nextOccurrenceSeed(
                item,
                strings: _strings,
                leadTimeMinutes: _leadTimeMinutes,
                deferSurfaceMinutes: _deferSurfaceMinutes,
              )
            : null,
        minutesOfDay: old.minutesOfDay,
        wholeDay: old.wholeDay,
      );
      await _scheduler.schedule(
        id: id,
        at: old.snoozedUntil!,
        title: payload.title,
        body: payload.body,
        payload: payload.encode(),
      );
    }
  }

  /// Saves [item] filed in section [sectionId] of [list] (or in a new
  /// section named [newSection]) in one step, as Clarify files a Reference
  /// or Someday item. Reminders are left to [reconcileStored], as in [write].
  Future<void> writeSectionFiling(
    Item item,
    SectionedList list,
    String? sectionId, {
    String? newSection,
  }) async {
    final stamped = enforceItemInvariants(
      item,
    ).copyWith(updatedAt: _clock.now());
    await _items.saveSectionFiling(
      stamped,
      list,
      sectionId,
      newSection: newSection,
    );
  }

  /// Normalise, stamp, and persist [updated] without touching reminders.
  /// For use cases that write it inside a larger transaction; they call
  /// [reconcileReminders] with the result once that transaction commits.
  Future<Item> write(Item updated) async {
    var stamped = enforceItemInvariants(
      updated,
    ).copyWith(updatedAt: _clock.now());
    // An Item entering a project (new, moved in, processed from the Inbox)
    // joins the end of its order. Keeping the old project's position would
    // let it jump ahead of the steps already queued. A capture can name its
    // project up front (quick capture `#Project`), so leaving the Inbox
    // counts as entering even when the project is unchanged.
    final projectId = stamped.projectId;
    if (projectId != null) {
      final existing = await _items.getById(stamped.id);
      final entering =
          existing == null ||
          existing.projectId != projectId ||
          (existing.status == ItemStatus.inbox &&
              stamped.status != ItemStatus.inbox);
      // Likewise a step moved to another section of its project joins the
      // end of that section (ADR 0015). A stale section, which the
      // repository drops, is no move.
      final sectionId = stamped.sectionId;
      final changingSection =
          existing != null &&
          !entering &&
          existing.sectionId != sectionId &&
          (sectionId == null || await _items.isSectionOf(sectionId, projectId));
      if (entering || changingSection) {
        stamped = stamped.copyWith(
          projectSortOrder: await _items.nextProjectOrder(projectId),
        );
      }
      // Sections belong to one project: moving to another leaves the old
      // project's section behind (ADR 0015). The repository also drops a
      // section that does not belong to the Item's project.
      if (existing != null &&
          existing.projectId != projectId &&
          stamped.sectionId == existing.sectionId) {
        stamped = stamped.copyWith(clearSection: true);
      }
    }
    return _items.saveEdit(stamped);
  }

  /// Saves all of [updated] as one step, then reconciles the reminders the
  /// save changed. A reminder failure is logged: the save stands.
  Future<void> saveMany(List<Item> updated) async {
    final changed = await writeMany(updated);
    await settleReminders(() => reconcileStored(changed));
  }

  /// [write] for all of [updated], in order, in one transaction: either all
  /// are saved or none. Returns the ids whose reminders the save changed; pass
  /// them to [reconcileStored] once this completes.
  Future<List<String>> writeMany(List<Item> updated) =>
      _items.inTransaction(() async {
        final changed = <String>[];
        for (final item in updated) {
          final previous = await _items.getById(item.id);
          final stamped = await write(item);
          if (previous == null || reminderInputsChanged(previous, stamped)) {
            changed.add(item.id);
          }
        }
        return changed;
      });

  /// Undo for [writeMany]: saves [originals], the items as they were before
  /// it, the same way. Today focus that the change dropped (its status could
  /// not hold it) comes back too; focus it left alone is not touched, since
  /// the user may have changed it meanwhile.
  Future<List<String>> restoreMany(List<Item> originals) =>
      _items.inTransaction(() async {
        final stored = await _items.getByIds([for (final i in originals) i.id]);
        final changed = await writeMany(originals);
        await _items.setFocusedAt({
          for (final original in originals)
            if (original.focusedAt case final focus?)
              if (stored[original.id] case final row?
                  when !canHoldFocus(row.status))
                original.id: focus,
        });
        return changed;
      });

  /// Makes the reminders of [ids] match the database, with one snapshot of
  /// the schedule for all of them. An id without a row loses its reminders.
  ///
  /// The pass may run after the change that asked for it has been reported,
  /// so an item can change again meanwhile. Each item is read again after its
  /// reminders are set, and settled once more if they went stale, so a late
  /// pass never leaves the reminders of an older version behind.
  ///
  /// One item's failure does not stop the others; the first is rethrown.
  Future<void> reconcileStored(Iterable<String> ids) async {
    final all = ids.toSet();
    if (all.isEmpty) return;
    final cancels = NotificationCanceller(_scheduler);
    final stored = await _items.getByIds(all);
    (Object, StackTrace)? failure;
    for (final id in all) {
      try {
        var item = stored[id];
        while (true) {
          if (item == null) {
            await cancels.cancelItem(id);
          } else {
            await _reconcile(item, cancels);
          }
          final latest = await _items.getById(id);
          final settled = item == null || latest == null
              ? item == latest
              : !reminderInputsChanged(item, latest);
          if (settled) break;
          item = latest;
        }
      } catch (e, st) {
        failure ??= (e, st);
      }
    }
    if (failure case (final error, final stack)) {
      Error.throwWithStackTrace(error, stack);
    }
  }

  /// Reconcile an already-persisted item without writing it again. Used
  /// after atomic completion has committed its recurrence successor.
  Future<void> reconcileReminders(Item item) => _reconcile(item, null);

  Future<void> _reconcile(
    Item item,
    NotificationCanceller? canceller, [
    Set<int> preserveIds = const {},
  ]) => reconcileItemReminders(
    item,
    scheduler: _scheduler,
    strings: _strings,
    now: _clock.now(),
    leadTimeMinutes: _leadTimeMinutes,
    deferSurfaceMinutes: _deferSurfaceMinutes,
    canceller: canceller,
    preserveNotificationIds: preserveIds,
  );
}
