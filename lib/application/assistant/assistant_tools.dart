import 'dart:convert';

import '../../core/assistant_protocol.dart';
import '../../core/clock.dart';
import '../../core/due_status.dart';
import '../../domain/assistant/assistant_activity.dart'
    show assistantLine, assistantText;
import '../../domain/effective_area.dart';
import '../../domain/entities/entities.dart';
import '../../domain/project_availability.dart';
import '../../domain/project_movement.dart';
import '../../domain/project_sequence.dart';
import '../../domain/today_focus.dart';
import '../capture_item.dart';
import 'assistant_changes.dart' show AssistantChanges;
import 'assistant_library.dart';

/// A tool call the assistant got wrong: a bad argument or an unknown id. Its
/// message goes back to the assistant as the tool's error text.
final class AssistantToolException implements Exception {
  const AssistantToolException(this.message, {this.code});
  final String message;

  /// For clients that show a message of their own.
  final AssistantErrorCode? code;

  @override
  String toString() => message;
}

/// The lists `list_items` reads (ADR 0023 §4).
enum AssistantView { inbox, next, today, scheduled, waiting, someday }

/// One Item to capture.
typedef AssistantCapture = ({String title, String? notes});

/// The assistant tools' behavior, apart from the protocol (ADR 0023 §4).
///
/// Reads go through [AssistantLibrary], which leaves out what the person hid
/// (§6), and follow the same domain rules as the screens
/// (inactive Projects and queued sequential steps are not available next
/// actions); `capture` goes through [CaptureItem], so the app stays the only
/// writer. Results are JSON-ready maps: stable ids, dates in ISO 8601 with this
/// device's UTC offset, and every list paged.
///
/// Task text is returned as data fields only (§8).
final class AssistantTools {
  AssistantTools({
    required AssistantLibrary library,
    required CaptureItem captureItem,
    required Clock clock,
    required bool Function() todayEnabled,
  }) : _library = library,
       _capture = captureItem,
       _clock = clock,
       _todayEnabled = todayEnabled;

  final AssistantLibrary _library;
  final CaptureItem _capture;
  final Clock _clock;
  final bool Function() _todayEnabled;

  static const defaultLimit = 50;
  static const maxLimit = 100;
  static const maxCapture = 20;

  /// A Waiting for item untouched this long is stale in [reviewSummary].
  static const staleWaiting = Duration(days: 7);

  // ---------- Read tools ----------

  /// Expose only settings that affect how to interpret tool results. Do
  /// not disclose whether the person has hidden any Areas.
  Future<Map<String, Object?>> readSettings() => _library.read(
    (sight) async => {
      'notesShared': sight.includeNotes,
      'todayEnabled': _todayEnabled(),
    },
  );

  Future<Map<String, Object?>> listItems({
    required AssistantView view,
    String? context,
    String? area,
    String? project,
    int? limit,
    String? cursor,
  }) => _library.read((sight) async {
    final names = _Names(sight);
    final contextId = context == null ? null : names.contextId(context);
    final areaId = area == null ? null : names.areaId(area);
    final projectId = project == null ? null : names.projectId(project);
    final now = _clock.now();
    final all = await switch (view) {
      AssistantView.inbox => sight.inbox(),
      AssistantView.next => _availableNextActions(sight, now),
      AssistantView.today => _today(sight, now),
      AssistantView.scheduled => sight.calendar(),
      AssistantView.waiting => sight.withStatus(ItemStatus.waiting),
      AssistantView.someday => sight.withStatus(ItemStatus.someday),
    };
    final list = [
      for (final item in all)
        if ((contextId == null || item.contextId == contextId) &&
            (projectId == null || item.projectId == projectId) &&
            (areaId == null ||
                effectiveAreaId(item, names.projectAreas) == areaId))
          item,
    ];
    final page = _page(list, limit: limit, cursor: cursor);
    return {
      'view': view.name,
      if (view == AssistantView.today && !_todayEnabled())
        'note': 'Today is turned off in Trayzero settings.',
      'items': [for (final item in page.rows) names.item(item, now)],
      'total': list.length,
      'nextCursor': ?page.next,
      ..._notesOff(sight),
    };
  });

  Future<Map<String, Object?>> search({
    required String query,
    int? limit,
    String? cursor,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      throw const AssistantToolException('query is empty.');
    }
    return _library.read((sight) async {
      final names = _Names(sight);
      final found = await sight.search(trimmed);
      final page = _page(found, limit: limit, cursor: cursor);
      final now = _clock.now();
      return {
        'query': trimmed,
        'items': [for (final item in page.rows) names.item(item, now)],
        'total': found.length,
        'nextCursor': ?page.next,
        ..._notesOff(sight),
      };
    });
  }

