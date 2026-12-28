import 'entities/entities.dart';
import 'tags.dart';

part 'quick_capture_spanish.dart';
part 'quick_capture_times.dart';

/// The languages whose date phrases quick capture recognizes.
enum CaptureDateLanguage {
  english,
  spanish;

  /// The language whose date phrases an app in [localeName] recognizes, or
  /// null where dates stay text.
  static CaptureDateLanguage? ofLocale(String localeName) =>
      switch (localeName.split(RegExp('[-_]')).first) {
        'en' => english,
        'es' => spanish,
        _ => null,
      };
}

/// Natural-language quick capture (ADR 0007). Pure Dart, no I/O.
///
/// Recognizes, at most one of each kind except tags (the first wins):
/// - `@word` — an existing [GtdContext] (case-insensitive, exact name or a
///   unique prefix; the name's own leading `@` is ignored);
/// - `#Project name` — the longest complete active project name, or
///   `#word` as a shortcut for an existing active [Project] (case-, space- and
///   punctuation-insensitive: exact, else a unique prefix of 2+ characters,
///   else a unique word start of 3+ characters, e.g. `#garage`);
/// - `+word` — tags (ADR 0010), any number: an existing [Tag] whose name
///   matches ignoring case, spaces, and punctuation (`+big-rocks` → "Big
///   Rocks"), else a new tag named `word`. No prefix matching, because an
///   unknown word creates a tag. The word must start with a letter and the
///   `+` must not follow a word character or sigil, so `C++` and `+1` stay
///   text;
/// - a date phrase in the [CaptureDateLanguage] asked for. Spanish phrases
///   are listed in `quick_capture_spanish.dart`; English ones are `today`,
///   `tonight`, `tomorrow`/`tmrw`/`tmr`, weekday names and their common
///   abbreviations (optionally `this` / `next`), `next week`, `next month`,
///   `(this) weekend`, `in N days|weeks|months`, `Oct 28` / `28 October`
///   (optional year), and ISO `2026-10-28`. An optional leading `on` is
///   consumed. Abbreviations that are also ordinary words or names (`mon`,
///   `wed`, `thu`, `sat`, `sun`) count only after `due`, `by`, `this`, or
///   `next`, so "sat down", "sun hat", "put on sun cream", or "call Thu" stay
///   text. A clear time right beside the date is part of it ("Monday at 9am",
///   "a las 10 mañana"); see `quick_capture_times.dart`.
///
/// A date is a **start (defer) date** by default — GTD's "not before". A
/// leading `due` / `by` (`para` / `vence` / `antes de` in Spanish) or a
/// trailing `!` makes it a **due date**.
///
/// Recognized spans are removed from [QuickCaptureParse.title]. Tokens whose
/// [CaptureToken.key] is in `ignored` stay as text. If removal would leave
/// an empty title nothing is recognized, so a capture is never blanked.
enum CaptureTokenKind { date, context, project, tag }

class CaptureToken {
  const CaptureToken({
    required this.kind,
    required this.start,
    required this.end,
    required this.source,
    this.date,
    this.hasTime = false,
    this.dayKey,
    this.isDue = false,
    this.contextId,
    this.projectId,
    this.tagId,
    this.tagName,
  });

  final CaptureTokenKind kind;

  /// Span of the recognized text in the input, `[start, end)`.
  final int start;
  final int end;
  final String source;

  /// Set for [CaptureTokenKind.date]: a day, as its local start, or a moment
  /// when it [hasTime] (ADR 0032). A typed 12am is a moment.
  final DateTime? date;
  final bool hasTime;

  /// The [key] the date has without its time, when it [hasTime].
  final String? dayKey;
  final bool isDue;
  final String? contextId;
  final String? projectId;

  /// For [CaptureTokenKind.tag]: the existing tag's id (null for a new tag)
  /// and the name to attach — the existing spelling, or the typed word.
  final String? tagId;
  final String? tagName;

  /// Stable identity for "keep as text": the same words stay unrecognized
  /// while the user keeps typing around them.
  String get key => '${kind.name}:${source.toLowerCase()}';

  /// Whether the user kept these words as text. That also holds for a date
  /// kept so before its time was typed, in full or in part ("el lunes a las
  /// 9", then ":30").
  bool _isIgnored(Set<String> ignored) =>
      ignored.contains(key) ||
      (hasTime &&
          (ignored.contains(dayKey) ||
              ignored.any(
                (k) => key.startsWith(k) && !_wordChar.hasMatch(key[k.length]),
              )));

