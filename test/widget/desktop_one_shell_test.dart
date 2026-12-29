import 'dart:async';

import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/data/repositories/review_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/features/process/clarify_one_screen.dart';
import 'package:cleartray/features/projects/project_detail_screen.dart';
import 'package:cleartray/features/review/weekly_review_desktop.dart';
import 'package:cleartray/features/search/command_palette.dart';
import 'package:cleartray/features/shell/app_shell.dart';
import 'package:cleartray/features/shell/desktop_sidebar.dart';
import 'package:flutter/gestures.dart' show kSecondaryButton;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';

/// Holds item writes while [gate] is set, to catch Clarify mid-decision.
class _GatedItems extends ItemRepository {
  _GatedItems(super.db, super.clock);

  Completer<void>? gate;

  @override
  Future<void> upsert(Item item) async {
    await gate?.future;
    await super.upsert(item);
  }
}

/// Holds outcome writes while [gate] is set.
class _GatedProjects extends ProjectRepository {
  _GatedProjects(super.db);

  Completer<void>? gate;

  @override
  Future<void> updateOutcome(String id, String? outcome, DateTime now) async {
    await gate?.future;
    await super.updateOutcome(id, outcome, now);
  }
}

/// Holds Weekly Review step writes while [gate] is set.
class _GatedReviews extends ReviewRepository {
  _GatedReviews(super.db);

  Completer<void>? gate;

  @override
  Future<void> saveStep(String id, WeeklyReviewStep step) async {
    await gate?.future;
    await super.saveStep(id, step);
  }
}

/// One way out of a page to the Inbox.
typedef _Leave = Future<void> Function(WidgetTester, ProviderContainer);

