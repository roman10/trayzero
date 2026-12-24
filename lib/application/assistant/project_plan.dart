import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../../domain/assistant/assistant_activity.dart';
import '../../domain/entities/entities.dart';
import '../../domain/project_sequence.dart';
import 'assistant_tools.dart';

/// One atomic plan for an existing project. Inputs must be the visible open
/// items and sections, including pages the assistant may not have read.
/// Nothing is persisted here. Re-simulate on acceptance with [generatedIds]
/// and compare [fingerprint] before applying the reviewed proposal.
final class ProjectPlan {
  ProjectPlan._({
    required this.args,
    required this.project,
    required this.mode,
    required this.originalSections,
    required this.originalItems,
    required this.sections,
    required this.items,
    required this.actions,
    required this.additions,
    required this.generatedIds,
    required this.enteringNext,
    required this.leavingNext,
    required this.activeBefore,
    required this.activeAfter,
    required this.structural,
    required this.requestId,
    required this.reason,
    required this.payloadHash,
    required this.fingerprint,
  });

  static const maxRequestId = 128;
  static const maxActions = 20;
  static const maxSections = 20;

  final Map<String, Object?> args;
  final Project project;
  final ProjectMode mode;
  final List<Section> originalSections, sections;
  final List<Item> originalItems, items;

  /// Listed actions only, in append order. Existing items keep all other fields.
  final List<Item> actions, additions;
  final List<String> generatedIds;
  final List<Item> enteringNext, leavingNext;
  final Section? activeBefore, activeAfter;
  final bool structural;
  final String requestId, reason, payloadHash, fingerprint;

  /// Object key order does not change a retry. Array order is significant.
  static String hashPayload(Map<String, Object?> args) {
    Object? canonical(Object? value) => switch (value) {
      Map<String, Object?> m => {
        for (final k in m.keys.toList()..sort()) k: canonical(m[k]),
      },
      List l => l.map(canonical).toList(),
      _ => value,
    };
    return _hash(canonical(args));
  }