  /// This token in a text where its own starts at [offset].
  CaptureToken shifted(int offset) => offset == 0
      ? this
      : CaptureToken(
          kind: kind,
          start: start + offset,
          end: end + offset,
          source: source,
          date: date,
          hasTime: hasTime,
          dayKey: dayKey,
          isDue: isDue,
          contextId: contextId,
          projectId: projectId,
          tagId: tagId,
          tagName: tagName,
        );
}

class QuickCaptureParse {
  const QuickCaptureParse({
    required this.title,
    this.tokens = const [],
    this.projectPrompt,
  });

  /// Ambiguous project mention, left in the title until explicitly resolved.
  final ({String source, List<Project> choices})? projectPrompt;

  /// The title with recognized spans removed and whitespace collapsed.
  final String title;

  /// Recognized tokens, in input order.
  final List<CaptureToken> tokens;

  CaptureToken? _of(CaptureTokenKind kind) {
    for (final t in tokens) {
      if (t.kind == kind) return t;
    }
    return null;
  }

  CaptureToken? get dateToken => _of(CaptureTokenKind.date);
  DateTime? get deferUntil =>
      dateToken?.isDue == false ? dateToken!.date : null;
  DateTime? get dueAt => dateToken?.isDue == true ? dateToken!.date : null;

  /// Whether [deferUntil] or [dueAt] is a moment rather than a day.
  bool get hasTime => dateToken?.hasTime ?? false;
  String? get contextId => _of(CaptureTokenKind.context)?.contextId;
  String? get projectId => _of(CaptureTokenKind.project)?.projectId;

  /// Names of the tags to attach, in input order without repeats.
  List<String> get tagNames => [
    for (final t in tokens)
      if (t.kind == CaptureTokenKind.tag) t.tagName!,
  ];
}

QuickCaptureParse parseQuickCapture(
  String input, {
  required DateTime now,
  List<GtdContext> contexts = const [],
  List<Project> projects = const [],
  List<Tag> tags = const [],
  CaptureDateLanguage? dateLanguage = CaptureDateLanguage.english,
  Set<String> ignored = const {},
  ({String source, String id})? selectedProject,
}) {
  final accepted = <CaptureToken>[];
  final blocked = <(int, int)>[];
  bool overlaps(int s, int e) => blocked.any((b) => s < b.$2 && b.$1 < e);

  void pick(Iterable<CaptureToken> candidates) {
    for (final c in candidates) {
      if (overlaps(c.start, c.end)) continue;
      blocked.add((c.start, c.end));
      if (c._isIgnored(ignored)) continue;
      accepted.add(c);
      return;
    }
  }

  ({String source, List<Project> choices})? prompt;
  for (final match in _projectSigil.allMatches(input)) {
    final (end, choices) = _projectMention(input, match, projects);
    final source = input.substring(match.start, end);
    if (choices.isEmpty) continue;
    final selected = selectedProject?.source == source
        ? choices.where((p) => p.id == selectedProject?.id).firstOrNull
        : null;
    final token = CaptureToken(
      kind: CaptureTokenKind.project,
      start: match.start,
      end: end,
      source: source,
      projectId:
          selected?.id ?? (choices.length == 1 ? choices.first.id : null),
    );
    if (overlaps(token.start, token.end)) continue;
    blocked.add((token.start, token.end));
    if (ignored.contains(token.key)) continue;
    if (token.projectId == null) {
      prompt ??= (source: source, choices: choices);
      continue;
    }
    accepted.add(token);
    prompt = null;
    break;
  }
  pick(_contextTokens(input, contexts));
  // Tags are not one-of-a-kind: keep every non-overlapping `+word`, once
  // per tag.
  final seenTags = <String>{};
  for (final t in _tagTokens(input, tags)) {
    if (overlaps(t.start, t.end)) continue;
    blocked.add((t.start, t.end));
    if (ignored.contains(t.key) || !seenTags.add(tagKey(t.tagName!))) continue;
    accepted.add(t);
  }
  if (dateLanguage != null) {
    final (dates, times) = switch (dateLanguage) {
      CaptureDateLanguage.english => (_compiled, _englishTimes),
      CaptureDateLanguage.spanish => (_spanishCompiled, _spanishTimes),
    };
    pick(_withTimes(input, _dateTokens(input, now, dates), times));
  }

  if (accepted.isEmpty) {
    final title = input.trim();
    return QuickCaptureParse(
      title: title,
      projectPrompt: prompt?.source == title ? null : prompt,
    );
  }
  accepted.sort((a, b) => a.start.compareTo(b.start));
  final buffer = StringBuffer();
  var cursor = 0;
  for (final t in accepted) {
    buffer
      ..write(input.substring(cursor, t.start))
      ..write(' ');
    cursor = t.end;
  }
  buffer.write(input.substring(cursor));
  final title = buffer
      .toString()
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAllMapped(RegExp(r'\s+([,.;:!?])'), (m) => m.group(1)!)
      .replaceAll(RegExp(r'^[\s,;:]+|[\s,;:]+$'), '');
  if (title.isEmpty) return QuickCaptureParse(title: input.trim());
  return QuickCaptureParse(
    title: title,
    tokens: List.unmodifiable(accepted),
    projectPrompt: prompt,
  );
}

