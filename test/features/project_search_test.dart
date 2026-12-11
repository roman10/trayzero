import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/projects/project_search.dart';
import 'package:flutter_test/flutter_test.dart';

Project _p(
  String id,
  String title, {
  ProjectStatus status = ProjectStatus.active,
  String? outcome,
  String? areaId,
}) {
  final ts = DateTime(2026, 12, 10);
  return Project(
    id: id,
    title: title,
    status: status,
    outcome: outcome,
    areaId: areaId,
    createdAt: ts,
    updatedAt: ts,
  );
}

void main() {
  const areas = [
    Area(id: 'work', name: 'Wörk'),
    Area(id: 'home', name: 'Home'),
  ];

  List<String> ids(List<Project> projects, String query) => [
    for (final p in projectsMatchingQuery(projects, query, areas: areas)) p.id,
  ];

  test('matches title, outcome and Area name, folding case and accents', () {
    final projects = [
      _p('title', 'Kitchen remodel'),
      _p('outcome', 'House', outcome: 'New KITCHEN is usable'),
      _p('area', 'Quarterly plan', areaId: 'work'),
      _p('none', 'Garden', areaId: 'home'),
    ];
    expect(ids(projects, 'kitchen'), ['title', 'outcome']);
    expect(ids(projects, 'work'), ['area']);
    expect(ids(projects, 'WÖRK'), ['area']);
    expect(ids(projects, '   '), isEmpty);
    // Without the Areas, only titles and outcomes match.
    expect(projectsMatchingQuery(projects, 'work').map((p) => p.id), isEmpty);
  });

  test('a deleted Area matches nothing', () {
    final projects = [_p('orphan', 'Taxes', areaId: 'gone')];
    expect(ids(projects, 'gone'), isEmpty);
  });

  test('active first, then the best match within each status', () {
    final projects = [
      _p('done-prefix', 'Tax return 2025', status: ProjectStatus.done),
      _p('outcome', 'Paperwork', outcome: 'Tax filed'),
      _p('inside', 'Property tax appeal'),
      _p('prefix', 'Taxes 2026'),
      _p('dropped', 'Tax lawyer', status: ProjectStatus.dropped),
      _p('held', 'Old tax box', status: ProjectStatus.onHold),
    ];
    expect(ids(projects, 'tax'), [
      'prefix',
      'inside',
      'outcome',
      'held',
      'done-prefix',
      'dropped',
    ]);
  });
}
