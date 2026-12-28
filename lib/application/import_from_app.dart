import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';

import '../core/clock.dart';
import '../core/defer_time.dart';
import '../core/id_generator.dart';
import '../core/things_snapshot_reader.dart';
import '../data/repositories/area_repository.dart';
import '../domain/import/things_parser.dart';
import '../data/db/database.dart';
import '../data/repositories/checklist_repository.dart';
import '../data/repositories/context_repository.dart';
import '../data/repositories/item_repository.dart';
import '../data/repositories/import_history_repository.dart';
import '../data/repositories/import_history.dart';
import '../data/repositories/project_repository.dart';
import '../data/repositories/project_section_repository.dart';
import '../data/repositories/tag_repository.dart';
import '../domain/entities/entities.dart';
import '../domain/import/import_choice.dart';
import '../domain/import/import_plan.dart';
import '../domain/import/google_tasks_parser.dart';
import '../domain/import/import_resolution.dart';
import '../domain/import/mindwtr_parser.dart';
import '../domain/import/nirvana_parser.dart';
import '../domain/import/taskpaper_parser.dart';
import '../domain/import/ticktick_parser.dart';
import '../domain/import/todoist_parser.dart';
import 'batch_delete_items.dart';

/// What one import created, so it can be undone exactly (ADR 0008).
final class ImportReceipt {
  const ImportReceipt({
    required this.itemIds,
    required this.projectIds,
    required this.contextIds,
    this.sectionIds = const [],
    this.tagIds = const [],
    this.areaIds = const [],
    this.remindersFailed = false,
    this.lastReminderAt,
    this.batchId,
    this.titlesByStatus = const {},
    this.history,
    this.hasPriorities = false,
  });

  /// The saved snapshot that lets this import be undone later, keeping rows
  /// changed since. Null only when nothing was recorded.
  final ImportHistory? history;

  /// At least one imported action carries a priority.
  final bool hasPriorities;
  final List<String> itemIds;
  final String? batchId;
  final Map<ItemStatus, List<String>> titlesByStatus;

  /// Projects and Contexts this import created (not merged ones).
  final List<String> projectIds;
  final List<String> contextIds;

  /// Project sections this import created (ADR 0015).
  final List<String> sectionIds;

  /// Tags this import created (ADR 0010).
  final List<String> tagIds;
  final List<String> areaIds;

  /// Rows are committed but some reminders could not be scheduled; the
  /// launch re-arm will retry them.
  final bool remindersFailed;

  /// Latest due or ready alert among active tasks added by this Mindwtr import.
  final DateTime? lastReminderAt;
}

/// Imports another app's export: decode → parse (pure, `domain/import/`) →
/// preview → one-transaction write → optional Undo (ADR 0008).
final class ImportFromApp {
  ImportFromApp({
    required AppDatabase database,
    ThingsSnapshotReader? thingsReader,
    required ItemRepository items,
    required ProjectRepository projects,
    required ContextRepository contexts,
    required TagRepository tags,
    required IdGenerator ids,
    required Clock clock,
    required BatchDeleteItems deleteItems,
    Future<void> Function(Item item)? reconcileReminders,
    int morningMinutes = 540,
  }) : _database = database,
       _thingsReader = thingsReader,
       _areas = AreaRepository(database),
       _sections = ProjectSectionRepository(database),
       _checklists = ChecklistRepository(database, ids),
       _items = items,
       _projects = projects,
       _contexts = contexts,
       _tags = tags,
       _ids = ids,
       _clock = clock,
       _deleteItems = deleteItems,
       _reconcileReminders = reconcileReminders,
       _morningMinutes = morningMinutes;

  final AppDatabase _database;
  final ThingsSnapshotReader? _thingsReader;
  final AreaRepository _areas;
  final ProjectSectionRepository _sections;
  final ChecklistRepository _checklists;
  final ItemRepository _items;
  final ProjectRepository _projects;
  final ContextRepository _contexts;
  final TagRepository _tags;
  final IdGenerator _ids;
  final Clock _clock;
  final BatchDeleteItems _deleteItems;
  final Future<void> Function(Item item)? _reconcileReminders;
  final int _morningMinutes;

  /// Upper bound on a ZIP's uncompressed content; a Todoist backup is
  /// far smaller, so anything larger is treated as unreadable.
  static const maxZipBytes = 50 * 1024 * 1024;

