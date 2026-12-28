import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/export/taskpaper_writer.dart';
import 'package:cleartray/domain/import/import_plan.dart';
import 'package:cleartray/domain/import/import_resolution.dart';
import 'package:cleartray/domain/import/taskpaper_parser.dart';
import 'package:flutter_test/flutter_test.dart';

final _ts = DateTime(2026, 12, 1, 9);

Project _project({
  String title = 'Move apartment',
  String? outcome,
  bool sequential = false,
  DateTime? dueAt,
}) => Project(
  id: 'p',
  title: title,
  outcome: outcome,
  sequential: sequential,
  dueAt: dueAt,
  status: ProjectStatus.active,
  areaId: 'area-home',
  createdAt: _ts,
  updatedAt: _ts,
);

var _seq = 0;

Item _item(
  String title, {
  String? id,
  ItemStatus status = ItemStatus.nextAction,
  String? sectionId,
  int order = 0,
  String? notes,
  String? contextId,
  DateTime? dueAt,
  DateTime? deferUntil,
  int? estimate,
  DateTime? completedAt,
  DateTime? focusedAt,
}) => Item(
  id: id ?? 'i${_seq++}',
  title: title,
  status: status,
  projectId: 'p',
  sectionId: sectionId,
  projectSortOrder: order,
  notes: notes,
  contextId: contextId,
  dueAt: dueAt,
  deferUntil: deferUntil,
  timeEstimateMinutes: estimate,
  completedAt: completedAt,
  focusedAt: focusedAt,
  areaId: 'area-home',
  priority: ActionPriority.high,
  energy: Energy.high,
  createdAt: _ts,
  updatedAt: _ts,
);

Section _section(String id, String title, int order) =>
    Section(id: id, projectId: 'p', title: title, sortOrder: order);

ImportPlan _read(String text) =>
    parseTaskPaper(text, source: ImportSourceApp.plainText, now: _ts);

/// write → parse: the plan's project, sections and actions.
ImportPlan _roundTrip(
  ProjectShare share, {
  bool includeNotes = true,
  bool includeCompleted = false,
}) => _read(
  writeTaskPaperProject(
    share,
    includeNotes: includeNotes,
    includeCompleted: includeCompleted,
  ),
);