/// On desktop one shell holds every page (ADR 0022): these click and link
/// their way around the window and check it is the same shell, and the same
/// sidebar, in every frame.
void main() {
  const mac = TargetPlatformVariant({TargetPlatform.macOS});
  final now = DateTime(2026, 5, 14, 9);

  Future<ProviderContainer> boot(
    WidgetTester tester, {
    Size size = const Size(1280, 800),
    bool todayEnabled = false,
    int extraProjects = 0,
    String start = '/inbox',
    List<Override> Function(TestEnv env)? overrides,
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
      now: now,
      prefsValues: {
        'onboarding_complete_v1': true,
        'reference_tab_enabled_v1': false,
        'today_enabled': todayEnabled,
        // A sidebar with many projects folds its areas until the user
        // chooses; these tests scroll the whole list.
        if (extraProjects > 0) 'sidebar_folded_areas_v1': <String>[],
      },
    );
    addTearDown(env.dispose);
    final c = env.container(overrides?.call(env) ?? const []);
    final contexts = c.read(contextRepositoryProvider);
    await contexts.upsert(
      const GtdContext(
        id: 'calls',
        name: '@Calls',
        icon: 'phone',
        color: 0,
        sortOrder: 0,
      ),
    );
    await c
        .read(areaRepositoryProvider)
        .upsert(const Area(id: 'work', name: 'Work'));
    final projects = c.read(projectRepositoryProvider);
    for (final (id, title, area) in [
      ('site', 'Launch site', 'work'),
      ('taxes', 'File taxes', null),
      for (var i = 0; i < extraProjects; i++) ('p$i', 'Zproject $i', null),
    ]) {
      await projects.upsert(
        Project(
          id: id,
          title: title,
          status: ProjectStatus.active,
          areaId: area,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    final items = c.read(itemRepositoryProvider);
    for (final item in [
      anItem(id: 'in1', title: 'Loose thought'),
      anItem(id: 'in2', title: 'Another thought'),
      anItem(
        id: 'call',
        title: 'Call Sam',
        status: ItemStatus.nextAction,
        contextId: 'calls',
      ),
      anItem(id: 'sweep', title: 'Sweep porch', status: ItemStatus.nextAction),
      anItem(
        id: 'copy',
        title: 'Write copy',
        status: ItemStatus.nextAction,
        projectId: 'site',
      ),
      anItem(
        id: 'wait',
        title: 'Logo from Ana',
        status: ItemStatus.waiting,
        waitingOn: 'Ana',
      ),
      anItem(id: 'boat', title: 'Learn to sail', status: ItemStatus.someday),
      anItem(
        id: 'dentist',
        title: 'Dentist',
        status: ItemStatus.calendar,
        dueAt: DateTime(2026, 5, 20, 15),
      ),
      anItem(id: 'wifi', title: 'Wifi password', status: ItemStatus.reference),
    ]) {
      await items.upsert(item);
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(container: c, child: const TrayzeroApp()),
    );
    await tester.pumpAndSettle();
    c.read(routerProvider).go(start);
    await tester.pumpAndSettle();
    return c;
  }

  final sidebar = find.byType(DesktopSidebar);
  Finder inSidebar(String text) =>
      find.descendant(of: sidebar, matching: find.text(text));
  final settingsButton = find.descendant(
    of: sidebar,
    matching: find.byIcon(Icons.tune),
  );
  final shells = find.byType(AppShell, skipOffstage: false);
  final editor = find.byType(ItemEditScreen);
  Finder titleField() =>
      find.descendant(of: editor, matching: find.byType(TextField)).first;
  final outcomeField = find.byWidgetPredicate(
    (w) =>
        w is TextField &&
        w.decoration?.hintText == 'What does "done" look like?',
  );

  String location(ProviderContainer c) =>
      c.read(routerProvider).state.uri.toString();

  Future<Item?> stored(ProviderContainer c, String id) =>
      c.read(itemRepositoryProvider).getById(id);

  Future<void> pressCommand(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(key);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
  }

  /// Lets saves, "Saved" ticks and snack bars finish.
  Future<void> finish(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  /// Pumps the window frame by frame until it settles. In every frame there
  /// is one shell, and it and its sidebar are the very [shell] and [bar]
  /// from before.
  Future<void> settleInOneShell(
    WidgetTester tester, {
    required State shell,
    required State bar,
    required String reason,
  }) async {
    void check(String when) {
      expect(shells, findsOneWidget, reason: '$reason ($when)');
      expect(
        identical(tester.state(shells), shell),
        isTrue,
        reason: '$reason ($when): a new shell',
      );
      expect(
        identical(tester.state(sidebar), bar),
        isTrue,
        reason: '$reason ($when): a new sidebar',
      );
    }

    for (var frame = 0; frame < 240; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      check('frame $frame');
      if (!tester.binding.hasScheduledFrame) break;
    }
    await tester.pumpAndSettle();
    check('settled');
  }

  /// Runs [act] (a click, a key, a link) and checks the shell through it.
  Future<void> inOneShell(
    WidgetTester tester,
    String reason,
    FutureOr<void> Function() act,
  ) async {
    final shell = tester.state(shells);
    final bar = tester.state(sidebar);
    await act();
    await settleInOneShell(tester, shell: shell, bar: bar, reason: reason);
  }

  Future<void> click(WidgetTester tester, Finder target, String reason) {
    expect(target, findsWidgets, reason: reason);
    return inOneShell(tester, reason, () => tester.tap(target.first));
  }

  /// A row of the Inbox, which on desktop is the Clarify workbench.
  Finder inboxRow(String title) => find.descendant(
    of: find.byKey(const Key('clarify-queue')),
    matching: find.text(title),
  );

  /// Opens an Inbox item in the editor beside the Inbox. A click on its row
  /// clarifies it in place, so the editor is in the row's menu.
  Future<void> openInboxItem(WidgetTester tester, String title) async {
    expect(inboxRow(title), findsOneWidget, reason: 'the $title row');
    await tester.tap(inboxRow(title), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    await click(tester, find.text('Edit all details'), 'open $title');
    expect(editor, findsOneWidget, reason: 'open $title');
  }

  group('a sidebar click keeps the one shell', () {
    // Each start is reached from the Inbox, and opening an Item from a list
    // is itself checked frame by frame.
    final starts =
        <String, Future<void> Function(WidgetTester, ProviderContainer)>{
          'the Inbox': (t, c) async {},
          'Next actions': (t, c) =>
              click(t, inSidebar('Next actions'), 'start'),
          'a context': (t, c) => click(t, inSidebar('Calls'), 'start'),
          'Calendar': (t, c) => click(t, inSidebar('Calendar'), 'start'),
          'Waiting for': (t, c) => click(t, inSidebar('Waiting for'), 'start'),
          'Someday / Maybe': (t, c) =>
              click(t, inSidebar('Someday / Maybe'), 'start'),
          'Reference': (t, c) => click(t, inSidebar('Reference'), 'start'),
          'Projects': (t, c) => click(t, inSidebar('Projects'), 'start'),
          'Settings': (t, c) => click(t, settingsButton, 'start'),
          'a project': (t, c) => click(t, inSidebar('Launch site'), 'start'),
          'an Inbox item': (t, c) => openInboxItem(t, 'Loose thought'),
          'a Next actions item': (t, c) async {
            await click(t, inSidebar('Next actions'), 'start');
            await click(
              t,
              find.text('Sweep porch'),
              'open a Next actions item',
            );
          },
          'a Calendar item': (t, c) async {
            await click(t, inSidebar('Calendar'), 'start');
            await click(t, find.text('Dentist'), 'open a Calendar item');
          },
          'a Waiting for item': (t, c) async {
            await click(t, inSidebar('Waiting for'), 'start');
            await click(
              t,
              find.text('Logo from Ana'),
              'open a Waiting for item',
            );
          },
          'a Someday item': (t, c) async {
            await click(t, inSidebar('Someday / Maybe'), 'start');
            await click(t, find.text('Learn to sail'), 'open a Someday item');
          },
          'a Reference item': (t, c) async {
            await click(t, inSidebar('Reference'), 'start');
            await click(t, find.text('Wifi password'), 'open a Reference item');
          },
          "a project's item": (t, c) async {
            await click(t, inSidebar('Launch site'), 'start');
            await click(
              t,
              find.descendant(
                of: find.byType(ProjectDetailScreen),
                matching: find.text('Write copy'),
              ),
              "open a project's item",
            );
          },
          'Clarify': (t, c) => inOneShell(t, 'open Clarify', () {
            unawaited(c.read(routerProvider).push('/process'));
          }),
          'the Weekly Review': (t, c) =>
              click(t, inSidebar('Weekly review'), 'start'),
          'a Settings page': (t, c) async {
            await click(t, settingsButton, 'start');
            await inOneShell(t, 'open Contexts', () {
              unawaited(c.read(routerProvider).push('/settings/contexts'));
            });
          },
          'Organize': (t, c) async {
            await click(t, inSidebar('Projects'), 'start');
            await inOneShell(t, 'open Organize', () {
              unawaited(c.read(routerProvider).push('/organize'));
            });
          },
          'Search': (t, c) => inOneShell(t, 'open Search', () {
            unawaited(c.read(routerProvider).push('/search'));
          }),
        };

    // Each sidebar row type, and where it leads. The area header only
    // folds its group, so it goes last.
    final targets = <(String, Finder Function(), String?)>[
      ('Inbox', () => inSidebar('Inbox'), '/inbox'),
      ('Next actions', () => inSidebar('Next actions'), '/do'),
      ('a context', () => inSidebar('Calls'), '/do'),
      ('Calendar', () => inSidebar('Calendar'), '/calendar'),
      ('Waiting for', () => inSidebar('Waiting for'), '/waiting'),
      ('Someday / Maybe', () => inSidebar('Someday / Maybe'), '/someday'),
      ('Reference', () => inSidebar('Reference'), '/reference'),
      ('Projects', () => inSidebar('Projects'), '/projects'),
      ('a project', () => inSidebar('Launch site'), '/project/site'),
      ('another project', () => inSidebar('File taxes'), '/project/taxes'),
      ('Weekly review', () => inSidebar('Weekly review'), '/review/weekly'),
      ('Settings', () => settingsButton, '/settings'),
      ('an area header', () => inSidebar('Work'), null),
    ];

    for (final start in starts.entries) {
      testWidgets('from ${start.key}', (tester) async {
        final c = await boot(tester);
        for (final (name, target, expected) in targets) {
          c.read(routerProvider).go('/inbox');
          await tester.pumpAndSettle();
          await start.value(tester, c);
          final before = location(c);
          final reason = 'from ${start.key} ($before), $name';
          await click(tester, target(), reason);
          expect(location(c), expected ?? before, reason: reason);
          await finish(tester);
        }
      }, variant: mac);
    }

    testWidgets('Today and Next actions, from a list, a project, an Item and '
        'the daily plan', (tester) async {
      final c = await boot(tester, todayEnabled: true);
      final starts = <String, Future<void> Function()>{
        'the Inbox': () async {},
        'Next actions': () => click(tester, inSidebar('Next actions'), 's'),
        'a project': () => click(tester, inSidebar('Launch site'), 's'),
        'an Inbox item': () => openInboxItem(tester, 'Loose thought'),
        'the daily plan': () => inOneShell(tester, 's', () {
          unawaited(c.read(routerProvider).push('/today/plan'));
        }),
      };
      for (final start in starts.entries) {
        for (final row in ['Today', 'Next actions']) {
          c.read(routerProvider).go('/inbox');
          await tester.pumpAndSettle();
          await start.value();
          final reason = 'from ${start.key}, $row';
          await click(tester, inSidebar(row), reason);
          expect(location(c), '/do', reason: reason);
          await finish(tester);
        }
      }
    }, variant: mac);
  });

  testWidgets('the sidebar keeps its scroll offset through a project and '
      'back', (tester) async {
    await boot(tester, extraProjects: 30);
    ScrollableState scrollable() => tester.state<ScrollableState>(
      find.descendant(of: sidebar, matching: find.byType(Scrollable)).first,
    );
    final scroll = scrollable();
    scroll.position.jumpTo(200);
    await tester.pumpAndSettle();
    Finder visibleProject({String? except}) {
      for (var i = 0; i < 30; i++) {
        final row = inSidebar('Zproject $i').hitTestable();
        if ('Zproject $i' != except && row.evaluate().isNotEmpty) return row;
      }
      fail('no project row in view');
    }

    final project = visibleProject();
    final name = tester.widget<Text>(project).data;
    await click(tester, project, 'open a project');
    expect(find.byType(ProjectDetailScreen), findsOneWidget);
    expect(identical(scrollable(), scroll), isTrue);
    expect(scroll.position.pixels, 200);

    // Back to Projects, then another project and the Inbox: the sidebar
    // stays where it was.
    final back = find.descendant(
      of: find.byType(ProjectDetailScreen),
      matching: find.byType(BackButton),
    );
    await click(tester, back, 'back');
    expect(scroll.position.pixels, 200);
    await click(tester, visibleProject(except: name), 'another project');
    expect(identical(scrollable(), scroll), isTrue);
    expect(scroll.position.pixels, 200);
    scroll.position.jumpTo(0);
    await tester.pumpAndSettle();
    await click(tester, inSidebar('Inbox'), 'back to a list');
    expect(identical(scrollable(), scroll), isTrue);
    expect(scroll.position.pixels, 0);
    await finish(tester);
  }, variant: mac);

  group('a list row opens its list from an Item open beside it', () {
    for (final (list, row, item, path) in [
      ('Inbox', 'Loose thought', 'in1', '/inbox'),
      ('Waiting for', 'Logo from Ana', 'wait', '/waiting'),
    ]) {
      testWidgets(list, (tester) async {
        final c = await boot(tester, start: path);
        if (list == 'Inbox') {
          await openInboxItem(tester, row);
          expect(location(c), '/item/$item?workspace=inbox');
        } else {
          await click(tester, find.text(row), 'open $row');
        }
        expect(editor, findsOneWidget);
        await tester.enterText(titleField(), '$row, edited');
        await tester.pump(const Duration(milliseconds: 100));

        await click(tester, inSidebar(list), 'the $list row');
        expect(location(c), path);
        expect(editor, findsNothing);
        expect((await stored(c, item))!.title, '$row, edited');
        await finish(tester);
      }, variant: mac);
    }

    testWidgets('Projects, from a project and from its Item', (tester) async {
      final c = await boot(tester);
      await click(tester, inSidebar('Launch site'), 'open the project');
      expect(location(c), '/project/site');
      await click(tester, inSidebar('Projects'), 'the Projects row');
      expect(location(c), '/projects');
      expect(find.byType(ProjectDetailScreen), findsNothing);

      await click(tester, inSidebar('Launch site'), 'open the project');
      await click(
        tester,
        find.descendant(
          of: find.byType(ProjectDetailScreen),
          matching: find.text('Write copy'),
        ),
        'open its Item',
      );
      expect(location(c), '/item/copy?project=site');
      await click(tester, inSidebar('Projects'), 'the Projects row');
      expect(location(c), '/projects');
      expect(editor, findsNothing);
      expect(find.byType(ProjectDetailScreen), findsNothing);

      // The project's own row, from its Item, shows the project.
      await click(tester, inSidebar('Launch site'), 'open the project');
      await click(
        tester,
        find.descendant(
          of: find.byType(ProjectDetailScreen),
          matching: find.text('Write copy'),
        ),
        'open its Item',
      );
      await click(tester, inSidebar('Launch site'), 'the project row');
      expect(location(c), '/project/site');
      expect(editor, findsNothing);
      await finish(tester);
    }, variant: mac);

    testWidgets('the rail does the same in a narrower window', (tester) async {
      final c = await boot(tester, size: const Size(760, 700), start: '/inbox');
      await tester.tap(find.text('Loose thought'));
      await tester.pumpAndSettle();
      expect(editor, findsOneWidget);
      await tester.enterText(titleField(), 'Loose thought, edited');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.byIcon(Icons.inbox),
        ),
      );
      await tester.pumpAndSettle();
      expect(location(c), '/inbox');
      expect(editor, findsNothing);
      expect((await stored(c, 'in1'))!.title, 'Loose thought, edited');
      await finish(tester);
    }, variant: mac);
  });

  group('nothing typed is lost on the way out', () {
    Finder inPalette(String text) => find.descendant(
      of: find.descendant(
        of: find.byKey(commandPalettePanelKey),
        matching: find.byType(ListView),
      ),
      matching: find.text(text),
    );

    // Every way to another place, each to the Inbox. Pumps a fixed time
    // rather than settling: a page that is saving may show progress.
    final leaves = <String, _Leave>{
      'a sidebar click': (t, c) => t.tap(inSidebar('Inbox')),
      'the command palette': (t, c) async {
        await pressCommand(t, LogicalKeyboardKey.keyK);
        await t.pump();
        await t.pump(const Duration(milliseconds: 500));
        await t.tap(inPalette('Inbox'));
      },
      '⌘1': (t, c) => pressCommand(t, LogicalKeyboardKey.digit1),
      'a notification': (t, c) async {
        unawaited(openDeepLink(c.read(routerProvider), '/inbox'));
      },
    };

    Future<void> pumpFor(WidgetTester tester, Duration time) async {
      for (
        var t = Duration.zero;
        t < time;
        t += const Duration(milliseconds: 50)
      ) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    for (final leave in leaves.entries) {
      testWidgets('an Item draft inside its save delay, by ${leave.key}', (
        tester,
      ) async {
        final c = await boot(tester, start: '/waiting');
        await click(tester, find.text('Logo from Ana'), 'open it');
        await tester.enterText(titleField(), 'Logo from Ana, in blue');
        // Well inside the editor's save delay.
        await tester.pump(const Duration(milliseconds: 100));
        await inOneShell(tester, leave.key, () => leave.value(tester, c));
        expect(location(c), '/inbox');
        expect(editor, findsNothing);
        expect((await stored(c, 'wait'))!.title, 'Logo from Ana, in blue');
        await finish(tester);
      }, variant: mac);

      testWidgets("a project's outcome being written, by ${leave.key}", (
        tester,
      ) async {
        late _GatedProjects projects;
        final c = await boot(
          tester,
          overrides: (env) => [
            projectRepositoryProvider.overrideWithValue(
              projects = _GatedProjects(env.db),
            ),
          ],
        );
        await click(tester, inSidebar('Launch site'), 'open the project');
        projects.gate = Completer<void>();
        await tester.enterText(outcomeField, 'First edit');
        await tester.enterText(outcomeField, 'Site is live');
        await leave.value(tester, c);
        await pumpFor(tester, const Duration(seconds: 1));
        // The window waits for the write.
        expect(location(c), '/project/site');
        expect(find.byType(ProjectDetailScreen), findsOneWidget);

        projects.gate!.complete();
        await tester.pumpAndSettle();
        expect(location(c), '/inbox');
        expect((await projects.getById('site'))!.outcome, 'Site is live');
        await finish(tester);
      }, variant: mac);

      testWidgets('a Clarify decision being saved, by ${leave.key}', (
        tester,
      ) async {
        late _GatedItems items;
        final c = await boot(
          tester,
          overrides: (env) => [
            itemRepositoryProvider.overrideWithValue(
              items = _GatedItems(env.db, env.clock),
            ),
          ],
        );
        await inOneShell(tester, 'open Clarify', () {
          unawaited(c.read(routerProvider).push('/process'));
        });
        expect(find.byType(ClarifyOneScreen), findsOneWidget);
        items.gate = Completer<void>();
        // Someday / Maybe.
        await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
        await tester.pump();
        await leave.value(tester, c);
        await pumpFor(tester, const Duration(seconds: 1));
        expect(location(c), '/process');

        items.gate!.complete();
        await tester.pumpAndSettle();
        expect(location(c), '/inbox');
        final someday = [
          for (final id in ['in1', 'in2'])
            if ((await stored(c, id))!.status == ItemStatus.someday) id,
        ];
        expect(someday, hasLength(1));
        await finish(tester);
      }, variant: mac);

      testWidgets('a Weekly Review step being saved, by ${leave.key}', (
        tester,
      ) async {
        late _GatedReviews reviews;
        final c = await boot(
          tester,
          overrides: (env) => [
            reviewRepositoryProvider.overrideWithValue(
              reviews = _GatedReviews(env.db),
            ),
          ],
        );
        await click(tester, inSidebar('Weekly review'), 'open the review');
        expect(find.byType(WeeklyReviewDesktopFrame), findsOneWidget);
        reviews.gate = Completer<void>();
        await tester.tap(find.byKey(const ValueKey('review-step-projects')));
        await tester.pump();
        await leave.value(tester, c);
        await pumpFor(tester, const Duration(seconds: 1));
        expect(location(c), '/review/weekly');

        reviews.gate!.complete();
        await tester.pumpAndSettle();
        expect(location(c), '/inbox');
        expect(
          (await reviews.latest())!.currentStep,
          WeeklyReviewStep.projects,
        );
        await finish(tester);
      }, variant: mac);
    }
  });

  testWidgets("Clarify's Undo outlives Clarify", (tester) async {
    final c = await boot(tester);
    await inOneShell(tester, 'open Clarify', () {
      unawaited(c.read(routerProvider).push('/process'));
    });
    await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
    await tester.pumpAndSettle();
    final filed = [
      for (final id in ['in1', 'in2'])
        if ((await stored(c, id))!.status == ItemStatus.someday) id,
    ].single;
    expect(find.text('Filed.'), findsOneWidget);

    await click(tester, inSidebar('Inbox'), 'leave Clarify');
    expect(location(c), '/inbox');
    expect(find.text('Filed.'), findsOneWidget);
    await tester.tap(
      find.descendant(of: find.byType(SnackBar), matching: find.text('Undo')),
    );
    await tester.pumpAndSettle();
    expect((await stored(c, filed))!.status, ItemStatus.inbox);
    await finish(tester);
  }, variant: mac);

  testWidgets('the sidebar or the rail, whatever the page', (tester) async {
    final c = await boot(tester);
    const pages = [
      '/inbox',
      '/waiting',
      '/item/wait?workspace=waiting',
      '/item/sweep?workspace=do',
      '/item/in1?workspace=inbox',
      '/project/site',
      '/item/copy?project=site&workspace=project',
      '/review/weekly',
      '/process',
      '/settings',
      '/settings/contexts',
      '/organize',
      '/search',
      '/item/call',
    ];
    for (final width in [600.0, 760.0, 800.0, 900.0, 1000.0, 1100.0, 1280.0]) {
      tester.view.physicalSize = Size(width, 800);
      (bool, bool)? first;
      for (final page in pages) {
        unawaited(openDeepLink(c.read(routerProvider), page));
        await tester.pumpAndSettle();
        expect(location(c), page);
        expect(shells, findsOneWidget, reason: '$width $page');
        final navigation = (
          sidebar.evaluate().isNotEmpty,
          find.byType(NavigationRail).hitTestable().evaluate().isNotEmpty,
        );
        first ??= navigation;
        expect(navigation, first, reason: '$width $page');
        expect(find.byType(NavigationBar), findsNothing, reason: '$width');
      }
      expect(first, (width >= 793, width < 793), reason: '$width');
    }
    await finish(tester);
  }, variant: mac);

  group('links and notifications open in the one shell', () {
    /// Whether the focused widget, if any, is on the page in front.
    bool focusOnCurrentPage() {
      final focused = FocusManager.instance.primaryFocus?.context;
      if (focused == null) return true;
      return ModalRoute.of(focused)?.isCurrent ?? true;
    }

    testWidgets('an Item, then Esc', (tester) async {
      final c = await boot(tester, start: '/waiting');
      await click(tester, find.text('Logo from Ana'), 'open an Item');
      await inOneShell(tester, 'a notification', () {
        unawaited(openDeepLink(c.read(routerProvider), '/item/call'));
      });
      expect(location(c), '/item/call');
      expect(editor, findsOneWidget);
      expect(focusOnCurrentPage(), isTrue);
      await inOneShell(
        tester,
        'Esc',
        () => tester.sendKeyEvent(LogicalKeyboardKey.escape),
      );
      expect(location(c), '/inbox');
      await finish(tester);
    }, variant: mac);

    testWidgets('an Item beside its list, then Esc', (tester) async {
      final c = await boot(tester, start: '/waiting');
      await inOneShell(tester, 'an app link', () {
        unawaited(
          openDeepLink(
            c.read(routerProvider),
            '/item/sweep?workspace=do',
            anchor: '/do',
          ),
        );
      });
      expect(location(c), '/item/sweep?workspace=do');
      expect(editor, findsOneWidget);
      expect(find.text('Call Sam').hitTestable(), findsOneWidget);
      expect(focusOnCurrentPage(), isTrue);
      await inOneShell(
        tester,
        'Esc',
        () => tester.sendKeyEvent(LogicalKeyboardKey.escape),
      );
      expect(location(c), '/do');
      expect(editor, findsNothing);
      await finish(tester);
    }, variant: mac);

    testWidgets('a project, then Back', (tester) async {
      final c = await boot(tester, start: '/someday');
      await inOneShell(tester, 'a link', () {
        unawaited(
          openShellDestination(c.read(routerProvider), '/project/site'),
        );
      });
      expect(location(c), '/project/site');
      expect(find.byType(ProjectDetailScreen), findsOneWidget);
      expect(focusOnCurrentPage(), isTrue);
      await click(
        tester,
        find.descendant(
          of: find.byType(ProjectDetailScreen),
          matching: find.byType(BackButton),
        ),
        'Back',
      );
      expect(location(c), '/projects');
      await finish(tester);
    }, variant: mac);

    testWidgets('the Weekly Review, twice, then Back', (tester) async {
      final c = await boot(tester, start: '/do');
      for (var i = 0; i < 2; i++) {
        await inOneShell(tester, 'Start review', () {
          unawaited(openDeepLink(c.read(routerProvider), '/review/weekly'));
        });
        expect(location(c), '/review/weekly');
        expect(find.byType(WeeklyReviewDesktopFrame), findsOneWidget);
      }
      expect(focusOnCurrentPage(), isTrue);
      await inOneShell(tester, 'Back', () => c.read(routerProvider).pop());
      expect(location(c), '/review');
      await finish(tester);
    }, variant: mac);
  });

  group('phones and tablets keep pages over the shell', () {
    const phones = TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    });

    Future<ProviderContainer> bootPhone(
      WidgetTester tester,
      Size size, {
      String start = '/inbox',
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
        now: now,
        prefsValues: {'onboarding_complete_v1': true},
      );
      addTearDown(env.dispose);
      final c = env.container();
      await c
          .read(projectRepositoryProvider)
          .upsert(
            Project(
              id: 'site',
              title: 'Launch site',
              status: ProjectStatus.active,
              createdAt: now,
              updatedAt: now,
            ),
          );
      await c
          .read(itemRepositoryProvider)
          .upsert(anItem(id: 'in1', title: 'Loose thought'));
      await tester.pumpWidget(
        UncontrolledProviderScope(container: c, child: const TrayzeroApp()),
      );
      await tester.pumpAndSettle();
      c.read(routerProvider).go(start);
      await tester.pumpAndSettle();
      return c;
    }

    /// The page is on the root navigator, above the shell and its bar.
    void expectAboveShell(
      WidgetTester tester,
      ProviderContainer c,
      Finder page,
    ) {
      expect(page, findsOneWidget);
      expect(
        Navigator.of(tester.element(page)),
        c.read(routerProvider).routerDelegate.navigatorKey.currentState,
      );
      expect(find.byType(NavigationBar).hitTestable(), findsNothing);
    }

    testWidgets('a phone opens an Item, a project and the review full screen, '
        'and Back returns', (tester) async {
      final c = await bootPhone(tester, const Size(390, 844));
      expect(find.byType(NavigationBar).hitTestable(), findsOneWidget);

      await tester.tap(find.text('Loose thought'));
      await tester.pumpAndSettle();
      expectAboveShell(tester, c, editor);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(location(c), '/inbox');
      expect(find.byType(NavigationBar).hitTestable(), findsOneWidget);

      c.read(routerProvider).go('/projects');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Launch site'));
      await tester.pumpAndSettle();
      expect(location(c), '/project/site');
      expectAboveShell(tester, c, find.byType(ProjectDetailScreen));
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(location(c), '/projects');

      unawaited(openDeepLink(c.read(routerProvider), '/review/weekly'));
      await tester.pumpAndSettle();
      expect(location(c), '/review/weekly');
      expect(find.byType(NavigationBar).hitTestable(), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(location(c), '/review');
      expect(find.byType(NavigationBar).hitTestable(), findsOneWidget);
      await finish(tester);
    }, variant: phones);

    testWidgets(
      'a tablet keeps its rail beside a project, over the shell',
      (tester) async {
        final c = await bootPhone(
          tester,
          const Size(1024, 768),
          start: '/projects',
        );
        expect(find.byType(NavigationRail).hitTestable(), findsOneWidget);
        await tester.tap(find.text('Launch site'));
        await tester.pumpAndSettle();
        expect(location(c), '/project/site');
        final detail = find.byType(ProjectDetailScreen);
        expect(
          Navigator.of(tester.element(detail)),
          c.read(routerProvider).routerDelegate.navigatorKey.currentState,
        );
        // The section's shell beneath, and the page's own beside the rail.
        expect(shells, findsNWidgets(2));
        expect(find.byType(NavigationRail).hitTestable(), findsOneWidget);

        // Android's Back.
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(location(c), '/projects');
        expect(shells, findsOneWidget);
        await finish(tester);
      },
      variant: const TargetPlatformVariant({TargetPlatform.android}),
    );
  });
}