  factory ProjectPlan.simulate({
    required Map<String, Object?> args,
    required Project project,
    required List<Section> sections,
    required List<Item> items,
    required DateTime now,
    required bool todayEnabled,
    required String addedBy,
    required String Function() newId,
  }) {
    _fields(args, const {
      'projectId',
      'requestId',
      'reason',
      'mode',
      'sections',
      'actions',
    });
    if (args['projectId'] != project.id ||
        project.status != ProjectStatus.active) {
      throw const AssistantToolException('Choose an active project by id.');
    }
    final requestId = _id(args['requestId'], 'requestId');
    final reason = _line(args['reason'], 'reason', 300);
    final mode = !args.containsKey('mode')
        ? project.mode
        : ProjectMode.values.where((m) => m.name == args['mode']).firstOrNull ??
              (throw const AssistantToolException(
                'Use parallel, sequential or phases.',
              ));
    final originalSections = [...sections]..sort(compareSectionOrder);
    final originalItems = [...items]..sort(compareProjectOrder);
    final availableSections = {
      for (final s in originalSections)
        if (s.projectId == project.id) s.id: s,
    };
    final availableItems = {
      for (final i in originalItems)
        if (i.projectId == project.id &&
            i.status == ItemStatus.nextAction &&
            i.completedAt == null)
          i.id: i,
    };
    final generatedIds = <String>[];
    String generate() {
      final id = newId();
      generatedIds.add(id);
      return id;
    }

    final actions = <Item>[];
    final additions = <Item>[];
    final listed = <String>{};
    final nextOrder = originalItems.isEmpty
        ? 0
        : originalItems.last.projectSortOrder + 1;
    void append(Map<String, Object?> parent, {String? nestedIn}) {
      for (final action in _objects(
        parent,
        'actions',
        maxActions - actions.length,
      )) {
        _fields(action, {
          'id',
          'title',
          'notes',
          if (nestedIn == null) 'sectionId',
        });
        final sectionId = nestedIn ?? action['sectionId'];
        if (nestedIn == null &&
            sectionId != null &&
            !availableSections.containsKey(sectionId)) {
          throw const AssistantToolException(
            'Choose a section of this project.',
          );
        }
        final order = nextOrder + actions.length;
        if (action.containsKey('id')) {
          final id = _id(action['id'], 'action id');
          final item = availableItems[id];
          if (item == null || !listed.add(id)) {
            throw const AssistantToolException(
              'List each existing next action of this project at most once.',
            );
          }
          if (action.containsKey('title') || action.containsKey('notes')) {
            throw const AssistantToolException(
              'Only new actions accept a title and notes.',
            );
          }
          actions.add(
            item.copyWith(
              sectionId: sectionId as String?,
              clearSection: sectionId == null,
              projectSortOrder: order,
            ),
          );
        } else {
          final item = Item(
            id: generate(),
            projectId: project.id,
            sectionId: sectionId as String?,
            title: _line(action['title'], 'action title', 500),
            notes: action['notes'] == null ? null : _notes(action['notes']),
            contextId: project.defaultContextId,
            addedBy: addedBy,
            status: ItemStatus.nextAction,
            projectSortOrder: order,
            createdAt: now,
            updatedAt: now,
          );
          additions.add(item);
          actions.add(item);
        }
      }
    }

    final selected = <String>{};
    final ordered = <Section>[];
    for (final row in _objects(args, 'sections', maxSections)) {
      _fields(row, const {'id', 'title', 'oneAtATime', 'actions'});
      Section? existing;
      if (row.containsKey('id')) {
        final id = _id(row['id'], 'section id');
        existing = availableSections[id];
        if (existing == null || !selected.add(id)) {
          throw const AssistantToolException(
            'List each existing section of this project at most once.',
          );
        }
      }
      if (row.containsKey('oneAtATime') &&
          (row['oneAtATime'] is! bool || mode != ProjectMode.phases)) {
        throw const AssistantToolException(
          'oneAtATime requires phases mode and a boolean value.',
        );
      }
      final section = Section(
        id: existing?.id ?? generate(),
        projectId: project.id,
        title: row.containsKey('title') || existing == null
            ? _line(row['title'], 'section title', 500)
            : existing.title,
        oneAtATime: row['oneAtATime'] as bool? ?? existing?.oneAtATime ?? false,
        sortOrder: existing?.sortOrder ?? 0,
      );
      ordered.add(section);
      append(row, nestedIn: section.id);
    }
    ordered.addAll(originalSections.where((s) => !selected.contains(s.id)));
    if (mode == ProjectMode.phases &&
        project.mode != mode &&
        ordered.length < 2) {
      throw const AssistantToolException(
        'Choose at least two sections to switch to phases.',
      );
    }
    final reordered =
        ordered.length != originalSections.length ||
        ordered.asMap().entries.any(
          (e) => originalSections[e.key].id != e.value.id,
        );
    if (reordered) {
      for (var i = 0; i < ordered.length; i++) {
        ordered[i] = ordered[i].copyWith(sortOrder: i);
      }
    }
    append(args);
    final structural =
        mode != project.mode ||
        listed.isNotEmpty ||
        reordered ||
        ordered.any(
          (s) =>
              s.title != availableSections[s.id]?.title ||
              s.oneAtATime != availableSections[s.id]?.oneAtATime,
        );
    if (!structural && additions.isEmpty) {
      throw const AssistantToolException('The plan contains no changes.');
    }
    final after = [
      ...originalItems.where((i) => !listed.contains(i.id)),
      ...actions,
    ];

    Map<String, Item> next(
      ProjectMode m,
      List<Section> groups,
      List<Item> open,
    ) {
      final queued = m == ProjectMode.parallel
          ? <String>{}
          : queuedStepIds(
              open,
              phases: {if (m == ProjectMode.phases) project.id: groups},
            );
      final available = withoutQueuedSteps(
        [
          for (final i in open)
            if (i.status == ItemStatus.nextAction &&
                i.completedAt == null &&
                !(i.deferUntil?.isAfter(now) ?? false))
              i,
        ],
        queued,
        todayEnabled: todayEnabled,
      );
      return {for (final item in available) item.id: item};
    }

    final beforeNext = next(project.mode, originalSections, originalItems);
    final afterNext = next(mode, ordered, after);
    final payloadHash = hashPayload(args);
    // Include both availability sets, so a deferral that expires during
    // review invalidates the preview even when no rows were edited.
    final fingerprint = _hash([
      payloadHash,
      generatedIds,
      project.title,
      project.mode.name,
      project.defaultContextId,
      [
        for (final s in originalSections)
          [s.id, s.title, s.oneAtATime, s.sortOrder],
      ],
      [
        for (final i in originalItems)
          [
            i.id,
            i.title,
            i.status.name,
            i.sectionId,
            i.projectSortOrder,
            i.recurrence?.name,
            i.updatedAt.microsecondsSinceEpoch,
          ],
      ],
      beforeNext.keys.toList(),
      afterNext.keys.toList(),
    ]);
    return ProjectPlan._(
      args: args,
      project: project,
      mode: mode,
      originalSections: originalSections,
      originalItems: originalItems,
      sections: ordered,
      items: after,
      actions: actions,
      additions: additions,
      generatedIds: generatedIds,
      enteringNext: [
        for (final i in afterNext.values)
          if (!beforeNext.containsKey(i.id)) i,
      ],
      leavingNext: [
        for (final i in beforeNext.values)
          if (!afterNext.containsKey(i.id)) i,
      ],
      activeBefore: project.phased
          ? activePhase(originalItems, originalSections)
          : null,
      activeAfter: mode == ProjectMode.phases
          ? activePhase(after, ordered)
          : null,
      structural: structural,
      requestId: requestId,
      reason: reason,
      payloadHash: payloadHash,
      fingerprint: fingerprint,
    );
  }
}

