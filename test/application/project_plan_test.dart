import 'package:cleartray/application/assistant/assistant_tools.dart';
import 'package:cleartray/application/assistant/project_plan.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 18, 12);
  final project = Project(
    id: 'p',
    title: 'SpecSnap',
    status: ProjectStatus.active,
    defaultContextId: 'mac',
    createdAt: now,
    updatedAt: now,
  );
  const first = Section(id: 'a', projectId: 'p', title: 'Prepare');
  const last = Section(
    id: 'b',
    projectId: 'p',
    title: 'Test',
    sortOrder: 4,
    oneAtATime: true,
  );
  final phased = project.copyWith(sequential: true, phased: true);
  Item item(String id, String? section, int order) => Item(
    id: id,
    title: id,
    projectId: 'p',
    sectionId: section,
    status: ItemStatus.nextAction,
    createdAt: now,
    updatedAt: now,
    projectSortOrder: order,
  );
  ProjectPlan plan(
    Map<String, Object?> args, {
    Project? target,
    List<Section> sections = const [last, first],
    List<Item> items = const [],
    DateTime? at,
    bool todayEnabled = true,
  }) => ProjectPlan.simulate(
    args: {
      'projectId': 'p',
      'requestId': 'test',
      'reason': 'Plan experiments',
      ...args,
    },
    project: target ?? project,
    sections: sections,
    items: items,
    now: at ?? now,
    todayEnabled: todayEnabled,
    addedBy: 'Codex',
    newId: FixedIdGenerator().newId,
  );

  test('phases let both starters run, then only the first experiment', () {
    final result = plan({
      'mode': 'phases',
      'sections': [
        {
          'title': 'Prepare',
          'actions': [
            {'title': 'Implement\n instrumentation', 'notes': 'Log\r\nmetrics'},
            {'title': 'Prepare variants'},
          ],
        },
        {
          'title': 'Test',
          'oneAtATime': true,
          'actions': [
            {'title': 'Paywall'},
            {'title': 'Review'},
            {'title': 'Price'},
          ],
        },
      ],
    }, sections: const []);
    expect(result.structural, isTrue);
    expect(result.activeAfter?.title, 'Prepare');
    expect(result.enteringNext.map((i) => i.title), [
      'Implement instrumentation',
      'Prepare variants',
    ]);
    expect(result.additions.first.notes, 'Log\nmetrics');
    expect(
      result.additions.every(
        (i) => i.addedBy == 'Codex' && i.contextId == 'mac',
      ),
      isTrue,
    );
    expect(result.actions.map((i) => i.projectSortOrder), [0, 1, 2, 3, 4]);
    final ordered = plan(
      {
        'sections': [
          {'id': result.sections.last.id},
        ],
      },
      target: phased,
      sections: result.sections,
      items: result.items,
    );
    expect(ordered.activeAfter?.title, 'Test');
    expect(ordered.enteringNext.single.title, 'Paywall');
    expect(ordered.leavingNext.length, 2);
  });

  test(
    'appending to a finished phase requeues actions except Today overrides',
    () {
      final args = {
        'actions': [
          {'title': 'One more setup step', 'sectionId': 'a'},
        ],
      };
      final items = [
        item('paywall', 'b', 1).copyWith(focusedAt: now),
        item('independent', null, 2),
      ];
      final preview = plan(
        args,
        target: phased,
        items: items,
        todayEnabled: false,
      );
      expect(preview.structural, isFalse);
      expect(preview.activeBefore?.id, 'b');
      expect(preview.activeAfter?.id, 'a');
      expect(preview.leavingNext.single.id, 'paywall');
      expect(preview.enteringNext.single.sectionId, 'a');
      final today = plan(args, target: phased, items: items);
      expect(today.leavingNext, isEmpty);
      expect(today.fingerprint, isNot(preview.fingerprint));
    },
  );

  test(
    'sequential mode respects independent sections and deferred blockers',
    () {
      final setup = item(
        'setup',
        'a',
        1,
      ).copyWith(deferUntil: now.add(const Duration(hours: 1)));
      final items = [item('paywall', 'a', 2), item('acquire', 'b', 0), setup];
      final args = {
        'mode': 'sequential',
        'actions': [
          {'title': 'free'},
        ],
      };
      final preview = plan(args, items: items);
      expect(preview.leavingNext.single.id, 'paywall');
      expect(preview.enteringNext.single.title, 'free');
      expect(
        plan(
          args,
          items: items.reversed.toList(),
          at: now.add(const Duration(minutes: 1)),
        ).fingerprint,
        preview.fingerprint,
      );
      expect(
        plan(
          args,
          items: items,
          at: now.add(const Duration(hours: 1)),
        ).fingerprint,
        isNot(preview.fingerprint),
      );
    },
  );

  test(
    'moves listed actions to the end, preserving unlisted items and phase policy',
    () {
      final untouched = item('untouched', 'a', 2);
      final preview = plan(
        {
          'sections': [
            {
              'id': 'b',
              'title': 'Run',
              'actions': [
                {'id': 'second'},
                {'id': 'first'},
              ],
            },
          ],
          'actions': [
            {'id': 'out'},
          ],
        },
        items: [
          untouched,
          item('out', 'b', 3),
          item('first', 'a', 0),
          item('second', 'a', 1),
        ],
      );
      expect(preview.sections.map((s) => s.title), ['Run', 'Prepare']);
      expect(preview.sections.first.oneAtATime, isTrue);
      expect(preview.items.first, same(untouched));
      expect(preview.actions.map((i) => i.id), ['second', 'first', 'out']);
      expect(preview.actions.map((i) => i.sectionId), ['b', 'b', null]);
      expect(preview.additions, isEmpty);
    },
  );

  test('retry hashes ignore object key order and preserve action order', () {
    final a = {'title': 'A', 'sectionId': 'a'};
    final b = {'title': 'B'};
    final original = plan({
      'actions': [a, b],
    });
    expect(
      plan({
        'actions': [
          {'sectionId': 'a', 'title': 'A'},
          b,
        ],
      }).payloadHash,
      original.payloadHash,
    );
    expect(
      plan({
        'actions': [b, a],
      }).payloadHash,
      isNot(original.payloadHash),
    );
  });

  test('rejects malformed, ambiguous, stale and oversized plans as a unit', () {
    final existing = item('existing', 'a', 0);
    final action = {'id': 'existing'};
    for (final args in <Map<String, Object?>>[
      {},
      {'mode': 'dag'},
      {'requestId': ' ', 'mode': 'sequential'},
      {'reason': '', 'mode': 'sequential'},
      {
        'sections': [
          {'id': 'foreign'},
        ],
      },
      {
        'sections': [
          {'id': 'a'},
          {'id': 'a'},
        ],
      },
      {
        'sections': [
          {'id': 'a', 'oneAtATime': true},
        ],
      },
      {
        'sections': [
          {
            'id': 'a',
            'actions': [action],
          },
        ],
        'actions': [action],
      },
      {
        'sections': [
          {
            'title': 'New',
            'actions': [
              {'title': 'Task', 'sectionId': 'a'},
            ],
          },
        ],
      },
      {
        'sections': [
          {
            'title': 'New',
            'actions': [
              {'title': 'Task'},
            ],
          },
        ],
        'actions': List.filled(20, {'title': 'Task'}),
      },
      {
        'actions': [
          {'title': 'A'},
          {'id': 'foreign'},
        ],
      },
      {
        'actions': [
          {'title': 'Task', 'sectionId': 'foreign'},
        ],
      },
      {
        'actions': [
          {
            'title': 'A',
            'dependencies': ['existing'],
          },
        ],
      },
      {
        'actions': [
          {'id': 'existing', 'title': 'Replace'},
        ],
      },
      {
        'actions': [
          {'title': '\u202e'},
        ],
      },
      {
        'actions': [false],
      },
    ]) {
      expect(
        () => plan(args, items: [existing]),
        throwsA(isA<AssistantToolException>()),
        reason: args.toString(),
      );
    }
    expect(
      () => plan({'mode': 'phases'}, sections: const [first]),
      throwsA(isA<AssistantToolException>()),
    );
    expect(
      () => plan({
        'mode': 'sequential',
      }, target: project.copyWith(status: ProjectStatus.onHold)),
      throwsA(isA<AssistantToolException>()),
    );
  });
}
