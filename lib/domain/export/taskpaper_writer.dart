import '../checklist_text.dart';
import '../entities/entities.dart';
import '../import/taskpaper_syntax.dart';
import '../project_sequence.dart';

/// What a shared Project carries (ADR 0017): its title, outcome, due date and
/// sequential flag, its Sections in order, and its open actions (Next,
/// Waiting For and Calendar Items) in the order the Project screen shows.
/// Completed actions are kept apart so the sender can leave them out.
///
/// Personal data never enters it: Area, Today focus, reminders, attachments,
/// priority, energy and Waiting For names. Someday, Reference and Inbox
/// Items in the Project stay home too, because the reader would turn them
/// into actions.
final class ProjectShare {
  ProjectShare._({
    required this.project,
    required this.sections,
    required this.open,
    required this.completed,
    required this.contextNames,
    required this.tagsByItem,
    required this.checklists,
  });

  /// Selects and orders what to share from one Project's Items ([items] and
  /// [completed] may be in any order and may include Items of other kinds).
  /// [contextNames] maps context ids to names; [tagsByItem] maps Item ids to
  /// their tags.
  factory ProjectShare.of({
    required Project project,
    required List<Section> sections,
    required List<Item> items,
    List<Item> completed = const [],
    Map<String, String> contextNames = const {},
    Map<String, List<Tag>> tagsByItem = const {},
    Map<String, Checklist> checklists = const {},
  }) {
    final open = [
      for (final item in items)
        if (item.projectId == project.id &&
            item.completedAt == null &&
            _shared.contains(item.status))
          item,
    ]..sort(compareProjectOrder);
    final done = [
      for (final item in completed)
        if (item.projectId == project.id && item.completedAt != null) item,
    ]..sort((a, b) => a.completedAt!.compareTo(b.completedAt!));
    return ProjectShare._(
      project: project,
      sections: [...sections.where((s) => s.projectId == project.id)]
        ..sort(compareSectionOrder),
      open: open,
      completed: done,
      contextNames: contextNames,
      tagsByItem: tagsByItem,
      checklists: checklists,
    );
  }

  static const _shared = {
    ItemStatus.nextAction,
    ItemStatus.waiting,
    ItemStatus.calendar,
  };

  final Project project;
  final List<Section> sections;
  final List<Item> open;
  final List<Item> completed;
  final Map<String, String> contextNames;
  final Map<String, List<Tag>> tagsByItem;

  /// Item id → its checklist (ADR 0037), shared along with the notes.
  final Map<String, Checklist> checklists;

  int get openActionCount => open.length;
  int get sectionCount => sections.length;
}

/// Writes [share] as TaskPaper text that `parseTaskPaper` reads back into
/// the same Project, Sections, actions, notes, dates, contexts, tags and
/// estimates (ADR 0017):
///
/// ```text
/// Move apartment: @parallel(false)
/// 	Before moving day:
/// 		- Book van @due(2027-01-10)
/// 	Admin:
/// 		- Cancel internet @phone
/// ```
///
/// Actions in no Section come first, as on the Project screen, because a
/// task written after a Section heading belongs to that Section. Completed
/// actions, when included, follow the open ones of their Section with
/// `@done`; the reader skips them. Pure: no clock, no I/O.
String writeTaskPaperProject(
  ProjectShare share, {
  bool includeNotes = true,
  bool includeCompleted = false,
}) {
  final out = StringBuffer();
  final p = share.project;
  out.writeln(
    [
      '${_heading(p.title)}:',
      if (p.sequential) '@parallel(false)',
      if (p.dueAt != null) '@due(${_date(p.dueAt!)})',
    ].join(' '),
  );
  if (includeNotes) _notes(out, p.outcome, depth: 1);

  final known = {for (final s in share.sections) s.id};
  String? sectionOf(Item i) => known.contains(i.sectionId) ? i.sectionId : null;
  void actions(String? sectionId, int depth) {
    for (final item in share.open) {
      if (sectionOf(item) == sectionId) {
        _task(out, share, item, depth: depth, includeNotes: includeNotes);
      }
    }
    if (!includeCompleted) return;
    for (final item in share.completed) {
      if (sectionOf(item) == sectionId) {
        _task(out, share, item, depth: depth, includeNotes: includeNotes);
      }
    }
  }

  actions(null, 1);
  for (final section in share.sections) {
    out.writeln('\t${_heading(section.title)}:');
    actions(section.id, 2);
  }
  return out.toString();
}

