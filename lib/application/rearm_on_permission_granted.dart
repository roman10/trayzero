import '../core/notification_scheduler.dart';
import 'launch_item_rearm.dart';

/// Re-arms every reminder when delivery becomes possible while the app runs.
///
/// A reminder saved before the notification prompt (or before exact alarms
/// were allowed) is refused or degraded by the OS, and nothing else retries
/// it until the next launch. [observe] remembers the last permission state
/// and runs the full pass only on a real not-allowed → allowed transition,
/// never on a plain resume: on Android every schedule call rewrites the
/// plugin's whole saved schedule. The launch gate is updated afterwards so
/// the next launch does not repeat the pass.
final class RearmOnPermissionGranted {
  RearmOnPermissionGranted({
    required NotificationScheduler scheduler,
    required Future<void> Function() rearmItems,
    required Future<void> Function() rearmStanding,
    required LaunchItemRearmGate gate,
    required Future<String> Function() conditions,
  }) : _scheduler = scheduler,
       _rearmItems = rearmItems,
       _rearmStanding = rearmStanding,
       _gate = gate,
       _conditions = conditions;

  final NotificationScheduler _scheduler;
  final Future<void> Function() _rearmItems;
  final Future<void> Function() _rearmStanding;
  final LaunchItemRearmGate _gate;
  final Future<String> Function() _conditions;

  bool? _notificationsOn;
  bool? _exactOn;
  Future<void>? _running;

  /// Reads the current state. The first call only records a baseline (the
  /// launch pass covers whatever was true then); later calls re-arm when
  /// either permission turned on since the previous successful call.
  Future<void> observe() {
    final running = _running;
    if (running != null) return running;
    return _running = _observe().whenComplete(() => _running = null);
  }

  Future<void> _observe() async {
    final notifications =
        await _scheduler.permissionStatus() == NotificationPermission.granted;
    final exact = await _scheduler.canScheduleExactAlarms();
    final gained =
        (notifications && _notificationsOn == false) ||
        (exact && _exactOn == false);
    if (gained) {
      await _rearmItems();
      await _rearmStanding();
      await _gate.record(await _conditions());
    }
    // Only after success, so a failed pass is retried by the next observe.
    _notificationsOn = notifications;
    _exactOn = exact;
  }
}