  /// Decodes a picked file and parses it as [source]. Throws
  /// [ImportFormatException] when it is not that source's export or holds
  /// nothing to import.
  ImportPlan parseFile(
    ImportSourceApp source, {
    required String fileName,
    required List<int> bytes,
  }) {
    return _fingerprinted(
      _parseFile(source, fileName: fileName, bytes: bytes),
      // Todoist derives its project name from the filename. Other sources
      // should still warn when an identical export has been renamed.
      jsonEncode([
        _fingerprintName(source),
        source == ImportSourceApp.todoist && !_isZip(bytes)
            ? todoistProjectName(fileName)
            : '',
        sha256.convert(bytes).toString(),
      ]),
    );
  }

  ImportPlan _parseFile(
    ImportSourceApp source, {
    required String fileName,
    required List<int> bytes,
  }) {
    if (source == ImportSourceApp.things) {
      final reader = _thingsReader;
      if (reader == null) throw StateError('Things reader is not configured');
      return _checked(parseThings(reader.read(bytes)));
    }
    if (_isZip(bytes)) {
      return switch (source) {
        ImportSourceApp.todoist => _checked(
          parseTodoist(_zipTextFiles(bytes, '.csv'), now: _clock.now()),
        ),
        ImportSourceApp.googleTasks ||
        ImportSourceApp.splendo => _parseTakeout(source, bytes),
        _ => throw const ImportFormatException(ImportFailure.unrecognized),
      };
    }
    final text = decodeImportText(bytes);
    if (source == ImportSourceApp.todoist) {
      return _checked(
        parseTodoist([(name: fileName, text: text)], now: _clock.now()),
      );
    }
    return _parseText(source, text);
  }

  /// The Tasks file inside a Google Takeout ZIP, found by its content: the
  /// folder and file names follow the account's language, and other JSON files
  /// may lie beside it.
  ImportPlan _parseTakeout(ImportSourceApp source, List<int> bytes) {
    for (final file in _zipTextFiles(bytes, '.json')) {
      try {
        return _parseText(source, file.text);
      } on ImportFormatException catch (e) {
        if (e.failure != ImportFailure.unrecognized) rethrow;
      }
    }
    throw const ImportFormatException(ImportFailure.unrecognized);
  }

  /// Names [source] in a file's fingerprint. A SplenDO file is a Google Tasks
  /// one, so importing it from either page is the same import.
  static String _fingerprintName(ImportSourceApp source) =>
      (source == ImportSourceApp.splendo ? ImportSourceApp.googleTasks : source)
          .name;

  /// Parses pasted or decoded text as [source].
  ImportPlan parseText(ImportSourceApp source, String text) => _fingerprinted(
    _parseText(source, text),
    jsonEncode([
      _fingerprintName(source),
      '',
      sha256.convert(utf8.encode(text)).toString(),
    ]),
  );

  ImportPlan _parseText(ImportSourceApp source, String text) {
    if (text.trim().isEmpty) {
      throw const ImportFormatException(ImportFailure.noTasks);
    }
    final now = _clock.now();
    return _checked(switch (source) {
      ImportSourceApp.todoist => parseTodoist([
        (name: '', text: text),
      ], now: now),
      ImportSourceApp.appleReminders || ImportSourceApp.things =>
        throw const ImportFormatException(ImportFailure.unrecognized),
      ImportSourceApp.googleTasks || ImportSourceApp.splendo =>
        parseGoogleTasks(text, now: now, source: source),
      ImportSourceApp.microsoftToDo => throw const ImportFormatException(
        ImportFailure.unrecognized,
      ),
      ImportSourceApp.tickTick => parseTickTick(text),
      ImportSourceApp.mindwtr => parseMindwtr(text),
      ImportSourceApp.nirvana => parseNirvana(text),
      ImportSourceApp.omniFocus || ImportSourceApp.plainText => parseTaskPaper(
        text,
        source: source,
        now: now,
      ),
    });
  }

  static ImportPlan _fingerprinted(ImportPlan plan, String input) => ImportPlan(
    source: plan.source,
    projects: plan.projects,
    items: plan.items,
    areas: plan.areas,
    warnings: plan.fileWarnings,
    mindwtrDetails: plan.mindwtrDetails,
    fingerprint: sha256.convert(utf8.encode(input)).toString(),
  );

