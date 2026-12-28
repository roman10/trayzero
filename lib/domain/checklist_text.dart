/// Checklists as plain text (ADR 0037): lines pasted into one, and the
/// `[ ]` / `[x]` lines that notes held before Items had checklists.
library;

/// A checklist line before it is saved.
typedef ChecklistLine = ({String title, bool done});

/// `[ ] Dentist`, `- [x] Dentist`. The box is required, so prose and ordinary
/// bulleted notes never count.
final _boxed = RegExp(r'^\s*(?:[-*•+–]\s+)?\[( |x|X)\]\s+(\S.*)$');
final _glyph = RegExp(r'^\s*([☐☑✓✔])\s*(\S.*)$');
final _bullet = RegExp(r'^\s*[-*•+–]\s+(\S.*)$');
final _number = RegExp(r'^\s*\d{1,3}[.)]\s+(\S.*)$');
final _newline = RegExp(r'\r\n|\r|\n');

/// A title on one line, without surrounding or repeated spaces.
String cleanChecklistTitle(String title) =>
    title.replaceAll(RegExp(r'\s+'), ' ').trim();

/// The `[ ]` and `[x]` lines of [notes] and the text without them, or no
/// lines and [notes] unchanged.
({List<ChecklistLine> lines, String? rest}) splitChecklistNotes(String? notes) {
  if (notes == null) return (lines: const [], rest: null);
  final lines = <ChecklistLine>[];
  final kept = <String>[];
  for (final line in notes.split(_newline)) {
    final match = _boxed.firstMatch(line);
    if (match == null) {
      kept.add(line);
    } else {
      lines.add((title: cleanChecklistTitle(match[2]!), done: match[1] != ' '));
    }
  }
  if (lines.isEmpty) return (lines: const [], rest: notes);
  // The lines taken out can leave a hole of blank lines behind.
  final rest = kept.join('\n').replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
  return (lines: lines, rest: rest.isEmpty ? null : rest);
}

/// [text] as checklist lines, one per non-blank line, without list markers.
/// Numbers are a marker only when every line has one: "12. December" alone
/// is a title.
List<ChecklistLine> parseChecklistLines(String text) {
  final raw = [
    for (final line in text.split(_newline))
      if (line.trim().isNotEmpty) line,
  ];
  final numbered = raw.length > 1 && raw.every(_number.hasMatch);
  return [
    for (final line in raw)
      if (_boxed.firstMatch(line) case final m?)
        (title: cleanChecklistTitle(m[2]!), done: m[1] != ' ')
      else if (_glyph.firstMatch(line) case final m?)
        (title: cleanChecklistTitle(m[2]!), done: m[1] != '☐')
      else
        (
          title: cleanChecklistTitle(
            (numbered ? _number : _bullet).firstMatch(line)?[1] ?? line,
          ),
          done: false,
        ),
  ];
}

/// How a shared Project writes [line] under its action (ADR 0017): a note
/// line, so a Trayzero without checklists still shows it.
String sharedChecklistLine(ChecklistLine line) =>
    '${line.done ? '☑' : '☐'} ${line.title}';

final _shared = RegExp(r'^([☐☑])\s+(\S.*)$');

/// Undoes [sharedChecklistLine] in the note lines of a shared action.
({List<ChecklistLine> lines, List<String> rest}) splitSharedChecklist(
  List<String> notes,
) {
  final lines = <ChecklistLine>[];
  final rest = <String>[];
  for (final note in notes) {
    if (_shared.firstMatch(note) case final m?) {
      lines.add((title: cleanChecklistTitle(m[2]!), done: m[1] == '☑'));
    } else {
      rest.add(note);
    }
  }
  return (lines: lines, rest: rest);
}
