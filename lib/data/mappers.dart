import 'package:drift/drift.dart' show Value;

import '../core/search_text.dart';
import '../domain/entities/entities.dart';
import 'date_columns.dart';
import 'db/database.dart';
import 'recurrence_month_day_column.dart';

extension ItemRowMapper on ItemRow {
  Item toEntity() {
    final monthly = readMonthlyWeekdayColumn(
      recurrenceMonthlyWeek,
      recurrenceMonthlyWeekday,
    );
    // An all-day Calendar item is a day, however the row came to be.
    final due = readStoredDate(
      dueAt,
      dueDate,
      snapToDay: isAllDay && Item.isFromCalendar(status, previousStatus),
    );
    final defer = readStoredDate(deferUntil, deferDate);
    final until = readStoredDate(
      recurrenceUntil,
      recurrenceUntilDate,
      snapToDay: true,
    );
    return Item(
        id: id,
        title: title,
        notes: notes,
        status: status,
        projectId: projectId,
        sectionId: sectionId,
        areaId: areaId,
        contextId: contextId,
        dueAt: due.at,
        dueDateOnly: due.dateOnly,
        deferUntil: defer.at,
        deferDateOnly: defer.dateOnly,
        waitingOn: waitingOn,
        priority: priority,
        energy: energy,
        timeEstimateMinutes: timeEstimateMinutes,
        isTwoMin: isTwoMin,
        isAppointment: isAppointment,
        isAllDay: isAllDay,
        createdAt: createdAt,
        updatedAt: updatedAt,
        completedAt: completedAt,
        previousStatus: previousStatus,
        sortOrder: sortOrder,
        projectSortOrder: projectSortOrder,
        recurrence: recurrence,
        recurrenceInterval: recurrenceInterval,
        recurrenceUntil: until.at,
        recurrenceCount: recurrenceCount,
        recurrenceDoneCount: recurrenceDoneCount,
        recurrenceByWeekdays: _weekdaysFromCsv(recurrenceByWeekdays),
        recurrenceMonthlyWeek: recurrenceMonthlyWeek,
        recurrenceMonthlyWeekday: monthly.monthlyWeekday,
        recurrenceMonthDay: monthly.monthDay,
        calendarEventId: calendarEventId,
        focusedAt: focusedAt,
        focusRank: focusRank,
        addedBy: addedBy,
      );
  }
}

/// Weekly by-weekday is stored as a CSV of ints ("1,3,5"); null/empty CSV
/// maps to an empty list (anchor's own weekday).
List<int> _weekdaysFromCsv(String? csv) {
  if (csv == null || csv.isEmpty) return const [];
  return csv.split(',').map(int.parse).toList();
}

String? _weekdaysToCsv(List<int> days) =>
    days.isEmpty ? null : days.join(',');

extension ItemMapper on Item {
  ItemsCompanion toCompanion() {
    final due = storedDateOf(dueAt, dueIsDate);
    final defer = storedDateOf(deferUntil, deferIsDate);
    // A repeat ends after a day, never at a moment.
    final until = storedDateOf(recurrenceUntil, true);
    return ItemsCompanion(
        id: Value(id),
        title: Value(title),
        notes: Value(notes),
        status: Value(status),
        projectId: Value(projectId),
        sectionId: Value(sectionId),
        areaId: Value(areaId),
        contextId: Value(contextId),
        dueAt: Value(due.instant),
        dueDate: Value(due.day),
        deferUntil: Value(defer.instant),
        deferDate: Value(defer.day),
        waitingOn: Value(waitingOn),
        priority: Value(priority),
        energy: Value(energy),
        timeEstimateMinutes: Value(timeEstimateMinutes),
        isTwoMin: Value(isTwoMin),
        isAppointment: Value(isAppointment),
        isAllDay: Value(isAllDay),
        createdAt: Value(createdAt),
        updatedAt: Value(updatedAt),
        completedAt: Value(completedAt),
        previousStatus: Value(previousStatus),
        sortOrder: Value(sortOrder),
        projectSortOrder: Value(projectSortOrder),
        recurrence: Value(recurrence),
        recurrenceInterval: Value(recurrenceInterval),
        recurrenceUntil: Value(until.instant),
        recurrenceUntilDate: Value(until.day),
        recurrenceCount: Value(recurrenceCount),
        recurrenceDoneCount: Value(recurrenceDoneCount),
        recurrenceByWeekdays: Value(_weekdaysToCsv(recurrenceByWeekdays)),
        recurrenceMonthlyWeek: Value(recurrenceMonthlyWeek),
        recurrenceMonthlyWeekday: Value(monthlyWeekdayColumn(this)),
        calendarEventId: Value(calendarEventId),
        focusedAt: Value(focusedAt),
        focusRank: Value(focusRank),
        addedBy: Value(addedBy),
        // Derived, persistence-only: recomputed on every upsert so it can
        // never drift from title/notes. See core/search_text.dart.
        searchText: Value(searchTextFor(title, notes)),
      );
  }
}

