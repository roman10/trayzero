import 'dart:async';

import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/app/theme.dart';
import 'package:cleartray/data/db/database.dart' hide ItemRow;
import 'package:cleartray/data/repositories/area_repository.dart';
import 'package:cleartray/data/repositories/context_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/capture/capture_sheet.dart';
import 'package:cleartray/features/common/desktop_capture_scope.dart';
import 'package:cleartray/features/common/item_row.dart';
import 'package:cleartray/features/common/priority_selector.dart';
import 'package:cleartray/features/common/undo_snack_bar.dart';
import 'package:cleartray/features/process/clarify_one_screen.dart';
import 'package:cleartray/features/process/edit_captured_sheet.dart';
import 'package:cleartray/features/inbox/inbox_screen.dart';
import 'package:cleartray/features/process/process_inbox_screen.dart';
import 'package:cleartray/features/projects/project_detail_screen.dart';
import 'package:cleartray/features/shell/desktop_sidebar.dart';
import 'package:cleartray/features/shell/desktop_toolbar.dart';
import 'package:cleartray/features/shell/shell_destinations.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';

const _mac = TargetPlatformVariant({TargetPlatform.macOS});
const _desktop = TargetPlatformVariant({
  TargetPlatform.macOS,
  TargetPlatform.windows,
  TargetPlatform.linux,
});
const _mobile = TargetPlatformVariant({
  TargetPlatform.iOS,
  TargetPlatform.android,
});

const _wide = Size(1280, 900);

/// Too narrow for the queue beside the outcomes: the step-by-step flow.
const _narrow = Size(760, 900);

final _now = DateTime(2026, 5, 14, 9);

