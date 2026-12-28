import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui' show Rect;

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/backup_files.dart';
import '../core/clock.dart';
import '../data/db/database.dart';
import '../data/db/merge_duplicate_contexts.dart';
import '../data/providers.dart';
import '../data/recurrence_month_day_column.dart';
import '../data/repositories/area_repository.dart';
import '../data/repositories/attachment_repository.dart';
import '../data/repositories/checklist_repository.dart';
import '../data/repositories/context_repository.dart';
import '../data/repositories/item_repository.dart';
import '../data/repositories/project_repository.dart';
import '../data/repositories/project_section_repository.dart';
import '../data/repositories/review_repository.dart';
import '../data/repositories/tag_repository.dart';
import '../data/sync/away_journal.dart';
import '../domain/calendar_date.dart';
import '../domain/entities/entities.dart';
import '../domain/import/import_plan.dart' show normalizeContextName;
import '../domain/checklist_text.dart' show cleanChecklistTitle;
import '../domain/tags.dart';

/// A portable JSON snapshot of user content. Native calendar ownership and
/// device preferences deliberately stay on the device that owns them.
class BackupService {
  BackupService({
    required this.database,
    required this.items,
    required this.projects,
    required this.contexts,
    required this.areas,
    required this.attachments,
    required this.reviews,
    required this.tags,
    required this.checklists,
    required this.files,
    required this.clock,
    this.runInBackground = runInIsolate,
  });
  final AppDatabase database;
  final ItemRepository items;
  final ProjectRepository projects;
  final ContextRepository contexts;
  final AreaRepository areas;
  final AttachmentRepository attachments;
  final ReviewRepository reviews;
  final TagRepository tags;
  final ChecklistRepository checklists;
  final BackupFiles files;
  final Clock clock;

  /// Where encoding and decoding of the whole backup runs, away from the UI
  /// isolate; database and file access stay on the calling isolate.
  final BackgroundRun runInBackground;
  Future<void> _importTail = Future.value();

  // v1–v4: tasks, projects, contexts, areas and recurrence.
  // v5: + attachment metadata/bytes and Review history.
  // v6: + current step of incomplete Weekly Reviews.
  // v7: + Item Today focus and Project last-reviewed time (ADR 0007).
  // v8: + tags and each Item's tag ids (ADR 0010).
  // Item areaId, priority, isAppointment and isAllDay are optional additive
  // fields.
  // v9: reference sections and optional single-section filing.
  // v10: + Project sequential mode.
  // v11: + Project sections and each Item's section id (ADR 0015), and each
  //   Item's manual Today place, focusRank (ADR 0021; optional, additive).
  // v12: + the AI assistant that added an Item or Project, addedBy
  //   (ADR 0023 §7; optional, additive: older backups restore without it).
  // v13: + Someday sections and each Item's somedaySectionId (ADR 0025;
  //   optional, additive: older backups keep this device's filings).
  // v14: + a Project's default context, defaultContextId (ADR 0027; optional,
  //   additive: older backups keep this device's).
  // v15: phase ordering and the action order within each section.
  // v16: a date-only due date, start date, repeat end or Project due date
  //   is its day (`2026-05-10`), and one with a time its instant in UTC
  //   (ADR 0032). Older backups wrote both as local wall-clock time, which
  //   still reads as before: midnight is a date.
  // v17: + each Item's checklist, in order (ADR 0037; additive: older backups
  //   keep this device's).
  static const int formatVersion = 17;

  /// The backup as a map. Trashed items are left out unless [includeTrash]:
  /// a backup made before something discards the device's data must hold
  /// all of it (the format already carries each item's status, so older
  /// readers restore such a file, trashed items included).
  Future<Map<String, Object?>> export({bool includeTrash = false}) async =>
      _completeInBackground(
        runInBackground,
        await exportPending(includeTrash: includeTrash),
      );

