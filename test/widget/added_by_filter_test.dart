import 'dart:async';

import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/added_by_filter.dart';
import 'package:cleartray/features/inbox/inbox_filter_controller.dart';
import 'package:cleartray/features/process/clarify_one_screen.dart';
import 'package:cleartray/features/process/process_inbox_controller.dart';
import 'package:cleartray/features/projects/projects_screen.dart';
import 'package:cleartray/features/projects/projects_table_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';

const _mac = TargetPlatformVariant({TargetPlatform.macOS});
const _phone = TargetPlatformVariant({TargetPlatform.android});
const _wide = Size(1280, 800);
const _narrow = Size(420, 860);

final _now = DateTime(2026, 5, 14, 9);

Item _item(
  String id,
  String title, {
  String? by,
  ItemStatus status = ItemStatus.inbox,
  String? project,
  DateTime? dueAt,
  int minutesAgo = 0,
}) => anItem(
  id: id,
  title: title,
  status: status,
  projectId: project,
  dueAt: dueAt,
  createdAt: _now.subtract(Duration(minutes: minutesAgo)),
).copyWith(addedBy: by);

/// Two of the person's Inbox items and, with [agents], three of assistants'.
List<Item> _inbox({bool agents = true}) => [
  _item('a', 'Alpha', minutesAgo: 1),
  if (agents) _item('b', 'Bravo', by: 'Codex', minutesAgo: 2),
  _item('c', 'Charlie', minutesAgo: 3),
  if (agents) _item('d', 'Delta', by: 'Codex', minutesAgo: 4),
  if (agents) _item('e', 'Echo', by: 'Claude Code', minutesAgo: 5),
];

Item _action(String id, String title, {String? by, DateTime? dueAt}) =>
    _item(id, title, by: by, status: ItemStatus.nextAction, dueAt: dueAt);

Project _project(
  String id,
  String title, {
  String? by,
  ProjectStatus status = ProjectStatus.active,
}) => Project(
  id: id,
  title: title,
  status: status,
  createdAt: _now,
  updatedAt: _now,
  addedBy: by,
);

Future<ProviderContainer> _boot(
  WidgetTester tester,
  String location, {
  required Size size,
  List<Item> items = const [],
  List<Project> projects = const [],
}) async {
  ReceiveSharingIntent.setMockValues(
    initialMedia: [],
    mediaStream: const Stream.empty(),
  );
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final env = await TestEnv.create(
    now: _now,
    prefsValues: {'onboarding_complete_v1': true, 'today_enabled': false},
  );
  addTearDown(env.dispose);
  final c = env.container();
  for (final project in projects) {
    await c.read(projectRepositoryProvider).upsert(project);
  }
  for (final item in items) {
    await c.read(itemRepositoryProvider).upsert(item);
  }
  await tester.pumpWidget(
    UncontrolledProviderScope(container: c, child: const TrayzeroApp()),
  );
  await tester.pumpAndSettle();
  c.read(routerProvider).go(location);
  await tester.pumpAndSettle();
  return c;
}

final _chip = find.byKey(const Key('added-by-filter'));

Finder _key(String key) => find.byKey(Key(key));

/// Picks [choice] in the chip's menu (desktop) or sheet (phone).
Future<void> _pick(WidgetTester tester, String choice) async {
  await tester.ensureVisible(_chip);
  await tester.pumpAndSettle();
  await tester.tap(_chip);
  await tester.pumpAndSettle();
  await tester.tap(_key('added-by-$choice'));
  await tester.pumpAndSettle();
}

/// Lets snack bars and their purge timers finish.
Future<void> _finish(WidgetTester tester) =>
    tester.pumpAndSettle(const Duration(seconds: 6));

Finder _queued(String title) => find.descendant(
  of: find.byKey(const Key('clarify-queue')),
  matching: find.text(title),
);

Future<List<String>> _inInbox(ProviderContainer c) async => [
  for (final item in await c.read(inboxItemsProvider.future)) item.id,
];