void _task(
  StringBuffer out,
  ProjectShare share,
  Item item, {
  required int depth,
  required bool includeNotes,
}) {
  final title = _oneLine(item.title);
  if (title.isEmpty) return;
  var body = escapeTaskPaperTitle(title);
  // A title such as "[x] Bank" or one starting with `\` stays literal.
  if (body.startsWith(r'\') || RegExp(r'^\[( |x|X)\]\s').hasMatch(body)) {
    body = '\\$body';
  }
  final context = share.contextNames[item.contextId]?.replaceFirst(
    RegExp(r'^@+\s*'),
    '',
  );
  final tags = [
    for (final t in [
      ...?share.tagsByItem[item.id],
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())))
      t.isPerson ? 'agenda: ${t.name}' : t.name,
  ];
  final params = [
    if (context != null && context.trim().isNotEmpty) _context(context.trim()),
    if (tags.isNotEmpty)
      '@tags(${tags.map((t) => escapeTaskPaperValue(t, list: true)).join(', ')})',
    if (item.deferUntil != null) '@defer(${_date(item.deferUntil!)})',
    if (item.dueAt != null) '@due(${_date(item.dueAt!)})',
    if (item.timeEstimateMinutes case final m? when m > 0)
      '@estimate(${_minutes(m)})',
    if (item.completedAt != null) '@done(${_day(item.completedAt!)})',
  ];
  out.writeln('${'\t' * depth}- ${[body, ...params].join(' ')}');
  if (!includeNotes) return;
  _notes(out, item.notes, depth: depth + 1);
  for (final line in share.checklists[item.id] ?? Checklist.empty) {
    _notes(
      out,
      sharedChecklistLine((title: line.title, done: line.done)),
      depth: depth + 1,
    );
  }
}

/// Note lines, one per non-blank line, escaped where they would read as a
/// task or a heading.
void _notes(StringBuffer out, String? notes, {required int depth}) {
  if (notes == null) return;
  for (final raw in notes.split(RegExp(r'\r\n|\r|\n'))) {
    var line = raw.trim();
    if (line.isEmpty) continue;
    if (line.startsWith(r'\') || taskPaperTaskPrefix.hasMatch(line)) {
      line = '\\$line';
    }
    // After a leading escape the reader ignores the task marker.
    final rest = line.startsWith(r'\') ? line.substring(1) : line;
    if (rest.endsWith(r'\') || isTaskPaperHeading(rest, literal: true)) {
      line = '$line\\';
    }
    out.writeln('${'\t' * depth}$line');
  }
}

/// A Project or Section title as a heading, before its colon.
String _heading(String title) {
  var text = escapeTaskPaperTitle(_oneLine(title));
  if (text.isEmpty) text = '-';
  if (text.startsWith(r'\') || taskPaperTaskPrefix.hasMatch(text)) {
    text = '\\$text';
  }
  return text;
}

const _reservedParams = {
  'due',
  'defer',
  'start',
  'done',
  'dropped',
  'cancelled',
  'tags',
  'context',
  'estimate',
  'repeat-rule',
  'repeat-method',
  'repeat-anchor-date',
  'repeat-schedule-type',
  'flagged',
  'priority',
  'parallel',
  'autodone',
  'planned',
  'hold',
  'on-hold',
  'status',
};

final _bareName = RegExp(r'^[\p{L}\p{N}_-]+$', unicode: true);

/// `@phone` when the name survives as a bare tag (the reader lowercases
/// parameter names), else `@context(Errands & shops)`.
String _context(String name) =>
    _bareName.hasMatch(name) &&
        name == name.toLowerCase() &&
        !_reservedParams.contains(name)
    ? '@$name'
    : '@context(${escapeTaskPaperValue(name)})';

String _oneLine(String text) => text.replaceAll(RegExp(r'\s+'), ' ').trim();

String _two(int n) => n.toString().padLeft(2, '0');

String _day(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${_two(d.month)}-${_two(d.day)}';

/// `2027-01-10`, or `2027-01-10 17:30` when the time is not midnight; the
/// reader treats a date without a time as date-only.
String _date(DateTime d) => d.hour == 0 && d.minute == 0
    ? _day(d)
    : '${_day(d)} ${_two(d.hour)}:${_two(d.minute)}';

/// `45m`, `2h`, `1h30m`.
String _minutes(int m) {
  final h = m ~/ 60;
  final rest = m % 60;
  if (h == 0) return '${rest}m';
  return rest == 0 ? '${h}h' : '${h}h${rest}m';
}