  /// The backup with its attachment files not read yet (see
  /// [PendingBackup]): database rows are gathered here, on the calling
  /// isolate, while the files can be read and encoded elsewhere.
  Future<PendingBackup> exportPending({bool includeTrash = false}) async {
    late List<Item> allItems;
    late List<Attachment> allAttachments;
    late List<ReviewLog> allReviews;
    late List<GtdContext> allContexts;
    late List<Area> allAreas;
    late List<Tag> allTags;
    late Map<String, List<String>> itemTagIds;
    late Map<String, Checklist> itemChecklists;
    late List<ReferenceSectionRow> sections;
    late Map<String, String> filings;
    late List<SomedaySectionRow> somedaySections;
    late Map<String, String> somedayFilings;
    late List<Section> projectSections;
    final allProjects = <Project>[];
    await database.transaction(() async {
      allItems = await items.allRestorable(includeTrash: includeTrash);
      for (final s in ProjectStatus.values) {
        allProjects.addAll(await projects.watchByStatus(s).first);
      }
      allContexts = await contexts.all();
      allAreas = await areas.watchAll().first;
      allAttachments = await attachments.allForItems(allItems.map((i) => i.id));
      allReviews = await reviews.all();
      sections = await database.select(database.referenceSections).get();
      filings = {
        for (final f in await database.select(database.referenceFilings).get())
          f.itemId: f.sectionId,
      };
      somedaySections = await database.select(database.somedaySections).get();
      somedayFilings = {
        for (final f in await database.select(database.somedayFilings).get())
          f.itemId: f.sectionId,
      };
      allTags = await tags.all();
      itemTagIds = await tags.allItemTagIds();
      itemChecklists = await checklists.allByItem();
      projectSections = await ProjectSectionRepository(database).all();
    });
    final media = [
      for (final a in allAttachments)
        // A file another device attached that has not reached this one yet
        // (device sync, ADR 0020 §5): the devices holding it back it up.
        if (a.path.isNotEmpty)
          {
            'id': a.id,
            'itemId': a.itemId,
            'kind': a.kind.name,
            'name': a.name,
            'createdAt': a.createdAt.toIso8601String(),
            'extension':
                RegExp(r'\.[a-zA-Z0-9]{1,10}$').firstMatch(a.path)?.group(0) ??
                '',
            PendingBackup.pathKey: a.path,
          },
    ];
    final reader = await files.attachmentReader();
    return PendingBackup({
      'version': formatVersion,
      'exportedAt': clock.now().toIso8601String(),
      'contexts': allContexts.map(_contextToJson).toList(),
      'areas': allAreas.map(_areaToJson).toList(),
      'projects': allProjects.map(_projectToJson).toList(),
      'projectSections': [
        for (final s in projectSections)
          {
            'id': s.id,
            'projectId': s.projectId,
            'title': s.title,
            'sortOrder': s.sortOrder,
            'oneAtATime': s.oneAtATime,
          },
      ],
      'referenceSections': [
        for (final s in sections) {'id': s.id, 'name': s.name},
      ],
      'somedaySections': [
        for (final s in somedaySections) {'id': s.id, 'name': s.name},
      ],
      'tags': allTags.map(_tagToJson).toList(),
      'items': [
        for (final i in allItems)
          {
            ..._itemToJson(i),
            'referenceSectionId': filings[i.id],
            'somedaySectionId': somedayFilings[i.id],
            'tagIds': itemTagIds[i.id] ?? const <String>[],
            'checklist': [
              for (final line in itemChecklists[i.id] ?? Checklist.empty)
                {'id': line.id, 'title': line.title, 'done': line.done},
            ],
          },
      ],
      'attachments': media,
      'reviews': allReviews.map(_reviewToJson).toList(),
    }, reader);
  }

  /// The backup file's text. Attachment files are read and encoded in the
  /// background; missing files fail the export.
  Future<String> exportJson({bool includeTrash = false}) async =>
      _encodeJsonInBackground(
        runInBackground,
        await exportPending(includeTrash: includeTrash),
      );

  String get suggestedFileName {
    final stamp = clock
        .now()
        .toIso8601String()
        .replaceAll(':', '-')
        .split('.')
        .first;
    return 'trayzero-backup-$stamp.json';
  }

  Future<File> exportToFile({bool includeTrash = false}) async {
    final json = await exportJson(includeTrash: includeTrash);
    return files.writeBackup(suggestedFileName, json);
  }

  /// Exports to a file and opens the share sheet for it; see
  /// [BackupFiles.shareBackup] for the result.
  Future<bool> shareBackup({
    Rect? sharePositionOrigin,
    bool includeTrash = false,
  }) async => files.shareBackup(
    await exportToFile(includeTrash: includeTrash),
    sharePositionOrigin: sharePositionOrigin,
  );

  Future<int> import(Map<String, Object?> raw) async {
    final previous = _importTail;
    final done = Completer<void>();
    _importTail = done.future;
    try {
      await previous;
      return await _restore(
        await _decodeInBackground(runInBackground, raw, clock.now()),
      );
    } finally {
      done.complete();
    }
  }

