part of 'quick_capture_parser.dart';

// A time of day beside a recognized date (ADR 0007), in English and Spanish.
// It counts only next to the date, with nothing but spaces between: after it
// ("Monday at 9am", "el lunes a las 9") or before it ("at 9am tomorrow", "a
// las 10 mañana"). A time on its own stays text.
//
// English: `at 9am`, `at 9:30 pm`, `at 15:00`, `at noon`, and `3pm` straight
// after the date. A due word may stand before the time ("by 6pm Tuesday").
// An hour without am or pm ("Monday at 9", "at 3:30") stays text, as it could
// be either half of the day, unless it is written on the 24-hour clock (`09:30`,
// `15:00`, and `12:30`, which is the same on both).
//
// Spanish: `a las 9`, `a la 1`, `a las 18:30`, `a las 9 y media`, `y cuarto`,
// `menos cuarto`, `a las 5 pm`, `al mediodía`. An hour is read on the 24-hour
// clock unless `de la mañana|tarde|noche|madrugada` or `pm` says otherwise.
// From 1 to 6 it stays text without one of those, as "a las 5" is mostly said
// of the afternoon; `05:00` is clear.
//
// "Tonight" and `esta noche` make a bare hour an evening one, and run past
// midnight: "tonight at 12" is the midnight that ends today. With another date
// "midnight" stays text, because it may mean either end of the day.
//
// Text that only looks like a time stays text: "a las 9 personas", "9am-5pm",
// "at 9am or 10am", "9am EST".

/// A time on the clock; [nextDay] when it falls after midnight of a night.
typedef _ClockTime = ({int hour, int minute, bool nextDay});

class _TimePatterns {
  _TimePatterns({
    required String afterLead,
    required String beforeLead,
    required String time,
    required String notThen,
    required String dueAfter,
    required String bareEnd,
    required String night,
    required this.read,
  }) : after = _timeRegExp(
         '\\s+$afterLead$time$notThen(?<dueAfter>$dueAfter)?',
       ),
       before = _timeRegExp(
         '(?<![$_wordChars@#+])$beforeLead$time$notThen\\s+',
       ),
       bareEnd = _timeRegExp(bareEnd),
       night = _timeRegExp('(?:$night)\\b');

  /// A time after a date, from the date's end.
  final RegExp after;

  /// A time before a date, up to the date's start.
  final RegExp before;

  /// What may follow an hour that nothing else marks as a time.
  final RegExp bareEnd;

  /// Date words that mean an evening.
  final RegExp night;

  /// The time a match stands for, or null when it is not a clear one.
  final _ClockTime? Function(RegExpMatch m, {required bool night}) read;
}

RegExp _timeRegExp(String source) =>
    RegExp(source, caseSensitive: false, unicode: true);

/// `am` / `pm`, also as `a.m.` or `p. m.`; group `half` is its first letter.
const _halfDay = r'(?<half>[ap])(?:m|\.\s?m\.?)';

/// No am or pm that the time failed to take in ("13 pm" is not 13:00).
const _noHalfDay = '(?!\\s*[ap](?:m|\\.\\s?m)(?![$_wordChars]))';

/// The hour, with its minutes after `:` or `.`.
const _clock = r'(?<hour>\d{1,2})(?:(?<mark>[:.])(?<minute>\d{2}))?';

/// The end of a time: not inside a longer word or number.
const _timeEnd = "(?![$_wordChars'’\\-])(?![.:,]?\\d)";

const _zones = '(?:gmt|utc|[ecmp][sd]?t|bst|cest|ist)(?![$_wordChars])';

final _englishTimes = _TimePatterns(
  afterLead: r'(?:(?<at>at)\s+)?',
  beforeLead: r'(?:(?<due>due|by)\s+(?:at\s+)?|(?<at>at)\s+)',
  time: '(?:$_clock(?:\\s*$_halfDay|$_noHalfDay)|(?<word>noon|midnight))',
  // A stretch, a choice of times, or another time zone.
  notThen:
      '$_timeEnd'
      '(?!\\s*(?:[-–—/&]|to|till?|until|or|and)\\s*(?:at\\s+)?'
      '(?:\\d|noon|midnight))'
      '(?!\\s+$_zones)',
  bareEnd:
      '\\s*(?:\$|[.,;:!?)@#+])|\\s+(?:with|for|about|and)(?![$_wordChars])',
  dueAfter: '!',
  night: 'tonight',
  read: _englishTime,
);

