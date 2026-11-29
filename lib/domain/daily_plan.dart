import 'entities/entities.dart';

/// Suggestions for the daily plan, one list per section (ADR 0007). Each
/// Item appears in at most one section, in section order.
class DailyPlanSuggestions {
  const DailyPlanSuggestions({
    required this.calendar,
    required this.waiting,
    required this.available,
    required this.nextActions,
  });

  final List<Item> calendar;
  final List<Item> waiting;
  final List<Item> available;
  final List<Item> nextActions;

  bool get isEmpty =>
      calendar.isEmpty &&
      waiting.isEmpty &&
      available.isEmpty &&
      nextActions.isEmpty;
}

/// Pure: builds the plan sections. [band] is the calendar due today or
/// overdue; [waiting] all open Waiting Items; [nextActions] the available
/// Next Actions. Ids in [exclude] (the carry-over section) are skipped.
DailyPlanSuggestions buildDailyPlan({
  required List<Item> band,
  required List<Item> waiting,
  required List<Item> nextActions,
  required DateTime now,
  Set<String> exclude = const {},
}) {
  final endOfToday = DateTime(now.year, now.month, now.day + 1);
  bool keep(Item i) => !exclude.contains(i.id);

  final followUps = waiting.where((i) {
    final at = i.deferUntil ?? i.dueAt;
    return keep(i) && at != null && at.toLocal().isBefore(endOfToday);
  }).toList();

  final available = <Item>[];
  final rest = <Item>[];
  for (final i in nextActions) {
    if (!keep(i)) continue;
    final defer = i.deferUntil;
    if (defer != null && _sameDay(defer.toLocal(), now)) {
      available.add(i);
    } else {
      rest.add(i);
    }
  }
  return DailyPlanSuggestions(
    calendar: band.where(keep).toList(),
    waiting: followUps,
    available: available,
    nextActions: rest,
  );
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
