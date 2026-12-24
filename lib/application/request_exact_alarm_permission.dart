import 'package:flutter/foundation.dart';

import '../core/notification_scheduler.dart';
import '../core/result.dart';

/// Requests access to exact alarms when the platform supports that concept.
///
/// On Android 12+ this opens the system "Alarms & reminders" screen if needed.
final class RequestExactAlarmPermission {
  RequestExactAlarmPermission({
    required NotificationScheduler scheduler,
    Future<void> Function()? onRequested,
  }) : _scheduler = scheduler,
       _onRequested = onRequested;

  final NotificationScheduler _scheduler;

  /// Runs after the request returns (see [RearmOnPermissionGranted]); its
  /// failure never changes the request result.
  final Future<void> Function()? _onRequested;

  Future<Result<bool, String>> call() async {
    try {
      final result = await _scheduler.requestExactAlarmsPermission();
      try {
        await _onRequested?.call();
      } on Object catch (e, st) {
        debugPrint('[notif] re-arm after exact alarms FAILED: $e\n$st');
      }
      return Ok(result);
    } on Object catch (e) {
      return Err(e.toString());
    }
  }
}
