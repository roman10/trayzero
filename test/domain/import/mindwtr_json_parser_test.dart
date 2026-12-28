import 'dart:convert';
import 'dart:io';

import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/import/import_plan.dart';
import 'package:cleartray/domain/import/import_resolution.dart';
import 'package:cleartray/domain/import/mindwtr_parser.dart';
import 'package:cleartray/domain/project_sequence.dart';
import 'package:flutter_test/flutter_test.dart';

const _at = '2026-08-01T09:00:00.000Z';

Map<String, Object?> _task(
  String id, [
  Map<String, Object?> extra = const {},
]) => {
  'id': id,
  'title': 'Task $id',
  'status': 'next',
  'tags': <String>[],
  'contexts': <String>[],
  'createdAt': _at,
  'updatedAt': _at,
  ...extra,
};

Map<String, Object?> _project(
  String id, [
  Map<String, Object?> extra = const {},
]) => {
  'id': id,
  'title': 'Project $id',
  'status': 'active',
  'order': 0,
  'tagIds': <String>[],
  'createdAt': _at,
  'updatedAt': _at,
  ...extra,
};

String _data({
  List<Map<String, Object?>> tasks = const [],
  List<Map<String, Object?>> projects = const [],
  List<Map<String, Object?>> sections = const [],
  List<Map<String, Object?>> areas = const [],
  bool envelope = false,
}) {
  final data = {
    'tasks': tasks,
    'projects': projects,
    'sections': sections,
    'areas': areas,
    'settings': <String, Object?>{},
  };
  return jsonEncode(envelope ? {'data': data, 'backupMetadata': {}} : data);
}

ResolvedImport _resolve(ImportPlan plan) {
  var id = 0;
  return resolveImport(
    plan,
    existingContexts: [],
    existingProjects: [],
    newId: () => 'id${id++}',
    now: DateTime(2026, 11, 28),
  );
}