  Future<int> _restore(_BackupSnapshot snapshot) async {
    final staged = <Attachment>[];
    final oldFiles = <String>[];
    try {
      for (final a in snapshot.attachments) {
        final path = await files.writeAttachment(
          a.bytes,
          extension: a.extension,
        );
        staged.add(a.attachmentAt(path));
      }
      await database.transaction(() async {
        for (final a in staged) {
          final old = await attachments.getById(a.id);
          if (old != null) oldFiles.add(old.path);
        }
        final contextPlan = _planContextRestore(
          snapshot.contexts,
          await contexts.all(),
        );
        await contexts.upsertAll(contextPlan.upserts);
        await areas.upsertAll(snapshot.areas);
        // Project Areas have no foreign key; drop ones that exist neither in
        // the backup nor on this device so the Project stays visible.
        final knownAreaIds = {
          for (final a in await database.select(database.areas).get()) a.id,
        };
        // Default contexts follow the same rule, after landing where the
        // backup's contexts did.
        final knownContextIds = {for (final c in await contexts.all()) c.id};
        final restoredProjects = <Project>[];
        for (final p in snapshot.projects) {
          var defaultContextId =
              snapshot.projectsWithDefaultContextField.contains(p.id)
              ? contextPlan.idMap[p.defaultContextId] ?? p.defaultContextId
              : (await projects.getById(p.id))?.defaultContextId;
          if (!knownContextIds.contains(defaultContextId)) {
            defaultContextId = null;
          }
          restoredProjects.add(
            p.copyWith(
              clearArea: p.areaId != null && !knownAreaIds.contains(p.areaId),
              defaultContextId: defaultContextId,
              clearDefaultContext: defaultContextId == null,
            ),
          );
        }
        await projects.upsertAll(restoredProjects);
        await ProjectSectionRepository(
          database,
        ).upsertAll(snapshot.projectSections);
        final plan = planTagRestore(snapshot.tags, await tags.all());
        await tags.upsertAll(plan.upserts, createdAt: clock.now());
        // An in-place restore keeps this device's native event association;
        // portable backups never import another device's calendar ids.
        final restoredItems = <Item>[];
        for (final i in snapshot.items) {
          final existing = await items.getById(i.id);
          restoredItems.add(
            i.copyWith(
              contextId: contextPlan.idMap[i.contextId],
              calendarEventId: existing?.calendarEventId,
              priority: snapshot.itemsWithPriorityField.contains(i.id)
                  ? null
                  : existing?.priority,
              areaId: snapshot.itemsWithAreaField.contains(i.id)
                  ? null
                  : existing?.areaId,
              // Pre-v11 rows keep this device's section while the Item stays
              // in the same Project.
              sectionId:
                  snapshot.itemsWithSectionField.contains(i.id) ||
                      existing?.projectId != i.projectId
                  ? null
                  : existing?.sectionId,
            ),
          );
        }
        await items.upsertAll(restoredItems);
        // A backup from a device that hit the duplicate-context bug holds
        // both copies; collapse them as the v23 upgrade does.
        await mergeDuplicateContexts(database);
        await database.batch((batch) {
          batch.insertAllOnConflictUpdate(
            database.referenceSections,
            snapshot.sections,
          );
          for (final entry in snapshot.filings.entries) {
            final section = entry.value;
            if (section == null) {
              batch.deleteWhere(
                database.referenceFilings,
                (f) => f.itemId.equals(entry.key),
              );
            } else {
              batch.insertAllOnConflictUpdate(database.referenceFilings, [
                ReferenceFilingRow(itemId: entry.key, sectionId: section),
              ]);
            }
          }
          batch.insertAllOnConflictUpdate(
            database.somedaySections,
            snapshot.somedaySections,
          );
          for (final entry in snapshot.somedayFilings.entries) {
            final section = entry.value;
            if (section == null) {
              batch.deleteWhere(
                database.somedayFilings,
                (f) => f.itemId.equals(entry.key),
              );
            } else {
              batch.insertAllOnConflictUpdate(database.somedayFilings, [
                SomedayFilingRow(itemId: entry.key, sectionId: section),
              ]);
            }
          }
        });
        // v8+ Items carry their exact tag set; older backups leave tags as
        // they are.
        await tags.replaceItemTags({
          for (final MapEntry(key: itemId, value: ids)
              in snapshot.itemTagIds.entries)
            itemId: ids.map((id) => plan.idMap[id]!),
        });
        await checklists.replaceAll(snapshot.checklists);
        await attachments.upsertAll(staged);
        await reviews.upsertAll(snapshot.reviews);
        // Restored values are old: kept as changes made since leaving a sync
        // space, they would go out as new (ADR 0020 §9).
        await discardAwayJournal(database);
      });
    } catch (_) {
      for (final a in staged) {
        await _discard(a.path);
      }
      rethrow;
    }
    // Old files are retired only after the new rows and files are committed.
    for (final path in oldFiles) {
      await _discard(path);
    }
    return snapshot.contexts.length +
        snapshot.areas.length +
        snapshot.projects.length +
        snapshot.tags.length +
        snapshot.sections.length +
        snapshot.somedaySections.length +
        snapshot.projectSections.length +
        snapshot.items.length +
        staged.length +
        snapshot.reviews.length;
  }

  /// How restored backup contexts land among [local] ones. A backup context
  /// with a new id whose name matches a local context the backup doesn't
  /// mention takes over that local row instead of adding a second context
  /// with the same name. A fresh install seeds its default contexts under
  /// new ids, so without this a restore from onboarding lists every context
  /// twice. Each local context absorbs at most one backup context, so the
  /// device ends up with the backup's contexts plus its unrelated ones.
  static ({List<GtdContext> upserts, Map<String, String> idMap})
  _planContextRestore(List<GtdContext> backup, List<GtdContext> local) {
    final localIds = {for (final c in local) c.id};
    final backupIds = {for (final c in backup) c.id};
    final unclaimed = <String, GtdContext>{};
    for (final c in local) {
      if (backupIds.contains(c.id)) continue;
      final key = normalizeContextName(c.name);
      if (key.isNotEmpty) unclaimed.putIfAbsent(key, () => c);
    }
    final upserts = <GtdContext>[];
    final idMap = <String, String>{};
    for (final b in backup) {
      final target = localIds.contains(b.id)
          ? null
          : unclaimed.remove(normalizeContextName(b.name));
      if (target == null) {
        upserts.add(b);
        continue;
      }
      idMap[b.id] = target.id;
      upserts.add(
        GtdContext(
          id: target.id,
          name: b.name,
          icon: b.icon,
          color: b.color,
          sortOrder: b.sortOrder,
        ),
      );
    }
    return (upserts: upserts, idMap: idMap);
  }

