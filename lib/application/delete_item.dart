import 'package:flutter/foundation.dart';

import '../core/notification_scheduler.dart';
import '../data/repositories/attachment_repository.dart';
import '../data/repositories/item_repository.dart';
import '../domain/entities/entities.dart';
import 'notification_canceller.dart';

/// Deletes an item, its attachment files, and any pending reminders.
///
/// Splitting this from the repo lets the orchestration cover three side
/// effects in one place: the row, the files on disk, and the scheduled
/// local notifications.
final class DeleteItem {
  DeleteItem({
    required ItemRepository items,
    required AttachmentRepository attachments,
    required NotificationScheduler scheduler,
  })  : _items = items,
        _attachments = attachments,
        _scheduler = scheduler;

  final ItemRepository _items;
  final AttachmentRepository _attachments;
  final NotificationScheduler _scheduler;

  Future<void> call(String id) => deleteMany([id]);

  /// Deletes all of [ids] (only those in Trash with [onlyTrashed]) in one
  /// transaction. Files and reminders follow once it has committed, so a
  /// failed delete never leaves an item without its files.
  Future<void> deleteMany(
    Iterable<String> ids, {
    bool onlyTrashed = false,
  }) async {
    final all = ids.toSet();
    if (all.isEmpty) return;
    final (deleted, attachments) = await _items.inTransaction(() async {
      final targets = onlyTrashed
          ? [
              for (final item in (await _items.getByIds(all)).values)
                if (item.status == ItemStatus.trashed) item.id,
            ]
          : all.toList();
      final attachments = await _attachments.deleteRowsForItems(targets);
      await _items.deleteAll(targets);
      return (targets, attachments);
    });
    for (final a in attachments) {
      try {
        await _attachments.deleteFileOf(a);
      } catch (e) {
        // The item is gone for good; the rest must still be cleaned up.
        debugPrint('[delete] attachment file not removed: $e');
      }
    }
    final cancels = NotificationCanceller(_scheduler);
    for (final id in deleted) {
      await cancels.cancelItem(id);
    }
  }
}