  Future<Map<String, Object?>> getItem(String id) =>
      _library.read((sight) async {
        final item = await sight.item(id);
        if (item == null) throw AssistantToolException('No item with id $id.');
        return {
          ..._Names(sight).item(item, _clock.now()),
          if (sight.includeNotes)
            'checklist': [
              for (final line in await sight.checklist(item))
                {'title': line.title, 'done': line.done},
            ],
          // Names only, never contents (§4).
          if (sight.includeNotes)
            'attachments': [
              for (final a in await sight.attachments(item))
                {'name': a.name ?? a.kind.name, 'kind': a.kind.name},
            ],
          ..._notesOff(sight),
        };
      });

  Future<Map<String, Object?>> listProjects({
    ProjectStatus? status,
    String? area,
    int? limit,
    String? cursor,
  }) => _library.read((sight) async {
    final names = _Names(sight);
    final areaId = area == null ? null : names.areaId(area);
    final counts = await sight.projectCounts();
    final list = [
      for (final p in sight.projects.values)
        if ((status == null || p.status == status) &&
            (areaId == null || p.areaId == areaId))
          p,
    ];
    final page = _page(list, limit: limit, cursor: cursor);
    return {
      'projects': [
        for (final p in page.rows) names.project(p, counts[p.id] ?? const {}),
      ],
      'total': list.length,
      'nextCursor': ?page.next,
      ..._notesOff(sight),
    };
  });

  Future<Map<String, Object?>> getProject(
    String id, {
    int? limit,
    String? cursor,
  }) => _library.read((sight) async {
    final project = sight.projects[id];
    if (project == null) {
      throw AssistantToolException('No project with id $id.');
    }
    final names = _Names(sight);
    final open = await sight.ofProject(id);
    final sections = await sight.sections(id);
    final counts = <ItemStatus, int>{};
    for (final item in open) {
      counts[item.status] = (counts[item.status] ?? 0) + 1;
    }
    final now = _clock.now();
    final states = project.sequential
        ? projectStepStates(
            open,
            allSteps: true,
            phases: project.phased ? sections : null,
          )
        : const <String, ProjectStepState>{};
    // Work only from the visible snapshot, before slicing it. Raw sort
    // values, gaps and links to hidden predecessors must never reach MCP.
    final phase = project.phased ? activePhase(open, sections) : null;
    final firstSteps = project.sequential ? currentProjectSteps(open) : null;
    final available = _next(open, now, inactiveProjectIds([project]), {
      for (final e in states.entries)
        if (e.value == ProjectStepState.queued) e.key,
    }).map((i) => i.id).toSet();
    final page = _page(open, limit: limit, cursor: cursor);

    Map<String, Object?> describe(Item item, int position) {
      final ready = available.contains(item.id);
      final state = states[item.id];
      final reason = switch (item.status) {
        _ when ready => null,
        _ when project.status != ProjectStatus.active => 'inactiveProject',
        ItemStatus.waiting => 'waiting',
        ItemStatus.calendar => 'scheduled',
        ItemStatus.nextAction when item.deferUntil?.isAfter(now) ?? false =>
          'deferred',
        ItemStatus.nextAction
            when phase != null && phase.id != item.sectionId =>
          'earlierPhase',
        ItemStatus.nextAction => 'earlierStep',
        _ => 'notNextAction',
      };
      return {
        ...names.item(item, now),
        'position': position,
        'stepState': ?state?.name,
        'availableNow': ready,
        'blockedReason': ?reason,
        if (reason == 'earlierPhase') 'blockedBySectionId': phase!.id,
        if (reason == 'earlierStep')
          'blockedByItemId': ?firstSteps?[item.sectionId]?.id,
      };
    }

    return {
      ...names.project(project, counts),
      'availableNowCount': available.length,
      'planningHint': ?_planningHint(project, open, available, phase, states),
      if (project.phased) 'activeSectionId': phase?.id,
      'sections': [
        for (final (index, s) in sections.indexed)
          {
            'id': s.id,
            'title': s.title,
            'position': index + 1,
            if (project.phased) 'oneAtATime': s.oneAtATime,
          },
      ],
      'items': [
        for (final (index, item) in page.rows.indexed)
          describe(item, page.offset + index + 1),
      ],
      'total': open.length,
      'nextCursor': ?page.next,
      ..._notesOff(sight),
    };
  });

  static const _stalledHint =
      'Clarify a next action with the person, or review whether the project is complete.';