void _window(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// The Process screen in a window of [size], with the app's ⌘Z / Ctrl+Z
/// Undo above it as in the app.
Future<ProviderContainer> _pump(
  WidgetTester tester,
  TestEnv env, {
  Size size = _wide,
  List<Override> overrides = const [],
}) async {
  _window(tester, size);
  final container = ProviderContainer(overrides: env.overrides(overrides));
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => AppUndoShortcuts(child: child!),
        // One-screen Clarify shows only in the desktop shell beside the
        // sidebar.
        home: DesktopCaptureScope(
          active: true,
          focusField: () {},
          child: const ProcessInboxScreen(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String text) =>
    _tap(tester, find.text(text).last);

/// The items left to clarify, in the queue.
Finder get _queueRows => find.byType(ItemRow);

/// The title of the item being clarified.
String _clarifying(WidgetTester tester) => tester
    .widget<Text>(
      find.descendant(
        of: find.byKey(const Key('clarify-title')),
        matching: find.byType(Text),
      ),
    )
    .data!;

Finder _outcome(ClarifyOutcome outcome) => find.byKey(ValueKey(outcome));

Item _seed(String id, String title, {int minutesAgo = 0}) => anItem(
  id: id,
  title: title,
  createdAt: _now.subtract(Duration(minutes: minutesAgo)),
);

/// Everything a decision stores on the item, to compare the two flows.
List<Object?> _stored(Item? i) => i == null
    ? const ['purged']
    : [
        i.title,
        i.notes,
        i.status,
        i.projectId,
        i.sectionId,
        i.areaId,
        i.contextId,
        i.dueAt,
        i.deferUntil,
        i.waitingOn,
        i.priority,
        i.energy,
        i.timeEstimateMinutes,
        i.isTwoMin,
        i.isAppointment,
        i.isAllDay,
        i.completedAt,
        i.previousStatus,
        i.sortOrder,
        i.recurrence,
        i.recurrenceInterval,
        i.recurrenceUntil,
        i.recurrenceCount,
        i.recurrenceByWeekdays,
      ];

typedef _Result = ({
  List<Object?> item,
  List<DateTime> reminders,
  List<Object?> filings,
  List<Object?> sections,
  List<Object?> somedayFilings,
  List<Object?> somedaySections,
  List<Object?> projects,
  List<String> messages,
});

/// Clarifies the seeded inbox item 'a' in a fresh database, through the
/// step-by-step flow (a narrow window) or on one screen (a wide one), and
/// returns what was stored.
Future<_Result> _clarify(
  WidgetTester tester, {
  required bool oneScreen,
  required Future<void> Function(TestEnv env) seed,
  required Future<void> Function() drive,
}) async {
  final env = await TestEnv.create(now: _now);
  var closed = false;
  addTearDown(() async {
    if (!closed) await env.dispose();
  });
  await seed(env);
  final container = await _pump(
    tester,
    env,
    size: oneScreen ? _wide : _narrow,
  );
  expect(
    find.byType(ClarifyOneScreen),
    oneScreen ? findsOneWidget : findsNothing,
  );
  await drive();
  final messages = [
    for (final bar in tester.widgetList<SnackBar>(find.byType(SnackBar)))
      ...tester
          .widgetList<Text>(
            find.descendant(
              of: find.byWidget(bar.content),
              matching: find.byType(Text),
              matchRoot: true,
            ),
          )
          .map((t) => t.data ?? ''),
  ];
  final db = env.db;
  // One-shot reads: drift's watch streams wait on timers the test clock
  // never runs.
  final projectRepo = ProjectRepository(db);
  final projects = [
    for (final row in await db.select(db.projects).get())
      (await projectRepo.getById(row.id))!,
  ];
  final result = (
    item: _stored(await ItemRepository(db, env.clock).getById('a')),
    reminders: [for (final r in env.scheduler.scheduled) r.at],
    filings: [
      for (final f in await db.select(db.referenceFilings).get())
        (f.itemId, f.sectionId),
    ],
    sections: [
      for (final s in await db.select(db.referenceSections).get())
        (s.id, s.name),
    ],
    somedayFilings: [
      for (final f in await db.select(db.somedayFilings).get())
        (f.itemId, f.sectionId),
    ],
    somedaySections: [
      for (final s in await db.select(db.somedaySections).get())
        (s.id, s.name),
    ],
    projects: [
      for (final p in projects) (p.id, p.title, p.dueAt, p.status),
    ],
    messages: messages,
  );
  // Let the snackbar close (a trash is purged then), then close this run's
  // database before the next run opens its own.
  await tester.pumpAndSettle(const Duration(seconds: 6));
  await tester.pumpWidget(const SizedBox());
  container.dispose();
  closed = true;
  await env.dispose();
  return result;
}

/// Runs both flows on the same seed and expects the same stored result.
Future<_Result> _expectSameAsSteps(
  WidgetTester tester, {
  required Future<void> Function(TestEnv env) seed,
  required Future<void> Function() steps,
  required Future<void> Function() oneScreen,
}) async {
  final stepped = await _clarify(
    tester,
    oneScreen: false,
    seed: seed,
    drive: steps,
  );
  final clarified = await _clarify(
    tester,
    oneScreen: true,
    seed: seed,
    drive: oneScreen,
  );
  expect(clarified.item, stepped.item);
  expect(clarified.reminders, stepped.reminders);
  expect(clarified.filings, stepped.filings);
  expect(clarified.sections, stepped.sections);
  expect(clarified.somedayFilings, stepped.somedayFilings);
  expect(clarified.somedaySections, stepped.somedaySections);
  expect(clarified.projects, stepped.projects);
  expect(clarified.messages, stepped.messages);
  return clarified;
}

Future<void> _seedOne(TestEnv env, {Item? item}) => ItemRepository(
  env.db,
  env.clock,
).upsert(item ?? _seed('a', 'Call the venue'));

/// Step flow: Actionable → not under two minutes → not delegated → single
/// action, which reaches "When can you do this?".
Future<void> _stepsToTiming(WidgetTester tester) async {
  for (final label in [
    'Yes — there is something to do',
    'No — keep clarifying',
    "No — it's on me",
    'Yes — single next action',
  ]) {
    await _tapText(tester, label);
  }
}

void main() {
  testWidgets(
    "a project created on one screen starts with the item's Area",
    (tester) async {
      final env = await TestEnv.create(now: _now);
      addTearDown(env.dispose);
      await AreaRepository(env.db).upsert(const Area(id: 'home', name: 'Home'));
      await ItemRepository(
        env.db,
        env.clock,
      ).upsert(_seed('a', 'Plan trip').copyWith(areaId: 'home'));
      await _pump(tester, env);
      await _key(tester, LogicalKeyboardKey.keyN);
      await _tap(tester, find.widgetWithText(ActionChip, 'New project'));
      expect(
        tester
            .state<FormFieldState<String?>>(
              find.byType(DropdownButtonFormField<String?>),
            )
            .value,
        'home',
      );
    },
    variant: const TargetPlatformVariant({TargetPlatform.macOS}),
  );

  group('the same result as the step-by-step flow', () {
    testWidgets('Trash', (tester) async {
      final result = await _expectSameAsSteps(
        tester,
        seed: _seedOne,
        steps: () => _tapText(tester, 'Trash'),
        oneScreen: () => _key(tester, LogicalKeyboardKey.keyT),
      );
      expect(result.item, contains(ItemStatus.trashed));
      expect(result.messages, ['Deleted 1 item.']);
    }, variant: _mac);

    testWidgets('Someday / maybe', (tester) async {
      final result = await _expectSameAsSteps(
        tester,
        seed: _seedOne,
        steps: () => _tapText(tester, 'No — someday / maybe'),
        oneScreen: () => _key(tester, LogicalKeyboardKey.keyS),
      );
      expect(result.item, contains(ItemStatus.someday));
      expect(result.messages, ['Filed.']);
    }, variant: _mac);

    Future<void> seedSomedaySections(TestEnv env) async {
      await _seedOne(env);
      for (final (id, name) in [('music', 'Music'), ('travel', 'Travel')]) {
        await env.db
            .into(env.db.somedaySections)
            .insert(SomedaySectionRow(id: id, name: name));
      }
    }

    testWidgets('Someday / maybe in a section', (tester) async {
      final result = await _expectSameAsSteps(
        tester,
        seed: seedSomedaySections,
        steps: () async {
          await _tapText(tester, 'No — someday / maybe');
          // The picker leads with No section.
          expect(find.text('No section'), findsOneWidget);
          await _tapText(tester, 'Travel');
        },
        oneScreen: () async {
          // With sections, S asks for one; → moves along the chips.
          await _key(tester, LogicalKeyboardKey.keyS);
          final none = find.widgetWithText(ChoiceChip, 'No section');
          expect(tester.widget<ChoiceChip>(none).selected, isTrue);
          await _key(tester, LogicalKeyboardKey.arrowRight);
          await _key(tester, LogicalKeyboardKey.arrowRight);
          expect(
            tester
                .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Travel'))
                .selected,
            isTrue,
          );
          // S again files.
          await _key(tester, LogicalKeyboardKey.keyS);
        },
      );
      expect(result.item, contains(ItemStatus.someday));
      expect(result.somedayFilings, [('a', 'travel')]);
      expect(result.filings, isEmpty);
    }, variant: _mac);

    testWidgets('Someday / maybe in no section, once sections exist', (
      tester,
    ) async {
      final result = await _expectSameAsSteps(
        tester,
        seed: seedSomedaySections,
        steps: () async {
          await _tapText(tester, 'No — someday / maybe');
          await _tapText(tester, 'No section');
        },
        oneScreen: () async {
          await _key(tester, LogicalKeyboardKey.keyS);
          await _key(tester, LogicalKeyboardKey.enter);
        },
      );
      expect(result.item, contains(ItemStatus.someday));
      expect(result.somedayFilings, isEmpty);
    }, variant: _mac);

    testWidgets('Someday / maybe in a new section', (tester) async {
      final result = await _expectSameAsSteps(
        tester,
        seed: seedSomedaySections,
        steps: () async {
          await _tapText(tester, 'No — someday / maybe');
          await _tapText(tester, 'New section');
          await tester.enterText(find.byType(TextField), 'Books');
          await tester.pump();
          await _tapText(tester, 'OK');
        },
        oneScreen: () async {
          await _key(tester, LogicalKeyboardKey.keyS);
          await _tap(tester, find.widgetWithText(ChoiceChip, 'New section'));
          await tester.enterText(
            find.byKey(const Key('clarify-section-name')),
            'Books',
          );
          await tester.testTextInput.receiveAction(TextInputAction.done);
          await tester.pumpAndSettle();
        },
      );
      expect(
        result.somedaySections,
        unorderedEquals([
          ('books', 'Books'),
          ('music', 'Music'),
          ('travel', 'Travel'),
        ]),
      );
      expect(result.somedayFilings, [('a', 'books')]);
      expect(result.sections, isEmpty);
    }, variant: _mac);

    testWidgets('Keep as reference with no sections', (tester) async {
      final result = await _expectSameAsSteps(
        tester,
        seed: _seedOne,
        steps: () => _tapText(tester, 'No — keep as reference'),
        oneScreen: () => _key(tester, LogicalKeyboardKey.keyR),
      );
      expect(result.item, contains(ItemStatus.reference));
      expect(result.filings, isEmpty);
    }, variant: _mac);

    testWidgets('Keep as reference in a section', (tester) async {
      Future<void> seed(TestEnv env) async {
        await _seedOne(env);
        await env.db
            .into(env.db.referenceSections)
            .insert(const ReferenceSectionRow(id: 'songs', name: 'Songs'));
      }

      final result = await _expectSameAsSteps(
        tester,
        seed: seed,
        steps: () async {
          await _tapText(tester, 'No — keep as reference');
          await _tapText(tester, 'Songs');
        },
        oneScreen: () async {
          // With sections, R asks for one instead of filing unsectioned.
          await _key(tester, LogicalKeyboardKey.keyR);
          expect(find.widgetWithText(ChoiceChip, 'Unfiled'), findsOneWidget);
          await _tap(tester, find.widgetWithText(ChoiceChip, 'Songs'));
          await _key(tester, LogicalKeyboardKey.enter);
        },
      );
      expect(result.filings, [('a', 'songs')]);
    }, variant: _mac);

    testWidgets('Keep as reference in a new first section', (tester) async {
      final result = await _expectSameAsSteps(
        tester,
        seed: _seedOne,
        steps: () async {
          await _tapText(tester, 'New section…');
          await tester.enterText(find.byType(TextField), 'Songs');
          await tester.pump();
          await _tapText(tester, 'OK');
        },
        oneScreen: () async {
          await _tap(tester, find.byKey(const Key('clarify-new-section')));
          await tester.enterText(
            find.byKey(const Key('clarify-section-name')),
            'Songs',
          );
          await tester.testTextInput.receiveAction(TextInputAction.done);
          await tester.pumpAndSettle();
        },
      );
      expect(result.sections, [('songs', 'Songs')]);
      expect(result.filings, [('a', 'songs')]);
    }, variant: _mac);

    testWidgets('Do it now', (tester) async {
      final result = await _expectSameAsSteps(
        tester,
        seed: _seedOne,
        steps: () async {
          await _tapText(tester, 'Yes — there is something to do');
          await _tapText(tester, "Yes — I'll do it now");
        },
        oneScreen: () => _key(tester, LogicalKeyboardKey.keyD),
      );
      expect(result.item, containsAll([ItemStatus.done, true]));
      expect(result.messages, ['Completed']);
    }, variant: _mac);

    testWidgets('Waiting for', (tester) async {
      final result = await _expectSameAsSteps(
        tester,
        seed: _seedOne,
        steps: () async {
          await _tapText(tester, 'Yes — there is something to do');
          await _tapText(tester, 'No — keep clarifying');
          await _tapText(tester, 'Yes — delegate & wait for them');
          await tester.enterText(find.byType(TextField), 'Sam');
          await tester.pump();
          await _tapText(tester, 'OK');
        },
        oneScreen: () async {
          await _key(tester, LogicalKeyboardKey.keyW);
          final field = find.byKey(const Key('clarify-waiting-on'));
          // The cursor is already in the name field.
          expect(
            tester
                .widget<TextField>(field)
                .focusNode!
                .hasFocus,
            isTrue,
          );
          await tester.enterText(field, 'Sam');
          await tester.testTextInput.receiveAction(TextInputAction.done);
          await tester.pumpAndSettle();
        },
      );
      expect(result.item, containsAll([ItemStatus.waiting, 'Sam']));
    }, variant: _mac);

    testWidgets('Project, renamed and keeping the date', (tester) async {
      Future<void> seed(TestEnv env) => _seedOne(
        env,
        item: _seed('a', 'Plan offsite').copyWith(dueAt: DateTime(2026, 6, 1)),
      );

      final result = await _expectSameAsSteps(
        tester,
        seed: seed,
        steps: () async {
          await _tapText(tester, 'Yes — there is something to do');
          await _tapText(tester, 'No — keep clarifying');
          await _tapText(tester, "No — it's on me");
          await _tapText(tester, 'No — this is a project');
          await tester.enterText(
            find.byKey(const Key('new-project-name')),
            'Offsite in June',
          );
          await tester.pump();
          await _tapText(tester, 'Create and continue');
        },
        oneScreen: () async {
          await _key(tester, LogicalKeyboardKey.keyP);
          final name = find.byKey(const Key('clarify-project-name'));
          expect(
            tester.widget<TextField>(name).controller!.text,
            'Plan offsite',
          );
          await tester.enterText(name, 'Offsite in June');
          await tester.testTextInput.receiveAction(TextInputAction.done);
          await tester.pumpAndSettle();
        },
      );
      expect(result.item, contains(ItemStatus.project));
      expect(result.projects, [
        (
          'test-1',
          'Offsite in June',
          DateTime(2026, 6, 1),
          ProjectStatus.active,
        ),
      ]);
      // Turning an item into a Project has no Undo, in either flow.
      expect(result.messages, ['Filed.']);
    }, variant: _mac);

    testWidgets('Calendar on a new day with a repeat and details', (
      tester,
    ) async {
      Future<void> seed(TestEnv env) async {
        await _seedOne(env);
        await ContextRepository(env.db).upsert(
          const GtdContext(id: 'phone', name: '@phone', icon: 'phone', color: 0),
        );
        await ProjectRepository(env.db).upsert(
          Project(
            id: 'offsite',
            title: 'Offsite',
            status: ProjectStatus.active,
            createdAt: _now,
            updatedAt: _now,
          ),
        );
      }

      final result = await _expectSameAsSteps(
        tester,
        seed: seed,
        steps: () async {
          await _stepsToTiming(tester);
          await _tapText(tester, 'On a specific day or time');
          await _tapText(tester, 'OK');
          await _tapText(tester, 'OK');
          await _tapText(tester, 'Weekly');
          await _tap(tester, find.widgetWithText(ChoiceChip, '@phone'));
          await _tap(tester, find.widgetWithText(ChoiceChip, 'Offsite'));
          await _tap(tester, find.byKey(const Key('more-details-toggle')));
          await _tap(tester, find.widgetWithText(ChoiceChip, 'High'));
          await _tap(tester, find.widgetWithText(ChoiceChip, '15 min'));
          await _tapText(tester, 'File to calendar');
        },
        oneScreen: () async {
          // C asks for the day straight away.
          await _key(tester, LogicalKeyboardKey.keyC);
          await _tapText(tester, 'OK');
          await _tapText(tester, 'OK');
          await _tapText(tester, 'Weekly');
          expect(find.byKey(const Key('process-calendar-date')), findsOneWidget);
          await _tap(tester, find.widgetWithText(ChoiceChip, '@phone'));
          await _tap(tester, find.widgetWithText(ChoiceChip, 'Offsite'));
          // Energy and time sit in the details without unfolding.
          await _tap(tester, find.widgetWithText(ChoiceChip, 'High'));
          await _tap(tester, find.widgetWithText(ChoiceChip, '15 min'));
          await _key(tester, LogicalKeyboardKey.enter);
        },
      );
      expect(
        result.item,
        containsAll([
          ItemStatus.calendar,
          DateTime(2026, 5, 14, 10),
          Recurrence.weekly,
          'phone',
          'offsite',
          Energy.high,
          15,
        ]),
      );
      expect(result.reminders, [DateTime(2026, 5, 14, 10)]);
    }, variant: _mac);

    testWidgets('Calendar keeps a captured all-day date and its repeat', (
      tester,
    ) async {
      final day = DateTime(2026, 5, 22);
      Future<void> seed(TestEnv env) => _seedOne(
        env,
        item: _seed('a', 'Bank holiday').copyWith(
          dueAt: day,
          isAllDay: true,
          recurrence: Recurrence.yearly,
        ),
      );

      final result = await _expectSameAsSteps(
        tester,
        seed: seed,
        steps: () async {
          await _stepsToTiming(tester);
          await _tapText(tester, 'On a specific day or time');
          await _tapText(tester, 'OK');
          await _tapText(tester, 'File to calendar');
        },
        oneScreen: () async {
          await _key(tester, LogicalKeyboardKey.keyC);
          // The picker opens on the captured day; keeping it asks no repeat.
          await _tapText(tester, 'OK');
          expect(find.text('Repeat?'), findsNothing);
          await _key(tester, LogicalKeyboardKey.enter);
        },
      );
      expect(
        result.item,
        containsAll([ItemStatus.calendar, day, true, Recurrence.yearly]),
      );
    }, variant: _mac);

    testWidgets('A files an appointment, as the appointment door does', (
      tester,
    ) async {
      final result = await _expectSameAsSteps(
        tester,
        seed: _seedOne,
        steps: () async {
          await _tapText(tester, 'Appointment or event to attend');
          await _tapText(tester, 'OK');
          await _tapText(tester, 'OK');
          await _tapText(tester, "Doesn't repeat");
          await _tap(tester, find.widgetWithText(ChoiceChip, '2 h'));
          await _tapText(tester, 'File to calendar');
        },
        oneScreen: () async {
          expect(
            find.descendant(
              of: find.byKey(const ValueKey(ClarifyOutcome.appointment)),
              matching: find.text('A'),
            ),
            findsOneWidget,
          );
          // A asks for the day straight away.
          await _key(tester, LogicalKeyboardKey.keyA);
          await _tapText(tester, 'OK');
          await _tapText(tester, 'OK');
          await _tapText(tester, "Doesn't repeat");
          expect(find.text('Done when it’s over'), findsOneWidget);
          expect(find.text('Energy'), findsNothing);
          await _tap(tester, find.widgetWithText(ChoiceChip, '2 h'));
          await _key(tester, LogicalKeyboardKey.enter);
        },
      );
      expect(
        result.item,
        containsAll([ItemStatus.calendar, DateTime(2026, 5, 14, 10), 120]),
      );
      expect(result.item[14], isTrue, reason: 'isAppointment');
    }, variant: _mac);

    testWidgets('C after A keeps the day and files a day-specific action', (
      tester,
    ) async {
      final env = await TestEnv.create(now: _now);
      addTearDown(env.dispose);
      await _seedOne(env);
      await _pump(tester, env, size: _wide);
      await _key(tester, LogicalKeyboardKey.keyA);
      await _tapText(tester, 'OK');
      await _tapText(tester, 'OK');
      await _tapText(tester, "Doesn't repeat");
      expect(find.text('Done when it’s over'), findsOneWidget);
      // The day stays; only the appointment line goes.
      await _key(tester, LogicalKeyboardKey.keyC);
      expect(find.text('Repeat?'), findsNothing);
      expect(find.text('Done when it’s over'), findsNothing);
      await _key(tester, LogicalKeyboardKey.enter);
      final filed = (await ItemRepository(env.db, env.clock).getById('a'))!;
      expect(filed.status, ItemStatus.calendar);
      expect(filed.dueAt, DateTime(2026, 5, 14, 10));
      expect(filed.isAppointment, isFalse);
      await tester.pumpAndSettle(const Duration(seconds: 6));
    }, variant: _mac);

    testWidgets('Next action keeps an imported date as its deadline (#16)', (
      tester,
    ) async {
      final due = DateTime(2026, 5, 22, 14);
      Future<void> seed(TestEnv env) async {
        await _seedOne(
          env,
          item: _seed('a', 'Submit VAT return').copyWith(dueAt: due),
        );
        await ContextRepository(env.db).upsert(
          const GtdContext(id: 'phone', name: '@phone', icon: 'phone', color: 0),
        );
      }

      final result = await _expectSameAsSteps(
        tester,
        seed: seed,
        steps: () async {
          await _stepsToTiming(tester);
          await _tapText(tester, 'Available now');
          await _tap(tester, find.widgetWithText(ChoiceChip, '@phone'));
          await _tap(tester, find.byKey(const Key('more-details-toggle')));
          await _tap(tester, find.widgetWithText(ChoiceChip, '30 min'));
          await _tapText(tester, 'File as next action');
        },
        oneScreen: () async {
          await _key(tester, LogicalKeyboardKey.keyN);
          expect(find.text('Available now'), findsOneWidget);
          expect(find.text('Due by'), findsOneWidget);
          await _tap(tester, find.widgetWithText(ChoiceChip, '@phone'));
          await _tap(tester, find.widgetWithText(ChoiceChip, '30 min'));
          await _key(tester, LogicalKeyboardKey.enter);
        },
      );
      expect(
        result.item,
        containsAll([ItemStatus.nextAction, due, 'phone', 30]),
      );
      expect(result.reminders, contains(due));
    }, variant: _mac);

    group('a captured start time', () {
      final start = DateTime(2026, 5, 18, 15, 30);
      final label = find.textContaining(
        RegExp(r'^Start on Mon, May 18,? 3:30\sPM$'),
      );
      Future<void> seed(TestEnv env) => _seedOne(
        env,
        item: _seed('a', 'Call Bob').copyWith(deferUntil: start),
      );
      Future<void> keepDate(WidgetTester tester) async {
        await _tapText(tester, 'OK');
        await _tapText(tester, 'OK');
      }

      testWidgets('stays on a Next action', (tester) async {
        final result = await _expectSameAsSteps(
          tester,
          seed: seed,
          steps: () async {
            await _stepsToTiming(tester);
            await _tap(tester, label);
            await _tapText(tester, 'File as next action');
          },
          oneScreen: () async {
            await _key(tester, LogicalKeyboardKey.keyN);
            await _tap(tester, label);
            await _key(tester, LogicalKeyboardKey.enter);
          },
        );
        expect(result.item, containsAll([ItemStatus.nextAction, start]));
        expect(result.reminders, contains(start));
      }, variant: _mac);

      testWidgets('is where the Calendar opens', (tester) async {
        final result = await _expectSameAsSteps(
          tester,
          seed: seed,
          steps: () async {
            await _stepsToTiming(tester);
            await _tapText(tester, 'On a specific day or time');
            await keepDate(tester);
            await _tapText(tester, 'File to calendar');
          },
          oneScreen: () async {
            await _key(tester, LogicalKeyboardKey.keyC);
            await keepDate(tester);
            await _key(tester, LogicalKeyboardKey.enter);
          },
        );
        expect(result.item[2], ItemStatus.calendar);
        expect(result.item[7], start, reason: 'dueAt');
        expect(result.item[8], isNull, reason: 'deferUntil');
      }, variant: _mac);

      testWidgets('is where an appointment opens', (tester) async {
        final result = await _expectSameAsSteps(
          tester,
          seed: seed,
          steps: () async {
            await _tapText(tester, 'Appointment or event to attend');
            await keepDate(tester);
            await _tapText(tester, 'File to calendar');
          },
          oneScreen: () async {
            await _key(tester, LogicalKeyboardKey.keyA);
            await keepDate(tester);
            await _key(tester, LogicalKeyboardKey.enter);
          },
        );
        expect(result.item[7], start, reason: 'dueAt');
        expect(result.item[8], isNull, reason: 'deferUntil');
        expect(result.item[14], isTrue, reason: 'isAppointment');
      }, variant: _mac);
    });

    testWidgets('Next action from the start date it arrived with', (
      tester,
    ) async {
      final start = DateTime(2026, 5, 19);
      Future<void> seed(TestEnv env) => _seedOne(
        env,
        item: _seed('a', 'Renew permit').copyWith(
          deferUntil: start,
          dueAt: DateTime(2026, 5, 29),
        ),
      );

      final result = await _expectSameAsSteps(
        tester,
        seed: seed,
        steps: () async {
          await _stepsToTiming(tester);
          await _tap(tester, find.textContaining('Start on'));
          await _tapText(tester, 'File as next action');
        },
        oneScreen: () async {
          await _key(tester, LogicalKeyboardKey.keyN);
          await _tap(tester, find.textContaining('Start on'));
          expect(find.textContaining('Start on'), findsNothing);
          await _key(tester, LogicalKeyboardKey.enter);
        },
      );
      expect(result.item, containsAll([ItemStatus.nextAction, start]));
    }, variant: _mac);
  });

  group('layout', () {
    late TestEnv env;
    late ItemRepository items;

    setUp(() async {
      env = await TestEnv.create(now: _now);
      items = ItemRepository(env.db, env.clock);
    });
    tearDown(() => env.dispose());

    testWidgets('shows the queue beside every outcome and its key', (
      tester,
    ) async {
      await items.upsert(_seed('a', 'Call the dentist', minutesAgo: 1));
      await items.upsert(_seed('b', 'Buy milk', minutesAgo: 5));
      await items.upsert(
        _seed('c', 'Book: The Checklist Manifesto', minutesAgo: 10),
      );
      await _pump(tester, env);

      expect(_queueRows, findsNWidgets(3));
      // Newest first, the first one being clarified.
      expect(
        tester.getTopLeft(find.text('Buy milk')).dy,
        lessThan(tester.getTopLeft(find.text('Book: The Checklist Manifesto')).dy),
      );
      expect(_clarifying(tester), 'Call the dentist');
      // Above the title; the queue is the Inbox's dense rows.
      expect(
        find.textContaining(RegExp(r'^Captured Thu, May 14,? 8:59\sAM$')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('clarify-queue')),
          matching: find.byType(ItemRow),
        ),
        findsNWidgets(3),
      );
      for (final label in [
        'Not actionable',
        'Keep as reference',
        'Someday / Maybe',
        'Trash',
        'Actionable: the first question you answer yes to',
        'Will it take less than 2 minutes?',
        'Do it now',
        'Can someone else do it?',
        'Waiting for',
        'Does it need more than one step?',
        'Project',
        'Does it belong to a specific day?',
        'Calendar',
        'Otherwise',
        'Next action',
        'Skip to another item',
        'Edit title and notes',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      for (final key in ['R', 'S', 'T', 'D', 'W', 'P', 'C', 'N', 'E', '⌘Z']) {
        expect(find.text(key), findsOneWidget, reason: key);
      }
      // No step-by-step screens.
      expect(find.text('Is this actionable?'), findsNothing);
      expect(find.textContaining('Step 1 of'), findsNothing);
    }, variant: _mac);

    testWidgets('Tab finishes the queue before the outcomes', (tester) async {
      for (var i = 0; i < 4; i++) {
        await items.upsert(_seed('q$i', 'Capture $i', minutesAgo: i));
      }
      await _pump(tester, env);
      String where() {
        final context = FocusManager.instance.primaryFocus?.context;
        if (context == null) return 'none';
        final queue = find.byKey(const Key('clarify-queue'));
        final inQueue = find
            .ancestor(of: find.byWidget(context.widget), matching: queue)
            .evaluate()
            .isNotEmpty;
        return inQueue ? 'queue' : 'pane';
      }

      // Into the queue, then one lap round to the same row again.
      for (var i = 0; i < 60 && where() != 'queue'; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      expect(where(), 'queue');
      final start = FocusManager.instance.primaryFocus;
      final seen = <String>['queue'];
      for (var i = 0; i < 60; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final at = where();
        if (seen.last != at) seen.add(at);
        if (FocusManager.instance.primaryFocus == start) break;
      }
      expect(FocusManager.instance.primaryFocus, start);
      // Not weaving between the queue's rows and the outcomes beside them.
      expect(seen, ['queue', 'pane', 'queue']);
    }, variant: _mac);

    testWidgets('narrow desktop windows keep the step-by-step flow', (
      tester,
    ) async {
      await items.upsert(_seed('a', 'Call the dentist'));
      await _pump(tester, env, size: _narrow);
      expect(find.byType(ClarifyOneScreen), findsNothing);
      expect(find.text('Is this actionable?'), findsOneWidget);
      expect(find.text('Step 1 of 6'), findsOneWidget);
      // The outcome keys are not bound there.
      await _key(tester, LogicalKeyboardKey.keyT);
      expect((await items.getById('a'))!.status, ItemStatus.inbox);
    }, variant: _desktop);

    testWidgets('phones and tablets keep the step-by-step flow', (
      tester,
    ) async {
      await items.upsert(_seed('a', 'Call the dentist'));
      await _pump(tester, env);
      expect(find.byType(ClarifyOneScreen), findsNothing);
      expect(find.text('Is this actionable?'), findsOneWidget);
      await _key(tester, LogicalKeyboardKey.keyT);
      expect((await items.getById('a'))!.status, ItemStatus.inbox);
    }, variant: _mobile);

    testWidgets('an empty inbox shows Inbox zero', (tester) async {
      await _pump(tester, env);
      expect(find.byType(ClarifyOneScreen), findsNothing);
      expect(find.text('Inbox zero!'), findsOneWidget);
      expect(find.text('There is nothing to clarify.'), findsOneWidget);
    }, variant: _mac);

    testWidgets('clarifying the last item reaches Inbox zero with the tally', (
      tester,
    ) async {
      await items.upsert(_seed('a', 'Junk thought'));
      await _pump(tester, env);
      await _key(tester, LogicalKeyboardKey.keyT);
      expect(find.text('Inbox zero!'), findsOneWidget);
      expect(find.textContaining('trashed 1'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 6));
    }, variant: _mac);

    testWidgets('resizing keeps the chosen item and its draft', (
      tester,
    ) async {
      await ContextRepository(env.db).upsert(
        const GtdContext(id: 'phone', name: '@phone', icon: 'phone', color: 0),
      );
      await items.upsert(_seed('a', 'Call the dentist', minutesAgo: 1));
      await items.upsert(_seed('b', 'Buy milk', minutesAgo: 5));
      await _pump(tester, env);
      await _key(tester, LogicalKeyboardKey.keyJ);
      await _key(tester, LogicalKeyboardKey.keyN);
      await _tap(tester, find.widgetWithText(ChoiceChip, '@phone'));

      tester.view.physicalSize = _narrow;
      await tester.pumpAndSettle();
      expect(find.byType(ClarifyOneScreen), findsNothing);
      // The step flow carries on with the same item, at its details.
      expect(find.text('Buy milk'), findsOneWidget);
      expect(find.text('Add details'), findsOneWidget);
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '@phone'))
            .selected,
        isTrue,
      );

      tester.view.physicalSize = _wide;
      await tester.pumpAndSettle();
      expect(_clarifying(tester), 'Buy milk');
      await _key(tester, LogicalKeyboardKey.keyN);
      await _key(tester, LogicalKeyboardKey.enter);
      final filed = (await items.getById('b'))!;
      expect(filed.status, ItemStatus.nextAction);
      expect(filed.contextId, 'phone');
      expect((await items.getById('a'))!.status, ItemStatus.inbox);
      await tester.pumpAndSettle(const Duration(seconds: 6));
    }, variant: _mac);
  });

  group('the queue', () {
    late TestEnv env;
    late ItemRepository items;

    setUp(() async {
      env = await TestEnv.create(now: _now);
      items = ItemRepository(env.db, env.clock);
      await items.upsert(_seed('a', 'Alpha', minutesAgo: 1));
      await items.upsert(_seed('b', 'Bravo', minutesAgo: 2));
      await items.upsert(_seed('c', 'Charlie', minutesAgo: 3));
    });
    tearDown(() => env.dispose());

    testWidgets('J, K, the arrows and a click move without filing', (
      tester,
    ) async {
      await _pump(tester, env);
      expect(_clarifying(tester), 'Alpha');
      await _key(tester, LogicalKeyboardKey.keyJ);
      expect(_clarifying(tester), 'Bravo');
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_clarifying(tester), 'Charlie');
      await _key(tester, LogicalKeyboardKey.keyJ);
      expect(_clarifying(tester), 'Charlie');
      await _key(tester, LogicalKeyboardKey.keyK);
      expect(_clarifying(tester), 'Bravo');
      await _key(tester, LogicalKeyboardKey.arrowUp);
      expect(_clarifying(tester), 'Alpha');
      await _tap(
        tester,
        find.descendant(
          of: find.byKey(const Key('clarify-queue')),
          matching: find.text('Charlie'),
        ),
      );
      expect(_clarifying(tester), 'Charlie');
      for (final id in ['a', 'b', 'c']) {
        expect((await items.getById(id))!.status, ItemStatus.inbox);
      }
    }, variant: _desktop);

    testWidgets('moving to another item closes its details and drops them', (
      tester,
    ) async {
      await _pump(tester, env);
      await _key(tester, LogicalKeyboardKey.keyW);
      await tester.enterText(
        find.byKey(const Key('clarify-waiting-on')),
        'Sam',
      );
      // Leave the field, then move on.
      await _key(tester, LogicalKeyboardKey.escape);
      await _key(tester, LogicalKeyboardKey.keyW);
      expect(find.byKey(const Key('clarify-waiting-on')), findsOneWidget);
      await _key(tester, LogicalKeyboardKey.escape);
      await _key(tester, LogicalKeyboardKey.keyJ);
      expect(_clarifying(tester), 'Bravo');
      expect(find.byKey(const Key('clarify-waiting-on')), findsNothing);
      await _key(tester, LogicalKeyboardKey.keyK);
      expect(find.byKey(const Key('clarify-waiting-on')), findsNothing);
    }, variant: _mac);

    testWidgets('filing loads the next item, or the previous at the end', (
      tester,
    ) async {
      await _pump(tester, env);
      await _key(tester, LogicalKeyboardKey.keyJ);
      await _key(tester, LogicalKeyboardKey.keyS);
      expect((await items.getById('b'))!.status, ItemStatus.someday);
      expect(_clarifying(tester), 'Charlie');
      await _key(tester, LogicalKeyboardKey.keyS);
      expect((await items.getById('c'))!.status, ItemStatus.someday);
      expect(_clarifying(tester), 'Alpha');
      expect(_queueRows, findsNWidgets(1));
      await tester.pumpAndSettle(const Duration(seconds: 6));
    }, variant: _mac);

    testWidgets('a new capture does not take over the item being clarified', (
      tester,
    ) async {
      await ContextRepository(env.db).upsert(
        const GtdContext(id: 'phone', name: '@phone', icon: 'phone', color: 0),
      );
      await _pump(tester, env);
      await _key(tester, LogicalKeyboardKey.keyN);
      await _tap(tester, find.widgetWithText(ChoiceChip, '@phone'));

      await items.upsert(_seed('new', 'Renew parking permit'));
      await tester.pumpAndSettle();
      expect(find.text('Renew parking permit'), findsOneWidget);
      expect(_queueRows, findsNWidgets(4));
      expect(_clarifying(tester), 'Alpha');
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '@phone'))
            .selected,
        isTrue,
      );
      await _key(tester, LogicalKeyboardKey.enter);
      expect((await items.getById('a'))!.contextId, 'phone');
      expect((await items.getById('new'))!.status, ItemStatus.inbox);
      await tester.pumpAndSettle(const Duration(seconds: 6));
    }, variant: _mac);
  });

  group('keys', () {
    late TestEnv env;
    late ItemRepository items;

    setUp(() async {
      env = await TestEnv.create(now: _now);
      items = ItemRepository(env.db, env.clock);
      await items.upsert(_seed('a', 'Alpha', minutesAgo: 1));
      await items.upsert(_seed('b', 'Bravo', minutesAgo: 2));
    });
    tearDown(() => env.dispose());

    testWidgets('do nothing while a text field has focus', (tester) async {
      await _pump(tester, env);
      await _key(tester, LogicalKeyboardKey.keyW);
      final field = find.byKey(const Key('clarify-waiting-on'));
      expect(tester.widget<TextField>(field).focusNode!.hasFocus, isTrue);
      for (final key in [
        LogicalKeyboardKey.keyT,
        LogicalKeyboardKey.keyS,
        LogicalKeyboardKey.keyR,
        LogicalKeyboardKey.keyJ,
        LogicalKeyboardKey.keyN,
        LogicalKeyboardKey.keyE,
        LogicalKeyboardKey.enter,
      ]) {
        await _key(tester, key);
      }
      expect((await items.getById('a'))!.status, ItemStatus.inbox);
      expect(_clarifying(tester), 'Alpha');
      expect(field, findsOneWidget);
      expect(find.byType(EditCapturedSheet), findsNothing);

      // Esc closes the details from the field, and the keys work again.
      await _key(tester, LogicalKeyboardKey.escape);
      expect(field, findsNothing);
      await _key(tester, LogicalKeyboardKey.keyT);
      expect((await items.getById('a'))!.status, ItemStatus.trashed);
      await tester.pumpAndSettle(const Duration(seconds: 6));
    }, variant: _desktop);

    testWidgets('do nothing while a dialog is open', (tester) async {
      await _pump(tester, env);
      await _key(tester, LogicalKeyboardKey.keyC);
      expect(find.byType(DatePickerDialog), findsNothing);
      expect(find.text('OK'), findsOneWidget);
      await _key(tester, LogicalKeyboardKey.keyT);
      await _key(tester, LogicalKeyboardKey.keyJ);
      expect((await items.getById('a'))!.status, ItemStatus.inbox);
      await _tapText(tester, 'Cancel');
      // No day yet: the details ask for one, and filing waits for it.
      expect(_clarifying(tester), 'Alpha');
      expect(find.byKey(const Key('clarify-choose-day')), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'File to calendar'),
            )
            .onPressed,
        isNull,
      );
      // Enter asks for the day again.
      await _key(tester, LogicalKeyboardKey.enter);
      expect(find.text('OK'), findsOneWidget);
      await _tapText(tester, 'Cancel');
      expect((await items.getById('a'))!.status, ItemStatus.inbox);
    }, variant: _mac);

    testWidgets('chords and held keys file nothing extra', (tester) async {
      await _pump(tester, env);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();
      expect((await items.getById('a'))!.status, ItemStatus.inbox);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyS);
      await tester.pump();
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyS);
        await tester.pump();
      }
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyS);
      await tester.pumpAndSettle();
      expect((await items.getById('a'))!.status, ItemStatus.someday);
      expect((await items.getById('b'))!.status, ItemStatus.inbox);
      await tester.pumpAndSettle(const Duration(seconds: 6));
    }, variant: _mac);

    testWidgets('choosing an open outcome again files it; Esc closes it', (
      tester,
    ) async {
      await _pump(tester, env);
      await _key(tester, LogicalKeyboardKey.keyN);
      expect(find.text('File as next action'), findsOneWidget);
      // Priority stays out of the way while its setting is off.
      expect(find.byType(PrioritySelector), findsNothing);
      await _key(tester, LogicalKeyboardKey.escape);
      expect(find.text('File as next action'), findsNothing);
      expect((await items.getById('a'))!.status, ItemStatus.inbox);
      await _key(tester, LogicalKeyboardKey.keyN);
      await _key(tester, LogicalKeyboardKey.keyN);
      expect((await items.getById('a'))!.status, ItemStatus.nextAction);
      await tester.pumpAndSettle(const Duration(seconds: 6));
    }, variant: _mac);

    testWidgets('E and the title edit the capture in place', (tester) async {
      await _pump(tester, env);
      await _key(tester, LogicalKeyboardKey.keyJ);
      await _key(tester, LogicalKeyboardKey.keyE);
      expect(find.byType(EditCapturedSheet), findsOneWidget);
      await tester.enterText(
        find
            .descendant(
              of: find.byType(EditCapturedSheet),
              matching: find.byType(TextField),
            )
            .first,
        'Bravo two',
      );
      await _tapText(tester, 'Save');
      expect(find.byType(EditCapturedSheet), findsNothing);
      expect(_clarifying(tester), 'Bravo two');
      expect((await items.getById('b'))!.title, 'Bravo two');

      await _tap(tester, find.byKey(const Key('clarify-title')));
      expect(find.byType(EditCapturedSheet), findsOneWidget);
      await _tapText(tester, 'Cancel');
      expect(_clarifying(tester), 'Bravo two');
    }, variant: _mac);

    testWidgets('the skip-delegation setting leaves out Waiting for', (
      tester,
    ) async {
      await env.prefs.setBool('skip_delegation', true);
      await _pump(tester, env);
      expect(_outcome(ClarifyOutcome.waiting), findsNothing);
      expect(find.text('Can someone else do it?'), findsNothing);
      await _key(tester, LogicalKeyboardKey.keyW);
      expect(find.byKey(const Key('clarify-waiting-on')), findsNothing);
      expect((await items.getById('a'))!.status, ItemStatus.inbox);
    }, variant: _mac);

    testWidgets('priority is offered when its setting is on', (tester) async {
      await env.prefs.setString('action_priority_mode', 'highestFirst');
      await _pump(tester, env);
      await _key(tester, LogicalKeyboardKey.keyN);
      await _tap(
        tester,
        find.descendant(
          of: find.byType(PrioritySelector),
          matching: find.text('High'),
        ),
      );
      await _key(tester, LogicalKeyboardKey.enter);
      expect((await items.getById('a'))!.priority, ActionPriority.high);
      await tester.pumpAndSettle(const Duration(seconds: 6));
    }, variant: _mac);
  });

  group('undo', () {
    late TestEnv env;
    late ItemRepository items;

    setUp(() async {
      env = await TestEnv.create(now: _now);
      items = ItemRepository(env.db, env.clock);
      await items.upsert(
        _seed('a', 'Alpha', minutesAgo: 1).copyWith(contextId: 'old'),
      );
      await items.upsert(_seed('b', 'Bravo', minutesAgo: 2));
    });
    tearDown(() => env.dispose());

    Future<void> commandZ(WidgetTester tester) async {
      final mac = defaultTargetPlatform == TargetPlatform.macOS;
      final command = mac
          ? LogicalKeyboardKey.metaLeft
          : LogicalKeyboardKey.controlLeft;
      await tester.sendKeyDownEvent(command);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.sendKeyUpEvent(command);
      await tester.pumpAndSettle();
    }

    testWidgets('⌘Z returns to the restored item', (tester) async {
      await _pump(tester, env);
      await _key(tester, LogicalKeyboardKey.keyT);
      expect(_clarifying(tester), 'Bravo');
      expect(find.text('Deleted 1 item.'), findsOneWidget);

      await commandZ(tester);
      expect((await items.getById('a'))!.status, ItemStatus.inbox);
      expect(_clarifying(tester), 'Alpha');
      expect(_queueRows, findsNWidgets(2));
      await tester.pumpAndSettle(const Duration(seconds: 6));
      // Undone, so never purged.
      expect(await items.getById('a'), isNotNull);
    }, variant: _desktop);

    testWidgets('Undo restores a Next action as it was captured', (
      tester,
    ) async {
      await ContextRepository(env.db).upsert(
        const GtdContext(id: 'phone', name: '@phone', icon: 'phone', color: 0),
      );
      await _pump(tester, env);
      await _key(tester, LogicalKeyboardKey.keyN);
      await _tap(tester, find.widgetWithText(ChoiceChip, '@phone'));
      await _key(tester, LogicalKeyboardKey.enter);
      expect((await items.getById('a'))!.contextId, 'phone');
      expect(find.text('Filed.'), findsOneWidget);
      expect(_clarifying(tester), 'Bravo');

      await _tapText(tester, 'Undo');
      final back = (await items.getById('a'))!;
      expect(back.status, ItemStatus.inbox);
      expect(back.contextId, 'old');
      expect(_clarifying(tester), 'Alpha');
      // Fresh choices for the restored item: nothing is open.
      expect(find.text('File as next action'), findsNothing);
      await tester.pumpAndSettle(const Duration(seconds: 6));
    }, variant: _mac);
  });

  testWidgets('Create and set up project opens it, then returns to Clarify', (
    tester,
  ) async {
    final env = await TestEnv.create(now: _now);
    addTearDown(env.dispose);
    final items = ItemRepository(env.db, env.clock);
    await items.upsert(_seed('a', 'Plan offsite', minutesAgo: 1));
    await items.upsert(_seed('b', 'Renew parking permit', minutesAgo: 5));
    _window(tester, _wide);
    final container = env.container();
    final router = container.read(routerProvider);
    addTearDown(router.dispose);
    router.go('/process');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ClarifyOneScreen), findsOneWidget);

    await _key(tester, LogicalKeyboardKey.keyP);
    await _tapText(tester, 'Create and set up project');
    expect(find.byType(ProjectDetailScreen), findsOneWidget);
    final projectId = (await items.getById('a'))!.projectId!;
    expect((await items.getById('a'))!.status, ItemStatus.project);
    expect(
      (await ProjectRepository(env.db).getById(projectId))!.title,
      'Plan offsite',
    );

    await _tapText(tester, 'Back to inbox processing');
    expect(find.byType(ClarifyOneScreen), findsOneWidget);
    expect(_clarifying(tester), 'Renew parking permit');
  }, variant: _mac);

  Future<(ProviderContainer, ItemRepository)> bootApp(
    WidgetTester tester,
    Size size,
  ) async {
    ReceiveSharingIntent.setMockValues(
      initialMedia: [],
      mediaStream: const Stream.empty(),
    );
    final env = await TestEnv.create(
      now: _now,
      prefsValues: {'onboarding_complete_v1': true},
    );
    addTearDown(env.dispose);
    final items = ItemRepository(env.db, env.clock);
    await items.upsert(_seed('a', 'Alpha', minutesAgo: 1));
    await items.upsert(_seed('b', 'Bravo', minutesAgo: 2));
    _window(tester, size);
    final container = env.container();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TrayzeroApp(),
      ),
    );
    await tester.pumpAndSettle();
    container.read(routerProvider).go('/inbox');
    await tester.pumpAndSettle();
    return (container, items);
  }

  testWidgets('in the desktop shell, Clarify keeps the sidebar and the bar, '
      'and its keys never fire while the bar\'s field has focus', (
    tester,
  ) async {
    final (container, items) = await bootApp(tester, const Size(1280, 800));
    final router = container.read(routerProvider);

    // A draft typed in the Inbox's bar.
    await tester.enterText(
      find.byKey(desktopCaptureFieldKey),
      'Half a thought',
    );

    unawaited(router.push('/process'));
    await tester.pumpAndSettle();
    expect(find.byType(ClarifyOneScreen), findsOneWidget);
    // The sidebar stays beside Clarify with the Inbox row selected; one bar
    // above it, with Back, the title and the same draft.
    final sidebar = find.byType(DesktopSidebar).hitTestable();
    expect(sidebar, findsOneWidget);
    expect(
      tester.widget<DesktopSidebar>(sidebar).selection,
      const SidebarSelection.list(SidebarList.inbox),
    );
    expect(
      tester.getTopLeft(find.byType(ClarifyOneScreen)).dx,
      greaterThanOrEqualTo(desktopSidebarWidth),
    );
    final bar = find.byType(DesktopToolbar).hitTestable();
    expect(bar, findsOneWidget);
    expect(find.byType(AppBar), findsNothing);
    expect(
      find.descendant(of: bar, matching: find.text('Process inbox')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: bar, matching: find.byType(BackButton)),
      findsOneWidget,
    );
    final field = find.byKey(desktopCaptureFieldKey).hitTestable();
    expect(tester.widget<TextField>(field).controller!.text, 'Half a thought');
    Finder inboxCount(String count) =>
        find.descendant(of: sidebar, matching: find.text(count));
    expect(inboxCount('2'), findsOneWidget);

    // While the field has focus, Clarify's single keys are text.
    await tester.tap(field);
    await tester.pumpAndSettle();
    final focus = tester.widget<TextField>(field).focusNode!;
    expect(focus.hasFocus, isTrue);
    await _key(tester, LogicalKeyboardKey.keyT);
    await _key(tester, LogicalKeyboardKey.keyS);
    expect((await items.getById('a'))!.status, ItemStatus.inbox);
    expect((await items.getById('b'))!.status, ItemStatus.inbox);
    expect(_clarifying(tester), 'Alpha');

    // Esc hands the keys back to Clarify; filing updates the counts.
    await _key(tester, LogicalKeyboardKey.escape);
    expect(focus.hasFocus, isFalse);
    expect(find.byType(ClarifyOneScreen), findsOneWidget);
    await _key(tester, LogicalKeyboardKey.keyT);
    expect((await items.getById('a'))!.status, ItemStatus.trashed);
    expect(_clarifying(tester), 'Bravo');
    expect(inboxCount('1'), findsOneWidget);

    // ⌘N focuses the bar's field rather than opening a sheet.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();
    expect(find.byType(CaptureSheet), findsNothing);
    expect(focus.hasFocus, isTrue);
    await _key(tester, LogicalKeyboardKey.keyS);
    expect((await items.getById('b'))!.status, ItemStatus.inbox);

    // Esc, then Esc with nothing open, leaves Clarify for the Inbox, the
    // same workbench under the Inbox's own bar; the draft stays.
    await _key(tester, LogicalKeyboardKey.escape);
    await _key(tester, LogicalKeyboardKey.escape);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/inbox');
    expect(find.byType(InboxScreen), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(InboxScreen),
        matching: find.byType(ClarifyOneScreen),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(DesktopToolbar).hitTestable(),
        matching: find.text('Process inbox'),
      ),
      findsNothing,
    );
    expect(
      tester
          .widget<TextField>(find.byKey(desktopCaptureFieldKey).hitTestable())
          .controller!
          .text,
      'Half a thought',
    );
    await tester.pumpAndSettle(const Duration(seconds: 6));
  }, variant: _mac);

  testWidgets('the sidebar leaves Clarify for another list', (tester) async {
    final (container, _) = await bootApp(tester, const Size(1280, 800));
    unawaited(container.read(routerProvider).push('/process'));
    await tester.pumpAndSettle();
    final sidebar = find.byType(DesktopSidebar).hitTestable();
    await tester.tap(
      find.descendant(of: sidebar, matching: find.text('Waiting for')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ClarifyOneScreen), findsNothing);
    expect(
      container
          .read(routerProvider)
          .routerDelegate
          .currentConfiguration
          .uri
          .path,
      '/waiting',
    );
  }, variant: _mac);

  testWidgets('beside the sidebar without room for the queue, Clarify goes '
      'step by step in the shell bar', (tester) async {
    final (container, _) = await bootApp(tester, const Size(1000, 800));
    unawaited(container.read(routerProvider).push('/process'));
    await tester.pumpAndSettle();
    // The window has the same sidebar as every other page.
    expect(find.byType(DesktopSidebar).hitTestable(), findsOneWidget);
    expect(find.byType(ClarifyOneScreen), findsNothing);
    expect(
      find.descendant(
        of: find.byType(DesktopToolbar),
        matching: find.tooltip('Skip'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(desktopCaptureFieldKey).hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: _mac);

  testWidgets('a window too small for the sidebar keeps Clarify beside the '
      'rail', (tester) async {
    final (container, _) = await bootApp(tester, const Size(700, 600));
    unawaited(container.read(routerProvider).push('/process'));
    await tester.pumpAndSettle();
    expect(find.byType(DesktopSidebar), findsNothing);
    expect(find.byType(NavigationRail).hitTestable(), findsOneWidget);
    expect(find.byType(ClarifyOneScreen), findsNothing);
    expect(find.byType(DesktopToolbar), findsNothing);
    expect(find.widgetWithText(AppBar, 'Process inbox'), findsOneWidget);

    // ⌘N opens the capture sheet over it.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();
    expect(find.byType(CaptureSheet), findsOneWidget);
    await _key(tester, LogicalKeyboardKey.escape);
    await tester.pumpAndSettle(const Duration(seconds: 6));
  }, variant: _mac);
}