final _spanishTimes = () {
  final noon = _accented('mediodia');
  const night = 'medianoche';
  const partOfDay = '(?:de|por|en|a)\\s+la\\s+';
  const parts = '$_manana|tarde|noche|madrugada';
  return _TimePatterns(
    afterLead: '',
    beforeLead: '(?:(?<due>para|vence|antes\\s+de|$_atTheLatest)\\s+)?',
    time:
        '(?:a\\s+(?:la\\s+(?=1(?!\\d))|las\\s+)$_clock'
        '(?:\\s+(?<quarter>y\\s+media|y\\s+cuarto|menos\\s+cuarto))?'
        '(?:\\s*(?<unit>h|hs|hrs|horas?)(?![$_wordChars]))?'
        '(?:\\s*$_halfDay|\\s+$partOfDay(?<part>$parts)|'
        '\\s+del\\s+(?<midday>$noon)|$_noHalfDay'
        // A part of the day out of reach, or something counted ("a las 9 de
        // la lista").
        '(?!\\s+(?:en\\s+punto\\s+)?'
        '(?:del?|$partOfDay(?:$parts))(?![$_wordChars])))'
        '(?:\\s+en\\s+punto)?'
        '|al?\\s+(?:la\\s+)?(?<word>$noon|$night))',
    notThen:
        '$_timeEnd'
        '(?!\\s*(?:[-–—/&]|(?:al?|hasta|[yeou]|ni)\\s)\\s*'
        '(?:(?:a\\s+)?las?\\s+)?\\d)'
        '(?!\\s+(?:hasta|(?:y|menos)\\s+(?:cinco|diez|cuarto|media|quince|'
        'veinte|veinticinco|treinta|pico)|hora|$_zones)(?![$_wordChars]))',
    // Whatever "las 9" counts is a plural: "a las 9 personas", "a las 3
    // nuevas alumnas".
    bareEnd: '(?!\\s+(?:\\d|[$_wordChars]*s(?![$_wordChars])))',
    dueAfter: '\\s+$_atTheLatest(?![$_wordChars])|(?<!¡[^!]*)!',
    night: 'esta\\s+noche',
    read: _spanishTime,
  );
}();

_ClockTime? _englishTime(RegExpMatch m, {required bool night}) {
  final word = m.namedGroup('word')?.toLowerCase();
  final half = m.namedGroup('half')?.toLowerCase();
  final due = m.groupNames.contains('due') ? m.namedGroup('due') : null;
  // Straight after a date only "3pm" is clear enough without "at".
  if (half == null && m.namedGroup('at') == null && due == null) return null;
  if (word != null) return _onNight(word == 'noon' ? 12 : null, 0, night);
  // "9.30" is a time only with am or pm.
  if (half == null && m.namedGroup('mark') == '.') return null;
  final digits = m.namedGroup('hour')!;
  final hour = int.parse(digits);
  final minute = int.parse(m.namedGroup('minute') ?? '0');
  if (half != null) {
    if (hour < 1 || hour > 12) return null;
    return _onNight(hour % 12 + (half == 'p' ? 12 : 0), minute, night);
  }
  final leadingZero = digits.startsWith('0');
  if (night && !leadingZero && hour <= 12) {
    return _onNight(_eveningHour(hour), minute, night);
  }
  final is24h = m.namedGroup('minute') != null && (leadingZero || hour >= 12);
  return is24h ? _onNight(hour, minute, night) : null;
}

