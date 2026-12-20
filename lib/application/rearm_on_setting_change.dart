import 'launch_item_rearm.dart';

/// Re-arms every item reminder as soon as a setting that times them changes:
/// the early reminder, or the hour for dates without a time. The launch pass
/// would do it too, but only at the next cold start, so an item could still
/// remind at the old hour.
final class RearmOnSettingChange {
  RearmOnSettingChange({
    required Future<void> Function() rearmItems,
    required LaunchItemRearmGate gate,
    required Future<String> Function() conditions,
  }) : _rearmItems = rearmItems,
       _gate = gate,
       _conditions = conditions;

  final Future<void> Function() _rearmItems;
  final LaunchItemRearmGate _gate;
  final Future<String> Function() _conditions;

  Future<void> _last = Future.value();

  /// Passes run one after another, each with the settings of its turn, so the
  /// latest choice is what remains scheduled. Nothing changed means no pass.
  /// A failed pass is not recorded: the next change or launch does it.
  Future<void> call() {
    final pass = _last.then((_) async {
      await _gate.runIfDue(await _conditions(), _rearmItems);
    });
    _last = pass.catchError((Object _) {});
    return pass;
  }
}
