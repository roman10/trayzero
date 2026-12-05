import '../core/notification_scheduler.dart';

/// Desktop retains item dates while system reminder delivery is unavailable.
class DisabledNotificationScheduler implements NotificationScheduler {
  const DisabledNotificationScheduler();

  @override
  Future<void> init() async {}

  @override
  Future<void> setLabels(NotificationLabels labels) async {}

  @override
  Future<NotificationPermission> permissionStatus() async =>
      NotificationPermission.permanentlyDenied;

  @override
  Future<NotificationPermission> requestPermission() => permissionStatus();

  @override
  Future<bool> canScheduleExactAlarms() async => true;

  @override
  Future<bool> requestExactAlarmsPermission() async => true;

  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
    String? channelId,
    String? channelName,
    ScheduleRepeat repeat = ScheduleRepeat.once,
    String? payload,
    Duration? timeoutAfter,
  }) async {}

  @override
  Future<void> cancel(int id) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<List<ActiveNotification>> getActiveNotifications() async => const [];

  @override
  Future<List<PendingNotification>> getPendingNotifications() async => const [];

  @override
  Stream<NotificationActionEvent> get responses => const Stream.empty();

  @override
  Future<NotificationActionEvent?> takeLaunchResponse() async => null;
}
