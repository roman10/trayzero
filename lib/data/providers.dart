import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../core/id_generator.dart' show idGeneratorProvider;
import 'db/database.dart';
import 'repositories/area_repository.dart';
import 'repositories/assistant_activity_repository.dart';
import 'repositories/assistant_client_repository.dart';
import 'repositories/assistant_limits_repository.dart';
import 'repositories/calendar_mirror_repository.dart';
import 'repositories/attachment_repository.dart';
import 'repositories/checklist_repository.dart';
import 'repositories/context_repository.dart';
import 'repositories/item_repository.dart';
import 'repositories/project_repository.dart';
import 'repositories/project_section_repository.dart';
import 'repositories/review_repository.dart';
import 'repositories/tag_repository.dart';
import 'repositories/list_section_repository.dart';

/// Database + repository wiring. Owned by the data layer; consumed by the
/// application layer (and, via the application facade, by features).
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final itemRepositoryProvider = Provider<ItemRepository>((ref) => ItemRepository(
      ref.watch(databaseProvider),
      ref.watch(clockProvider),
    ));

final projectRepositoryProvider = Provider<ProjectRepository>(
    (ref) => ProjectRepository(ref.watch(databaseProvider)));

final contextRepositoryProvider = Provider<ContextRepository>(
    (ref) => ContextRepository(ref.watch(databaseProvider)));

final tagRepositoryProvider = Provider<TagRepository>(
    (ref) => TagRepository(ref.watch(databaseProvider)));

final checklistRepositoryProvider = Provider<ChecklistRepository>(
  (ref) => ChecklistRepository(
    ref.watch(databaseProvider),
    ref.watch(idGeneratorProvider),
  ),
);

final reviewRepositoryProvider = Provider<ReviewRepository>(
    (ref) => ReviewRepository(ref.watch(databaseProvider)));

final areaRepositoryProvider = Provider<AreaRepository>(
    (ref) => AreaRepository(ref.watch(databaseProvider)));

final attachmentRepositoryProvider =
    Provider<AttachmentRepository>((ref) => AttachmentRepository(
          ref.watch(databaseProvider),
          ref.watch(clockProvider),
          ref.watch(idGeneratorProvider),
        ));

final calendarMirrorRepositoryProvider = Provider<CalendarMirrorRepository>(
  (ref) => CalendarMirrorRepository(ref.watch(databaseProvider)),
);

final referenceSectionRepositoryProvider = Provider<ReferenceSectionRepository>(
  (ref) => ReferenceSectionRepository(ref.watch(databaseProvider)),
);

final somedaySectionRepositoryProvider = Provider<SomedaySectionRepository>(
  (ref) => SomedaySectionRepository(ref.watch(databaseProvider)),
);

final projectSectionRepositoryProvider = Provider<ProjectSectionRepository>(
  (ref) => ProjectSectionRepository(ref.watch(databaseProvider)),
);

final assistantClientRepositoryProvider = Provider<AssistantClientRepository>(
  (ref) => AssistantClientRepository(ref.watch(databaseProvider)),
);

final assistantLimitsRepositoryProvider = Provider<AssistantLimitsRepository>(
  (ref) => AssistantLimitsRepository(ref.watch(databaseProvider)),
);

final assistantActivityRepositoryProvider =
    Provider<AssistantActivityRepository>(
      (ref) => AssistantActivityRepository(ref.watch(databaseProvider)),
    );
