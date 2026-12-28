import 'package:cleartray/core/clock.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/item_invariants.dart';
import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/zones.dart';

// ADR 0032: a date without a time is its day in every zone; a moment stays a
// moment. Values "saved in another zone" are crafted with the instant a
// device there would have stored (see test/support/zones.dart).

void main() {
  late AppDatabase db;
  late ItemRepository items;
  late ProjectRepository projects;
  final now = DateTime(2026, 5, 1, 9);
  final may10 = DateTime(2026, 5, 10);
  final far = farZone(may10);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    items = ItemRepository(db, FakeClock(now));
    projects = ProjectRepository(db);
  });
  tearDown(() => db.close());

  Future<Map<String, Object?>> rawItem(String id) async => (await db
          .customSelect(
            'SELECT due_at, due_date, defer_until, defer_date, '
            'recurrence_until, recurrence_until_date FROM items WHERE id = ?',
            variables: [Variable<String>(id)],
          )
          .getSingle())
      .data;

  Future<void> setRaw(String table, String id, Map<String, Object?> values) =>
      db.customUpdate(
        'UPDATE $table SET ${values.keys.map((c) => '$c = ?').join(', ')} '
        'WHERE id = ?',
        variables: [
          for (final v in values.values)
            v == null
                ? const Variable<String>(null)
                : v is int
                ? Variable<int>(v)
                : Variable<String>(v as String),
          Variable<String>(id),
        ],
      );

  Item item(
    String id,
    ItemStatus status, {
    DateTime? dueAt,
    bool? dueDateOnly,
    DateTime? deferUntil,
    bool isAllDay = false,
    bool isAppointment = false,
    DateTime? until,
  }) => Item(
    id: id,
    title: id,
    status: status,
    dueAt: dueAt,
    dueDateOnly: dueDateOnly,
    deferUntil: deferUntil,
    isAllDay: isAllDay,
    isAppointment: isAppointment,
    recurrence: until == null ? null : Recurrence.daily,
    recurrenceUntil: until,
    createdAt: now,
    updatedAt: now,
  );

  group('stores', () {
    test('a date as its day, with its local midnight beside it', () async {
      await items.upsert(
        item('all-day', ItemStatus.calendar, dueAt: may10, isAllDay: true),
      );
      await items.upsert(
        item(
          'next',
          ItemStatus.nextAction,
          dueAt: may10,
          deferUntil: DateTime(2026, 5, 8),
          until: DateTime(2026, 6, 30),
        ),
      );
      final seconds = may10.millisecondsSinceEpoch ~/ 1000;
      expect(await rawItem('all-day'), {
        'due_at': seconds,
        'due_date': '2026-05-10',
        'defer_until': null,
        'defer_date': null,
        'recurrence_until': null,
        'recurrence_until_date': null,
      });
      expect(await rawItem('next'), {
        'due_at': seconds,
        'due_date': '2026-05-10',
        'defer_until': DateTime(2026, 5, 8).millisecondsSinceEpoch ~/ 1000,
        'defer_date': '2026-05-08',
        'recurrence_until':
            DateTime(2026, 6, 30).millisecondsSinceEpoch ~/ 1000,
        'recurrence_until_date': '2026-06-30',
      });
    });

    test('a moment as its instant and no day, even at 12:00 AM on '
        'Calendar', () async {
      final at = DateTime(2026, 5, 10, 15, 30);
      await items.upsert(item('timed', ItemStatus.calendar, dueAt: at));
      await items.upsert(item('midnight', ItemStatus.calendar, dueAt: may10));
      expect((await rawItem('timed'))['due_date'], isNull);
      expect(
        (await rawItem('timed'))['due_at'],
        at.millisecondsSinceEpoch ~/ 1000,
      );
      expect((await rawItem('midnight'))['due_date'], isNull);
    });

    test('the time of an action that was once all day on Calendar', () async {
      await items.upsert(
        item('trip', ItemStatus.calendar, dueAt: may10, isAllDay: true),
      );
      final moved = changeItemStatus(
        (await items.getById('trip'))!,
        ItemStatus.nextAction,
      );
      expect(moved.dueIsDate, isTrue);
      await items.upsert(moved.copyWith(dueAt: DateTime(2026, 5, 10, 15)));
      final trip = (await items.getById('trip'))!;
      expect(
        (trip.isAllDay, trip.dueAt, trip.dueIsDate),
        (true, DateTime(2026, 5, 10, 15), false),
      );
      expect((await rawItem('trip'))['due_date'], isNull);
      expect(
        await items.activeReminderDates(['trip']).toList(),
        [(dueAt: DateTime(2026, 5, 10, 15), dueIsDate: false, deferUntil: null)],
      );
    });

    test('a date moved to Calendar without a new one as still that day',
        () async {
      await items.upsert(item('report', ItemStatus.nextAction, dueAt: may10));
      await items.upsert(
        changeItemStatus(
          (await items.getById('report'))!,
          ItemStatus.calendar,
        ),
      );
      expect((await rawItem('report'))['due_date'], '2026-05-10');
    });

    test("a Project's due date as its day", () async {
      await projects.upsert(
        Project(
          id: 'p',
          title: 'Move',
          status: ProjectStatus.active,
          dueAt: may10,
          createdAt: now,
          updatedAt: now,
        ),
      );
      final raw = await db
          .customSelect("SELECT due_at, due_date FROM projects WHERE id = 'p'")
          .getSingle();
      expect(raw.data, {
        'due_at': may10.millisecondsSinceEpoch ~/ 1000,
        'due_date': '2026-05-10',
      });
      await projects.updateDetails(
        'p',
        title: 'Move',
        areaId: null,
        dueAt: DateTime(2026, 5, 11),
        now: now,
      );
      expect((await projects.getById('p'))!.dueAt, DateTime(2026, 5, 11));
      expect(
        (await db
                .customSelect("SELECT due_date FROM projects WHERE id = 'p'")
                .getSingle())
            .data['due_date'],
        '2026-05-11',
      );
    });
  });

  group('saved in another zone, reads', () {
    test('an all-day item, a due date, a start date, a repeat end and a '
        'Project due date on their own days here', () async {
      await items.upsert(
        item('all-day', ItemStatus.calendar, dueAt: may10, isAllDay: true),
      );
      await items.upsert(
        item(
          'next',
          ItemStatus.nextAction,
          dueAt: may10,
          deferUntil: DateTime(2026, 5, 8),
          until: DateTime(2026, 6, 30),
        ),
      );
      await projects.upsert(
        Project(
          id: 'p',
          title: 'Move',
          status: ProjectStatus.active,
          dueAt: may10,
          createdAt: now,
          updatedAt: now,
        ),
      );
      // What a device in [far] stores: its own local midnights.
      for (final id in ['all-day', 'next']) {
        await setRaw('items', id, {'due_at': secondsIn(far, 2026, 5, 10)});
      }
      await setRaw('items', 'next', {
        'defer_until': secondsIn(far, 2026, 5, 8),
        'recurrence_until': secondsIn(far, 2026, 6, 30),
      });
      await setRaw('projects', 'p', {'due_at': secondsIn(far, 2026, 5, 10)});

      final allDay = (await items.getById('all-day'))!;
      expect(allDay.dueAt, may10);
      expect(allDay.dueIsDate, isTrue);
      final next = (await items.getById('next'))!;
      expect(next.dueAt, may10);
      expect(next.dueIsDate, isTrue);
      expect(next.deferUntil, DateTime(2026, 5, 8));
      expect(next.deferIsDate, isTrue);
      expect(next.recurrenceUntil, DateTime(2026, 6, 30));
      final project = (await projects.getById('p'))!;
      expect(project.dueAt, may10);
      expect(project.dueIsDate, isTrue);

      // An unrelated edit here touches neither the day nor its instant, so
      // sync does not send the date as changed.
      await items.upsert(allDay.copyWith(title: 'Holiday'));
      expect((await rawItem('all-day'))['due_date'], '2026-05-10');
      expect(
        (await rawItem('all-day'))['due_at'],
        secondsIn(far, 2026, 5, 10),
      );
    });

    test('a moment at UTC midnight (8 am in Singapore) stays a moment, '
        'also where it falls on midnight', () async {
      final utcMidnight = DateTime.utc(2026, 5, 10);
      final localMidnight = DateTime(2026, 5, 10);
      // Said to be a moment, as the due date picker does: under TZ=UTC this
      // is local midnight, which alone would be taken for a date.
      await items.upsert(
        item(
          'utc',
          ItemStatus.nextAction,
          dueAt: utcMidnight.toLocal(),
          dueDateOnly: false,
        ),
      );
      await items.upsert(
        item(
          'here',
          ItemStatus.nextAction,
          dueAt: DateTime(2026, 5, 10, 9),
          deferUntil: DateTime(2026, 5, 9, 9),
        ),
      );
      // Saved elsewhere at a time that is exactly midnight in this zone.
      await setRaw('items', 'here', {
        'due_at': localMidnight.millisecondsSinceEpoch ~/ 1000,
        'defer_until': localMidnight.millisecondsSinceEpoch ~/ 1000,
      });

      final utc = (await items.getById('utc'))!;
      expect(utc.dueAt, utcMidnight.toLocal());
      expect(utc.dueIsDate, isFalse);
      expect((await rawItem('utc'))['due_date'], isNull);

      final here = (await items.getById('here'))!;
      expect(here.dueAt, localMidnight);
      expect(here.dueIsDate, isFalse);
      expect(here.deferIsDate, isFalse);
      // Saving it again does not make it a date.
      await items.upsert(here.copyWith(title: 'Call Singapore'));
      expect((await rawItem('here'))['due_date'], isNull);
      expect((await rawItem('here'))['defer_date'], isNull);
      expect((await items.getById('here'))!.dueIsDate, isFalse);
    });

    test('a value from a version before the day column as that version '
        'reads it, until saved here', () async {
      await items.upsert(item('old', ItemStatus.nextAction, dueAt: may10));
      await setRaw('items', 'old', {'due_date': ''});
      final old = (await items.getById('old'))!;
      expect(old.dueAt, may10);
      expect(old.dueDateOnly, isNull);
      expect(old.dueIsDate, isTrue);
      await items.upsert(old.copyWith(title: 'Saved'));
      expect((await rawItem('old'))['due_date'], '2026-05-10');

      await setRaw('items', 'old', {
        'due_date': '',
        'due_at': DateTime(2026, 5, 10, 15).millisecondsSinceEpoch ~/ 1000,
      });
      final timed = (await items.getById('old'))!;
      expect(timed.dueIsDate, isFalse);
      await items.upsert(timed.copyWith(title: 'Saved again'));
      expect((await rawItem('old'))['due_date'], isNull);
    });
  });

  group('queries compare a date by its day here', () {
    test('an all-day appointment saved in another zone has started from '
        'its local midnight, not from that zone\'s', () async {
      await items.upsert(
        item(
          'appt',
          ItemStatus.calendar,
          dueAt: may10,
          isAllDay: true,
          isAppointment: true,
        ),
      );
      await setRaw('items', 'appt', {'due_at': secondsIn(far, 2026, 5, 10)});
      final justBefore = may10.subtract(const Duration(minutes: 1));
      expect(await items.openAppointmentsStartedBefore(justBefore), isEmpty);
      expect(
        (await items.openAppointmentsStartedBefore(
          may10.add(const Duration(minutes: 1)),
        )).map((i) => i.id),
        ['appt'],
      );
    });

    test('the past calendar of the Weekly Review takes a day by its date, '
        'and lists by local date', () async {
      final day = DateTime(2026, 5, 9);
      Future<void> done(String id, DateTime due, {String? zone}) async {
        await items.upsert(
          item(id, ItemStatus.calendar, dueAt: due, isAllDay: zone != null),
        );
        await setRaw('items', id, {
          'status': 'done',
          'previous_status': 'calendar',
          'completed_at': now.millisecondsSinceEpoch ~/ 1000,
          if (zone != null)
            'due_at': secondsIn(zone, due.year, due.month, due.day),
        });
      }

      await done('before', DateTime(2026, 5, 8), zone: far);
      await done('first', day, zone: far);
      await done('timed', DateTime(2026, 5, 9, 0, 30));
      await done('last', DateTime(2026, 5, 10), zone: far);
      final shown = await items
          .watchCompletedCalendar(from: day, to: DateTime(2026, 5, 10))
          .first;
      expect(shown.map((i) => i.id), ['first', 'timed']);
    });
  });
}