void main() {
  for (final (variant, size) in [(_mac, _wide), (_phone, _narrow)]) {
    testWidgets('no chip on any page without an assistant\'s items', (
      tester,
    ) async {
      final c = await _boot(
        tester,
        '/inbox',
        size: size,
        items: [
          ..._inbox(agents: false),
          _action('n', 'Mine'),
          // Never filtered, so it brings no chip.
          _item(
            'due',
            'Appointment',
            by: 'Codex',
            status: ItemStatus.calendar,
            dueAt: DateTime(2026, 5, 14, 11),
          ),
        ],
        projects: [_project('p', 'Garden')],
      );
      for (final page in ['/inbox', '/do', '/projects']) {
        c.read(routerProvider).go(page);
        await tester.pumpAndSettle();
        expect(_chip, findsNothing, reason: page);
        expect(find.text('Added by'), findsNothing, reason: page);
      }
    }, variant: variant);
  }

  group('Next actions', () {
    final actions = [
      _action('mine', 'Water plants'),
      _action('theirs', 'Rename module', by: 'Codex'),
      _action('other', 'Write docs', by: 'Claude Code'),
      _action('late', 'Pay invoice', by: 'Codex', dueAt: DateTime(2026, 5, 12)),
    ];

    testWidgets('desktop bar filters, counts and resets', (tester) async {
      await _boot(tester, '/do', size: _wide, items: actions);
      await _pick(tester, 'me');
      expect(find.text('Water plants'), findsOneWidget);
      expect(find.text('Rename module'), findsNothing);
      // Late: stays, whoever added it.
      expect(find.text('Pay invoice'), findsOneWidget);
      expect(find.text('2 of 4 shown'), findsOneWidget);
      expect(find.textContaining('2 hidden by filters'), findsOneWidget);

      await _pick(tester, 'Claude Code');
      expect(find.text('Write docs'), findsOneWidget);
      expect(find.text('Water plants'), findsNothing);
      expect(find.text('Pay invoice'), findsOneWidget);

      await tester.tap(_key('engage-filter-reset'));
      await tester.pumpAndSettle();
      expect(find.text('Rename module'), findsOneWidget);
      expect(_key('engage-filter-shown'), findsNothing);
      expect(_chip, findsOneWidget);
    }, variant: _mac);

    testWidgets('phone strip opens a sheet and resets', (tester) async {
      await _boot(tester, '/do', size: _narrow, items: actions);
      await _pick(tester, 'assistants');
      expect(find.text('Added by: Assistants'), findsOneWidget);
      expect(find.text('Water plants'), findsNothing);
      expect(find.text('Rename module'), findsOneWidget);
      await tester.ensureVisible(_key('engage-filter-reset'));
      await tester.pumpAndSettle();
      await tester.tap(_key('engage-filter-reset'));
      await tester.pumpAndSettle();
      expect(find.text('Water plants'), findsOneWidget);
    }, variant: _phone);

    testWidgets('the chip goes, and the filter with it, with the last one', (
      tester,
    ) async {
      final c = await _boot(
        tester,
        '/do',
        size: _wide,
        items: actions.take(2).toList(),
      );
      await _pick(tester, 'me');
      expect(find.text('Rename module'), findsNothing);
      await c
          .read(itemRepositoryProvider)
          .upsert(actions[1].copyWith(status: ItemStatus.someday));
      await tester.pumpAndSettle();
      expect(_chip, findsNothing);
      await c.read(itemRepositoryProvider).upsert(actions[1]);
      await tester.pumpAndSettle();
      expect(_chip, findsOneWidget);
      expect(find.text('Rename module'), findsOneWidget);
    }, variant: _mac);
  });

  group('Projects', () {
    final projects = [
      _project('mine', 'Garden'),
      _project('theirs', 'Refactor', by: 'Codex'),
      _project('parked', 'Rewrite', by: 'Codex', status: ProjectStatus.onHold),
    ];
    final items = [
      _action('n', 'Buy soil', by: 'Codex').copyWith(projectId: 'mine'),
    ];

    testWidgets('desktop table filters every section and its counts', (
      tester,
    ) async {
      await _boot(
        tester,
        '/projects',
        size: _wide,
        projects: projects,
        items: items,
      );
      Finder inPage(Finder f) =>
          find.descendant(of: find.byType(ProjectsScreen), matching: f);
      await _pick(tester, 'me');
      expect(inPage(find.text('Garden')), findsOneWidget);
      // Its summary still counts an assistant's action.
      expect(inPage(find.textContaining('Buy soil')), findsOneWidget);
      expect(inPage(find.text('Refactor')), findsNothing);
      expect(_key('projects-fold-onHold'), findsNothing);
      expect(find.text('1 of 3 shown'), findsOneWidget);
      expect(
        find.descendant(
          of: _key('projects-filter-none'),
          matching: find.textContaining(' 0', findRichText: true),
        ),
        findsOneWidget,
      );
      // Nothing of the person's lacks a next action: a way back to all.
      await tester.tap(_key('projects-filter-none'));
      await tester.pumpAndSettle();
      expect(_key('added-by-empty'), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: _key('added-by-empty'),
          matching: find.text('Show all'),
        ),
      );
      await tester.pumpAndSettle();
      expect(inPage(find.text('Garden')), findsOneWidget);
      expect(inPage(find.text('Refactor')), findsOneWidget);
    }, variant: _mac);

    testWidgets('filtering closes a row being written, keeping its text', (
      tester,
    ) async {
      final c = await _boot(
        tester,
        '/projects',
        size: _wide,
        projects: projects,
      );
      c.read(projectsTableProvider.notifier)
        ..open('theirs')
        ..typed('theirs', 'Half');
      await tester.pumpAndSettle();
      await _pick(tester, 'me');
      expect(c.read(projectsTableProvider).editingId, isNull);
      expect(c.read(projectsTableProvider.notifier).draftOf('theirs'), 'Half');
    }, variant: _mac);

    testWidgets('phone list, and finding under the filter', (tester) async {
      await _boot(tester, '/projects', size: _narrow, projects: projects);
      await _pick(tester, 'assistants');
      expect(find.text('Garden'), findsNothing);
      expect(find.text('Refactor'), findsOneWidget);
      await tester.enterText(
        find.descendant(
          of: find.byType(ProjectsScreen),
          matching: find.byType(TextField),
        ),
        'garden',
      );
      await tester.pumpAndSettle();
      expect(_key('projects-find-empty'), findsOneWidget);
      await tester.tap(find.text('Show all projects'));
      await tester.pumpAndSettle();
      expect(find.text('Garden'), findsOneWidget);
    }, variant: _phone);

    testWidgets('none of the person\'s is not an empty page', (tester) async {
      await _boot(
        tester,
        '/projects',
        size: _wide,
        projects: projects.skip(1).toList(),
      );
      await _pick(tester, 'me');
      expect(find.text('You added nothing here'), findsOneWidget);
      expect(_chip, findsOneWidget);
    }, variant: _mac);
  });

  group('Inbox', () {
    testWidgets('workbench: rows, keys and the item clarified agree', (
      tester,
    ) async {
      final c = await _boot(tester, '/inbox', size: _wide, items: _inbox());
      expect(find.byType(ClarifyOneScreen), findsOneWidget);
      String? current() => c.read(processInboxControllerProvider).itemId;
      expect(current(), 'a');
      await _pick(tester, 'assistants');
      expect(_queued('Alpha'), findsNothing);
      expect(_queued('Bravo'), findsOneWidget);
      expect(find.text('3 of 5 shown'), findsOneWidget);
      expect(current(), 'b');
      // The Inbox itself is whole.
      expect(await _inInbox(c), hasLength(5));

      // J skips the hidden row; T trashes the row shown, then moves on.
      focusClarifyWorkbench();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.keyJ);
      await tester.pumpAndSettle();
      expect(current(), 'd');
      await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
      await tester.pumpAndSettle();
      expect(current(), 'e');
      expect(await _inInbox(c), ['a', 'b', 'c', 'e']);
      await _finish(tester);

      await tester.tap(_key('added-by-show-all'));
      await tester.pumpAndSettle();
      expect(_queued('Alpha'), findsOneWidget);
      expect(current(), 'e');
    }, variant: _mac);

    testWidgets('workbench: "Select these" and Delete spare hidden rows', (
      tester,
    ) async {
      final c = await _boot(tester, '/inbox', size: _wide, items: _inbox());
      await _pick(tester, 'me');
      expect(_key('added-by-select'), findsNothing);
      await _pick(tester, 'Codex');
      await tester.tap(_key('added-by-select'));
      await tester.pumpAndSettle();
      expect(find.text('2 selected'), findsWidgets);
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();
      expect(await _inInbox(c), ['a', 'c', 'e']);
      // Codex has nothing left, so everything shows, and Undo does not
      // bring the filter back.
      expect(c.read(inboxAddedByFilterProvider), AddedByFilter.anyone);
      expect(_queued('Alpha'), findsOneWidget);
      await tester.tap(find.text('Undo').last);
      await tester.pumpAndSettle();
      expect(await _inInbox(c), hasLength(5));
      expect(c.read(inboxAddedByFilterProvider), AddedByFilter.anyone);
      expect(_queued('Alpha'), findsOneWidget);
      await _finish(tester);
    }, variant: _mac);

    testWidgets('picks a filter hides are dropped, not acted on', (
      tester,
    ) async {
      final c = await _boot(tester, '/inbox', size: _narrow, items: _inbox());
      await tester.tap(find.tooltip('Select'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      expect(find.text('5 selected'), findsOneWidget);
      await _pick(tester, 'assistants');
      expect(find.text('3 selected'), findsOneWidget);
      await tester.tap(find.tooltip('Delete'));
      await tester.pumpAndSettle();
      expect(await _inInbox(c), ['a', 'c']);
      await _finish(tester);
    }, variant: _phone);

    for (final (variant, size) in [(_mac, _wide), (_phone, _narrow)]) {
      testWidgets('nothing of the person\'s is not Inbox zero', (tester) async {
        final c = await _boot(
          tester,
          '/inbox',
          size: size,
          items: [_item('b', 'Bravo', by: 'Codex')],
        );
        await _pick(tester, 'me');
        expect(find.text('Inbox zero'), findsNothing);
        expect(find.text('You added nothing here'), findsOneWidget);
        expect(find.text('Bravo'), findsNothing);
        await tester.tap(
          find.descendant(
            of: _key('added-by-empty'),
            matching: find.text('Show all'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Bravo'), findsWidgets);
        expect(c.read(inboxAddedByFilterProvider), AddedByFilter.anyone);
      }, variant: variant);
    }

    testWidgets('phone: Clarify still takes the whole Inbox', (tester) async {
      final c = await _boot(tester, '/inbox', size: _narrow, items: _inbox());
      await _pick(tester, 'assistants');
      expect(find.text('Alpha'), findsNothing);
      expect(find.text('5 items to clarify'), findsOneWidget);
      await tester.tap(find.text('Process inbox'));
      await tester.pumpAndSettle();
      expect(c.read(processInboxControllerProvider).itemId, 'a');
      expect(find.text('Alpha'), findsWidgets);
    }, variant: _phone);

    testWidgets(
      'Clarify over the filtered page is whole, then filtered again',
      (tester) async {
        final c = await _boot(tester, '/inbox', size: _wide, items: _inbox());
        await _pick(tester, 'assistants');
        final clarify = c.read(processInboxControllerProvider.notifier);
        expect(clarify.queue, hasLength(3));
        unawaited(c.read(routerProvider).push('/process'));
        await tester.pumpAndSettle();
        expect(clarify.queue, hasLength(5));
        clarify.choose(clarify.queue!.first);
        await tester.pumpAndSettle();
        c.read(routerProvider).pop();
        await tester.pumpAndSettle();
        expect(clarify.queue, hasLength(3));
        expect(c.read(processInboxControllerProvider).itemId, 'b');
      },
      variant: _mac,
    );

    for (final (variant, size) in [
      (_mac, const Size(2000, 1000)),
      (_phone, _narrow),
    ]) {
      testWidgets('the filter fits at large text', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await _boot(tester, '/inbox', size: size, items: _inbox());
        await _pick(tester, 'assistants');
        expect(tester.takeException(), isNull);
        expect(_key('added-by-select'), findsOneWidget);
      }, variant: variant);
    }
  });
}
