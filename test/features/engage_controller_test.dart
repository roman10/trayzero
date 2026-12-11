import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/engage/engage_controller.dart';
import 'package:flutter_test/flutter_test.dart';

Item _item({
  required String id,
  String? contextId,
  Energy? energy,
  int? timeEstimateMinutes,
}) {
  final ts = DateTime(2026, 5, 16);
  return Item(
    id: id,
    title: id,
    status: ItemStatus.nextAction,
    contextId: contextId,
    energy: energy,
    timeEstimateMinutes: timeEstimateMinutes,
    createdAt: ts,
    updatedAt: ts,
  );
}

void main() {
  group('applyEngageFilter', () {
    final items = [
      _item(id: 'a', contextId: 'home', energy: Energy.low, timeEstimateMinutes: 5),
      _item(id: 'b', contextId: 'work', energy: Energy.high, timeEstimateMinutes: 60),
      _item(id: 'c', contextId: 'home', energy: Energy.high),
    ];

    test('empty filter returns everything', () {
      expect(applyEngageFilter(items, const EngageFilter()).map((i) => i.id),
          ['a', 'b', 'c']);
    });

    test('filters by tag, combined with context by AND', () {
      const tags = {
        'a': ['kitchen'],
        'b': ['kitchen', 'alice'],
      };
      expect(
        applyEngageFilter(
          items,
          const EngageFilter(tagId: 'kitchen'),
          itemTags: tags,
        ).map((i) => i.id),
        ['a', 'b'],
      );
      expect(
        applyEngageFilter(
          items,
          const EngageFilter(tagId: 'kitchen', contextId: 'work'),
          itemTags: tags,
        ).map((i) => i.id),
        ['b'],
      );
      expect(const EngageFilter(tagId: 'x').isEmpty, isFalse);
      expect(const EngageFilter(tagId: 'x').withContext('c').tagId, 'x');
    });

    test('filters by context', () {
      final r = applyEngageFilter(items, const EngageFilter(contextId: 'home'));
      expect(r.map((i) => i.id), ['a', 'c']);
    });

    test('filters by energy', () {
      final r =
          applyEngageFilter(items, const EngageFilter(energy: Energy.high));
      expect(r.map((i) => i.id), ['b', 'c']);
    });

    test('max-time excludes items over the cap and items with no estimate', () {
      final r =
          applyEngageFilter(items, const EngageFilter(maxTimeMinutes: 10));
      expect(r.map((i) => i.id), ['a']);
    });

    test('combines all three dimensions (AND)', () {
      final r = applyEngageFilter(
        items,
        const EngageFilter(
            contextId: 'home', energy: Energy.low, maxTimeMinutes: 5),
      );
      expect(r.map((i) => i.id), ['a']);
    });
  });

  test('priority order is stable and keeps unassigned actions last', () {
    final items = [
      _item(id: 'a'),
      _item(id: 'b').copyWith(priority: ActionPriority.high),
      _item(id: 'c').copyWith(priority: ActionPriority.low),
      _item(id: 'd').copyWith(priority: ActionPriority.high),
      _item(id: 'e').copyWith(priority: ActionPriority.medium),
    ];
    expect(highestPriorityFirst(items).map((i) => i.id), [
      'b',
      'd',
      'e',
      'c',
      'a',
    ]);
    expect(items.first.id, 'a');
  });

  group('show what fits', () {
    final items = [
      _item(id: 'five', timeEstimateMinutes: 5),
      _item(id: 'forty', timeEstimateMinutes: 40),
      _item(id: 'none'),
    ];
    List<String> ids(EngageFilter f) =>
        applyEngageFilter(items, f).map((i) => i.id).toList();

    test('keeps items whose estimate fits the window, boundary included', () {
      expect(ids(const EngageFilter(fitMinutes: 40)), ['five', 'forty']);
      expect(ids(const EngageFilter(fitMinutes: 39)), ['five']);
      expect(ids(const EngageFilter(fitMinutes: 4)), isEmpty);
    });

    test('items without an estimate are left out, like "< 15m" does', () {
      expect(ids(const EngageFilter(maxTimeMinutes: 60)), ['five', 'forty']);
      expect(ids(const EngageFilter(fitMinutes: 60)), ['five', 'forty']);
    });

    test('the choice alone filters nothing until a window is resolved', () {
      expect(ids(const EngageFilter(fitNextEvent: true)), hasLength(3));
      expect(const EngageFilter(fitNextEvent: true).isEmpty, isFalse);
    });

    test('a time choice and show-what-fits replace each other', () {
      final c = EngageFilterController()
        ..setMaxTime(15)
        ..setEnergy(Energy.low)
        ..setFitNextEvent(true);
      expect(c.state.fitNextEvent, isTrue);
      expect(c.state.maxTimeMinutes, isNull);
      expect(c.state.energy, Energy.low);

      c.setMaxTime(30);
      expect(c.state.fitNextEvent, isFalse);
      expect(c.state.maxTimeMinutes, 30);

      c
        ..setFitNextEvent(true)
        ..setFitNextEvent(false);
      expect(c.state.fitNextEvent, isFalse);

      c.setFitNextEvent(true);
      c.clear();
      expect(c.state.isEmpty, isTrue);
    });
  });

  group('EngageFilterController', () {
    test('setters preserve other dimensions and clear resets', () {
      final c = EngageFilterController()
        ..setContext('home')
        ..setEnergy(Energy.high)
        ..setMaxTime(30);
      expect(c.state.contextId, 'home');
      expect(c.state.energy, Energy.high);
      expect(c.state.maxTimeMinutes, 30);
      expect(c.state.isEmpty, isFalse);

      c.setContext(null);
      expect(c.state.contextId, isNull);
      expect(c.state.energy, Energy.high, reason: 'other dims preserved');

      c.clear();
      expect(c.state.isEmpty, isTrue);
    });

    test('EngageFilter equality is value-based', () {
      expect(const EngageFilter(contextId: 'x'),
          const EngageFilter(contextId: 'x'));
      expect(const EngageFilter(contextId: 'x'),
          isNot(const EngageFilter(contextId: 'y')));
    });
  });
}
