import 'assistant_client.dart';

/// What became of a logged tool call (ADR 0023 §7).
enum AssistantActivityState {
  /// It read something.
  read,

  /// It wrote something, which may still be undone.
  applied,

  /// The person accepted changes, and none could be applied any more.
  notApplied,
  declined,

  /// Declined because nobody answered: the panel closed by itself.
  timedOut,

  /// The app left, gave up or lost its access before the answer.
  withdrawn,
  undone,

  /// Undone except for what the person had edited since.
  partlyUndone,
}

/// One row of the activity log: a tool call that read or wrote, or several
/// alike reads together. It holds data, which the UI puts into words.
final class AssistantActivity {
  const AssistantActivity({
    required this.id,
    required this.key,
    required this.tool,
    required this.at,
    required this.state,
    this.calls = 1,
    this.detail = const AssistantActivityDetail(),
    this.canUndo = false,
  });

  final int id;
  final AssistantClientKey key;

  /// The MCP tool's name.
  final String tool;

  /// When it happened; the latest one for several reads.
  final DateTime at;
  final AssistantActivityState state;
  final int calls;
  final AssistantActivityDetail detail;
  final bool canUndo;
}

/// What a call asked for, never what it found.
final class AssistantActivityDetail {
  const AssistantActivityDetail({
    this.asked = const {},
    this.titles = const [],
    this.count = 0,
    this.applied = 0,
    this.declined = 0,
    this.skipped = 0,
    this.kept = 0,
    this.kind,
    this.reason,
  });

  /// The arguments of a read that say what it looked at.
  final Map<String, String> asked;

  /// For a write: the first titles it was about, and how many there were.
  final List<String> titles;
  final int count;

  /// How its changes ended.
  final int applied;
  final int declined;
  final int skipped;

  /// Changes an Undo left in place.
  final int kept;

  /// The wire name of the change, when the call made only one kind.
  final String? kind;

  /// Why, in the assistant's words.
  final String? reason;

  static const maxTitles = 3;

  AssistantActivityDetail copyWith({
    int? applied,
    int? declined,
    int? skipped,
    int? kept,
  }) => AssistantActivityDetail(
    asked: asked,
    titles: titles,
    count: count,
    applied: applied ?? this.applied,
    declined: declined ?? this.declined,
    skipped: skipped ?? this.skipped,
    kept: kept ?? this.kept,
    kind: kind,
    reason: reason,
  );

  Map<String, Object?> toJson() => {
    if (asked.isNotEmpty) 'asked': asked,
    if (titles.isNotEmpty) 'titles': titles,
    for (final (name, n) in [
      ('count', count),
      ('applied', applied),
      ('declined', declined),
      ('skipped', skipped),
      ('kept', kept),
    ])
      if (n > 0) name: n,
    'kind': ?kind,
    'reason': ?reason,
  };

  /// Reads what it can: an entry from another version still shows.
  factory AssistantActivityDetail.fromJson(Object? json) {
    if (json is! Map) return const AssistantActivityDetail();
    int n(String name) => switch (json[name]) {
      final int n => n,
      _ => 0,
    };
    String? text(String name) => switch (json[name]) {
      final String s => s,
      _ => null,
    };
    return AssistantActivityDetail(
      asked: {
        if (json['asked'] case final Map<Object?, Object?> asked)
          for (final MapEntry(:key, :value) in asked.entries)
            if (key is String && value is String) key: value,
      },
      titles: [
        if (json['titles'] case final List<Object?> titles)
          ...titles.whereType<String>(),
      ],
      count: n('count'),
      applied: n('applied'),
      declined: n('declined'),
      skipped: n('skipped'),
      kept: n('kept'),
      kind: text('kind'),
      reason: text('reason'),
    );
  }
}

/// Control characters, and the marks that make text display in another order
/// than it is stored. Removed from what an assistant wrote before the person
/// sees it (ADR 0023 §8).
final _hidden = RegExp(
  r'[\u0000-\u0008\u000B-\u001F\u007F-\u009F\u202A-\u202E\u2066-\u2069]',
);

/// [text] without what would hide part of it from the person.
String assistantText(String text) => text.replaceAll(_hidden, '');

/// [assistantText] on one line, of at most [max] characters.
String assistantLine(String text, {int? max}) {
  final line = assistantText(text.replaceAll(RegExp(r'\s+'), ' ')).trim();
  final runes = line.runes;
  return max == null || runes.length <= max
      ? line
      : '${String.fromCharCodes(runes.take(max)).trimRight()}…';
}