  /// Even if other work is available, the active phase may have no current
  /// next action. Focus suggestions on its actual open steps.
  static String? _planningHint(
    Project project,
    List<Item> open,
    Set<String> available,
    Section? phase,
    Map<String, ProjectStepState> states,
  ) {
    if (project.status != ProjectStatus.active) return null;
    if (projectNeedsNextStep(project, open)) return _stalledHint;
    final current = open.where(
      (item) => phase == null
          ? states[item.id] != ProjectStepState.queued
          : item.sectionId == phase.id &&
                states[item.id] == ProjectStepState.current,
    );
    if (current.any((item) => available.contains(item.id))) return null;
    final checks = [
      if (current.any((i) => i.status == ItemStatus.waiting))
        'follow up on waiting items',
      if (current.any((i) => i.status == ItemStatus.calendar))
        'check scheduled dates',
      if (current.any((i) => i.status == ItemStatus.nextAction))
        'check deferred start dates',
    ];
    if (checks.isEmpty) return null;
    final scope = phase == null ? 'project' : 'active phase';
    return 'For the $scope, ${checks.join(' and ')}.';
  }

  Future<Map<String, Object?>> listContexts({int? limit, String? cursor}) =>
      _library.read(
        (sight) async => _named(
          'contexts',
          [
            for (final c in sight.contexts.values) {'id': c.id, 'name': c.name},
          ],
          limit,
          cursor,
        ),
      );

  Future<Map<String, Object?>> listAreas({int? limit, String? cursor}) =>
      _library.read(
        (sight) async => _named(
          'areas',
          [
            for (final a in sight.areas.values) {'id': a.id, 'name': a.name},
          ],
          limit,
          cursor,
        ),
      );

  Future<Map<String, Object?>> listTags({int? limit, String? cursor}) =>
      _library.read(
        (sight) async => _named(
          'tags',
          [
            for (final t in sight.tags.values)
              {'id': t.id, 'name': t.name, 'isPerson': t.isPerson},
          ],
          limit,
          cursor,
        ),
      );

  static Map<String, Object?> _named(
    String field,
    List<Map<String, Object?>> all,
    int? limit,
    String? cursor,
  ) {
    final page = _page(all, limit: limit, cursor: cursor);
    return {field: page.rows, 'total': all.length, 'nextCursor': ?page.next};
  }

  /// Tells an assistant that missing notes do not mean there are none.
  static Map<String, Object?> _notesOff(AssistantSight sight) => {
    if (!sight.includeNotes) 'notesShared': false,
  };

  /// What a Reflect pass would look at first: not the Weekly Review itself.
  /// Each list stops at [maxLimit]; its count is the whole.
  Future<Map<String, Object?>> reviewSummary() => _library.read((sight) async {
    final now = _clock.now();
    final inbox = await sight.inbox();
    final counts = await sight.projectCounts();
    final stalled = [
      for (final p in sight.projects.values)
        if (p.status == ProjectStatus.active &&
            projectMovementOfStatuses((counts[p.id] ?? const {}).keys) ==
                ProjectMovement.stalled)
          p,
    ];
    final waiting = [
      for (final i in await sight.withStatus(ItemStatus.waiting))
        if (now.difference(i.updatedAt) >= staleWaiting) i,
    ];
    final overdue = [
      for (final i in await sight.calendar(includeDeadlines: true))
        if (dueStatusOf(i.dueAt!, now).phase == DuePhase.overdue) i,
    ];
    final lastWeekly = await sight.lastWeeklyReview();
    return {
      'inboxCount': inbox.length,
      'projectsWithoutNextActionCount': stalled.length,
      'projectsWithoutNextAction': [
        for (final p in stalled.take(maxLimit)) {'id': p.id, 'title': p.title},
      ],
      if (stalled.isNotEmpty) 'stalledProjectHint': _stalledHint,
      'staleWaitingForCount': waiting.length,
      'staleWaitingFor': [
        for (final i in waiting.take(maxLimit))
          {
            'id': i.id,
            'title': i.title,
            'waitingOn': ?i.waitingOn,
            'since': isoLocal(i.updatedAt),
          },
      ],
      'overdueCount': overdue.length,
      'overdue': [
        for (final i in overdue.take(maxLimit))
          {'id': i.id, 'title': i.title, 'dueAt': isoLocal(i.dueAt!)},
      ],
      'lastWeeklyReview': ?_Names._date(lastWeekly),
    };
  });

  // ---------- Capture ----------

