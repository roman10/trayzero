import 'entities/entities.dart';
import 'today_focus.dart';

/// Minutes an Item is expected to take: its explicit estimate, else 2 for a
/// two-minute task, else unknown. The one rule shared by planning rows and
/// Today's total so the two never disagree.
int? estimatedMinutes(Item item) =>
    item.timeEstimateMinutes ?? (item.isTwoMin ? 2 : null);

/// Total estimated time of a set of open Items, and how many have none.
class EstimateTotal {
  const EstimateTotal({required this.minutes, required this.withoutEstimate});

  /// Sum of [estimatedMinutes] over the open Items that have one.
  final int minutes;

  /// Open Items with no estimate (not counted in [minutes]).
  final int withoutEstimate;

  /// Whether there is a total worth showing. "0 min" says nothing, so a set
  /// without any (non-zero) estimate shows no total at all.
  bool get hasEstimate => minutes > 0;
}

/// Sums [estimatedMinutes] over the open [items]. Done, trashed and other
/// non-focusable Items are skipped, so only work still ahead counts.
EstimateTotal totalEstimate(Iterable<Item> items) {
  var minutes = 0;
  var without = 0;
  for (final item in items) {
    if (!canFocus(item)) continue;
    final m = estimatedMinutes(item);
    if (m == null) {
      without++;
    } else {
      minutes += m;
    }
  }
  return EstimateTotal(minutes: minutes, withoutEstimate: without);
}
