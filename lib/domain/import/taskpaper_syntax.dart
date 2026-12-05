/// TaskPaper line syntax shared by the reader (`taskpaper_parser.dart`) and
/// the writer (`domain/export/taskpaper_writer.dart`), so text Trayzero
/// writes always reads back the same (ADR 0017).
///
/// TaskPaper has no escape syntax of its own. Trayzero adds three, used only
/// where plain text would be misread, so ordinary lists never show them:
///
/// - A line starting with `\` is literal: it is never a task, whatever
///   follows (`\- not a task`). Writers put it before a note line that looks
///   like a task, and before a heading whose title does.
/// - A note line ending with `\` is never a heading (`Packing list:\`).
/// - `\@word` inside a title is the text `@word`, not a tag.
///
/// A parameter value may escape `)` and `,` with `\`: `@context(a \) b)`.
library;

/// A task line's marker: `- `, `* `, `• `, `+ `, `– `, with an optional
/// checkbox, or a lone checkbox glyph.
final taskPaperTaskPrefix = RegExp(
  r'^(?:[-*•+–]\s+(?:\[( |x|X)\]\s+)?|\[( |x|X)\]\s+|([☐☑✓✔])\s*)',
);

/// A `@name` or `@name(value)` parameter. The value may contain escaped
/// characters (`\)`).
final taskPaperParam = RegExp(
  r'(?<=^|\s)@([\p{L}\p{N}_-]+)(?:\(((?:[^)\\]|\\.)*)\))?',
  unicode: true,
);

/// Whether [line] (trimmed) reads as a `Name:` heading, ignoring a task
/// marker when [literal] (the line was escaped with a leading `\`).
bool isTaskPaperHeading(String line, {bool literal = false}) {
  if (!literal && taskPaperTaskPrefix.hasMatch(line)) return false;
  final bare = line.replaceAll(taskPaperParam, '').trim();
  return bare.endsWith(':') && bare.length > 1;
}

final _titleAt = RegExp(r'(?<=^|\s)(\\*)@(?=[\p{L}\p{N}_-])', unicode: true);
final _escapedTitleAt = RegExp(
  r'(?<=^|\s)\\(\\*)@(?=[\p{L}\p{N}_-])',
  unicode: true,
);

/// [title] with every `@word` that would read as a parameter escaped.
String escapeTaskPaperTitle(String title) =>
    title.replaceAllMapped(_titleAt, (m) => '\\${m[1]}@');

/// Undoes [escapeTaskPaperTitle].
String unescapeTaskPaperTitle(String title) =>
    title.replaceAllMapped(_escapedTitleAt, (m) => '${m[1]}@');

/// A parameter value with `\`, `)` and, for lists, `,` escaped.
String escapeTaskPaperValue(String value, {bool list = false}) {
  final escaped = value.replaceAll(r'\', r'\\').replaceAll(')', r'\)');
  return list ? escaped.replaceAll(',', r'\,') : escaped;
}

/// Undoes [escapeTaskPaperValue] for one value.
String unescapeTaskPaperValue(String value) =>
    value.replaceAllMapped(RegExp(r'\\(.)'), (m) => m[1]!);

/// Splits a list value (`@tags(a, b\, c)`) at unescaped commas, unescaped
/// and trimmed, blanks dropped.
List<String> splitTaskPaperList(String value) {
  final parts = <String>[];
  final current = StringBuffer();
  for (var i = 0; i < value.length; i++) {
    final c = value[i];
    if (c == r'\' && i + 1 < value.length) {
      current.write(value[++i]);
    } else if (c == ',') {
      parts.add(current.toString());
      current.clear();
    } else {
      current.write(c);
    }
  }
  parts.add(current.toString());
  return [
    for (final p in parts)
      if (p.trim().isNotEmpty) p.trim(),
  ];
}