String _hash(Object? value) =>
    sha256.convert(utf8.encode(jsonEncode(value))).toString();

void _fields(Map<String, Object?> row, Set<String> allowed) {
  if (row.keys.any((k) => !allowed.contains(k))) {
    throw const AssistantToolException('Unexpected field in project plan.');
  }
}

Iterable<Map<String, Object?>> _objects(
  Map<String, Object?> row,
  String name,
  int remaining,
) {
  if (!row.containsKey(name)) return const [];
  final list = row[name];
  if (list is! List || list.any((v) => v is! Map<String, Object?>)) {
    throw AssistantToolException('$name must be a list of objects.');
  }
  if (list.length > remaining) {
    throw AssistantToolException('Too many $name in this plan.');
  }
  return list.cast<Map<String, Object?>>();
}

String _id(Object? value, String name) {
  if (value is! String ||
      value.isEmpty ||
      value.trim() != value ||
      value.length > ProjectPlan.maxRequestId ||
      assistantLine(value) != value) {
    throw AssistantToolException(
      'Use a valid $name of at most ${ProjectPlan.maxRequestId} characters.',
    );
  }
  return value;
}

String _line(Object? value, String name, int max) {
  final line = value is String ? assistantLine(value) : '';
  if (line.isEmpty || line.length > max) {
    throw AssistantToolException('Provide a $name of 1 to $max characters.');
  }
  return line;
}

String _notes(Object? value) {
  final text = value is String
      ? assistantText(value.replaceAll(RegExp(r'\r\n?'), '\n')).trim()
      : '';
  if (text.isEmpty || text.length > 20000) {
    throw const AssistantToolException(
      'Provide notes of 1 to 20000 characters.',
    );
  }
  return text;
}