// ---- Sigils -----------------------------------------------------------------

const _wordChars = r'\p{L}\p{N}_';
final _wordChar = RegExp('[$_wordChars]', unicode: true);

Iterable<CaptureToken> _contextTokens(
  String input,
  List<GtdContext> contexts,
) sync* {
  for (final m in _sigilPattern('@').allMatches(input)) {
    final context = _uniqueMatch(
      m.group(1)!,
      contexts,
      (c) => _normalizeName(c.name),
      minPrefix: 1,
    );
    if (context == null) continue;
    yield CaptureToken(
      kind: CaptureTokenKind.context,
      start: m.start,
      end: m.end,
      source: m.group(0)!,
      contextId: context.id,
    );
  }
}

RegExp _sigilPattern(String sigil) => RegExp(
  '(?<![$_wordChars@#])${RegExp.escape(sigil)}([$_wordChars\\-]+)',
  unicode: true,
);

// The shortcut word may be empty for a literal title such as "#🌱 Garden".
final _projectSigil = RegExp(
  '(?<![$_wordChars@#])#(?=\\S)([$_wordChars\\-]*)',
  unicode: true,
);

/// Prefer the longest literal title at the sigil before resolving a shortcut.
(int, List<Project>) _projectMention(
  String input,
  RegExpMatch sigil,
  List<Project> projects,
) {
  final word = sigil.group(1)!;
  if (sigil.end == input.length) {
    return (sigil.end, _projectMatches(word, projects));
  }
  final prefix = word.isEmpty ? input[sigil.end] : word.toLowerCase();
  var end = sigil.end;
  final choices = <Project>[];
  for (final project in projects) {
    final title = project.title.trim();
    if (project.status != ProjectStatus.active ||
        title.length <= word.length ||
        !title.toLowerCase().startsWith(prefix)) {
      continue;
    }
    final pattern = title.split(RegExp(r'\s+')).map(RegExp.escape).join(r'\s+');
    final match = RegExp(
      '$pattern(?![$_wordChars-])',
      caseSensitive: false,
      unicode: true,
    ).matchAsPrefix(input, sigil.start + 1);
    if (match == null || match.end < end) continue;
    if (match.end > end) choices.clear();
    end = match.end;
    choices.add(project);
  }
  if (choices.isNotEmpty) return (end, choices);
  return (sigil.end, _projectMatches(word, projects));
}

List<Project> _projectMatches(String word, List<Project> projects) {
  final needle = _normalizeName(word);
  if (needle.isEmpty) return const [];
  final active = projects.where((p) => p.status == ProjectStatus.active);
  final exact = active.where((p) => _normalizeName(p.title) == needle).toList();
  if (exact.isNotEmpty || needle.length < 2) return exact;
  final prefixes = active
      .where((p) => _normalizeName(p.title).startsWith(needle))
      .toList();
  if (prefixes.isNotEmpty || needle.length < 3) return prefixes;
  return active
      .where(
        (p) => p.title
            .split(RegExp(r'\s+'))
            .any((part) => _normalizeName(part).startsWith(needle)),
      )
      .toList();
}

/// `+word`: the word starts with a letter and may hold inner hyphens but not
/// end with one.
final _tagPattern = RegExp(
  '(?<![$_wordChars@#+])\\+(\\p{L}(?:[$_wordChars\\-]*[$_wordChars])?)',
  unicode: true,
);

