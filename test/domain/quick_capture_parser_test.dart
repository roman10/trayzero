import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/quick_capture_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Wednesday.
  final now = DateTime(2026, 10, 28, 9, 30);
  final created = DateTime(2026, 1, 1);
  const contexts = [
    GtdContext(id: 'c-phone', name: '@phone', icon: 'label', color: 0),
    GtdContext(id: 'c-home', name: '@home', icon: 'label', color: 0),
    GtdContext(id: 'c-hobby', name: '@hobby shop', icon: 'label', color: 0),
  ];
  final projects = [
    Project(
      id: 'p-garage',
      title: 'Clean the garage',
      status: ProjectStatus.active,
      createdAt: created,
      updatedAt: created,
    ),
    Project(
      id: 'p-garden',
      title: 'Garden',
      status: ProjectStatus.active,
      createdAt: created,
      updatedAt: created,
    ),
    Project(
      id: 'p-gala',
      title: 'Gala',
      status: ProjectStatus.active,
      createdAt: created,
      updatedAt: created,
    ),
    Project(
      id: 'p-tax',
      title: 'Taxes 2026',
      status: ProjectStatus.onHold,
      createdAt: created,
      updatedAt: created,
    ),
  ];

  const tags = [
    Tag(id: 't-kitchen', name: 'Kitchen'),
    Tag(id: 't-rocks', name: 'Big Rocks'),
    Tag(id: 't-alice', name: 'Alice', isPerson: true),
  ];

  QuickCaptureParse parse(
    String input, {
    CaptureDateLanguage? dates = CaptureDateLanguage.english,
    Set<String> ignored = const {},
  }) => parseQuickCapture(
    input,
    now: now,
    contexts: contexts,
    projects: projects,
    tags: tags,
    dateLanguage: dates,
    ignored: ignored,
  );

  group('Spanish dates', () {
    QuickCaptureParse es(String input) =>
        parse(input, dates: CaptureDateLanguage.spanish);

    // now is Wednesday 28 October 2026.
    final starts = <String, DateTime>{
      'Llamar a Ana hoy': DateTime(2026, 10, 28),
      'Llamar a Ana esta noche': DateTime(2026, 10, 28),
      'Llamar a Ana mañana': DateTime(2026, 10, 29),
      'Llamar a Ana manana': DateTime(2026, 10, 29),
      'Llamar a Ana man\u0303ana': DateTime(2026, 10, 29),
      'Mañana llamar a Ana': DateTime(2026, 10, 29),
      'Llamar a Ana pasado mañana': DateTime(2026, 10, 30),
      'Llamar a Ana el viernes': DateTime(2026, 10, 30),
      'Llamar a Ana viernes': DateTime(2026, 10, 30),
      'Llamar a Ana el sábado': DateTime(2026, 10, 31),
      'Llamar a Ana el sabado': DateTime(2026, 10, 31),
      'Llamar a Ana el miércoles': DateTime(2026, 11, 4),
      'Llamar a Ana este miércoles': DateTime(2026, 10, 28),
      'Llamar a Ana el próximo lunes': DateTime(2026, 11, 2),
      'Llamar a Ana el lunes que viene': DateTime(2026, 11, 2),
      'Llamar a Ana el domingo': DateTime(2026, 11, 1),
      'Llamar a Ana la semana que viene': DateTime(2026, 11, 2),
      'Llamar a Ana la próxima semana': DateTime(2026, 11, 2),
      'Llamar a Ana el mes que viene': DateTime(2026, 11),
      'Llamar a Ana el próximo mes': DateTime(2026, 11),
      'Llamar a Ana este fin de semana': DateTime(2026, 10, 31),
      'Llamar a Ana el finde': DateTime(2026, 10, 31),
      'Llamar a Ana en 3 días': DateTime(2026, 10, 31),
      'Llamar a Ana en tres dias': DateTime(2026, 10, 31),
      'Llamar a Ana dentro de una semana': DateTime(2026, 11, 4),
      'Llamar a Ana en 2 meses': DateTime(2026, 12, 28),
      'Llamar a Ana el 15 de enero': DateTime(2027, 1, 15),
      'Llamar a Ana el 15 de enero de 2028': DateTime(2028, 1, 15),
      'Llamar a Ana 3 de septiembre': DateTime(2027, 9, 3),
      'Llamar a Ana 2026-12-01': DateTime(2026, 12, 1),
      'Llamar a Ana a partir del viernes': DateTime(2026, 10, 30),
    };
    starts.forEach((input, date) {
      test('"$input" starts then', () {
        final r = es(input);
        expect(r.deferUntil, date);
        expect(r.dueAt, isNull);
        expect(r.title.toLowerCase(), 'llamar a ana');
      });
    });

    final dues = <String, DateTime>{
      'Pagar el gas para el viernes': DateTime(2026, 10, 30),
      'Pagar el gas para mañana': DateTime(2026, 10, 29),
      'Pagar el gas vence el 15 de enero': DateTime(2027, 1, 15),
      'Pagar el gas antes del viernes': DateTime(2026, 10, 30),
      'Pagar el gas a más tardar el viernes': DateTime(2026, 10, 30),
      'Pagar el gas mañana!': DateTime(2026, 10, 29),
      'Pagar el gas mañana a más tardar': DateTime(2026, 10, 29),
      'Pagar el gas el lunes a mas tardar': DateTime(2026, 11, 2),
      'Pagar el gas el lunes a ma\u0301s tardar': DateTime(2026, 11, 2),
      'Pagar el gas el 15 de enero a más tardar': DateTime(2027, 1, 15),
      'Pagar el gas en 3 días a más tardar': DateTime(2026, 10, 31),
      'El lunes a más tardar Pagar el gas': DateTime(2026, 11, 2),
    };
    dues.forEach((input, date) {
      test('"$input" is due then', () {
        final r = es(input);
        expect(r.dueAt, date);
        expect(r.deferUntil, isNull);
        expect(r.title, 'Pagar el gas');
      });
    });

    test('words that only look like dates stay text', () {
      for (final input in [
        'Correr por la mañana',
        'Regar las plantas los lunes',
        'Regar cada lunes',
        'Notas del lunes',
        'Abierto de lunes a viernes',
        'Revisar lo del lunes pasado',
        'Quedarse hasta el viernes',
        'Llamar a Domingo',
        'Preparar el Viernes Santo',
        'Reunión en Avenida 9 de Julio',
        'Poner la lista hoy en día',
        'Comprar pan para la semana',
        'Llamar tomorrow',
        'El 31 de febrero',
      ]) {
        final r = es(input);
        expect(r.tokens, isEmpty, reason: input);
        expect(r.title, input, reason: input);
      }
    });

    // A weekday followed by "a" is a date unless it starts a range. A time
    // there belongs to the date (quick_capture_times_test.dart).
    final followed = <String, (DateTime, String)>{
      'Llamar al médico el lunes a las 9': (
        DateTime(2026, 11, 2, 9),
        'Llamar al médico',
      ),
      'Comprar alimento el viernes a las 11': (
        DateTime(2026, 10, 30, 11),
        'Comprar alimento',
      ),
      'Llamar a Ana el sábado a la 1': (
        DateTime(2026, 10, 31),
        'Llamar a Ana a la 1',
      ),
      'Llamar a Ana el lunes que viene a las 9:30': (
        DateTime(2026, 11, 2, 9, 30),
        'Llamar a Ana',
      ),
      'Cenar con Ana el viernes a la noche': (
        DateTime(2026, 10, 30),
        'Cenar con Ana a la noche',
      ),
      'Llamar a Ana viernes a mediodía': (
        DateTime(2026, 10, 30, 12),
        'Llamar a Ana',
      ),
      'Llevar el lunes a Ana al médico': (
        DateTime(2026, 11, 2),
        'Llevar a Ana al médico',
      ),
    };
    followed.forEach((input, expected) {
      test('"$input" reads the weekday', () {
        final r = es(input);
        expect(r.deferUntil, expected.$1);
        expect(r.dueAt, isNull);
        expect(r.title, expected.$2);
      });
    });

    test('a due weekday takes its time', () {
      final r = es('Pagar internet para el martes a las 18');
      expect(r.dueAt, DateTime(2026, 11, 3, 18));
      expect(r.deferUntil, isNull);
      expect(r.title, 'Pagar internet');
    });

    test('weekday ranges stay text', () {
      for (final input in [
        'Abierto lunes a viernes',
        'Abierto lunes a viernes a las 9',
        'Abierto de lunes a viernes a las 9',
        'Abierto lunes a sábados',
        'Abierto miércoles a sa\u0301bado',
        'Abierto lunes al viernes',
        'Abierto de lunes a jueves y sábado a las 9',
      ]) {
        final r = es(input);
        expect(r.tokens, isEmpty, reason: input);
        expect(r.title, input, reason: input);
      }
    });

    test('every weekday of a habit stays text', () {
      for (final input in [
        'Gimnasia cada lunes, miércoles y viernes',
        'Gimnasia los lunes, miércoles y viernes',
        'Gimnasia todos los lunes, miercoles, y viernes',
        'Gimnasia los lunes, mie\u0301rcoles y viernes',
        'Gimnasia los lunes y miércoles',
        'Gimnasia cada lunes o jueves',
        'Gimnasia cada lunes e viernes',
        'Gimnasia cada lunes/miércoles/viernes',
        'Gimnasia los sábados, domingos y lunes',
        'Gimnasia los lunes, miércoles y viernes a las 9',
        'Gimnasia los lunes a las 9 y viernes a las 10',
        'Gimnasia los lunes a las 9 de la mañana y viernes a las 10',
        'Gimnasia los lunes por la tarde y viernes a la noche',
        'Gimnasia los lunes a las 9 y media y viernes a las 10',
        'Gimnasia los lunes de 9 a 10 y viernes al mediodía',
        'Los lunes, miércoles y viernes regar',
        // The same without "cada" or "los".
        'Gimnasia lunes, miércoles y viernes',
        'Gimnasia lunes y jueves',
        'Gimnasia lunes/jueves',
        'Gimnasia lunes, mie\u0301rcoles, o sa\u0301bados',
        'Gimnasia lunes ni jueves',
        'Gimnasia lunes a las 9 y viernes a las 10',
        'Gimnasia lunes a las 9 y media, jueves a las 10',
        'Gimnasia lunes por la tarde y viernes al mediodía',
        'Gimnasia lunes de 9 a 10 y viernes a la 1',
        'Gimnasia los días lunes y jueves',
        'Pasar las notas del lunes y martes',
        'Llamar el lunes, viernes y sábado',
        'Lunes y jueves regar',
      ]) {
        final r = es(input);
        expect(r.tokens, isEmpty, reason: input);
        expect(r.title, input, reason: input);
      }
    });

    test('a long list of weekdays with times is read quickly', () {
      final watch = Stopwatch()..start();
      es('${'lunes a las 9 y martes, ' * 100}viernes');
      es('los ${'lunes a las 9 y martes, ' * 100}viernes');
      es('${'lunes a las 9 de la noche por la tarde ' * 500}y viernes');
      es('${'el lunes a las 9 a más ' * 500}tardar');
      es('${'todos el ' * 1000}lunes');
      es('Llamar a todos${' ' * 20000}el lunes');
      es('Pagar mañana${' ' * 20000}a más');
      expect(watch.elapsed, lessThan(const Duration(seconds: 5)));
    });

    test('a date beside a habit still counts', () {
      final cases = <String, (DateTime, String)>{
        'Gimnasia los lunes y viernes a partir de mañana': (
          DateTime(2026, 10, 29),
          'Gimnasia los lunes y viernes',
        ),
        'Regar los lunes, llamar a Ana el viernes': (
          DateTime(2026, 10, 30),
          'Regar los lunes, llamar a Ana',
        ),
        'Regar los lunes, el viernes llamar a Ana': (
          DateTime(2026, 10, 30),
          'Regar los lunes, llamar a Ana',
        ),
        'Llamar el lunes, pagar mañana': (
          DateTime(2026, 11, 2),
          'Llamar, pagar mañana',
        ),
        // Another task, or a day with its own article, makes no list.
        'Llamar el lunes y pagar el martes': (
          DateTime(2026, 11, 2),
          'Llamar y pagar el martes',
        ),
        'Llamar el lunes y el martes': (
          DateTime(2026, 11, 2),
          'Llamar y el martes',
        ),
        'Llamar el lunes, el martes y miércoles descansar': (
          DateTime(2026, 11, 2),
          'Llamar, el martes y miércoles descansar',
        ),
        'Pagar el lunes que viene, viernes descansar': (
          DateTime(2026, 11, 2),
          'Pagar, viernes descansar',
        ),
        'Llevar el lunes a Ana al médico, viernes descansar': (
          DateTime(2026, 11, 2),
          'Llevar a Ana al médico, viernes descansar',
        ),
      };
      cases.forEach((input, expected) {
        final r = es(input);
        expect(r.deferUntil, expected.$1, reason: input);
        expect(r.title, expected.$2, reason: input);
      });
    });

    test('everyone on a day is a date, not a habit', () {
      final cases = <String, (DateTime, String)>{
        'Llamar a todos el lunes': (DateTime(2026, 11, 2), 'Llamar a todos'),
        'Escribir a todas mañana': (DateTime(2026, 10, 29), 'Escribir a todas'),
        'Escribir a todas el sa\u0301bado': (
          DateTime(2026, 10, 31),
          'Escribir a todas',
        ),
      };
      cases.forEach((input, expected) {
        final r = es(input);
        expect(r.deferUntil, expected.$1, reason: input);
        expect(r.title, expected.$2, reason: input);
      });
      for (final input in [
        'Correr todos los lunes',
        'Correr todas las mañanas',
        'Descansar todo el lunes',
        'Descansar toda la semana',
        'Descansar toda mañana',
        'Correr todos lunes',
      ]) {
        final r = es(input);
        expect(r.tokens, isEmpty, reason: input);
        expect(r.title, input, reason: input);
      }
    });

    test('an exclamation is not a due date', () {
      final r = es('¡Llamar hoy!');
      expect(r.deferUntil, DateTime(2026, 10, 28));
      expect(r.dueAt, isNull);
    });

    test('works beside sigils', () {
      final r = es('Pagar el gas para el viernes @phone');
      expect(r.contextId, 'c-phone');
      expect(r.dueAt, DateTime(2026, 10, 30));
      expect(r.title, 'Pagar el gas');
    });

    test('follows the app language', () {
      expect(CaptureDateLanguage.ofLocale('es'), CaptureDateLanguage.spanish);
      expect(
        CaptureDateLanguage.ofLocale('es_AR'),
        CaptureDateLanguage.spanish,
      );
      expect(CaptureDateLanguage.ofLocale('en'), CaptureDateLanguage.english);
      expect(CaptureDateLanguage.ofLocale('de'), isNull);
    });
  });

  group('dates', () {
    final cases = <String, DateTime>{
      'Call mom today': DateTime(2026, 10, 28),
      'Call mom tonight': DateTime(2026, 10, 28),
      'Call mom tomorrow': DateTime(2026, 10, 29),
      'Call mom tmrw': DateTime(2026, 10, 29),
      'Call mom on friday': DateTime(2026, 10, 30),
      'Call mom Wednesday': DateTime(2026, 11, 4),
      'Call mom next wednesday': DateTime(2026, 11, 4),
      'Call mom this wednesday': DateTime(2026, 10, 28),
      'Call mom monday': DateTime(2026, 11, 2),
      'Call mom next week': DateTime(2026, 11, 2),
      'Call mom next month': DateTime(2026, 11, 1),
      'Call mom this weekend': DateTime(2026, 10, 31),
      'Call mom in 3 days': DateTime(2026, 10, 31),
      'Call mom in a week': DateTime(2026, 11, 4),
      'Call mom in 2 weeks': DateTime(2026, 11, 11),
      'Call mom in 4 months': DateTime(2027, 2, 28),
      'Call mom Nov 3': DateTime(2026, 11, 3),
      'Call mom oct 28th': DateTime(2026, 10, 28),
      'Call mom 3 March': DateTime(2027, 3, 3),
      'Call mom 3rd of march 2028': DateTime(2028, 3, 3),
      'Call mom january 5, 2027': DateTime(2027, 1, 5),
      'Call mom 2026-12-24': DateTime(2026, 12, 24),
    };
    cases.forEach((input, expected) {
      test(input, () {
        final r = parse(input);
        expect(r.deferUntil, expected);
        expect(r.dueAt, isNull);
        expect(r.title, 'Call mom');
      });
    });

    group('weekday abbreviations', () {
      final abbreviated = <String, DateTime>{
        'Call mom fri': DateTime(2026, 10, 30),
        'Call mom Fri': DateTime(2026, 10, 30),
        'Call mom on fri': DateTime(2026, 10, 30),
        'Call mom tue': DateTime(2026, 11, 3),
        'Call mom tues': DateTime(2026, 11, 3),
        'Call mom next tue': DateTime(2026, 11, 3),
        'Call mom thur': DateTime(2026, 10, 29),
        'Call mom thurs': DateTime(2026, 10, 29),
        'Call mom this thu': DateTime(2026, 10, 29),
        'Call mom next mon': DateTime(2026, 11, 2),
        'Call mom this wed': DateTime(2026, 10, 28),
        'Call mom next wed': DateTime(2026, 11, 4),
        'Call mom next sat': DateTime(2026, 10, 31),
        'Call mom this sun': DateTime(2026, 11, 1),
      };
      abbreviated.forEach((input, expected) {
        test(input, () {
          final r = parse(input);
          expect(r.deferUntil, expected);
          expect(r.dueAt, isNull);
          expect(r.title, 'Call mom');
        });
      });

      test('due, by and a trailing ! make a due date', () {
        final cases = <String, DateTime>{
          'Pay rent due fri': DateTime(2026, 10, 30),
          'Pay rent by tues': DateTime(2026, 11, 3),
          'Pay rent fri!': DateTime(2026, 10, 30),
          'Pay rent due sat': DateTime(2026, 10, 31),
          'Pay rent by sun': DateTime(2026, 11, 1),
          'Pay rent due on mon': DateTime(2026, 11, 2),
          'Pay rent due thu': DateTime(2026, 10, 29),
        };
        cases.forEach((input, expected) {
          final r = parse(input);
          expect(r.dueAt, expected, reason: input);
          expect(r.deferUntil, isNull, reason: input);
          expect(r.title, 'Pay rent', reason: input);
        });
      });

      test('abbreviations that are also words or names need a marker', () {
        for (final input in [
          'Sat down with Bob',
          'Buy a sun hat',
          'Put on sun cream',
          'Turn on sat nav',
          'Sun lounger on sale',
          'Wed anniversary gift',
          'Mon ami Pierre visits',
          "C'mon, finish the deck",
          'Call Thu about dinner',
          'Check on Thu',
          'Buy fries',
          'Fix the friction hinge',
          'Watch Tuesdays show',
          'Tag +fri and #tue',
        ]) {
          expect(parse(input).dateToken, isNull, reason: input);
        }
      });

      test('a marked abbreviation still leaves earlier words alone', () {
        final r = parse('Sat down with Bob, follow up next sat');
        expect(r.deferUntil, DateTime(2026, 10, 31));
        expect(r.title, 'Sat down with Bob, follow up');
      });
    });

    test('a month/day already past rolls to next year', () {
      expect(parse('Renew passport Jan 2').deferUntil, DateTime(2027, 1, 2));
    });

    test('in N months clamps to the end of a short month', () {
      final r = parseQuickCapture(
        'Pay in 1 month',
        now: DateTime(2026, 1, 31),
      );
      expect(r.deferUntil, DateTime(2026, 2, 28));
    });

    test('due, by and a trailing ! make a due date', () {
      for (final input in [
        'Submit report due friday',
        'Submit report by friday',
        'Submit report friday!',
        'Submit report due on friday',
      ]) {
        final r = parse(input);
        expect(r.dueAt, DateTime(2026, 10, 30), reason: input);
        expect(r.deferUntil, isNull, reason: input);
        expect(r.title, 'Submit report', reason: input);
      }
    });

    test('invalid calendar dates are not recognized', () {
      final r = parse('Party Feb 30');
      expect(r.tokens, isEmpty);
      expect(r.title, 'Party Feb 30');
      expect(parse('Ship 2026-13-01').tokens, isEmpty);
    });

    test('only the first date is applied; later ones stay as text', () {
      final r = parse('Move meeting from monday to friday');
      expect(r.deferUntil, DateTime(2026, 11, 2));
      expect(r.title, 'Move meeting from to friday');
    });

    test('words containing date keywords are left alone', () {
      for (final input in [
        'Watch Mondays show',
        'Fix todays build',
        'Prep tomorrow’s slides',
        'Prep tomorrow\'s slides',
        'Maybe call Sunday school',
        'Buy may flowers',
        'Visit the 2026 expo',
      ]) {
        final r = parse(input);
        if (input == 'Maybe call Sunday school') {
          // A real weekday word is recognized; the chip lets the user undo it.
          expect(r.tokens, hasLength(1));
          continue;
        }
        expect(r.tokens, isEmpty, reason: input);
        expect(r.title, input, reason: input);
      }
    });

    test('dates are not parsed when disabled (non-English UI)', () {
      final r = parse('Anruf tomorrow @phone', dates: null);
      expect(r.deferUntil, isNull);
      expect(r.contextId, 'c-phone');
      expect(r.title, 'Anruf tomorrow');
    });

    test('a non-English title without sigils is never changed', () {
      for (final input in [
        'Morgen Mama anrufen',
        '明日 牛乳を買う',
        'Позвонить маме завтра',
        'Llamar a mamá mañana',
      ]) {
        final r = parse(input, dates: null);
        expect(r.tokens, isEmpty);
        expect(r.title, input);
      }
    });

    test('spans cover the recognized source text', () {
      final r = parse('Pay rent due tomorrow please');
      final t = r.dateToken!;
      expect('Pay rent due tomorrow please'.substring(t.start, t.end),
          'due tomorrow');
      expect(r.title, 'Pay rent please');
    });
  });

  group('contexts', () {
    test('exact and prefix matches, case-insensitive', () {
      expect(parse('Call Bob @phone').contextId, 'c-phone');
      expect(parse('Call Bob @PHONE').contextId, 'c-phone');
      expect(parse('Call Bob @ph').contextId, 'c-phone');
      expect(parse('Call Bob @ph').title, 'Call Bob');
    });

    test('ambiguous prefixes and unknown names are left as text', () {
      final r = parse('Fix @ho sink');
      expect(r.contextId, isNull);
      expect(r.title, 'Fix @ho sink');
      expect(parse('Ask @unknown').tokens, isEmpty);
    });

    test('names with spaces match without them', () {
      expect(parse('Buy glue @hobbyshop').contextId, 'c-hobby');
    });

    test('email addresses are not contexts', () {
      final r = parse('Email bob@phone.com');
      expect(r.tokens, isEmpty);
    });
  });

  group('projects', () {
    test('matches active projects ignoring case, spaces and punctuation', () {
      expect(parse('Sweep #cleanthegarage').projectId, 'p-garage');
      expect(parse('Sweep #clean').projectId, 'p-garage');
      expect(parse('Plant #garden').projectId, 'p-garden');
    });

    test('longest complete project name wins without consuming later text', () {
      final beds = projects.first.copyWith(title: 'Garden beds');
      final spring = projects.last.copyWith(
        title: 'Garden beds for spring',
        status: ProjectStatus.active,
      );
      QuickCaptureParse garden(String text) => parseQuickCapture(
        text,
        now: now,
        projects: [...projects, beds, spring],
        tags: tags,
      );
      final r = garden(
        'Compare mulch #GARDEN beds for spring +kitchen tomorrow',
      );
      expect(r.title, 'Compare mulch');
      expect(r.projectId, spring.id);
      expect(r.tagNames, ['Kitchen']);
      expect(r.deferUntil, isNotNull);
      expect(
        garden('Compare mulch #Garden beds outside').title,
        'Compare mulch outside',
      );
      expect(garden('Compare mulch #Garden bedspread').projectId, 'p-garden');
      expect(
        garden('Compare mulch #Garden bedspread').title,
        'Compare mulch bedspread',
      );
    });

    test('a literal project title can include emoji and punctuation', () {
      final project = projects.first.copyWith(title: '🌱 Garden (spring)');
      final result = parseQuickCapture(
        'Compare mulch #🌱 Garden (spring) tomorrow',
        now: now,
        projects: [project],
      );
      expect(result.projectId, project.id);
      expect(result.title, 'Compare mulch');
      expect(result.deferUntil, isNotNull);
    });

    test('duplicate complete names keep their full span until selected', () {
      final options = [
        projects.first.copyWith(title: 'Garden beds', areaId: 'home'),
        projects[2].copyWith(title: 'Garden beds', areaId: 'school'),
        projects[1],
      ];
      const draft = 'Compare mulch #Garden beds';
      final prompt = parseQuickCapture(draft, now: now, projects: options);
      expect(prompt.title, draft);
      expect(prompt.projectPrompt!.source, '#Garden beds');
      expect(prompt.projectPrompt!.choices, options.take(2).toList());
      final picked = parseQuickCapture(
        draft,
        now: now,
        projects: options,
        selectedProject: (source: '#Garden beds', id: options[1].id),
      );
      expect(picked.projectId, options[1].id);
      expect(picked.title, 'Compare mulch');
      expect(
        parseQuickCapture(
          draft,
          now: now,
          projects: options,
          ignored: {picked.tokens.single.key},
        ).title,
        draft,
      );
    });

    test('a unique word start matches ("#garage" → "Clean the garage")', () {
      expect(parse('Sweep #garage').projectId, 'p-garage');
      expect(parse('Sweep #the').projectId, 'p-garage');
    });

    test('exact beats prefix; ambiguous prefixes do not match', () {
      expect(parse('Book #gala').projectId, 'p-gala');
      expect(parse('Book #ga').projectId, isNull);
    });

    test('single-character prefixes and inactive projects do not match', () {
      expect(parse('Do #c').projectId, isNull);
      expect(parse('File #taxes2026').projectId, isNull);
      expect(parse('Fix bug #123').title, 'Fix bug #123');
    });
  });

  test('everything together', () {
    final r = parse('Call Bob about tiles @phone #garage tomorrow!');
    expect(r.title, 'Call Bob about tiles');
    expect(r.contextId, 'c-phone');
    expect(r.projectId, 'p-garage');
    expect(r.dueAt, DateTime(2026, 10, 29));
    expect(r.tokens.map((t) => t.kind), [
      CaptureTokenKind.context,
      CaptureTokenKind.project,
      CaptureTokenKind.date,
    ]);
  });

  test('ignored tokens stay as text and block overlapping matches', () {
    final first = parse('Call Bob due tomorrow');
    final ignored = {first.dateToken!.key};
    final r = parse('Call Bob due tomorrow', ignored: ignored);
    expect(r.tokens, isEmpty);
    expect(r.title, 'Call Bob due tomorrow');
    // Still ignored while the user keeps typing around it.
    final more = parse('Call Bob due tomorrow at noon', ignored: ignored);
    expect(more.tokens, isEmpty);
  });

  test('a title made only of tokens is not blanked', () {
    final r = parse('tomorrow @phone');
    expect(r.tokens, isEmpty);
    expect(r.title, 'tomorrow @phone');
  });

  test('punctuation around removed tokens is tidied', () {
    expect(parse('Call Bob, tomorrow').title, 'Call Bob');
    expect(parse('Tomorrow: renew permit').title, 'renew permit');
  });

  group('tags', () {
    test('+word matches an existing tag ignoring case and punctuation', () {
      final r = parse('Ask about the budget +alice +big-rocks');
      expect(r.title, 'Ask about the budget');
      expect(r.tokens.map((t) => (t.kind, t.tagId, t.tagName)), [
        (CaptureTokenKind.tag, 't-alice', 'Alice'),
        (CaptureTokenKind.tag, 't-rocks', 'Big Rocks'),
      ]);
      expect(r.tagNames, ['Alice', 'Big Rocks']);
    });

    test('an unknown word becomes a new tag; no prefix matching', () {
      final r = parse('Buy filters +kit +groceries');
      expect(r.title, 'Buy filters');
      expect(r.tokens.map((t) => (t.tagId, t.tagName)), [
        (null, 'kit'),
        (null, 'groceries'),
      ]);
    });

    test('a repeated tag is attached once; the repeat stays text', () {
      final r = parse('Wipe +Kitchen counters +kitchen');
      expect(r.tagNames, ['Kitchen']);
      expect(r.title, 'Wipe counters +kitchen');
    });

    test('a + inside a word, before a digit, or after a sigil is text', () {
      for (final input in [
        'Learn C++ basics',
        'Call +44 20 7946 0000',
        'Score 3+2',
        'Email a+b@example.com',
      ]) {
        expect(parse(input).tokens, isEmpty, reason: input);
      }
    });

    test('date words after + are a tag, not a date', () {
      final r = parse('Plan +tomorrow');
      expect(r.deferUntil, isNull);
      expect(r.tagNames, ['tomorrow']);
    });

    test('works beside @context, #project, and a date', () {
      final r = parse('Paint shelf @home #garage +kitchen friday');
      expect(r.title, 'Paint shelf');
      expect(r.contextId, 'c-home');
      expect(r.projectId, 'p-garage');
      expect(r.tagNames, ['Kitchen']);
      expect(r.deferUntil, DateTime(2026, 10, 30));
    });

    test('Keep as text leaves the word in the title', () {
      final first = parse('Fix tap +kitchen');
      final r = parse('Fix tap +kitchen', ignored: {first.tokens.single.key});
      expect(r.tokens, isEmpty);
      expect(r.title, 'Fix tap +kitchen');
    });

    test('a trailing hyphen is not part of the tag', () {
      expect(parse('Sort +house- stuff').tagNames, ['house']);
    });
  });
}