  Future<void> _discard(String path) async {
    try {
      // Equal files synced from other devices are stored once.
      if (await attachments.pathInUse(path)) return;
      await files.deleteAttachment(path);
    } catch (_) {
      // Best-effort retirement of an unreferenced file must not turn a
      // successfully committed restore into an apparent failed import.
    }
  }
}

/// Runs [computation] away from the UI isolate. Fake-async widget tests,
/// where an isolate never completes, inject one that runs it in place.
typedef BackgroundRun =
    Future<R> Function<R>(FutureOr<R> Function() computation);

Future<R> runInIsolate<R>(FutureOr<R> Function() computation) =>
    Isolate.run(computation);

// Top-level so each isolate closure captures only its arguments, never the
// service and its database.
Future<Map<String, Object?>> _completeInBackground(
  BackgroundRun run,
  PendingBackup backup,
) => run(backup.complete);

Future<String> _encodeJsonInBackground(
  BackgroundRun run,
  PendingBackup backup,
) => run(
  () async =>
      const JsonEncoder.withIndent('  ').convert(await backup.complete()),
);

Future<_BackupSnapshot> _decodeInBackground(
  BackgroundRun run,
  Map<String, Object?> raw,
  DateTime now,
) => run(() => _decode(raw, now));

/// Validates every row and every embedded file before the confirmation UI
/// or restore changes anything. Versions 1–4 can omit the new sections.
/// Throws a [FormatException] (or a cast error) for an invalid backup.
void validateBackup(Map<String, Object?> raw) {
  _decode(raw, DateTime.now());
}

