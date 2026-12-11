import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/projects/project_preferences.dart';
import 'package:cleartray/features/projects/projects_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Project _p(String id, ProjectStatus status, {String? areaId, String? title}) {
  final ts = DateTime(2026, 5, 16);
  return Project(
    id: id,
    title: title ?? id,
    status: status,
    areaId: areaId,
    createdAt: ts,
    updatedAt: ts,
  );
}

void main() {
  group('groupProjects', () {
    test('no areas: single Active section then status sections', () {
      final sections = groupProjects([
        _p('x1', ProjectStatus.dropped),
        _p('a1', ProjectStatus.active),
        _p('h1', ProjectStatus.onHold),
        _p('s1', ProjectStatus.someday),
        _p('d1', ProjectStatus.done),
      ], const []);

      expect(sections.map((s) => s.kind), [
        ProjectSectionKind.active,
        ProjectSectionKind.onHold,
        ProjectSectionKind.someday,
        ProjectSectionKind.completed,
        ProjectSectionKind.dropped,
      ]);
      // Dropped stays reachable, after Completed.
      expect(sections.last.projects.single.id, 'x1');
    });

    test('only dropped projects still yield a Dropped section', () {
      final sections = groupProjects(
        [_p('x1', ProjectStatus.dropped), _p('x2', ProjectStatus.dropped)],
        [const Area(id: 'work', name: 'Work')],
      );
      expect(sections.map((s) => s.kind), [ProjectSectionKind.dropped]);
      expect(sections.single.projects.map((p) => p.id), ['x1', 'x2']);
    });

    test('with areas: active grouped by area order then Unfiled', () {
      final areas = [
        const Area(id: 'work', name: 'Work'),
        const Area(id: 'home', name: 'Home'),
      ];
      final sections = groupProjects([
        _p('w1', ProjectStatus.active, areaId: 'work'),
        _p('u1', ProjectStatus.active),
        _p('h1', ProjectStatus.active, areaId: 'home'),
      ], areas);

      expect(sections.map((s) => s.kind), [
        ProjectSectionKind.area,
        ProjectSectionKind.area,
        ProjectSectionKind.unfiled,
      ]);
      expect(sections.map((s) => s.areaName), ['Work', 'Home', null]);
      expect(sections[0].projects.single.id, 'w1');
      expect(sections[2].projects.single.id, 'u1');
    });

    test('areas with no active projects fall back to no Active section', () {
      final sections = groupProjects(
        [_p('h1', ProjectStatus.onHold)],
        [const Area(id: 'work', name: 'Work')],
      );
      expect(sections.map((s) => s.kind), [ProjectSectionKind.onHold]);
    });

    test('a project with an unknown Area is listed as Unfiled', () {
      final sections = groupProjects(
        [_p('g1', ProjectStatus.active, areaId: 'deleted')],
        [const Area(id: 'work', name: 'Work')],
      );
      expect(sections.single.kind, ProjectSectionKind.unfiled);
      expect(sections.single.projects.single.id, 'g1');
    });

    test('empty input yields no sections', () {
      expect(groupProjects(const [], const []), isEmpty);
    });
  });

  group('projectListEntries', () {
    final sections = groupProjects([
      _p('a1', ProjectStatus.active),
      _p('h1', ProjectStatus.onHold),
      _p('d1', ProjectStatus.done),
      _p('d2', ProjectStatus.done),
      _p('x1', ProjectStatus.dropped),
    ], const []);

    String describe(ProjectListEntry e) => switch (e) {
      ProjectListHeading(:final section) => 'heading ${section.kind.name}',
      ProjectListFold(:final section, :final open) =>
        'fold ${section.kind.name} ${open ? 'open' : 'closed'}',
      ProjectListProject(:final project) => project.id,
    };

    test('history sections are one row each until opened', () {
      expect(projectListEntries(sections, const {}).map(describe), [
        'heading active',
        'a1',
        'fold onHold closed',
        'fold completed closed',
        'fold dropped closed',
      ]);
      expect(
        projectListEntries(sections, const {
          ProjectSectionKind.completed,
        }).map(describe),
        [
          'heading active',
          'a1',
          'fold onHold closed',
          'fold completed open',
          'd1',
          'd2',
          'fold dropped closed',
        ],
      );
    });

    test('active and Area sections never fold', () {
      expect(ProjectSectionKind.values.where((k) => k.folds), [
        ProjectSectionKind.onHold,
        ProjectSectionKind.someday,
        ProjectSectionKind.completed,
        ProjectSectionKind.dropped,
      ]);
    });

    test('foldingSectionOf finds the history section of a project', () {
      expect(foldingSectionOf(sections, 'd2'), ProjectSectionKind.completed);
      expect(foldingSectionOf(sections, 'a1'), isNull);
      expect(foldingSectionOf(sections, 'missing'), isNull);
      expect(foldingSectionOf(sections, null), isNull);
    });
  });

  group('ProjectSectionFolds', () {
    test('keeps the unfolded sections across launches', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final folds = ProjectSectionFolds(prefs);
      expect(folds.state, isEmpty);
      await folds.setOpen(ProjectSectionKind.dropped, true);
      await folds.setOpen(ProjectSectionKind.onHold, true);
      // Active sections do not fold, so nothing is saved for them.
      await folds.setOpen(ProjectSectionKind.active, true);
      expect(prefs.getStringList('projects_open_sections_v1'), [
        'onHold',
        'dropped',
      ]);
      expect(ProjectSectionFolds(prefs).state, {
        ProjectSectionKind.onHold,
        ProjectSectionKind.dropped,
      });
      await folds.setOpen(ProjectSectionKind.dropped, false);
      expect(ProjectSectionFolds(prefs).state, {ProjectSectionKind.onHold});
    });

    test('ignores names it does not know', () async {
      SharedPreferences.setMockInitialValues({
        'projects_open_sections_v1': ['completed', 'archived', 'area'],
      });
      final prefs = await SharedPreferences.getInstance();
      expect(ProjectSectionFolds(prefs).state, {ProjectSectionKind.completed});
    });
  });

  group('sorting by name', () {
    List<String> titles(List<Project> list) => [for (final p in list) p.title];

    test('folds case and accents, and reads numbers as numbers', () {
      final list = [
        _p('1', ProjectStatus.active, title: 'zebra'),
        _p('2', ProjectStatus.active, title: 'Étude'),
        _p('3', ProjectStatus.active, title: 'apple'),
        _p('4', ProjectStatus.active, title: 'Banana'),
        _p('5', ProjectStatus.active, title: 'Step 10'),
        _p('6', ProjectStatus.active, title: 'Step 2'),
        _p('7', ProjectStatus.active, title: 'ecole'),
      ];
      expect(titles(sortProjects(list, ProjectSortOrder.name)), [
        'apple',
        'Banana',
        'ecole',
        'Étude',
        'Step 2',
        'Step 10',
        'zebra',
      ]);
    });

    test('ties fall to the exact title, then the id', () {
      final list = [
        _p('b', ProjectStatus.active, title: 'Taxes'),
        _p('c', ProjectStatus.active, title: 'taxes'),
        _p('a', ProjectStatus.active, title: 'Taxes'),
        _p('d', ProjectStatus.active, title: 'Tàxes'),
      ];
      final sorted = sortProjects(list, ProjectSortOrder.name);
      expect([for (final p in sorted) p.id], ['a', 'b', 'd', 'c']);
      // The same order from any starting order.
      expect(
        [
          for (final p in sortProjects(
            list.reversed.toList(),
            ProjectSortOrder.name,
          ))
            p.id,
        ],
        ['a', 'b', 'd', 'c'],
      );
      expect(compareProjectsByName(list[0], list[2]), greaterThan(0));
    });

    test('recently changed keeps the given (repository) order', () {
      final list = [
        _p('1', ProjectStatus.active, title: 'zebra'),
        _p('2', ProjectStatus.active, title: 'apple'),
      ];
      expect(titles(sortProjects(list, ProjectSortOrder.recentlyChanged)), [
        'zebra',
        'apple',
      ]);
    });

    test('groupProjects orders every section', () {
      final areas = [const Area(id: 'work', name: 'Work')];
      final list = [
        _p('w2', ProjectStatus.active, areaId: 'work', title: 'Write'),
        _p('w1', ProjectStatus.active, areaId: 'work', title: 'audit'),
        _p('u2', ProjectStatus.active, title: 'Zine'),
        _p('u1', ProjectStatus.active, title: 'Bike'),
        _p('d2', ProjectStatus.done, title: 'Old site'),
        _p('d1', ProjectStatus.done, title: 'Move'),
      ];
      List<List<String>> ids(ProjectSortOrder sort) => [
        for (final s in groupProjects(list, areas, sort: sort))
          [for (final p in s.projects) p.id],
      ];
      expect(ids(ProjectSortOrder.name), [
        ['w1', 'w2'],
        ['u1', 'u2'],
        ['d1', 'd2'],
      ]);
      expect(ids(ProjectSortOrder.recentlyChanged), [
        ['w2', 'w1'],
        ['u2', 'u1'],
        ['d2', 'd1'],
      ]);
    });
  });

  group('Area folds', () {
    final areas = [
      const Area(id: 'work', name: 'Work'),
      const Area(id: 'home', name: 'Home'),
    ];
    final sections = groupProjects([
      _p('w1', ProjectStatus.active, areaId: 'work'),
      _p('h1', ProjectStatus.active, areaId: 'home'),
      _p('u1', ProjectStatus.active),
      _p('d1', ProjectStatus.done),
    ], areas);

    String describe(ProjectListEntry e) => switch (e) {
      ProjectListHeading(:final section, :final open) =>
        'heading ${section.areaFoldKey} ${open ? 'open' : 'closed'}',
      ProjectListFold(:final section, :final open) =>
        'fold ${section.kind.name} ${open ? 'open' : 'closed'}',
      ProjectListProject(:final project) => project.id,
    };

    test('Area and Unfiled headings fold by key; history by kind', () {
      expect(
        projectListEntries(
          sections,
          const {ProjectSectionKind.completed},
          foldedAreas: const {'home', unfiledFoldKey},
        ).map(describe),
        [
          'heading work open',
          'w1',
          'heading home closed',
          'heading _unfiled closed',
          'fold completed open',
          'd1',
        ],
      );
      expect(projectListEntries(sections, const {}).map(describe), [
        'heading work open',
        'w1',
        'heading home open',
        'h1',
        'heading _unfiled open',
        'u1',
        'fold completed closed',
      ]);
    });

    test('a single Active list has no fold', () {
      final single = groupProjects([_p('a1', ProjectStatus.active)], const []);
      final entries = projectListEntries(
        single,
        const {},
        foldedAreas: const {unfiledFoldKey},
      );
      expect(entries.map((e) => e is ProjectListProject), [false, true]);
      expect((entries.first as ProjectListHeading).folds, isFalse);
    });

    test('areaFoldKeyOf finds the Area or Unfiled section of a project', () {
      expect(areaFoldKeyOf(sections, 'h1'), 'home');
      expect(areaFoldKeyOf(sections, 'u1'), unfiledFoldKey);
      expect(areaFoldKeyOf(sections, 'd1'), isNull);
      expect(areaFoldKeyOf(sections, null), isNull);
    });
  });

  group('preferences', () {
    test('the sort order defaults to Name and is kept', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final sort = ProjectSortOrderPreference(prefs);
      expect(sort.state, ProjectSortOrder.name);
      await sort.set(ProjectSortOrder.recentlyChanged);
      expect(prefs.getString('projects_sort_order_v1'), 'recentlyChanged');
      expect(
        ProjectSortOrderPreference(prefs).state,
        ProjectSortOrder.recentlyChanged,
      );
    });

    test('an unknown sort order reads as Name', () async {
      SharedPreferences.setMockInitialValues({
        'projects_sort_order_v1': 'priority',
      });
      final prefs = await SharedPreferences.getInstance();
      expect(ProjectSortOrderPreference(prefs).state, ProjectSortOrder.name);
    });

    test('the page keeps its folded areas', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final folds = ProjectAreaFolds(prefs);
      expect(folds.state, isEmpty);
      await folds.setFolded('work', true);
      await folds.setFolded(unfiledFoldKey, true);
      expect(ProjectAreaFolds(prefs).state, {'work', unfiledFoldKey});
      await folds.setFolded('work', false);
      expect(ProjectAreaFolds(prefs).state, {unfiledFoldKey});
      // The sidebar's folds are its own.
      expect(SidebarAreaFolds(prefs).state, isNull);
    });

    test('the sidebar saves its whole state from the first choice', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final folds = SidebarAreaFolds(prefs);
      expect(folds.state, isNull);
      // The default folded every area; unfolding one keeps the others.
      await folds.setFolded('work', false, current: {'work', 'home'});
      expect(folds.state, {'home'});
      expect(prefs.getStringList('sidebar_folded_areas_v1'), ['home']);
      // From then on the saved state is the base.
      await folds.setFolded('work', true, current: const {});
      expect(SidebarAreaFolds(prefs).state, {'home', 'work'});
      expect(ProjectAreaFolds(prefs).state, isEmpty);
    });
  });
}
