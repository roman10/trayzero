// PathProviderPlatform is a transitive dependency of the native plugin.
// ignore_for_file: depend_on_referenced_packages

import 'dart:io';

import 'package:cleartray/application/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import '../support/harness.dart';

class _TestPaths extends PathProviderPlatform with MockPlatformInterfaceMixin {
  _TestPaths(this.path);
  final String path;

  @override
  Future<String?> getApplicationSupportPath() async => path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late TestEnv env;
  late Directory directory;

  setUp(() async {
    env = await TestEnv.create();
    directory = Directory.systemTemp.createTempSync('trayzero-project-ref-');
    final original = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _TestPaths(directory.path);
    addTearDown(() => PathProviderPlatform.instance = original);
  });

  tearDown(() async {
    await env.dispose();
    directory.deleteSync(recursive: true);
  });

  Future<void> upsertProject(String id) async {
    final time = env.clock.now();
    await env
        .container()
        .read(projectRepositoryProvider)
        .upsert(
          Project(
            id: id,
            title: id,
            status: ProjectStatus.active,
            createdAt: time,
            updatedAt: time,
          ),
        );
  }

  test('failed photo import rolls back the item; retry saves both', () async {
    final container = env.container();
    final addReference = container.read(addProjectReferenceProvider);
    final items = container.read(itemRepositoryProvider);
    final attachments = container.read(attachmentRepositoryProvider);
    await upsertProject('p1');
    final photo = File('${directory.path}/wall.png');

    Future<Item> save() => addReference(
      projectId: 'p1',
      title: 'Wall measurements',
      notes: '50 × 70 cm',
      photo: photo,
      photoName: 'wall.png',
    );

    await expectLater(save(), throwsA(isA<FileSystemException>()));
    expect(await items.getForProject('p1'), isEmpty);
    expect(await attachments.watchSummaries().first, isEmpty);

    photo.writeAsStringSync('example photo');
    final ref = await save();
    expect(ref.status, ItemStatus.reference);
    expect(ref.projectId, 'p1');
    expect(ref.notes, '50 × 70 cm');
    expect(await items.getForProject('p1'), hasLength(1));
    final attachment = (await attachments.getForItem(ref.id)).single;
    expect(attachment.kind, AttachmentKind.image);
    final copied = File(await attachments.absolutePathOf(attachment));
    expect(copied.readAsStringSync(), 'example photo');

    final sections = container.read(referenceSectionRepositoryProvider);
    final section = await sections.create('Home');
    await sections.file(ref.id, section);
    final projectSections = container.read(projectSectionRepositoryProvider);
    final projectSection = await projectSections.create(
      'p1',
      'Preparation',
      id: 'prep',
    );
    await items.upsert(ref.copyWith(sectionId: projectSection.id));

    final removal = (await items.detachReference(ref.id, 'p1'))!;
    expect(await items.getForProject('p1'), isEmpty);
    expect((await items.getById(ref.id))?.status, ItemStatus.reference);
    expect((await items.getById(ref.id))?.sectionId, isNull);
    expect(await sections.watchFilings().first, {ref.id: section});
    expect(await attachments.getForItem(ref.id), hasLength(1));
    expect(copied.existsSync(), isTrue);

    expect(await items.undoReferenceDetach(removal), isTrue);
    final restored = (await items.getForProject('p1')).single;
    expect(restored.id, ref.id);
    expect(restored.sectionId, projectSection.id);
    expect(await attachments.getForItem(ref.id), hasLength(1));

    final secondRemoval = (await items.detachReference(ref.id, 'p1'))!;
    await projectSections.delete(projectSection.id);
    expect(await items.undoReferenceDetach(secondRemoval), isTrue);
    expect((await items.getForProject('p1')).single.sectionId, isNull);

    await container.read(deleteItemProvider)(ref.id);
    expect(await items.getById(ref.id), isNull);
    expect(await attachments.getForItem(ref.id), isEmpty);
    expect(copied.existsSync(), isFalse);
  });

  test(
    'detach Undo cannot override a move or recreate a deleted reference',
    () async {
      final container = env.container();
      final items = container.read(itemRepositoryProvider);
      await upsertProject('p1');
      await upsertProject('p2');
      final ref = await container.read(addProjectReferenceProvider)(
        projectId: 'p1',
        title: 'Measurements',
      );
      final removal = (await items.detachReference(ref.id, 'p1'))!;
      await items.upsert(ref.copyWith(projectId: 'p2'));

      expect(await items.undoReferenceDetach(removal), isFalse);
      expect((await items.getById(ref.id))?.projectId, 'p2');
      await items.delete(ref.id);
      expect(await items.undoReferenceDetach(removal), isFalse);
      expect(await items.getById(ref.id), isNull);
    },
  );
}
