import '../core/clock.dart';
import '../core/notification_intent.dart';
import '../core/notification_scheduler.dart';
import 'complete_item.dart';
import 'move_item_to_next_actions.dart';

/// Turns one notification interaction into its effect.
///
/// All decisioning is pure ([decideNotificationResponse]); this use case
/// only performs the chosen effect, so the platform glue in `main.dart`
/// stays a one-liner and the mapping is unit-testable end to end.
///
/// [navigate] is injected (a go_router `.go`) rather than depending on the
/// router so this layer has no Flutter/UI import and tests can assert
/// navigation without a widget tree.
final class HandleNotificationResponse {
  HandleNotificationResponse({
    required NotificationScheduler scheduler,
    required CompleteItem completeItem,
    required MoveItemToNextActions moveToNextActions,
    required Clock clock,
    required void Function(String location) navigate,
  })  : _scheduler = scheduler,
        _completeItem = completeItem,
        _moveToNextActions = moveToNextActions,
        _clock = clock,
        _navigate = navigate;

  final NotificationScheduler _scheduler;
  final CompleteItem _completeItem;
  final MoveItemToNextActions _moveToNextActions;
  final Clock _clock;
  final void Function(String location) _navigate;

  /// [at] is when a journaled tap happened; null for one handled as it
  /// happens.
  Future<void> call(NotificationActionEvent event, {DateTime? at}) async {
    final payload = NotificationPayload.tryDecode(event.payload);
    if (payload == null) return;
    final decision = decideNotificationResponse(
      payload: payload,
      actionId: event.actionId,
      now: _clock.now(),
    );
    switch (decision) {
      case OpenScreen(:final location):
        _navigate(location);
      case RescheduleAt(payload: final p, :final at):
        // Item reminders re-arm under the same OS id so the Snooze replaces,
        // not duplicates, the original; standing reminders snooze under a
        // reserved id so their weekly repeat survives.
        if (event.id == null) return;
        await _scheduler.schedule(
          id: snoozeNotificationId(event.id!, p.kind),
          at: at,
          title: p.title,
          body: p.body,
          payload: p.encode(),
        );
      case CompleteItemDecision(:final itemId):
        final spawned = await _completeItem.call(itemId, at: at);
        // A Done from a closed app may have set the next occurrence's
        // reminders already (ADR 0031). A new occurrence has just set its
        // own; otherwise they follow the database, so an item changed,
        // completed elsewhere or removed since the tap does not keep them.
        if (payload.next != null && spawned == null) {
          await _completeItem.reconcileSuccessorReminders(itemId);
        }
      case MoveToNextActionsDecision(:final itemId):
        await _moveToNextActions.call(itemId);
    }
  }
}