  /// Adds up to [maxCapture] Items to the Inbox, nowhere else, marked as
  /// added by [clientName] (§7). [saved] gets them before this completes, so
  /// the caller can keep what Undo needs in the same transaction.
  Future<Map<String, Object?>> capture(
    List<AssistantCapture> entries, {
    required String clientName,
    Future<void> Function(List<Item> items)? saved,
  }) async {
    if (entries.isEmpty) {
      throw const AssistantToolException('items is empty.');
    }
    if (entries.length > maxCapture) {
      throw const AssistantToolException('At most $maxCapture items per call.');
    }
    final cleaned = [
      for (final e in entries)
        (
          title: assistantLine(e.title),
          notes: _nonEmpty(assistantText(e.notes ?? '')),
        ),
    ];
    if (cleaned.any((e) => e.title.isEmpty)) {
      throw const AssistantToolException('Every item needs a title.');
    }
    if (cleaned.any((e) => e.title.length > AssistantChanges.maxTitle)) {
      throw const AssistantToolException(
        'A title is longer than ${AssistantChanges.maxTitle} characters.',
      );
    }
    if (cleaned.any((e) => (e.notes?.length ?? 0) > AssistantChanges.maxText)) {
      throw const AssistantToolException(
        'Notes are longer than ${AssistantChanges.maxText} characters.',
      );
    }
    final captured = <Item>[];
    for (final e in cleaned) {
      captured.add(
        await _capture(title: e.title, notes: e.notes, addedBy: clientName),
      );
    }
    await saved?.call(captured);
    return {
      'captured': [
        for (final i in captured) {'id': i.id, 'title': i.title},
      ],
      'note':
          'Added to the Inbox. The person clarifies Inbox items in Trayzero.',
    };
  }

  // ---------- Helpers ----------

  Future<List<Item>> _availableNextActions(
    AssistantSight sight,
    DateTime now,
  ) async {
    final steps = await sight.sequentialSteps();
    final phases = <String, List<Section>>{};
    for (final id
        in steps.map((i) => i.projectId).whereType<String>().toSet()) {
      if (sight.projects[id]?.mode == ProjectMode.phases) {
        phases[id] = await sight.sections(id);
      }
    }
    return _next(
      await sight.withStatus(ItemStatus.nextAction),
      now,
      inactiveProjectIds(sight.projects.values),
      queuedStepIds(steps, phases: phases),
    );
  }

  /// Shared by the Next list and the project availability explanation.
  List<Item> _next(
    List<Item> items,
    DateTime now,
    Set<String> inactive,
    Set<String> queued,
  ) {
    final active = withoutInactiveProjectItems(items, inactive);
    return withoutQueuedSteps(
      [
        for (final item in active)
          if (item.status == ItemStatus.nextAction &&
              !(item.deferUntil?.isAfter(now) ?? false))
            item,
      ],
      queued,
      todayEnabled: _todayEnabled(),
    );
  }

  Future<List<Item>> _today(AssistantSight sight, DateTime now) async {
    if (!_todayEnabled()) return const [];
    return [
      for (final item in withoutInactiveProjectItems(
        await sight.focused(since: DateTime(now.year, now.month, now.day)),
        inactiveProjectIds(sight.projects.values),
      ))
        if (item.completedAt == null && canFocus(item)) item,
    ];
  }

  static String? _nonEmpty(String? s) {
    final t = s?.trim();
    return t == null || t.isEmpty ? null : t;
  }

  static ({List<T> rows, int offset, String? next}) _page<T>(
    List<T> all, {
    int? limit,
    String? cursor,
  }) {
    final size = (limit ?? defaultLimit).clamp(1, maxLimit);
    final start = cursor == null ? 0 : _decodeCursor(cursor);
    if (start > all.length) {
      throw const AssistantToolException('cursor is out of range.');
    }
    final end = (start + size).clamp(0, all.length);
    return (
      rows: all.sublist(start, end),
      offset: start,
      next: end < all.length ? _encodeCursor(end) : null,
    );
  }

  static String _encodeCursor(int offset) =>
      base64Url.encode(utf8.encode('o:$offset'));

  static int _decodeCursor(String cursor) {
    try {
      final text = utf8.decode(base64Url.decode(cursor));
      final offset = text.startsWith('o:') ? int.parse(text.substring(2)) : -1;
      if (offset >= 0) return offset;
    } on FormatException {
      // Falls through to the error below.
    }
    throw const AssistantToolException('cursor is not valid.');
  }
}

