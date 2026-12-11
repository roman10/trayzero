import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/manual_order.dart';
import 'package:cleartray/features/projects/project_detail_screen.dart';
import 'package:flutter_test/flutter_test.dart';

Item _i(String id) => Item(
      id: id,
      title: id,
      status: ItemStatus.nextAction,
      createdAt: DateTime(2026, 5, 18),
      updatedAt: DateTime(2026, 5, 18),
    );

void main() {
  group('reorderedActionIds (onReorderItem destination semantics)', () {
    test('moving an item down: newIndex is the destination after removal', () {
      // Drag "a" (0) to the end of [a,b,c]. With `onReorderItem` the
      // framework passes newIndex == 2 — the actual destination after a
      // is removed — not the legacy `onReorder` value of 3.
      expect(reorderedActionIds(['a', 'b', 'c'], 0, 2), ['b', 'c', 'a']);
    });

    test('moving an item up uses newIndex as-is', () {
      expect(reorderedActionIds(['a', 'b', 'c'], 2, 0), ['c', 'a', 'b']);
    });

    test('adjacent swap downward', () {
      expect(reorderedActionIds(['a', 'b'], 0, 1), ['b', 'a']);
    });
  });

  group('applyManualOrder', () {
    test('null pending → unchanged live order', () {
      final live = [_i('a'), _i('b')];
      expect(applyManualOrder(live, null), live);
    });

    test('reorders live to follow the pending id sequence', () {
      final live = [_i('a'), _i('b'), _i('c')];
      expect(
        applyManualOrder(live, ['c', 'a', 'b']).map((e) => e.id).toList(),
        ['c', 'a', 'b'],
      );
    });

    test('items not in pending keep their DB position at the end', () {
      // "d" was added elsewhere after the drop; it must not vanish.
      final live = [_i('a'), _i('b'), _i('d')];
      expect(
        applyManualOrder(live, ['b', 'a']).map((e) => e.id).toList(),
        ['b', 'a', 'd'],
      );
    });

    test('pending ids no longer present are skipped', () {
      final live = [_i('a'), _i('c')];
      expect(
        applyManualOrder(live, ['c', 'b', 'a']).map((e) => e.id).toList(),
        ['c', 'a'],
      );
    });
  });

  group('section rows (ADR 0015)', () {
    const paint = Section(id: 'paint', projectId: 'p', title: 'Paint');
    const shelves = Section(
      id: 'shelves',
      projectId: 'p',
      title: 'Shelves',
      sortOrder: 1,
    );
    Item inSection(String id, String? section) =>
        _i(id).copyWith(sectionId: section);

    String describe(StepListRow row) => switch (row) {
      StepListHeader(:final section) => '#${section.id}',
      StepListItem(:final item) => item.id,
    };

    test('without sections the rows are the steps', () {
      expect(stepListRows([_i('a'), _i('b')], const []).map(describe), [
        'a',
        'b',
      ]);
    });

    test('groups steps under headers, unsectioned first, in step order', () {
      final rows = stepListRows(
        [
          inSection('s1', 'shelves'),
          inSection('p1', 'paint'),
          _i('loose'),
          inSection('gone', 'deleted-section'),
          inSection('p2', 'paint'),
        ],
        [paint, shelves],
      );
      expect(rows.map(describe), [
        'loose',
        'gone',
        '#paint',
        'p1',
        'p2',
        '#shelves',
        's1',
      ]);
    });

    test('a drop joins the section of the nearest header above', () {
      final rows = stepListRows(
        [_i('loose'), inSection('p1', 'paint'), inSection('s1', 'shelves')],
        [paint, shelves],
      );
      // loose, #paint, p1, #shelves, s1: drop "loose" after s1.
      final down = reorderStepRows(rows, 0, 4);
      expect(down.ids, ['p1', 's1', 'loose']);
      expect(down.sectionIds, {'loose': 'shelves'});

      // Drop s1 above every header: no section.
      final up = reorderStepRows(rows, 4, 0);
      expect(up.ids, ['s1', 'loose', 'p1']);
      expect(up.sectionIds, {'s1': null});

      // A move within a section changes no section.
      expect(reorderStepRows(rows, 2, 2).sectionIds, isEmpty);
    });
  });
}