  Future<bool> wasImported(ImportPlan plan) async =>
      plan.fingerprint != null &&
      await ImportHistoryRepository(_database).contains(plan.fingerprint!);

  /// Counts and names what [plan] would create, without writing.
  Future<ImportPreview> preview(ImportPlan plan) async =>
      (await _resolve(plan)).preview;

  /// Writes [plan] in one transaction, then reconciles reminders.
  Future<ImportReceipt> call(ImportPlan plan) async {
    if (!plan.hasImportableData) {
      throw const ImportFormatException(ImportFailure.noTasks);
    }
    late ResolvedImport resolved;
    ImportHistory? history;
    final titlesByStatus = <ItemStatus, List<String>>{};
    var batchId = plan.fingerprint == null ? null : _ids.newId();
    await _database.transaction(() async {
      // Re-resolved inside the transaction so names created since the
      // preview still merge instead of duplicating.
      resolved = await _resolve(plan);
      if (plan.source == ImportSourceApp.mindwtr && resolved.writesNothing) {
        batchId = null;
        return;
      }
      // Sources read live (Apple Reminders, Microsoft To Do) have no file to
      // fingerprint, but still get a batch so they can be undone later.
      batchId ??= _ids.newId();
      for (final area in resolved.newAreas) {
        await _areas.upsert(area);
      }
      await _contexts.upsertAll(resolved.newContexts);
      await _projects.upsertAll(resolved.newProjects);
      await _sections.upsertAll(resolved.newSections);
      await _items.upsertAll(resolved.items);
      await _tags.upsertAll(resolved.newTags, createdAt: _clock.now());
      await _tags.replaceItemTags(resolved.itemTagIds);
      await _checklists.replaceAll(resolved.checklists);
      if (plan.source == ImportSourceApp.mindwtr) {
        for (final item in resolved.items) {
          (titlesByStatus[item.status] ??= []).add(item.title);
        }
      }
      history = ImportHistory(
        plan.source,
        _clock.now(),
        titlesByStatus,
        await importRowHashes(_database, {
          ImportRowGroup.items: [for (final i in resolved.items) i.id],
          ImportRowGroup.projects: [for (final p in resolved.newProjects) p.id],
          ImportRowGroup.projectSections: [
            for (final s in resolved.newSections) s.id,
          ],
          ImportRowGroup.areas: [for (final a in resolved.newAreas) a.id],
          ImportRowGroup.contexts: [for (final c in resolved.newContexts) c.id],
          ImportRowGroup.tags: [for (final t in resolved.newTags) t.id],
        }),
      );
      await ImportHistoryRepository(_database).record(
        batchId!,
        // Never matches a content hash, so no false "already imported".
        plan.fingerprint ?? 'unfingerprinted:$batchId',
        receipt: history!.encode(),
      );
    });
    var remindersFailed = false;
    DateTime? lastReminderAt;
    for (final item in resolved.items) {
      if (item.dueAt == null && item.deferUntil == null) continue;
      // Finished or trashed rows have no reminders to arm; skipping them
      // keeps large history imports (e.g. Takeout) from stalling here.
      if (item.status == ItemStatus.done ||
          item.status == ItemStatus.trashed ||
          item.completedAt != null) {
        continue;
      }
      if (plan.source == ImportSourceApp.mindwtr) {
        lastReminderAt = _latestReminder(
          lastReminderAt,
          item.dueAt,
          item.dueIsDate,
          item.deferUntil,
        );
      }
      try {
        await _reconcileReminders?.call(item);
      } catch (_) {
        // Rows are committed; the launch re-arm heals missed reminders.
        remindersFailed = true;
      }
    }
    return ImportReceipt(
      history: history,
      hasPriorities: resolved.items.any((i) => i.priority != null),
      titlesByStatus: titlesByStatus,
      itemIds: [for (final i in resolved.items) i.id],
      areaIds: [for (final a in resolved.newAreas) a.id],
      batchId: batchId,
      projectIds: [for (final p in resolved.newProjects) p.id],
      sectionIds: [for (final s in resolved.newSections) s.id],
      contextIds: [for (final c in resolved.newContexts) c.id],
      tagIds: [for (final t in resolved.newTags) t.id],
      remindersFailed: remindersFailed,
      lastReminderAt: lastReminderAt,
    );
  }

