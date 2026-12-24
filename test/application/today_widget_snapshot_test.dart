import 'package:cleartray/application/today_widget_snapshot.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

/// The Today widget snapshot (ADR 0009).
void main() {
  final now = DateTime(2026, 10, 26, 15);
  final created = DateTime(2026, 10, 20);

  Item item(
    String id, {
    DateTime? focusedAt,
    DateTime? completedAt,
    ItemStatus status = ItemStatus.nextAction,
  }) => Item(
    id: id,
    title: 'Title $id',
    status: completedAt != null ? ItemStatus.done : status,
    createdAt: created,
    updatedAt: created,
    focusedAt: focusedAt,
    completedAt: completedAt,
  );

  test('lists open Items focused today in stream order', () {
    final s = buildTodayWidgetSnapshot([
      item('b', focusedAt: DateTime(2026, 10, 26, 8)),
      item('a', focusedAt: DateTime(2026, 10, 26, 9)),
    ], now);
    expect(s.items, [(id: 'b', title: 'Title b'), (id: 'a', title: 'Title a')]);
    expect(s.more, 0);
    expect(s.done, 0);
    expect(s.day, DateTime(2026, 10, 26));
  });

  test('excludes carry-over and counts only today\'s completions', () {
    final s = buildTodayWidgetSnapshot([
      item('old', focusedAt: DateTime(2026, 10, 25, 9)),
      item(
        'doneToday',
        focusedAt: DateTime(2026, 10, 26, 8),
        completedAt: DateTime(2026, 10, 26, 10),
      ),
      item(
        'doneYesterday',
        focusedAt: DateTime(2026, 10, 25, 8),
        completedAt: DateTime(2026, 10, 25, 10),
      ),
      item('today', focusedAt: DateTime(2026, 10, 26, 7)),
    ], now);
    expect(s.items.map((r) => r.id), ['today']);
    expect(s.done, 1);
  });

  test(
    'publishes the empty-state action before the last focus is completed',
    () {
      final focus = item('focus', focusedAt: now);
      bool emptyPlan(List<Item> actions, {List<Item> otherFocus = const []}) =>
          buildTodayWidgetSnapshot(
            [focus, ...otherFocus],
            now,
            nextActions: actions,
            waiting: [],
            calendar: [],
          ).emptyPlan;
      expect(emptyPlan([focus]), isTrue);
      expect(emptyPlan([focus, item('other')]), isFalse);
      final carry = item(
        'carry',
        focusedAt: now.subtract(const Duration(days: 1)),
        status: ItemStatus.waiting,
      );
      expect(emptyPlan([focus], otherFocus: [carry]), isFalse);
      expect(buildTodayWidgetSnapshot([focus], now).emptyPlan, isFalse);
    },
  );

  test(
    'preserves the planner when completion creates an available successor',
    () {
      bool emptyPlanAt(DateTime defer) {
        final recurring = item(
          'repeat',
          focusedAt: now,
        ).copyWith(recurrence: Recurrence.daily, deferUntil: defer);
        return buildTodayWidgetSnapshot(
          [recurring],
          now,
          nextActions: [recurring],
          waiting: [],
          calendar: [],
        ).emptyPlan;
      }

      // A date-only start two days ago leaves today's repeat available; a
      // timed one that has passed moves on to tomorrow's (ADR 0030).
      expect(
        emptyPlanAt(DateTime(now.year, now.month, now.day - 2)),
        isFalse,
      );
      expect(emptyPlanAt(now.subtract(const Duration(days: 2))), isTrue);
      expect(emptyPlanAt(now), isTrue);
    },
  );

  test('ranks all focused items before limiting widget rows', () {
    final items = [
      for (var i = 0; i < todayWidgetMaxRows; i++) item('i$i', focusedAt: now),
      for (final id in ['first', 'second'])
        item(id, focusedAt: now).copyWith(priority: ActionPriority.high),
    ];
    final ranked = buildTodayWidgetSnapshot(items, now, priorityFirst: true);
    expect(ranked.items.map((row) => row.id), [
      'first',
      'second',
      for (var i = 0; i < todayWidgetMaxRows - 2; i++) 'i$i',
    ]);
    expect(ranked.more, 2);
    expect(ranked.toJson()['priorityFirst'], true);
    final usual = buildTodayWidgetSnapshot(items, now);
    expect(usual.items.map((row) => row.id), items.take(8).map((i) => i.id));
  });

  test('caps the rows and reports the rest as more', () {
    final s = buildTodayWidgetSnapshot([
      for (var i = 0; i < todayWidgetMaxRows + 3; i++)
        item('i$i', focusedAt: DateTime(2026, 10, 26, 8, i)),
    ], now);
    expect(s.items, hasLength(todayWidgetMaxRows));
    expect(s.more, 3);
  });

  test('serializes to the versioned JSON native code reads', () {
    final s = buildTodayWidgetSnapshot([
      item('a', focusedAt: DateTime(2026, 10, 26, 8)),
    ], DateTime(2026, 3, 5, 9));
    // Focused on another day than "now": carry-over, not listed.
    expect(s.toJson(), {
      'v': 1,
      'day': '2026-03-05',
      'items': <Object>[],
      'more': 0,
      'done': 0,
      'off': false,
    });
  });
}
