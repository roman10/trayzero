import 'package:flutter/foundation.dart';

final _running = <Future<void>>{};

/// Runs [pass], the reminder work of a change that is already saved.
///
/// Never fails: the change is durable whatever the notification plugin does,
/// so a failure is logged instead of being reported as a failed save or
/// holding back its Undo.
Future<void> settleReminders(Future<void> Function() pass) async {
  final running = _settle(pass);
  _running.add(running);
  try {
    await running;
  } finally {
    _running.remove(running);
  }
}

Future<void> _settle(Future<void> Function() pass) async {
  try {
    await pass();
  } catch (e, st) {
    debugPrint('[notif] reminders of a saved change FAILED: $e\n$st');
  }
}

/// Completes once no [settleReminders] pass is running, or after [limit]:
/// quitting waits for the reminders of the last changes, but a notification
/// plugin that hangs cannot keep the app open.
Future<void> remindersSettled({
  Duration limit = const Duration(seconds: 2),
}) async {
  if (_running.isEmpty) return;
  await Future.wait(_running).timeout(limit, onTimeout: () => const []);
}
