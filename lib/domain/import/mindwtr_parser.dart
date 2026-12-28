import 'dart:convert';

import 'package:uuid/uuid.dart';

import '../checklist_text.dart';
import '../entities/entities.dart';
import 'csv.dart';
import 'import_plan.dart';
import 'import_values.dart';

/// Mindwtr's Settings → Data export: the JSON backup (also the shape of the
/// sync file `data.json`), or the CSV. JSON is detected by its first
/// character; both are mapped by the same task rules and stable IDs, so a
/// CSV and a JSON of the same data never import twice.
ImportPlan parseMindwtr(String text, {Set<String> existingIds = const {}}) {
  final start = text.replaceFirst('﻿', '').trimLeft();
  if (start.startsWith('{')) return _parseJson(text, existingIds);
  // An encrypted sync file is binary, opening with the bytes `MWENC1`.
  if (start.startsWith('MWENC1')) {
    throw const ImportFormatException(ImportFailure.encrypted);
  }
  return _parseCsv(text, existingIds);
}

ImportPlan _parseCsv(String text, Set<String> existingIds) {
  final rows = parseCsv(text);
  if (rows.isEmpty) throw const ImportFormatException(ImportFailure.noTasks);
  final table = CsvTable(rows.first, rows.skip(1).toList());
  if (!['Title', 'Status', 'Contexts', 'Energy', 'ID'].every(table.has)) {
    throw const ImportFormatException(ImportFailure.unrecognized);
  }
  final importer = _Importer(existingIds);
  for (final row in table.rows) {
    String cell(String name) => table.cell(row, name);
    importer.add(
      _Row(
        cell,
        checklist: cell('Checklist').replaceAll('|', '\n'),
        contexts: _split(cell('Contexts')),
        tags: _split(cell('Tags')),
      ),
    );
  }
  return importer.build(text, MindwtrFormat.csv, table.rows.length);
}

/// Mindwtr writes `WKST=MO` on ordinary weekly repeats, so a week start only
/// matters when it can move occurrences: a non-Monday start on a repeat that
/// skips weeks and names several days.
bool _weekStartChangesRepeat(String rule) {
  final parts = {
    for (final p in rule.toUpperCase().split(';'))
      if (p.contains('='))
        p.substring(0, p.indexOf('=')): p.substring(p.indexOf('=') + 1),
  };
  final start = parts['WKST'];
  if (start == null || start == 'MO') return false;
  final interval = int.tryParse(parts['INTERVAL'] ?? '1') ?? 1;
  return parts['FREQ'] == 'WEEKLY' &&
      interval > 1 &&
      (parts['BYDAY']?.contains(',') ?? false);
}

List<String> _split(String raw) => raw.split(RegExp('[,;]'));

/// One task in either format, reduced to the CSV's column names.
final class _Row {
  _Row(
    this.cell, {
    required this.checklist,
    required this.contexts,
    required this.tags,
    this.timeEstimateMinutes,
    this.links = const [],
    this.unsupportedAttachments = 0,
    this.sectionInNotes = false,
  });

  final String Function(String column) cell;
  final String checklist;
  final List<String> contexts;
  final List<String> tags;
  final int? timeEstimateMinutes;
  final List<String> links;
  final int unsupportedAttachments;

  /// The row's project is one sequence through its sections, which Trayzero
  /// sections cannot express, so its section is only noted (ADR 0015).
  final bool sectionInNotes;
}

/// The task rules shared by both formats.
final class _Importer {
  _Importer(this.existingIds);

  final Set<String> existingIds;
  final builder = ImportPlanBuilder(scopeProjectsByArea: true);
  final _priorities = ActionPriority.values.asNameMap();
  final archived = <String>[];
  final cancelled = <String>[];
  final oneTime = <String>[];
  final _seen = <String>{};
  var alreadyImported = 0;
  var repeatedRows = 0;

