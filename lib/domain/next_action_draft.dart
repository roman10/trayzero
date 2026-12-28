import 'capture_lines.dart';
import 'entities/entities.dart';
import 'quick_capture_parser.dart';

/// What a next action typed into a project's row means: its [title] and the
/// context an `@context` in the text named, if any.
typedef NextActionDraft = ({String title, String? contextId});

/// Reads [text] with the quick-capture parser's context matching (ADR 0007)
/// and nothing else. Dates, `#project` and `+tag` stay in the title: the row
/// has nowhere to show them, so recognizing them would drop them silently.
NextActionDraft parseNextActionDraft(
  String text, {
  required DateTime now,
  required List<GtdContext> contexts,
}) {
  CaptureDraftParse parse(Set<String> ignored) => parseCaptureDraft(
    text,
    now: now,
    contexts: contexts,
    dateLanguage: null,
    ignored: ignored,
  );
  var parsed = parse(const {});
  // A `+word` is a tag even when no tag exists yet; keep those as text.
  final ignored = {
    for (final token in parsed.tokens)
      if (token.kind != CaptureTokenKind.context) token.key,
  };
  if (ignored.isNotEmpty) parsed = parse(ignored);
  if (parsed.lines.isEmpty) return (title: '', contextId: null);
  // The field is one line; a pasted break only joins lines, never splits.
  if (parsed.lines.length > 1) {
    return (
      title: captureLines(text).map((l) => l.text.trim()).join(' '),
      contextId: null,
    );
  }
  final line = parsed.lines.single;
  return (title: line.title.trim(), contextId: line.contextId);
}