Iterable<CaptureToken> _tagTokens(String input, List<Tag> tags) sync* {
  for (final m in _tagPattern.allMatches(input)) {
    final word = m.group(1)!;
    final needle = _normalizeName(word);
    final existing = _single(tags.where((t) => _normalizeName(t.name) == needle));
    final name = existing?.name ?? cleanTagName(word);
    if (name == null) continue;
    yield CaptureToken(
      kind: CaptureTokenKind.tag,
      start: m.start,
      end: m.end,
      source: m.group(0)!,
      tagId: existing?.id,
      tagName: name,
    );
  }
}

String _normalizeName(String name) => name
    .toLowerCase()
    .replaceAll(RegExp('[^$_wordChars]|_', unicode: true), '');

/// Exact normalized match wins; otherwise the single entity whose name
/// starts with [word]. Ambiguity recognizes nothing rather than guessing.
T? _uniqueMatch<T>(
  String word,
  Iterable<T> entities,
  String Function(T) name, {
  required int minPrefix,
}) {
  final needle = _normalizeName(word);
  if (needle.isEmpty) return null;
  T? prefixMatch;
  var prefixCount = 0;
  for (final e in entities) {
    final n = name(e);
    if (n == needle) return e;
    if (needle.length >= minPrefix && n.startsWith(needle)) {
      prefixMatch = e;
      prefixCount++;
    }
  }
  return prefixCount == 1 ? prefixMatch : null;
}

T? _single<T>(Iterable<T> matches) =>
    matches.length == 1 ? matches.first : null;

// ---- Dates -------------------------------------------------------------------

const _weekdays = [
  'monday',
  'tuesday',
  'wednesday',
  'thursday',
  'friday',
  'saturday',
  'sunday',
];

/// Common English weekday abbreviations, by [DateTime.weekday].
const _weekdayAbbreviations = {
  'mon': DateTime.monday,
  'tue': DateTime.tuesday,
  'tues': DateTime.tuesday,
  'wed': DateTime.wednesday,
  'thu': DateTime.thursday,
  'thur': DateTime.thursday,
  'thurs': DateTime.thursday,
  'fri': DateTime.friday,
  'sat': DateTime.saturday,
  'sun': DateTime.sunday,
};

/// Abbreviations that are also everyday words or names ("sat down", "sun
/// hat", "Mon ami", "call Thu"): recognized only after an explicit `due`,
/// `by`, `this`, or `next`. A bare `on` is not enough ("put on sun cream",
/// "turn on sat nav", "check on Thu").
const _markedOnlyAbbreviations = {'mon', 'wed', 'thu', 'sat', 'sun'};

/// The next [weekday] after [today]. `this <day>` may be today itself; a bare
/// or `next` weekday is always the next one.
DateTime _upcomingWeekday(DateTime today, int weekday, String? qualifier) {
  var delta = (weekday - today.weekday) % 7;
  if (delta == 0 && qualifier?.toLowerCase() != 'this') delta = 7;
  return _addDays(today, delta);
}

const _months =
    r'(jan(?:uary)?|feb(?:ruary)?|mar(?:ch)?|apr(?:il)?|may|june?|july?|'
    r'aug(?:ust)?|sep(?:t(?:ember)?)?|oct(?:ober)?|nov(?:ember)?|dec(?:ember)?)';

int _monthIndex(String name) => const [
  'jan',
  'feb',
  'mar',
  'apr',
  'may',
  'jun',
  'jul',
  'aug',
  'sep',
  'oct',
  'nov',
  'dec',
].indexOf(name.substring(0, 3).toLowerCase()) + 1;

typedef _Resolver = DateTime? Function(RegExpMatch m, DateTime today);

