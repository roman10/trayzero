import 'package:cleartray/application/providers.dart' show areaRepositoryProvider;
import 'package:cleartray/core/haptic_feedback.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/inbox/inbox_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  late TestEnv env;
  late ItemRepository items;

  setUp(() async {
    env = await TestEnv.create(now: DateTime(2026, 5, 14));
    items = ItemRepository(env.db, env.clock);
  });
  tearDown(() => env.dispose());

  /// Drains the SnackBar's auto-dismiss timer so none is left pending at
  /// teardown (which `testWidgets` flags as a failure).
  Future<void> drainSnackBar(WidgetTester tester) =>
      tester.pumpAndSettle(const Duration(seconds: 5));

  testWidgets('shows empty-state when inbox is empty', (tester) async {
    await pumpApp(tester, const InboxScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Inbox zero'), findsOneWidget);
    expect(find.text('Capture'), findsOneWidget);
  });

  testWidgets('shows captured items', (tester) async {
    await items.upsert(anItem(id: 'a', title: 'Sample inbox item'));
    await pumpApp(tester, const InboxScreen(), env: env);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Sample inbox item'), findsOneWidget);
    expect(find.textContaining('Process inbox'), findsOneWidget);
  });

  testWidgets('same-title Inbox tasks identify their Area during selection', (
    tester,
  ) async {
    final areas = env.container().read(areaRepositoryProvider);
    for (final name in ['Home', 'School']) {
      await areas.upsert(Area(id: name, name: name));
      await items.upsert(
        anItem(id: name, title: 'Check receipt').copyWith(areaId: name),
      );
    }
    await pumpApp(tester, const InboxScreen(), env: env);
    await tester.pumpAndSettle();
    for (final name in ['Home', 'School']) {
      expect(
        find.bySemanticsLabel('Mark Check receipt · $name done'),
        findsOneWidget,
      );
    }
    await tester.tap(find.byTooltip('Select'));
    await tester.pumpAndSettle();
    for (final name in ['Home', 'School']) {
      expect(
        find.bySemanticsLabel(RegExp('Select Check receipt · $name')),
        findsOneWidget,
      );
    }
  });

  testWidgets('swipe-left Done completes the item without triage',
      (tester) async {
    await items.upsert(anItem(id: 'a', title: 'Already did this'));
    final cues = <HapticCue>[];
    await pumpApp(
      tester,
      const InboxScreen(),
      env: env,
      extraOverrides: [
        playHapticCueProvider.overrideWithValue((cue) async => cues.add(cue)),
      ],
    );
    // Let the staggered entrance animation finish so the card is hit-testable.
    await tester.pumpAndSettle();

    await tester.drag(find.text('Already did this'), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(cues, isEmpty);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    final done = await items.getById('a');
    expect(done!.status, ItemStatus.done);
    expect(done.completedAt, isNotNull);
    expect(cues, [HapticCue.taskCompleted]);
    expect(find.text('Already did this'), findsNothing);
    expect(find.text('Inbox zero'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);

    await drainSnackBar(tester);
  });

  testWidgets('tapping the leading circle completes the item',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await items.upsert(anItem(id: 'a', title: 'Call the bank'));
    await pumpApp(tester, const InboxScreen(), env: env);
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Mark Call the bank done'));
    await tester.pumpAndSettle();

    expect((await items.getById('a'))!.status, ItemStatus.done);
    expect(find.text('Call the bank'), findsNothing);

    await drainSnackBar(tester);
    semantics.dispose();
  });

  testWidgets('Undo returns a completed item to the inbox', (tester) async {
    await items.upsert(anItem(id: 'a', title: 'Misfired swipe'));
    await pumpApp(tester, const InboxScreen(), env: env);
    await tester.pumpAndSettle();

    await tester.drag(find.text('Misfired swipe'), const Offset(-300, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Misfired swipe'), findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    final restored = await items.getById('a');
    expect(restored!.status, ItemStatus.inbox);
    expect(restored.completedAt, isNull);
    expect(find.text('Misfired swipe'), findsOneWidget);

    await drainSnackBar(tester);
  });

  testWidgets('completing from the inbox does not flag it as a 2-min item',
      (tester) async {
    await items.upsert(anItem(id: 'a', title: 'Quick chore'));
    await pumpApp(tester, const InboxScreen(), env: env);
    await tester.pumpAndSettle();

    await tester.drag(find.text('Quick chore'), const Offset(-300, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect((await items.getById('a'))!.isTwoMin, isFalse);

    await drainSnackBar(tester);
  });

  group('batch selection', () {
    Item plain(String title) => anItem(id: title, title: title);

    /// Seeds [selected] and [unselected] as inbox items, opens the inbox,
    /// long-presses the first of [selected] to enter selection mode and taps
    /// the rest of them.
    Future<void> selectItems(
      WidgetTester tester,
      List<Item> selected, {
      List<Item> unselected = const [],
    }) async {
      for (final i in [...selected, ...unselected]) {
        await items.upsert(i);
      }
      await pumpApp(tester, const InboxScreen(), env: env);
      await tester.pumpAndSettle();
      await tester.longPress(find.text(selected.first.title));
      await tester.pumpAndSettle();
      for (final i in selected.skip(1)) {
        await tester.tap(find.text(i.title));
        await tester.pumpAndSettle();
      }
    }

    // A Future query, not watchInbox(): drift streams don't emit under the
    // widget tester's fake clock.
    Future<List<String>> inboxIds() async => (await items.allActive())
        .where((i) => i.status == ItemStatus.inbox)
        .map((i) => i.id)
        .toList()
      ..sort();

    Finder inBar(Finder f) =>
        find.descendant(of: find.byType(BottomAppBar), matching: f);

    testWidgets('bar offers Done; Delete moves to the app bar', (tester) async {
      await selectItems(tester, [plain('One')]);

      expect(inBar(find.text('Done')), findsOneWidget);
      expect(inBar(find.text('Delete')), findsNothing);
      expect(find.byTooltip('Delete'), findsOneWidget);

      // Deselecting the only item disables the bulk actions, trash included.
      await tester.tap(find.text('One'));
      await tester.pumpAndSettle();
      expect(find.text('0 selected'), findsOneWidget);
      expect(
        tester
            .widget<IconButton>(
                find.widgetWithIcon(IconButton, Icons.delete_outline))
            .onPressed,
        isNull,
      );
    });

    testWidgets('Done completes only the selected items and exits selection',
        (tester) async {
      await selectItems(
        tester,
        [plain('One'), plain('Two')],
        unselected: [plain('Three')],
      );

      await tester.tap(inBar(find.text('Done')));
      await tester.pumpAndSettle();

      expect((await items.getById('One'))!.status, ItemStatus.done);
      expect((await items.getById('Two'))!.status, ItemStatus.done);
      expect((await items.getById('Three'))!.status, ItemStatus.inbox);
      expect(find.text('Completed 2 items.'), findsOneWidget);
      // Selection mode is left and only the untouched item remains listed.
      expect(find.byType(BottomAppBar), findsNothing);
      expect(find.text('Three'), findsOneWidget);
      expect(find.text('One'), findsNothing);

      await drainSnackBar(tester);
    });

    testWidgets('Undo restores the batch and drops spawned recurrences',
        (tester) async {
      await selectItems(tester, [
        plain('Plain'),
        // Completing a recurring item spawns a successor instance.
        anItem(
          id: 'Daily',
          title: 'Water plants',
          deferUntil: DateTime(2026, 5, 14),
          recurrence: Recurrence.daily,
        ),
      ]);

      await tester.tap(inBar(find.text('Done')));
      await tester.pumpAndSettle();
      expect((await items.getById('Plain'))!.status, ItemStatus.done);
      expect((await items.getById('Daily'))!.status, ItemStatus.done);
      // The recurring item's successor is clarified work: it spawns as a
      // next action, not back into the inbox.
      expect(await inboxIds(), isEmpty);
      final successor = (await items.allActive()).single;
      expect(successor.id, isNot('Daily'));
      expect(successor.status, ItemStatus.nextAction);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      // Both originals are back and the spawned successor is gone.
      expect(await inboxIds(), ['Daily', 'Plain']);
      expect((await items.getById('Plain'))!.completedAt, isNull);
      expect((await items.getById('Daily'))!.completedAt, isNull);
      expect(await items.getById(successor.id), isNull);

      await drainSnackBar(tester);
    });

    testWidgets('trash icon deletes the selection, with Undo', (tester) async {
      await selectItems(tester, [plain('One'), plain('Two')]);

      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();

      // Soft-deleted: hidden from the inbox and awaiting the Undo window.
      expect((await items.getById('One'))!.status, ItemStatus.trashed);
      expect((await items.getById('Two'))!.status, ItemStatus.trashed);
      expect(find.text('Deleted 2 items.'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect((await items.getById('One'))!.status, ItemStatus.inbox);
      expect((await items.getById('Two'))!.status, ItemStatus.inbox);

      await drainSnackBar(tester);
    });

    testWidgets(
        'Next action has Undo that brings back the dates it set aside',
        (tester) async {
      final due = DateTime(2026, 5, 20, 9);
      await selectItems(tester, [
        anItem(id: 'Dated', title: 'Dated', dueAt: due),
        anItem(
          id: 'Weekly',
          title: 'Water plants',
          dueAt: due,
          recurrence: Recurrence.weekly,
        ),
      ], unselected: [plain('Other')]);

      await tester.tap(inBar(find.text('Next action')));
      await tester.pumpAndSettle();
      expect(find.text('These 2 items have deadlines'), findsOneWidget);
      await tester.tap(find.text('Remove deadlines'));
      await tester.pumpAndSettle();

      final dated = (await items.getById('Dated'))!;
      expect(dated.status, ItemStatus.nextAction);
      // A next action cannot hold a hard date.
      expect(dated.dueAt, isNull);
      // A repeating item keeps its anchor as a tickler, so the series lives.
      final weekly = (await items.getById('Weekly'))!;
      expect(weekly.dueAt, isNull);
      expect(weekly.deferUntil, due);
      expect(find.text('Moved 2 to Next action.'), findsOneWidget);
      expect(find.byType(BottomAppBar), findsNothing);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      expect(await inboxIds(), ['Dated', 'Other', 'Weekly']);
      expect((await items.getById('Dated'))!.dueAt, due);
      final restored = (await items.getById('Weekly'))!;
      expect(restored.dueAt, due);
      expect(restored.deferUntil, isNull);

      await drainSnackBar(tester);
    });

    testWidgets('Next action without deadlines files without asking',
        (tester) async {
      await selectItems(tester, [plain('One'), plain('Two')]);

      await tester.tap(inBar(find.text('Next action')));
      await tester.pumpAndSettle();

      expect(find.textContaining('deadline'), findsNothing);
      expect((await items.getById('One'))!.status, ItemStatus.nextAction);
      expect((await items.getById('Two'))!.status, ItemStatus.nextAction);
      expect(find.text('Moved 2 to Next action.'), findsOneWidget);

      await drainSnackBar(tester);
    });

    testWidgets('a mixed batch keeps deadlines in Calendar, with Undo',
        (tester) async {
      final due = DateTime(2026, 5, 15, 9);
      await selectItems(tester, [
        anItem(id: 'Taxes', title: 'Send tax documents', dueAt: due),
        plain('One'),
        plain('Two'),
      ]);

      await tester.tap(inBar(find.text('Next action')));
      await tester.pumpAndSettle();
      expect(find.text('1 of 3 items has a deadline'), findsOneWidget);
      await tester.tap(find.text('Keep deadline in Calendar'));
      await tester.pumpAndSettle();

      final taxes = (await items.getById('Taxes'))!;
      expect(taxes.status, ItemStatus.calendar);
      expect(taxes.dueAt, due);
      // The kept deadline's reminder is armed.
      expect(env.scheduler.scheduled.where((n) => n.at == due), isNotEmpty);
      expect((await items.getById('One'))!.status, ItemStatus.nextAction);
      expect((await items.getById('Two'))!.status, ItemStatus.nextAction);
      expect(
        find.text('Moved 2 to Next action. Moved 1 to Calendar.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(await inboxIds(), ['One', 'Taxes', 'Two']);

      await drainSnackBar(tester);
    });

    testWidgets('dismissing the deadline question keeps the selection',
        (tester) async {
      await selectItems(tester, [
        anItem(
          id: 'Taxes',
          title: 'Send tax documents',
          dueAt: DateTime(2026, 5, 15, 9),
        ),
        plain('One'),
      ]);

      await tester.tap(inBar(find.text('Next action')));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(await inboxIds(), ['One', 'Taxes']);
      expect(find.text('2 selected'), findsOneWidget);
    });

    testWidgets('Someday has Undo', (tester) async {
      await selectItems(tester, [plain('One'), plain('Two')]);

      await tester.tap(inBar(find.text('Someday')));
      await tester.pumpAndSettle();
      expect((await items.getById('One'))!.status, ItemStatus.someday);
      expect((await items.getById('Two'))!.status, ItemStatus.someday);
      expect(find.text('Moved 2 to Someday.'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(await inboxIds(), ['One', 'Two']);

      await drainSnackBar(tester);
    });

    testWidgets(
        'Project links the items, says they stay in the Inbox, with Undo',
        (tester) async {
      await ProjectRepository(env.db).upsert(
        Project(
          id: 'move',
          title: 'Move house',
          status: ProjectStatus.active,
          createdAt: env.clock.now(),
          updatedAt: env.clock.now(),
        ),
      );
      await selectItems(tester, [plain('One'), plain('Two')]);

      await tester.tap(inBar(find.text('Project')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Move house'));
      await tester.pumpAndSettle();

      for (final id in ['One', 'Two']) {
        final item = (await items.getById(id))!;
        expect(item.projectId, 'move');
        expect(item.status, ItemStatus.inbox);
      }
      expect(
        find.text('Linked 2 to the project. They stay in Inbox to clarify.'),
        findsOneWidget,
      );
      expect(find.text('One'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect((await items.getById('One'))!.projectId, isNull);
      expect((await items.getById('Two'))!.projectId, isNull);

      await drainSnackBar(tester);
    });

    testWidgets('the delete is final once the Undo window closes',
        (tester) async {
      await selectItems(tester, [plain('One'), plain('Two')]);

      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();
      await drainSnackBar(tester);

      expect(await items.getById('One'), isNull);
      expect(await items.getById('Two'), isNull);
    });
  });
}