extension ProjectRowMapper on ProjectRow {
  Project toEntity() {
    final due = readStoredDate(dueAt, dueDate);
    return Project(
        id: id,
        title: title,
        outcome: outcome,
        areaId: areaId,
        status: status,
        dueAt: due.at,
        dueDateOnly: due.dateOnly,
        createdAt: createdAt,
        updatedAt: updatedAt,
        lastReviewedAt: lastReviewedAt,
        sequential: sequential,
        phased: sequential && phased,
        addedBy: addedBy,
        defaultContextId: defaultContextId,
      );
  }
}

extension ProjectMapper on Project {
  ProjectsCompanion toCompanion() {
    final due = storedDateOf(dueAt, dueIsDate);
    return ProjectsCompanion(
        id: Value(id),
        title: Value(title),
        outcome: Value(outcome),
        areaId: Value(areaId),
        status: Value(status),
        dueAt: Value(due.instant),
        dueDate: Value(due.day),
        createdAt: Value(createdAt),
        updatedAt: Value(updatedAt),
        lastReviewedAt: Value(lastReviewedAt),
        sequential: Value(sequential),
        phased: Value(phased),
        addedBy: Value(addedBy),
        defaultContextId: Value(defaultContextId),
      );
  }
}

extension ProjectSectionRowMapper on ProjectSectionRow {
  Section toEntity() => Section(
        id: id,
        projectId: projectId,
        title: title,
        oneAtATime: oneAtATime,
        sortOrder: sortOrder,
      );
}

extension SectionMapper on Section {
  ProjectSectionRow toRow() => ProjectSectionRow(
        id: id,
        projectId: projectId,
        title: title,
        oneAtATime: oneAtATime,
        sortOrder: sortOrder,
      );
}

extension ContextRowMapper on ContextRow {
  GtdContext toEntity() => GtdContext(
        id: id,
        name: name,
        icon: icon,
        color: color,
        sortOrder: sortOrder,
      );
}

extension ContextMapper on GtdContext {
  ContextsCompanion toCompanion() => ContextsCompanion(
        id: Value(id),
        name: Value(name),
        icon: Value(icon),
        color: Value(color),
        sortOrder: Value(sortOrder),
      );
}

extension AreaRowMapper on AreaRow {
  Area toEntity() => Area(id: id, name: name);
}

extension AttachmentRowMapper on AttachmentRow {
  Attachment toEntity() => Attachment(
        id: id,
        itemId: itemId,
        kind: AttachmentKind.values.firstWhere(
          (k) => k.name == kind,
          orElse: () => AttachmentKind.file,
        ),
        path: path,
        name: name,
        sizeBytes: sizeBytes,
        createdAt: createdAt,
      );
}

extension AttachmentMapper on Attachment {
  AttachmentsCompanion toCompanion() => AttachmentsCompanion(
        id: Value(id),
        itemId: Value(itemId),
        kind: Value(kind.name),
        path: Value(path),
        name: Value(name),
        sizeBytes: Value(sizeBytes),
        createdAt: Value(createdAt),
      );
}

extension AreaMapper on Area {
  AreasCompanion toCompanion() =>
      AreasCompanion(id: Value(id), name: Value(name));
}

extension ReviewRowMapper on ReviewRow {
  ReviewLog toEntity() => ReviewLog(
        id: id,
        type: type,
        startedAt: startedAt,
        completedAt: completedAt,
        notes: notes,
        currentStep: WeeklyReviewStep.values.firstWhere(
          (step) => step.name == currentStep,
          orElse: () => WeeklyReviewStep.capture,
        ),
      );
}

extension TagRowMapper on TagRow {
  Tag toEntity() => Tag(id: id, name: name, isPerson: isPerson);
}
