import 'launch_item_rearm.dart';

/// Re-arms every reminder when the device's time zone changed while the app
/// stayed in memory (ADR 0032): a date's reminder belongs at the morning hour
/// of its day where the device now is, and the weekly nudges at their local
/// hour. A launch does the same through [LaunchItemRearmGate], which is
/// recorded here so the next one does not repeat the pass. A resume in the
/// same zone costs one zone lookup.
final class RearmOnTimeZoneChange {
  RearmOnTimeZoneChange({
    required void Function() refreshLists,
    required Future<void> Function() rearmItems,
    required Future<void> Function() rearmStanding,
    required LaunchItemRearmGate gate,
    required Future<String> Function() conditions,
  }) : _refreshLists = refreshLists,
       _rearmItems = rearmItems,
       _rearmStanding = rearmStanding,
       _gate = gate,
       _conditions = conditions;

  /// Makes open screens read their rows again. A `DateTime` already in
  /// memory keeps the clock time of the zone it was made in, so without this
  /// they show the old zone's times until a restart.
  final void Function() _refreshLists;
  final Future<void> Function() _rearmItems;
  final Future<void> Function() _rearmStanding;
  final LaunchItemRearmGate _gate;
  final Future<String> Function() _conditions;

  bool _due = false;
  Future<void>? _running;

  /// [refreshZone] follows the device's zone and says whether it changed.
  Future<void> call(Future<bool> Function() refreshZone) =>
      _running ??= _run(refreshZone).whenComplete(() => _running = null);

  Future<void> _run(Future<bool> Function() refreshZone) async {
    if (await refreshZone()) {
      _due = true;
      _refreshLists();
    }
    if (!_due) return;
    await _rearmItems();
    await _rearmStanding();
    await _gate.record(await _conditions());
    // Only after success, so a failed pass is retried by the next resume.
    _due = false;
  }
}
