import '../core/due_status.dart';
import '../core/home_widget_bridge.dart';
import '../domain/daily_plan.dart';
import '../domain/entities/entities.dart';
import '../domain/recurrence/recurrence_policy.dart';
import '../domain/today_focus.dart';

/// Rows the snapshot carries. Native layouts show at most this many (the
/// large iOS widget); smaller layouts fold the rest into "+N more".
const todayWidgetMaxRows = 8;

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Pure: builds the Today widget snapshot (ADR 0009) from the focused-items
/// stream, which arrives in focus order. Lists open Items focused on the
/// current local day; carry-over is excluded, matching the Today list.
TodayWidgetSnapshot buildTodayWidgetSnapshot(
  List<Item> items,
  DateTime now, {
  bool priorityFirst = false,
  List<Item>? nextActions,
  List<Item>? waiting,
  List<Item>? calendar,
}) {
  final local = now.toLocal();
  final open = <Item>[];
  var done = 0;
  for (final item in items) {
    final completedAt = item.completedAt;
    if (completedAt != null || item.status == ItemStatus.done) {
      if (completedAt != null && _sameDay(completedAt.toLocal(), local)) {
        done++;
      }
      continue;
    }
    if (isFocusedToday(item, local)) open.add(item);
  }
  final ordered = priorityFirst ? highestPriorityFirst(open) : open;
  final shown = ordered.take(todayWidgetMaxRows).toList();
  return TodayWidgetSnapshot(
    day: DateTime(local.year, local.month, local.day),
    items: [for (final i in shown) (id: i.id, title: i.title)],
    priorityFirst: priorityFirst,
    more: open.length - shown.length,
    done: done,
    emptyPlan:
        nextActions != null &&
        waiting != null &&
        calendar != null &&
        !items.any((item) => isCarriedOver(item, local)) &&
        _planAfterFocus(open, nextActions, waiting, calendar, local).isEmpty,
  );
}

// Android can finish all the focused rows before Flutter runs again. Predict
// what the planner will offer then, including any available recurrence that
// a completion creates. The projected successor is never persisted.
DailyPlanSuggestions _planAfterFocus(
  List<Item> open,
  List<Item> nextActions,
  List<Item> waiting,
  List<Item> calendar,
  DateTime now,
) {
  final focusIds = open.map((item) => item.id).toSet();
  Item? afterCompletion(Item item) => focusIds.contains(item.id)
      ? nextRecurrenceOf(item, completedAt: now, newId: item.id)
      : item;
  return buildDailyPlan(
    band: calendar
        .map(afterCompletion)
        .whereType<Item>()
        .where(
          (item) => dueStatusOf(item.dueAt!, now).phase != DuePhase.upcoming,
        )
        .toList(),
    waiting: waiting.map(afterCompletion).whereType<Item>().toList(),
    nextActions: nextActions
        .map(afterCompletion)
        .whereType<Item>()
        .where((item) => item.deferUntil?.isAfter(now) != true)
        .toList(),
    now: now,
  );
}
