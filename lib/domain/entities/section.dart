/// A named group of one Project's actions, such as "Shelves" in a room
/// project (ADR 0015). Unrelated to Reference sections, which file
/// reference material.
///
/// In a parallel Project a section only groups; in a sequential Project each
/// section is its own sequence (`domain/project_sequence.dart`).
class Section {
  const Section({
    required this.id,
    required this.projectId,
    required this.title,
    this.sortOrder = 0,
    this.oneAtATime = false,
  });

  final String id;
  final String projectId;
  final String title;

  /// Position among the Project's sections, ascending.
  final int sortOrder;

  /// Used only in Phases mode.
  final bool oneAtATime;

  Section copyWith({String? title, int? sortOrder, bool? oneAtATime}) =>
      Section(
        id: id,
        projectId: projectId,
        title: title ?? this.title,
        sortOrder: sortOrder ?? this.sortOrder,
        oneAtATime: oneAtATime ?? this.oneAtATime,
      );
}

/// The display order of one Project's [sections]: manual order, then id so
/// two sections never tie.
int compareSectionOrder(Section a, Section b) {
  final order = a.sortOrder.compareTo(b.sortOrder);
  return order != 0 ? order : a.id.compareTo(b.id);
}
