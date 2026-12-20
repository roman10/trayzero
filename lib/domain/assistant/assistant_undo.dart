import 'dart:convert';

import '../calendar_date.dart';
import '../entities/entities.dart';
import 'assistant_change.dart';

/// One thing an assistant did, with what its Undo needs (ADR 0023 §7). Kept
/// in memory for the Undo right after, and encoded in the activity log for
/// later, so both follow the same rules.
sealed class AssistantUndoStep {
  const AssistantUndoStep();

  Map<String, Object?> _json();

  String encode() => jsonEncode(_json());

  /// Throws a [FormatException] for a step this version cannot read.
  static AssistantUndoStep decode(String encoded) {
    try {
      final json = jsonDecode(encoded) as Map<String, Object?>;
      return switch (json['kind']) {
        'fields' => AssistantFieldStep._fromJson(json),
        'completion' => AssistantCompletionStep._fromJson(json),
        'project' => AssistantProjectStep._fromJson(json),
        'plan' => AssistantPlanStep._fromJson(json),
        'capture' => AssistantCaptureStep(_hashes(json['items'])),
        final kind => throw FormatException('Unknown undo step $kind'),
      };
    } on TypeError catch (e) {
      throw FormatException('Not an undo step: $e');
    } on ArgumentError catch (e) {
      throw FormatException('Not an undo step: $e');
    }
  }

  static Map<String, String> _hashes(Object? json) =>
      (json! as Map<String, Object?>).cast<String, String>();
}

/// Fields of one Item were changed.
final class AssistantFieldStep extends AssistantUndoStep {
  AssistantFieldStep(this.before, this.after)
    : changed = {
        for (final f in AssistantItemField.values)
          if (!f.same(before, after)) f,
      };

  AssistantFieldStep._(this.before, this.after, this.changed);

  /// Only [changed] fields and the place in the Project are kept in the log,
  /// so nothing else of these may be read.
  final Item before;
  final Item after;
  final Set<AssistantItemField> changed;

  @override
  Map<String, Object?> _json() => {
    'kind': 'fields',
    'id': after.id,
    'changed': [for (final f in changed) f.name],
    'before': _values(before),
    'after': _values(after),
  };

  Map<String, Object?> _values(Item item) => {
    'order': item.projectSortOrder,
    for (final f in changed)
      ...switch (f) {
        AssistantItemField.list => {
          'status': item.status.name,
          'completedAt': ?_ms(item.completedAt),
          'previousStatus': ?item.previousStatus?.name,
        },
        AssistantItemField.context => {'context': ?item.contextId},
        AssistantItemField.project => {
          'project': ?item.projectId,
          'section': ?item.sectionId,
        },
        AssistantItemField.due => {
          'due': ?_ms(item.dueAt),
          'dueDay': ?_day(item.dueAt, item.dueIsDate),
          'allDay': item.isAllDay,
        },
        AssistantItemField.defer => {
          'defer': ?_ms(item.deferUntil),
          'deferDay': ?_day(item.deferUntil, item.deferIsDate),
        },
        AssistantItemField.title => {'title': item.title},
        AssistantItemField.notes => {'notes': ?item.notes},
        AssistantItemField.today => {'focused': ?_ms(item.focusedAt)},
      },
  };

  static AssistantFieldStep _fromJson(Map<String, Object?> json) {
    final id = json['id']! as String;
    Item item(Object? values) {
      final v = values! as Map<String, Object?>;
      final epoch = DateTime.fromMillisecondsSinceEpoch(0);
      final status = v['status'] as String?;
      final previous = v['previousStatus'] as String?;
      return Item(
        id: id,
        title: v['title'] as String? ?? '',
        notes: v['notes'] as String?,
        status: status == null
            ? ItemStatus.inbox
            : ItemStatus.values.byName(status),
        previousStatus: previous == null
            ? null
            : ItemStatus.values.byName(previous),
        completedAt: _at(v['completedAt']),
        contextId: v['context'] as String?,
        projectId: v['project'] as String?,
        sectionId: v['section'] as String?,
        dueAt: _onDay(v['dueDay']) ?? _at(v['due']),
        dueDateOnly: _isDate(v['dueDay']),
        isAllDay: v['allDay'] as bool? ?? false,
        deferUntil: _onDay(v['deferDay']) ?? _at(v['defer']),
        deferDateOnly: _isDate(v['deferDay']),
        focusedAt: _at(v['focused']),
        projectSortOrder: v['order']! as int,
        createdAt: epoch,
        updatedAt: epoch,
      );
    }

    return AssistantFieldStep._(item(json['before']), item(json['after']), {
      for (final name in json['changed']! as List)
        AssistantItemField.values.byName(name as String),
    });
  }
}

/// An Item was completed.
final class AssistantCompletionStep extends AssistantUndoStep {
  const AssistantCompletionStep(
    this.itemId, {
    required this.completedAt,
    this.successorId,
    this.successorHash,
  });

