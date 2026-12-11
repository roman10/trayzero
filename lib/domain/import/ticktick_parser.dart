import 'package:timezone/timezone.dart' as tz;

import '../entities/entities.dart';
import 'csv.dart';
import 'import_plan.dart';
import 'import_values.dart';

/// TickTick web backup CSV (ADR 0008). The file opens with a few preamble
/// rows (export date, version, a status legend) before the header row that
/// names `Folder Name`, `List Name`, and `Title`; columns are read by name
/// because TickTick has inserted new ones over time.
///
/// TickTick's single task date is stored as the start date, with the due
/// date equal to it (or after it for a time range). One date is therefore
/// the due date; a range keeps its start as the start date.
ImportPlan parseTickTick(String text) {
  final rows = parseCsv(text);
  final headerAt = rows.indexWhere((r) {
    final names = r.map(normalizeHeader).toSet();
    return names.containsAll(['foldername', 'listname', 'title']);
  });
  if (headerAt < 0) {
    throw const ImportFormatException(ImportFailure.unrecognized);
  }
  final table = CsvTable(rows[headerAt], rows.sublist(headerAt + 1));
  final builder = ImportPlanBuilder();

  final titleById = <String, String>{
    for (final row in table.rows)
      if (table.cell(row, 'taskId').isNotEmpty &&
          table.cell(row, 'Title').isNotEmpty)
        table.cell(row, 'taskId'): table.cell(row, 'Title'),
  };

  // TickTick shows a list's kanban columns as its sections, so the columns
  // of open tasks become sections of the list's Project (ADR 0015), by
  // `Column Order`, then first appearance. A subtask sits in its parent's.
  final rowById = {
    for (final row in table.rows)
      if (table.cell(row, 'taskId').isNotEmpty) table.cell(row, 'taskId'): row,
  };
  List<String>? columnRow(List<String> row) {
    final seen = <List<String>>{};
    for (List<String>? r = row; r != null && seen.add(r);) {
      if (table.cell(r, 'Column Name').isNotEmpty) return r;
      r = rowById[table.cell(r, 'parentId')];
    }
    return null;
  }

  final columns = <String, Map<String, (num, int)>>{};
  for (final (i, row) in table.rows.indexed) {
    final list = table.cell(row, 'List Name');
    final holder = columnRow(row);
    final column = holder == null ? '' : table.cell(holder, 'Column Name');
    final state = table.cell(row, 'Status');
    if (column.isEmpty ||
        table.cell(row, 'Title').isEmpty ||
        (state.isNotEmpty && state != '0') ||
        list.isEmpty ||
        specialListStatus(list) != null ||
        _isNote(table, row)) {
      continue;
    }
    final order = num.tryParse(table.cell(holder!, 'Column Order'));
    columns
        .putIfAbsent(list, () => {})
        .putIfAbsent(column, () => (order ?? double.infinity, i));
  }
  List<String> sectionsOf(String list) {
    final found = (columns[list] ?? const {}).entries.toList()
      ..sort((a, b) {
        final byOrder = a.value.$1.compareTo(b.value.$1);
        return byOrder != 0 ? byOrder : a.value.$2.compareTo(b.value.$2);
      });
    return [for (final c in found) c.key];
  }

  for (final row in table.rows) {
    final title = table.cell(row, 'Title');
    if (title.isEmpty) {
      builder.warn(ImportWarning.unreadableRows);
      continue;
    }
    final state = table.cell(row, 'Status');
    if (state.isNotEmpty && state != '0') {
      builder.warn(ImportWarning.completedSkipped);
      continue;
    }

    final listName = table.cell(row, 'List Name');
    final special = listName.isEmpty
        ? ItemStatus.inbox
        : specialListStatus(listName);
    final project = special == null
        ? builder.project(listName, sections: sectionsOf(listName))
        : null;
    var status = special ?? ItemStatus.nextAction;
    if (_isNote(table, row)) status = ItemStatus.reference;

    final notes = <String?>[table.cell(row, 'Content')];
    final warnings = <ImportWarning, int>{};
    final folder = table.cell(row, 'Folder Name');
    final holder = columnRow(row);
    final column = holder == null ? '' : table.cell(holder, 'Column Name');
    // A Reference item has Reference sections, not a Project's.
    final section =
        project != null && status != ItemStatus.reference && column.isNotEmpty
        ? column
        : null;
    final columnInNotes = column.isNotEmpty && section == null;
    if (folder.isNotEmpty) notes.add('Folder: $folder');
    if (columnInNotes) notes.add('Section: $column');
    if (folder.isNotEmpty || columnInNotes) {
      warnings.tally(ImportWarning.sectionsInNotes);
    }
    final parent = titleById[table.cell(row, 'parentId')];
    if (parent != null) {
      notes.add('Subtask of: $parent');
      warnings.tally(ImportWarning.subtasksFlattened);
    }

    final allDay = table.cell(row, 'Is All Day').toLowerCase() == 'true';
    final floating = table.cell(row, 'Is Floating').toLowerCase() == 'true';
    DateTime? read(String column) {
      final raw = table.cell(row, column);
      if (raw.isEmpty) return null;
      if (allDay) {
        final day = _allDayDate(raw, table.cell(row, 'Timezone'));
        if (day != null) return day;
      }
      // All-day and floating dates describe wall time, not an instant.
      // Applying the export offset can otherwise move them to another day.
      final value = allDay || floating
          ? raw.replaceFirst(
              RegExp(r'(Z|[+-]\d{2}:?\d{2})$', caseSensitive: false),
              '',
            )
          : raw;
      final d = parseAbsoluteDate(value);
      if (d == null) {
        notes.add('$column: $raw');
        warnings.tally(ImportWarning.unparsedDate);
        return null;
      }
      return allDay ? DateTime(d.year, d.month, d.day) : d;
    }

    final start = read('Start Date');
    final due = read('Due Date');
    final DateTime? dueAt;
    final DateTime? deferUntil;
    if (start != null && due != null && start.isBefore(due)) {
      dueAt = due;
      deferUntil = start;
    } else {
      dueAt = due ?? start;
      deferUntil = null;
    }

    ImportedRepeat? repeat;
    final rule = table.cell(row, 'Repeat');
    if (rule.isNotEmpty) {
      final anchor = dueAt ?? deferUntil;
      repeat = anchor == null ? null : parseRRule(rule, anchor: anchor);
      if (repeat == null) {
        notes.add('Repeats: $rule');
        warnings.tally(ImportWarning.repeatInNotes);
      }
    }
    final priority = table.cell(row, 'Priority');
    if (priority.isNotEmpty && priority != '0') {
      warnings.tally(ImportWarning.notImported);
    }

    builder.add(
      ImportedItem(
        title: title,
        status: status,
        notes: joinNotes(notes),
        project: project,
        section: section,
        tags: [
          for (final t in table.cell(row, 'Tags').split(','))
            if (t.trim().isNotEmpty) t.trim(),
        ],
        dueAt: dueAt,
        deferUntil: deferUntil,
        repeat: repeat,
        warnings: warnings,
      ),
    );
  }
  return builder.build(ImportSourceApp.tickTick);
}

