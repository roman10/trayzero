import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/projects/project_preferences.dart';
import 'package:cleartray/features/projects/projects_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Project _p(String id, ProjectStatus status, {String? areaId}) {
  final ts = DateTime(2026, 5, 16);
  return Project(
    id: id,
    title: id,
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
}
