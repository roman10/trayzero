import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/current_time.dart';
import '../../application/providers.dart';

/// Catch up time-dependent lists immediately when returning to the app, and
/// complete appointments that have ended (ADR 0016) on launch, on resume and
/// at each midnight refresh.
class TimeSensitiveItemsRefresher extends ConsumerStatefulWidget {
  const TimeSensitiveItemsRefresher({required this.child, super.key});
  final Widget child;

  @override
  ConsumerState<TimeSensitiveItemsRefresher> createState() =>
      _TimeSensitiveItemsRefresherState();
}

class _TimeSensitiveItemsRefresherState
    extends ConsumerState<TimeSensitiveItemsRefresher> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    ref.listenManual(currentTimeProvider, (_, _) => _completeAppointments());
    _completeAppointments();
    _listener = AppLifecycleListener(
      onResume: () {
        ref.read(currentTimeProvider.notifier).refresh();
      },
    );
  }

  void _completeAppointments() {
    unawaited(
      ref.read(completePastAppointmentsProvider)().catchError((Object e) {
        // Retried on the next resume; never block the UI on it.
        debugPrint('Completing past appointments failed: $e');
        return 0;
      }),
    );
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
