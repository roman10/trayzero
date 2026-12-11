import '../core/clock.dart';
import '../core/notification_scheduler.dart';
import '../core/notification_strings.dart';
import '../data/repositories/item_repository.dart';
import '../domain/entities/entities.dart';
import '../domain/item_invariants.dart';
import '../domain/sectioned_list.dart';
import 'reconcile_item_reminders.dart';
import 'reminder_inputs.dart';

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
    if (previous != null && !reminderInputsChanged(previous, stamped)) {
      return stamped;
    }
    await reconcileReminders(stamped);
    return stamped;
  }

  /// Saves [item] filed in section [sectionId] of [list] (or in a new
  /// section named [newSection]) in one step, as Clarify files a Reference
  /// or Someday item.
  Future<void> saveSectionFiling(
    Item item,
    SectionedList list,
    String? sectionId, {
    String? newSection,
  }) async {
    final stamped = enforceItemInvariants(
      item,
    ).copyWith(updatedAt: _clock.now());
    final saved = await _items.saveSectionFiling(
      stamped,
      list,
      sectionId,
      newSection: newSection,
    );
    await reconcileReminders(saved);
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

  /// Reconcile an already-persisted item without writing it again. Used
  /// after atomic completion has committed its recurrence successor.
  Future<void> reconcileReminders(Item item) => reconcileItemReminders(
    item,
    scheduler: _scheduler,
    strings: _strings,
    now: _clock.now(),
    leadTimeMinutes: _leadTimeMinutes,
    deferSurfaceMinutes: _deferSurfaceMinutes,
  );
}
