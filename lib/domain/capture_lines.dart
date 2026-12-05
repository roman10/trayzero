import 'entities/entities.dart';
import 'quick_capture_parser.dart';

/// Brain dumps: one capture draft can hold several Inbox Items, one per line.
/// Pure Dart, no I/O.
///
/// Only line breaks split a draft. Commas never split on their own, because
/// real tasks contain them ("Buy milk, eggs, bread"); [commaSplitCount] and
/// [splitAtCommas] back an explicit, user-chosen split instead.

final _lineBreak = RegExp(r'\r\n|\r|\n');

/// A non-blank line of a draft: its raw [text] and where it starts in the
/// whole draft, so recognized spans can be highlighted in place.
typedef CaptureLine = ({String text, int start});

/// The draft's non-blank lines, in order. Blank and whitespace-only lines are
/// dropped; each remaining line becomes one Item.
List<CaptureLine> captureLines(String input) {
  final lines = <CaptureLine>[];
  var start = 0;
  for (final match in _lineBreak.allMatches(input)) {
    _addLine(lines, input.substring(start, match.start), start);
    start = match.end;
  }
  _addLine(lines, input.substring(start), start);
  return lines;
}

void _addLine(List<CaptureLine> lines, String text, int start) {
  if (text.trim().isNotEmpty) lines.add((text: text, start: start));
}

/// The number of Items a comma split of [input] would make, or 0 when it is
/// not worth offering: the draft already has several lines, or fewer than two
/// non-empty parts remain after trimming.
int commaSplitCount(String input) {
  final lines = captureLines(input);
  if (lines.length != 1) return 0;
  final parts = _commaParts(lines.single.text);
  return parts.length >= 2 ? parts.length : 0;
}

/// [input] with each comma-separated part on its own line, trimmed and
/// without empty parts.
String splitAtCommas(String input) => [
  for (final line in captureLines(input)) ..._commaParts(line.text),
].join('\n');

List<String> _commaParts(String text) => [
  for (final part in text.split(','))
    if (part.trim().isNotEmpty) part.trim(),
];

/// "Keep as one": the draft's lines joined into a single line. Lines are
/// separated by ", " (the inverse of [splitAtCommas]), or by a space when
/// a line already ends in punctuation, so sentences read naturally.
String joinCaptureLines(String input) {
  final buffer = StringBuffer();
  String? previous;
  for (final line in captureLines(input)) {
    final text = line.text.trim();
    if (previous != null) {
      buffer.write(_endsInPunctuation.hasMatch(previous) ? ' ' : ', ');
    }
    buffer.write(text);
    previous = text;
  }
  return buffer.toString();
}

final _endsInPunctuation = RegExp(r'[.,;:!?…]$');

/// The quick-capture parse (ADR 0007) of every line of a draft.
class CaptureDraftParse {
  const CaptureDraftParse({
    required this.lines,
    required this.tokens,
    this.projectPrompt,
  });

  /// One parse per non-blank line: each becomes one Item.
  final List<QuickCaptureParse> lines;

  /// Every line's recognized spans, offset to positions in the whole draft.
  final List<CaptureToken> tokens;

  /// The first ambiguous project mention in any line.
  final ({String source, List<Project> choices})? projectPrompt;

  /// Each distinct recognition once, by [CaptureToken.key]: "Keep as text"
  /// and project choices apply to every line with the same words.
  List<CaptureToken> get distinctTokens {
    final seen = <String>{};
    return [
      for (final t in tokens)
        if (seen.add(t.key)) t,
    ];
  }
}

/// Parses each line of [input] on its own, so a sigil or date on one line
/// never applies to another and a `#Project name` never spans lines.
///
/// [selectedProjects] maps an ambiguous project mention's source text to the
/// chosen project's id, for every line that mentions it.
CaptureDraftParse parseCaptureDraft(
  String input, {
  required DateTime now,
  List<GtdContext> contexts = const [],
  List<Project> projects = const [],
  List<Tag> tags = const [],
  bool parseDates = true,
  Set<String> ignored = const {},
  Map<String, String> selectedProjects = const {},
}) {
  final lines = <QuickCaptureParse>[];
  final tokens = <CaptureToken>[];
  ({String source, List<Project> choices})? prompt;
  for (final line in captureLines(input)) {
    // The longest mention wins, so "#Plan" never shadows "#Planning".
    MapEntry<String, String>? selected;
    for (final e in selectedProjects.entries) {
      if (line.text.contains(e.key) &&
          (selected == null || e.key.length > selected.key.length)) {
        selected = e;
      }
    }
    final parse = parseQuickCapture(
      line.text,
      now: now,
      contexts: contexts,
      projects: projects,
      tags: tags,
      parseDates: parseDates,
      ignored: ignored,
      selectedProject: selected == null
          ? null
          : (source: selected.key, id: selected.value),
    );
    lines.add(parse);
    tokens.addAll(parse.tokens.map((t) => _shift(t, line.start)));
    prompt ??= parse.projectPrompt;
  }
  return CaptureDraftParse(
    lines: List.unmodifiable(lines),
    tokens: List.unmodifiable(tokens),
    projectPrompt: prompt,
  );
}

CaptureToken _shift(CaptureToken t, int offset) => offset == 0
    ? t
    : CaptureToken(
        kind: t.kind,
        start: t.start + offset,
        end: t.end + offset,
        source: t.source,
        date: t.date,
        isDue: t.isDue,
        contextId: t.contextId,
        projectId: t.projectId,
        tagId: t.tagId,
        tagName: t.tagName,
      );
