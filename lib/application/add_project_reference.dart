import 'dart:io';

import '../core/clock.dart';
import '../core/id_generator.dart';
import '../data/db/database.dart';
import '../data/repositories/attachment_repository.dart';
import '../data/repositories/project_repository.dart';
import '../domain/entities/entities.dart';
import 'save_item.dart';

/// Saves new project support material and its optional photo together.
final class AddProjectReference {
  const AddProjectReference({
    required this.database,
    required this.projects,
    required this.saveItem,
    required this.attachments,
    required this.clock,
    required this.ids,
  });

  final AppDatabase database;
  final ProjectRepository projects;
  final SaveItem saveItem;
  final AttachmentRepository attachments;
  final Clock clock;
  final IdGenerator ids;

  Future<Item> call({
    required String projectId,
    required String title,
    String? notes,
    File? photo,
    String? photoName,
  }) async {
    final text = title.trim();
    if (text.isEmpty) throw ArgumentError('A reference needs a title');
    final note = notes?.trim();
    Attachment? attached;
    try {
      return await database.transaction(() async {
        if (await projects.getById(projectId) == null) {
          throw StateError('Project no longer exists');
        }
        final now = clock.now();
        final item = await saveItem.write(
          Item(
            id: ids.newId(),
            title: text,
            notes: note == null || note.isEmpty ? null : note,
            status: ItemStatus.reference,
            projectId: projectId,
            createdAt: now,
            updatedAt: now,
          ),
        );
        if (photo != null) {
          attached = await attachments.attach(
            itemId: item.id,
            kind: AttachmentKind.image,
            source: photo,
            originalName: photoName,
          );
        }
        return item;
      });
    } catch (_) {
      // A failed commit rolls back the rows. Clean up the copied photo too.
      final copied = attached;
      if (copied != null) await attachments.delete(copied);
      rethrow;
    }
  }
}