bool _isNote(CsvTable table, List<String> row) =>
    table.cell(row, 'Kind').toUpperCase() == 'NOTE';

/// The calendar day of an all-day value written as a UTC instant.
///
/// A real TickTick backup writes an all-day date as the instant of local
/// midnight in the task's `Timezone`, with a `+0000` suffix (a Berlin
/// 2023-03-29 is `2023-03-28T22:00:00+0000`). Reading the UTC digits as the
/// date would be a day early east of Greenwich. Without a usable zone, a
/// value that is not UTC midnight can only be midnight east of UTC from
/// noon on. Null when the value has another offset or cannot be read, so the
/// caller keeps the written date.
DateTime? _allDayDate(String raw, String zone) {
  if (!RegExp(r'(Z|[+-]0{2}:?0{2})$', caseSensitive: false).hasMatch(raw)) {
    return null;
  }
  final instant = parseAbsoluteDate(raw)?.toUtc();
  if (instant == null) return null;
  if (zone.isNotEmpty && tz.timeZoneDatabase.isInitialized) {
    try {
      final local = tz.TZDateTime.from(instant, tz.getLocation(zone));
      return DateTime(local.year, local.month, local.day);
    } on tz.LocationNotFoundException {
      // Fall through to the zone-free rule.
    }
  }
  return DateTime(
    instant.year,
    instant.month,
    instant.day + (instant.hour >= 12 ? 1 : 0),
  );
}
