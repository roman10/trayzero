part of 'quick_capture_parser.dart';

// Spanish date phrases for quick capture (ADR 0007). Accents are optional, as
// many people leave them out on a phone:
//
// - `hoy`, `esta noche`, `mañana`, `pasado mañana`;
// - weekdays, optionally with `el`, `este`, `próximo` or `que viene`;
// - `la próxima semana`, `la semana que viene`, and the same for `mes`;
// - `(este) fin de semana` / `finde`;
// - `en` / `dentro de` N `días|semanas|meses`, in digits or words to ten;
// - `15 de enero` (optionally `de 2027`) and ISO `2026-10-28`.
//
// `para`, `vence`, `antes de` and `a más tardar` make it a due date; the last
// may also follow it.
//
// Words that only look like dates stay text: "por la mañana" (in the
// morning), "los lunes, miércoles y viernes" (a habit), "lunes y jueves" (more
// than one day), "notas del lunes", "de lunes a viernes", "el lunes pasado",
// "Viernes Santo", "Avenida 9 de Julio". `domingo` is also a name, so it needs
// its article or another marker.
//
// A time beside a date is read too ("el lunes a las 9"); on its own it stays
// text. See `quick_capture_times.dart`.

const _spanishWeekdays = {
  'lunes': DateTime.monday,
  'martes': DateTime.tuesday,
  'miercoles': DateTime.wednesday,
  'jueves': DateTime.thursday,
  'viernes': DateTime.friday,
  'sabado': DateTime.saturday,
  'domingo': DateTime.sunday,
};

const _spanishNumbers = {
  'un': 1,
  'una': 1,
  'dos': 2,
  'tres': 3,
  'cuatro': 4,
  'cinco': 5,
  'seis': 6,
  'siete': 7,
  'ocho': 8,
  'nueve': 9,
  'diez': 10,
};

/// By the first three letters, in calendar order.
const _spanishMonths = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

const _spanishMonthNames =
    r'(ene(?:ro)?|feb(?:rero)?|mar(?:zo)?|abr(?:il)?|mayo?|jun(?:io)?|'
    r'jul(?:io)?|ago(?:sto)?|sep(?:t(?:iembre)?)?|setiembre|oct(?:ubre)?|'
    r'nov(?:iembre)?|dic(?:iembre)?)';

/// Lower case without accents, to look words up.
String _plainSpanish(String word) => word
    .toLowerCase()
    .replaceAll('\u0301', '')
    .replaceAll('á', 'a')
    .replaceAll('é', 'e')
    .replaceAll('í', 'i')
    .replaceAll('ó', 'o')
    .replaceAll('ú', 'u');

/// [plain] as a pattern that also matches its vowels accented, composed or
/// with a combining accent.
String _accented(String plain) => plain.replaceAllMapped(
  RegExp('[aeiou]'),
  (m) =>
      '(?:${m[0]}\u0301?|${const {'a': 'á', 'e': 'é', 'i': 'í', 'o': 'ó', 'u': 'ú'}[m[0]]})',
);

final _nextWord = '${_accented('proxim')}[oa]';
const _manana = 'ma(?:ñ|n\u0303?)ana';

final _weekday = '(?:${_spanishWeekdays.keys.map(_accented).join('|')})';

/// Before a weekday: a habit or a range that it continues, as in "los lunes,
/// miércoles y viernes" or "lunes a jueves y sábado". Each day may have its
/// time ("los lunes a las 9 y viernes"). A day with its own article is not
/// part of the list: "regar los lunes, el viernes llamar".
///
/// A time's words stop before "y viernes", so that a list can be read in only
/// one way; otherwise a long one would take exponential time.
final _notInWeekdayList =
    '(?<!(?<![$_wordChars])(?:cada|los|todos?|$_weekday\\s+al?)\\s+'
    '(?:${_weekday}s?(?:\\s+(?:al?|de|por)'
    '(?:\\s+(?!(?:[yeo]|ni)\\s+$_weekday)[^\\s,/]+){1,5})?'
    '(?:\\s*[,/]\\s*(?:[yeo]\\s+)?|\\s+(?:[yeo]|ni)\\s+))+)';

/// Joins the weekdays of a list: "lunes, miércoles y viernes".
const _weekdayJoin = r'(?:\s*[,/]\s*(?:(?:[yeo]|ni)\s+)?|\s+(?:[yeo]|ni)\s+)';

/// The time a weekday of a list may have. Only a time, so that "el lunes a Ana,
/// viernes descansar" is no list.
final _listedTime =
    '(?:\\s+(?:a\\s+las?\\s+\\d[^\\s,/]*'
    '(?:\\s+(?:y\\s+(?:media|cuarto)|menos\\s+cuarto|[ap]\\.?\\s?m\\.?|hs?))?|'
    'al?\\s+${_accented('mediodia')}|'
    '(?:de|por|a)\\s+la\\s+(?:$_manana|tarde|noche|madrugada)|'
    'de\\s+\\d[^\\s,/]*\\s+a\\s+\\d[^\\s,/]*)){0,2}';

/// Around a weekday: another one joined straight to it, so that neither is the
/// day meant ("lunes y jueves"). A day with its own article is another task.
final _notAfterListed =
    '(?<!(?<![$_wordChars])${_weekday}s?$_listedTime$_weekdayJoin)';
