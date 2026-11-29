import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/projects/projects_controller.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
