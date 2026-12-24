import 'package:cleartray/application/complete_item.dart';
import 'package:cleartray/application/convert_to_project.dart';
import 'package:cleartray/application/process_inbox_decision.dart';
import 'package:cleartray/application/save_item.dart';
import 'package:cleartray/application/trash_item.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  late AppDatabase db;
  late ItemRepository items;
  late ProjectRepository projects;
  late ProcessInboxDecisionUseCase decide;
  late FakeNotificationScheduler scheduler;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final clock = FakeClock(DateTime(2026, 5, 14, 12));
    final ids = FixedIdGenerator(['proj-1', 'roll-1']);
    items = ItemRepository(db, clock);
    projects = ProjectRepository(db);
    scheduler = FakeNotificationScheduler();
    final saveItem =
        SaveItem(items: items, scheduler: scheduler, clock: clock);
    final completeItem = CompleteItem(
      items: items,
      scheduler: scheduler,
      clock: clock,
      saveItem: saveItem,
    );
    final trashItem =
        TrashItem(items: items, scheduler: scheduler, clock: clock);
    final convertToProject = ConvertToProject(
      database: db,
      projects: projects,
      items: items,
      saveItem: saveItem,
      clock: clock,
      ids: ids,
    );
    decide = ProcessInboxDecisionUseCase(
      saveItem: saveItem,
      trashItem: trashItem,
      completeItem: completeItem,
      convertToProject: convertToProject,
    );
  });

  tearDown(() async => db.close());

  Future<Item> seed() async {
    final item = Item(
      id: 'inbox-1',
      title: 'Email Bob',
      status: ItemStatus.inbox,
      createdAt: DateTime(2026, 5, 14),
      updatedAt: DateTime(2026, 5, 14),
    );
    await items.upsert(item);
    return item;
  }

  test('Trash soft-deletes the row', () async {
    final item = await seed();
    await decide(item, const TrashDecision());
    expect((await items.getById('inbox-1'))?.status, ItemStatus.trashed);
  });

  test('Reference moves the item to the reference list', () async {
    final item = await seed();
    await decide(item, const ReferenceDecision());
    expect((await items.getById('inbox-1'))?.status, ItemStatus.reference);
  });

  test('Clarify creates and files into a section atomically', () async {
    final item = await seed();
    await decide(item, const ReferenceDecision(newSection: 'Songs'));
    expect((await db.select(db.referenceSections).getSingle()).name, 'Songs');
    expect((await db.select(db.referenceFilings).getSingle()).itemId, item.id);
    expect((await items.getById(item.id))?.status, ItemStatus.reference);
  });

  test('A failed section creation keeps the item in the inbox', () async {
    final item = await seed();
    await expectLater(decide(item, const ReferenceDecision(newSection: ' ')), throwsArgumentError);
    expect((await items.getById(item.id))?.status, ItemStatus.inbox);
  });

  test('Someday moves the item to someday', () async {
    final item = await seed();
    await decide(item, const SomedayDecision());
    expect((await items.getById('inbox-1'))?.status, ItemStatus.someday);
    expect(await db.select(db.somedayFilings).get(), isEmpty);
  });

  test('Someday files into a Someday section, created if new', () async {
    final item = await seed();
    await decide(item, const SomedayDecision(newSection: 'Travel'));
    expect((await db.select(db.somedaySections).getSingle()).name, 'Travel');
    expect(
      (await db.select(db.somedayFilings).getSingle()).sectionId,
      'travel',
    );
    expect(await db.select(db.referenceSections).get(), isEmpty);
    expect((await items.getById(item.id))?.status, ItemStatus.someday);
  });

  test('Someday files into an existing Someday section', () async {
    final item = await seed();
    await db
        .into(db.somedaySections)
        .insert(const SomedaySectionRow(id: 'travel', name: 'Travel'));
    await decide(item, const SomedayDecision(sectionId: 'travel'));
    expect(
      (await db.select(db.somedayFilings).getSingle()).itemId,
      item.id,
    );
  });

  test('DoItNow marks the item done', () async {
    final item = await seed();
    await decide(item, const DoItNowDecision());
    final fetched = await items.getById('inbox-1');
    expect(fetched?.status, ItemStatus.done);
    expect(fetched?.isTwoMin, true);
  });

  test('DoItNow on a repeating Inbox item spawns a next action, not Inbox',
      () async {
    final item = (await seed()).copyWith(
      recurrence: Recurrence.daily,
      dueAt: DateTime(2026, 5, 14, 9),
    );
    await items.upsert(item);
    final spawnedId = await decide(item, const DoItNowDecision());
    final spawned = await items.getById(spawnedId.spawnedRecurrenceId!);
    expect(spawned?.status, ItemStatus.nextAction);
    expect(spawned?.deferUntil, DateTime(2026, 5, 15, 9));
  });

  test('Waiting records who we are waiting on', () async {
    final item = await seed();
    await decide(item, const WaitingDecision('Bob'));
    final fetched = await items.getById('inbox-1');
    expect(fetched?.status, ItemStatus.waiting);
    expect(fetched?.waitingOn, 'Bob');
  });

  test('ToProject returns the new project id without creating an action', () async {
    final item = await seed();
    final result = await decide(item, const ToProjectDecision());
    expect(result.projectId, 'proj-1');
    expect(result.spawnedRecurrenceId, isNull);
    final capture = await items.getById('inbox-1');
    expect(capture?.status, ItemStatus.project);
    expect(capture?.projectId, result.projectId);
    expect(capture?.title, item.title);
    expect(await projects.getById('proj-1'), isNotNull);
  });

  test('ToCalendar sets dueAt only and leaves deferUntil clear', () async {
    final item = await seed();
    final when = DateTime(2026, 6, 1, 10);
    await decide(item, ToCalendarDecision(dueAt: when));
    final fetched = await items.getById('inbox-1');
    expect(fetched?.status, ItemStatus.calendar);
    expect(fetched?.dueAt, when);
    // A calendar item is a deadline, not a visibility-gated tickler — no
    // duplicate "Ready:" reminder.
    expect(fetched?.deferUntil, isNull);
  });

  test('ToCalendar files an appointment when asked (ADR 0016)', () async {
    final item = await seed();
    await decide(
      item,
      ToCalendarDecision(
        dueAt: DateTime(2026, 6, 1, 10),
        isAppointment: true,
      ),
    );
    expect((await items.getById('inbox-1'))!.isAppointment, isTrue);
  });

  test('ToCalendar files an all-day item at local midnight (ADR 0019)',
      () async {
    final item = await seed();
    await decide(
      item,
      ToCalendarDecision(dueAt: DateTime(2026, 6, 1), isAllDay: true),
    );
    final fetched = (await items.getById('inbox-1'))!;
    expect(fetched.isAllDay, isTrue);
    expect(fetched.dueAt, DateTime(2026, 6, 1));
  });

  test('All day on a captured date keeps its captured recurrence', () async {
    final item = (await seed()).copyWith(
      dueAt: DateTime(2026, 6, 1, 10),
      recurrence: Recurrence.weekly,
      recurrenceByWeekdays: const [DateTime.monday, DateTime.thursday],
    );
    await items.upsert(item);
    await decide(
      item,
      ToCalendarDecision(
        dueAt: DateTime(2026, 6, 1),
        keepsCapturedSchedule: true,
        isAllDay: true,
      ),
    );
    final fetched = (await items.getById('inbox-1'))!;
    expect(fetched.recurrence, Recurrence.weekly);
    expect(fetched.recurrenceByWeekdays, [DateTime.monday, DateTime.thursday]);
    expect(fetched.dueAt, DateTime(2026, 6, 1));
  });

  test(
    'ToNextAction stamps context / energy / time / project / defer',
    () async {
      final item = await seed();
      await decide(
        item,
        const ToNextActionDecision(
          details: InboxActionDetails(
            contextId: 'c1',
            energy: Energy.medium,
            priority: ActionPriority.high,
            timeEstimateMinutes: 30,
          ),
        ),
      );
      final fetched = await items.getById('inbox-1');
      expect(fetched?.status, ItemStatus.nextAction);
      expect(fetched?.contextId, 'c1');
      expect(fetched?.energy, Energy.medium);
      expect(fetched?.priority, ActionPriority.high);
      expect(fetched?.timeEstimateMinutes, 30);
    },
  );

  test('ToCalendar with a quick-pick cadence sets recurrence on the dueAt '
      'anchor', () async {
    final item = await seed();
    final when = DateTime(2026, 6, 1, 10);
    await decide(
      item,
      ToCalendarDecision(dueAt: when, recurrence: Recurrence.weekly),
    );
    final fetched = await items.getById('inbox-1');
    expect(fetched?.dueAt, when);
    expect(fetched?.recurrence, Recurrence.weekly);
  });

  test('A manually scheduled one-off clears the captured recurrence', () async {
    final captured = (await seed()).copyWith(
      dueAt: DateTime(2026, 6, 1, 10),
      recurrence: Recurrence.weekly,
      recurrenceInterval: 2,
      recurrenceByWeekdays: [DateTime.monday],
    );
    await items.upsert(captured);

    final due = DateTime(2026, 6, 3, 15);
    await decide(captured, ToCalendarDecision(dueAt: due));
    final filed = (await items.getById(captured.id))!;
    expect(filed.dueAt, due);
    expect(filed.recurrence, isNull);
    expect(filed.recurrenceInterval, 1);
    expect(filed.recurrenceByWeekdays, isEmpty);
  });

  test('ToCalendar drops the cadence when no date anchor survives', () async {
    // seed() has no dueAt; there is nothing to repeat
    // on, so the recurrence must not be persisted (anchor invariant).
    final item = await seed();
    await decide(item, const ToCalendarDecision(recurrence: Recurrence.daily));
    final fetched = await items.getById('inbox-1');
    expect(fetched?.dueAt, isNull);
    expect(fetched?.recurrence, isNull);
  });

  test('ToNextAction with defer + cadence sets recurrence', () async {
    final item = await seed();
    final when = DateTime(2026, 6, 1);
    await decide(
      item,
      ToNextActionDecision(deferUntil: when, recurrence: Recurrence.monthly),
    );
    final fetched = await items.getById('inbox-1');
    expect(fetched?.deferUntil, when);
    expect(fetched?.recurrence, Recurrence.monthly);
  });

  test('a manual defer choice can turn a captured repeat rule off', () async {
    final deadline = DateTime(2026, 6, 1, 10);
    final start = DateTime(2026, 5, 30);
    final item = (await seed()).copyWith(
      dueAt: deadline,
      recurrence: Recurrence.weekly,
      recurrenceInterval: 2,
      recurrenceByWeekdays: [DateTime.monday],
    );
    await items.upsert(item);
    await decide(
      item,
      ToNextActionDecision(deferUntil: start, replaceRecurrence: true),
    );

    final filed = (await items.getById(item.id))!;
    expect(filed.dueAt, deadline);
    expect(filed.deferUntil, start);
    expect(filed.recurrence, isNull);
    expect(filed.recurrenceInterval, 1);
    expect(filed.recurrenceByWeekdays, isEmpty);
  });

  test(
    'clearing a captured deadline without a start clears its repeat rule',
    () async {
      final item = (await seed()).copyWith(
        dueAt: DateTime(2026, 6, 1, 10),
        recurrence: Recurrence.weekly,
        recurrenceInterval: 2,
        recurrenceByWeekdays: [DateTime.monday],
      );
      await items.upsert(item);
      await decide(item, const ToNextActionDecision(clearDueAt: true));

      final filed = (await items.getById(item.id))!;
      expect(filed.dueAt, isNull);
      expect(filed.deferUntil, isNull);
      expect(filed.recurrence, isNull);
      expect(filed.recurrenceByWeekdays, isEmpty);
    },
  );

  test(
    'ToNextAction drops the cadence when there are no date anchors',
    () async {
      final item = await seed();
      await decide(
        item,
        const ToNextActionDecision(recurrence: Recurrence.weekly),
      );
      final fetched = await items.getById('inbox-1');
      expect(fetched?.deferUntil, isNull);
      expect(fetched?.recurrence, isNull);
    },
  );

  test('ToNextAction keeps a dueAt captured on the inbox item', () async {
    final item = Item(
      id: 'inbox-1',
      title: 'Email Bob',
      status: ItemStatus.inbox,
      dueAt: DateTime(2026, 6, 1, 9),
      createdAt: DateTime(2026, 5, 14),
      updatedAt: DateTime(2026, 5, 14),
    );
    await items.upsert(item);
    await decide(item, const ToNextActionDecision());
    final fetched = await items.getById('inbox-1');
    expect(fetched?.status, ItemStatus.nextAction);
    expect(fetched?.dueAt, item.dueAt);
  });

  // The captured item's reminders are Due (1) and Ready (2).
  final newDue = DateTime(2026, 6, 3, 15);
  for (final (name, decision, reminders) in <(String, ProcessingDecision, Set<int>)>[
    ('Trash', const TrashDecision(), {}),
    ('Do it now', const DoItNowDecision(), {}),
    ('Project', const ToProjectDecision(), {}),
    ('Reference', const ReferenceDecision(newSection: 'Songs'), {1, 2}),
    ('Someday', const SomedayDecision(), {1, 2}),
    ('Someday section', const SomedayDecision(newSection: 'Travel'), {1, 2}),
    ('Waiting', const WaitingDecision('Bob'), {1, 2}),
    ('Calendar', ToCalendarDecision(dueAt: newDue), {1}),
    (
      'Appointment',
      ToCalendarDecision(dueAt: newDue, isAppointment: true),
      {1},
    ),
    ('Next action', const ToNextActionDecision(clearDueAt: true), {}),
    (
      'Next action from a day',
      ToNextActionDecision(deferUntil: DateTime(2026, 5, 30)),
      {1, 2},
    ),
  ]) {
    test('$name saves first, then leaves the right reminders', () async {
      final item = (await seed()).copyWith(
        dueAt: DateTime(2026, 6, 1, 10),
        deferUntil: DateTime(2026, 5, 20),
      );
      await items.upsert(item);
      for (final salt in [1, 2, 3]) {
        scheduler.pending[notificationIdFor(item.id, salt)] = null;
      }

      final result = await decide.write(item, decision);
      expect((await items.getById(item.id))!.status, isNot(ItemStatus.inbox));
      expect(scheduler.snapshots, 0);
      expect(scheduler.scheduled, isEmpty);
      expect(scheduler.cancelled, isEmpty);

      await decide.reconcileReminders(item, result);
      final stored = (await items.getById(item.id))!;
      expect(scheduler.pending.keys.toSet(), {
        for (final salt in reminders) notificationIdFor(item.id, salt),
      }, reason: 'due ${stored.dueAt}, defer ${stored.deferUntil}');
    });
  }

  test('Do it now sets the reminders of the next occurrence', () async {
    final item = (await seed()).copyWith(
      dueAt: DateTime(2026, 6, 1, 10),
      recurrence: Recurrence.weekly,
    );
    await items.upsert(item);
    scheduler.pending[notificationIdFor(item.id, 1)] = null;

    final result = await decide(item, const DoItNowDecision());

    final next = result.spawnedRecurrenceId!;
    final ids = {for (final s in [1, 2, 3]) notificationIdFor(next, s)};
    expect(scheduler.pending, isNotEmpty);
    expect(ids, containsAll(scheduler.pending.keys));
  });
}