  final String itemId;
  final DateTime completedAt;

  /// The next occurrence completing the Item created, if it repeats.
  final String? successorId;
  final String? successorHash;

  @override
  Map<String, Object?> _json() => {
    'kind': 'completion',
    'id': itemId,
    'at': _ms(completedAt),
    'next': ?successorId,
    'nextHash': ?successorHash,
  };

  static AssistantCompletionStep _fromJson(Map<String, Object?> json) =>
      AssistantCompletionStep(
        json['id']! as String,
        completedAt: _at(json['at'])!,
        successorId: json['next'] as String?,
        successorHash: json['nextHash'] as String?,
      );
}

/// A Project was created, with its actions.
final class AssistantProjectStep extends AssistantUndoStep {
  const AssistantProjectStep(
    this.projectId, {
    required this.projectHash,
    required this.actionHashes,
  });

  final String projectId;

  /// Digests of the rows as created, to tell what was used since.
  final String projectHash;
  final Map<String, String> actionHashes;

  @override
  Map<String, Object?> _json() => {
    'kind': 'project',
    'id': projectId,
    'hash': projectHash,
    'items': actionHashes,
  };

  static AssistantProjectStep _fromJson(Map<String, Object?> json) =>
      AssistantProjectStep(
        json['id']! as String,
        projectHash: json['hash']! as String,
        actionHashes: AssistantUndoStep._hashes(json['items']),
      );
}

/// A reviewed project plan. Only the placements and section definitions
/// changed by this plan are stored. The guard covers the resulting structure
/// and edited rows, so Undo never partly restores an obsolete plan.
final class AssistantPlanStep extends AssistantUndoStep {
  const AssistantPlanStep({
    required this.projectId,
    required this.guard,
    required this.receipt,
    required this.oldMode,
    required this.oldSections,
    required this.newSections,
    required this.newActions,
    required this.oldPlaces,
  });

  final String projectId;
  final String guard;
  final String receipt;
  final ProjectMode? oldMode;
  final List<Section> oldSections;
  final List<String> newSections;
  final List<String> newActions;
  final Map<String, ({int order, String? sectionId})> oldPlaces;

  List<String> get actionIds => [...newActions, ...oldPlaces.keys];

  @override
  Map<String, Object?> _json() => {
    'kind': 'plan',
    'project': projectId,
    'guard': guard,
    'receipt': receipt,
    'mode': ?oldMode?.name,
    'sections': [
      for (final s in oldSections)
        {
          'id': s.id,
          'title': s.title,
          'order': s.sortOrder,
          'single': s.oneAtATime,
        },
    ],
    'newSections': newSections,
    'newActions': newActions,
    'places': {
      for (final e in oldPlaces.entries)
        e.key: {'order': e.value.order, 'section': e.value.sectionId},
    },
  };

  static AssistantPlanStep _fromJson(Map<String, Object?> json) {
    final id = json['project']! as String;
    final mode = json['mode'] as String?;
    final places = (json['places']! as Map).cast<String, Map>();
    return AssistantPlanStep(
      projectId: id,
      guard: json['guard']! as String,
      receipt: json['receipt']! as String,
      oldMode: mode == null ? null : ProjectMode.values.byName(mode),
      oldSections: [
        for (final s in (json['sections']! as List).cast<Map>())
          Section(
            id: s['id'] as String,
            title: s['title'] as String,
            projectId: id,
            sortOrder: s['order'] as int,
            oneAtATime: s['single'] as bool,
          ),
      ],
      newSections: List<String>.from(json['newSections']! as List),
      newActions: List<String>.from(json['newActions']! as List),
      oldPlaces: {
        for (final e in places.entries)
          e.key: (
            order: e.value['order'] as int,
            sectionId: e.value['section'] as String?,
          ),
      },
    );
  }
}

/// Items were captured into the Inbox.
final class AssistantCaptureStep extends AssistantUndoStep {
  const AssistantCaptureStep(this.itemHashes);

  /// A digest of each Item as captured, by id.
  final Map<String, String> itemHashes;

  @override
  Map<String, Object?> _json() => {'kind': 'capture', 'items': itemHashes};
}

int? _ms(DateTime? at) => at?.millisecondsSinceEpoch;

DateTime? _at(Object? ms) =>
    ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms as int);

/// A date without a time is logged as its day too, so an Undo after a change
/// of time zone puts back that day (ADR 0032): the day, false for a moment,
/// absent without a value and in steps logged before this.
Object? _day(DateTime? at, bool dateOnly) =>
    at == null ? null : (dateOnly ? isoDateOf(at) : false);

DateTime? _onDay(Object? day) => day is String ? localMidnightOf(day) : null;

bool? _isDate(Object? day) => switch (day) {
  String() => true,
  bool() => false,
  _ => null,
};
