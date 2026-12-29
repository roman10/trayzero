import 'dart:async';

import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/app/theme.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/desktop_menu.dart';
import 'package:cleartray/features/inbox/inbox_screen.dart';
import 'package:cleartray/features/review/weekly_review_desktop.dart';
import 'package:cleartray/features/review/weekly_review_screen.dart';
import 'package:cleartray/features/shell/desktop_sidebar.dart';
import 'package:cleartray/features/shell/desktop_toolbar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';

void main() {
  const mac = TargetPlatformVariant({TargetPlatform.macOS});
  const desktop = TargetPlatformVariant({
    TargetPlatform.macOS,
    TargetPlatform.windows,
    TargetPlatform.linux,
  });
  final now = DateTime(2026, 5, 14, 9);

  /// Two stalled projects (one with a reviewed-looking sibling), one moving.
  Future<void> seed(ProviderContainer c) async {
    for (final id in ['office', 'phone']) {
      await c
          .read(contextRepositoryProvider)
          .upsert(GtdContext(id: id, name: '@$id', icon: 'label', color: 1));
    }
    final projects = c.read(projectRepositoryProvider);
    for (final entry in {
      'site': 'Launch site',
      'taxes': 'File taxes',
      'garden': 'Plant garden',
    }.entries) {
      await projects.upsert(
        Project(
          id: entry.key,
          title: entry.value,
          status: ProjectStatus.active,
          defaultContextId: entry.key == 'taxes' ? 'office' : null,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    final items = c.read(itemRepositoryProvider);
    for (final item in [
      anItem(id: 'in1', title: 'Loose thought'),
      anItem(id: 'in2', title: 'Another thought'),
      anItem(id: 'a1', title: 'Call Sam', status: ItemStatus.nextAction),
      anItem(id: 'a2', title: 'Call bank', status: ItemStatus.nextAction),
      anItem(
        id: 'copy',
        title: 'Write copy',
        status: ItemStatus.nextAction,
        projectId: 'site',
      ),
      anItem(
        id: 'w1',
        title: 'Logo from Ana',
        status: ItemStatus.waiting,
        waitingOn: 'Ana',
      ),
      anItem(id: 's1', title: 'Learn to sail', status: ItemStatus.someday),
      anItem(
        id: 'd1',
        title: 'Dentist',
        status: ItemStatus.calendar,
        dueAt: DateTime(2026, 5, 16, 10),
      ),
    ]) {
      await items.upsert(item);
    }
  }

  final sidebar = find.byType(DesktopSidebar);
  final frame = find.byType(WeeklyReviewDesktopFrame);

  Future<ProviderContainer> boot(
    WidgetTester tester, {
    Size size = const Size(1280, 800),
    WeeklyReviewStep? step,
    String? locale,
    bool open = true,
    String cardLabel = 'Weekly review',
  }) async {
    ReceiveSharingIntent.setMockValues(
      initialMedia: [],
      mediaStream: const Stream.empty(),
    );
    final env = await TestEnv.create(
      now: now,
      prefsValues: {
        'onboarding_complete_v1': true,
        'reference_tab_enabled_v1': false,
        'today_enabled': false,
        'app_locale': ?locale,
      },
    );
    addTearDown(env.dispose);
    final container = env.container();
    await seed(container);
    if (step != null) {
      final session = await container.read(startWeeklyReviewProvider).call();
      await container.read(saveWeeklyReviewStepProvider).call(session.id, step);
    }
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TrayzeroApp(),
      ),
    );
    await tester.pumpAndSettle();
    if (open) {
      await tester.tap(
        find.descendant(of: sidebar, matching: find.text(cardLabel)),
      );
      await tester.pumpAndSettle();
    }
    return container;
  }

  Finder step(WeeklyReviewStep s) =>
      find.byKey(ValueKey('review-step-${s.name}'));
  Finder inStep(WeeklyReviewStep s, Finder what) =>
      find.descendant(of: step(s), matching: what);
  Finder inFrame(Finder what) => find.descendant(of: frame, matching: what);

  /// In the shell's bar above the review, which names it and its step.
  Finder inBar(Finder what) =>
      find.descendant(of: find.byType(DesktopToolbar), matching: what);

  String? count(WidgetTester tester, WeeklyReviewStep s) {
    final f = find.byKey(ValueKey('review-step-count-${s.name}'));
    return f.evaluate().isEmpty ? null : tester.widget<Text>(f).data;
  }

  Future<void> tapNext(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(FilledButton, label));
    await tester.pumpAndSettle();
  }

  testWidgets('opens in the window with the sidebar and capture toolbar', (
    tester,
  ) async {
    final container = await boot(tester);
    expect(frame, findsOneWidget);
    expect(sidebar, findsOneWidget);
    expect(find.byKey(desktopCaptureFieldKey), findsOneWidget);
    expect(
      container.read(routerProvider).state.uri.toString(),
      '/review/weekly',
    );
    // No second app bar: the shell's bar names the review and its step.
    expect(find.byType(AppBar), findsNothing);
    expect(find.byType(DesktopToolbar), findsOneWidget);
    expect(inBar(find.text('Weekly review')), findsOneWidget);
    expect(inBar(find.text('Step 1 of 7')), findsOneWidget);
    expect(inFrame(find.text('Step 1 of 7')), findsNothing);
    // A plain row that shows it is open, with how far the review has got.
    Finder inSidebar(Finder f) => find.descendant(of: sidebar, matching: f);
    final row = tester.widget<Material>(
      find
          .ancestor(
            of: inSidebar(find.text('Weekly review')),
            matching: find.byType(Material),
          )
          .first,
    );
    final context = tester.element(sidebar);
    expect(row.color, DesktopColors.of(context).sidebarSelection);
    expect(inSidebar(find.text('Step 1 of 7')), findsOneWidget);
    expect(find.text('Your place is saved when you leave.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: desktop);

  testWidgets('steps column ticks passed steps and counts what is ahead', (
    tester,
  ) async {
    await boot(tester, step: WeeklyReviewStep.waiting);
    // Steps 1-3 passed: ticked, no count.
    for (final s in [
      WeeklyReviewStep.capture,
      WeeklyReviewStep.inbox,
      WeeklyReviewStep.actions,
    ]) {
      expect(inStep(s, find.byIcon(Icons.check)), findsOneWidget);
    }
    expect(
      inStep(WeeklyReviewStep.waiting, find.byIcon(Icons.check)),
      findsNothing,
    );
    // The current step is open with its description (also in the header).
    expect(
      find.text(
        'Has anyone come back to you? Should you follow up? Update or remove.',
      ),
      findsNWidgets(2),
    );
    expect(
      find.text(
        'Clarify every captured item using the decision tree until your inbox is empty.',
      ),
      findsNothing,
    );
    // Counts: waiting 1, projects 3, calendar 1, someday 1.
    expect(count(tester, WeeklyReviewStep.waiting), '1');
    expect(count(tester, WeeklyReviewStep.projects), '3');
    expect(count(tester, WeeklyReviewStep.calendar), '1');
    expect(count(tester, WeeklyReviewStep.someday), '1');
    expect(count(tester, WeeklyReviewStep.actions), isNull);

    // Clicking a step jumps to it.
    await tester.tap(step(WeeklyReviewStep.someday));
    await tester.pumpAndSettle();
    expect(inBar(find.text('Step 7 of 7')), findsOneWidget);
    expect(find.text('Learn to sail'), findsOneWidget);
  }, variant: mac);

  testWidgets('paused projects move to the Someday step and its count', (
    tester,
  ) async {
    final c = await boot(tester, step: WeeklyReviewStep.actions);
    final repo = c.read(projectRepositoryProvider);
    expect(find.text('Write copy'), findsOneWidget);
    await repo.changeStatus('site', ProjectStatus.onHold, now);
    await repo.changeStatus('garden', ProjectStatus.someday, now);
    await tester.pumpAndSettle();
    expect(find.text('Write copy'), findsNothing);
    expect(count(tester, WeeklyReviewStep.projects), '1');
    expect(count(tester, WeeklyReviewStep.someday), '3');

    await tester.tap(step(WeeklyReviewStep.someday));
    await tester.pumpAndSettle();
    final site = find.byKey(const ValueKey('review-paused-site'));
    expect(
      find.descendant(of: site, matching: find.text('1 open action')),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(of: site, matching: find.text('Make active')),
    );
    await tester.pumpAndSettle();
    expect((await repo.getById('site'))!.status, ProjectStatus.active);
    expect(site, findsNothing);
    expect(count(tester, WeeklyReviewStep.someday), '2');
    expect(tester.takeException(), isNull);
  }, variant: desktop);

  testWidgets('Next names the following step; the last one finishes', (
    tester,
  ) async {
    await boot(tester, step: WeeklyReviewStep.projects);
    expect(inBar(find.text('Step 5 of 7')), findsOneWidget);
    await tapNext(tester, 'Next: Look back and ahead');
    expect(inBar(find.text('Step 6 of 7')), findsOneWidget);
    expect(find.text('Next: Review someday / maybe'), findsOneWidget);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Back'));
    await tester.pumpAndSettle();
    expect(inBar(find.text('Step 5 of 7')), findsOneWidget);
    await tester.tap(step(WeeklyReviewStep.someday));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Finish review'), findsOneWidget);
    expect(find.textContaining('Next:'), findsNothing);
  }, variant: mac);

  testWidgets('Next keeps its label on one line while the row has room', (
    tester,
  ) async {
    await boot(
      tester,
      size: const Size(1600, 800),
      step: WeeklyReviewStep.actions,
    );
    final next = find.text('Next: Review your waiting-for list');
    // One line of the 16px test font, not two.
    expect(tester.getSize(next).height, lessThan(24));
    expect(tester.takeException(), isNull);
  }, variant: mac);

  testWidgets('the Projects step: rows, inline next action, mark reviewed', (
    tester,
  ) async {
    final container = await boot(tester, step: WeeklyReviewStep.projects);
    expect(find.text('Reviewed 0 of 3'), findsOneWidget);
    // The progress stays at the heading's end, beside it, not under it.
    final bar = inFrame(find.byType(LinearProgressIndicator));
    expect(tester.getTopRight(bar).dx, greaterThan(1200));
    expect(
      tester.getBottomLeft(bar).dy,
      lessThanOrEqualTo(
        tester
            .getBottomLeft(
              inFrame(find.textContaining('Review each outcome.')).last,
            )
            .dy,
      ),
    );
    expect(find.text('Next action defined'), findsOneWidget);
    expect(find.text('No next action defined'), findsNWidgets(2));
    // Only the two stalled projects offer the inline field.
    expect(inFrame(find.byType(TextField)), findsNWidgets(2));
    expect(find.text('Open project'), findsNWidgets(3));

    // Add a next action right in the row.
    await tester.enterText(
      inFrame(find.byType(TextField)).first,
      'Email the accountant',
    );
    await tester.pump();
    await tester.tap(
      find.widgetWithText(FilledButton, 'Add next action').first,
    );
    await tester.pumpAndSettle();
    final added = (await container.read(itemRepositoryProvider).allActive())
        .where((i) => i.title == 'Email the accountant')
        .single;
    expect(added.status, ItemStatus.nextAction);
    expect(find.text('No next action defined'), findsOneWidget);
    expect(find.text('Next action defined'), findsNWidgets(2));

    // Mark one reviewed: the row keeps a quiet mark; progress follows.
    await tester.tap(find.text('Mark reviewed').first);
    await tester.pumpAndSettle();
    expect(find.text('Reviewed 1 of 3'), findsOneWidget);
    expect(find.text('Reviewed'), findsOneWidget);
    expect(find.text('Mark reviewed'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  }, variant: mac);

  testWidgets('an inline next action gets the default or typed context', (
    tester,
  ) async {
    final container = await boot(tester, step: WeeklyReviewStep.projects);
    Future<void> add(String projectId, String text) async {
      final row = inFrame(find.byKey(ValueKey(projectId)));
      await tester.enterText(
        find.descendant(of: row, matching: find.byType(TextField)),
        text,
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
    }

    await add('taxes', 'Gather receipts');
    await add('garden', 'Call the host @phone');
    final added = {
      for (final i
          in await container.read(itemRepositoryProvider).allActive())
        if (i.projectId != null) i.title: i.contextId,
    };
    expect(added, containsPair('Gather receipts', 'office'));
    expect(added, containsPair('Call the host', 'phone'));
  }, variant: mac);

  testWidgets('capturing from the toolbar updates the counts', (tester) async {
    await boot(tester, step: WeeklyReviewStep.capture);
    expect(count(tester, WeeklyReviewStep.inbox), '2');
    await tester.enterText(
      find.byKey(desktopCaptureFieldKey),
      'Renew passport',
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(count(tester, WeeklyReviewStep.inbox), '3');
    expect(
      find.descendant(of: sidebar, matching: find.text('3')),
      findsWidgets,
    );
    expect(find.text('Renew passport'), findsOneWidget);
  }, variant: mac);

  testWidgets('leaving and coming back resumes at the saved step', (
    tester,
  ) async {
    final container = await boot(tester, step: WeeklyReviewStep.waiting);
    expect(inBar(find.text('Step 4 of 7')), findsOneWidget);
    await tester.tap(
      find.descendant(of: sidebar, matching: find.text('Inbox')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(InboxScreen), findsOneWidget);
    expect(frame, findsNothing);
    expect(container.read(routerProvider).state.uri.toString(), '/inbox');
    await tester.tap(
      find.descendant(of: sidebar, matching: find.text('Weekly review')),
    );
    await tester.pumpAndSettle();
    expect(frame, findsOneWidget);
    expect(inBar(find.text('Step 4 of 7')), findsOneWidget);
    expect(find.text('Logo from Ana'), findsOneWidget);
  }, variant: mac);

  testWidgets('finishing completes the review and confirms it', (tester) async {
    final container = await boot(tester, step: WeeklyReviewStep.someday);
    await tester.tap(find.widgetWithText(FilledButton, 'Finish review'));
    await tester.pumpAndSettle();
    expect(frame, findsNothing);
    expect(find.text('Weekly review complete'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    expect(container.read(resumableWeeklyReviewProvider), isNull);
    // The review-prompt scheduler's settle timer.
    await tester.pump(const Duration(seconds: 3));
  }, variant: mac);

  testWidgets('Start over is confirmed and begins again at the first step', (
    tester,
  ) async {
    await boot(tester, step: WeeklyReviewStep.calendar);
    await tester.tap(find.text('Start over'));
    await tester.pumpAndSettle();
    expect(find.text('Start the weekly review over?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Start over').last);
    await tester.pumpAndSettle();
    expect(inBar(find.text('Step 1 of 7')), findsOneWidget);
    expect(inBar(find.text('Step 6 of 7')), findsNothing);
  }, variant: mac);

  testWidgets('beside the sidebar without room for the step list, the review '
      'goes step by step in the shell bar', (tester) async {
    final container = await boot(
      tester,
      size: const Size(900, 700),
      step: WeeklyReviewStep.projects,
      open: false,
    );
    unawaited(container.read(routerProvider).push<bool>('/review/weekly'));
    await tester.pumpAndSettle();
    expect(find.byType(WeeklyReviewScreen), findsOneWidget);
    expect(frame, findsNothing);
    expect(find.byType(DesktopSidebar).hitTestable(), findsOneWidget);
    expect(find.widgetWithText(DesktopToolbar, 'Step 5 of 7'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: mac);

  testWidgets('a window without room for the sidebar keeps the step-by-step '
      'page beside the rail', (tester) async {
    final container = await boot(
      tester,
      size: const Size(760, 700),
      step: WeeklyReviewStep.projects,
      open: false,
    );
    unawaited(container.read(routerProvider).push<bool>('/review/weekly'));
    await tester.pumpAndSettle();
    expect(find.byType(WeeklyReviewScreen), findsOneWidget);
    expect(frame, findsNothing);
    expect(find.byType(DesktopSidebar), findsNothing);
    expect(find.byType(NavigationRail).hitTestable(), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Step 5 of 7'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: mac);

  testWidgets('an unsent capture survives resizing across the layouts', (
    tester,
  ) async {
    await boot(tester);
    expect(frame, findsOneWidget);
    Finder field() => find.descendant(
      of: find.byType(WeeklyReviewScreen),
      matching: find.widgetWithText(TextField, "What's on your mind?"),
    );
    await tester.enterText(field(), 'Call the plumber');
    await tester.pumpAndSettle();

    // Too narrow for the sidebar: the review becomes a full page.
    await tester.binding.setSurfaceSize(const Size(900, 800));
    await tester.pumpAndSettle();
    expect(frame, findsNothing);
    expect(find.text('Call the plumber'), findsOneWidget);

    await tester.binding.setSurfaceSize(const Size(1280, 800));
    await tester.pumpAndSettle();
    expect(frame, findsOneWidget);
    expect(find.text('Call the plumber'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: mac);

  group("a stalled project's On hold and Done stay on its actions' line", () {
    final inline = find.byKey(const Key('review-project-on-hold'));
    final more = find.byKey(const Key('review-project-more'));

    /// The review at its Projects step, opened by link: enlarged text may
    /// leave the sidebar's card no room for its title.
    Future<ProviderContainer> open(
      WidgetTester tester, {
      required Size size,
      String? locale,
    }) async {
      // The window itself, so MediaQuery sees its size too.
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final c = await boot(
        tester,
        size: size,
        step: WeeklyReviewStep.projects,
        locale: locale,
        open: false,
      );
      unawaited(openDeepLink(c.read(routerProvider), '/review/weekly'));
      await tester.pumpAndSettle();
      return c;
    }

    /// Every stalled row's On hold (or More) on the line of Mark reviewed.
    void expectBesideMarkReviewed(WidgetTester tester, String reason) {
      final controls = [...inline.evaluate(), ...more.evaluate()];
      expect(controls, isNotEmpty, reason: reason);
      for (final control in controls) {
        final line = find.ancestor(
          of: find.byWidget(control.widget),
          matching: find.byKey(const Key('review-project-last-actions')),
        );
        final mark = find.descendant(
          of: line,
          matching: find.byType(OutlinedButton),
        );
        expect(mark, findsOneWidget, reason: reason);
        expect(
          tester.getCenter(find.byWidget(control.widget)).dy,
          moreOrLessEquals(tester.getCenter(mark).dy, epsilon: 1),
          reason: reason,
        );
      }
    }

    // Enlarged text needs a larger window for the review's step list.
    for (final (locale, scale, width) in [
      (null, 1.0, 1280.0),
      (null, 1.0, 1000.0),
      ('de', 1.0, 1280.0),
      ('de', 1.0, 1000.0),
      ('de', 1.3, 1280.0),
      ('de', 1.3, 1440.0),
    ]) {
      final name = '${locale ?? 'en'} at ${scale}x, $width wide';
      testWidgets(name, (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await open(tester, size: Size(width, 900), locale: locale);
        expect(frame, findsOneWidget);
        expectBesideMarkReviewed(tester, name);
        expect(tester.takeException(), isNull);
      }, variant: mac);
    }

    testWidgets('inline where they fit', (tester) async {
      // Smaller text, so the test font's wide letters fit them.
      tester.platformDispatcher.textScaleFactorTestValue = .8;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final c = await open(tester, size: const Size(1600, 800));
      expect(more, findsNothing);
      expect(inline, findsNWidgets(2));
      expectBesideMarkReviewed(tester, 'inline');
      await tester.tap(inline.first);
      await tester.pumpAndSettle();
      final statuses = [
        for (final id in ['taxes', 'garden'])
          (await c.read(projectRepositoryProvider).getById(id))!.status,
      ];
      expect(statuses, contains(ProjectStatus.onHold));
    }, variant: mac);

    testWidgets('behind More where they do not', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final c = await open(tester, size: const Size(1440, 900), locale: 'de');
      expect(frame, findsOneWidget);
      expect(inline, findsNothing);
      expect(more, findsWidgets);
      await tester.tap(more.first);
      await tester.pumpAndSettle();
      expect(find.text('Pausiert'), findsOneWidget);
      expect(find.byType(AppMenuItem<ProjectStatus>), findsNWidgets(2));
      await tester.tap(find.text('Fertig'));
      await tester.pumpAndSettle();
      final statuses = [
        for (final id in ['taxes', 'garden'])
          (await c.read(projectRepositoryProvider).getById(id))!.status,
      ];
      expect(statuses, contains(ProjectStatus.done));
      expect(tester.takeException(), isNull);
    }, variant: mac);
  });

  testWidgets('long German text does not overflow', (tester) async {
    await boot(
      tester,
      size: const Size(1100, 800),
      step: WeeklyReviewStep.projects,
      locale: 'de',
      cardLabel: 'Wöchentlicher Rückblick',
    );
    expect(frame, findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(step(WeeklyReviewStep.someday));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }, variant: mac);

  testWidgets('dark theme renders the review', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await boot(tester, step: WeeklyReviewStep.projects);
    expect(frame, findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: mac);
}
