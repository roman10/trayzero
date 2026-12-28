import 'package:cleartray/domain/capture_lines.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/quick_capture_parser.dart';
import 'package:flutter_test/flutter_test.dart';

/// What a phrase was read as: the moment or day, whether it has a time,
/// whether it is due, and the title left.
typedef _Read = (DateTime?, bool, bool, String);

void main() {
  // Wednesday.
  final now = DateTime(2026, 10, 28, 9, 30);
  const contexts = [
    GtdContext(id: 'c-phone', name: '@phone', icon: 'label', color: 0),
  ];
  const en = CaptureDateLanguage.english;
  const es = CaptureDateLanguage.spanish;

  QuickCaptureParse parse(
    String input,
    CaptureDateLanguage language, {
    Set<String> ignored = const {},
  }) => parseQuickCapture(
    input,
    now: now,
    contexts: contexts,
    dateLanguage: language,
    ignored: ignored,
  );

  _Read read(String input, CaptureDateLanguage language) {
    final r = parse(input, language);
    return (r.deferUntil ?? r.dueAt, r.hasTime, r.dueAt != null, r.title);
  }

  void starts(
    CaptureDateLanguage language,
    String title,
    Map<String, DateTime> cases,
  ) => cases.forEach((input, at) {
    test('"$input" starts then', () {
      expect(read(input, language), (at, true, false, title));
    });
  });

  void dues(
    CaptureDateLanguage language,
    String title,
    Map<String, DateTime> cases,
  ) => cases.forEach((input, at) {
    test('"$input" is due then', () {
      expect(read(input, language), (at, true, true, title));
    });
  });

  /// The date is read as before and the time's words stay in the title.
  void timeStays(CaptureDateLanguage language, Map<String, String> cases) =>
      cases.forEach((input, title) {
        test('"$input" keeps the time as text', () {
          final r = parse(input, language);
          expect(r.hasTime, isFalse);
          expect(r.dateToken, isNotNull);
          expect(r.title, title);
        });
      });

  void staysText(CaptureDateLanguage language, List<String> cases) {
    for (final input in cases) {
      test('"$input" stays text', () {
        final r = parse(input, language);
        expect(r.dateToken, isNull);
        expect(r.title, input);
      });
    }
  }

  group('English', () {
    starts(en, 'Call the doctor', {
      'Call the doctor Monday at 9am': DateTime(2026, 11, 2, 9),
      'Call the doctor on Monday at 9 am': DateTime(2026, 11, 2, 9),
      'Call the doctor Monday at 9 A.M.': DateTime(2026, 11, 2, 9),
      'Call the doctor Monday at 9:30pm': DateTime(2026, 11, 2, 21, 30),
      'Call the doctor Monday at 9.30am': DateTime(2026, 11, 2, 9, 30),
      'Call the doctor Monday at 15:00': DateTime(2026, 11, 2, 15),
      'Call the doctor Monday at 09:30': DateTime(2026, 11, 2, 9, 30),
      'Call the doctor Monday at 12:30': DateTime(2026, 11, 2, 12, 30),
      'Call the doctor Monday 3pm': DateTime(2026, 11, 2, 15),
      'Call the doctor tomorrow 3:15 pm': DateTime(2026, 10, 29, 15, 15),
      'Call the doctor tomorrow at noon': DateTime(2026, 10, 29, 12),
      'Call the doctor at noon tomorrow': DateTime(2026, 10, 29, 12),
      'Call the doctor at 9am tomorrow': DateTime(2026, 10, 29, 9),
      'At 9am tomorrow Call the doctor': DateTime(2026, 10, 29, 9),
      'Tomorrow at 9am: Call the doctor': DateTime(2026, 10, 29, 9),
      'Call the doctor at 9:30am on Nov 3': DateTime(2026, 11, 3, 9, 30),
      'Call the doctor Nov 3 3pm': DateTime(2026, 11, 3, 15),
      'Call the doctor at 3pm 3 November': DateTime(2026, 11, 3, 15),
      'Call the doctor 2026-12-24 at 8am': DateTime(2026, 12, 24, 8),
      'Call the doctor in 3 days at 4pm': DateTime(2026, 10, 31, 16),
      'Call the doctor next week at 10am': DateTime(2026, 11, 2, 10),
      // Already past today: kept as typed.
      'Call the doctor today at 8am': DateTime(2026, 10, 28, 8),
    });

    group('12 am and 12 pm', () {
      starts(en, 'Call the doctor', {
        'Call the doctor Monday at 12am': DateTime(2026, 11, 2),
        'Call the doctor Monday at 12:15am': DateTime(2026, 11, 2, 0, 15),
        'Call the doctor Monday at 00:00': DateTime(2026, 11, 2),
        'Call the doctor Monday at 12pm': DateTime(2026, 11, 2, 12),
        'Call the doctor Monday at 12:15pm': DateTime(2026, 11, 2, 12, 15),
      });
    });

    group('tonight', () {
      starts(en, 'Call the doctor', {
        'Call the doctor tonight at 9': DateTime(2026, 10, 28, 21),
        'Call the doctor at 9 tonight': DateTime(2026, 10, 28, 21),
        'Call the doctor tonight at 9:30': DateTime(2026, 10, 28, 21, 30),
        'Call the doctor tonight at 9pm': DateTime(2026, 10, 28, 21),
        'Call the doctor tonight 8pm': DateTime(2026, 10, 28, 20),
        'Call the doctor tonight at 20:00': DateTime(2026, 10, 28, 20),
        // The night runs past midnight.
        'Call the doctor tonight at 12': DateTime(2026, 10, 29),
        'Call the doctor tonight at midnight': DateTime(2026, 10, 29),
        'Call the doctor tonight at 1am': DateTime(2026, 10, 29, 1),
      });
      timeStays(en, {
        'Call mom tonight at 9am': 'Call mom at 9am',
        'Call mom tonight at noon': 'Call mom at noon',
        'Meet tonight at 9 Main Street': 'Meet at 9 Main Street',
        'Sing tonight at 9 in the morning': 'Sing at 9 in the morning',
      });
    });

    dues(en, 'Pay internet', {
      'Pay internet by Tuesday at 6pm': DateTime(2026, 11, 3, 18),
      'Pay internet due Tuesday 6pm': DateTime(2026, 11, 3, 18),
      'Pay internet due on fri at 18:00': DateTime(2026, 10, 30, 18),
      'Pay internet Tuesday at 6pm!': DateTime(2026, 11, 3, 18),
      'Pay internet at 6pm Tuesday!': DateTime(2026, 11, 3, 18),
      'Pay internet due at 6pm Tuesday': DateTime(2026, 11, 3, 18),
      'Pay internet by 6pm Tuesday': DateTime(2026, 11, 3, 18),
      'Pay internet by noon tomorrow': DateTime(2026, 10, 29, 12),
    });

    timeStays(en, {
      // A bare hour is morning or evening; either could be wrong.
      'Call mom Monday at 9': 'Call mom at 9',
      'Call mom Monday at 3:30': 'Call mom at 3:30',
      'Call mom Monday at 10:30': 'Call mom at 10:30',
      'Call mom Monday at 9.30': 'Call mom at 9.30',
      'Call mom at 9 tomorrow': 'Call mom at 9',
      'Meet tomorrow at 9 Main Street': 'Meet at 9 Main Street',
      'Plan for Monday 9 people': 'Plan for 9 people',
      'Plan Monday 15:00': 'Plan 15:00',
      // The midnight that starts Friday, or the one that ends it?
      'Submit friday at midnight': 'Submit at midnight',
      // Not times.
      'Call mom Monday at 25:00': 'Call mom at 25:00',
      'Call mom Monday at 13pm': 'Call mom at 13pm',
      'Call mom Monday at 15:00pm': 'Call mom at 15:00pm',
      'Call mom Monday at 0am': 'Call mom at 0am',
      'Call mom Monday at 9:75am': 'Call mom at 9:75am',
      'Call mom Monday at 9:5am': 'Call mom at 9:5am',
      'Call mom Monday at 100am': 'Call mom at 100am',
      'Use code Monday 3pmx': 'Use code 3pmx',
      // A stretch or a choice of times is not one time.
      'Work Monday 9am-5pm': 'Work 9am-5pm',
      'Work Monday at 9am to 5pm': 'Work at 9am to 5pm',
      'Work Monday at 9am – 5pm': 'Work at 9am – 5pm',
      'Work Monday at 9am until noon': 'Work at 9am until noon',
      'Call Monday at 9am or 10am': 'Call at 9am or 10am',
      // Someone else's clock.
      'Call Monday at 9am EST': 'Call at 9am EST',
      'Call Monday at 14:00 UTC': 'Call at 14:00 UTC',
      // Not beside the date.
      'Call Monday, at 9am': 'Call, at 9am',
      'Call Monday @phone at 9am': 'Call at 9am',
      'Call at 9am or Monday': 'Call at 9am or',
      'Move at 9am Monday at 10am': 'Move at 9am at 10am',
      'Move the 3pm Monday call': 'Move the 3pm call',
    });

    staysText(en, [
      'Call at 10',
      'Call at 10am',
      'Take pills at noon',
      'Mondays at 9am yoga',
      'Meet Thu at 9am',
    ]);

    test('the first date takes its time; a later one stays text', () {
      expect(read('Call Monday at 9am and Friday at 3pm', en), (
        DateTime(2026, 11, 2, 9),
        true,
        false,
        'Call and Friday at 3pm',
      ));
      expect(read('Call today, or at 9am tomorrow', en), (
        DateTime(2026, 10, 28),
        false,
        false,
        'Call, or at 9am tomorrow',
      ));
    });
  });

  group('Spanish', () {
    starts(es, 'Llamar al médico', {
      'Llamar al médico el lunes a las 9': DateTime(2026, 11, 2, 9),
      'Llamar al médico el lunes a las 18': DateTime(2026, 11, 2, 18),
      'Llamar al médico el lunes a las 18:30': DateTime(2026, 11, 2, 18, 30),
      'Llamar al médico el lunes a las 9.30': DateTime(2026, 11, 2, 9, 30),
      'Llamar al médico el lunes a las 18 h': DateTime(2026, 11, 2, 18),
      'Llamar al médico el lunes a las 18hs': DateTime(2026, 11, 2, 18),
      'Llamar al médico el lunes a las 9 en punto': DateTime(2026, 11, 2, 9),
      'Llamar al médico el lunes a las 7': DateTime(2026, 11, 2, 7),
      'Llamar al médico el lunes a las 05:00': DateTime(2026, 11, 2, 5),
      'Llamar al médico el sábado a la 1 de la tarde': DateTime(
        2026,
        10,
        31,
        13, //
      ),
      'Llamar al médico mañana a las 9 y media': DateTime(2026, 10, 29, 9, 30),
      'Llamar al médico mañana a las 9 y cuarto': DateTime(2026, 10, 29, 9, 15),
      'Llamar al médico mañana a las 9 menos cuarto': DateTime(
        2026,
        10,
        29,
        8,
        45, //
      ),
      'Llamar al médico mañana a las 5 y media de la tarde': DateTime(
        2026,
        10,
        29,
        17,
        30, //
      ),
      'Llamar al médico mañana a las 9 de la mañana': DateTime(2026, 10, 29, 9),
      'Llamar al médico man\u0303ana a las 9 de la man\u0303ana': DateTime(
        2026,
        10,
        29,
        9, //
      ),
      'Llamar al médico el lunes a las 5 de la tarde': DateTime(
        2026,
        11,
        2,
        17, //
      ),
      'Llamar al médico el lunes a las 9 de la noche': DateTime(
        2026,
        11,
        2,
        21, //
      ),
      'Llamar al médico el lunes a las 9 por la noche': DateTime(
        2026,
        11,
        2,
        21, //
      ),
      'Llamar al médico el lunes a las 5 de la madrugada': DateTime(
        2026,
        11,
        2,
        5, //
      ),
      'Llamar al médico el lunes a las 5 pm': DateTime(2026, 11, 2, 17),
      'Llamar al médico el lunes a las 5 p. m.': DateTime(2026, 11, 2, 17),
      'Llamar al médico el lunes a las 5:20 PM': DateTime(2026, 11, 2, 17, 20),
      'Llamar al médico mañana al mediodía': DateTime(2026, 10, 29, 12),
      'Llamar al médico viernes a mediodia': DateTime(2026, 10, 30, 12),
      'Llamar al médico a las 10 mañana': DateTime(2026, 10, 29, 10),
      'Llamar al médico a las 9 de la mañana el lunes': DateTime(
        2026,
        11,
        2,
        9, //
      ),
      'Llamar al médico a las 9 el 15 de enero': DateTime(2027, 1, 15, 9),
      'Llamar al médico a las 9 pasado mañana': DateTime(2026, 10, 30, 9),
      'Llamar al médico hoy a las 17': DateTime(2026, 10, 28, 17),
      'Llamar al médico el lunes que viene a las 9:30': DateTime(
        2026,
        11,
        2,
        9,
        30, //
      ),
      'Llamar al médico el 15 de enero a las 10': DateTime(2027, 1, 15, 10),
      'El lunes a las 9 Llamar al médico': DateTime(2026, 11, 2, 9),
    });

    group('12 and midnight', () {
      starts(es, 'Llamar', {
        'Llamar el lunes a las 12': DateTime(2026, 11, 2, 12),
        'Llamar el lunes a las 12 del mediodía': DateTime(2026, 11, 2, 12),
        'Llamar el lunes a la 1 del mediodía': DateTime(2026, 11, 2, 13),
        'Llamar el lunes a las 12 y media de la tarde': DateTime(
          2026,
          11,
          2,
          12,
          30, //
        ),
        'Llamar el lunes a las 12 pm': DateTime(2026, 11, 2, 12),
        'Llamar el lunes a las 12 am': DateTime(2026, 11, 2),
        'Llamar el lunes a las 0:00': DateTime(2026, 11, 2),
        'Llamar esta noche a las 12': DateTime(2026, 10, 29),
        'Llamar esta noche a medianoche': DateTime(2026, 10, 29),
      });
      timeStays(es, {
        'Llamar el lunes a medianoche': 'Llamar a medianoche',
        'Llamar el lunes a las 12 de la noche': 'Llamar a las 12 de la noche',
        'Llamar el lunes a las 12 de la mañana': 'Llamar a las 12 de la mañana',
        'Llamar el lunes a las 24': 'Llamar a las 24',
        'Llamar el lunes a las 24:00': 'Llamar a las 24:00',
      });
    });

    group('esta noche', () {
      starts(es, 'Llamar', {
        'Llamar esta noche a las 9': DateTime(2026, 10, 28, 21),
        'Llamar a las 9 esta noche': DateTime(2026, 10, 28, 21),
        'Llamar esta noche a las 9 y media': DateTime(2026, 10, 28, 21, 30),
        'Llamar esta noche a las 21': DateTime(2026, 10, 28, 21),
        'Llamar esta noche a la 1': DateTime(2026, 10, 29, 1),
      });
      timeStays(es, {
        'Llamar esta noche a las 9 de la mañana': 'Llamar a las 9 de la mañana',
        'Llamar esta noche a las 15': 'Llamar a las 15',
      });
    });

    dues(es, 'Pagar internet', {
      'Pagar internet para el martes a las 18': DateTime(2026, 11, 3, 18),
      'Pagar internet vence mañana a las 9': DateTime(2026, 10, 29, 9),
      'Pagar internet vence a las 9 mañana': DateTime(2026, 10, 29, 9),
      'Pagar internet antes del viernes a las 10': DateTime(2026, 10, 30, 10),
      'Pagar internet mañana a las 9!': DateTime(2026, 10, 29, 9),
      'Pagar internet el lunes a las 9 a más tardar': DateTime(2026, 11, 2, 9),
      'Pagar internet el lunes a las 9 de la noche a mas tardar': DateTime(
        2026,
        11,
        2,
        21, //
      ),
      'Pagar internet el lunes a más tardar a las 9': DateTime(2026, 11, 2, 9),
      'Pagar internet a más tardar a las 9 mañana': DateTime(2026, 10, 29, 9),
    });

    test('an exclamation with a time is not a due date', () {
      expect(read('¡Llamar mañana a las 9!', es), (
        DateTime(2026, 10, 29, 9),
        true,
        false,
        '¡Llamar!',
      ));
    });

    timeStays(es, {
      'Invitar el viernes a las 9 personas': 'Invitar a las 9 personas',
      'Escribir mañana a las 3 nuevas alumnas':
          'Escribir a las 3 nuevas alumnas',
      'Escribir mañana a las 9 de la lista': 'Escribir a las 9 de la lista',
      // Morning or afternoon?
      'Llamar el sábado a la 1': 'Llamar a la 1',
      'Llamar el lunes a las 5': 'Llamar a las 5',
      'Llamar el lunes a las 6:30': 'Llamar a las 6:30',
      'Llamar el lunes a las 5 y media': 'Llamar a las 5 y media',
      'Llamar a las 5 mañana': 'Llamar a las 5',
      'Llamar el lunes a las 25:00': 'Llamar a las 25:00',
      'Llamar el lunes a las 13 pm': 'Llamar a las 13 pm',
      'Llamar el lunes a las 9:75': 'Llamar a las 9:75',
      'Llamar el lunes a las 9:5': 'Llamar a las 9:5',
      'Llamar el lunes a las 100': 'Llamar a las 100',
      'Llamar el lunes 9': 'Llamar 9',
      'Trabajar el lunes a las 9 a 11': 'Trabajar a las 9 a 11',
      'Trabajar el lunes a las 9-11': 'Trabajar a las 9-11',
      'Trabajar el lunes a las 9 hasta las 11': 'Trabajar a las 9 hasta las 11',
      'Llamar el lunes a las 9 o a las 10': 'Llamar a las 9 o a las 10',
      'Llamar el lunes a las 9 y 20': 'Llamar a las 9 y 20',
      'Llamar el lunes a las 9 y veinte': 'Llamar a las 9 y veinte',
      'Llamar el lunes a las 9 menos diez': 'Llamar a las 9 menos diez',
      'Llamar el lunes a las 9 en punto de la noche':
          'Llamar a las 9 en punto de la noche',
      'Llamar el lunes a las 9 hora de Madrid': 'Llamar a las 9 hora de Madrid',
      'Llamar el lunes a las 14 UTC': 'Llamar a las 14 UTC',
      'Llamar mañana por la mañana a las 9': 'Llamar por la mañana a las 9',
      'Correr a las 9, mañana descansar': 'Correr a las 9, descansar',
      'Cenar con Ana el viernes a la noche': 'Cenar con Ana a la noche',
    });

    staysText(es, [
      'Llamar a las 9',
      'Correr a las 9 de la mañana',
      'Reunión a las 9 de la noche',
      'Llamar at 9am tomorrow',
      'Gimnasia los lunes a las 9 y viernes a las 10',
      'Gimnasia cada lunes a las 9',
      'Gimnasia a las 9 los lunes',
      'Abierto de lunes a viernes a las 9',
    ]);

    test('words after the time stay in the title', () {
      expect(read('Mañana a las 9 reunión con Ana', es), (
        DateTime(2026, 10, 29, 9),
        true,
        false,
        'reunión con Ana',
      ));
      expect(read('Llamar mañana a las 9 y comprar pan', es), (
        DateTime(2026, 10, 29, 9),
        true,
        false,
        'Llamar y comprar pan',
      ));
      expect(read('Llamar mañana a las 9 a Ana', es), (
        DateTime(2026, 10, 29, 9),
        true,
        false,
        'Llamar a Ana',
      ));
    });
  });

  group('tokens', () {
    test('the span covers the date and its time, either way round', () {
      for (final (input, language, source) in [
        ('Call Bob due Monday at 9am please', en, 'due Monday at 9am'),
        ('Call Bob at 9am on Monday please', en, 'at 9am on Monday'),
        ('Llamar el lunes a las 9 y media hoy', es, 'el lunes a las 9 y media'),
        ('Llamar a las 9 el lunes!', es, 'a las 9 el lunes!'),
      ]) {
        final t = parse(input, language).dateToken!;
        expect(t.source, source);
        expect(input.substring(t.start, t.end), source);
      }
    });

    test('spans are placed in the whole draft of a brain dump', () {
      const draft = 'Buy milk\nCall Bob Monday at 9am\nPay by friday';
      final r = parseCaptureDraft(draft, now: now);
      expect(
        [for (final t in r.tokens) draft.substring(t.start, t.end)],
        ['Monday at 9am', 'by friday'],
      );
      expect([for (final t in r.tokens) t.hasTime], [true, false]);
      expect(
        [for (final l in r.lines) l.title],
        ['Buy milk', 'Call Bob', 'Pay'],
      );
      expect(r.lines[1].deferUntil, DateTime(2026, 11, 2, 9));
    });

    test('Keep as text puts every word back and holds while typing', () {
      const typed = 'Llamar el lunes a las 9';
      final ignored = {parse(typed, es).dateToken!.key};
      for (final input in [
        typed,
        '$typed y media',
        '$typed:30',
        '$typed de la noche',
        'Ana: llamar el lunes a las 9 con Luis',
      ]) {
        final r = parse(input, es, ignored: ignored);
        expect(r.tokens, isEmpty, reason: input);
        expect(r.title, input);
      }
    });

    test('a date kept as text stays so when a time is typed beside it', () {
      final ignored = {parse('Call Bob tomorrow', en).dateToken!.key};
      for (final input in ['Call tomorrow at 9am', 'Call at 9am tomorrow']) {
        expect(parse(input, en, ignored: ignored).tokens, isEmpty);
      }
      // Another date that merely contains the same word is not affected.
      final morning = {parse('Llamar mañana', es).dateToken!.key};
      expect(
        parse(
          'Llamar el lunes a las 9 de la mañana',
          es,
          ignored: morning,
        ).hasTime,
        isTrue,
      );
    });

    test('a date and time alone are not a title', () {
      expect(read('Monday at 9am', en), (null, false, false, 'Monday at 9am'));
    });

    test('works beside sigils, whose words are never a time', () {
      final r = parse('Call Bob @phone Monday at 9am +work', en);
      expect(r.contextId, 'c-phone');
      expect(r.tagNames, ['work']);
      expect(r.deferUntil, DateTime(2026, 11, 2, 9));
      expect(r.title, 'Call Bob');
      final project = Project(
        id: 'p',
        title: 'Monday at 9am club',
        status: ProjectStatus.active,
        createdAt: now,
        updatedAt: now,
      );
      final named = parseQuickCapture(
        'Buy cake #Monday at 9am club tomorrow at 5pm',
        now: now,
        projects: [project],
      );
      expect(named.projectId, 'p');
      expect(named.deferUntil, DateTime(2026, 10, 29, 17));
      expect(named.title, 'Buy cake');
    });
  });

  test('long input is read quickly', () {
    final watch = Stopwatch()..start();
    parse('Call ${'Monday at 9 and at ' * 2000}', en);
    parse('Call at${' ' * 20000}9', en);
    parse('Call Monday${' ' * 20000}at 9', en);
    parse('${'a las 9 y media de la ' * 2000}mañana', es);
    parse('Llamar el lunes a las${' ' * 20000}9', es);
    parse('Llamar ${'mañana a las 9 y ' * 2000}', es);
    expect(watch.elapsed, lessThan(const Duration(seconds: 5)));
  });
}