_BackupSnapshot _decode(Map<String, Object?> raw, DateTime now) {
  final version = raw['version'];
  if (version != null &&
      (version is! int ||
          version < 1 ||
          version > BackupService.formatVersion)) {
    throw const FormatException('Unsupported backup format version');
  }
  final itemRows = _rows(raw, 'items');
  final days = version is int && version >= 16;
  final itms = itemRows.map((m) => _itemFromJson(m, now, days)).toList();
  final areaRows = _rows(raw, 'areas').map(_areaFromJson).toList();
  final areaIds = areaRows.map((a) => a.id).toSet();
  if (itms.any((i) => i.areaId != null && !areaIds.contains(i.areaId))) {
    throw const FormatException('An Item has an Area not in this backup');
  }
  final media = _rows(
    raw,
    'attachments',
  ).map((m) => _AttachmentBackup.fromJson(m, now)).toList();
  final itemIds = itms.map((i) => i.id).toSet();
  if (media.any((a) => !itemIds.contains(a.itemId))) {
    throw const FormatException('An attachment has no Item in this backup');
  }
  final tagRows = _rows(raw, 'tags').map(_tagFromJson).toList();
  final tagIds = tagRows.map((t) => t.id).toSet();
  final itemTagIds = <String, List<String>>{};
  for (final m in itemRows) {
    final ids = m['tagIds'];
    if (ids == null) continue;
    if (ids is! List ||
        ids.any((id) => id is! String || !tagIds.contains(id))) {
      throw const FormatException('An Item has a tag not in this backup');
    }
    itemTagIds[m['id']! as String] = ids.cast<String>();
  }
  final checklists = <String, List<ChecklistItem>>{};
  final lineIds = <String>{};
  for (final m in itemRows) {
    if (!m.containsKey('checklist')) continue;
    final itemId = m['id']! as String;
    checklists[itemId] = [
      for (final row in _rows(m, 'checklist'))
        if (row['title'] case final String title
            when cleanChecklistTitle(title).isNotEmpty &&
                lineIds.add(row['id']! as String))
          ChecklistItem(
            id: row['id']! as String,
            itemId: itemId,
            title: cleanChecklistTitle(title),
            done: (row['done'] as bool?) ?? false,
          )
        else
          throw const FormatException('Invalid checklist entry'),
    ];
  }
  final sections = _rows(raw, 'referenceSections').map((row) {
    final name = row['name'];
    if (name is! String ||
        name.trim().isEmpty ||
        name.trim().toLowerCase() != row['id']) {
      throw const FormatException('Invalid reference section');
    }
    return ReferenceSectionRow(id: row['id']! as String, name: name.trim());
  }).toList();
  final somedaySections = _rows(raw, 'somedaySections').map((row) {
    final name = row['name'];
    if (name is! String ||
        name.trim().isEmpty ||
        name.trim().toLowerCase() != row['id']) {
      throw const FormatException('Invalid Someday section');
    }
    return SomedaySectionRow(id: row['id']! as String, name: name.trim());
  }).toList();
  final projectRows = _rows(
    raw,
    'projects',
  ).map((m) => _projectFromJson(m, now, days)).toList();
  final projectIds = projectRows.map((p) => p.id).toSet();
  final projectSections = _rows(raw, 'projectSections').map((m) {
    final title = m['title'];
    final projectId = m['projectId'];
    if (title is! String ||
        title.trim().isEmpty ||
        !projectIds.contains(projectId)) {
      throw const FormatException('Invalid project section');
    }
    return Section(
      id: m['id']! as String,
      projectId: projectId! as String,
      title: title.trim(),
      sortOrder: (m['sortOrder'] as int?) ?? 0,
      oneAtATime: (m['oneAtATime'] as bool?) ?? false,
    );
  }).toList();
  final sectionProjects = {for (final s in projectSections) s.id: s.projectId};
  if (itms.any(
    (i) => i.sectionId != null && sectionProjects[i.sectionId] != i.projectId,
  )) {
    throw const FormatException('An Item has a section of another Project');
  }
  final sectionIds = sections.map((s) => s.id).toSet();
  final filings = <String, String?>{};
  for (final row in itemRows) {
    if (!row.containsKey('referenceSectionId')) continue;
    final section = row['referenceSectionId'];
    if (section != null && !sectionIds.contains(section)) {
      throw const FormatException('Unknown reference section');
    }
    filings[row['id']! as String] = section as String?;
  }
  // v13+ rows say which Someday section an Item is in, if any.
  final somedaySectionIds = somedaySections.map((s) => s.id).toSet();
  final somedayFilings = <String, String?>{};
  for (final row in itemRows) {
    if (!row.containsKey('somedaySectionId')) continue;
    final section = row['somedaySectionId'];
    if (section != null && !somedaySectionIds.contains(section)) {
      throw const FormatException('Unknown Someday section');
    }
    somedayFilings[row['id']! as String] = section as String?;
  }
  return _BackupSnapshot(
    sections: sections,
    filings: filings,
    somedaySections: somedaySections,
    somedayFilings: somedayFilings,
    items: itms,
    tags: tagRows,
    itemTagIds: itemTagIds,
    checklists: checklists,
    contexts: _rows(raw, 'contexts').map(_contextFromJson).toList(),
    areas: areaRows,
    itemsWithPriorityField: {
      for (final m in itemRows)
        if (m.containsKey('priority')) m['id']! as String,
    },
    itemsWithAreaField: {
      for (final m in itemRows)
        if (m.containsKey('areaId')) m['id']! as String,
    },
    itemsWithSectionField: {
      for (final m in itemRows)
        if (m.containsKey('sectionId')) m['id']! as String,
    },
    projectSections: projectSections,
    projects: projectRows,
    projectsWithDefaultContextField: {
      for (final m in _rows(raw, 'projects'))
        if (m.containsKey('defaultContextId')) m['id']! as String,
    },
    attachments: media,
    reviews: _rows(raw, 'reviews').map((m) => _reviewFromJson(m, now)).toList(),
  );
}

/// Tests under fake async override this to run backup encoding in place.
final backupBackgroundRunProvider = Provider<BackgroundRun>(
  (ref) => runInIsolate,
);

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(
    database: ref.watch(databaseProvider),
    items: ref.watch(itemRepositoryProvider),
    projects: ref.watch(projectRepositoryProvider),
    contexts: ref.watch(contextRepositoryProvider),
    areas: ref.watch(areaRepositoryProvider),
    attachments: ref.watch(attachmentRepositoryProvider),
    reviews: ref.watch(reviewRepositoryProvider),
    tags: ref.watch(tagRepositoryProvider),
    checklists: ref.watch(checklistRepositoryProvider),
    files: ref.watch(backupFilesProvider),
    clock: ref.watch(clockProvider),
    runInBackground: ref.watch(backupBackgroundRunProvider),
  ),
);

class _BackupSnapshot {
  const _BackupSnapshot({
    required this.items,
    required this.contexts,
    required this.areas,
    required this.projects,
    required this.attachments,
    required this.reviews,
    required this.tags,
    required this.itemTagIds,
    required this.checklists,
    required this.itemsWithAreaField,
    required this.itemsWithPriorityField,
    required this.sections,
    required this.filings,
    required this.somedaySections,
    required this.somedayFilings,
    required this.projectSections,
    required this.itemsWithSectionField,
    required this.projectsWithDefaultContextField,
  });
  final List<Item> items;
  final List<GtdContext> contexts;
  final List<Area> areas;
  final List<Project> projects;
  final List<_AttachmentBackup> attachments;
  final List<ReviewLog> reviews;
  final List<Tag> tags;

  /// Item id → tag ids, only for Items whose backup row lists them (v8+).
  final Map<String, List<String>> itemTagIds;

  /// v17+: Item id → its whole checklist; empty removes the device's.
  final Map<String, List<ChecklistItem>> checklists;