  DateTime? _latestReminder(
    DateTime? latest,
    DateTime? dueAt,
    bool dueIsDate,
    DateTime? deferUntil,
  ) {
    for (final at in [
      if (dueAt != null)
        deferReminderAt(dueAt, _morningMinutes, dateOnly: dueIsDate),
      if (deferUntil != null) deferReminderAt(deferUntil, _morningMinutes),
    ]) {
      if (latest == null || at.isAfter(latest)) latest = at;
    }
    return latest;
  }

  /// The latest import from [source] that can still be undone, rebuilt from
  /// its saved receipt, so Undo survives leaving the result screen.
  Future<ImportReceipt?> latestImport(ImportSourceApp source) async {
    final row = await ImportHistoryRepository(
      _database,
    ).latestWithReceipt(source);
    if (row == null) return null;
    final history = ImportHistory.decode(row.receipt!);
    List<String> ids(ImportRowGroup group) =>
        history.hashes[group]!.keys.toList();
    final itemIds = ids(ImportRowGroup.items);
    DateTime? lastReminderAt;
    // Matches the live receipt, which warns about reminders for Mindwtr only.
    if (source == ImportSourceApp.mindwtr) {
      await for (final dates in _items.activeReminderDates(itemIds)) {
        lastReminderAt = _latestReminder(
          lastReminderAt,
          dates.dueAt,
          dates.dueIsDate,
          dates.deferUntil,
        );
      }
    }
    return ImportReceipt(
      lastReminderAt: lastReminderAt,
      batchId: row.id,
      history: history,
      titlesByStatus: history.titlesByStatus,
      itemIds: itemIds,
      projectIds: ids(ImportRowGroup.projects),
      sectionIds: ids(ImportRowGroup.projectSections),
      areaIds: ids(ImportRowGroup.areas),
      contextIds: ids(ImportRowGroup.contexts),
      tagIds: ids(ImportRowGroup.tags),
    );
  }

  /// Removes the batch's rows. With a saved history, compare and delete in
  /// the same transaction so intervening edits survive undo, and only the
  /// source's latest import can be undone (a later import may reuse IDs).
  /// Return the kept task count.
  Future<int> undo(ImportReceipt receipt) async {
    final history = receipt.history;
    if (history == null) await _deleteItems(receipt.itemIds);
    return _database.transaction(() async {
      var kept = 0;
      final eligible = <ImportRowGroup, Set<String>>{};
      if (history != null) {
        if (!await ImportHistoryRepository(
          _database,
        ).isLatestWithReceipt(receipt.batchId!, history.source)) {
          throw StateError('This import is no longer available to undo.');
        }
        final current = await importRowHashes(_database, {
          for (final e in history.hashes.entries) e.key: e.value.keys.toList(),
        });
        for (final group in ImportRowGroup.values) {
          final matching = eligible[group] = {};
          for (final row in current[group]!.entries) {
            if (history.hashes[group]![row.key] == row.value) {
              matching.add(row.key);
            } else if (group == ImportRowGroup.items) {
              kept++;
            }
          }
        }
      }
      List<String> unchanged(ImportRowGroup group, List<String> ids) =>
          eligible[group]?.toList() ?? ids;
      if (history != null) {
        await _deleteItems(unchanged(ImportRowGroup.items, receipt.itemIds));
      }
      if (receipt.batchId != null) {
        await ImportHistoryRepository(_database).remove(receipt.batchId!);
      }
      // Sections first: deleting a Project takes its sections with it.
      for (final id in unchanged(
        ImportRowGroup.projectSections,
        receipt.sectionIds,
      )) {
        if (!await _items.anyReferencing(sectionId: id)) {
          await _sections.delete(id);
        }
      }
      for (final id in unchanged(ImportRowGroup.projects, receipt.projectIds)) {
        if (!await _items.anyReferencing(projectId: id)) {
          await _projects.delete(id);
        }
      }
      for (final id in unchanged(ImportRowGroup.areas, receipt.areaIds)) {
        if (!await _items.anyReferencing(areaId: id) &&
            !(await _projects.watchAll().first).any((p) => p.areaId == id)) {
          await _areas.delete(id);
        }
      }
      for (final id in unchanged(ImportRowGroup.contexts, receipt.contextIds)) {
        if (!await _items.anyReferencing(contextId: id) &&
            !(await _projects.all()).any((p) => p.defaultContextId == id)) {
          await _contexts.delete(id);
        }
      }
      for (final id in unchanged(ImportRowGroup.tags, receipt.tagIds)) {
        if (!await _tags.isUsed(id)) await _tags.delete(id);
      }
      return kept;
    });
  }