final _notBeforeListed =
    '(?!$_listedTime$_weekdayJoin${_weekday}s?(?![$_wordChars]))';

/// After a weekday: a past day, a range, or a holiday's name.
final _notThatWeekday =
    '(?!\\s+(?:pasado|santo|negro|al?\\s+$_weekday|'
    'de\\s+(?:ceniza|ramos|pascua|gloria|${_accented('resurreccion')})))';

final List<(String, _Resolver)> _spanishDatePatterns = [
  ('hoy(?!\\s+en\\s+${_accented('dia')})|esta\\s+noche', (_, t) => t),
  ('pasado\\s+$_manana', (_, t) => _addDays(t, 2)),
  (_manana, (_, t) => _addDays(t, 1)),
  (
    '(?:(el|este|(?:el\\s+)?$_nextWord)\\s+)?'
        // The weekday first, as looking back for a list is slow.
        '(?=$_weekday)$_notInWeekdayList$_notAfterListed($_weekday)'
        '(?:(\\s+(?:que\\s+viene|$_nextWord))|$_notBeforeListed)'
        '$_notThatWeekday',
    (m, t) {
      final day = _plainSpanish(m.group(3)!);
      final marked =
          m.group(1) != null || m.group(2) != null || m.group(4) != null;
      if (day == 'domingo' && !marked) return null;
      return _upcomingWeekday(
        t,
        _spanishWeekdays[day]!,
        m.group(2)?.toLowerCase() == 'este' ? 'this' : null,
      );
    },
  ),
  (
    '(?:la\\s+)?(?:$_nextWord\\s+semana|semana\\s+(?:que\\s+viene|$_nextWord))',
    (_, t) => _addDays(t, 8 - t.weekday),
  ),
  (
    '(?:el\\s+)?(?:$_nextWord\\s+mes|mes\\s+(?:que\\s+viene|$_nextWord))',
    (_, t) => DateTime(t.year, t.month + 1),
  ),
  (
    '(?:(?:el|este)\\s+)?(?:fin\\s+de\\s+semana|finde)'
        '(\\s+(?:que\\s+viene|$_nextWord))?(?!\\s+pasado)',
    (m, t) => m.group(2) == null && t.weekday >= DateTime.saturday
        ? t
        : _addDays(t, (DateTime.saturday - t.weekday - 1) % 7 + 1),
  ),
  (
    '(?:en|dentro\\s+de)\\s+(\\d{1,3}|${_spanishNumbers.keys.join('|')})\\s+'
        '(${_accented('dia')}s?|semanas?|mes(?:es)?)',
    (m, t) {
      final raw = m.group(2)!.toLowerCase();
      final n = int.tryParse(raw) ?? _spanishNumbers[raw]!;
      final unit = _plainSpanish(m.group(3)!);
      if (unit.startsWith('mes')) return _addMonths(t, n);
      return _addDays(t, unit.startsWith('semana') ? n * 7 : n);
    },
  ),
  (
    '(?:el\\s+)?(\\d{1,2})(?:º|°)?\\s+(?:de\\s+)?$_spanishMonthNames\\.?'
        '(?:\\s+(?:del?\\s+)?(\\d{4}))?',
    (m, t) {
      final name = m.group(3)!.toLowerCase();
      final month = name.startsWith('set')
          ? DateTime.september
          : _spanishMonths.indexOf(name.substring(0, 3)) + 1;
      return _calendarDate(t, month, int.parse(m.group(2)!), m.group(4));
    },
  ),
  (
    r'(?:el\s+)?(\d{4})-(\d{2})-(\d{2})',
    (m, _) => _validDate(
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
      int.parse(m.group(4)!),
    ),
  ),
];

/// Words that, just before a phrase, make it something other than a date.
/// The articles are here because a phrase takes its own: one left outside it
/// belongs to a phrase already refused ("hasta el viernes"). "Todos" is a habit
/// in "todos los lunes", but people in "llamar a todos el lunes".
final _notBeforeSpanish =
    '(?:l[ao]s?|el|una?|esta|cada|tod[ao]|'
    // A look back runs from the end, so this checks what follows "todos" last.
    '(?!tod[ao]s\\s+(?:el\\s+$_weekday|$_manana)(?![$_wordChars]))tod[ao]s|'
    'media|al?|del?|hasta|santo|calle|avenida|avda\\.?|av\\.?|plaza)';

final _atTheLatest = 'a\\s+${_accented('mas')}\\s+tardar';

final List<(RegExp, _Resolver)> _spanishCompiled = [
  for (final (core, resolve) in _spanishDatePatterns)
    (
      RegExp(
        // As in English: group 1 is the due marker and the last group a
        // trailing one: "a más tardar", or a `!` unless that closes an
        // exclamation ("¡Llamar hoy!").
        // Only a word starts one, so that long blanks are not looked back over.
        '(?<![$_wordChars@#+])(?=[$_wordChars])'
        '(?<!(?<![$_wordChars])$_notBeforeSpanish\\s+)'
        '(?:(para|vence|antes\\s+del?|$_atTheLatest)\\s+|'
        '(?:desde|a\\s+partir\\s+del?)\\s+)?(?:$core)'
        "(?![$_wordChars'’])"
        '(\\s+$_atTheLatest(?![$_wordChars])|(?<!¡[^!]*)!)?',
        caseSensitive: false,
        unicode: true,
      ),
      resolve,
    ),
];
