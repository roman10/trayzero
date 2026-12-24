import 'package:flutter/foundation.dart';

import '../core/notification_scheduler.dart';
import '../core/result.dart';

/// Requests the OS-level local-notification permission. Returns a [Result]
/// carrying the resulting [NotificationPermission] so callers can branch
/// between granted / still-denied / permanently-denied without throwing.
final class RequestNotificationPermission {
  RequestNotificationPermission({
    required NotificationScheduler scheduler,
    Future<void> Function()? onRequested,
  }) : _scheduler = scheduler,
       _onRequested = onRequested;

  final NotificationScheduler _scheduler;

  /// Runs after the prompt resolves (see [RearmOnPermissionGranted]); its
  /// failure never changes the request result.
  final Future<void> Function()? _onRequested;

  Future<Result<NotificationPermission, String>> call() async {
    try {
      final result = await _scheduler.requestPermission();
      try {
        await _onRequested?.call();
      } on Object catch (e, st) {
        debugPrint('[notif] re-arm after permission FAILED: $e\n$st');
      }
      return Ok(result);
    } on Object catch (e) {
      return Err(e.toString());
    }
  }
}
