import '../entities/entities.dart';

/// Source-neutral result of parsing another app's export (ADR 0008). Each
/// parser in `domain/import/` turns its format into an [ImportPlan]; the
/// resolver then applies merge and context rules against existing names.
/// Nothing here touches storage.

/// Apps the importer reads. OmniFocus and plain text share the TaskPaper
/// parser; the source only changes defaults and copy.
enum ImportSourceApp {
  todoist,
  tickTick,
  nirvana,
  mindwtr,
  omniFocus,
  plainText,
  appleReminders,
  things,
  googleTasks,
  microsoftToDo,
}

/// Things the preview reports as counts so the user knows what was not
/// carried over as-is. Localized by the UI.
enum ImportWarning {
  /// Additional source details retained in notes.
  detailsInNotes,

  /// Things recurrence cannot be reconstructed from its private blobs.
  thingsRecurrence,

  /// Source reminder settings must be recreated.
  sourceReminders,

  /// Completed, dropped, trashed, or cancelled tasks that were skipped.
  completedSkipped,

  /// Open actions with a due date that land in Calendar (set by the
  /// resolver: Next Actions cannot hold a due date).
  datedToCalendar,

  /// Dates that could not be read and were kept as text in notes.
  unparsedDate,

  /// Repeat rules that could not be mapped and were kept in notes.
  repeatInNotes,

  /// Subtasks or action groups flattened into separate actions.
  subtasksFlattened,

  /// Section, heading, or folder names kept in notes.
  sectionsInNotes,

  /// Items whose priority, flag, or assignee has no Trayzero equivalent.
  notImported,

  /// Tasks with source attachments, reminder settings or statuses not migrated.
  sourceDetailsNotImported,

  /// Rows or records without a usable title, skipped.
  unreadableRows,

  /// Projects mixing sequential and parallel sections, which now run every
  /// section in order (ADR 0015).
  sectionFlowSimplified,
}

/// Why a file could not be turned into a plan at all.
enum ImportFailure {
  /// Not this source's export format.
  unrecognized,

  /// Readable, but holds no open task to import.
  noTasks,

  /// Not text or a usable ZIP (binary, corrupt, or too large).
  unreadable,

  /// Looks like JSON but cannot be parsed (damaged or cut off).
  invalidJson,

  /// An end-to-end encrypted sync file, which cannot be read without the
  /// passphrase and the source app.
  encrypted,
}

final class ImportFormatException implements Exception {
  const ImportFormatException(this.failure);
  final ImportFailure failure;

  @override
  String toString() => 'ImportFormatException(${failure.name})';
}

/// A repeat rule that maps exactly onto Trayzero's recurrence fields.
final class ImportedRepeat {
  const ImportedRepeat({
    required this.frequency,
    this.interval = 1,
    this.byWeekdays = const [],
    this.monthlyWeek,
    this.monthlyWeekday,
    this.until,
    this.count,
  });

  final Recurrence frequency;
  final int interval;
  final List<int> byWeekdays;
  final int? monthlyWeek;
  final int? monthlyWeekday;
  final DateTime? until;
  final int? count;
}

final class ImportedProject {
  const ImportedProject({
    required this.title,
    this.outcome,
    this.status = ProjectStatus.active,
    this.area,
    this.dueAt,
    this.sequential = false,
    this.sections = const [],
  });

  final String title;
  final String? outcome;
  final ProjectStatus status;
  final String? area;
  final DateTime? dueAt;
  final bool sequential;

  /// Section titles in display order (ADR 0015).
  final List<String> sections;
}

/// One task to create. [project] names an [ImportedProject] in the same
/// plan. [tags] keep their source spelling; a leading `@` means the source
/// itself wrote the tag as a context.
final class ImportedItem {
  const ImportedItem({
    required this.title,
    this.stableId,
    this.status = ItemStatus.nextAction,
    this.notes,
    this.project,
    this.section,
    this.sourceOrder,
    this.area,
    this.tags = const [],
    this.dueAt,
    this.dueIsDateOnly,
    this.deferUntil,
    this.waitingOn,
    this.energy,
    this.priority,
    this.timeEstimateMinutes,
    this.repeat,
    this.createdAt,
    this.updatedAt,
    this.completedAt,
  });

  final String title;
  final String? stableId;
  final ItemStatus status;
  final String? notes;
  final String? project;

  /// The title of one of [project]'s sections, or null for none.
  final String? section;
  final num? sourceOrder;
  final String? area;
  final List<String> tags;
  final DateTime? dueAt;

  /// Native sources can distinguish midnight from a date without a time.
  /// Null preserves the text importers’ existing heuristic.
  final bool? dueIsDateOnly;
  final DateTime? deferUntil;
  final String? waitingOn;
  final Energy? energy;
  final ActionPriority? priority;
  final int? timeEstimateMinutes;
  final ImportedRepeat? repeat;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? completedAt;
}

/// How a Mindwtr file was written; the same stable task IDs apply to both.
enum MindwtrFormat { csv, json }

/// Mindwtr rows and titles with consequential migration changes.
final class MindwtrImportDetails {
  MindwtrImportDetails({
    required this.sourceRows,
    this.text,
    this.format = MindwtrFormat.csv,
    this.alreadyImported = 0,
    this.repeatedRows = 0,
    required List<String> archived,
    required List<String> cancelled,
    required List<String> oneTime,
  }) : archived = List.unmodifiable(archived),
       cancelled = List.unmodifiable(cancelled),
       oneTime = List.unmodifiable(oneTime);

