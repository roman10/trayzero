import 'package:flutter/foundation.dart';

/// List entrance animations play only the first time a list is shown after
/// launch. Tab screens are rebuilt on every switch, and replaying a staggered
/// slide-in each time made the app feel slow.
abstract final class ListEntrance {
  static final _shown = <String>{};

  /// True the first time [list] is shown since launch.
  static bool claim(String list) => _shown.add(list);

  /// Rows past this index start together, so a row built late (for example
  /// after a restored scroll position) is not held back.
  static const maxStaggerPosition = 10;

  @visibleForTesting
  static void reset() => _shown.clear();
}