/// [at] in ISO 8601 with this device's UTC offset, e.g.
/// `2026-12-08T10:42:00+01:00`.
String isoLocal(DateTime at) {
  final local = at.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  final offset = local.timeZoneOffset;
  final sign = offset.isNegative ? '-' : '+';
  final minutes = offset.inMinutes.abs();
  return '${local.year.toString().padLeft(4, '0')}-${two(local.month)}-'
      '${two(local.day)}T${two(local.hour)}:${two(local.minute)}:'
      '${two(local.second)}$sign${two(minutes ~/ 60)}:${two(minutes % 60)}';
}

/// The names an Item refers to, for one tool call.
final class _Names {
  _Names(this._sight) : projectAreas = projectAreaIds(_sight.projects.values);

  final AssistantSight _sight;
  final Map<String, String> projectAreas;

  Map<String, GtdContext> get contexts => _sight.contexts;
  Map<String, Area> get areas => _sight.areas;
  Map<String, Project> get projects => _sight.projects;
  Map<String, Tag> get tags => _sight.tags;

  String contextId(String idOrName) => _resolve('context', idOrName, {
    for (final c in contexts.values) c.id: c.name,
  }, code: AssistantErrorCode.unknownContext);

  String areaId(String idOrName) =>
      _resolve('area', idOrName, {for (final a in areas.values) a.id: a.name});

  String projectId(String idOrName) => _resolve('project', idOrName, {
    for (final p in projects.values) p.id: p.title,
  });

  /// An id, or a name matched ignoring case and a leading `@`.
  static String _resolve(
    String kind,
    String idOrName,
    Map<String, String> byId, {
    AssistantErrorCode? code,
  }) {
    if (byId.containsKey(idOrName)) return idOrName;
    String key(String s) =>
        s.trim().replaceFirst(RegExp('^@'), '').toLowerCase();
    final wanted = key(idOrName);
    for (final MapEntry(key: id, value: name) in byId.entries) {
      if (key(name) == wanted) return id;
    }
    throw AssistantToolException('No $kind "$idOrName".', code: code);
  }

  Map<String, Object?> item(Item i, DateTime now) {
    final project = projects[i.projectId];
    final context = contexts[i.contextId];
    final area = areas[effectiveAreaId(i, projectAreas)];
    return {
      'id': i.id,
      'title': i.title,
      'notes': ?i.notes,
      'list': _listOf(i.status),
      if (project != null) 'sectionId': ?i.sectionId,
      if (project != null)
        'project': {'id': project.id, 'title': project.title},
      if (context != null) 'context': {'id': context.id, 'name': context.name},
      if (area != null) 'area': {'id': area.id, 'name': area.name},
      'tags': [
        for (final id in _sight.itemTags[i.id] ?? const <String>[])
          ?tags[id]?.name,
      ],
      'dueAt': ?_date(i.dueAt),
      if (i.isAllDay) 'allDay': true,
      'deferUntil': ?_date(i.deferUntil),
      'waitingOn': ?i.waitingOn,
      'priority': ?i.priority?.name,
      'energy': ?i.energy?.name,
      'timeEstimateMinutes': ?i.timeEstimateMinutes,
      if (isFocusedToday(i, now) || isCarriedOver(i, now)) 'inToday': true,
      'addedBy': ?i.addedBy,
      'createdAt': isoLocal(i.createdAt),
      'updatedAt': isoLocal(i.updatedAt),
      'completedAt': ?_date(i.completedAt),
    };
  }

  Map<String, Object?> project(Project p, Map<ItemStatus, int> openCounts) {
    final area = areas[p.areaId];
    return {
      'id': p.id,
      'title': p.title,
      'outcome': ?p.outcome,
      'status': p.status.name,
      if (area != null) 'area': {'id': area.id, 'name': area.name},
      'dueAt': ?_date(p.dueAt),
      'sequential': p.sequential,
      'mode': p.mode.name,
      'openItems': openCounts.values.fold<int>(0, (a, b) => a + b),
      'nextActions': openCounts[ItemStatus.nextAction] ?? 0,
      'addedBy': ?p.addedBy,
      'createdAt': isoLocal(p.createdAt),
      'updatedAt': isoLocal(p.updatedAt),
    };
  }

  static String? _date(DateTime? at) => at == null ? null : isoLocal(at);

  /// The list names an assistant sees, matching `list_items` views.
  static String _listOf(ItemStatus status) => switch (status) {
    ItemStatus.inbox => 'inbox',
    ItemStatus.nextAction => 'next',
    ItemStatus.calendar => 'scheduled',
    ItemStatus.waiting => 'waiting',
    ItemStatus.someday => 'someday',
    ItemStatus.reference => 'reference',
    ItemStatus.project => 'project',
    ItemStatus.done => 'done',
    ItemStatus.trashed => 'trash',
  };
}