  /// Older backups omit this field. An explicit null clears an assignment.
  final Set<String> itemsWithAreaField;
  final Set<String> itemsWithPriorityField;
  final List<ReferenceSectionRow> sections;
  final Map<String, String?> filings;
  final List<SomedaySectionRow> somedaySections;

  /// v13+: Item id → Someday section id; null takes the Item out of one.
  final Map<String, String?> somedayFilings;
  final List<Section> projectSections;

  /// v11+ rows say which project section an Item is in, if any.
  final Set<String> itemsWithSectionField;

  /// v14+ rows say which context a Project's new actions get, if any.
  final Set<String> projectsWithDefaultContextField;
}

List<Map<String, Object?>> _rows(Map<String, Object?> raw, String key) {
  final value = raw[key];
  if (value == null) return [];
  if (value is! List) throw FormatException('Invalid $key section');
  final ids = <String>{};
  return value.map((row) {
    if (row is! Map<String, Object?> ||
        row['id'] is! String ||
        (row['id']! as String).isEmpty ||
        !ids.add(row['id']! as String)) {
      throw FormatException('Invalid or duplicate $key entry');
    }
    return row;
  }).toList();
}

class _AttachmentBackup {
  _AttachmentBackup.fromJson(Map<String, Object?> m, DateTime fallback)
    : id = m['id']! as String,
      itemId = m['itemId']! as String,
      kind = AttachmentKind.values.byName(m['kind']! as String),
      name = m['name'] as String?,
      createdAt = _parseDate(m['createdAt']) ?? fallback,
      extension = (m['extension'] as String?) ?? '',
      bytes = base64Decode(m['data']! as String) {
    if (extension.isNotEmpty &&
        !RegExp(r'^\.[a-zA-Z0-9]{1,10}$').hasMatch(extension)) {
      throw const FormatException('Invalid attachment extension');
    }
    if (m['sizeBytes'] != null && m['sizeBytes'] != bytes.length) {
      throw const FormatException(
        'Attachment bytes do not match the stored size',
      );
    }
  }
  final String id, itemId, extension;
  final String? name;
  final AttachmentKind kind;
  final DateTime createdAt;
  final List<int> bytes;
  Attachment attachmentAt(String path) => Attachment(
    id: id,
    itemId: itemId,
    kind: kind,
    path: path,
    name: name,
    sizeBytes: bytes.length,
    createdAt: createdAt,
  );
}

Map<String, Object?> _reviewToJson(ReviewLog r) => {
  'id': r.id,
  'type': r.type.name,
  'startedAt': r.startedAt.toIso8601String(),
  'completedAt': r.completedAt?.toIso8601String(),
  'notes': r.notes,
  'currentStep': r.currentStep.name,
};
ReviewLog _reviewFromJson(Map<String, Object?> m, DateTime fallback) =>
    ReviewLog(
      id: m['id']! as String,
      type: ReviewType.values.byName(m['type']! as String),
      startedAt: _parseDate(m['startedAt']) ?? fallback,
      completedAt: _parseDate(m['completedAt']),
      notes: m['notes'] as String?,
      currentStep: m['currentStep'] == null
          ? WeeklyReviewStep.capture
          : WeeklyReviewStep.values.byName(m['currentStep'] as String),
    );

// ---------- JSON helpers ----------

Map<String, Object?> _itemToJson(Item i) => {
  'id': i.id,
  'title': i.title,
  'notes': i.notes,
  'status': i.status.name,
  'projectId': i.projectId,
  'sectionId': i.sectionId,
  'areaId': i.areaId,
  'contextId': i.contextId,
  'dueAt': _dateToJson(i.dueAt, i.dueIsDate),
  'deferUntil': _dateToJson(i.deferUntil, i.deferIsDate),
  'waitingOn': i.waitingOn,
  'priority': i.priority?.name,
  'energy': i.energy?.name,
  'timeEstimateMinutes': i.timeEstimateMinutes,
  'isTwoMin': i.isTwoMin,
  'isAppointment': i.isAppointment,
  'isAllDay': i.isAllDay,
  'createdAt': i.createdAt.toIso8601String(),
  'updatedAt': i.updatedAt.toIso8601String(),
  'completedAt': i.completedAt?.toIso8601String(),
  'previousStatus': i.previousStatus?.name,
  'sortOrder': i.sortOrder,
  'projectSortOrder': i.projectSortOrder,
  'recurrence': i.recurrence?.name,
  'recurrenceInterval': i.recurrenceInterval,
  'recurrenceUntil': _dateToJson(i.recurrenceUntil, true),
  'recurrenceCount': i.recurrenceCount,
  'recurrenceDoneCount': i.recurrenceDoneCount,
  'recurrenceByWeekdays': i.recurrenceByWeekdays,
  'recurrenceMonthlyWeek': i.recurrenceMonthlyWeek,
  // Also carries recurrenceMonthDay, as the database column does.
  'recurrenceMonthlyWeekday': monthlyWeekdayColumn(i),
  'focusedAt': i.focusedAt?.toIso8601String(),
  'focusRank': i.focusRank,
  'addedBy': i.addedBy,
};

