import 'dart:async';

import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/features/process/edit_captured_sheet.dart';
import 'package:cleartray/features/process/process_inbox_screen.dart';
import 'package:cleartray/features/projects/project_detail_screen.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

/// Fails every write, to exercise the screen's error path.
class _FailingItems extends ItemRepository {
  _FailingItems(super.db, super.clock);

  @override
  Future<void> upsert(Item item) => throw StateError('disk full');
}

class _BrokenScheduler extends FakeNotificationScheduler {
  @override
  Future<List<PendingNotification>> getPendingNotifications() =>
      throw StateError('plugin boom');

  @override
  Future<void> cancel(int id) => throw StateError('plugin boom');
}

/// Holds every write until [gate] completes, to observe a decision mid-save.
class _GatedItems extends ItemRepository {
  _GatedItems(super.db, super.clock);

  final gate = Completer<void>();

  @override
  Future<void> upsert(Item item) async {
    await gate.future;
    await super.upsert(item);
  }
}

Future<void> _tapStep(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

/// Opens the Calendar picker on the item's own date and keeps it
/// (issue #16): OK on the date, then OK on the time unless [allDay].
Future<void> _keepDateOnCalendar(
  WidgetTester tester, {
  bool allDay = false,
}) async {
  await _tapStep(tester, find.text('On a specific day or time'));
  await _tapStep(tester, find.text('OK'));
  if (!allDay) await _tapStep(tester, find.text('OK'));
}

Future<void> _reachTimingStep(WidgetTester tester) async {
  for (final label in [
    'Yes — there is something to do',
    'No — keep clarifying',
    "No — it's on me",
    'Yes — single next action',
  ]) {
    await _tapStep(tester, find.text(label));
  }
}

void main() {
  late TestEnv env;
  late ItemRepository items;

  setUp(() async {
    env = await TestEnv.create(now: DateTime(2026, 5, 14, 9));
    items = ItemRepository(env.db, env.clock);
  });
  tearDown(() => env.dispose());

  testWidgets('waits for the inbox before announcing Inbox zero', (
    tester,
  ) async {
    final inbox = StreamController<List<Item>>();
    addTearDown(inbox.close);
    await pumpApp(
      tester,
      const ProcessInboxScreen(),
      env: env,
      extraOverrides: [inboxItemsProvider.overrideWith((_) => inbox.stream)],
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Inbox zero!'), findsNothing);

    inbox.add([anItem(id: 'queued', title: 'Add a dentist reminder')]);
    await tester.pump();
    expect(find.text('Add a dentist reminder'), findsOneWidget);
    expect(find.text('Inbox zero!'), findsNothing);
  });

  testWidgets('shows inbox-zero empty state when nothing to clarify', (
    tester,
  ) async {
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Inbox zero!'), findsOneWidget);
    expect(find.text('There is nothing to clarify.'), findsOneWidget);
    expect(find.text('Back'), findsOneWidget);
  });

  testWidgets('renders the first captured item with the actionable step', (
    tester,
  ) async {
    await items.upsert(anItem(id: 'a', title: 'Call the dentist'));
    await items.upsert(anItem(id: 'b', title: 'Buy milk'));

    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Call the dentist'), findsOneWidget);
    expect(find.text('New section…'), findsOneWidget);
    expect(find.text('CAPTURED'), findsOneWidget);
    expect(find.text('Is this actionable?'), findsOneWidget);
    expect(find.text('Step 1 of 6'), findsOneWidget);
    expect(find.text('2 left'), findsOneWidget);
  });

  testWidgets('Clarify identifies same-title captures before filing each one', (
    tester,
  ) async {
    final areas = AreaRepository(env.db);
    for (final name in ['School', 'Home']) {
      await areas.upsert(Area(id: name, name: name));
    }
    await ProjectRepository(env.db).upsert(
      Project(
        id: 'fair',
        title: 'School fair',
        areaId: 'School',
        status: ProjectStatus.active,
        createdAt: env.clock.now(),
        updatedAt: env.clock.now(),
      ),
    );
    for (final id in ['inherited', 'override']) {
      await items.upsert(
        anItem(
          id: id,
          title: 'Check receipt',
          projectId: 'fair',
        ).copyWith(areaId: id == 'override' ? 'Home' : null),
      );
    }
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    expect(find.text('School fair · School'), findsOneWidget);
    await tester.tap(find.text('No — keep as reference'));
    await tester.pumpAndSettle();
    expect(find.text('School fair · Home'), findsOneWidget);
    expect((await items.getById('inherited'))!.status, ItemStatus.reference);
    expect((await items.getById('override'))!.status, ItemStatus.inbox);
  });

  testWidgets('Trash decision removes the item from the inbox', (tester) async {
    await items.upsert(anItem(id: 'a', title: 'Junk thought'));

    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.text('Trash'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Trash soft-deletes (so Undo works); the row is purged after the snackbar.
    expect((await items.getById('a'))!.status, ItemStatus.trashed);
    expect(find.text('Inbox zero!'), findsOneWidget);
    expect(find.textContaining('trashed 1'), findsOneWidget);
  });

  testWidgets(
    'with sections, reference asks: cancel, file to a section, undo',
    (tester) async {
      await items.upsert(anItem(id: 'a', title: 'Teardrop'));
      await env.db
          .into(env.db.referenceSections)
          .insert(const ReferenceSectionRow(id: 'songs', name: 'Songs'));
      await pumpApp(tester, const ProcessInboxScreen(), env: env);
      await tester.pumpAndSettle();
      // One button, no adjacent unsectioned shortcut to tap by mistake.
      expect(find.text('New section…'), findsNothing);
      await tester.tap(find.text('No — keep as reference'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect((await items.getById('a'))!.status, ItemStatus.inbox);
      await tester.tap(find.text('No — keep as reference'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Songs'));
      await tester.pumpAndSettle();
      expect(
        (await env.db.select(env.db.referenceFilings).getSingle()).sectionId,
        'songs',
      );
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(await env.db.select(env.db.referenceFilings).get(), isEmpty);
      expect((await items.getById('a'))!.status, ItemStatus.inbox);
    },
  );

  testWidgets('with sections, Unfiled files the reference unsectioned', (
    tester,
  ) async {
    await items.upsert(anItem(id: 'a', title: 'Teardrop'));
    await env.db
        .into(env.db.referenceSections)
        .insert(const ReferenceSectionRow(id: 'songs', name: 'Songs'));
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await tester.tap(find.text('No — keep as reference'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unfiled'));
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.status, ItemStatus.reference);
    expect(await env.db.select(env.db.referenceFilings).get(), isEmpty);
    expect(await env.db.select(env.db.referenceSections).get(), hasLength(1));
  });

  testWidgets('New section… names the first section and files into it', (
    tester,
  ) async {
    await items.upsert(anItem(id: 'a', title: 'Teardrop'));
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await tester.tap(find.text('New section…'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Songs');
    await tester.pump();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.status, ItemStatus.reference);
    expect(
      (await env.db.select(env.db.referenceFilings).getSingle()).sectionId,
      'songs',
    );
  });

  testWidgets('Undo keeps an empty section the typed name already matched', (
    tester,
  ) async {
    await items.upsert(anItem(id: 'a', title: 'Teardrop'));
    await env.db
        .into(env.db.referenceSections)
        .insert(const ReferenceSectionRow(id: 'songs', name: 'Songs'));
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await tester.tap(find.text('No — keep as reference'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New section'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), ' songs ');
    await tester.pump();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(
      (await env.db.select(env.db.referenceFilings).getSingle()).sectionId,
      'songs',
    );
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.status, ItemStatus.inbox);
    expect(
      [
        for (final s in await env.db.select(env.db.referenceSections).get())
          s.id,
      ],
      ['songs'],
    );
  });

  testWidgets('reference decision files the item out of the inbox', (
    tester,
  ) async {
    await items.upsert(anItem(id: 'a', title: 'Article to keep'));

    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.text('No — keep as reference'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect((await items.getById('a'))!.status, ItemStatus.reference);
    expect(find.text('Inbox zero!'), findsOneWidget);
  });

  testWidgets('advancing through steps walks the clarify decision tree', (
    tester,
  ) async {
    await items.upsert(anItem(id: 'a', title: 'Plan trip'));

    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    // actionable -> twoMin
    await tester.tap(find.text('Yes — there is something to do'));
    await tester.pump();
    expect(find.text('Will it take less than 2 minutes?'), findsOneWidget);

    // twoMin -> delegate
    await tester.tap(find.text('No — keep clarifying'));
    await tester.pump();
    expect(find.text('Can someone else do it?'), findsOneWidget);

    // delegate -> singleStep
    await tester.tap(find.text("No — it's on me"));
    await tester.pump();
    expect(find.text('Is this a single physical action?'), findsOneWidget);
  });

  testWidgets('Calendar filing saves the chosen date, repeat and details', (
    tester,
  ) async {
    await ContextRepository(env.db).upsert(
      const GtdContext(id: 'phone', name: '@phone', icon: 'phone', color: 0),
    );
    await ProjectRepository(env.db).upsert(
      Project(
        id: 'offsite',
        title: 'Offsite',
        status: ProjectStatus.active,
        createdAt: env.clock.now(),
        updatedAt: env.clock.now(),
      ),
    );
    final due = DateTime(2026, 5, 14, 10);
    await items.upsert(anItem(id: 'a', title: 'Call the venue'));
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await _reachTimingStep(tester);

    await _tapStep(tester, find.text('On a specific day or time'));
    await _tapStep(tester, find.text('OK'));
    await _tapStep(tester, find.text('OK'));
    await _tapStep(tester, find.text('Weekly'));
    expect(find.text('Add details'), findsOneWidget);
    expect(find.textContaining('10:00'), findsOneWidget);
    expect(find.text('Weekly'), findsOneWidget);
    expect((await items.getById('a'))!.status, ItemStatus.inbox);

    await _tapStep(tester, find.widgetWithText(ChoiceChip, '@phone'));
    await _tapStep(tester, find.widgetWithText(ChoiceChip, 'Offsite'));
    await _tapStep(tester, find.byKey(const Key('more-details-toggle')));
    await _tapStep(tester, find.widgetWithText(ChoiceChip, 'High'));
    await _tapStep(tester, find.widgetWithText(ChoiceChip, '15 min'));
    await _tapStep(tester, find.text('File to calendar'));

    final filed = (await items.getById('a'))!;
    expect(filed.status, ItemStatus.calendar);
    expect(filed.dueAt, due);
    expect(filed.deferUntil, isNull);
    expect(filed.recurrence, Recurrence.weekly);
    expect(filed.contextId, 'phone');
    expect(filed.projectId, 'offsite');
    expect(filed.energy, Energy.high);
    expect(filed.timeEstimateMinutes, 15);
    // Just show up is off unless chosen (ADR 0016).
    expect(filed.isAppointment, isFalse);
    expect(env.scheduler.scheduled.map((reminder) => reminder.at), [due]);
  });

  testWidgets('the appointment door files a Calendar appointment with its '
      'date and length', (tester) async {
    await items.upsert(anItem(id: 'a', title: 'Dentist checkup'));
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();

    // With Yes, above the "No" answers.
    final door = find.text('Appointment or event to attend');
    expect(
      tester.getTopLeft(door).dy,
      lessThan(tester.getTopLeft(find.byType(Divider).first).dy),
    );
    await _tapStep(tester, door);
    await _tapStep(tester, find.text('OK'));
    await _tapStep(tester, find.text('OK'));
    await _tapStep(tester, find.text("Doesn't repeat"));

    expect(find.text('Add details'), findsOneWidget);
    expect(find.text('Step 2 of 2'), findsOneWidget);
    // Clarify says what happens; the switch is only in the item editor.
    expect(find.byKey(const Key('process-appointment-switch')), findsNothing);
    expect(find.byKey(const Key('process-appointment-note')), findsOneWidget);
    expect(find.text('Done when it’s over'), findsOneWidget);
    // The length sits with the date, as Calendar lengths.
    final length = find.byKey(const Key('process-calendar-length'));
    expect(
      find.descendant(of: length, matching: find.text('3 h')),
      findsOneWidget,
    );
    await _tapStep(
      tester,
      find.descendant(of: length, matching: find.text('30 min')),
    );
    // Energy and Priority aren't offered for an appointment.
    await _tapStep(tester, find.byKey(const Key('more-details-toggle')));
    expect(find.text('Energy'), findsNothing);
    expect(find.text('Time estimate'), findsOneWidget);
    await _tapStep(tester, find.text('File to calendar'));

    final filed = (await items.getById('a'))!;
    expect(filed.status, ItemStatus.calendar);
    expect(filed.isAppointment, isTrue);
    // The time picker offers the next whole hour after the 9:00 clock.
    expect(filed.dueAt, DateTime(2026, 5, 14, 10));
    expect(filed.timeEstimateMinutes, 30);
    expect(filed.energy, isNull);
  });

  testWidgets('an appointment keeps an Energy it arrived with', (tester) async {
    await items.upsert(
      anItem(id: 'a', title: 'Dentist checkup').copyWith(energy: Energy.low),
    );
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await _tapStep(tester, find.text('Appointment or event to attend'));
    await _tapStep(tester, find.text('OK'));
    await _tapStep(tester, find.text('OK'));
    await _tapStep(tester, find.text("Doesn't repeat"));

    final low = find.widgetWithText(ChoiceChip, 'Low');
    await tester.ensureVisible(low);
    expect(tester.widget<ChoiceChip>(low).selected, isTrue);
    await _tapStep(tester, find.text('File to calendar'));
    final filed = (await items.getById('a'))!;
    expect(filed.isAppointment, isTrue);
    expect(filed.energy, Energy.low);
  });

  testWidgets('Back from appointment details is the first question; the '
      'day path then files a day-specific action', (tester) async {
    await items.upsert(anItem(id: 'a', title: 'Call the venue'));
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await _tapStep(tester, find.text('Appointment or event to attend'));
    await _tapStep(tester, find.text('OK'));
    await _tapStep(tester, find.text('OK'));
    await _tapStep(tester, find.text("Doesn't repeat"));
    await _tapStep(tester, find.byTooltip('Previous step'));

    expect(find.text('Is this actionable?'), findsOneWidget);
    expect(find.text('Step 1 of 6'), findsOneWidget);
    await _reachTimingStep(tester);
    expect(find.text('Step 5 of 6'), findsOneWidget);
    await _keepDateOnCalendar(tester);
    await _tapStep(tester, find.text("Doesn't repeat"));
    expect(find.byKey(const Key('process-appointment-note')), findsNothing);
    await _tapStep(tester, find.text('File to calendar'));

    final filed = (await items.getById('a'))!;
    expect(filed.status, ItemStatus.calendar);
    expect(filed.isAppointment, isFalse);
  });

  testWidgets('Length Other takes a number of minutes in Clarify', (
    tester,
  ) async {
    await items.upsert(anItem(id: 'a', title: 'Workshop'));
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await _reachTimingStep(tester);
    await _keepDateOnCalendar(tester);
    await _tapStep(tester, find.text("Doesn't repeat"));

    await _tapStep(tester, find.byKey(const Key('calendar-length-other')));
    await tester.enterText(
      find.byKey(const Key('calendar-length-minutes')),
      '150',
    );
    await tester.pump();
    await _tapStep(tester, find.widgetWithText(FilledButton, 'OK'));
    expect(find.widgetWithText(ChoiceChip, '2 h 30 min'), findsOneWidget);
    await _tapStep(tester, find.text('File to calendar'));
    expect((await items.getById('a'))!.timeEstimateMinutes, 150);
  });

  testWidgets('the next action Repeat row needs a date, then repeats it', (
    tester,
  ) async {
    await items.upsert(anItem(id: 'a', title: 'Water the plants'));
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await _reachTimingStep(tester);
    await _tapStep(tester, find.text('Available now'));

    final repeat = find.byKey(const Key('process-repeat'));
    expect(tester.widget<ListTile>(repeat).enabled, isFalse);
    expect(
      find.descendant(
        of: repeat,
        matching: find.textContaining('Add a Due or Defer date above'),
      ),
      findsOneWidget,
    );

    await _tapStep(tester, find.text('Due by'));
    await _tapStep(tester, find.text('15'));
    await _tapStep(tester, find.text('OK'));
    expect(tester.widget<ListTile>(repeat).enabled, isTrue);
    await _tapStep(tester, repeat);
    await _tapStep(tester, find.text('Weekly'));
    expect(
      find.descendant(of: repeat, matching: find.text('Weekly')),
      findsOneWidget,
    );
    await _tapStep(tester, find.text('File as next action'));

    final filed = (await items.getById('a'))!;
    expect(filed.status, ItemStatus.nextAction);
    expect(filed.dueAt, DateTime(2026, 5, 15));
    expect(filed.recurrence, Recurrence.weekly);
  });

  testWidgets('clearing the last date turns the Repeat row off', (
    tester,
  ) async {
    await items.upsert(
      anItem(id: 'a', title: 'Water the plants', dueAt: DateTime(2026, 5, 22)),
    );
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await _reachTimingStep(tester);
    await _tapStep(tester, find.text('Available now'));

    final repeat = find.byKey(const Key('process-repeat'));
    await _tapStep(tester, repeat);
    await _tapStep(tester, find.text('Monthly'));
    // Dismissing the sheet changes nothing.
    await _tapStep(tester, repeat);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: repeat, matching: find.text('Monthly')),
      findsOneWidget,
    );

    await _tapStep(tester, find.byTooltip('Clear date'));
    expect(tester.widget<ListTile>(repeat).enabled, isFalse);
    await _tapStep(tester, find.text('File as next action'));
    final filed = (await items.getById('a'))!;
    expect(filed.dueAt, isNull);
    expect(filed.recurrence, isNull);
  });

  testWidgets('All day files the captured Calendar date as all day', (
    tester,
  ) async {
    await items.upsert(
      anItem(
        id: 'a',
        title: 'Bank holiday',
      ).copyWith(dueAt: DateTime(2026, 5, 19, 10)),
    );
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await _reachTimingStep(tester);
    await _keepDateOnCalendar(tester);

    final toggle = find.byKey(const Key('process-all-day-switch'));
    expect(toggle, findsOneWidget);
    expect(find.text('For a day, not a time'), findsOneWidget);
    await _tapStep(tester, toggle);
    await _tapStep(tester, find.text('File to calendar'));

    final filed = (await items.getById('a'))!;
    expect(filed.status, ItemStatus.calendar);
    expect(filed.isAllDay, isTrue);
    expect(filed.dueAt, DateTime(2026, 5, 19));
    // Reminded at the morning hour instead of midnight.
    expect(
      env.scheduler.scheduled.map((reminder) => reminder.at),
      contains(DateTime(2026, 5, 19, 9)),
    );
  });

  testWidgets(
    'Captured Calendar date keeps its rule and Undo restores details',
    (tester) async {
      final due = DateTime(2026, 5, 22);
      await items.upsert(
        anItem(id: 'a', title: 'Call the venue').copyWith(
          dueAt: due,
          recurrence: Recurrence.weekly,
          recurrenceInterval: 2,
          timeEstimateMinutes: 45,
        ),
      );
      await pumpApp(tester, const ProcessInboxScreen(), env: env);
      await tester.pumpAndSettle();
      await _reachTimingStep(tester);

      await _keepDateOnCalendar(tester);
      expect(find.text('Add details'), findsOneWidget);
      expect(find.text('Every 2 weeks'), findsOneWidget);
      final estimate = find.widgetWithText(ChoiceChip, '45 min');
      expect(tester.widget<ChoiceChip>(estimate).selected, isTrue);
      await _tapStep(tester, estimate);
      await _tapStep(tester, find.text('File to calendar'));

      final filed = (await items.getById('a'))!;
      expect(filed.status, ItemStatus.calendar);
      // The day had no time, so the next whole hour was offered.
      expect(filed.dueAt, DateTime(2026, 5, 22, 10));
      expect(filed.recurrence, Recurrence.weekly);
      expect(filed.recurrenceInterval, 2);
      expect(filed.timeEstimateMinutes, isNull);

      await _tapStep(tester, find.text('Undo'));
      final restored = (await items.getById('a'))!;
      expect(restored.status, ItemStatus.inbox);
      expect(restored.dueAt, due);
      expect(restored.recurrenceInterval, 2);
      expect(restored.timeEstimateMinutes, 45);
    },
  );

  testWidgets('An imported date is the deadline of Available now (#16)', (
    tester,
  ) async {
    final due = DateTime(2026, 5, 22, 14);
    await items.upsert(
      anItem(id: 'a', title: 'Submit VAT return').copyWith(dueAt: due),
    );
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await _reachTimingStep(tester);

    // No separate one-tap Calendar choice for the date.
    expect(find.textContaining('On calendar'), findsNothing);
    expect(
      find.textContaining(RegExp(r'^Due by Fri, May 22,? 2:00\sPM$')),
      findsOneWidget,
    );
    await _tapStep(tester, find.text('Available now'));
    await _tapStep(tester, find.text('File as next action'));

    final filed = (await items.getById('a'))!;
    expect(filed.status, ItemStatus.nextAction);
    expect(filed.dueAt, due);
  });

  group('a captured start time', () {
    final start = DateTime(2026, 5, 18, 15, 30);

    Future<void> open(
      WidgetTester tester, {
      DateTime? at,
      bool? dateOnly,
      DateTime? dueAt,
    }) async {
      await items.upsert(
        anItem(id: 'a', title: 'Call Bob').copyWith(
          deferUntil: at ?? start,
          deferDateOnly: dateOnly,
          dueAt: dueAt,
        ),
      );
      await pumpApp(tester, const ProcessInboxScreen(), env: env);
      await tester.pumpAndSettle();
    }

    testWidgets('shows on "Start on" and is kept', (tester) async {
      await open(tester);
      await _reachTimingStep(tester);
      await _tapStep(
        tester,
        find.textContaining(RegExp(r'^Start on Mon, May 18,? 3:30\sPM$')),
      );
      expect(find.textContaining(RegExp(r'3:30\sPM')), findsOneWidget);
      await _tapStep(tester, find.text('File as next action'));
      final filed = (await items.getById('a'))!;
      expect(filed.status, ItemStatus.nextAction);
      expect(filed.deferUntil, start);
      expect(filed.dueAt, isNull);
      expect(env.scheduler.scheduled.map((r) => r.at), contains(start));
    });

    testWidgets('of midnight stays a time', (tester) async {
      final midnight = DateTime(2026, 5, 18);
      await open(tester, at: midnight, dateOnly: false);
      await _reachTimingStep(tester);
      await _tapStep(
        tester,
        find.textContaining(RegExp(r'^Start on Mon, May 18,? 12:00\sAM$')),
      );
      expect(find.textContaining(RegExp(r'12:00\sAM')), findsOneWidget);
      await _tapStep(tester, find.text('File as next action'));
      final filed = (await items.getById('a'))!;
      expect((filed.deferUntil, filed.deferIsDate), (midnight, false));
    });

    testWidgets('is where the Calendar opens, and leaves no start date', (
      tester,
    ) async {
      await open(tester);
      await _reachTimingStep(tester);
      await _keepDateOnCalendar(tester);
      // The date it arrived with asks for no repeat.
      expect(find.text("Doesn't repeat"), findsOneWidget);
      await _tapStep(tester, find.text('File to calendar'));
      final filed = (await items.getById('a'))!;
      expect(filed.status, ItemStatus.calendar);
      expect(filed.dueAt, start);
      expect(filed.deferUntil, isNull);
      expect(filed.isAllDay, isFalse);
      expect(env.scheduler.scheduled.map((r) => r.at), contains(start));
    });

    testWidgets('is where an appointment opens', (tester) async {
      await open(tester);
      await _tapStep(tester, find.text('Appointment or event to attend'));
      await _tapStep(tester, find.text('OK'));
      await _tapStep(tester, find.text('OK'));
      await _tapStep(tester, find.text('File to calendar'));
      final filed = (await items.getById('a'))!;
      expect(filed.isAppointment, isTrue);
      expect(filed.dueAt, start);
      expect(filed.deferUntil, isNull);
    });

    testWidgets('gives way to a captured due date', (tester) async {
      final due = DateTime(2026, 5, 22, 14);
      await open(tester, dueAt: due);
      await _reachTimingStep(tester);
      await _keepDateOnCalendar(tester);
      await _tapStep(tester, find.text('File to calendar'));
      expect((await items.getById('a'))!.dueAt, due);
    });

    testWidgets('without one, a start day opens the Calendar on that day', (
      tester,
    ) async {
      await open(tester, at: DateTime(2026, 5, 18));
      await _reachTimingStep(tester);
      expect(find.text('Start on Mon, May 18'), findsOneWidget);
      await _keepDateOnCalendar(tester);
      await _tapStep(tester, find.text('File to calendar'));
      final filed = (await items.getById('a'))!;
      // The next whole hour is offered, as for a due day.
      expect(filed.dueAt, DateTime(2026, 5, 18, 10));
      expect(filed.isAllDay, isFalse);
      expect(filed.deferUntil, isNull);
    });

    testWidgets('already past opens the Calendar on now', (tester) async {
      await open(tester, at: DateTime(2026, 5, 14, 8));
      await _reachTimingStep(tester);
      await _keepDateOnCalendar(tester);
      await _tapStep(tester, find.text("Doesn't repeat"));
      await _tapStep(tester, find.text('File to calendar'));
      expect((await items.getById('a'))!.dueAt, DateTime(2026, 5, 14, 10));
    });
  });

  testWidgets('Available now shows no deadline line without a date', (
    tester,
  ) async {
    await items.upsert(anItem(id: 'a', title: 'Draft slides'));
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await _reachTimingStep(tester);

    expect(find.text('Available now'), findsOneWidget);
    expect(find.textContaining('Due by'), findsNothing);
  });

  testWidgets('A changed Calendar date asks for a repeat and drops the old', (
    tester,
  ) async {
    await items.upsert(
      anItem(id: 'a', title: 'Call the venue').copyWith(
        dueAt: DateTime(2026, 5, 22, 14),
        recurrence: Recurrence.weekly,
      ),
    );
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await _reachTimingStep(tester);

    await _tapStep(tester, find.text('On a specific day or time'));
    // The picker opens on the imported day.
    await _tapStep(tester, find.text('25'));
    await _tapStep(tester, find.text('OK'));
    await _tapStep(tester, find.text('OK'));
    await _tapStep(tester, find.text("Doesn't repeat"));
    await _tapStep(tester, find.text('File to calendar'));

    final filed = (await items.getById('a'))!;
    expect(filed.status, ItemStatus.calendar);
    expect(filed.dueAt, DateTime(2026, 5, 25, 14));
    expect(filed.recurrence, isNull);
  });

  testWidgets('An all-day date stays all day on the Calendar', (tester) async {
    final day = DateTime(2026, 5, 22);
    await items.upsert(
      anItem(
        id: 'a',
        title: 'Bank holiday',
      ).copyWith(dueAt: day, isAllDay: true),
    );
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await _reachTimingStep(tester);

    await _keepDateOnCalendar(tester, allDay: true);
    await _tapStep(tester, find.text('File to calendar'));

    final filed = (await items.getById('a'))!;
    expect(filed.status, ItemStatus.calendar);
    expect(filed.dueAt, day);
    expect(filed.isAllDay, isTrue);
  });

  testWidgets('Defer cannot pick a start date past the deadline', (
    tester,
  ) async {
    await items.upsert(
      anItem(
        id: 'a',
        title: 'Submit VAT return',
      ).copyWith(dueAt: DateTime(2026, 5, 20, 14)),
    );
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await _reachTimingStep(tester);

    await _tapStep(tester, find.text('Defer until a date'));
    await _tapStep(tester, find.text('21'));
    await _tapStep(tester, find.text('OK'));
    await _tapStep(tester, find.text("Doesn't repeat"));
    await _tapStep(tester, find.text('File as next action'));

    final filed = (await items.getById('a'))!;
    // 21 is past the deadline, so the tap left today's date selected.
    final now = env.clock.now();
    expect(filed.deferUntil, DateTime(now.year, now.month, now.day));
    expect(filed.dueAt, DateTime(2026, 5, 20, 14));
  });

  testWidgets('Clarify adds a deadline and time estimate to a Next Action', (
    tester,
  ) async {
    await items.upsert(anItem(id: 'a', title: 'Draft slides'));
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await _reachTimingStep(tester);
    await _tapStep(tester, find.text('Available now'));

    await _tapStep(tester, find.text('Due by'));
    await _tapStep(tester, find.text('15'));
    await _tapStep(tester, find.text('OK'));
    await _tapStep(tester, find.byKey(const Key('more-details-toggle')));
    await _tapStep(tester, find.widgetWithText(ChoiceChip, '30 min'));
    await _tapStep(tester, find.text('File as next action'));

    final filed = (await items.getById('a'))!;
    expect(filed.status, ItemStatus.nextAction);
    // A day is enough; it reminds at the morning hour.
    expect(filed.dueAt, DateTime(2026, 5, 15));
    expect(filed.dueIsDate, isTrue);
    expect(filed.deferUntil, isNull);
    expect(filed.timeEstimateMinutes, 30);
    expect(env.scheduler.scheduled.map((reminder) => reminder.at), [
      DateTime(2026, 5, 15, 9),
    ]);
  });

  testWidgets('choosing a project shows its default context, clearable', (
    tester,
  ) async {
    for (final id in ['errands', 'phone']) {
      await ContextRepository(
        env.db,
      ).upsert(GtdContext(id: id, name: '@$id', icon: 'label', color: 1));
    }
    await ProjectRepository(env.db).upsert(
      Project(
        id: 'p',
        title: 'Hallway',
        status: ProjectStatus.active,
        defaultContextId: 'errands',
        createdAt: env.clock.now(),
        updatedAt: env.clock.now(),
      ),
    );
    bool selected() => tester
        .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '@errands'))
        .selected;

    await items.upsert(anItem(id: 'a', title: 'Buy masking tape'));
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await _reachTimingStep(tester);
    await _tapStep(tester, find.text('Available now'));
    expect(selected(), isFalse);
    await _tapStep(tester, find.widgetWithText(ChoiceChip, 'Hallway'));
    expect(selected(), isTrue);
    await _tapStep(tester, find.widgetWithText(ChoiceChip, '@errands'));
    expect(selected(), isFalse);
    await _tapStep(tester, find.text('File as next action'));
    final filed = (await items.getById('a'))!;
    expect((filed.projectId, filed.contextId), ('p', null));
  });

  testWidgets('Clarify names a new context inline and files with it', (
    tester,
  ) async {
    await ContextRepository(env.db).upsert(
      const GtdContext(id: 'home', name: '@Home', icon: 'home', color: 0),
    );
    await items.upsert(anItem(id: 'a', title: 'Oil the mower'));
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await _reachTimingStep(tester);
    await _tapStep(tester, find.text('Available now'));

    await _tapStep(tester, find.widgetWithText(ActionChip, 'New context'));
    await tester.enterText(find.widgetWithText(TextField, 'Name'), '@Garage');
    await tester.pump();
    await _tapStep(tester, find.widgetWithText(FilledButton, 'Add'));

    final chip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, '@Garage'),
    );
    expect(chip.selected, isTrue);
    await _tapStep(tester, find.text('File as next action'));

    final contexts = await ContextRepository(env.db).all();
    expect(contexts.map((c) => c.name), ['@Home', '@Garage']);
    expect((await items.getById('a'))!.contextId, contexts.last.id);
  });

  testWidgets('Clarify selects the existing context a typed name matches', (
    tester,
  ) async {
    await ContextRepository(env.db).upsert(
      const GtdContext(id: 'home', name: '@Home', icon: 'home', color: 0),
    );
    await items.upsert(anItem(id: 'a', title: 'Fix the tap'));
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await _reachTimingStep(tester);
    await _tapStep(tester, find.text('Available now'));

    await _tapStep(tester, find.widgetWithText(ActionChip, 'New context'));
    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'home');
    await tester.pump();
    await _tapStep(tester, find.widgetWithText(FilledButton, 'Add'));
    await _tapStep(tester, find.text('File as next action'));

    expect((await items.getById('a'))!.contextId, 'home');
    expect(await ContextRepository(env.db).all(), hasLength(1));
  });

  testWidgets('Going back from Calendar details can file as a next action', (
    tester,
  ) async {
    final start = DateTime(2026, 5, 19);
    await items.upsert(
      anItem(
        id: 'a',
        title: 'Call the venue',
      ).copyWith(dueAt: DateTime(2026, 5, 22), deferUntil: start),
    );
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await _reachTimingStep(tester);
    await _keepDateOnCalendar(tester);
    expect(find.text("Doesn't repeat"), findsOneWidget);
    await _tapStep(tester, find.byTooltip('Previous step'));
    await _tapStep(tester, find.textContaining('Start on'));

    expect(find.text('File to calendar'), findsNothing);
    expect(find.byKey(const Key('process-appointment-switch')), findsNothing);
    await _tapStep(tester, find.text('File as next action'));
    final filed = (await items.getById('a'))!;
    expect(filed.status, ItemStatus.nextAction);
    expect(filed.dueAt, DateTime(2026, 5, 22));
    expect(filed.deferUntil, start);
  });

  testWidgets('a new capture does not inherit an in-progress project', (
    tester,
  ) async {
    final now = env.clock.now();
    await items.upsert(
      anItem(id: 'old', title: 'Call the venue', createdAt: now),
    );
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await _reachTimingStep(tester);
    await _tapStep(tester, find.text('Available now'));
    await _tapStep(tester, find.widgetWithText(ActionChip, 'New project'));
    await tester.enterText(
      find.widgetWithText(TextField, 'Project name'),
      'Offsite',
    );

    await items.upsert(
      anItem(
        id: 'new',
        title: 'Renew parking permit',
        createdAt: now.add(const Duration(minutes: 1)),
      ),
    );
    await tester.pumpAndSettle();
    await _tapStep(tester, find.widgetWithText(FilledButton, 'Create'));
    expect(find.text('Renew parking permit'), findsOneWidget);

    await _reachTimingStep(tester);
    await _tapStep(tester, find.text('Available now'));
    final project = find.widgetWithText(ChoiceChip, 'Offsite');
    expect(tester.widget<ChoiceChip>(project).selected, isFalse);
    await _tapStep(tester, find.text('File as next action'));
    expect((await items.getById('new'))!.projectId, isNull);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('New project starts with the Area chosen in Clarify', (
    tester,
  ) async {
    final areas = AreaRepository(env.db);
    await areas.upsert(const Area(id: 'home', name: 'Home'));
    await areas.upsert(const Area(id: 'school', name: 'School'));
    await items.upsert(
      anItem(id: 'a', title: 'Plan trip').copyWith(areaId: 'home'),
    );
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    await _reachTimingStep(tester);
    await _tapStep(tester, find.text('Available now'));

    String? chosenArea() => tester
        .state<FormFieldState<String?>>(
          find.byType(DropdownButtonFormField<String?>),
        )
        .value;
    final newProject = find.widgetWithText(ActionChip, 'New project');
    await _tapStep(tester, newProject);
    expect(chosenArea(), 'home');
    await _tapStep(tester, find.text('Cancel'));

    // Changed here, and not saved on the item yet.
    await _tapStep(tester, find.widgetWithText(ListTile, 'Area of focus'));
    await _tapStep(tester, find.text('School').last);
    expect((await items.getById('a'))!.areaId, 'home');
    await _tapStep(tester, newProject);
    expect(chosenArea(), 'school');
    await tester.enterText(
      find.widgetWithText(TextField, 'Project name'),
      'Offsite',
    );
    await _tapStep(tester, find.widgetWithText(FilledButton, 'Create'));
    await _tapStep(tester, find.text('File as next action'));
    final item = (await items.getById('a'))!;
    final project = await ProjectRepository(env.db).getById(item.projectId!);
    expect((project!.areaId, item.areaId), ('school', 'school'));
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('Clarify previews inheritance and files a direct Area', (
    tester,
  ) async {
    final areas = AreaRepository(env.db);
    await areas.upsert(const Area(id: 'school', name: 'School'));
    await areas.upsert(const Area(id: 'home', name: 'Home'));
    await ProjectRepository(env.db).upsert(
      Project(
        id: 'p',
        title: 'Semester',
        status: ProjectStatus.active,
        areaId: 'school',
        createdAt: env.clock.now(),
        updatedAt: env.clock.now(),
      ),
    );
    await items.upsert(
      anItem(id: 'a', title: 'Plan trip').copyWith(projectId: 'p'),
    );
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    Future<void> tap(String label) async {
      final widget = find.text(label).last;
      await tester.ensureVisible(widget);
      await tester.tap(widget);
      await tester.pumpAndSettle();
    }

    for (final label in [
      'Yes — there is something to do',
      'No — keep clarifying',
      "No — it's on me",
      'Yes — single next action',
      'Available now',
    ]) {
      await tap(label);
    }
    expect(find.widgetWithText(ChoiceChip, 'Semester'), findsOneWidget);
    final projects = ProjectRepository(env.db);
    final other = Project(
      id: 'home-semester',
      title: 'Semester',
      status: ProjectStatus.active,
      areaId: 'home',
      createdAt: env.clock.now(),
      updatedAt: env.clock.now(),
    );
    await projects.upsert(other);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'Semester · School'), findsOneWidget);
    await tap('Semester · School');
    await tap('Semester · Home');
    // The inherited Area is previewed under More details.
    await _tapStep(tester, find.byKey(const Key('more-details-toggle')));
    expect(find.text('Home (from project)'), findsOneWidget);
    await tap('Semester · Home');
    await tap('Semester · School');
    await projects.changeStatus(other.id, ProjectStatus.done, env.clock.now());
    await projects.changeStatus('p', ProjectStatus.onHold, env.clock.now());
    await tester.pumpAndSettle();
    const heldLabel = 'Semester · On hold';
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, heldLabel))
          .selected,
      isTrue,
    );
    final original = (await projects.getById('p'))!;
    for (var i = 0; i < 18; i++) {
      await projects.upsert(
        Project(
          id: 'extra-$i',
          title: 'Long project title for the coming semester $i',
          status: ProjectStatus.active,
          createdAt: original.createdAt,
          updatedAt: original.updatedAt,
        ),
      );
    }
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ChoiceChip, 'Semester'), findsNothing);
    expect(find.widgetWithText(ListTile, heldLabel), findsOneWidget);
    await tap(heldLabel);
    expect(
      find.descendant(
        of: find.widgetWithText(ListTile, heldLabel).last,
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );
    await tap('No project');
    expect(find.textContaining('School'), findsNothing);
    await tap('No project');
    expect(find.textContaining('Semester'), findsNothing);
    await tap('No project');
    await tester.pumpAndSettle();
    await projects.changeStatus('p', ProjectStatus.active, env.clock.now());
    await tester.pumpAndSettle();
    await tap('No project');
    await tap('Semester');
    expect(find.textContaining('School'), findsOneWidget);
    await tap('Area of focus');
    await tap('Home');
    await tap('File as next action');
    final filed = (await items.getById('a'))!;
    expect(filed.status, ItemStatus.nextAction);
    expect(filed.projectId, 'p');
    expect(filed.areaId, 'home');
  });

  testWidgets(
    'Create and continue files a Project without drafting an action',
    (tester) async {
      await items.upsert(anItem(id: 'a', title: 'Umzug planen'));
      const locale = Locale('de');
      await pumpApp(
        tester,
        const ProcessInboxScreen(),
        env: env,
        locale: locale,
      );
      await tester.pumpAndSettle();
      final l10n = lookupAppLocalizations(locale);
      for (final label in [
        l10n.actionableYes,
        l10n.processTwoMinNo,
        l10n.delegateNo,
        l10n.singleStepProject,
        l10n.processCreateProjectAndContinue,
      ]) {
        await _tapStep(tester, find.text(label));
      }

      final capture = (await items.getById('a'))!;
      expect(capture.status, ItemStatus.project);
      expect(capture.title, 'Umzug planen');
      expect(find.text(l10n.processCompleteTitle), findsOneWidget);
      expect(
        (await items.getForProject(capture.projectId!)).map((i) => i.status),
        [ItemStatus.project],
      );
      await tester.pumpAndSettle(const Duration(seconds: 6));
    },
  );

  testWidgets(
    'Set up project adds a section and action with metadata, then resumes inbox',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 750));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final clock = env.clock.now();
      await items.upsert(
        anItem(id: 'a', title: 'Plan offsite', createdAt: clock),
      );
      await items.upsert(
        anItem(
          id: 'b',
          title: 'Renew parking permit',
          createdAt: clock.subtract(const Duration(minutes: 5)),
        ),
      );
      final container = env.container();
      final router = container.read(routerProvider);
      addTearDown(router.dispose);
      router.go('/process');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final label in [
        'Yes — there is something to do',
        'No — keep clarifying',
        "No — it's on me",
        'No — this is a project',
        'Create and set up project',
      ]) {
        await _tapStep(tester, find.text(label));
      }

      expect(find.byType(ProjectDetailScreen), findsOneWidget);
      expect(find.text('Plan offsite'), findsOneWidget);
      final projectId = (await items.getById('a'))!.projectId!;
      expect((await items.getForProject(projectId)).map((i) => i.status), [
        ItemStatus.project,
      ]);

      await _tapStep(tester, find.byKey(const Key('project-menu')));
      await _tapStep(tester, find.text('Original capture'));
      expect(
        tester.widget<ItemEditScreen>(find.byType(ItemEditScreen)).itemId,
        'a',
      );
      router.pop();
      await tester.pumpAndSettle();
      await _tapStep(tester, find.byKey(const Key('project-menu')));
      await _tapStep(tester, find.text('Add section'));
      await tester.enterText(
        find.widgetWithText(TextField, 'Section name'),
        'Venue',
      );
      await _tapStep(tester, find.widgetWithText(FilledButton, 'Add'));
      expect(find.text('Venue'), findsOneWidget);

      await _tapStep(tester, find.byTooltip('Add action to “Venue”'));
      await tester.enterText(find.byType(TextField).last, 'Call the venue');
      await _tapStep(tester, find.widgetWithText(FilledButton, 'Add'));

      expect(find.byType(ItemEditScreen), findsOneWidget);
      final more = find.byKey(const Key('more-details-toggle'));
      await tester.scrollUntilVisible(
        more,
        240,
        scrollable: find
            .descendant(
              of: find.byType(ItemEditScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await _tapStep(tester, more);
      final estimate = find.widgetWithText(ChoiceChip, '30 min');
      await tester.scrollUntilVisible(
        estimate,
        240,
        scrollable: find
            .descendant(
              of: find.byType(ItemEditScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await Scrollable.ensureVisible(tester.element(estimate), alignment: 0.5);
      await tester.pumpAndSettle();
      await _tapStep(tester, estimate);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(ProjectDetailScreen), findsOneWidget);
      final action = (await items.getForProject(
        projectId,
      )).singleWhere((i) => i.status == ItemStatus.nextAction);
      expect(action.title, 'Call the venue');
      expect(action.sectionId, isNotNull);
      expect(action.timeEstimateMinutes, 30);

      await _tapStep(tester, find.text('Back to inbox processing'));
      expect(find.text('Renew parking permit'), findsOneWidget);
      expect(find.text('Is this actionable?'), findsOneWidget);
    },
  );

  testWidgets('waiting-on dialog keeps OK disabled until a name is typed', (
    tester,
  ) async {
    await items.upsert(anItem(id: 'a', title: 'Plan trip'));

    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Yes — there is something to do'));
    await tester.pump();
    await tester.tap(find.text('No — keep clarifying'));
    await tester.pump();
    await tester.tap(find.text('Yes — delegate & wait for them'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    FilledButton ok() =>
        tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'OK'));
    expect(ok().onPressed, isNull);

    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    expect(ok().onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'Sam');
    await tester.pump();
    expect(ok().onPressed, isNotNull);

    await tester.tap(find.widgetWithText(FilledButton, 'OK'));
    await tester.pump(const Duration(milliseconds: 100));
    expect((await items.getById('a'))!.waitingOn, 'Sam');
  });

  testWidgets('long captured notes scroll without hiding the step buttons', (
    tester,
  ) async {
    // Use a realistic phone surface (default test surface is 800x600, too
    // short for the step UI once the card takes its 40% cap).
    await tester.binding.setSurfaceSize(const Size(400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final longNote = List.generate(120, (i) => 'Note line $i').join('\n');
    await items.upsert(
      anItem(id: 'a', title: 'Item with a very long note', notes: longNote),
    );

    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));

    // Regression: a note far taller than the screen used to overflow the
    // body Column (RenderFlex overflow — caught by testWidgets) and shove
    // the step UI off screen. The CapturedCard is now height-capped and
    // scrolls internally, so the question and buttons stay reachable.
    expect(find.text('CAPTURED'), findsOneWidget);
    expect(find.text('Is this actionable?'), findsOneWidget);
    expect(find.text('Trash'), findsOneWidget);

    // The card owns a scroll view so its overflowing content is reachable.
    final cardScroll = find.descendant(
      of: find.byType(Scrollbar),
      matching: find.byType(SingleChildScrollView),
    );
    expect(cardScroll, findsOneWidget);

    // Buttons remain wired up even with an oversized note.
    await tester.tap(find.text('Trash'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect((await items.getById('a'))!.status, ItemStatus.trashed);
  });

  group('rewording the capture', () {
    Finder sheetField(int index) => find
        .descendant(
          of: find.byType(EditCapturedSheet),
          matching: find.byType(TextField),
        )
        .at(index);

    testWidgets('tapping the card edits it in place and keeps the step', (
      tester,
    ) async {
      await items.upsert(
        anItem(
          id: 'a',
          title: 'Plan trp',
          notes: 'Ask Sam',
          createdAt: DateTime(2026, 5, 14, 10),
        ),
      );
      await items.upsert(anItem(id: 'b', title: 'Buy milk'));
      await pumpApp(tester, const ProcessInboxScreen(), env: env);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yes — there is something to do'));
      await tester.pumpAndSettle();
      expect(find.text('Step 2 of 6'), findsOneWidget);

      await tester.tap(find.text('Plan trp'));
      await tester.pumpAndSettle();
      expect(find.byType(EditCapturedSheet), findsOneWidget);
      // The title is focused for typing straight away.
      expect(
        tester
            .widget<EditableText>(
              find.descendant(
                of: sheetField(0),
                matching: find.byType(EditableText),
              ),
            )
            .focusNode
            .hasFocus,
        isTrue,
      );
      await tester.enterText(sheetField(1), '');
      await tester.enterText(sheetField(0), 'Plan trip');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(find.byType(EditCapturedSheet), findsNothing);
      final edited = (await items.getById('a'))!;
      expect(edited.title, 'Plan trip');
      expect(edited.notes, isNull);
      expect(edited.status, ItemStatus.inbox);
      // Same item, same step.
      expect(find.text('Plan trip'), findsOneWidget);
      expect(find.text('Step 2 of 6'), findsOneWidget);
      expect(find.text('Will it take less than 2 minutes?'), findsOneWidget);

      // The decision files the new wording.
      await tester.tap(find.text("Yes — I'll do it now"));
      await tester.pumpAndSettle();
      final done = (await items.getById('a'))!;
      expect(done.status, ItemStatus.done);
      expect(done.title, 'Plan trip');
      await tester.pumpAndSettle(const Duration(seconds: 6));
    });

    testWidgets('an empty title is not saved', (tester) async {
      await items.upsert(anItem(id: 'a', title: 'Call Sam'));
      await pumpApp(tester, const ProcessInboxScreen(), env: env);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Edit title and notes'));
      await tester.pumpAndSettle();
      await tester.enterText(sheetField(0), '  ');
      await tester.pump();
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'))
            .onPressed,
        isNull,
      );
      expect(find.text('Enter a title'), findsNothing);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(find.text('Enter a title'), findsOneWidget);
      expect(find.byType(EditCapturedSheet), findsOneWidget);

      await tester.enterText(sheetField(0), 'C');
      await tester.pump();
      expect(find.text('Enter a title'), findsNothing);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(EditCapturedSheet), findsNothing);
      expect((await items.getById('a'))!.title, 'Call Sam');
      expect(find.text('Is this actionable?'), findsOneWidget);
    });

    testWidgets('editing waits while a decision is saving', (tester) async {
      await items.upsert(anItem(id: 'a', title: 'Article to keep'));
      final gated = _GatedItems(env.db, env.clock);
      await pumpApp(
        tester,
        const ProcessInboxScreen(),
        env: env,
        extraOverrides: [itemRepositoryProvider.overrideWithValue(gated)],
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('No — keep as reference'));
      await tester.pump();
      expect(
        tester
            .widget<IconButton>(
              find.widgetWithIcon(IconButton, Icons.edit_outlined),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(find.text('Article to keep'));
      await tester.pump();
      expect(find.byType(EditCapturedSheet), findsNothing);

      gated.gate.complete();
      await tester.pumpAndSettle();
      expect((await items.getById('a'))!.status, ItemStatus.reference);
      await tester.pumpAndSettle(const Duration(seconds: 6));
    });

    testWidgets('a failed save keeps the sheet open with the error', (
      tester,
    ) async {
      await items.upsert(anItem(id: 'a', title: 'Call Sam'));
      await pumpApp(
        tester,
        const ProcessInboxScreen(),
        env: env,
        extraOverrides: [
          itemRepositoryProvider.overrideWithValue(
            _FailingItems(env.db, env.clock),
          ),
        ],
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Call Sam'));
      await tester.pumpAndSettle();
      await tester.enterText(sheetField(0), 'Call Sam back');
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.byType(EditCapturedSheet), findsOneWidget);
      expect(
        find.text("Couldn't save your changes. Please try again."),
        findsOneWidget,
      );
      expect((await items.getById('a'))!.title, 'Call Sam');
    });

    testWidgets('Save stays visible above the keyboard at 2x text', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      await items.upsert(
        anItem(
          id: 'a',
          title: 'Renew the passport before the summer trip',
          notes: List.generate(12, (i) => 'Note line $i').join('\n'),
        ),
      );
      await pumpApp(
        tester,
        const ProcessInboxScreen(),
        env: env,
        textScaler: const TextScaler.linear(2),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Edit title and notes'));
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      await tester.enterText(sheetField(0), 'Renew the passport');
      await tester.pump();
      expect(tester.takeException(), isNull);

      // Without any scrolling, Save is fully above the keyboard.
      final save = find.widgetWithText(FilledButton, 'Save');
      final rect = tester.getRect(save);
      expect(rect.bottom, lessThanOrEqualTo(640 - 300));
      expect(rect.top, greaterThanOrEqualTo(0));
      expect(save.hitTestable(), findsOneWidget);

      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.byType(EditCapturedSheet), findsNothing);
      expect((await items.getById('a'))!.title, 'Renew the passport');
    });

    for (final (inset, expected) in [(34.0, 34.0), (0.0, 20.0)]) {
      testWidgets(
        'space under Save is the larger of the inset and 20 ($inset)',
        (tester) async {
          tester.view.physicalSize = const Size(360, 640);
          tester.view.devicePixelRatio = 1;
          tester.view.padding = FakeViewPadding(bottom: inset);
          tester.view.viewPadding = FakeViewPadding(bottom: inset);
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.view.resetPadding);
          addTearDown(tester.view.resetViewPadding);
          await items.upsert(anItem(id: 'a', title: 'Call Sam'));
          await pumpApp(tester, const ProcessInboxScreen(), env: env);
          await tester.pumpAndSettle();

          await tester.tap(find.byTooltip('Edit title and notes'));
          await tester.pumpAndSettle();

          final rect = tester.getRect(
            find.widgetWithText(FilledButton, 'Save'),
          );
          expect(640 - rect.bottom, closeTo(expected, 0.01));
        },
      );
    }

    testWidgets('the sheet scrolls at 3x text above the keyboard', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      await items.upsert(
        anItem(
          id: 'a',
          title: 'Renew the passport before the summer trip',
          notes: List.generate(8, (i) => 'Note line $i').join('\n'),
        ),
      );
      await pumpApp(
        tester,
        const ProcessInboxScreen(),
        env: env,
        textScaler: const TextScaler.linear(3),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Edit title and notes'));
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.enterText(sheetField(0), 'Renew the passport');
      await tester.pump();
      await tester.ensureVisible(find.text('Save'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(EditCapturedSheet), findsNothing);
      expect((await items.getById('a'))!.title, 'Renew the passport');
    });
  });

  group('undo and failures', () {
    Future<void> drain(WidgetTester tester) =>
        tester.pumpAndSettle(const Duration(seconds: 6));

    testWidgets('Undo after Reference puts the item back in the flow', (
      tester,
    ) async {
      await items.upsert(anItem(id: 'a', title: 'Article to keep'));
      await pumpApp(tester, const ProcessInboxScreen(), env: env);
      await tester.pumpAndSettle();

      await tester.tap(find.text('No — keep as reference'));
      await tester.pumpAndSettle();
      expect(find.text('Inbox zero!'), findsOneWidget);
      expect(find.text('Filed.'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      expect((await items.getById('a'))!.status, ItemStatus.inbox);
      expect(find.text('Article to keep'), findsOneWidget);
      expect(find.text('Is this actionable?'), findsOneWidget);
      expect(find.text('Inbox zero!'), findsNothing);
      await drain(tester);
    });

    testWidgets('Undo after Trash restores it; the tally drops the trash', (
      tester,
    ) async {
      await items.upsert(anItem(id: 'a', title: 'Junk thought'));
      await pumpApp(tester, const ProcessInboxScreen(), env: env);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Trash'));
      await tester.pumpAndSettle();
      expect(find.text('Deleted 1 item.'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      expect((await items.getById('a'))!.status, ItemStatus.inbox);
      expect(find.text('Junk thought'), findsOneWidget);
      await drain(tester);
      // Closing after Undo never purges the restored item.
      expect(await items.getById('a'), isNotNull);
    });

    testWidgets('a trashed item is purged once the snackbar closes', (
      tester,
    ) async {
      await items.upsert(anItem(id: 'a', title: 'Junk thought'));
      await pumpApp(tester, const ProcessInboxScreen(), env: env);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Trash'));
      await tester.pumpAndSettle();
      await drain(tester);

      expect(await items.getById('a'), isNull);
    });

    testWidgets('Undo after Do-it-now reopens the item', (tester) async {
      await items.upsert(anItem(id: 'a', title: 'Quick one'));
      await pumpApp(tester, const ProcessInboxScreen(), env: env);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Yes — there is something to do'));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Yes — I'll do it now"));
      await tester.pumpAndSettle();
      expect((await items.getById('a'))!.status, ItemStatus.done);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      final back = (await items.getById('a'))!;
      expect(back.status, ItemStatus.inbox);
      expect(back.completedAt, isNull);
      await drain(tester);
    });

    final due = DateTime(2026, 5, 20, 9);
    final dueA = notificationIdFor('a', 1);

    /// Two dated captures, 'a' first.
    Future<void> seedDated() async {
      for (final (i, id) in ['a', 'b'].indexed) {
        await items.upsert(
          anItem(
            id: id,
            title: 'Item $id',
            dueAt: due,
            createdAt: DateTime(2026, 5, 14, 8 - i),
          ),
        );
        env.scheduler.pending[notificationIdFor(id, 1)] = null;
      }
    }

    testWidgets('the next item and Undo do not wait for reminders; Undo sets '
        'them after', (tester) async {
      await seedDated();
      final gate = Completer<void>();
      env.scheduler.gate = gate.future;
      await pumpApp(tester, const ProcessInboxScreen(), env: env);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Trash'));
      await tester.pumpAndSettle();
      expect(find.text('Item b'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);
      expect(env.scheduler.pending, contains(dueA));

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect((await items.getById('a'))!.status, ItemStatus.inbox);
      expect(find.text('Item a'), findsOneWidget);
      expect(env.scheduler.scheduled, isEmpty);

      env.scheduler.gate = null;
      gate.complete();
      await tester.pumpAndSettle();
      expect(env.scheduler.cancelled, [dueA]);
      expect(env.scheduler.scheduled.map((s) => s.id), contains(dueA));
      expect(env.scheduler.pending, contains(dueA));
      await drain(tester);
    });

    testWidgets('a second decision can be made while the first one\'s '
        'reminders are pending', (tester) async {
      await seedDated();
      final gate = Completer<void>();
      env.scheduler.gate = gate.future;
      await pumpApp(tester, const ProcessInboxScreen(), env: env);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Trash'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Trash'));
      await tester.pumpAndSettle();
      expect(find.text('Inbox zero!'), findsOneWidget);
      await drain(tester);
      // The purge waits for the reminders too.
      expect((await items.getById('a'))!.status, ItemStatus.trashed);

      env.scheduler.gate = null;
      gate.complete();
      await tester.pumpAndSettle();
      expect(env.scheduler.pending, isEmpty);
      expect(await items.getById('a'), isNull);
      expect(await items.getById('b'), isNull);
    });

    testWidgets('reminders follow when Clarify is left mid-save', (
      tester,
    ) async {
      await seedDated();
      final gated = _GatedItems(env.db, env.clock);
      await pumpApp(
        tester,
        const ProcessInboxScreen(),
        env: env,
        extraOverrides: [itemRepositoryProvider.overrideWithValue(gated)],
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(ProcessInboxScreen));
      await tester.tap(find.text('Trash'));
      await tester.pump();
      unawaited(
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const Scaffold()),
        ),
      );
      await tester.pumpAndSettle();

      gated.gate.complete();
      await tester.pumpAndSettle();
      expect(await items.getById('a'), isNull);
      expect(env.scheduler.pending.keys, [notificationIdFor('b', 1)]);
    });

    testWidgets('a reminder failure shows no error and keeps Undo; one haptic '
        'at the tap', (tester) async {
      await seedDated();
      final haptics = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            haptics.add(call.arguments);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pumpApp(
        tester,
        const ProcessInboxScreen(),
        env: env,
        extraOverrides: [
          notificationSchedulerProvider.overrideWithValue(_BrokenScheduler()),
        ],
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('No — keep as reference'));
      expect(haptics, hasLength(1));
      await tester.tap(find.text('No — keep as reference'));
      await tester.pumpAndSettle();
      expect(haptics, hasLength(1));
      expect(find.text('Filed.'), findsOneWidget);
      expect(find.text('Item b'), findsOneWidget);
      expect((await items.getById('b'))!.status, ItemStatus.inbox);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect((await items.getById('a'))!.status, ItemStatus.inbox);
      await drain(tester);
    });

    testWidgets('a failed save shows the error and leaves the item to retry', (
      tester,
    ) async {
      await items.upsert(anItem(id: 'a', title: 'Article to keep'));
      await pumpApp(
        tester,
        const ProcessInboxScreen(),
        env: env,
        extraOverrides: [
          itemRepositoryProvider.overrideWithValue(
            _FailingItems(env.db, env.clock),
          ),
        ],
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('No — keep as reference'));
      await tester.pumpAndSettle();

      expect(
        find.text("Couldn't save your changes. Please try again."),
        findsOneWidget,
      );
      expect((await items.getById('a'))!.status, ItemStatus.inbox);
      // Still on the same item, buttons live again.
      expect(find.text('Is this actionable?'), findsOneWidget);
      await tester.tap(find.text('No — keep as reference'));
      await tester.pumpAndSettle();
      expect(find.text('Is this actionable?'), findsOneWidget);
      await drain(tester);
    });
  });
}