void main() {
  test('the backup file maps the way the CSV maps GTD meaning', () {
    final plan = parseMindwtr(
      File('test/fixtures/import/mindwtr_backup.json').readAsStringSync(),
    );
    expect(plan.mindwtrDetails!.format, MindwtrFormat.json);
    expect(plan.mindwtrDetails!.sourceRows, 5);
    expect(plan.mindwtrDetails!.archived, ['Retired plan']);
    final result = _resolve(plan);
    final [waiting, plants, filter, done] = result.items;
    final marketing = result.newProjects.firstWhere(
      (p) => p.title == 'Marketing',
    );
    final work = result.newAreas.firstWhere((a) => a.name == 'Work');
    expect(marketing.areaId, work.id);
    expect(waiting.projectId, marketing.id);
    expect(waiting.status, ItemStatus.waiting);
    expect(waiting.waitingOn, 'Alex');
    expect(waiting.energy, Energy.low);
    expect(waiting.priority, ActionPriority.high);
    expect(waiting.timeEstimateMinutes, 30);
    expect(waiting.deferUntil, DateTime(2026, 9, 1));
    expect(waiting.dueAt!.toUtc(), DateTime.utc(2026, 9, 5, 14, 30));
    expect(waiting.contextId, result.newContexts.first.id);
    expect(result.newContexts.map((c) => c.name), ['@phone']);
    expect(
      result.newTags.map((t) => t.name),
      unorderedEquals(['home', 'urgent', 'review']),
    );
    expect(waiting.notes, contains('Multi-line\ndescription text'));
    expect(waiting.notes, isNot(contains('Draft copy')));
    expect(result.checklists[waiting.id]!.map((i) => (i.title, i.done)), [
      ('Draft copy', true),
      ('Get approval', false),
    ]);
    expect(waiting.notes, isNot(contains('Section:')));
    expect(result.newSections.single.title, 'Launch');
    expect(result.newSections.single.projectId, marketing.id);
    expect(waiting.sectionId, result.newSections.single.id);
    expect(waiting.notes, contains('Review Date: 2026-09-10'));
    expect(waiting.notes, contains('Brief: https://example.com/brief'));
    expect(waiting.notes, isNot(contains('notes.pdf')));
    expect(plants.areaId, work.id);
    expect(plants.recurrence, Recurrence.weekly);
    expect(plants.status, ItemStatus.calendar);
    expect(filter.recurrence, isNull);
    expect(filter.notes, contains('X-MINDWTR-STRATEGY=FLUID'));
    expect(done.status, ItemStatus.done);
    expect(plan.warnings[ImportWarning.sourceDetailsNotImported], 1);
    expect(plan.warnings[ImportWarning.completedSkipped], 1);
    // Deleted records are not read at all.
    expect(
      result.items.map((i) => i.title),
      isNot(contains('Deleted in Mindwtr')),
    );
    expect(
      result.newProjects.map((p) => p.title),
      isNot(contains('Removed project')),
    );
    expect(result.newAreas.map((a) => a.name), isNot(contains('Removed area')));
  });

  test(
    'a bare sync file reads the same as the {data, backupMetadata} wrapper',
    () {
      final tasks = [
        _task('1'),
        _task('2', {'status': 'someday'}),
      ];
      final bare = parseMindwtr(_data(tasks: tasks));
      final wrapped = parseMindwtr(_data(tasks: tasks, envelope: true));
      expect(
        wrapped.items.map((i) => (i.title, i.status, i.stableId)),
        bare.items.map((i) => (i.title, i.status, i.stableId)),
      );
      expect(bare.items, hasLength(2));
    },
  );

  test('project status, due date, notes and sequential flow carry over', () {
    final plan = parseMindwtr(
      _data(
        projects: [
          _project('a', {'status': 'active'}),
          _project('b', {
            'status': 'someday',
            'isSequential': true,
            'dueDate': '2026-12-24',
            'supportNotes': 'A calm garden',
          }),
          _project('c', {'status': 'waiting'}),
          _project('d', {'status': 'archived'}),
          _project('e', {'cancelledAt': _at}),
          _project('f', {'isSequential': true, 'sequentialScope': 'section'}),
          _project('g', {'perSectionFlow': true}),
        ],
        tasks: [
          _task('1', {'projectId': 'd', 'status': 'next'}),
        ],
      ),
    );
    final byTitle = {for (final p in plan.projects) p.title: p};
    expect(byTitle.keys, [
      'Project a',
      'Project b',
      'Project c',
      'Project f',
      'Project g',
    ]);
    expect(byTitle['Project a']!.status, ProjectStatus.active);
    expect(byTitle['Project a']!.sequential, isFalse);
    expect(byTitle['Project b']!.status, ProjectStatus.someday);
    expect(byTitle['Project b']!.sequential, isTrue);
    expect(byTitle['Project b']!.dueAt, DateTime(2026, 12, 24));
    expect(byTitle['Project b']!.outcome, 'A calm garden');
    expect(byTitle['Project c']!.status, ProjectStatus.onHold);
    // Section-scoped order maps exactly (ADR 0015); per-section flow with
    // no sequential section is parallel.
    expect(byTitle['Project f']!.sequential, isTrue);
    expect(byTitle['Project g']!.sequential, isFalse);
    expect(plan.warnings[ImportWarning.sectionFlowSimplified], isNull);
    // A task inside an archived project is archived with it.
    expect(plan.items, isEmpty);
    expect(plan.mindwtrDetails!.archived, ['Task 1']);
    final resolved = _resolve(plan);
    expect(
      resolved.newProjects.firstWhere((p) => p.title == 'Project b').sequential,
      isTrue,
    );
    expect(
      resolved.newProjects.firstWhere((p) => p.title == 'Project a').sequential,
      isFalse,
    );
  });

  test('empty projects and areas import; tasks keep step order', () {
    final plan = parseMindwtr(
      _data(
        areas: [
          {
            'id': 'x',
            'name': 'Health',
            'order': 0,
            'createdAt': _at,
            'updatedAt': _at,
          },
        ],
        projects: [
          _project('p'),
          _project('q', {'areaId': 'x'}),
        ],
        tasks: [
          _task('late', {'projectId': 'p', 'order': 2}),
          _task('first', {'projectId': 'p', 'order': 0}),
          _task('mid', {'projectId': 'p', 'order': 1}),
        ],
      ),
    );
    expect(plan.hasImportableData, isTrue);
    final resolved = _resolve(plan);
    expect(resolved.newProjects.map((p) => p.title), [
      'Project p',
      'Project q',
    ]);
    expect(resolved.newAreas.map((a) => a.name), ['Health']);
    final byTitle = {for (final i in resolved.items) i.title: i};
    expect(byTitle['Task first']!.projectSortOrder, 0);
    expect(byTitle['Task mid']!.projectSortOrder, 1);
    expect(byTitle['Task late']!.projectSortOrder, 2);
    expect(resolved.writesNothing, isFalse);

    final areaOnly = parseMindwtr(
      _data(
        areas: [
          {
            'id': 'x',
            'name': 'Health',
            'order': 0,
            'createdAt': _at,
            'updatedAt': _at,
          },
        ],
      ),
    );
    expect(areaOnly.hasImportableData, isTrue);
    expect(_resolve(areaOnly).newAreas.single.name, 'Health');
  });

  test('time estimates, custom minutes, priorities and urgent handling', () {
    final plan = parseMindwtr(
      _data(
        tasks: [
          _task('1', {'timeEstimate': '5min', 'priority': 'low'}),
          _task('2', {'timeEstimate': '2hr', 'priority': 'urgent'}),
          _task('3', {'timeEstimate': '4hr+'}),
          _task('4', {'timeEstimate': 'custom:45'}),
          _task('5', {'timeEstimate': 'sometime'}),
        ],
      ),
    );
    expect(plan.items.map((i) => i.timeEstimateMinutes), [
      5,
      120,
      240,
      45,
      null,
    ]);
    expect(plan.items[0].priority, ActionPriority.low);
    expect(plan.items[1].priority, ActionPriority.high);
    expect(plan.items[1].notes, 'Priority: urgent');
  });

  test('recurrence objects share the CSV recurrence rules', () {
    final plan = parseMindwtr(
      _data(
        tasks: [
          _task('1', {
            'dueDate': '2026-11-30',
            'recurrence': {
              'rule': 'weekly',
              'byDay': ['MO', 'TH'],
              'rrule': 'FREQ=WEEKLY;INTERVAL=2',
            },
          }),
          _task('2', {
            'dueDate': '2026-11-30',
            'recurrence': {'rule': 'daily', 'count': 3},
          }),
          _task('3', {'recurrence': 'daily'}),
        ],
      ),
    );
    final [weekly, counted, undated] = plan.items;
    expect(weekly.repeat!.frequency, Recurrence.weekly);
    expect(weekly.repeat!.interval, 2);
    expect(weekly.repeat!.byWeekdays, [DateTime.monday, DateTime.thursday]);
    expect(counted.repeat, isNull);
    expect(counted.notes, contains('COUNT=3'));
    expect(undated.repeat, isNull);
    expect(plan.mindwtrDetails!.oneTime, ['Task 2', 'Task 3']);
  });

  test('CSV and JSON of the same task share one stable ID', () {
    final csv = parseMindwtr(
      'Title,Status,Contexts,Energy,ID\nOne,next,,,task-1',
    );
    final json = parseMindwtr(
      _data(
        tasks: [
          _task('task-1', {'title': 'One'}),
        ],
      ),
    );
    expect(json.items.single.stableId, csv.items.single.stableId);
    final again = parseMindwtr(
      _data(
        tasks: [
          _task('task-1', {'title': 'One'}),
        ],
      ),
      existingIds: {csv.items.single.stableId!},
    );
    expect(again.items, isEmpty);
    expect(again.mindwtrDetails!.alreadyImported, 1);
    expect(again.mindwtrDetails!.format, MindwtrFormat.json);
    expect(csv.mindwtrDetails!.format, MindwtrFormat.csv);
  });

  test(
    'unreadable, encrypted and unrelated JSON fail with specific errors',
    () {
      ImportFailure failure(String text) {
        try {
          parseMindwtr(text);
        } on ImportFormatException catch (e) {
          return e.failure;
        }
        fail('expected a failure');
      }

      expect(failure('{"tasks": [ {"id": '), ImportFailure.invalidJson);
      expect(
        failure('{"encrypted": true, "ciphertext": "AAAA", "salt": "BBBB"}'),
        ImportFailure.encrypted,
      );
      expect(
        failure('{"version": 2, "name": "x"}'),
        ImportFailure.unrecognized,
      );
      expect(failure('{"data": {"hello": 1}}'), ImportFailure.unrecognized);
      expect(parseMindwtr(_data()).hasImportableData, isFalse);
    },
  );

  group('sections (ADR 0015)', () {
    Map<String, Object?> section(
      String id,
      String project,
      int order, [
      Map<String, Object?> extra = const {},
    ]) => {
      'id': id,
      'projectId': project,
      'title': 'Section $id',
      'order': order,
      'createdAt': _at,
      'updatedAt': _at,
      ...extra,
    };

    // Tasks are listed out of order to prove the mapping sorts them.
    List<Map<String, Object?>> tasks(String project) => [
      _task('b2', {'projectId': project, 'sectionId': 'b', 'order': 1}),
      _task('loose', {'projectId': project, 'order': 0}),
      _task('a1', {'projectId': project, 'sectionId': 'a', 'order': 0}),
      _task('b1', {'projectId': project, 'sectionId': 'b', 'order': 0}),
      _task('a2', {'projectId': project, 'sectionId': 'a', 'order': 1}),
    ];

    ResolvedImport importProject(
      Map<String, Object?> flow, {
      Map<String, Object?> sectionB = const {},
    }) {
      final plan = parseMindwtr(
        _data(
          projects: [_project('p', flow)],
          sections: [
            section('b', 'p', 1, sectionB),
            section('a', 'p', 0),
            section('empty', 'p', 2),
          ],
          tasks: tasks('p'),
        ),
      );
      return _resolve(plan);
    }

    List<String> stepOrder(ResolvedImport result) => [
      for (final i in [
        ...result.items,
      ]..sort((a, b) => a.projectSortOrder.compareTo(b.projectSortOrder)))
        i.title.replaceFirst('Task ', ''),
    ];

    Map<String, String?> sectionOf(ResolvedImport result) {
      final titles = {for (final s in result.newSections) s.id: s.title};
      return {
        for (final i in result.items)
          i.title.replaceFirst('Task ', ''): titles[i.sectionId],
      };
    }

    test('a parallel project keeps its sections exactly', () {
      final result = importProject(const {});
      final project = result.newProjects.single;
      expect(project.sequential, isFalse);
      expect(result.newSections.map((s) => (s.title, s.sortOrder)), [
        ('Section a', 0),
        ('Section b', 1),
        ('Section empty', 2),
      ]);
      expect(result.newSections.map((s) => s.projectId).toSet(), {project.id});
      expect(sectionOf(result), {
        'b2': 'Section b',
        'loose': null,
        'a1': 'Section a',
        'b1': 'Section b',
        'a2': 'Section a',
      });
      // Steps run as the project screen lists them: no section first.
      expect(stepOrder(result), ['loose', 'a1', 'a2', 'b1', 'b2']);
      for (final i in result.items) {
        expect(i.notes ?? '', isNot(contains('Section')));
      }
      expect(result.warnings, isEmpty);
    });

    test('a section-scoped sequence gives each section its own next step', () {
      final result = importProject(const {
        'isSequential': true,
        'sequentialScope': 'section',
      });
      expect(result.newProjects.single.sequential, isTrue);
      expect(result.newSections, hasLength(3));
      final current = currentProjectSteps(
        result.items,
      ).values.map((i) => i.title);
      expect(current, unorderedEquals(['Task loose', 'Task a1', 'Task b1']));
      expect(result.warnings, isEmpty);
    });

    test(
      'one sequence through every section stays one chain, sections noted',
      () {
        final result = importProject(const {'isSequential': true});
        expect(result.newProjects.single.sequential, isTrue);
        expect(result.newSections, isEmpty);
        expect(result.items.every((i) => i.sectionId == null), isTrue);
        // Mindwtr's order: by section, the tasks in none last.
        expect(stepOrder(result), ['a1', 'a2', 'b1', 'b2', 'loose']);
        final a1 = result.items.firstWhere((i) => i.title == 'Task a1');
        expect(a1.notes, contains('Section: Section a'));
        expect(currentProjectStep(result.items)!.title, 'Task a1');
        expect(result.warnings[ImportWarning.sectionsInNotes], 4);
        expect(result.warnings[ImportWarning.detailsInNotes], isNull);
      },
    );

    test('one sequence inside a single section keeps the section', () {
      final plan = parseMindwtr(
        _data(
          projects: [
            _project('p', {'isSequential': true}),
          ],
          sections: [section('a', 'p', 0)],
          tasks: [
            _task('a1', {'projectId': 'p', 'sectionId': 'a', 'order': 0}),
            _task('a2', {'projectId': 'p', 'sectionId': 'a', 'order': 1}),
            _task('old', {'projectId': 'p', 'status': 'done'}),
          ],
        ),
      );
      final result = _resolve(plan);
      expect(result.newSections.single.title, 'Section a');
      expect(
        currentProjectStep(
          result.items,
          sectionId: result.newSections.single.id,
        )!.title,
        'Task a1',
      );
      expect(result.warnings[ImportWarning.sectionsInNotes], isNull);
    });

    test('per-section flow runs in order when any section does', () {
      final parallelOnly = importProject(const {'perSectionFlow': true});
      expect(parallelOnly.newProjects.single.sequential, isFalse);
      expect(parallelOnly.warnings, isEmpty);

      // Section b runs in order; a and the loose task do not.
      final mixed = importProject(
        const {'perSectionFlow': true},
        sectionB: const {'isSequential': true},
      );
      expect(mixed.newProjects.single.sequential, isTrue);
      expect(mixed.newSections, hasLength(3));
      // Section a's two open tasks now wait on each other.
      expect(mixed.warnings[ImportWarning.sectionFlowSimplified], 1);
    });

    test('a parallel group with one open task loses nothing', () {
      final plan = parseMindwtr(
        _data(
          projects: [
            _project('p', {'perSectionFlow': true}),
          ],
          sections: [
            section('a', 'p', 0, const {'isSequential': true}),
            section('b', 'p', 1),
          ],
          tasks: [
            _task('a1', {'projectId': 'p', 'sectionId': 'a'}),
            _task('a2', {'projectId': 'p', 'sectionId': 'a'}),
            _task('b1', {'projectId': 'p', 'sectionId': 'b'}),
            _task('b2', {'projectId': 'p', 'sectionId': 'b', 'status': 'done'}),
          ],
        ),
      );
      final result = _resolve(plan);
      expect(result.newProjects.single.sequential, isTrue);
      expect(result.warnings[ImportWarning.sectionFlowSimplified], isNull);
    });

    test(
      'a deleted, untitled or foreign section leaves the task unsectioned',
      () {
        final plan = parseMindwtr(
          _data(
            projects: [_project('p'), _project('q')],
            sections: [
              section('gone', 'p', 0, {'deletedAt': _at}),
              section('blank', 'p', 1, {'title': ' '}),
              section('other', 'q', 2),
            ],
            tasks: [
              _task('1', {'projectId': 'p', 'sectionId': 'gone'}),
              _task('2', {'projectId': 'p', 'sectionId': 'blank'}),
              _task('3', {'projectId': 'p', 'sectionId': 'other'}),
              _task('4', {'sectionId': 'other'}),
            ],
          ),
        );
        final result = _resolve(plan);
        expect(result.items.every((i) => i.sectionId == null), isTrue);
        // Project q keeps its own, empty section.
        final q = result.newProjects.firstWhere((p) => p.title == 'Project q');
        expect(result.newSections.single.projectId, q.id);
        for (final i in result.items) {
          expect(i.notes ?? '', isNot(contains('Section')));
        }
      },
    );
  });
}
