import 'dart:async';

import 'package:cleartray/app/router.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/app/theme.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/core/haptic_feedback.dart';
import 'package:cleartray/data/repositories/review_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/features/common/complete_circle.dart';
import 'package:cleartray/features/common/item_card.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/harness.dart';

class FailingReviewRepository extends ReviewRepository {
  FailingReviewRepository(super.db);
  bool fail = true;
  bool failFinish = false;
  @override
  Future<void> saveStep(String id, WeeklyReviewStep step) async {
    if (fail) throw StateError('write failed');
    await super.saveStep(id, step);
  }

  @override
  Future<void> finishWeekly(String id, DateTime now) async {
    if (failFinish) throw StateError('write failed');
    await super.finishWeekly(id, now);
  }
}

class FailingItemRepository extends ItemRepository {
  FailingItemRepository(super.db, super.clock);
  bool fail = true;
  @override
  Future<void> upsert(Item item) async {
    if (fail) throw StateError('write failed');
    await super.upsert(item);
  }
}

class GatedItemRepository extends ItemRepository {
  GatedItemRepository(super.db, super.clock);
  final gate = Completer<void>();
  @override
  Future<void> upsert(Item item) async {
    await gate.future;
    await super.upsert(item);
  }
}

void main() {
  late TestEnv env;
  late ProviderContainer c;
  late GoRouter router;

  setUp(() async {
    env = await TestEnv.create(prefsValues: {'onboarding_complete_v1': true});
  });
  tearDown(() => env.dispose());

  Future<void> openReview(
    WidgetTester tester, {
    WeeklyReviewStep? step,
    List<Override> overrides = const [],
    Locale? locale,
    double textScale = 1,
  }) async {
    c = ProviderContainer(overrides: env.overrides(overrides));
    if (step != null) {
      final session = await c.read(startWeeklyReviewProvider).call();
      await c.read(saveWeeklyReviewStepProvider).call(session.id, step);
    }
    router = c.read(routerProvider);
    router.go('/review');
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      router.dispose();
      c.dispose();
      // Drain existing Item Edit saved-indicator and Drift cancellation timers.
      await tester.pump(const Duration(seconds: 3));
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp.router(
          theme: AppTheme.light(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.text(step == null ? 'Weekly review' : 'Resume weekly review'),
    );
    await tester.pumpAndSettle();
  }

  Future<void> next(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(FilledButton, 'Next'));
    await tester.pumpAndSettle();
  }

  Future<void> resize(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  testWidgets('a long step builds only the cards on screen', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await resize(tester, const Size(390, 844));
    c = env.container();
    for (var i = 0; i < 150; i++) {
      await c
          .read(itemRepositoryProvider)
          .upsert(
            anItem(
              id: 'a${i.toString().padLeft(3, '0')}',
              title: 'Action $i',
              status: ItemStatus.nextAction,
            ),
          );
    }
    await openReview(tester, step: WeeklyReviewStep.actions);
    expect(find.text('150 items'), findsOneWidget);
    final built = find.byType(ItemCard).evaluate().length;
    expect(built, greaterThan(0));
    expect(built, lessThan(40));
    // Scrolling to the end still reaches the last card.
    await tester.scrollUntilVisible(
      find.text('Action 149'),
      600,
      scrollable: find
          .descendant(
            of: find.byKey(const PageStorageKey(WeeklyReviewStep.actions)),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Action 149'), findsOneWidget);
  });

  testWidgets(
    'capture draft and session survive compact, roomy and short windows',
    (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      await resize(tester, const Size(390, 844));
      c = env.container();
      for (var i = 0; i < 25; i++) {
        await c
            .read(itemRepositoryProvider)
            .upsert(
              anItem(
                id: 'inbox$i',
                title: 'Inbox $i',
                status: ItemStatus.inbox,
              ),
            );
      }
      await openReview(tester);
      final field = tester.widget<TextField>(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'Unfinished thought');
      final original = (await c.read(reviewRepositoryProvider).all()).single;
      for (final size in [
        const Size(900, 1000),
        const Size(1200, 900),
        const Size(844, 390),
        const Size(320, 568),
        const Size(900, 1000),
      ]) {
        await resize(tester, size);
        expect(
          tester.widget<TextField>(find.byType(TextField)).controller,
          same(field.controller),
        );
        expect(find.text('Unfinished thought'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('review-step-capture')),
          size.height > 480 && size.width > 560 ? findsOneWidget : findsNothing,
        );
      }
      FocusManager.instance.primaryFocus?.unfocus();
      final captureScroll = tester.state<ScrollableState>(
        find
            .descendant(
              of: find.byKey(const PageStorageKey(WeeklyReviewStep.capture)),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      captureScroll.position.jumpTo(1200);
      await resize(tester, const Size(390, 844));
      await resize(tester, const Size(900, 1000));
      captureScroll.position.jumpTo(0);
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller,
        same(field.controller),
      );
      expect(find.text('Unfinished thought'), findsOneWidget);
      tester.view.viewInsets = const FakeViewPadding(bottom: 650);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('review-step-capture')), findsNothing);
      expect(find.text('Unfinished thought'), findsOneWidget);
      expect(tester.takeException(), isNull);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('review-step-waiting')));
      await tester.pumpAndSettle();
      final saved = (await c.read(reviewRepositoryProvider).all()).single;
      expect(saved.id, original.id);
      expect(saved.currentStep, WeeklyReviewStep.waiting);
      expect(saved.completedAt, isNull);
      await resize(tester, const Size(390, 844));
      expect(find.text('Step 4 of 7'), findsOneWidget);
    },
  );

  testWidgets(
    'review and editor retain scroll and drafts through resizing and return',
    (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await resize(tester, const Size(900, 1000));
      c = env.container();
      for (var i = 0; i < 40; i++) {
        await c
            .read(itemRepositoryProvider)
            .upsert(
              anItem(
                id: 'a$i',
                title: 'Action $i',
                status: ItemStatus.nextAction,
              ),
            );
      }
      await openReview(tester, step: WeeklyReviewStep.actions);
      final reviewScroll = tester.state<ScrollableState>(
        find
            .descendant(
              of: find.byKey(const PageStorageKey(WeeklyReviewStep.actions)),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      reviewScroll.position.jumpTo(450);
      await tester.pumpAndSettle();
      final offset = reviewScroll.position.pixels;
      await resize(tester, const Size(390, 844));
      expect(reviewScroll.position.pixels, offset);
      await resize(tester, const Size(900, 1000));
      expect(reviewScroll.position.pixels, offset);
      final item = find
          .descendant(
            of: find.byKey(const PageStorageKey(WeeklyReviewStep.actions)),
            matching: find.text('Action 5'),
          )
          .first;
      await tester.tap(item);
      await tester.pumpAndSettle();
      expect(find.tooltip('Resume weekly review'), findsOneWidget);
      expect(find.byType(BackButton), findsNothing);
      expect(find.byKey(const ValueKey('review-step-actions')), findsOneWidget);
      final editor = tester.state(find.byType(ItemEditScreen));
      final title = tester.widget<TextField>(find.byType(TextField).first);
      await tester.enterText(
        find.byType(TextField).first,
        'Edited during review',
      );
      final editorScroll = tester.state<ScrollableState>(
        find
            .descendant(
              of: find.byType(ItemEditScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      editorScroll.position.jumpTo(180);
      await tester.pumpAndSettle();
      final editorOffset = editorScroll.position.pixels;
      for (final size in [const Size(390, 844), const Size(900, 1000)]) {
        await resize(tester, size);
        expect(tester.state(find.byType(ItemEditScreen)), same(editor));
        expect(title.controller!.text, 'Edited during review');
        expect(editorScroll.position.pixels, editorOffset);
      }
      await tester.tap(find.tooltip('Resume weekly review'));
      await tester.pumpAndSettle();
      expect(find.byType(ItemEditScreen), findsNothing);
      expect(reviewScroll.position.pixels, offset);
      expect(find.text('Step 3 of 7'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      reviewScroll.position.jumpTo(0);
      await tester.pumpAndSettle();
      expect(find.text('Your place is saved when you leave.'), findsOneWidget);
      expect((await c.read(reviewRepositoryProvider).all()), hasLength(1));
      expect(
        (await c.read(itemRepositoryProvider).allActive()).where(
          (i) => i.title == 'Edited during review',
        ),
        hasLength(1),
      );
      await tester.pump(const Duration(seconds: 3));
    },
  );

  testWidgets('step rail navigation keeps the current step on a failed save', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await resize(tester, const Size(900, 1000));
    final repo = FailingReviewRepository(env.db);
    await openReview(
      tester,
      overrides: [reviewRepositoryProvider.overrideWithValue(repo)],
    );
    await tester.tap(find.byKey(const ValueKey('review-step-actions')));
    await tester.pumpAndSettle();
    expect((await repo.all()).single.currentStep, WeeklyReviewStep.capture);
    expect(
      tester
          .widget<ListTile>(find.byKey(const ValueKey('review-step-capture')))
          .selected,
      isTrue,
    );
    repo.fail = false;
    await tester.tap(find.byKey(const ValueKey('review-step-actions')));
    await tester.pumpAndSettle();
    expect((await repo.all()).single.currentStep, WeeklyReviewStep.actions);
    expect(
      tester
          .widget<ListTile>(find.byKey(const ValueKey('review-step-actions')))
          .selected,
      isTrue,
    );
  });

  testWidgets('return save failure retains editor and draft for retry', (
    tester,
  ) async {
    c = env.container();
    await c
        .read(itemRepositoryProvider)
        .upsert(
          anItem(id: 'a', title: 'Edit me', status: ItemStatus.nextAction),
        );
    final items = FailingItemRepository(env.db, env.clock);
    await openReview(
      tester,
      step: WeeklyReviewStep.actions,
      overrides: [itemRepositoryProvider.overrideWithValue(items)],
    );
    await tester.tap(find.text('Edit me'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Keep this draft');
    await tester.tap(find.tooltip('Resume weekly review'));
    await tester.pumpAndSettle();
    expect(find.byType(ItemEditScreen), findsOneWidget);
    expect(find.text('Keep this draft'), findsOneWidget);
    items.fail = false;
    await tester.tap(find.tooltip('Resume weekly review'));
    await tester.pumpAndSettle();
    expect(find.byType(ItemEditScreen), findsNothing);
    expect((await items.getById('a'))!.title, 'Keep this draft');
  });

  for (final config in const [
    (size: Size(320, 568), scale: 1.0),
    (size: Size(430, 932), scale: 1.0),
    (size: Size(844, 390), scale: 1.0),
    (size: Size(768, 1024), scale: 2.0),
    (size: Size(390, 844), scale: 3.0),
  ]) {
    testWidgets('guided flow fits ${config.size} at ${config.scale}x', (
      tester,
    ) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await resize(tester, config.size);
      await openReview(tester, textScale: config.scale);
      expect(find.byKey(const ValueKey('review-step-capture')), findsNothing);
      await tester.scrollUntilVisible(
        find.byType(TextField),
        200,
        scrollable: find
            .descendant(
              of: find.byKey(const PageStorageKey(WeeklyReviewStep.capture)),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.byType(TextField), findsOneWidget);
      expect(tester.takeException(), isNull);
      await next(tester);
      expect(find.text('Step 2 of 7'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'captures, processes Inbox, and edits live actions without leaving the review',
    (tester) async {
      await openReview(tester);
      expect(find.text('Step 1 of 7'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Call Sara');
      await tester.tap(find.text('Add to inbox'));
      await tester.pumpAndSettle();
      expect(find.text('Call Sara'), findsOneWidget);
      await next(tester);
      expect(find.text('Step 2 of 7'), findsOneWidget);
      await tester.tap(find.text('Process inbox'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('No — keep as reference'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Back'));
      await tester.pumpAndSettle();
      expect(find.text('Step 2 of 7'), findsOneWidget);
      expect(find.text('Call Sara'), findsNothing);
      expect(
        (await c.read(itemRepositoryProvider).allActive()).single.status,
        ItemStatus.reference,
      );

      await c
          .read(itemRepositoryProvider)
          .upsert(
            anItem(id: 'a', title: 'Draft plan', status: ItemStatus.nextAction),
          );
      await next(tester);
      expect(find.text('Draft plan'), findsOneWidget);
      await tester.tap(find.text('Draft plan'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Send plan');
      await tester.tap(find.tooltip('Resume weekly review'));
      await tester.pumpAndSettle();
      expect(find.text('Step 3 of 7'), findsOneWidget);
      expect(find.text('Send plan'), findsOneWidget);
      expect(
        (await c.read(itemRepositoryProvider).getById('a'))!.title,
        'Send plan',
      );
      await tester.pump(const Duration(seconds: 3));
    },
  );

  testWidgets(
    'leaving and reopening resumes the same session and finishes it once',
    (tester) async {
      await openReview(tester);
      await next(tester);
      await next(tester);
      final original = (await c.read(reviewRepositoryProvider).all()).single;
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Resume weekly review'), findsOneWidget);
      expect(
        (await c.read(reviewRepositoryProvider).all()).single.completedAt,
        isNull,
      );
      await tester.tap(find.text('Resume weekly review'));
      await tester.pumpAndSettle();
      expect(find.text('Step 3 of 7'), findsOneWidget);
      for (var i = 0; i < 4; i++) {
        await next(tester);
      }
      expect(find.text('Step 7 of 7'), findsOneWidget);
      await tester.tap(find.text('Finish review'));
      await tester.pumpAndSettle();
      final reviews = await c.read(reviewRepositoryProvider).all();
      expect(reviews, hasLength(1));
      expect(reviews.single.id, original.id);
      expect(reviews.single.completedAt, env.clock.now());
      expect(find.text('Step 7 of 7'), findsNothing);
      expect(find.text('Weekly review'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
    },
  );

  testWidgets(
    'the Calendar step looks back at last week before looking ahead',
    (tester) async {
      final items = ItemRepository(env.db, env.clock);
      Item done(String id, String title, DateTime due) => anItem(
        id: id,
        title: title,
        status: ItemStatus.done,
        previousStatus: ItemStatus.calendar,
        dueAt: due,
        completedAt: due.add(const Duration(hours: 1)),
      );
      // The clock is Thu 14 May 2026, 09:00.
      await items.upsert(
        done('dentist', 'Dentist checkup', DateTime(2026, 5, 12, 10)),
      );
      await items.upsert(done('old', 'Old visit', DateTime(2026, 5, 1, 10)));
      await items.upsert(
        anItem(
          id: 'done-action',
          title: 'Filed taxes',
          status: ItemStatus.done,
          previousStatus: ItemStatus.nextAction,
          dueAt: DateTime(2026, 5, 13, 10),
          completedAt: DateTime(2026, 5, 13, 11),
        ),
      );
      await items.upsert(
        anItem(
          id: 'offsite',
          title: 'Team offsite',
          status: ItemStatus.calendar,
          dueAt: DateTime(2026, 5, 20, 9),
        ),
      );

      await openReview(tester, step: WeeklyReviewStep.calendar);

      expect(find.text('Look back and ahead'), findsWidgets);
      final lookBack = find.text('Last 7 days: anything to follow up?');
      final ahead = find.text('Open and coming up');
      expect(lookBack, findsOneWidget);
      expect(ahead, findsOneWidget);
      expect(find.text('Dentist checkup'), findsOneWidget);
      expect(find.text('Old visit'), findsNothing);
      expect(find.text('Filed taxes'), findsNothing);
      expect(find.text('Team offsite'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Dentist checkup')).dy,
        lessThan(tester.getTopLeft(ahead).dy),
      );
      expect(
        tester.getTopLeft(find.text('Team offsite')).dy,
        greaterThan(tester.getTopLeft(ahead).dy),
      );
    },
  );

  testWidgets('the Calendar step hides an empty look back', (tester) async {
    await openReview(tester, step: WeeklyReviewStep.calendar);
    expect(find.text('Last 7 days: anything to follow up?'), findsNothing);
    expect(find.text('Open and coming up'), findsOneWidget);
  });

  testWidgets('Start over is confirmed, then opens a fresh session', (
    tester,
  ) async {
    await openReview(tester, step: WeeklyReviewStep.someday);
    final original = (await c.read(reviewRepositoryProvider).all()).single;
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Resume weekly review'), findsOneWidget);

    await tester.tap(find.text('Start over'));
    await tester.pumpAndSettle();
    expect(find.text('Start the weekly review over?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(
      (await c.read(reviewRepositoryProvider).all()).single.id,
      original.id,
    );
    expect(find.text('Resume weekly review'), findsOneWidget);

    await tester.tap(find.text('Start over'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Start over').last);
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 7'), findsOneWidget);
    final rows = await c.read(reviewRepositoryProvider).all();
    expect(rows.single.id, isNot(original.id));
    expect(rows.single.currentStep, WeeklyReviewStep.capture);
  });

  testWidgets('a session from over a week ago offers a fresh review', (
    tester,
  ) async {
    await ReviewRepository(env.db).insert(
      ReviewLog(
        id: 'stale',
        type: ReviewType.weekly,
        startedAt: env.clock.now().subtract(const Duration(days: 8)),
        currentStep: WeeklyReviewStep.projects,
      ),
    );
    // openReview taps the plain "Weekly review" card when no step is given.
    await openReview(tester);
    expect(find.text('Step 1 of 7'), findsOneWidget);
    final rows = await c.read(reviewRepositoryProvider).all();
    expect(rows.single.id, isNot('stale'));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Resume weekly review'), findsOneWidget);
    expect(find.text('Start over'), findsOneWidget);
  });

  testWidgets('capture prevents navigation until the write finishes', (
    tester,
  ) async {
    final items = GatedItemRepository(env.db, env.clock);
    await openReview(
      tester,
      overrides: [itemRepositoryProvider.overrideWithValue(items)],
    );
    await tester.enterText(find.byType(TextField), 'Call Sara');
    await tester.tap(find.text('Add to inbox'));
    await tester.pump();
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Next'))
          .onPressed,
      isNull,
    );
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 7'), findsOneWidget);
    items.gate.complete();
    await tester.pumpAndSettle();
    expect((await items.allActive()).single.title, 'Call Sara');
    await next(tester);
    expect(find.text('Step 2 of 7'), findsOneWidget);
  });

  testWidgets(
    'repairs stalled Projects while waiting work counts as movement',
    (tester) async {
      c = env.container();
      final repo = c.read(projectRepositoryProvider);
      for (final title in ['Launch', 'Pause', 'Finished', 'Awaiting']) {
        await repo.upsert(
          Project(
            id: title,
            title: title,
            status: ProjectStatus.active,
            createdAt: env.clock.now(),
            updatedAt: env.clock.now(),
          ),
        );
      }
      await c
          .read(itemRepositoryProvider)
          .upsert(
            anItem(id: 'w', projectId: 'Awaiting', status: ItemStatus.waiting),
          );
      await openReview(tester, step: WeeklyReviewStep.projects);
      expect(find.text('No next action defined'), findsNWidgets(3));
      expect(
        find.text('Waiting or scheduled work is moving this project forward.'),
        findsOneWidget,
      );
      Finder card(String title) =>
          find.ancestor(of: find.text(title), matching: find.byType(Card));
      await tester.ensureVisible(
        find.descendant(
          of: card('Launch'),
          matching: find.text('Add next action'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: card('Launch'),
          matching: find.text('Add next action'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Email Sara');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await tester.pumpAndSettle();
      final added = (await c.read(itemRepositoryProvider).allActive())
          .singleWhere((i) => i.projectId == 'Launch');
      expect(added.status, ItemStatus.nextAction);
      expect(added.title, 'Email Sara');
      await tester.pumpAndSettle();
      expect(find.text('No next action defined'), findsNWidgets(2));
      await tester.ensureVisible(
        find.descendant(of: card('Pause'), matching: find.text('On hold')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: card('Pause'), matching: find.text('On hold')),
      );
      await tester.pumpAndSettle();
      expect((await repo.getById('Pause'))!.status, ProjectStatus.onHold);
      // It leaves the list, so it offers Undo.
      expect(find.text('Pause'), findsNothing);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect((await repo.getById('Pause'))!.status, ProjectStatus.active);
      expect(find.text('Pause'), findsOneWidget);
      await repo.changeStatus('Pause', ProjectStatus.onHold, env.clock.now());
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.descendant(of: card('Finished'), matching: find.text('Done')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: card('Finished'), matching: find.text('Done')),
      );
      await tester.pumpAndSettle();
      expect((await repo.getById('Finished'))!.status, ProjectStatus.done);
      expect(find.text('Finished'), findsNothing);
      expect(find.text('No next action defined'), findsNothing);
      // Closing a project offers Undo, which reopens it.
      expect(find.text('Completed'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect((await repo.getById('Finished'))!.status, ProjectStatus.active);
      await tester.pump(const Duration(seconds: 6));
    },
  );

  Future<void> seedPaused() async {
    c = env.container();
    final now = env.clock.now();
    for (final (id, status) in [
      ('Launch', ProjectStatus.active),
      ('Kitchen', ProjectStatus.onHold),
      ('Sail', ProjectStatus.someday),
    ]) {
      await c
          .read(projectRepositoryProvider)
          .upsert(
            Project(
              id: id,
              title: id,
              status: status,
              createdAt: now,
              updatedAt: now,
            ),
          );
      await c
          .read(itemRepositoryProvider)
          .upsert(
            anItem(
              id: 'a-$id',
              title: '$id action',
              projectId: id,
              status: ItemStatus.nextAction,
            ),
          );
    }
    c.dispose();
  }

  testWidgets('paused projects wait for the Someday step (issue 25)', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1200);
    addTearDown(tester.view.reset);
    await seedPaused();
    await openReview(tester, step: WeeklyReviewStep.actions);
    expect(find.text('Launch action'), findsOneWidget);
    expect(find.text('Kitchen action'), findsNothing);
    expect(find.text('Sail action'), findsNothing);
    await next(tester);
    await next(tester);
    expect(find.text('Reviewed 0 of 1'), findsOneWidget);
    expect(find.text('Kitchen'), findsNothing);
    await next(tester);
    await next(tester);
    // No Someday items, but the step is not empty.
    expect(find.text('Nothing to review here.'), findsNothing);
    expect(find.text('Projects · Someday / Maybe'), findsOneWidget);
    expect(find.text('Projects · On hold'), findsOneWidget);
    expect(find.text('1 open action'), findsNWidgets(2));
    expect(find.text('Launch'), findsNothing);

    final repo = c.read(projectRepositoryProvider);
    final kitchen = find.byKey(const ValueKey('review-paused-Kitchen'));
    await tester.tap(
      find.descendant(of: kitchen, matching: find.text('Make active')),
    );
    await tester.pumpAndSettle();
    expect((await repo.getById('Kitchen'))!.status, ProjectStatus.active);
    expect(kitchen, findsNothing);
    expect(find.text('Projects · On hold'), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await repo.getById('Kitchen'))!.status, ProjectStatus.onHold);
    expect(kitchen, findsOneWidget);
    await tester.tap(
      find.descendant(of: kitchen, matching: find.text('Open project')),
    );
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/project/Kitchen');
  });

  testWidgets('paused projects fit a narrow phone at large text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 1600);
    addTearDown(tester.view.reset);
    await seedPaused();
    await openReview(
      tester,
      step: WeeklyReviewStep.someday,
      textScale: 2,
    );
    expect(find.text('Make active'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('review actions identify the Area of same-named projects', (
    tester,
  ) async {
    final seed = env.container();
    for (final name in ['Home', 'School']) {
      await seed
          .read(areaRepositoryProvider)
          .upsert(Area(id: name, name: name));
      await seed
          .read(projectRepositoryProvider)
          .upsert(
            Project(
              id: name,
              title: 'Renovation',
              areaId: name,
              status: ProjectStatus.active,
              createdAt: env.clock.now(),
              updatedAt: env.clock.now(),
            ),
          );
    }
    await openReview(tester, step: WeeklyReviewStep.projects);
    for (final name in ['Home', 'School']) {
      final title = 'Renovation · $name';
      await tester.ensureVisible(find.text(title));
      await tester.ensureVisible(
        find.descendant(
          of: find.ancestor(of: find.text(title), matching: find.byType(Card)),
          matching: find.text('Done'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Done · $title'), findsOneWidget);
      expect(find.bySemanticsLabel('On hold · $title'), findsOneWidget);
    }
  });

  testWidgets('projects can be marked reviewed; quiet ones are flagged', (
    tester,
  ) async {
    c = env.container();
    final repo = c.read(projectRepositoryProvider);
    await repo.upsert(
      Project(
        id: 'quiet',
        title: 'Quiet',
        status: ProjectStatus.active,
        createdAt: env.clock.now().subtract(const Duration(days: 30)),
        updatedAt: env.clock.now().subtract(const Duration(days: 30)),
      ),
    );
    await c
        .read(itemRepositoryProvider)
        .upsert(
          anItem(
            id: 'q1',
            projectId: 'quiet',
            status: ItemStatus.nextAction,
          ).copyWith(
            updatedAt: env.clock.now().subtract(const Duration(days: 20)),
          ),
        );
    await openReview(tester, step: WeeklyReviewStep.projects);
    expect(find.text('No activity in 14+ days'), findsOneWidget);
    expect(find.text('Not reviewed yet'), findsOneWidget);
    expect(find.text('Reviewed 0 of 1'), findsOneWidget);

    await tester.ensureVisible(find.text('Mark reviewed'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark reviewed'));
    await tester.pumpAndSettle();
    expect(find.text('Reviewed 1 of 1'), findsOneWidget);
    expect(find.text('Reviewed'), findsOneWidget);
    expect(find.text('Mark reviewed'), findsNothing);
    expect((await repo.getById('quiet'))!.lastReviewedAt, env.clock.now());
  });

  testWidgets('failed progress save stays on its step and can be retried', (
    tester,
  ) async {
    final repo = FailingReviewRepository(env.db);
    await openReview(
      tester,
      overrides: [reviewRepositoryProvider.overrideWithValue(repo)],
    );
    await next(tester);
    expect(find.text('Step 1 of 7'), findsOneWidget);
    expect(
      find.text('Could not save your progress. Please try again.'),
      findsOneWidget,
    );
    expect((await repo.all()).single.currentStep, WeeklyReviewStep.capture);
    repo.fail = false;
    await next(tester);
    expect(find.text('Step 2 of 7'), findsOneWidget);
  });

  testWidgets('failed Finish leaves the session incomplete and allows retry', (
    tester,
  ) async {
    final cues = <HapticCue>[];
    final repo = FailingReviewRepository(env.db)
      ..fail = false
      ..failFinish = true;
    await openReview(
      tester,
      step: WeeklyReviewStep.someday,
      overrides: [
        reviewRepositoryProvider.overrideWithValue(repo),
        playHapticCueProvider.overrideWithValue((cue) async => cues.add(cue)),
      ],
    );
    await tester.tap(find.text('Finish review'));
    await tester.pumpAndSettle();
    expect(find.text('Step 7 of 7'), findsOneWidget);
    expect((await repo.all()).single.completedAt, isNull);
    expect(cues, isEmpty);
    repo.failFinish = false;
    await tester.tap(find.text('Finish review'));
    await tester.pumpAndSettle();
    expect((await repo.all()).single.completedAt, env.clock.now());
    expect(cues, [HapticCue.reviewFinished]);
    expect(find.text('Weekly review'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets(
    'next-action write failure retains the draft in its dialog for retry',
    (tester) async {
      c = env.container();
      await c
          .read(projectRepositoryProvider)
          .upsert(
            Project(
              id: 'p',
              title: 'Launch',
              status: ProjectStatus.active,
              createdAt: env.clock.now(),
              updatedAt: env.clock.now(),
            ),
          );
      final items = FailingItemRepository(env.db, env.clock);
      await openReview(
        tester,
        step: WeeklyReviewStep.projects,
        overrides: [itemRepositoryProvider.overrideWithValue(items)],
      );
      await tester.tap(find.text('Add next action'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Email Sara');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Email Sara'), findsOneWidget);
      expect(
        find.text('Could not save this change. Please try again.'),
        findsOneWidget,
      );
      expect(await items.allActive(), isEmpty);
      items.fail = false;
      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await tester.pumpAndSettle();
      expect((await items.allActive()).single.title, 'Email Sara');
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('No next action defined'), findsNothing);
    },
  );

  testWidgets('weekly task actions distinguish inherited and assigned Areas', (
    tester,
  ) async {
    final seed = env.container();
    for (final name in ['Home', 'School']) {
      await seed
          .read(areaRepositoryProvider)
          .upsert(Area(id: name, name: name));
    }
    await seed
        .read(projectRepositoryProvider)
        .upsert(
          Project(
            id: 'fair',
            title: 'School fair',
            areaId: 'School',
            status: ProjectStatus.active,
            createdAt: env.clock.now(),
            updatedAt: env.clock.now(),
          ),
        );
    final items = seed.read(itemRepositoryProvider);
    for (final status in [ItemStatus.nextAction, ItemStatus.waiting]) {
      for (final area in [null, 'Home']) {
        await items.upsert(
          anItem(
            id: '${status.name}-$area',
            title: 'Confirm quote',
            projectId: 'fair',
            status: status,
          ).copyWith(areaId: area),
        );
      }
    }
    await openReview(tester, step: WeeklyReviewStep.actions);
    void expectAreaActions() {
      for (final area in ['School', 'Home']) {
        expect(
          find.bySemanticsLabel('Mark Confirm quote · $area done'),
          findsOneWidget,
        );
      }
    }

    expectAreaActions();
    await next(tester);
    expectAreaActions();
  });

  testWidgets('completion Undo still works after leaving the review', (
    tester,
  ) async {
    c = env.container();
    await c
        .read(itemRepositoryProvider)
        .upsert(
          anItem(id: 'a', title: 'Send plan', status: ItemStatus.nextAction),
        );
    await openReview(tester, step: WeeklyReviewStep.actions);
    await tester.tap(find.byType(CompleteCircle));
    await tester.pumpAndSettle();
    expect(
      (await c.read(itemRepositoryProvider).getById('a'))!.status,
      ItemStatus.done,
    );
    router.pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(
      (await c.read(itemRepositoryProvider).getById('a'))!.status,
      ItemStatus.nextAction,
    );
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('loading failures are shown rather than an empty review list', (
    tester,
  ) async {
    await openReview(
      tester,
      step: WeeklyReviewStep.waiting,
      overrides: [
        reviewItemsProvider.overrideWith(
          (_) => Stream.error(StateError('read failed')),
        ),
      ],
    );
    expect(find.text("Couldn't load this"), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Nothing to review here.'), findsNothing);
  });

  testWidgets(
    'German project actions and footer fit a small screen with large text',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      c = env.container();
      await c
          .read(projectRepositoryProvider)
          .upsert(
            Project(
              id: 'p',
              title: 'A long project title for the review',
              status: ProjectStatus.active,
              createdAt: env.clock.now(),
              updatedAt: env.clock.now(),
            ),
          );
      // English entry point, then change locale after opening to exercise layout.
      await openReview(tester, step: WeeklyReviewStep.projects, textScale: 2);
      expect(tester.takeException(), isNull);
      router.pop();
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp.router(
            theme: AppTheme.dark(),
            locale: const Locale('de'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2)),
              child: child!,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      unawaited(router.push('/review/weekly'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a next action added to a stalled project gets its default '
      'context', (tester) async {
    final seed = env.container();
    await seed
        .read(contextRepositoryProvider)
        .upsert(
          const GtdContext(id: 'desk', name: '@desk', icon: 'x', color: 1),
        );
    await seed
        .read(projectRepositoryProvider)
        .upsert(
          Project(
            id: 'p',
            title: 'Launch',
            status: ProjectStatus.active,
            defaultContextId: 'desk',
            createdAt: env.clock.now(),
            updatedAt: env.clock.now(),
          ),
        );
    await openReview(tester, step: WeeklyReviewStep.projects);
    await tester.tap(find.text('Add next action'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(InputChip, '@desk'), findsOneWidget);
    expect(find.text('Add & continue'), findsNothing);
    await tester.enterText(find.byType(TextField), 'Email Sara');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    final added = (await c.read(itemRepositoryProvider).allActive()).single;
    expect((added.title, added.contextId), ('Email Sara', 'desk'));
  });
}
