import 'enums.dart';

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
    this.lastReviewedAt,
    this.sequential = false,
    this.addedBy,
  });

  final String id;
  final String title;
  final String? outcome;
  final String? areaId;
  final ProjectStatus status;
  final DateTime? dueAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Last time this Project was marked reviewed in the Weekly Review.
  final DateTime? lastReviewedAt;

  /// Sequential projects offer only their first open step as a next action;
  /// later steps wait their turn (`domain/project_sequence.dart`). False =
  /// parallel: every next action is available at once.
  final bool sequential;

  /// The AI assistant that created this Project, or null (ADR 0023 §7).
  final String? addedBy;

  Project copyWith({
    String? title,
    String? outcome,
    bool clearOutcome = false,
    String? areaId,
    bool clearArea = false,
    ProjectStatus? status,
    DateTime? dueAt,
    bool clearDueAt = false,
    DateTime? updatedAt,
    DateTime? lastReviewedAt,
    bool? sequential,
  }) {
    return Project(
      id: id,
      title: title ?? this.title,
      outcome: clearOutcome ? null : (outcome ?? this.outcome),
      areaId: clearArea ? null : (areaId ?? this.areaId),
      status: status ?? this.status,
      dueAt: clearDueAt ? null : (dueAt ?? this.dueAt),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      sequential: sequential ?? this.sequential,
      addedBy: addedBy,
    );
  }
}