_ClockTime? _spanishTime(RegExpMatch m, {required bool night}) {
  final word = m.namedGroup('word');
  if (word != null) {
    return _onNight(_plainSpanish(word) == 'mediodia' ? 12 : null, 0, night);
  }
  final digits = m.namedGroup('hour')!;
  final hour = int.parse(digits);
  final quarter = m.namedGroup('quarter')?.toLowerCase();
  if (quarter != null && m.namedGroup('minute') != null) return null;
  final minute = switch (quarter?.split(RegExp(r'\s+'))) {
    null => int.parse(m.namedGroup('minute') ?? '0'),
    ['menos', _] => -15,
    [_, 'media'] => 30,
    _ => 15,
  };
  final part = m.namedGroup('part')?.toLowerCase();
  final half = m.namedGroup('half')?.toLowerCase();
  final int? hour24;
  if (half != null) {
    if (hour < 1 || hour > 12) return null;
    hour24 = hour % 12 + (half == 'p' ? 12 : 0);
  } else if (m.namedGroup('midday') != null) {
    hour24 = switch (hour) {
      12 => 12,
      >= 1 && <= 3 => hour + 12,
      _ => null,
    };
  } else if (part == null) {
    if (night) {
      hour24 = hour >= 1 && hour <= 12 ? _eveningHour(hour) : hour;
    } else {
      final unclear = hour >= 1 && hour <= 6 && !digits.startsWith('0');
      hour24 = unclear ? null : hour;
    }
  } else {
    hour24 = switch (part) {
      'tarde' => switch (hour) {
        12 || >= 13 && <= 20 => hour,
        >= 1 && <= 8 => hour + 12,
        _ => null,
      },
      'noche' => switch (hour) {
        >= 19 && <= 23 => hour,
        >= 6 && <= 11 => hour + 12,
        // Midnight; which one only "esta noche" says.
        12 when night => 0,
        _ => null,
      },
      'madrugada' => hour >= 1 && hour <= 6 ? hour : null,
      _ => hour >= 1 && hour <= 11 ? hour : null,
    };
  }
  return hour24 == null ? null : _onNight(hour24, minute, night);
}

/// An hour from 1 to 12 said of a night: "tonight at 9" is 21:00, "tonight at
/// 12" midnight and "tonight at 1" an hour later.
int _eveningHour(int hour) => hour == 12
    ? 0
    : hour < 5
    ? hour
    : hour + 12;

/// [hour] and [minute] as a time, or null when there is no such time. A null
/// [hour] is midnight by name. On a [night] only an evening hour or one after
/// midnight, on the next day, makes sense.
_ClockTime? _onNight(int? hour, int minute, bool night) {
  if (hour == null && !night) return null;
  final total = (hour ?? 0) * 60 + minute;
  if (minute >= 60 || total < 0 || total >= Duration.minutesPerDay) return null;
  final early = total < 5 * 60;
  if (night && !early && total < 17 * 60) return null;
  return (hour: total ~/ 60, minute: total % 60, nextDay: night && early);
}

/// Each of [dates] preceded by itself with the time beside it, if any, so that
/// the longer reading is tried first and the day alone remains when the time
/// cannot be taken (part of a project's name, say).
Iterable<CaptureToken> _withTimes(
  String input,
  List<CaptureToken> dates,
  _TimePatterns times,
) sync* {
  if (dates.isEmpty) return;
  final before = {for (final m in times.before.allMatches(input)) m.end: m};
  for (final date in dates) {
    final night = times.night.hasMatch(date.source);
    final ahead = before[date.start];
    final earlier = ahead == null ? null : times.read(ahead, night: night);
    final behind = times.after.matchAsPrefix(input, date.end) as RegExpMatch?;
    final later = behind == null || !_standsAlone(input, behind, times)
        ? null
        : times.read(behind, night: night);
    final time = earlier ?? later;
    // One on each side leaves it open which is meant.
    if (time != null && (earlier == null || later == null)) {
      final start = earlier == null ? date.start : ahead!.start;
      final end = later == null ? date.end : behind!.end;
      final day = date.date!;
      yield CaptureToken(
        kind: CaptureTokenKind.date,
        start: start,
        end: end,
        source: input.substring(start, end),
        date: DateTime(
          day.year,
          day.month,
          day.day + (time.nextDay ? 1 : 0),
          time.hour,
          time.minute,
        ),
        hasTime: true,
        dayKey: date.key,
        isDue:
            date.isDue ||
            (earlier == null
                ? behind!.namedGroup('dueAfter') != null
                : ahead!.namedGroup('due') != null),
      );
    }
    yield date;
  }
}

/// Whether what follows [m] leaves its hour a time. Minutes, am or pm and the
/// like make it one whatever follows; a bare hour may count things instead.
bool _standsAlone(String input, RegExpMatch m, _TimePatterns times) {
  final bare = m.groupNames
      .where((name) => !const {'at', 'hour', 'dueAfter'}.contains(name))
      .every((name) => m.namedGroup(name) == null);
  return !bare || times.bareEnd.matchAsPrefix(input, m.end) != null;
}
