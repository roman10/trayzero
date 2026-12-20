import 'dart:convert';

import '../core/notification_intent.dart';
import '../core/notification_scheduler.dart';
import '../domain/recurrence/successor_id.dart';
import 'next_occurrence_reminders.dart';

// Reminder changes made while the app is not running, by the background
// isolates that handle a Done on a reminder and a tap on a home-screen widget
// (ADR 0031). Neither has the database: the next launch applies the change
// itself and reconciles the reminders against it.

/// Cancels [itemId]'s Due, Ready and Soon reminders, pending or showing,
/// under the current ids and the older scheme (`legacyNotificationIdFor`).
Future<void> cancelItemRemindersWhileClosed(
  String itemId,
  NotificationScheduler scheduler,
) async {
  for (final salt in [1, 2, 3]) {
    await scheduler.cancel(notificationIdFor(itemId, salt));
    // An updated app not yet launched still holds requests under the old
    // ids until the launch re-arm moves them.
    await scheduler.cancel(legacyNotificationIdFor(itemId, salt));
  }
}

/// A checkbox or Undo tap on a home-screen widget, as the widget hands it to
/// the background engine.
final class WidgetTap {
  const WidgetTap({required this.itemId, required this.undo, required this.at});

  final String itemId;

  /// Undo of an earlier completion tap, rather than a completion.
  final bool undo;
  final DateTime at;

  String encode() => jsonEncode({
    'id': itemId,
    'kind': undo ? 'undo' : 'done',
    'at': at.millisecondsSinceEpoch,
  });

  /// Null for anything malformed.
  static WidgetTap? tryDecode(String? raw) {
    if (raw == null) return null;
    try {
      final m = jsonDecode(raw);
      if (m is! Map) return null;
      final id = m['id'];
      final kind = m['kind'];
      final at = m['at'];
      if (id is! String || id.isEmpty || at is! int) return null;
      if (kind != 'done' && kind != 'undo') return null;
      return WidgetTap(
        itemId: id,
        undo: kind == 'undo',
        at: DateTime.fromMillisecondsSinceEpoch(at),
      );
    } catch (_) {
      return null;
    }
  }
}

/// What a widget tap does to reminders while the app is not running.
///
/// A completion cancels the item's reminders, as a Done on one of them
/// would, and sets a repeating item's next reminders from the next
/// occurrence a pending Due or Soon request carries
/// ([NotificationPayload.next]). Once both have fired there is none, and the
/// next launch sets them. An Undo cancels that occurrence's reminders again;
/// the item's own come back when the app next runs, when the widget queue is
/// drained and the item's reminders are reconciled (`CompleteItem.applyWidgetAction`).
///
/// The widget queue, not this, is the record of the tap. Nothing is
/// journaled here, so an Undo leaves nothing to complete later.
Future<void> settleWidgetTapReminders(
  WidgetTap tap, {
  required NotificationScheduler scheduler,
}) async {
  if (tap.undo) {
    final next = recurrenceSuccessorId(tap.itemId);
    for (final salt in [1, 2, 3]) {
      await scheduler.cancel(notificationIdFor(next, salt));
    }
    return;
  }
  List<PendingNotification> pending;
  try {
    pending = await scheduler.getPendingNotifications();
  } catch (_) {
    pending = const [];
  }
  NotificationPayload? seed;
  final strays = <int>{};
  for (final request in pending) {
    final payload = NotificationPayload.tryDecode(request.payload);
    if (payload == null || payload.itemId != tap.itemId) continue;
    // Any request of this item, whatever id scheme armed it.
    strays.add(request.id);
    if (seed == null &&
        payload.next != null &&
        (payload.kind == NotificationKind.due ||
            payload.kind == NotificationKind.soon)) {
      seed = payload;
    }
  }
  await cancelItemRemindersWhileClosed(tap.itemId, scheduler);
  for (final salt in [1, 2, 3]) {
    strays
      ..remove(notificationIdFor(tap.itemId, salt))
      ..remove(legacyNotificationIdFor(tap.itemId, salt));
  }
  for (final id in strays) {
    await scheduler.cancel(id);
  }
  if (seed != null) {
    await scheduleNextOccurrenceReminders(
      seed,
      tappedAt: tap.at,
      scheduler: scheduler,
    );
  }
}