  final int sourceRows;
  // Retain the input so transaction-time filtering also recomputes per-row
  // warnings, project names and recurrence disclosures.
  final String? text;
  final MindwtrFormat format;
  final int alreadyImported;
  final int repeatedRows;
  final List<String> archived;
  final List<String> cancelled;
  final List<String> oneTime;
}

final class ImportPlan {
  const ImportPlan({
    required this.source,
    required this.projects,
    required this.items,
    required this.warnings,
    this.areas = const [],
    this.fingerprint,
    this.mindwtrDetails,
  });

  /// Source and input content hash, attached by the application decoder.
  final String? fingerprint;
  final MindwtrImportDetails? mindwtrDetails;
  final ImportSourceApp source;
  final List<ImportedProject> projects;
  final List<ImportedItem> items;
  final Map<ImportWarning, int> warnings;

  /// Area names to create even when no project or task refers to them.
  final List<String> areas;

  bool get hasImportableData =>
      items.isNotEmpty || projects.isNotEmpty || areas.isNotEmpty;
}

/// Accumulates a plan while a parser walks its input. Projects with the same
/// name merge within the selected scope (first spelling wins).
final class ImportPlanBuilder {
  ImportPlanBuilder({this.scopeProjectsByArea = false});

  final bool scopeProjectsByArea;
  final _projects = <(String, String), ImportedProject>{};
  final _items = <ImportedItem>[];
  final _areas = <String>{};
  final _warnings = <ImportWarning, int>{};

  void warn(ImportWarning warning, [int count = 1]) {
    if (count <= 0) return;
    _warnings.update(warning, (n) => n + count, ifAbsent: () => count);
  }

  /// Registers a Project and returns the canonical title items must use.
  /// [sections] are appended to the Project's sections, merged by name.
  String project(
    String title, {
    String? outcome,
    ProjectStatus status = ProjectStatus.active,
    String? area,
    DateTime? dueAt,
    bool sequential = false,
    List<String> sections = const [],
  }) {
    final key = (
      normalizeName(title),
      scopeProjectsByArea ? normalizeName(area ?? '') : '',
    );
    final existing = _projects[key];
    if (existing == null) {
      _projects[key] = ImportedProject(
        title: title.trim(),
        outcome: _blankToNull(outcome),
        status: status,
        area: _blankToNull(area),
        dueAt: dueAt,
        sequential: sequential,
        sections: _withSections(const [], sections),
      );
      return title.trim();
    }
    final merged = _withSections(existing.sections, sections);
    if ((existing.outcome == null && _blankToNull(outcome) != null) ||
        merged.length != existing.sections.length) {
      _projects[key] = ImportedProject(
        title: existing.title,
        outcome: existing.outcome ?? _blankToNull(outcome),
        status: existing.status,
        area: existing.area,
        dueAt: existing.dueAt,
        sequential: existing.sequential,
        sections: merged,
      );
    }
    return existing.title;
  }

  static List<String> _withSections(List<String> known, List<String> added) {
    final keys = {for (final s in known) normalizeName(s)};
    final more = [
      for (final s in added)
        if (s.trim().isNotEmpty && keys.add(normalizeName(s))) s.trim(),
    ];
    return more.isEmpty ? known : List.unmodifiable([...known, ...more]);
  }

  void add(ImportedItem item) => _items.add(item);

  /// Registers an Area that may have no project or task.
  void area(String name) {
    if (name.trim().isNotEmpty) _areas.add(name.trim());
  }

  bool get hasItems => _items.isNotEmpty;

  ImportPlan build(
    ImportSourceApp source, {
    MindwtrImportDetails? mindwtrDetails,
  }) => ImportPlan(
    mindwtrDetails: mindwtrDetails,
    source: source,
    projects: List.unmodifiable(_projects.values),
    items: List.unmodifiable(_items),
    areas: List.unmodifiable(_areas),
    warnings: Map.unmodifiable(_warnings),
  );
}

/// Joins non-empty note parts with blank lines; null when nothing remains.
String? joinNotes(Iterable<String?> parts) {
  final kept = [
    for (final p in parts)
      if (p != null && p.trim().isNotEmpty) p.trim(),
  ];
  return kept.isEmpty ? null : kept.join('\n\n');
}

String? _blankToNull(String? s) =>
    (s == null || s.trim().isEmpty) ? null : s.trim();

/// Case-insensitive, whitespace-collapsed key for merging names.
String normalizeName(String name) =>
    name.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

/// Context key: [normalizeName] without leading `@` signs.
String normalizeContextName(String name) =>
    normalizeName(name).replaceFirst(RegExp(r'^@+\s*'), '');

/// The GTD list a source list or project name stands for, or null for an
/// ordinary Project. Covers the default Inbox name in each app language.
ItemStatus? specialListStatus(String name) {
  final key = normalizeName(name).replaceAll(RegExp(r'[\s/&+\-_.]'), '');
  return switch (key) {
    'inbox' ||
    'eingang' ||
    'posteingang' ||
    'bandejadeentrada' ||
    'entrada' ||
    'boîtederéception' ||
    'caixadeentrada' ||
    'входящие' ||
    '收集箱' ||
    '收件箱' ||
    'インボックス' ||
    '受信箱' ||
    '수신함' ||
    '받은편지함' => ItemStatus.inbox,
    'someday' ||
    'maybe' ||
    'somedaymaybe' ||
    'somedaymaybes' => ItemStatus.someday,
    'waiting' || 'waitingfor' || 'waitingon' => ItemStatus.waiting,
    _ => null,
  };
}
