import 'package:cleartray/domain/effective_area.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final ts = DateTime(2026, 5, 16);
  Item item({String? areaId, String? projectId}) => Item(
    id: 'i',
    title: 'i',
    status: ItemStatus.nextAction,
    areaId: areaId,
    projectId: projectId,
    createdAt: ts,
    updatedAt: ts,
  );
  Project project(String id, String? areaId) => Project(
    id: id,
    title: id,
    areaId: areaId,
    status: ProjectStatus.active,
    createdAt: ts,
    updatedAt: ts,
  );

  final projectAreas = projectAreaIds([
    project('p', 'home'),
    project('q', null),
  ]);

  test('projectAreaIds skips Projects without an Area', () {
    expect(projectAreas, {'p': 'home'});
  });

  test('an own Area wins over the Project Area', () {
    final i = item(areaId: 'work', projectId: 'p');
    expect(effectiveAreaId(i, projectAreas), 'work');
  });

  test('a task without its own Area inherits its Project Area', () {
    expect(effectiveAreaId(item(projectId: 'p'), projectAreas), 'home');
  });

  test('no own Area and no Project Area means unassigned', () {
    expect(effectiveAreaId(item(projectId: 'q'), projectAreas), isNull);
    expect(effectiveAreaId(item(), projectAreas), isNull);
  });
}