final List<(String, _Resolver)> _datePatterns = [
  (r'today|tonight', (_, t) => t),
  (r'tomorrow|tmrw|tmr', (_, t) => _addDays(t, 1)),
  (
    '(?:(this|next)\\s+)?(${_weekdays.join('|')})',
    (m, t) => _upcomingWeekday(
      t,
      _weekdays.indexOf(m.group(3)!.toLowerCase()) + 1,
      m.group(2),
    ),
  ),
  (
    '(?:(this|next)\\s+)?(${_weekdayAbbreviations.keys.join('|')})',
    (m, t) {
      final abbreviation = m.group(3)!.toLowerCase();
      final marked = m.group(1) != null || m.group(2) != null;
      if (!marked && _markedOnlyAbbreviations.contains(abbreviation)) {
        return null;
      }
      return _upcomingWeekday(
        t,
        _weekdayAbbreviations[abbreviation]!,
        m.group(2),
      );
    },
  ),
  (r'next\s+week', (_, t) => _addDays(t, 8 - t.weekday)),
  (r'next\s+month', (_, t) => DateTime(t.year, t.month + 1)),
  (
    r'(?:this\s+)?weekend',
    (_, t) => t.weekday == DateTime.sunday
        ? t
        : _addDays(t, DateTime.saturday - t.weekday),
  ),
  (
    r'in\s+(\d{1,3}|an?|one)\s+(days?|weeks?|months?)',
    (m, t) {
      final raw = m.group(2)!.toLowerCase();
      final n = int.tryParse(raw) ?? 1;
      final unit = m.group(3)!.toLowerCase();
      if (unit.startsWith('month')) return _addMonths(t, n);
      return _addDays(t, unit.startsWith('week') ? n * 7 : n);
    },
  ),
  (
    '$_months\\.?\\s+(\\d{1,2})(?:st|nd|rd|th)?(?:,?\\s+(\\d{4}))?',
    (m, t) => _calendarDate(
      t,
      _monthIndex(m.group(2)!),
      int.parse(m.group(3)!),
      m.group(4),
    ),
  ),
  (
    '(\\d{1,2})(?:st|nd|rd|th)?\\s+(?:of\\s+)?$_months\\.?(?:,?\\s+(\\d{4}))?',
    (m, t) => _calendarDate(
      t,
      _monthIndex(m.group(3)!),
      int.parse(m.group(2)!),
      m.group(4),
    ),
  ),
  (
    r'(\d{4})-(\d{2})-(\d{2})',
    (m, t) => _validDate(
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
      int.parse(m.group(4)!),
    ),
  ),
];

final List<(RegExp, _Resolver)> _compiled = [
  for (final (core, resolve) in _datePatterns)
    (
      RegExp(
        // Group 1 is the optional due/by marker; the core's own groups start
        // at 2. A trailing `!` (last group) also marks a due date.
        // `@`/`#` before and an apostrophe after keep sigil words and
        // possessives ("tomorrow's") as plain text.
        '(?<![$_wordChars@#+])(?:(due|by)\\s+)?(?:on\\s+)?(?:$core)'
        "(?![$_wordChars'’])(!)?",
        caseSensitive: false,
        unicode: true,
      ),
      resolve,
    ),
];

List<CaptureToken> _dateTokens(
  String input,
  DateTime now,
  List<(RegExp, _Resolver)> patterns,
) {
  final today = DateTime(now.year, now.month, now.day);
  final found = <CaptureToken>[];
  for (final (re, resolve) in patterns) {
    for (final m in re.allMatches(input)) {
      final date = resolve(m, today);
      if (date == null) continue;
      found.add(
        CaptureToken(
          kind: CaptureTokenKind.date,
          start: m.start,
          end: m.end,
          source: m.group(0)!,
          date: date,
          isDue: m.group(1) != null || m.group(m.groupCount) != null,
        ),
      );
    }
  }
  found.sort((a, b) {
    final byStart = a.start.compareTo(b.start);
    return byStart != 0 ? byStart : b.end.compareTo(a.end);
  });
  return found;
}

DateTime _addDays(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days);

DateTime _addMonths(DateTime d, int months) {
  final first = DateTime(d.year, d.month + months);
  final lastDay = DateTime(first.year, first.month + 1, 0).day;
  return DateTime(first.year, first.month, d.day > lastDay ? lastDay : d.day);
}

DateTime? _validDate(int year, int month, int day) {
  if (month < 1 || month > 12 || day < 1) return null;
  final d = DateTime(year, month, day);
  return d.month == month && d.day == day ? d : null;
}

/// A month/day without a year is the next such date, today included.
DateTime? _calendarDate(DateTime today, int month, int day, String? year) {
  if (year != null) return _validDate(int.parse(year), month, day);
  final thisYear = _validDate(today.year, month, day);
  if (thisYear != null && !thisYear.isBefore(today)) return thisYear;
  return _validDate(today.year + 1, month, day);
}
