import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/calendar_aware_date_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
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

  Future<void> openPicker(WidgetTester tester) async {
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showCalendarAwareDatePicker(
            context: context,
            firstDate: DateTime(2026, 5, 14),
            lastDate: DateTime(2027, 5, 14),
            initialDate: DateTime(2026, 5, 14),
          ),
          child: const Text('open'),
        ),
      ),
      env: env,
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('marks days with open Calendar items and lists the selected '
      "day's items", (tester) async {
    await items.upsert(
      anItem(
        id: 'm',
        title: 'Medical appointment',
        status: ItemStatus.calendar,
        dueAt: DateTime(2026, 5, 20, 10),
      ),
    );
    await items.upsert(
      anItem(
        id: 'b',
        title: 'Mum’s birthday',
        status: ItemStatus.calendar,
        dueAt: DateTime(2026, 5, 20),
      ).copyWith(isAllDay: true),
    );
    // A next action with a deadline gets a dot; a finished Calendar item
    // doesn't.
    await items.upsert(
      anItem(
        id: 'n',
        title: 'Draft slides',
        status: ItemStatus.nextAction,
        dueAt: DateTime(2026, 5, 21, 17),
      ),
    );
    await items.upsert(
      anItem(
        id: 'd',
        title: 'Old meeting',
        status: ItemStatus.calendar,
        dueAt: DateTime(2026, 5, 22, 9),
        completedAt: DateTime(2026, 5, 14, 8),
      ),
    );
    await openPicker(tester);

    expect(find.byKey(const ValueKey('date-picker-dot-20')), findsOneWidget);
    expect(find.byKey(const ValueKey('date-picker-dot-21')), findsOneWidget);
    expect(find.byKey(const ValueKey('date-picker-dot-22')), findsNothing);
    expect(find.byKey(const Key('date-picker-day-items')), findsNothing);
    expect(
      tester
          .getSemantics(find.byKey(const ValueKey('date-picker-day-20')))
          .label,
      contains('2 things scheduled or due'),
    );

    await tester.tap(find.byKey(const ValueKey('date-picker-day-20')));
    await tester.pumpAndSettle();
    expect(find.text('Medical appointment'), findsOneWidget);
    expect(find.text('10:00 AM'), findsOneWidget);
    expect(find.text('Mum’s birthday'), findsOneWidget);
    expect(find.text('All day'), findsOneWidget);
    // Order follows the day: the all-day item (midnight) first.
    expect(
      tester.getTopLeft(find.text('Mum’s birthday')).dy,
      lessThan(tester.getTopLeft(find.text('Medical appointment')).dy),
    );
  });

  // The dialog's middle scrolls on the default test surface, so bring a
  // control into view before tapping it.
  Future<void> tapInView(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
  }

  Future<void> addSlots(int day, int count) async {
    for (var h = 9; h < 9 + count; h++) {
      await items.upsert(
        anItem(
          id: 'c$day-$h',
          title: 'Slot $h',
          status: ItemStatus.calendar,
          dueAt: DateTime(2026, 5, day, h),
        ),
      );
    }
  }

  testWidgets('caps the list; the rest can be shown and hidden again', (
    tester,
  ) async {
    await addSlots(14, 5);
    await openPicker(tester);
    // Today is selected initially, so its items are listed straight away.
    expect(find.text('Slot 9'), findsOneWidget);
    expect(find.text('Slot 11'), findsOneWidget);
    expect(find.text('Slot 12'), findsNothing);
    expect(find.text('Show 2 more'), findsOneWidget);
    expect(find.byIcon(Icons.expand_more), findsOneWidget);
    final toggle = find.byKey(const Key('date-picker-day-items-toggle'));
    expect(tester.getSize(toggle).height, greaterThanOrEqualTo(40));
    final semantics = tester.ensureSemantics();
    expect(
      tester.getSemantics(toggle),
      isSemantics(
        label: 'Show 2 more',
        isButton: true,
        hasExpandedState: true,
        isExpanded: false,
        hasTapAction: true,
      ),
    );

    await tapInView(tester, toggle);
    await tester.pumpAndSettle();
    expect(find.text('Slot 12'), findsOneWidget);
    expect(find.text('Slot 13'), findsOneWidget);
    expect(find.text('Show less'), findsOneWidget);
    expect(find.byIcon(Icons.expand_less), findsOneWidget);
    expect(
      tester.getSemantics(toggle),
      isSemantics(
        label: 'Show less',
        hasExpandedState: true,
        isExpanded: true,
      ),
    );
    semantics.dispose();

    await tapInView(tester, toggle);
    await tester.pumpAndSettle();
    expect(find.text('Slot 12'), findsNothing);
    expect(find.text('Show 2 more'), findsOneWidget);
  });

  testWidgets('a day with three entries or fewer has no toggle', (
    tester,
  ) async {
    await addSlots(14, 3);
    await openPicker(tester);
    expect(find.text('Slot 11'), findsOneWidget);
    expect(find.byKey(const Key('date-picker-day-items-toggle')), findsNothing);
  });

  testWidgets('picking another day collapses the list again', (tester) async {
    await addSlots(14, 5);
    await addSlots(20, 4);
    await openPicker(tester);
    await tapInView(tester, find.text('Show 2 more'));
    await tester.pumpAndSettle();
    expect(find.text('Slot 13'), findsOneWidget);

    await tapInView(tester, find.byKey(const ValueKey('date-picker-day-20')));
    await tester.pumpAndSettle();
    expect(find.text('Slot 12'), findsNothing);
    expect(find.text('Show 1 more'), findsOneWidget);

    await tapInView(tester, find.text('Show 1 more'));
    await tester.pumpAndSettle();
    expect(find.text('Slot 12'), findsOneWidget);
    // Back to the first day: collapsed, not remembered.
    await tapInView(tester, find.byKey(const ValueKey('date-picker-day-14')));
    await tester.pumpAndSettle();
    expect(find.text('Show 2 more'), findsOneWidget);
    expect(find.text('Slot 12'), findsNothing);
  });

  testWidgets('shows one dot per entry, up to three', (tester) async {
    await addSlots(15, 1);
    await addSlots(16, 2);
    await addSlots(17, 5);
    await openPicker(tester);
    int dots(int day) => tester
        .widget<Row>(find.byKey(ValueKey('date-picker-dot-$day')))
        .children
        .length;
    expect(dots(15), 1);
    expect(dots(16), 2);
    expect(dots(17), 3);
  });

  testWidgets('a long list scrolls between a fixed header and actions', (
    tester,
  ) async {
    const screen = Size(375, 667);
    await tester.binding.setSurfaceSize(screen);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    DateTime? picked;
    await addSlots(14, 12);
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => picked = await showCalendarAwareDatePicker(
            context: context,
            firstDate: DateTime(2026, 5, 14),
            lastDate: DateTime(2027, 5, 14),
            initialDate: DateTime(2026, 5, 14),
          ),
          child: const Text('open'),
        ),
      ),
      env: env,
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tapInView(tester, find.text('Show 9 more'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final ok = find.text('OK');
    expect(tester.getRect(ok).bottom, lessThanOrEqualTo(screen.height));

    // The last entry is below the fold but reachable by scrolling.
    final last = find.text('Slot 20');
    expect(last, findsOneWidget);
    expect(tester.getRect(last).top, greaterThan(screen.height));
    await tester.scrollUntilVisible(
      last,
      100,
      scrollable: find
          .descendant(
            of: find.byType(Dialog),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(tester.getRect(last).bottom, lessThanOrEqualTo(screen.height));

    // The header and OK stayed on screen throughout.
    expect(find.text('Thu, May 14'), findsOneWidget);
    expect(
      tester.getRect(find.text('Thu, May 14')).top,
      greaterThanOrEqualTo(0),
    );
    expect(tester.getRect(ok).bottom, lessThanOrEqualTo(screen.height));
    await tester.tap(ok);
    await tester.pumpAndSettle();
    expect(picked, DateTime(2026, 5, 14));
  });

  testWidgets('OK returns the chosen day; days before the range are inert', (
    tester,
  ) async {
    DateTime? picked;
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => picked = await showCalendarAwareDatePicker(
            context: context,
            firstDate: DateTime(2026, 5, 14),
            lastDate: DateTime(2027, 5, 14),
            initialDate: DateTime(2026, 5, 14),
          ),
          child: const Text('open'),
        ),
      ),
      env: env,
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('date-picker-day-10')));
    await tester.pumpAndSettle();
    expect(find.text('Thu, May 14'), findsOneWidget);

    await tester.tap(find.tooltip('Next month'));
    await tester.pumpAndSettle();
    expect(find.text('June 2026'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('date-picker-day-3')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(picked, DateTime(2026, 6, 3));
  });

  testWidgets('typed date is returned from input mode', (tester) async {
    DateTime? picked;
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => picked = await showCalendarAwareDatePicker(
            context: context,
            firstDate: DateTime(2026, 5, 14),
            lastDate: DateTime(2027, 5, 14),
            initialDate: DateTime(2026, 5, 14),
          ),
          child: const Text('open'),
        ),
      ),
      env: env,
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.tooltip('Switch to input'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '07/04/2026');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(picked, DateTime(2026, 7, 4));
  });

  testWidgets('fits at 3x text on a small phone', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await items.upsert(
      anItem(
        id: 'm',
        title: 'Medical appointment with a long title that needs to wrap',
        status: ItemStatus.calendar,
        dueAt: DateTime(2026, 5, 14, 10),
      ),
    );
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showCalendarAwareDatePicker(
            context: context,
            firstDate: DateTime(2026, 5, 14),
            lastDate: DateTime(2027, 5, 14),
            initialDate: DateTime(2026, 5, 14),
          ),
          child: const Text('open'),
        ),
      ),
      env: env,
      textScaler: const TextScaler.linear(3),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('date-picker-day-items')), findsOneWidget);
  });

  testWidgets('the month label is shown in full', (tester) async {
    // Wide enough for the label beside the arrows (the test font is wide),
    // but only if the label gets all the free width, not half of it.
    await tester.binding.setSurfaceSize(const Size(600, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await openPicker(tester);
    // September is the longest English month name.
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.tooltip('Next month'));
      await tester.pumpAndSettle();
    }
    final label = tester.renderObject<RenderParagraph>(
      find.text('September 2026'),
    );
    expect(label.didExceedMaxLines, isFalse);
  });

  testWidgets('deadlines are listed as Due after Calendar items, including '
      'active projects', (tester) async {
    final projects = ProjectRepository(env.db);
    await items.upsert(
      anItem(
        id: 'm',
        title: 'Medical appointment',
        status: ItemStatus.calendar,
        dueAt: DateTime(2026, 5, 14, 15),
      ),
    );
    await items.upsert(
      anItem(
        id: 'a',
        title: 'Draft slides',
        status: ItemStatus.nextAction,
        dueAt: DateTime(2026, 5, 14, 9),
      ),
    );
    for (final (id, title, status) in [
      ('p1', 'Team presentation delivered', ProjectStatus.active),
      ('p2', 'Paused project', ProjectStatus.onHold),
    ]) {
      await projects.upsert(
        Project(
          id: id,
          title: title,
          status: status,
          dueAt: DateTime(2026, 5, 14),
          createdAt: env.clock.now(),
          updatedAt: env.clock.now(),
        ),
      );
    }
    await openPicker(tester);

    // Today is selected: the Calendar item first, then deadlines by time.
    final rows = [
      'Medical appointment',
      'Team presentation delivered',
      'Draft slides',
    ].map((t) => tester.getTopLeft(find.text(t)).dy).toList();
    expect(rows, orderedEquals([...rows]..sort()));
    expect(find.text('Due'), findsNWidgets(2));
    expect(find.text('3:00 PM'), findsOneWidget);
    expect(find.text('Paused project'), findsNothing);
  });

  testWidgets('the item being dated does not mark its own day', (tester) async {
    await items.upsert(
      anItem(
        id: 'a',
        title: 'Draft slides',
        status: ItemStatus.nextAction,
        dueAt: DateTime(2026, 5, 20, 17),
      ),
    );
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showCalendarAwareDatePicker(
            context: context,
            firstDate: DateTime(2026, 5, 14),
            lastDate: DateTime(2027, 5, 14),
            initialDate: DateTime(2026, 5, 20),
            excludeId: 'a',
          ),
          child: const Text('open'),
        ),
      ),
      env: env,
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('date-picker-dot-20')), findsNothing);
    expect(find.text('Draft slides'), findsNothing);
  });
}