Item _itemFromJson(Map<String, Object?> m, DateTime fallback, bool days) {
  final due = _dateFromJson(m['dueAt'], days);
  final defer = _dateFromJson(m['deferUntil'], days);
  final monthly = readMonthlyWeekdayColumn(
    m['recurrenceMonthlyWeek'] as int?,
    m['recurrenceMonthlyWeekday'] as int?,
  );
  return Item(
    id: m['id']! as String,
    title: m['title']! as String,
    notes: m['notes'] as String?,
    status: ItemStatus.values.byName((m['status'] as String?) ?? 'inbox'),
    projectId: m['projectId'] as String?,
    // v11+; older backups restore with no section.
    sectionId: m['sectionId'] as String?,
    areaId: m['areaId'] as String?,
    contextId: m['contextId'] as String?,
    dueAt: due.at,
    dueDateOnly: due.dateOnly,
    deferUntil: defer.at,
    deferDateOnly: defer.dateOnly,
    waitingOn: m['waitingOn'] as String?,
    priority: m['priority'] == null
        ? null
        : ActionPriority.values.byName(m['priority']! as String),
    energy: m['energy'] == null
        ? null
        : Energy.values.byName(m['energy']! as String),
    timeEstimateMinutes: m['timeEstimateMinutes'] as int?,
    isTwoMin: (m['isTwoMin'] as bool?) ?? false,
    isAppointment: (m['isAppointment'] as bool?) ?? false,
    isAllDay: (m['isAllDay'] as bool?) ?? false,
    createdAt: _parseDate(m['createdAt']) ?? fallback,
    updatedAt: _parseDate(m['updatedAt']) ?? fallback,
    completedAt: _parseDate(m['completedAt']),
    previousStatus: m['previousStatus'] == null
        ? null
        : ItemStatus.values.byName(m['previousStatus']! as String),
    sortOrder: (m['sortOrder'] as int?) ?? 0,
    projectSortOrder: (m['projectSortOrder'] as int?) ?? 0,
    recurrence: m['recurrence'] == null
        ? null
        : Recurrence.values.byName(m['recurrence']! as String),
    recurrenceInterval: (m['recurrenceInterval'] as int?) ?? 1,
    // v3+ fields; pre-v3 backups omit them → indefinite recurrence.
    recurrenceUntil: _dateFromJson(m['recurrenceUntil'], days).at,
    recurrenceCount: m['recurrenceCount'] as int?,
    recurrenceDoneCount: (m['recurrenceDoneCount'] as int?) ?? 0,
    // v4+ structured qualifiers; absent in older backups.
    recurrenceByWeekdays:
        (m['recurrenceByWeekdays'] as List?)?.map((e) => e as int).toList() ??
        const [],
    recurrenceMonthlyWeek: m['recurrenceMonthlyWeek'] as int?,
    recurrenceMonthlyWeekday: monthly.monthlyWeekday,
    recurrenceMonthDay: monthly.monthDay,
    // v7+; older backups restore without Today focus.
    focusedAt: _parseDate(m['focusedAt']),
    // Optional; a backup without it restores Today in the order it was starred.
    focusRank: m['focusRank'] as int?,
    // v12+; older backups restore as added by the person.
    addedBy: m['addedBy'] as String?,
  );
}

Map<String, Object?> _areaToJson(Area a) => {'id': a.id, 'name': a.name};

Area _areaFromJson(Map<String, Object?> m) =>
    Area(id: m['id']! as String, name: m['name']! as String);

Map<String, Object?> _projectToJson(Project p) => {
  'id': p.id,
  'title': p.title,
  'outcome': p.outcome,
  'areaId': p.areaId,
  'status': p.status.name,
  'dueAt': _dateToJson(p.dueAt, p.dueIsDate),
  'createdAt': p.createdAt.toIso8601String(),
  'updatedAt': p.updatedAt.toIso8601String(),
  'lastReviewedAt': p.lastReviewedAt?.toIso8601String(),
  'sequential': p.sequential,
  'phased': p.phased,
  'addedBy': p.addedBy,
  'defaultContextId': p.defaultContextId,
};

Project _projectFromJson(
  Map<String, Object?> m,
  DateTime fallback,
  bool days,
) {
  final due = _dateFromJson(m['dueAt'], days);
  return Project(
  id: m['id']! as String,
  title: m['title']! as String,
  outcome: m['outcome'] as String?,
  areaId: m['areaId'] as String?,
  status: ProjectStatus.values.byName((m['status'] as String?) ?? 'active'),
  dueAt: due.at,
  dueDateOnly: due.dateOnly,
  createdAt: _parseDate(m['createdAt']) ?? fallback,
  updatedAt: _parseDate(m['updatedAt']) ?? fallback,
  // v7+; older backups restore as never reviewed.
  lastReviewedAt: _parseDate(m['lastReviewedAt']),
  // v10+; older backups restore as parallel.
  sequential: (m['sequential'] as bool?) ?? false,
  phased: m['sequential'] == true && m['phased'] == true,
  // v12+; older backups restore as added by the person.
  addedBy: m['addedBy'] as String?,
  // v14+; older backups keep this device's.
  defaultContextId: m['defaultContextId'] as String?,
);
}

