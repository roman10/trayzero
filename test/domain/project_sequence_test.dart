import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/project_movement.dart';
import 'package:cleartray/domain/project_sequence.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t0 = DateTime(2026, 11, 28, 9);
  Item step(
    String id, {
    ItemStatus status = ItemStatus.nextAction,
    String? projectId = 'p',
    String? sectionId,
    int order = 0,
    int minute = 0,
    DateTime? deferUntil,
    DateTime? focusedAt,
    DateTime? completedAt,
  }) => Item(
    id: id,
    title: id,
    status: status,
    projectId: projectId,
    sectionId: sectionId,
    projectSortOrder: order,
    deferUntil: deferUntil,
    focusedAt: focusedAt,
    completedAt: completedAt,
    createdAt: t0.add(Duration(minutes: minute)),
    updatedAt: t0,
  );

  test(
    'waiting, calendar and deferred steps hold the phase, loose work does not',
    () {
      const phases = [
        Section(id: 'a', title: 'Prepare', projectId: 'p', oneAtATime: true),
        Section(id: 'b', title: 'Ship', projectId: 'p'),
      ];
      for (final blocker in [
        step('wait', sectionId: 'a', status: ItemStatus.waiting),
        step('date', sectionId: 'a', status: ItemStatus.calendar),
        step(
          'later',
          sectionId: 'a',
          deferUntil: t0.add(const Duration(days: 1)),
        ),
      ]) {
        final all = [
          blocker,
          step('also', sectionId: 'a', order: 1),
          step('last', sectionId: 'b'),
          step('loose'),
          step('loose2'),
        ];
        expect(queuedStepIds(all, phases: {'p': phases}), {'also', 'last'});
        expect(activePhase(all, phases)?.id, 'a');
        expect(activePhase(all.skip(2), phases)?.id, 'b');
      }
    },
  );

  group('currentProjectStep', () {
    test('is null without open steps', () {
      expect(currentProjectStep(const []), isNull);
      expect(
        currentProjectStep([
          step('s', status: ItemStatus.someday),
          step('r', status: ItemStatus.reference),
          step('i', status: ItemStatus.inbox),
          step('d', status: ItemStatus.done, completedAt: t0),
        ]),
        isNull,
      );
    });

    test('orders by projectSortOrder, then createdAt', () {
      final items = [
        step('late', order: 0, minute: 5),
        step('early', order: 0, minute: 1),
        step('dragged-down', order: 1, minute: 0),
      ];
      expect(currentProjectStep(items)!.id, 'early');
      expect(
        currentProjectStep([
          step('a', order: 2, minute: 0),
          step('b', order: 1, minute: 9),
        ])!.id,
        'b',
      );
    });

    test('waiting and calendar Items are steps; someday is not', () {
      expect(
        currentProjectStep([
          step('later', minute: 2),
          step('waiting', status: ItemStatus.waiting, minute: 1),
          step('someday', status: ItemStatus.someday),
        ])!.id,
        'waiting',
      );
      expect(
        currentProjectStep([
          step('later', minute: 2),
          step('calendar', status: ItemStatus.calendar, minute: 1),
        ])!.id,
        'calendar',
      );
    });

    test('a deferred next action still holds its place', () {
      expect(
        currentProjectStep([
          step('deferred', deferUntil: t0.add(const Duration(days: 3))),
          step('later', minute: 1),
        ])!.id,
        'deferred',
      );
    });

    test('completed Items are skipped', () {
      expect(
        currentProjectStep([
          step('done', completedAt: t0),
          step('next', minute: 1),
        ])!.id,
        'next',
      );
    });
  });

  group('projectStepStates', () {
    test('first next action is current, the rest queued', () {
      expect(
        projectStepStates([
          step('b', minute: 2),
          step('a', minute: 1),
          step('c', minute: 3),
        ]),
        {
          'a': ProjectStepState.current,
          'b': ProjectStepState.queued,
          'c': ProjectStepState.queued,
        },
      );
    });

    test('a waiting first step leaves every next action queued', () {
      expect(
        projectStepStates([
          step('w', status: ItemStatus.waiting),
          step('a', minute: 1),
        ]),
        {'a': ProjectStepState.queued},
      );
    });

    test('reordering changes which step is current', () {
      final before = projectStepStates([
        step('a', order: 0),
        step('b', order: 1),
      ]);
      final after = projectStepStates([
        step('a', order: 1),
        step('b', order: 0),
      ]);
      expect(before['a'], ProjectStepState.current);
      expect(after['b'], ProjectStepState.current);
      expect(after['a'], ProjectStepState.queued);
    });
  });

  group('queuedStepIds', () {
    test('groups by project', () {
      expect(
        queuedStepIds([
          step('p1', projectId: 'p', minute: 1),
          step('p2', projectId: 'p', minute: 2),
          step('q1', projectId: 'q', minute: 3),
          step('q2', projectId: 'q', minute: 4),
        ]),
        {'p2', 'q2'},
      );
    });

    test('a single-step project has nothing queued', () {
      expect(queuedStepIds([step('only')]), isEmpty);
    });

    test('ignores Items outside a project', () {
      expect(
        queuedStepIds([
          step('a', projectId: null),
          step('b', projectId: null, minute: 1),
        ]),
        isEmpty,
      );
    });
  });

  group('sections (ADR 0015)', () {
    // Three sections of three steps, plus two steps in no section, listed
    // out of order: each section is its own sequence.
    final items = [
      for (final section in ['a', 'b', 'c'])
        for (final n in [3, 1, 2])
          step('$section$n', sectionId: section, order: n),
      step('loose2', order: 2),
      step('loose1', order: 1),
    ];

    test('each section, and no section, has its own current step', () {
      expect(currentProjectStep(items)!.id, 'loose1');
      expect(currentProjectStep(items, sectionId: 'b')!.id, 'b1');
      expect(currentProjectStep(items, sectionId: 'missing'), isNull);
      expect(
        {
          for (final MapEntry(:key, :value) in currentProjectSteps(
            items,
          ).entries)
            key: value.id,
        },
        {null: 'loose1', 'a': 'a1', 'b': 'b1', 'c': 'c1'},
      );
    });

    test('step states and queued ids are per section', () {
      final states = projectStepStates(items);
      expect(
        [
          for (final MapEntry(:key, :value) in states.entries)
            if (value == ProjectStepState.current) key,
        ]..sort(),
        ['a1', 'b1', 'c1', 'loose1'],
      );
      expect(queuedStepIds(items), {
        'a2',
        'a3',
        'b2',
        'b3',
        'c2',
        'c3',
        'loose2',
      });
    });

    test('a blocked section does not hold back the others', () {
      final blocked = [
        step('a1', sectionId: 'a', status: ItemStatus.waiting, order: 1),
        step('a2', sectionId: 'a', order: 2),
        step('b1', sectionId: 'b', order: 1),
        step('b2', sectionId: 'b', order: 2),
      ];
      expect(queuedStepIds(blocked), {'a2', 'b2'});
      expect(
        projectStepStates(blocked, allSteps: true)['a1'],
        ProjectStepState.current,
      );
    });

    test('a section is not a sequence of another project', () {
      final twoProjects = [
        step('p1', projectId: 'p', sectionId: 's', order: 1),
        step('q1', projectId: 'q', sectionId: 's', order: 0),
        step('q2', projectId: 'q', sectionId: 's', order: 2),
      ];
      expect(queuedStepIds(twoProjects), {'q2'});
    });
  });

  group('withoutQueuedSteps', () {
    test('hides queued steps only', () {
      final items = [step('a'), step('b'), step('loose', projectId: null)];
      expect(
        withoutQueuedSteps(items, {'b'}, todayEnabled: true).map((i) => i.id),
        ['a', 'loose'],
      );
    });

    test('Today focus keeps a queued step visible', () {
      final items = [step('focused', focusedAt: t0), step('plain')];
      expect(
        withoutQueuedSteps(items, {
          'focused',
          'plain',
        }, todayEnabled: true).map((i) => i.id),
        ['focused'],
      );
    });

    test('Today focus is ignored while Today is off', () {
      final items = [step('focused', focusedAt: t0), step('plain')];
      expect(
        withoutQueuedSteps(items, {'focused', 'plain'}, todayEnabled: false),
        isEmpty,
      );
    });

    test('nothing queued returns the list unchanged', () {
      final items = [step('a')];
      expect(
        withoutQueuedSteps(items, const {}, todayEnabled: true),
        same(items),
      );
    });
  });

  group('projectMovement of sequential projects', () {
    test('queued next actions keep the project healthy', () {
      final items = [
        step('w', status: ItemStatus.waiting),
        step('queued', minute: 1),
      ];
      expect(projectStepStates(items), {'queued': ProjectStepState.queued});
      expect(projectMovement(items), ProjectMovement.healthy);
    });

    test('no open steps is still stalled', () {
      expect(
        projectMovement([
          step('s', status: ItemStatus.someday),
          step('d', status: ItemStatus.done, completedAt: t0),
        ]),
        ProjectMovement.stalled,
      );
    });
  });
}