void main() {
  test('writes the documented outline', () {
    final share = ProjectShare.of(
      project: _project(),
      sections: [
        _section('s2', 'Admin', 1),
        _section('s1', 'Before moving day', 0),
      ],
      items: [
        _item('Cancel internet', sectionId: 's2', contextId: 'c-phone'),
        _item('Pack kitchen', sectionId: 's1', order: 1),
        _item(
          'Book van',
          sectionId: 's1',
          order: 0,
          dueAt: DateTime(2027, 1, 10),
        ),
      ],
      contextNames: const {'c-phone': '@phone'},
    );
    expect(
      writeTaskPaperProject(share),
      'Move apartment:\n'
      '\tBefore moving day:\n'
      '\t\t- Book van @due(2027-01-10)\n'
      '\t\t- Pack kitchen\n'
      '\tAdmin:\n'
      '\t\t- Cancel internet @phone\n',
    );
    expect(share.openActionCount, 3);
    expect(share.sectionCount, 2);
  });

  group('round trip', () {
    test(
      'project, sections, order, notes, dates, contexts, tags, estimates',
      () {
        final share = ProjectShare.of(
          project: _project(
            outcome: 'Keys handed over by Friday.\nDeposit back.',
            sequential: true,
            dueAt: DateTime(2027, 2, 1),
          ),
          sections: [
            _section('s1', 'Before moving day', 0),
            _section('s2', 'Admin', 1),
            _section('s3', 'Empty one', 2),
          ],
          items: [
            _item('Loose step', order: 0, notes: 'First line\n\nSecond line'),
            _item(
              'Third in section',
              sectionId: 's1',
              order: 3,
              deferUntil: DateTime(2027, 1, 3, 17, 30),
            ),
            _item(
              'First in section',
              sectionId: 's1',
              order: 1,
              dueAt: DateTime(2027, 1, 10),
              estimate: 90,
            ),
            _item(
              'Second in section',
              sectionId: 's1',
              order: 2,
              status: ItemStatus.waiting,
              contextId: 'c-errands',
              dueAt: DateTime(2027, 1, 11, 8, 15),
            ),
            _item(
              'Call landlord',
              sectionId: 's2',
              contextId: 'c-spaces',
              estimate: 15,
              id: 'tagged',
            ),
            _item(
              'Scheduled visit',
              sectionId: 's2',
              order: 1,
              status: ItemStatus.calendar,
              dueAt: DateTime(2027, 1, 12, 14),
            ),
          ],
          contextNames: const {
            'c-errands': '@errands',
            'c-spaces': '@At the office (2nd floor), desk',
          },
          tagsByItem: const {
            'tagged': [
              Tag(id: 't1', name: 'Urgent, really'),
              Tag(id: 't2', name: 'house'),
              Tag(id: 't3', name: 'Sam', isPerson: true),
            ],
          },
        );
        final plan = _roundTrip(share);
        final project = plan.projects.single;
        expect(project.title, 'Move apartment');
        expect(project.outcome, 'Keys handed over by Friday.\nDeposit back.');
        expect(project.sequential, isTrue);
        expect(project.dueAt, DateTime(2027, 2, 1));
        expect(project.sections, ['Before moving day', 'Admin', 'Empty one']);
        expect(
          plan.items.map(
            (i) => (
              i.title,
              i.project,
              i.section,
              i.status,
              i.notes,
              i.dueAt,
              i.deferUntil,
              i.timeEstimateMinutes,
              i.tags.join(' | '),
            ),
          ),
          [
            (
              'Loose step',
              'Move apartment',
              null,
              ItemStatus.nextAction,
              'First line\nSecond line',
              null,
              null,
              null,
              '',
            ),
            (
              'First in section',
              'Move apartment',
              'Before moving day',
              ItemStatus.nextAction,
              null,
              DateTime(2027, 1, 10),
              null,
              90,
              '',
            ),
            (
              'Second in section',
              'Move apartment',
              'Before moving day',
              ItemStatus.nextAction,
              null,
              DateTime(2027, 1, 11, 8, 15),
              null,
              null,
              '@errands',
            ),
            (
              'Third in section',
              'Move apartment',
              'Before moving day',
              ItemStatus.nextAction,
              null,
              null,
              DateTime(2027, 1, 3, 17, 30),
              null,
              '',
            ),
            (
              'Call landlord',
              'Move apartment',
              'Admin',
              ItemStatus.nextAction,
              null,
              null,
              null,
              15,
              '@At the office (2nd floor), desk | house | agenda: Sam | '
                  'Urgent, really',
            ),
            (
              'Scheduled visit',
              'Move apartment',
              'Admin',
              ItemStatus.nextAction,
              null,
              DateTime(2027, 1, 12, 14),
              null,
              null,
              '',
            ),
          ],
        );
        expect(plan.warnings, isEmpty);
        // The resolver turns the tags into a context, a person and two tags.
        final resolved = resolveImport(
          plan,
          existingContexts: const [],
          existingProjects: const [],
          newId: () => 'id${_seq++}',
          now: _ts,
        );
        expect(resolved.newContexts.map((c) => c.name), [
          '@errands',
          '@At the office (2nd floor), desk',
        ]);
        expect(
          resolved.newTags.map((t) => (t.name, t.isPerson)),
          unorderedEquals([
            ('Sam', true),
            ('house', false),
            ('Urgent, really', false),
          ]),
        );
      },
    );

    test('notes off leaves out the outcome and every note', () {
      final share = ProjectShare.of(
        project: _project(outcome: 'Done when moved'),
        sections: const [],
        items: [_item('Pack', notes: 'Boxes in the garage')],
      );
      final text = writeTaskPaperProject(share, includeNotes: false);
      expect(text, 'Move apartment:\n\t- Pack\n');
      final plan = _read(text);
      expect(plan.projects.single.outcome, isNull);
      expect(plan.items.single.notes, isNull);
    });

    test('completed actions are written with @done only when asked', () {
      final share = ProjectShare.of(
        project: _project(),
        sections: [_section('s1', 'Kitchen', 0)],
        items: [_item('Open one', sectionId: 's1')],
        completed: [
          _item(
            'Done later',
            sectionId: 's1',
            completedAt: DateTime(2026, 11, 30, 18),
          ),
          _item('Done loose', completedAt: DateTime(2026, 11, 29, 8)),
        ],
      );
      final without = writeTaskPaperProject(share);
      expect(without, isNot(contains('Done')));
      final text = writeTaskPaperProject(share, includeCompleted: true);
      expect(
        text,
        'Move apartment:\n'
        '\t- Done loose @done(2026-11-29)\n'
        '\tKitchen:\n'
        '\t\t- Open one\n'
        '\t\t- Done later @done(2026-11-30)\n',
      );
      final plan = _read(text);
      expect(plan.items.map((i) => i.title), ['Open one']);
      expect(plan.warnings[ImportWarning.completedSkipped], 2);
    });

    test('only open Next, Waiting and Calendar Items of the project travel; '
        'personal fields stay home', () {
      final share = ProjectShare.of(
        project: _project(),
        sections: const [],
        items: [
          _item('Starred', focusedAt: _ts),
          _item('Later maybe', status: ItemStatus.someday),
          _item('Manual', status: ItemStatus.reference),
          _item('Unclarified', status: ItemStatus.inbox),
          _item('Original capture', status: ItemStatus.project),
          Item(
            id: 'other',
            title: 'Other project',
            status: ItemStatus.nextAction,
            projectId: 'q',
            createdAt: _ts,
            updatedAt: _ts,
          ),
        ],
      );
      expect(share.openActionCount, 1);
      final text = writeTaskPaperProject(share);
      expect(text, 'Move apartment:\n\t- Starred\n');
      expect(text, isNot(contains('area')));
    });

    test('a sequential project keeps its manual order', () {
      final share = ProjectShare.of(
        project: _project(sequential: true),
        sections: const [],
        items: [
          _item('C', order: 2),
          _item('A', order: 0),
          _item('B', order: 1),
        ],
      );
      final plan = _roundTrip(share);
      expect(plan.projects.single.sequential, isTrue);
      expect(plan.items.map((i) => i.title), ['A', 'B', 'C']);
      final parallel = _roundTrip(
        ProjectShare.of(
          project: _project(),
          sections: const [],
          items: [_item('A')],
        ),
      );
      expect(parallel.projects.single.sequential, isFalse);
    });

    test('a step whose section is gone travels in no section', () {
      final plan = _roundTrip(
        ProjectShare.of(
          project: _project(),
          sections: [_section('s1', 'Kept', 0)],
          items: [
            _item('Orphan', sectionId: 'deleted', order: 1),
            _item('Kept step', sectionId: 's1'),
          ],
        ),
      );
      expect(plan.items.map((i) => (i.title, i.section)), [
        ('Orphan', null),
        ('Kept step', 'Kept'),
      ]);
    });
  });

  test('a checklist goes along with the notes and comes back as one', () {
    final share = ProjectShare.of(
      project: _project(),
      sections: const [],
      items: [_item('Pack', id: 'pack', notes: 'Boxes are in the attic')],
      checklists: {
        'pack': Checklist(const [
          ChecklistItem(id: '1', itemId: 'pack', title: 'Tape', done: true),
          ChecklistItem(id: '2', itemId: 'pack', title: 'Labels:'),
          ChecklistItem(id: '3', itemId: 'pack', title: r'- [ ] odd @due(x)\'),
        ]),
      },
    );
    final item = _roundTrip(share).items.single;
    expect(item.title, 'Pack');
    expect(item.notes, 'Boxes are in the attic');
    expect(item.checklist, [
      (title: 'Tape', done: true),
      (title: 'Labels:', done: false),
      (title: r'- [ ] odd @due(x)\', done: false),
    ]);
    expect(
      writeTaskPaperProject(share, includeNotes: false),
      isNot(contains('Tape')),
    );
  });

  group('awkward text survives', () {
    test('titles with colons, leading marks, @words and backslashes', () {
      const titles = [
        'Ratio: 3:1',
        'Ends with colon:',
        '- starts with a dash',
        '* starts with a star',
        '[x] looks checked',
        '[ ] looks open',
        r'\ starts with a backslash',
        r'\- backslash dash',
        'Ask @sam about @due(tomorrow) and @phone',
        r'Literal \@sam stays',
        'email me@example.com',
        '✓ glyph first',
        '  extra   spaces\nand a newline  ',
      ];
      final share = ProjectShare.of(
        project: _project(title: '- Odd @project: name'),
        sections: [
          _section('s1', '* Section @home', 0),
          _section('s2', r'\Back', 1),
          _section('s3', 'Two:: colons', 2),
        ],
        items: [
          for (final (i, t) in titles.indexed)
            _item(t, order: i, sectionId: i.isEven ? null : 's1'),
          _item('in back', sectionId: 's2'),
          _item('in colons', sectionId: 's3'),
        ],
      );
      final plan = _roundTrip(share);
      expect(plan.projects.single.title, '- Odd @project: name');
      expect(plan.projects.single.sections, [
        '* Section @home',
        r'\Back',
        'Two:: colons',
      ]);
      final expected = [
        for (final (i, t) in titles.indexed)
          if (i.isEven) t.replaceAll(RegExp(r'\s+'), ' ').trim(),
        for (final (i, t) in titles.indexed)
          if (i.isOdd) t.replaceAll(RegExp(r'\s+'), ' ').trim(),
        'in back',
        'in colons',
      ];
      expect(plan.items.map((i) => i.title), expected);
      expect(plan.items.every((i) => i.tags.isEmpty), isTrue);
      expect(plan.items.every((i) => i.dueAt == null), isTrue);
      expect(plan.warnings, isEmpty);
    });

    test('note lines that look like tasks or headings stay notes', () {
      const notes =
          'Packing list:\n'
          '- tape\n'
          '* boxes\n'
          '• labels\n'
          '[ ] marker\n'
          '✓ checked glyph\n'
          'Time: @home\n'
          r'C:\path\'
          '\n'
          r'\leading backslash:'
          '\n'
          r'\- both\'
          '\n'
          '- dash and colon:\n'
          'Plain @tag(value) line';
      final share = ProjectShare.of(
        project: _project(outcome: 'Outcome:\n- not a task'),
        sections: [_section('s1', 'Inside', 0)],
        items: [
          _item('Loose', notes: notes),
          _item('Sectioned', sectionId: 's1', notes: notes),
        ],
      );
      final plan = _roundTrip(share);
      expect(plan.projects.single.outcome, 'Outcome:\n- not a task');
      expect(plan.projects.single.sections, ['Inside']);
      expect(
        plan.items.map(
          (i) => (i.title, i.section, i.notes, i.tags.join(' | ')),
        ),
        [('Loose', null, notes, ''), ('Sectioned', 'Inside', notes, '')],
      );
    });

    test('context names that are not bare words or are parameter names', () {
      final share = ProjectShare.of(
        project: _project(),
        sections: const [],
        items: [
          _item('a', contextId: 'c1'),
          _item('b', contextId: 'c2'),
          _item('c', contextId: 'c3'),
          _item('d', contextId: 'c4'),
          _item('e', contextId: 'c5'),
        ],
        contextNames: const {
          'c1': '@Phone',
          'c2': '@due',
          'c3': r'@back\slash)',
          'c4': '@電話',
          'c5': 'no-at',
        },
      );
      final text = writeTaskPaperProject(share);
      expect(text, contains('- d @電話\n'));
      expect(text, contains('- e @no-at\n'));
      final plan = _read(text);
      expect(plan.items.map((i) => i.tags.single), [
        '@Phone',
        '@due',
        r'@back\slash)',
        '@電話',
        '@no-at',
      ]);
    });
  });

  test('a trailing footer line would import as an Inbox task, so none is '
      'written', () {
    final text = writeTaskPaperProject(
      ProjectShare.of(
        project: _project(),
        sections: const [],
        items: [_item('Pack')],
      ),
    );
    expect(text, isNot(contains('Trayzero')));
    final withFooter = _read('$text\nShared from Trayzero\n');
    expect(
      withFooter.items.map((i) => (i.title, i.status)),
      contains(('Shared from Trayzero', ItemStatus.inbox)),
    );
  });
}
