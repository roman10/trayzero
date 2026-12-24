import 'package:cleartray/application/complete_item.dart';
import 'package:cleartray/application/complete_past_appointments.dart';
import 'package:cleartray/application/next_occurrence_reminders.dart';
import 'package:cleartray/application/reconcile_item_reminders.dart';
import 'package:cleartray/application/save_item.dart';
import 'package:cleartray/application/today_widget_snapshot.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/notification_intent.dart';
import 'package:cleartray/core/notification_strings.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/recurrence/recurrence_policy.dart';
import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import '../support/zones.dart';

// ADR 0032: what the app does with a date saved in another zone — reminders,
// the next repeat, appointments that complete themselves, the widget — and
// with a moment that falls on midnight here.

void main() {
  late AppDatabase db;
  late ItemRepository items;
  late FakeClock clock;
  final may10 = DateTime(2026, 5, 10);
  final far = farZone(may10);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    clock = FakeClock(DateTime(2026, 5, 1, 9));
    items = ItemRepository(db, clock);
  });
  tearDown(() => db.close());

  Item item(
    String id,
    ItemStatus status, {
    DateTime? dueAt,
    DateTime? deferUntil,
    bool isAllDay = false,
    bool isAppointment = false,
    Recurrence? recurrence,
  }) => Item(
    id: id,
    title: id,
    status: status,
    dueAt: dueAt,
    deferUntil: deferUntil,
    isAllDay: isAllDay,
    isAppointment: isAppointment,
    recurrence: recurrence,
    createdAt: DateTime(2026, 4, 1),
    updatedAt: DateTime(2026, 4, 1),
  );

  /// Saves [i] as a device in [far] would have: its days, and its own local
  /// midnights beside them.
  Future<Item> savedFar(Item i) async {
    await items.upsert(i);
    await db.customUpdate(
      'UPDATE items SET '
      'due_at = CASE WHEN due_date IS NULL THEN due_at ELSE ? END, '
      'defer_until = CASE WHEN defer_date IS NULL THEN defer_until ELSE ? END '
      'WHERE id = ?',
      variables: [
        Variable<int>(secondsIn(far, 2026, 5, 10)),
        Variable<int>(secondsIn(far, 2026, 5, 10)),
        Variable<String>(i.id),
      ],
    );
    return (await items.getById(i.id))!;
  }

  Future<FakeNotificationScheduler> remind(Item i, DateTime now) async {
    final scheduler = FakeNotificationScheduler();
    await reconcileItemReminders(
      i,
      scheduler: scheduler,
      strings: NotificationStrings.english,
      now: now,
      leadTimeMinutes: 30,
      deferSurfaceMinutes: 9 * 60,
    );
    return scheduler;
  }

  group('reminders', () {
    test('an all-day item and a start date from another zone remind at '
        '9:00 here on their day', () async {
      final allDay = await savedFar(
        item('all-day', ItemStatus.calendar, dueAt: may10, isAllDay: true),
      );
      final deferred = await savedFar(
        item('later', ItemStatus.nextAction, deferUntil: may10),
      );
      final at9 = DateTime(2026, 5, 10, 9);
      expect(
        (await remind(allDay, clock.now())).scheduled.map((s) => s.at),
        [at9],
      );
      expect(
        (await remind(deferred, clock.now())).scheduled.map((s) => s.at),
        [at9],
      );
    });

    test('a start time that falls on midnight here fires at midnight, not '
        'at the morning hour', () async {
      await items.upsert(
        item(
          'call',
          ItemStatus.nextAction,
          deferUntil: DateTime(2026, 5, 10, 9),
        ),
      );
      await db.customUpdate(
        "UPDATE items SET defer_until = ? WHERE id = 'call'",
        variables: [Variable<int>(may10.millisecondsSinceEpoch ~/ 1000)],
      );
      final call = (await items.getById('call'))!;
      expect(call.deferIsDate, isFalse);
      expect(
        (await remind(call, clock.now())).scheduled.map((s) => s.at),
        [may10],
      );
    });
  });

  group('the next repeat', () {
    test('of a date from another zone is a date on the next day here', () async {
      final daily = await savedFar(
        item(
          'water',
          ItemStatus.calendar,
          dueAt: may10,
          isAllDay: true,
          recurrence: Recurrence.daily,
        ),
      );
      final next = nextRecurrenceOf(
        daily,
        completedAt: DateTime(2026, 5, 10, 20),
        newId: 'water-2',
      )!;
      expect(next.dueAt, DateTime(2026, 5, 11));
      expect(next.dueIsDate, isTrue);
      await items.upsert(next);
      final raw = await db
          .customSelect("SELECT due_date FROM items WHERE id = 'water-2'")
          .getSingle();
      expect(raw.data['due_date'], '2026-05-11');
    });

    test('of a moment that falls on midnight here stays a moment', () async {
      await items.upsert(
        item(
          'standup',
          ItemStatus.nextAction,
          dueAt: DateTime(2026, 5, 10, 9),
          recurrence: Recurrence.daily,
        ),
      );
      await db.customUpdate(
        "UPDATE items SET due_at = ? WHERE id = 'standup'",
        variables: [Variable<int>(may10.millisecondsSinceEpoch ~/ 1000)],
      );
      final standup = (await items.getById('standup'))!;
      final next = nextRecurrenceOf(
        standup,
        completedAt: DateTime(2026, 5, 9, 20),
        newId: 'standup-2',
      )!;
      expect(next.dueAt, DateTime(2026, 5, 11));
      expect(next.dueIsDate, isFalse);
      await items.upsert(next);
      final raw = await db
          .customSelect("SELECT due_date FROM items WHERE id = 'standup-2'")
          .getSingle();
      expect(raw.data['due_date'], isNull);
    });
  });

  test('an all-day appointment from another zone completes itself when its '
      'day is over here, not before', () async {
    await savedFar(
      item(
        'holiday',
        ItemStatus.calendar,
        dueAt: may10,
        isAllDay: true,
        isAppointment: true,
      ),
    );
    final scheduler = FakeNotificationScheduler();
    final run = CompletePastAppointments(
      items: items,
      clock: clock,
      completeItem: CompleteItem(
        items: items,
        scheduler: scheduler,
        clock: clock,
        saveItem: SaveItem(items: items, scheduler: scheduler, clock: clock),
      ),
    );
    clock.setTo(DateTime(2026, 5, 10, 23, 59));
    expect(await run(), 0);
    clock.setTo(DateTime(2026, 5, 11, 0, 1));
    expect(await run(), 1);
    final done = (await items.getById('holiday'))!;
    expect(done.completedAt, DateTime(2026, 5, 11));
    expect(done.dueAt, may10);
  });

  test("the widget's plan offers a date from another zone on its day here",
      () async {
    final allDay = await savedFar(
      item('fair', ItemStatus.calendar, dueAt: may10, isAllDay: true),
    );
    bool emptyPlan(DateTime now) => buildTodayWidgetSnapshot(
      const [],
      now,
      nextActions: const [],
      waiting: const [],
      calendar: [allDay],
    ).emptyPlan;
    expect(emptyPlan(DateTime(2026, 5, 9, 23)), isTrue);
    expect(emptyPlan(DateTime(2026, 5, 10, 0, 30)), isFalse);
  });

  test('the reminder payload for a Done from a closed app carries a date as '
      'its day', () async {
    final daily = await savedFar(
      item(
        'meds',
        ItemStatus.nextAction,
        dueAt: may10,
        recurrence: Recurrence.daily,
      ),
    );
    final seed = nextOccurrenceSeed(
      daily,
      strings: NotificationStrings.english,
      leadTimeMinutes: 0,
      deferSurfaceMinutes: 540,
    )!;
    expect(seed['due'], '2026-05-10');
    final scheduler = FakeNotificationScheduler();
    await scheduleNextOccurrenceReminders(
      NotificationPayload(
        kind: NotificationKind.due,
        itemId: 'meds',
        title: 'Due: meds',
        body: '',
        next: seed,
      ),
      tappedAt: DateTime(2026, 5, 10, 8),
      scheduler: scheduler,
    );
    // The next one is 11 May, at the morning hour here.
    expect(scheduler.scheduled.map((s) => s.at), [DateTime(2026, 5, 11, 9)]);
  });
}
