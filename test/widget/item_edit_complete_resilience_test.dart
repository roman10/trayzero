import 'dart:async';

import 'package:cleartray/app/router.dart';
import 'package:cleartray/app/theme.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/core/haptic_feedback.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/data/repositories/project_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

/// Mirrors the on-device failure: the real flutter_local_notifications
/// plugin can throw from cancel()/schedule() (revoked exact-alarm
/// permission, OEM scheduler quirks). Only items that actually had a
/// reminder scheduled — i.e. ones with a due/defer date — hit cancel with
/// a real notification, which is why this only reproduces there.
class ThrowingScheduler extends FakeNotificationScheduler {
  @override
  Future<void> cancel(int id) async => throw StateError('plugin boom');
}

void main() {
  late TestEnv env;
  late ItemRepository items;

  setUp(() async {
    env = await TestEnv.create(
      now: DateTime(2026, 5, 14, 9),
      prefsValues: {'onboarding_complete_v1': true},
    );
    items = ItemRepository(env.db, env.clock);
  });
  tearDown(() => env.dispose());

  testWidgets(
    'Mark complete still completes + pops when reminder cancel throws',
    (tester) async {
      await items.upsert(
        anItem(
          id: 'a',
          title: 'Pay rent',
          status: ItemStatus.inbox,
          dueAt: DateTime(2026, 5, 20, 9),
        ),
      );

      final container = ProviderContainer(
        overrides: env.overrides([
          notificationSchedulerProvider.overrideWithValue(ThrowingScheduler()),
        ]),
      );
      addTearDown(container.dispose);
      final router = container.read(routerProvider);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      router.go('/inbox');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pay rent'));
      await tester.pumpAndSettle();
      expect(find.text('Edit'), findsOneWidget);

      final complete = find.text('Mark complete').hitTestable();
      await tester.scrollUntilVisible(
        complete,
        300,
        scrollable: find
            .descendant(
              of: find.byType(ItemEditScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(find.text('Mark complete'));
      await tester.pumpAndSettle();

      final saved = await items.getById('a');
      expect(
        saved!.status,
        ItemStatus.done,
        reason: 'item must be completed even if reminder cancel fails',
      );
      expect(
        find.text('Edit'),
        findsNothing,
        reason: 'screen must leave even if reminder cancel fails',
      );
    },
  );

  testWidgets('Mark complete shows Undo, which reopens the item', (
    tester,
  ) async {
    await items.upsert(
      anItem(id: 'a', title: 'Pay rent', status: ItemStatus.nextAction),
    );
    final cues = <HapticCue>[];
    final container = ProviderContainer(
      overrides: env.overrides([
        playHapticCueProvider.overrideWithValue((cue) async => cues.add(cue)),
      ]),
    );
    addTearDown(container.dispose);
    final router = container.read(routerProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    router.go('/inbox');
    await tester.pumpAndSettle();
    unawaited(router.push('/item/a'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Mark complete'),
      300,
      scrollable: find
          .descendant(
            of: find.byType(ItemEditScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.text('Mark complete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark complete'));
    await tester.tap(find.text('Mark complete'));
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.status, ItemStatus.done);
    expect(cues, [HapticCue.taskCompleted]);
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Completed'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await items.getById('a'))!.status, ItemStatus.nextAction);
    await tester.pump(const Duration(seconds: 6));
  });

  group('project follow-up', () {
    late ProjectRepository projects;
    setUp(() => projects = ProjectRepository(env.db));

    Future<void> seedProject({required bool sequential}) => projects.upsert(
      Project(
        id: 'p',
        title: 'Launch website',
        status: ProjectStatus.active,
        sequential: sequential,
        createdAt: DateTime(2026, 5, 1),
        updatedAt: DateTime(2026, 5, 1),
      ),
    );

    Future<void> completeFromEditor(WidgetTester tester) async {
      final container = ProviderContainer(overrides: env.overrides());
      addTearDown(container.dispose);
      final router = container.read(routerProvider);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
      router.go('/inbox');
      await tester.pumpAndSettle();
      unawaited(router.push('/item/a'));
      await tester.pumpAndSettle();
      final complete = find.text('Mark complete').hitTestable();
      await tester.scrollUntilVisible(
        complete,
        300,
        scrollable: find
            .descendant(
              of: find.byType(ItemEditScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(complete);
      await tester.pumpAndSettle();
    }

    testWidgets('names the next step of a sequential project', (tester) async {
      await seedProject(sequential: true);
      await items.upsert(
        anItem(
          id: 'a',
          title: 'Pick domain',
          status: ItemStatus.nextAction,
          projectId: 'p',
        ),
      );
      await items.upsert(
        anItem(
          id: 'b',
          title: 'Draft homepage',
          status: ItemStatus.nextAction,
          projectId: 'p',
        ).copyWith(projectSortOrder: 1),
      );
      await completeFromEditor(tester);

      expect((await items.getById('a'))!.status, ItemStatus.done);
      expect(find.text('Completed. Next up: Draft homepage'), findsOneWidget);
      expect(find.text('What’s next for Launch website?'), findsNothing);
      await tester.pump(const Duration(seconds: 6));
    });

    testWidgets('asks what is next after the last step; Undo reopens both', (
      tester,
    ) async {
      await seedProject(sequential: false);
      await items.upsert(
        anItem(
          id: 'a',
          title: 'Pick domain',
          status: ItemStatus.nextAction,
          projectId: 'p',
        ),
      );
      await completeFromEditor(tester);

      expect(find.byType(ItemEditScreen), findsNothing);
      expect(find.text('What’s next for Launch website?'), findsOneWidget);
      await tester.tap(find.text('Mark project complete'));
      await tester.pumpAndSettle();
      expect((await projects.getById('p'))!.status, ProjectStatus.done);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect((await items.getById('a'))!.status, ItemStatus.nextAction);
      expect((await projects.getById('p'))!.status, ProjectStatus.active);
      await tester.pump(const Duration(seconds: 6));
    });
  });
}