Map<String, Object?> _contextToJson(GtdContext c) => {
  'id': c.id,
  'name': c.name,
  'icon': c.icon,
  'color': c.color,
  'sortOrder': c.sortOrder,
};

GtdContext _contextFromJson(Map<String, Object?> m) => GtdContext(
  id: m['id']! as String,
  name: m['name']! as String,
  icon: (m['icon'] as String?) ?? 'label',
  color: (m['color'] as int?) ?? 0xFF6750A4,
  sortOrder: (m['sortOrder'] as int?) ?? 0,
);

Map<String, Object?> _tagToJson(Tag t) => {
  'id': t.id,
  'name': t.name,
  'isPerson': t.isPerson,
};

Tag _tagFromJson(Map<String, Object?> m) {
  final name = cleanTagName(m['name']! as String);
  if (name == null) throw const FormatException('Invalid tag name');
  return Tag(
    id: m['id']! as String,
    name: name,
    isPerson: (m['isPerson'] as bool?) ?? false,
  );
}

/// A date-only value as its day, a moment as its instant in UTC (v16,
/// ADR 0032), so a restore in another time zone keeps the day of the one
/// and the moment of the other.
String? _dateToJson(DateTime? at, bool dateOnly) => at == null
    ? null
    : dateOnly
    ? isoDateOf(at)
    : at.toUtc().toIso8601String();

/// Reads [_dateToJson]'s form when [days] (v16 and later). Older backups
/// hold local wall-clock time, read as such and judged by the value:
/// midnight is a date, as the app read it then.
({DateTime? at, bool? dateOnly}) _dateFromJson(Object? v, bool days) {
  if (v == null) return (at: null, dateOnly: null);
  final day = v is String ? localMidnightOf(v) : null;
  if (day != null) return (at: day, dateOnly: true);
  final at = _parseDate(v)!.toLocal();
  return (at: at, dateOnly: days ? false : null);
}

DateTime? _parseDate(Object? v) {
  if (v == null) return null;
  final parsed = v is String ? DateTime.tryParse(v) : null;
  if (parsed == null) throw const FormatException('Invalid backup date');
  return parsed;
}

/// A backup whose attachment files have not been read yet. [content] is the
/// backup map, except that each `attachments` entry names its file's path
/// ([pathKey]) instead of carrying its size and bytes. Holds only sendable
/// data and an [AttachmentReader], so it can be sent to a background isolate:
/// there the files are read and encoded, and their bytes never reach the UI
/// isolate.
class PendingBackup {
  PendingBackup(this.content, this.files);

  final Map<String, Object?> content;
  final AttachmentReader files;

  static const pathKey = 'path';

  List<Map<String, Object?>> get _attachments => [
    for (final a in (content['attachments'] as List?) ?? const <Object?>[])
      (a as Map).cast<String, Object?>(),
  ];

  /// Sorts [content]'s lists by id, in place: export order is immaterial,
  /// and a stable order lets [fingerprint] ignore it.
  void sortById() {
    for (final value in content.values.whereType<List>()) {
      value.sort(
        (a, b) =>
            (a as Map)['id'].toString().compareTo((b as Map)['id'].toString()),
      );
    }
  }

  /// A SHA-256 of the content that reads no attachment bytes. The schema's
  /// contentHash is filled only once device sync hashes a file, so each
  /// attachment is instead represented by its metadata, path and file stamp
  /// (size and modification time, [AttachmentReader.stamp]). The export time
  /// is left out, so timestamp churn alone is not an edit. A missing
  /// attachment file throws.
  Future<String> fingerprint() async {
    final identity = Map<String, Object?>.of(content)..remove('exportedAt');
    if (content.containsKey('attachments')) {
      identity['attachments'] = [
        for (final a in _attachments)
          {...a, 'file': await files.stamp(a[pathKey]! as String)},
      ];
    }
    return sha256.convert(utf8.encode(jsonEncode(identity))).toString();
  }

  /// The complete backup map, each attachment's bytes read and embedded as
  /// base64 in the backup format's field order. Missing files fail the
  /// export instead of silently producing an apparently complete backup that
  /// cannot restore its attachments.
  Future<Map<String, Object?>> complete() async {
    if (!content.containsKey('attachments')) return Map.of(content);
    final media = <Map<String, Object?>>[];
    for (final a in _attachments) {
      final bytes = await files.read(a[pathKey]! as String);
      media.add({
        'id': a['id'],
        'itemId': a['itemId'],
        'kind': a['kind'],
        'name': a['name'],
        'sizeBytes': bytes.length,
        'createdAt': a['createdAt'],
        'extension': a['extension'],
        'data': base64Encode(bytes),
      });
    }
    return {...content, 'attachments': media};
  }
}
