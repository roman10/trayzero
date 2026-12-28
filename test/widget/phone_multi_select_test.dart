import 'package:cleartray/data/db/database.dart' show ContextsCompanion;
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/item_card.dart';
import 'package:cleartray/features/engage/engage_screen.dart';
import 'package:cleartray/features/review/review_screen.dart';
import 'package:cleartray/features/search/search_controller.dart'
    show searchTypingPause;
import 'package:cleartray/features/search/search_screen.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  late TestEnv env;
  late ItemRepository items;

  setUp(() async {
    env = await TestEnv.create(now: DateTime(2026, 5, 14, 9));
    items = ItemRepository(env.db, env.clock);
  });
  tearDown(() => env.dispose());

  Future<Item> stored(WidgetTester tester, String id) async =>
      (await tester.runAsync(() => items.getById(id)))!;

  Future<void> tapAction(WidgetTester tester, String label) async {
    final action = find.descendant(
      of: find.byType(BottomAppBar),
      matching: find.text(label),
    );
    await tester.ensureVisible(action);
    await tester.pumpAndSettle();
    await tester.tap(action);
    await tester.pumpAndSettle();
  }

  group('Next actions', () {
    setUp(() async {
      for (final id in ['a', 'b', 'c']) {
        await items.upsert(
          anItem(id: id, title: 'Task $id', status: ItemStatus.nextAction),
        );
      }
    });

    Future<void> pump(
      WidgetTester tester, {
      Locale locale = const Locale('en'),
      TextScaler textScaler = TextScaler.noScaling,
    }) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await pumpApp(
        tester,
        const EngageScreen(),
        env: env,
        locale: locale,
        textScaler: textScaler,
      );
      await tester.pumpAndSettle();
    }

    testWidgets('Select completes several at once, with one Undo', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.byTooltip('Select'));
      await tester.pumpAndSettle();
      expect(find.text('0 selected'), findsOneWidget);
      expect(find.text('Tap the items to change'), findsOneWidget);

      await tester.tap(find.text('Task a'));
      await tester.tap(find.text('Task c'));
      await tester.pumpAndSettle();
      expect(find.text('2 selected'), findsOneWidget);
      await tapAction(tester, 'Complete');

      expect(find.text('2 selected'), findsNothing);
      expect((await stored(tester, 'a')).status, ItemStatus.done);
      expect((await stored(tester, 'b')).status, ItemStatus.nextAction);
      expect((await stored(tester, 'c')).status, ItemStatus.done);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect((await stored(tester, 'a')).status, ItemStatus.nextAction);
      expect((await stored(tester, 'c')).status, ItemStatus.nextAction);
    });

    testWidgets('a long press starts, Back ends it', (tester) async {
      await pump(tester);
      final before = tester.getTopLeft(find.text('Task b'));
      await tester.longPress(find.text('Task b'));
      await tester.pumpAndSettle();
      expect(find.text('1 selected'), findsOneWidget);
      // The rows stay under the finger.
      expect(
        tester.getTopLeft(find.text('Task b')).dy,
        moreOrLessEquals(before.dy, epsilon: 4),
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('1 selected'), findsNothing);
      expect(find.byTooltip('Select'), findsOneWidget);
    });

    testWidgets('Delete asks first, and Cancel keeps the picks', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.byTooltip('Select'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      expect(find.text('3 selected'), findsOneWidget);
      await tapAction(tester, 'Delete');
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Cancel'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('3 selected'), findsOneWidget);
      expect((await stored(tester, 'a')).status, ItemStatus.nextAction);
    });

    testWidgets('someday files them together', (tester) async {
      await pump(tester);
      await tester.longPress(find.text('Task a'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Task b'));
      await tester.pumpAndSettle();
      await tapAction(tester, 'Someday');
      expect((await stored(tester, 'a')).status, ItemStatus.someday);
      expect((await stored(tester, 'b')).status, ItemStatus.someday);
    });

    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets('$locale bars fit a compact phone at 3x', (tester) async {
        await pump(
          tester,
          locale: locale,
          textScaler: const TextScaler.linear(3),
        );
        final l = AppLocalizations.of(tester.element(find.byType(Scaffold)));
        await tester.tap(find.byTooltip(l.select));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.byTooltip(l.selectAll));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        // The last action can be reached.
        final delete = find.text(l.delete);
        await tester.ensureVisible(delete);
        await tester.pumpAndSettle();
        expect(delete.hitTestable(), findsOneWidget);
      });
    }
  });

  testWidgets('Search results change together', (tester) async {
    for (final id in ['a', 'b']) {
      await items.upsert(
        anItem(id: id, title: 'Quote $id', status: ItemStatus.nextAction),
      );
    }
    await pumpApp(tester, const SearchScreen(), env: env);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Select'), findsNothing);
    await tester.enterText(find.byType(TextField), 'quote');
    await tester.pump(searchTypingPause);
    await tester.pumpAndSettle();
    await tester.longPress(find.byType(ItemCard).first);
    await tester.pumpAndSettle();
    expect(find.text('1 selected'), findsOneWidget);
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tapAction(tester, 'Someday');
    expect((await stored(tester, 'a')).status, ItemStatus.someday);
    expect((await stored(tester, 'b')).status, ItemStatus.someday);
    // The query is still there, and the keyboard stays away.
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, 'quote');
    expect(field.focusNode!.hasFocus, isFalse);
  });

  testWidgets('Review picks within one bucket', (tester) async {
    for (final id in ['w1', 'w2']) {
      await items.upsert(
        anItem(id: id, title: 'Reply $id', status: ItemStatus.waiting),
      );
    }
    await items.upsertAll([
      anItem(id: 's1', title: 'Learn sailing', status: ItemStatus.someday),
      anItem(id: 's2', title: 'Visit Japan', status: ItemStatus.someday),
    ]);
    await tester.binding.setSurfaceSize(const Size(400, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(tester, const ReviewScreen(), env: env);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Waiting for'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Someday / Maybe'));
    await tester.pumpAndSettle();
    expect(find.text('Select'), findsNWidgets(2));

    await tester.tap(find.text('Select').first);
    await tester.pumpAndSettle();
    expect(find.text('0 selected'), findsOneWidget);
    // Another bucket's row is out of reach.
    await tester.tap(find.text('Visit Japan'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('0 selected'), findsOneWidget);
    expect(
      tester
          .widgetList<ItemCard>(find.byType(ItemCard))
          .where((card) => card.selectionMode),
      hasLength(2),
    );
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(find.text('2 selected'), findsOneWidget);
    await tapAction(tester, 'Next action');
    expect((await stored(tester, 'w1')).status, ItemStatus.nextAction);
    expect((await stored(tester, 'w2')).status, ItemStatus.nextAction);
    expect((await stored(tester, 's2')).status, ItemStatus.someday);
    expect(find.text('Review'), findsOneWidget);
  });

  group('Rescheduling Calendar items', () {
    final before = [
      anItem(
        id: 'early',
        title: 'Standup',
        status: ItemStatus.calendar,
        dueAt: DateTime(2026, 5, 18, 9),
        recurrence: Recurrence.weekly,
        recurrenceByWeekdays: const [DateTime.monday],
      ),
      anItem(
        id: 'late',
        title: 'Dentist',
        status: ItemStatus.calendar,
        contextId: 'town',
        dueAt: DateTime(2026, 5, 19, 14, 30),
      ).copyWith(isAppointment: true, timeEstimateMinutes: 90),
      anItem(
        id: 'day',
        title: 'Call the bank',
        status: ItemStatus.calendar,
        dueAt: DateTime(2026, 5, 21),
      ).copyWith(isAllDay: true),
    ];

    Future<void> pump(
      WidgetTester tester, {
      required List<String> pick,
    }) async {
      await env.db
          .into(env.db.contexts)
          .insert(ContextsCompanion.insert(id: 'town', name: '@Town'));
      await items.upsertAll([
        ...before,
        anItem(
          id: 'past',
          title: 'Missed call',
          status: ItemStatus.calendar,
          dueAt: DateTime(2026, 5, 12, 10),
        ),
      ]);
      await tester.binding.setSurfaceSize(const Size(400, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await pumpApp(tester, const ReviewScreen(), env: env);
      await tester.pumpAndSettle();
      final card = find.widgetWithText(ItemCard, pick.first);
      if (card.evaluate().isEmpty) {
        await tester.tap(find.text('Calendar'));
        await tester.pumpAndSettle();
      }
      await tester.longPress(find.text(pick.first));
      await tester.pumpAndSettle();
      for (final title in pick.skip(1)) {
        await tester.tap(find.text(title));
        await tester.pumpAndSettle();
      }
      expect(find.text('${pick.length} selected'), findsOneWidget);
    }

    /// Picks the 25th in the open date picker.
    Future<void> chooseDay(WidgetTester tester) async {
      await tester.tap(find.text('25'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
    }

    testWidgets('a mixed batch asks for a day and keeps each time, with one '
        'Undo', (tester) async {
      await pump(tester, pick: ['Standup', 'Dentist', 'Call the bank']);
      final stored0 = {
        for (final i in before) i.id: await stored(tester, i.id),
      };
      await tapAction(tester, 'Reschedule');
      await chooseDay(tester);
      expect(find.byType(TimePickerDialog), findsNothing);
      expect(
        find.text('Moved 3 items to Mon, May 25. Times kept.'),
        findsOneWidget,
      );

      final early = await stored(tester, 'early');
      expect(early.dueAt, DateTime(2026, 5, 25, 9));
      expect(early.isAllDay, isFalse);
      expect(early.recurrence, Recurrence.weekly);
      expect(early.recurrenceByWeekdays, [DateTime.monday]);
      final late = await stored(tester, 'late');
      expect(late.dueAt, DateTime(2026, 5, 25, 14, 30));
      expect(late.isAppointment, isTrue);
      expect(late.timeEstimateMinutes, 90);
      expect(late.contextId, 'town');
      final day = await stored(tester, 'day');
      expect(day.dueAt, DateTime(2026, 5, 25));
      expect(day.isAllDay, isTrue);
      expect(day.dueIsDate, isTrue);
      // Reminders follow, each at its own time.
      expect(
        env.scheduler.scheduled.map((n) => n.at),
        containsAll([DateTime(2026, 5, 25, 9), DateTime(2026, 5, 25, 14, 30)]),
      );

      env.scheduler.scheduled.clear();
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      for (final MapEntry(key: id, value: was) in stored0.entries) {
        final now = await stored(tester, id);
        expect(now.dueAt, was.dueAt);
        expect(now.isAllDay, was.isAllDay);
        expect(now.dueIsDate, was.dueIsDate);
        expect(now.recurrence, was.recurrence);
      }
      expect(
        env.scheduler.scheduled.map((n) => n.at),
        containsAll([DateTime(2026, 5, 18, 9), DateTime(2026, 5, 19, 14, 30)]),
      );
    });

    testWidgets('all-day items alone do not mention times', (tester) async {
      await pump(tester, pick: ['Call the bank']);
      await tapAction(tester, 'Reschedule');
      await chooseDay(tester);
      expect(find.text('Moved 1 item to Mon, May 25.'), findsOneWidget);
      expect((await stored(tester, 'day')).isAllDay, isTrue);
    });

    testWidgets('a time changed while the picker is open is kept, and an item '
        'completed meanwhile stays completed', (tester) async {
      await pump(tester, pick: ['Standup', 'Dentist']);
      await tapAction(tester, 'Reschedule');
      final early0 = await stored(tester, 'early');
      final late0 = await stored(tester, 'late');
      await items.upsert(late0.copyWith(dueAt: DateTime(2026, 5, 19, 16)));
      await items.upsert(
        early0.copyWith(
          status: ItemStatus.done,
          previousStatus: ItemStatus.calendar,
          completedAt: DateTime(2026, 5, 14, 9),
        ),
      );
      await tester.pumpAndSettle();
      await chooseDay(tester);
      expect(
        find.text('Moved 1 item to Mon, May 25. Time kept.'),
        findsOneWidget,
      );
      expect(
        (await stored(tester, 'late')).dueAt,
        DateTime(2026, 5, 25, 16),
      );
      final early = await stored(tester, 'early');
      expect(early.status, ItemStatus.done);
      expect(early.dueAt, DateTime(2026, 5, 18, 9));
    });

    testWidgets('cancelling the day changes nothing and keeps the picks', (
      tester,
    ) async {
      await pump(tester, pick: ['Standup', 'Dentist']);
      await tapAction(tester, 'Reschedule');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('2 selected'), findsOneWidget);
      expect((await stored(tester, 'early')).dueAt, DateTime(2026, 5, 18, 9));
    });

    testWidgets('All leaves a past-due item out', (tester) async {
      await pump(tester, pick: ['Standup']);
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      expect(find.text('3 selected'), findsOneWidget);
      await tapAction(tester, 'Reschedule');
      await chooseDay(tester);
      expect(
        (await stored(tester, 'past')).dueAt,
        DateTime(2026, 5, 12, 10),
      );
    });
  });
}