  void add(_Row row) {
    String cell(String name) => row.cell(name);
    final title = cell('Title');
    if (title.isEmpty) {
      builder.warn(ImportWarning.unreadableRows);
      return;
    }
    final state = cell('Status').toLowerCase();
    final isCancelled = cell('Cancelled At').isNotEmpty;
    if (state == 'archived' || isCancelled) {
      (isCancelled ? cancelled : archived).add(title);
      builder.warn(ImportWarning.completedSkipped);
      return;
    }
    final sourceId = cell('ID');
    final stableId = sourceId.isEmpty
        ? null
        : const Uuid().v5(
            Namespace.url.value,
            'https://trayzero.app/import/mindwtr/${Uri.encodeComponent(sourceId)}',
          );
    if (stableId != null && existingIds.contains(stableId)) {
      alreadyImported++;
      return;
    }
    if (stableId != null && !_seen.add(stableId)) {
      repeatedRows++;
      return;
    }
    final notes = <String>[cell('Description')];
    final warnings = <ImportWarning, int>{};
    final status = switch (state) {
      'next' => ItemStatus.nextAction,
      'waiting' => ItemStatus.waiting,
      'someday' => ItemStatus.someday,
      'reference' => ItemStatus.reference,
      'done' => ItemStatus.done,
      _ => ItemStatus.inbox,
    };
    final rawPriority = cell('Priority');
    final urgent = rawPriority.toLowerCase() == 'urgent';
    final priority = urgent
        ? ActionPriority.high
        : _priorities[rawPriority.toLowerCase()];
    final project = cell('Project');
    final section = cell('Section');
    final sectionInNotes =
        section.isNotEmpty && (project.isEmpty || row.sectionInNotes);
    final checklist = splitChecklistNotes(row.checklist);
    final details = <String>[
      if (sectionInNotes) 'Section: $section',
      for (final name in ['Review Date', 'Location'])
        if (cell(name).isNotEmpty) '$name: ${cell(name)}',
      if (urgent || (priority == null && rawPriority.isNotEmpty))
        'Priority: $rawPriority',
      // Anything that is not a checklist line stays readable.
      if (checklist.rest?.trim() case final rest? when rest.isNotEmpty) rest,
      if (row.links.isNotEmpty) 'Links:\n${row.links.join('\n')}',
      if (status != ItemStatus.waiting && cell('Assigned To').isNotEmpty)
        'Assigned To: ${cell('Assigned To')}',
      if (status == ItemStatus.inbox && state != 'inbox' && state.isNotEmpty)
        'Status: $state',
    ];
    if (details.isNotEmpty) notes.add(details.join('\n'));
    if (sectionInNotes) warnings.tally(ImportWarning.sectionsInNotes);
    if (details.length > (sectionInNotes ? 1 : 0)) {
      warnings.tally(ImportWarning.detailsInNotes);
    }
    if (row.unsupportedAttachments > 0) {
      warnings.tally(ImportWarning.sourceDetailsNotImported);
    }
    DateTime? date(String column) {
      final raw = cell(column);
      if (raw.isEmpty) return null;
      final parsed = parseAbsoluteDate(raw);
      if (parsed != null) {
        // Keep fractional seconds on ISO timestamps.
        return DateTime.tryParse(raw)?.toLocal() ?? parsed;
      }
      notes.add('$column: $raw');
      warnings.tally(ImportWarning.unparsedDate);
      return null;
    }

    final due = date('Due Date');
    final start = date('Start Date');
    final created = date('Created At');
    final completed = date('Completed At');
    final rule = cell('Recurrence');
    final anchor = due ?? start;
    // Counted series omit elapsed occurrences. A fresh count could schedule
    // extra tasks. Trayzero also needs a date to anchor a repeat.
    final repeat =
        anchor == null ||
            RegExp(r'(?:^|;)COUNT=', caseSensitive: false).hasMatch(rule) ||
            _weekStartChangesRepeat(rule)
        ? null
        : parseRRule(rule, anchor: anchor, dateOnlyUntil: true);
    if (rule.isNotEmpty && repeat == null) {
      oneTime.add(title);
      notes.add('Recurrence: $rule');
      // [MindwtrImportDetails.forItems] finds one-time tasks by this.
      warnings.tally(ImportWarning.repeatInNotes);
    }
    final order = num.tryParse(cell('Order'));
    final area = cell('Area');
    final inSection =
        project.isNotEmpty && section.isNotEmpty && !sectionInNotes;
    List<String> names(List<String> raw, String prefix) => [
      for (final part in raw)
        if (part.trim().isNotEmpty)
          '$prefix${part.trim().replaceFirst(RegExp(r'^[@#]+'), '')}',
    ];
    builder.add(
      ImportedItem(
        stableId: stableId,
        title: title,
        notes: joinNotes(notes),
        checklist: checklist.lines,
        status: status,
        project: project.isEmpty
            ? null
            : builder.project(
                project,
                area: area,
                sections: [if (inSection) section],
              ),
        section: inSection ? section : null,
        area: area.isEmpty ? null : area,
        tags: [...names(row.contexts, '@'), ...names(row.tags, '#')],
        sourceOrder: order != null && order.isFinite ? order : null,
        priority: priority,
        energy: switch (cell('Energy')) {
          'low' => Energy.low,
          'medium' => Energy.medium,
          'high' => Energy.high,
          _ => null,
        },
        waitingOn:
            status == ItemStatus.waiting && cell('Assigned To').isNotEmpty
            ? cell('Assigned To')
            : null,
        dueAt: due,
        dueIsDateOnly: RegExp(
          r'^\d{4}-\d{2}-\d{2}$',
        ).hasMatch(cell('Due Date')),
        deferUntil: start,
        timeEstimateMinutes: row.timeEstimateMinutes,
        createdAt: created,
        completedAt: status == ItemStatus.done ? completed : null,
        repeat: repeat,
        warnings: warnings,
      ),
    );
  }

  ImportPlan build(String text, MindwtrFormat format, int sourceRows) =>
      builder.build(
        ImportSourceApp.mindwtr,
        mindwtrDetails: MindwtrImportDetails(
          text: text,
          format: format,
          alreadyImported: alreadyImported,
          repeatedRows: repeatedRows,
          sourceRows: sourceRows,
          archived: archived,
          cancelled: cancelled,
          oneTime: oneTime,
        ),
      );
}

// ---------------------------------------------------------------- JSON

ImportPlan _parseJson(String text, Set<String> existingIds) {
  final Object? decoded;
  try {
    decoded = jsonDecode(text.replaceFirst('﻿', ''));
  } on FormatException {
    throw const ImportFormatException(ImportFailure.invalidJson);
  }
  if (decoded is! Map) {
    throw const ImportFormatException(ImportFailure.unrecognized);
  }
  // Backups may wrap the data as {data, backupMetadata}.
  final inner = decoded['data'];
  final Map data = decoded['tasks'] == null && inner is Map ? inner : decoded;
  final tasks = data['tasks'];
  if (tasks is! List) {
    const markers = {'ciphertext', 'salt', 'nonce', 'iv', 'kdf', 'kdfParams'};
    if (data['encrypted'] == true ||
        data['kind'] == 'encrypted' ||
        markers.any(data.containsKey)) {
      throw const ImportFormatException(ImportFailure.encrypted);
    }
    throw const ImportFormatException(ImportFailure.unrecognized);
  }

  bool present(Object? v) => v is String ? v.isNotEmpty : v != null;
  List<Map> live(Object? raw) => [
    if (raw is List)
      for (final e in raw)
        if (e is Map && !present(e['deletedAt']) && !present(e['purgedAt'])) e,
  ];
  num orderOf(Map e) => e['order'] is num ? e['order'] as num : 0;
  String str(Object? v) => v is String ? v.trim() : '';
  List<String> strings(Object? v) => [
    if (v is List)
      for (final e in v)
        if (e is String) e,
  ];

  final importer = _Importer(existingIds);
  final areaNames = <String, String>{};
  final areas = live(data['areas'])
    ..sort((a, b) => orderOf(a).compareTo(orderOf(b)));
  for (final area in areas) {
    final name = str(area['name']);
    if (name.isEmpty) continue;
    areaNames[str(area['id'])] = name;
    importer.builder.area(name);
  }

  // Sections in Mindwtr's order. A task whose section is gone, untitled or
  // in another project has none.
  final sectionsById =
      <String, ({String projectId, String title, int rank, bool sequential})>{};
  final sectionRows = live(data['sections'])
    ..sort((a, b) => orderOf(a).compareTo(orderOf(b)));
  for (final (rank, section) in sectionRows.indexed) {
    final title = str(section['title']);
    if (title.isEmpty) continue;
    sectionsById[str(section['id'])] = (
      projectId: str(section['projectId']),
      title: title,
      rank: rank,
      sequential: section['isSequential'] == true,
    );
  }
  String? sectionOf(Map task) {
    final id = str(task['sectionId']);
    return sectionsById[id]?.projectId == str(task['projectId']) ? id : null;
  }

  // Open tasks per project and section, to judge how faithfully each
  // project's flow can be kept.
  final openTasks = <String, Map<String?, int>>{};
  for (final task in live(tasks)) {
    final state = str(task['status']);
    if (state == 'done' ||
        state == 'archived' ||
        present(task['archivedAt']) ||
        present(task['cancelledAt'])) {
      continue;
    }
    (openTasks[str(task['projectId'])] ??= {}).update(
      sectionOf(task),
      (n) => n + 1,
      ifAbsent: () => 1,
    );
  }

  // Projects first, so those without tasks still import.
  final projectsById = <String, ({String title, String area})>{};
  final chainedProjects = <String>{};
  final skippedProjects = <String>{};
  final projects = live(data['projects'])
    ..sort((a, b) => orderOf(a).compareTo(orderOf(b)));
  for (final project in projects) {
    final id = str(project['id']);
    final title = str(project['title']);
    if (title.isEmpty) continue;
    final state = str(project['status']);
    // Archived and cancelled projects hold finished work, and Mindwtr does
    // not say whether it was completed or abandoned. Their tasks are
    // archived too (skipped), so skipping the project keeps the Projects
    // list free of dead entries and Trayzero's done history honest.
    if (state == 'archived' ||
        present(project['archivedAt']) ||
        present(project['cancelledAt'])) {
      skippedProjects.add(id);
      continue;
    }
    final area = areaNames[str(project['areaId'])] ?? str(project['areaTitle']);
    // Each Trayzero section of a sequential project, and the actions in
    // none, is its own sequence (ADR 0015).
    final sections = [
      for (final s in sectionsById.values)
        if (s.projectId == id) s,
    ];
    final open = openTasks[id] ?? const {};
    var sequential = project['isSequential'] == true;
    if (sequential && str(project['sequentialScope']) != 'section') {
      // One order through every section: the sections become notes unless
      // all open tasks share one group.
      if (open.length > 1) chainedProjects.add(id);
    } else if (!sequential && project['perSectionFlow'] == true) {
      // Only some sections run in order. Trayzero runs every group of a
      // sequential project in order, so say so when a parallel group has
      // more than one open task.
      sequential = sections.any((s) => s.sequential);
      if (sequential &&
          open.entries.any(
            (e) => e.value > 1 && !(sectionsById[e.key]?.sequential ?? false),
          )) {
        importer.builder.warn(ImportWarning.sectionFlowSimplified);
      }
    }
    final due = str(project['dueDate']);
    final dueAt = parseAbsoluteDate(due);
    final canonical = importer.builder.project(
      title,
      outcome: str(project['supportNotes']),
      status: switch (state) {
        'someday' => ProjectStatus.someday,
        'waiting' => ProjectStatus.onHold,
        _ => ProjectStatus.active,
      },
      area: area,
      dueAt: dueAt == null ? null : DateTime.tryParse(due)?.toLocal() ?? dueAt,
      sequential: sequential,
      sections: chainedProjects.contains(id)
          ? const []
          : [for (final s in sections) s.title],
    );
    projectsById[id] = (title: canonical, area: area);
  }

  // A chained project keeps Mindwtr's order: by section, the tasks in none
  // last, then each task's own order.
  final chainOrder = Map<Map, int>.identity();
  final chained = [
    for (final task in live(tasks))
      if (chainedProjects.contains(str(task['projectId']))) task,
  ];
  int sectionRank(Map task) =>
      sectionsById[sectionOf(task)]?.rank ?? sectionsById.length;
  chained.sort((a, b) {
    final bySection = sectionRank(a).compareTo(sectionRank(b));
    if (bySection != 0) return bySection;
    final byOrder = orderOf(a).compareTo(orderOf(b));
    if (byOrder != 0) return byOrder;
    final byCreated = str(a['createdAt']).compareTo(str(b['createdAt']));
    return byCreated != 0 ? byCreated : str(a['id']).compareTo(str(b['id']));
  });
  for (final (position, task) in chained.indexed) {
    chainOrder[task] = position;
  }

  var sourceRows = 0;
  for (final task in live(tasks)) {
    sourceRows++;
    final projectId = str(task['projectId']);
    final project = projectsById[projectId];
    final area = project?.area ?? areaNames[str(task['areaId'])] ?? '';
    final links = <String>[];
    var files = 0;
    for (final a in live(task['attachments'])) {
      final uri = str(a['uri']);
      if (str(a['kind']) == 'link' && uri.isNotEmpty) {
        final label = str(a['title']);
        links.add(label.isEmpty || label == uri ? uri : '$label: $uri');
      } else {
        files++;
      }
    }
    final checklist = [
      for (final c
          in task['checklist'] is List ? task['checklist'] as List : [])
        if (c is Map && str(c['title']).isNotEmpty)
          '[${c['isCompleted'] == true ? 'x' : ' '}] ${str(c['title'])}',
    ].join('\n');
    final archivedByProject = skippedProjects.contains(projectId);
    final cells = <String, String>{
      'Title': str(task['title']),
      'Description': str(task['description']),
      'Status': archivedByProject || present(task['archivedAt'])
          ? 'archived'
          : str(task['status']),
      'Project': project?.title ?? '',
      'Section': project == null
          ? ''
          : sectionsById[sectionOf(task)]?.title ?? '',
      'Area': area,
      'Assigned To': str(task['assignedTo']),
      'Priority': str(task['priority']),
      'Energy': str(task['energyLevel']),
      'Start Date': str(task['startTime']),
      'Due Date': str(task['dueDate']),
      'Review Date': str(task['reviewAt']),
      'Completed At': str(task['completedAt']),
      'Cancelled At': str(task['cancelledAt']),
      'Location': str(task['location']),
      'Order': '${chainOrder[task] ?? task['order'] ?? 0}',
      'ID': str(task['id']),
      'Created At': str(task['createdAt']),
      'Recurrence': _recurrenceRule(task['recurrence']),
    };
    importer.add(
      _Row(
        (name) => cells[name] ?? '',
        checklist: checklist,
        contexts: strings(task['contexts']),
        tags: strings(task['tags']),
        timeEstimateMinutes: _estimateMinutes(task['timeEstimate']),
        links: links,
        unsupportedAttachments: files,
        sectionInNotes: chainedProjects.contains(projectId),
      ),
    );
  }
  return importer.build(text, MindwtrFormat.json, sourceRows);
}

/// `5min` … `4hr`, `4hr+` (at least four hours) or `custom:N` minutes.
int? _estimateMinutes(Object? raw) {
  if (raw is! String) return null;
  final value = raw.trim().toLowerCase();
  final custom = RegExp(r'^custom:(\d+)$').firstMatch(value);
  if (custom != null) {
    final minutes = int.parse(custom.group(1)!);
    return minutes > 0 ? minutes : null;
  }
  final preset = RegExp(r'^(\d+)(min|hr)\+?$').firstMatch(value);
  if (preset == null) return null;
  final n = int.parse(preset.group(1)!);
  return preset.group(2) == 'hr' ? n * 60 : n;
}

/// The RRULE text Mindwtr's CSV would hold for [raw] (a rule name or an
/// object), so both formats share one recurrence mapping.
String _recurrenceRule(Object? raw) {
  final Map r;
  if (raw is String) {
    r = {'rule': raw};
  } else if (raw is Map) {
    r = raw;
  } else {
    return '';
  }
  final parts = <String, String>{};
  final base = r['rrule'];
  if (base is String) {
    final bare = base.replaceFirst(RegExp('^RRULE:', caseSensitive: false), '');
    for (final p in bare.split(';')) {
      final eq = p.indexOf('=');
      if (eq > 0) {
        parts[p.substring(0, eq).trim().toUpperCase()] = p
            .substring(eq + 1)
            .trim();
      }
    }
  }
  final rule = r['rule'];
  if (rule is String && rule.isNotEmpty) parts['FREQ'] = rule.toUpperCase();
  if (!parts.containsKey('FREQ')) return '';
  final byDay = r['byDay'];
  if (byDay is List && byDay.isNotEmpty) parts['BYDAY'] = byDay.join(',');
  final byMonthDay = r['byMonthDay'];
  if (byMonthDay is List && byMonthDay.isNotEmpty) {
    parts['BYMONTHDAY'] = byMonthDay.join(',');
  }
  if (r['weekStart'] is String) parts['WKST'] = r['weekStart'] as String;
  if (r['count'] is num) parts['COUNT'] = '${(r['count'] as num).toInt()}';
  if (r['until'] is String && (r['until'] as String).isNotEmpty) {
    parts['UNTIL'] = r['until'] as String;
  }
  final text = [for (final e in parts.entries) '${e.key}=${e.value}'].join(';');
  return r['strategy'] == 'fluid' ? '$text;X-MINDWTR-STRATEGY=FLUID' : text;
}
