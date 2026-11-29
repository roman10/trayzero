import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/projects/project_movement.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  group('projectMovement', () {
    test('empty list -> stalled', () {
      expect(projectMovement(const <Item>[]), ProjectMovement.stalled);
    });

    test('any next action -> healthy', () {
      final items = [
        anItem(id: '1', status: ItemStatus.nextAction),
        anItem(id: '2', status: ItemStatus.waiting),
      ];
      expect(projectMovement(items), ProjectMovement.healthy);
    });

    test('only waiting items -> awaiting', () {
      final items = [anItem(id: '1', status: ItemStatus.waiting)];
      expect(projectMovement(items), ProjectMovement.awaiting);
    });

    test('only calendar items -> awaiting', () {
      final items = [anItem(id: '1', status: ItemStatus.calendar)];
      expect(projectMovement(items), ProjectMovement.awaiting);
    });

    test('mixed waiting + calendar -> awaiting', () {
      final items = [
        anItem(id: '1', status: ItemStatus.waiting),
        anItem(id: '2', status: ItemStatus.calendar),
      ];
      expect(projectMovement(items), ProjectMovement.awaiting);
    });

    test('only someday + reference -> stalled (not movement)', () {
      final items = [
        anItem(id: '1', status: ItemStatus.someday),
        anItem(id: '2', status: ItemStatus.reference),
      ];
      expect(projectMovement(items), ProjectMovement.stalled);
    });

    test('only inbox items -> stalled (unclarified is not movement)', () {
      final items = [anItem(id: '1', status: ItemStatus.inbox)];
      expect(projectMovement(items), ProjectMovement.stalled);
    });

    test('done and trashed items do not count as movement', () {
      final items = [
        anItem(id: '1', status: ItemStatus.done),
        anItem(id: '2', status: ItemStatus.trashed),
      ];
      expect(projectMovement(items), ProjectMovement.stalled);
    });

    test('next action wins over awaiting signals (healthy)', () {
      final items = [
        anItem(id: '1', status: ItemStatus.waiting),
        anItem(id: '2', status: ItemStatus.someday),
        anItem(id: '3', status: ItemStatus.nextAction),
      ];
      expect(projectMovement(items), ProjectMovement.healthy);
    });
  });

  group('projectNeedsNextStep', () {
    Project project(ProjectStatus status) => Project(
      id: 'p',
      title: 'Launch',
      status: status,
      createdAt: DateTime(2026, 5, 14),
      updatedAt: DateTime(2026, 5, 14),
    );

    test('active project with no open steps needs one', () {
      final items = [
        anItem(id: '1', status: ItemStatus.someday),
        anItem(id: '2', status: ItemStatus.reference),
      ];
      expect(
        projectNeedsNextStep(project(ProjectStatus.active), items),
        isTrue,
      );
      expect(
        projectNeedsNextStep(project(ProjectStatus.active), const <Item>[]),
        isTrue,
      );
    });

    test('any next action, waiting or calendar item is an open step', () {
      for (final status in [
        ItemStatus.nextAction,
        ItemStatus.waiting,
        ItemStatus.calendar,
      ]) {
        expect(
          projectNeedsNextStep(project(ProjectStatus.active), [
            anItem(id: '1', status: status),
          ]),
          isFalse,
          reason: status.name,
        );
      }
    });

    test('only active projects need a next step', () {
      for (final status in ProjectStatus.values.where(
        (s) => s != ProjectStatus.active,
      )) {
        expect(
          projectNeedsNextStep(project(status), const <Item>[]),
          isFalse,
          reason: status.name,
        );
      }
    });
  });
}