  /// [plan] without the tasks a previous import already added: Mindwtr
  /// re-reads its file with those IDs, keeping only what [plan] holds, so
  /// tasks left out in the preview checklist stay out. Other sources are
  /// returned unchanged.
  Future<ImportPlan> withoutImported(ImportPlan plan) async {
    final text = plan.mindwtrDetails?.text;
    if (text == null) return plan;
    final ids = [for (final item in plan.items) ?item.stableId];
    final existing = await _items.existingIds(ids);
    if (existing.isEmpty) return plan;
    return limitToChosen(parseMindwtr(text, existingIds: existing), plan);
  }

  Future<ResolvedImport> _resolve(ImportPlan plan) async {
    plan = await withoutImported(plan);
    return resolveImport(
      plan,
      existingContexts: await _contexts.all(),
      lastProjectOrders:
          plan.source == ImportSourceApp.mindwtr && plan.projects.isNotEmpty
          ? await _items.lastProjectOrders()
          : const {},
      existingAreas: await _areas.watchAll().first,
      existingProjects: await _projects.watchAll().first,
      existingSections: plan.items.any((i) => i.section != null)
          ? await _sections.all()
          : const [],
      existingTags: await _tags.all(),
      newId: _ids.newId,
      now: _clock.now(),
    );
  }

  static ImportPlan _checked(ImportPlan plan) {
    // A nonempty Mindwtr file can explain exactly why every row was skipped.
    if (!plan.hasImportableData &&
        (plan.mindwtrDetails?.sourceRows ?? 0) == 0) {
      throw const ImportFormatException(ImportFailure.noTasks);
    }
    return plan;
  }

  static bool _isZip(List<int> bytes) =>
      bytes.length >= 4 &&
      bytes[0] == 0x50 &&
      bytes[1] == 0x4B &&
      bytes[2] == 0x03 &&
      bytes[3] == 0x04;

  static List<({String name, String text})> _zipTextFiles(
    List<int> bytes,
    String extension,
  ) {
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } on Object {
      throw const ImportFormatException(ImportFailure.unreadable);
    }
    final matching = archive.files.where(
      (f) =>
          f.isFile &&
          f.name.toLowerCase().endsWith(extension) &&
          !f.name.startsWith('__MACOSX/'),
    );
    if (matching.fold<int>(0, (n, f) => n + f.size) > maxZipBytes) {
      throw const ImportFormatException(ImportFailure.unreadable);
    }
    final files = <({String name, String text})>[];
    for (final f in matching) {
      try {
        files.add((name: f.name, text: decodeImportText(f.content)));
      } on Object {
        throw const ImportFormatException(ImportFailure.unreadable);
      }
    }
    if (files.isEmpty) {
      throw const ImportFormatException(ImportFailure.unrecognized);
    }
    return files;
  }
}

/// Text from export bytes: UTF-16 when it starts with a UTF-16 byte-order
/// mark (spreadsheet "Unicode text"), otherwise lenient UTF-8. NUL bytes
/// mean a binary file and throw [ImportFailure.unreadable].
String decodeImportText(List<int> bytes) {
  String text;
  if (bytes.length >= 2 &&
      ((bytes[0] == 0xFF && bytes[1] == 0xFE) ||
          (bytes[0] == 0xFE && bytes[1] == 0xFF))) {
    final little = bytes[0] == 0xFF;
    final units = <int>[
      for (var i = 2; i + 1 < bytes.length; i += 2)
        little
            ? bytes[i] | (bytes[i + 1] << 8)
            : (bytes[i] << 8) | bytes[i + 1],
    ];
    text = String.fromCharCodes(units);
  } else {
    text = utf8.decode(bytes, allowMalformed: true);
  }
  if (text.startsWith('﻿')) text = text.substring(1);
  // Mindwtr's encrypted sync files are binary but say what they are.
  if (text.startsWith('MWENC1')) {
    throw const ImportFormatException(ImportFailure.encrypted);
  }
  if (text.contains('\u0000')) {
    throw const ImportFormatException(ImportFailure.unreadable);
  }
  return text;
}
