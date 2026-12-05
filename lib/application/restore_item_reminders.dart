import '../core/clock.dart';
import '../core/notification_scheduler.dart';
import '../core/notification_strings.dart';
import '../data/repositories/item_repository.dart';
import '../domain/entities/entities.dart';
import 'calendar_sync_service.dart';
import 'reconcile_item_reminders.dart';
import 'notification_canceller.dart';

/// Reconciles every restored Item, including completed/undated Items that
/// must cancel alarms previously scheduled by an overwritten local version.
class RestoreItemReminders {
  RestoreItemReminders({
    required this.items,
    required this.scheduler,
    required this.clock,
    required this.leadTimeMinutes,
    required this.deferSurfaceMinutes,
    this.strings = NotificationStrings.english,
  });
  final ItemRepository items;
  final NotificationScheduler scheduler;
  final Clock clock;
  final int leadTimeMinutes;
  final int deferSurfaceMinutes;
  final NotificationStrings strings;

  Future<void> call(List<String> ids) async {
    // One snapshot for the whole restore (see [NotificationCanceller]).
    final cancels = NotificationCanceller.withSnapshot(
      scheduler,
      await NotificationCanceller.snapshot(scheduler),
    );
    for (final id in ids.toSet()) {
      final item = await items.getById(id);
      if (item == null ||
          item.status == ItemStatus.done ||
          item.status == ItemStatus.trashed ||
          item.completedAt != null ||
          id.startsWith(CalendarSyncService.importedIdPrefix)) {
        await cancels.cancelAll([
          for (final salt in [1, 2, 3]) notificationIdFor(id, salt),
        ]);
        continue;
      }
      await reconcileItemReminders(
        item,
        scheduler: scheduler,
        strings: strings,
        now: clock.now(),
        leadTimeMinutes: leadTimeMinutes,
        deferSurfaceMinutes: deferSurfaceMinutes,
        canceller: cancels,
      );
    }
  }
}
