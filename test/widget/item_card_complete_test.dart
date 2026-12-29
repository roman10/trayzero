import 'package:cleartray/application/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/complete_circle.dart';
import 'package:cleartray/features/common/item_card.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/harness.dart';

void main() {
  late TestEnv env;
  late int opened;
  late int completed;

  setUp(() async {
    env = await TestEnv.create();
    opened = 0;
    completed = 0;
  });

  tearDown(() => env.dispose());

  Future<void> pumpCard(
    WidgetTester tester, {
    bool withComplete = true,
    bool selectionMode = false,
  }) => pumpApp(
    tester,
    Scaffold(
      body: ItemCard(
        item: anItem(id: 'i1', title: 'Pay rent'),
        onTap: () => opened++,
        onComplete: withComplete ? () => completed++ : null,
        selectionMode: selectionMode,
      ),
    ),
    env: env,
  );

  testWidgets('a tap on the ring completes without opening the item', (
    tester,
  ) async {
    await pumpCard(tester);

    await tester.tap(find.byType(CompleteCircle));
    await tester.pump(CompleteCircle.feedbackDuration);

    expect(completed, 1);
    expect(opened, 0);
  });

  testWidgets(
    'project chips and completion labels distinguish duplicate projects',
    (tester) async {
      const areas = [
        Area(id: 'home', name: 'Home'),
        Area(id: 'school', name: 'School'),
      ];
      final projects = [
        for (final area in areas)
          Project(
            id: area.id,
            title: 'Renovation',
            status: ProjectStatus.active,
            areaId: area.id,
            createdAt: env.clock.now(),
            updatedAt: env.clock.now(),
          ),
        Project(
          id: 'solo',
          title: 'Holiday',
          status: ProjectStatus.onHold,
          createdAt: env.clock.now(),
          updatedAt: env.clock.now(),
        ),
      ];
      String? finished;
      await pumpApp(
        tester,
        Scaffold(
          body: Column(
            children: [
              for (final project in projects)
                ItemCard(
                  item: anItem(title: 'Review budget', projectId: project.id),
                  onComplete: () => finished = project.id,
                ),
            ],
          ),
        ),
        env: env,
        extraOverrides: [
          areasProvider.overrideWith((_) => Stream.value(areas)),
          projectsProvider.overrideWith((_) => Stream.value(projects)),
        ],
      );
      await tester.pumpAndSettle();
      for (final area in areas) {
        expect(find.text('Renovation · ${area.name}'), findsOneWidget);
        expect(
          find.bySemanticsLabel(
            'Mark Review budget · Renovation · ${area.name} done',
          ),
          findsOneWidget,
        );
      }
      expect(find.text('Holiday'), findsOneWidget);
      expect(find.bySemanticsLabel('Mark Review budget done'), findsOneWidget);
      // The full name stays available where a long title is truncated.
      expect(find.tooltip('Renovation · Home'), findsOneWidget);
      await tester.tap(
        find.bySemanticsLabel('Mark Review budget · Renovation · School done'),
      );
      await tester.pump(CompleteCircle.feedbackDuration);
      expect(finished, 'school');
    },
  );

  testWidgets('a tap beside the ring, inside its touch target, completes', (
    tester,
  ) async {
    await pumpCard(tester);
    final center = tester.getCenter(find.byType(CompleteCircle));

    // Just right of the 24dp ring, where the old 22dp control let taps fall
    // through to the card and open the item.
    await tester.tapAt(center + const Offset(18, 0));
    await tester.pump(CompleteCircle.feedbackDuration);

    expect(completed, 1);
    expect(opened, 0);
  });

  testWidgets('a tap on the title opens the item without completing', (
    tester,
  ) async {
    await pumpCard(tester);

    await tester.tap(find.text('Pay rent'));
    await tester.pump(CompleteCircle.feedbackDuration);

    expect(opened, 1);
    expect(completed, 0);
  });

  testWidgets('has no completion circle when the card cannot be completed', (
    tester,
  ) async {
    await pumpCard(tester, withComplete: false);

    expect(find.byType(CompleteCircle), findsNothing);
  });

  testWidgets('has no completion circle in selection mode', (tester) async {
    await pumpCard(tester, selectionMode: true);

    expect(find.byType(CompleteCircle), findsNothing);
  });

  testWidgets(
    'desktop item menu works with a mouse and the keyboard',
    (tester) async {
      await pumpCard(tester);
      final menuButton = find.byType(PopupMenuButton<VoidCallback>);
      final done = find.text('Mark complete');
      expect(menuButton, findsOneWidget);

      await tester.tap(menuButton);
      await tester.pumpAndSettle();
      expect(done, findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(done, findsNothing);

      final title = find.text('Pay rent');
      await tester.tap(
        title,
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryButton,
      );
      await tester.pumpAndSettle();
      expect(done, findsOneWidget);
      expect(opened, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(done, findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.f10);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      expect(done, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(completed, 1);
      expect(opened, 0);
    },
    variant: const TargetPlatformVariant({TargetPlatform.windows}),
  );

  group('project chip', () {
    late int toggled;
    setUp(() => toggled = 0);

    /// A card in project `p1` on `/`, with `/project/:id` as a stub page.
    Future<void> pumpRoutedCard(
      WidgetTester tester, {
      bool selectionMode = false,
    }) async {
      final project = Project(
        id: 'p1',
        title: 'Renovate the study',
        status: ProjectStatus.active,
        createdAt: env.clock.now(),
        updatedAt: env.clock.now(),
      );
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => Scaffold(
              body: ItemCard(
                item: anItem(id: 'i1', title: 'Pay rent', projectId: 'p1'),
                onTap: () => opened++,
                onComplete: () => completed++,
                selectionMode: selectionMode,
                onToggleSelected: () => toggled++,
              ),
            ),
          ),
          GoRoute(
            path: '/project/:id',
            builder: (_, state) => Scaffold(
              body: Text('project page ${state.pathParameters['id']}'),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      final container = env.container([
        projectsProvider.overrideWith((_) => Stream.value([project])),
      ]);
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
    }

    testWidgets('opens the project without opening the item', (tester) async {
      await pumpRoutedCard(tester);
      expect(find.tooltip('Renovate the study'), findsOneWidget);

      await tester.tap(find.text('Renovate the study'));
      await tester.pumpAndSettle();

      expect(find.text('project page p1'), findsOneWidget);
      expect(opened, 0);
      expect(completed, 0);
    });

    testWidgets('is announced as a button with the full name', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpRoutedCard(tester);

      expect(
        tester.getSemantics(find.tooltip('Renovate the study')),
        matchesSemantics(
          isButton: true,
          hasTapAction: true,
          tooltip: 'Renovate the study',
          label: 'Renovate the study',
        ),
      );
      semantics.dispose();
    });

    testWidgets('in selection mode a tap selects the card instead', (
      tester,
    ) async {
      await pumpRoutedCard(tester, selectionMode: true);

      await tester.tap(find.text('Renovate the study'));
      await tester.pumpAndSettle();

      expect(find.text('project page p1'), findsNothing);
      expect(toggled, 1);
      expect(opened, 0);
    });
  });
}
