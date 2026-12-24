import '../calendar_date.dart';
import 'enums.dart';

enum ProjectMode { parallel, sequential, phases }

class Project {
  const Project({
    required this.id,
    required this.title,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.outcome,
    this.areaId,
    this.dueAt,
    this.dueDateOnly,
    this.lastReviewedAt,
    this.sequential = false,
    this.phased = false,
    this.addedBy,
    this.defaultContextId,
  }) : assert(!phased || sequential);

  final String id;
  final String title;
  final String? outcome;
  final String? areaId;
  final ProjectStatus status;
  /// The due date, as a local [DateTime]; a date-only one is the local
  /// midnight of its day in every time zone (ADR 0032).
  final DateTime? dueAt;

  /// Whether [dueAt] is a date without a time, as stored; null for a value
  /// the app has just made. Read [dueIsDate] instead.
  final bool? dueDateOnly;

  /// Whether [dueAt] is a calendar date rather than a moment: the stored
  /// answer, or local midnight for a value the app makes (ADR 0032).
  bool get dueIsDate {
    final due = dueAt;
    if (due == null) return false;
    return dueDateOnly ?? isLocalMidnight(due);
  }

  final DateTime createdAt;
  final DateTime updatedAt;

  /// Last time this Project was marked reviewed in the Weekly Review.
  final DateTime? lastReviewedAt;

  /// Sequential projects offer only their first open step as a next action;
  /// later steps wait their turn (`domain/project_sequence.dart`). False =
  /// parallel: every next action is available at once.
  final bool sequential;

  /// A sequenced project whose sections run one after another.
  final bool phased;
  ProjectMode get mode => !sequential
      ? ProjectMode.parallel
      : phased
      ? ProjectMode.phases
      : ProjectMode.sequential;

  /// The AI assistant that created this Project, or null (ADR 0023 §7).
  final String? addedBy;

  /// The context a next action added to this Project gets when the person
  /// names none (ADR 0027). Copied when the action is created: changing it
  /// later leaves existing actions alone.
  final String? defaultContextId;

  Project copyWith({
    String? title,
    String? outcome,
    bool clearOutcome = false,
    String? areaId,
    bool clearArea = false,
    ProjectStatus? status,
    DateTime? dueAt,
    bool? dueDateOnly,
    bool clearDueAt = false,
    DateTime? updatedAt,
    DateTime? lastReviewedAt,
    bool? sequential,
    bool? phased,
    String? defaultContextId,
    bool clearDefaultContext = false,
  }) {
    return Project(
      id: id,
      title: title ?? this.title,
      outcome: clearOutcome ? null : (outcome ?? this.outcome),
      areaId: clearArea ? null : (areaId ?? this.areaId),
      status: status ?? this.status,
      dueAt: clearDueAt ? null : (dueAt ?? this.dueAt),
      dueDateOnly: dueAt != null || clearDueAt
          ? dueDateOnly
          : (dueDateOnly ?? this.dueDateOnly),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      sequential: sequential ?? this.sequential,
      phased: phased ?? (sequential == false ? false : this.phased),
      addedBy: addedBy,
      defaultContextId: clearDefaultContext
          ? null
          : (defaultContextId ?? this.defaultContextId),
    );
  }
}
