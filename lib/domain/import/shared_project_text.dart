import '../share/share_link.dart';
import 'import_plan.dart';
import 'taskpaper_parser.dart';
import 'taskpaper_syntax.dart';

/// Text shared into the app that [sharedProjectText] recognized: the
/// [original] as received (kept for "Add as 1 Inbox item") and the cleaned
/// [text] the import preview reads.
typedef SharedProjectImport = ({String original, String text});

/// Longer shared text is not checked (it stays one Inbox item), so a huge
/// paste never stalls the share listener.
const maxSharedProjectLength = 200000;

/// Recognizes a Project shared as TaskPaper text (ADR 0017) among text
/// shared into Trayzero, and returns that text cleaned up for the importer;
/// null for anything else, which keeps becoming one Inbox item.
///
/// The check is strict, so a note such as "Shopping: milk" or a plain list
/// never changes behaviour: some `Name:` line must be followed by more deeply
/// indented lines that include at least one task (`- `, `* `, `• `, `– `),
/// and the TaskPaper reader must find a Project with at least one action.
///
/// Chat apps mangle text on the way, so before checking it this:
/// - unifies line endings and turns no-break and other wide spaces in
///   indentation into plain spaces (tabs may already be spaces; the reader
///   works out the indent unit);
/// - drops lines before the first such heading ("Forwarded", a comment the
///   sender typed above it);
/// - collapses text that arrives twice ("A\n\nA"), as an iOS share sheet
///   may send both the typed text and its attachment.
String? sharedProjectText(String raw, {required DateTime now}) {
  if (raw.length > maxSharedProjectLength) return null;
  // A message shared from Trayzero carries an "Open in Trayzero" link
  // (ADR 0018) with the exact list; it survives chat apps that strip
  // indentation, so it wins over the visible text.
  for (final match in _shareLinkInText.allMatches(raw)) {
    final fromLink = decodeShareLink(Uri.parse(match.group(0)!));
    if (fromLink != null) {
      final checked = sharedProjectText(fromLink, now: now);
      if (checked != null) return checked;
    }
  }
  var lines = raw
      .replaceAll(_shareLinkLine, '')
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .split('\n')
      .map(_cleanLine)
      .toList();
  final start = _firstProjectHeading(lines);
  if (start == null) return null;
  lines = _withoutRepeat(lines.sublist(start));
  final text = '${lines.join('\n').trimRight()}\n';
  try {
    final plan = parseTaskPaper(
      text,
      source: ImportSourceApp.plainText,
      now: now,
    );
    final hasAction =
        plan.projects.isNotEmpty && plan.items.any((i) => i.project != null);
    return hasAction ? text : null;
  } on ImportFormatException {
    return null;
  }
}

final _lead = RegExp(r'^[\t ]*');

/// An "Open in Trayzero" link anywhere in shared text.
final _shareLinkInText = RegExp(
  r'(?:https://(?:www\.)?trayzero\.app/s|cleartray://share)#v1\.[A-Za-z0-9_-]+',
);

/// A whole line that carries a share link (with its label), so the link
/// never becomes a note or a task of its own.
final _shareLinkLine = RegExp(
  r'^.*(?:https://(?:www\.)?trayzero\.app/s|cleartray://share)#v1\.[A-Za-z0-9_-]+.*$',
  multiLine: true,
);

/// Leading tabs, space separators (no-break, figure, ideographic…) and
/// invisible format marks (zero-width space, BOM).
final _wideLead = RegExp(r'^[\t\p{Zs}\p{Cf}]*', unicode: true);
final _space = RegExp(r'\p{Zs}', unicode: true);
final _format = RegExp(r'\p{Cf}', unicode: true);

/// Plain spaces in the indentation, no invisible marks before the text, no
/// trailing blanks.
String _cleanLine(String line) {
  final trimmed = line.trimRight();
  final indent = _wideLead.firstMatch(trimmed)!.group(0)!;
  return indent.replaceAll(_format, '').replaceAll(_space, ' ') +
      trimmed.substring(indent.length);
}

/// Indent width with a tab counted as four spaces; only compared within
/// one text.
int _indent(String line) =>
    _lead.firstMatch(line)!.group(0)!.replaceAll('\t', '    ').length;

int? _firstProjectHeading(List<String> lines) {
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i].trim();
    if (line.isEmpty || !isTaskPaperHeading(line)) continue;
    final depth = _indent(lines[i]);
    var children = 0;
    var hasTask = false;
    for (var j = i + 1; j < lines.length; j++) {
      if (lines[j].trim().isEmpty) continue;
      if (_indent(lines[j]) <= depth) break;
      children++;
      if (taskPaperTaskPrefix.hasMatch(lines[j].trim())) hasTask = true;
    }
    if (children > 0 && hasTask) return i;
  }
  return null;
}

/// The first half of [lines] when the second half, after a blank line,
/// repeats it exactly.
List<String> _withoutRepeat(List<String> lines) {
  final text = lines.join('\n').trim();
  final half = text.indexOf('\n\n${lines.first}');
  if (half <= 0) return lines;
  final first = text.substring(0, half).trimRight();
  final second = text.substring(half).trim();
  return first == second ? first.split('\n') : lines;
}
