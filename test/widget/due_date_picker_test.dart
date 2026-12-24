import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/calendar_aware_date_picker.dart';
import 'package:cleartray/features/common/pick_due_date.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/features/process/process_inbox_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

/// Off the Calendar a due date needs only a day; a time is optional, and a
/// chosen 12:00 AM is a time.
void main() {
  late TestEnv env;
  late ItemRepository items;
  PickedDue? picked;

  setUp(() async {
    env = await TestEnv.create(now: DateTime(2026, 5, 14, 7));
    items = ItemRepository(env.db, env.clock);
    picked = null;
  });
  tearDown(() => env.dispose());

  final timeRow = find.byKey(const Key('date-picker-time'));
  Finder inRow(String text) =>
      find.descendant(of: timeRow, matching: find.text(text));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapDay(WidgetTester tester, int day) =>
      tap(tester, find.byKey(ValueKey('date-picker-day-$day')));

  Future<void> open(
    WidgetTester tester, {
    TimeOfDay? initialTime,
    bool use24h = false,
    TextScaler textScaler = TextScaler.noScaling,
    Locale? locale,
  }) async {
    tester.platformDispatcher.alwaysUse24HourFormatTestValue = use24h;
    // MediaQuery does not listen to this value, so make it look again.
    tester.binding.handleMetricsChanged();
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => picked = await showDueDatePicker(
            context: context,
            firstDate: DateTime(2026, 5, 14),
            lastDate: DateTime(2027, 5, 14),
            initialDate: DateTime(2026, 5, 14),
            initialTime: initialTime,
          ),
          child: const Text('open'),
        ),
      ),
      env: env,
      locale: locale,
      textScaler: textScaler,
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('a day alone is enough', (tester) async {
    await open(tester);
    expect(inRow('Add a time'), findsOneWidget);
    expect(inRow("Without one, you're reminded at 9:00 AM"), findsOneWidget);
    await tapDay(tester, 20);
    await tap(tester, find.text('OK'));
    expect(find.byType(TimePickerDialog), findsNothing);
    expect(picked, (at: DateTime(2026, 5, 20), dateOnly: true));
  });

  testWidgets('Add a time is its own button to a screen reader', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    expect(
      tester.getSemantics(timeRow).label,
      "Add a time\nWithout one, you're reminded at 9:00 AM",
    );
    semantics.dispose();
  });

  testWidgets('a time can be added, changed day and removed', (tester) async {
    await open(tester);
    await tap(tester, timeRow);
    // Offers the next whole hour.
    await tap(tester, find.text('OK').last);
    expect(inRow('8:00 AM'), findsOneWidget);
    expect(find.textContaining('Without one'), findsNothing);
    await tapDay(tester, 21);
    expect(inRow('8:00 AM'), findsOneWidget);

    await tap(tester, find.byTooltip('Remove time'));
    expect(inRow('Add a time'), findsOneWidget);
    await tap(tester, find.text('OK'));
    expect(picked, (at: DateTime(2026, 5, 21), dateOnly: true));
  });

  testWidgets('12:00 AM is a time; cancelling the time keeps the old one', (
    tester,
  ) async {
    await open(tester, initialTime: const TimeOfDay(hour: 0, minute: 0));
    expect(inRow('12:00 AM'), findsOneWidget);
    await tap(tester, timeRow);
    await tap(tester, find.text('Cancel').last);
    expect(inRow('12:00 AM'), findsOneWidget);
    await tap(tester, find.text('OK'));
    expect(picked, (at: DateTime(2026, 5, 14), dateOnly: false));
  });

  testWidgets('makes no promise for a morning already past', (tester) async {
    await env.dispose();
    env = await TestEnv.create(now: DateTime(2026, 5, 14, 18));
    await open(tester);
    expect(inRow('Add a time'), findsOneWidget);
    expect(find.textContaining("you're reminded at"), findsNothing);
    await tapDay(tester, 15);
    expect(inRow("Without one, you're reminded at 9:00 AM"), findsOneWidget);
  });

  testWidgets('typing the date and pressing enter keeps the time', (
    tester,
  ) async {
    await open(tester, initialTime: const TimeOfDay(hour: 15, minute: 30));
    await tap(tester, find.byIcon(Icons.edit_outlined));
    await tester.enterText(find.byType(TextField), '05/22/2026');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(picked, (at: DateTime(2026, 5, 22, 15, 30), dateOnly: false));
  });

  testWidgets('says the hour that is set, on the 24-hour clock', (
    tester,
  ) async {
    await env.prefs.setInt('defer_surface_minutes', 14 * 60 + 15);
    await open(
      tester,
      use24h: true,
      initialTime: const TimeOfDay(hour: 15, minute: 30),
    );
    expect(inRow('15:30'), findsOneWidget);
    await tap(tester, find.byTooltip('Remove time'));
    expect(inRow("Without one, you're reminded at 14:15"), findsOneWidget);
  });

  testWidgets(
    'makes no promise on desktop, which delivers no reminders',
    (tester) async {
      await open(tester);
      expect(inRow('Add a time'), findsOneWidget);
      expect(find.textContaining('Without one'), findsNothing);
    },
    variant: const TargetPlatformVariant({TargetPlatform.macOS}),
  );

  for (final (size, scale) in [
    (const Size(320, 568), 1.0),
    (const Size(320, 568), 3.0),
    (const Size(568, 320), 3.0),
  ]) {
    for (final locale in [const Locale('en'), const Locale('de')]) {
      testWidgets('fits $size at ${scale}x text ($locale)', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.reset);
        await open(
          tester,
          textScaler: TextScaler.linear(scale),
          locale: locale,
        );
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(timeRow);
        await tester.pumpAndSettle();
        await tester.tap(timeRow);
        await tester.pumpAndSettle();
        expect(find.byType(TimePickerDialog), findsOneWidget);
        // Flutter's own time picker overflows on the small phone at 3x.
        tester.takeException();
        await tester.tap(find.text('OK').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        expect(picked!.dateOnly, isFalse);
        expect(tester.takeException(), isNull);
      });
    }
  }

  group('the item editor', () {
    Future<void> edit(WidgetTester tester) async {
      await pumpApp(tester, const ItemEditScreen(itemId: 'a'), env: env);
      await tester.pumpAndSettle();
    }

    Future<void> finish(WidgetTester tester) async {
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    }

    testWidgets('shows a due day as its day, and reminds that morning', (
      tester,
    ) async {
      await items.upsert(
        anItem(
          id: 'a',
          status: ItemStatus.nextAction,
          dueAt: DateTime(2026, 5, 21),
        ),
      );
      await edit(tester);
      expect(find.text('Thu, May 21'), findsOneWidget);
      expect(find.textContaining('12:00'), findsNothing);

      await tap(tester, find.text('Thu, May 21'));
      expect(inRow('Add a time'), findsOneWidget);
      await tapDay(tester, 22);
      await tap(tester, find.text('OK'));
      expect(find.text('Fri, May 22'), findsOneWidget);
      final saved = (await items.getById('a'))!;
      expect(saved.dueAt, DateTime(2026, 5, 22));
      expect(saved.dueIsDate, isTrue);
      expect(env.scheduler.scheduled.map((s) => s.at), [
        DateTime(2026, 5, 22, 9),
      ]);
      await finish(tester);
    });

    testWidgets('shows another year', (tester) async {
      await items.upsert(
        anItem(
          id: 'a',
          status: ItemStatus.waiting,
          dueAt: DateTime(2027, 1, 5),
        ),
      );
      await edit(tester);
      expect(find.text('Tue, Jan 5, 2027'), findsOneWidget);
    });

    testWidgets('a chosen midnight keeps its time', (tester) async {
      await items.upsert(
        anItem(
          id: 'a',
          status: ItemStatus.nextAction,
          dueAt: DateTime(2026, 5, 21),
        ).copyWith(dueDateOnly: false),
      );
      await edit(tester);
      await tap(tester, find.textContaining('12:00'));
      expect(inRow('12:00 AM'), findsOneWidget);
      await tapDay(tester, 22);
      await tap(tester, find.text('OK'));
      final saved = (await items.getById('a'))!;
      expect(saved.dueAt, DateTime(2026, 5, 22));
      expect(saved.dueIsDate, isFalse);
      expect(find.textContaining('12:00'), findsOneWidget);
      await finish(tester);
    });

    testWidgets('removing the time leaves the day', (tester) async {
      await items.upsert(
        anItem(
          id: 'a',
          status: ItemStatus.nextAction,
          dueAt: DateTime(2026, 5, 21, 15, 30),
        ),
      );
      await edit(tester);
      await tap(tester, find.textContaining('3:30'));
      await tap(tester, find.byTooltip('Remove time'));
      await tap(tester, find.text('OK'));
      expect(find.text('Thu, May 21'), findsOneWidget);
      expect((await items.getById('a'))!.dueIsDate, isTrue);
      await finish(tester);
    });

    testWidgets('to Calendar, a due day asks for a time from the next hour', (
      tester,
    ) async {
      await items.upsert(
        anItem(
          id: 'a',
          status: ItemStatus.nextAction,
          dueAt: DateTime(2026, 5, 21),
        ),
      );
      await edit(tester);
      await tap(tester, find.byKey(const Key('status-field')));
      await tap(tester, find.text('Calendar').last);
      expect(timeRow, findsNothing);
      await tap(tester, find.text('OK'));
      expect(find.byType(TimePickerDialog), findsOneWidget);
      await tap(tester, find.text('OK'));
      final saved = (await items.getById('a'))!;
      expect(saved.dueAt, DateTime(2026, 5, 21, 8));
      expect(saved.dueIsDate, isFalse);
      await finish(tester);
    });
  });

  Future<void> reschedule(WidgetTester tester, Item item) async {
    await items.upsert(item);
    await pumpApp(
      tester,
      Consumer(
        builder: (context, ref, _) => TextButton(
          onPressed: () => pickAndSetDueDate(context, ref, item),
          child: const Text('open'),
        ),
      ),
      env: env,
    );
    await tap(tester, find.text('open'));
  }

  testWidgets('Reschedule asks a Calendar item for a time, others for a day', (
    tester,
  ) async {
    await reschedule(
      tester,
      anItem(
        id: 'wait',
        status: ItemStatus.waiting,
        dueAt: DateTime(2026, 5, 13),
      ),
    );
    await tapDay(tester, 20);
    await tap(tester, find.text('OK'));
    final waiting = (await items.getById('wait'))!;
    expect((waiting.dueAt, waiting.dueIsDate), (DateTime(2026, 5, 20), true));

    await reschedule(
      tester,
      anItem(
        id: 'cal',
        status: ItemStatus.calendar,
        dueAt: DateTime(2026, 5, 13, 11),
      ),
    );
    expect(timeRow, findsNothing);
    await tapDay(tester, 20);
    await tap(tester, find.text('OK'));
    await tap(tester, find.text('OK'));
    expect((await items.getById('cal'))!.dueAt, DateTime(2026, 5, 20, 11));
  });

  testWidgets('Clarify files a deadline day, shown without a time', (
    tester,
  ) async {
    await items.upsert(
      anItem(
        id: 'a',
        dueAt: DateTime(2026, 5, 21),
      ).copyWith(dueDateOnly: false),
    );
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    for (final step in [
      'Yes — there is something to do',
      'No — keep clarifying',
      "No — it's on me",
      'Yes — single next action',
      'Available now',
    ]) {
      await tap(tester, find.text(step));
    }
    // It arrived with a time of 12:00 AM.
    await tap(tester, find.textContaining('12:00'));
    await tap(tester, find.byTooltip('Remove time'));
    await tap(tester, find.text('OK'));
    expect(find.text('Thu, May 21'), findsOneWidget);
    await tap(tester, find.text('File as next action'));
    final filed = (await items.getById('a'))!;
    expect((filed.dueAt, filed.dueIsDate), (DateTime(2026, 5, 21), true));
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('Clarify keeps a captured 12:00 AM a time', (tester) async {
    await items.upsert(
      anItem(
        id: 'a',
        dueAt: DateTime(2026, 5, 21),
      ).copyWith(dueDateOnly: false),
    );
    await pumpApp(tester, const ProcessInboxScreen(), env: env);
    await tester.pumpAndSettle();
    for (final step in [
      'Yes — there is something to do',
      'No — keep clarifying',
      "No — it's on me",
      'Yes — single next action',
      'Available now',
      'File as next action',
    ]) {
      await tap(tester, find.text(step));
    }
    expect((await items.getById('a'))!.dueIsDate, isFalse);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });
}
