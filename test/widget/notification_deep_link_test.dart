import 'dart:async';

import 'package:cleartray/app/app_links.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/app/theme.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/inbox/inbox_screen.dart';
import 'package:cleartray/features/review/weekly_review_screen.dart';
import 'package:cleartray/features/review/review_screen.dart';
import 'package:cleartray/features/shell/app_shell.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

/// Notification and widget links leave a real tab beneath the destination.
/// Widget links can reach the router before the first app frame.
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

  Future<ProviderContainer> mountApp(
    WidgetTester tester, {
    String? initialWidgetLink,
  }) async {
    final container = ProviderContainer(overrides: env.overrides());
    addTearDown(container.dispose);
    final router = container.read(routerProvider);
    if (initialWidgetLink != null) {
      openAppLink(container, Uri.parse(initialWidgetLink));
    }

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
    return container;
  }

  Future<void> bootFromColdNotification(
    WidgetTester tester,
    String location,
  ) async {
    final container = await mountApp(tester);
    unawaited(openDeepLink(container.read(routerProvider), location));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'saving from a widget link received before the first frame reveals Inbox',
    (tester) async {
      await mountApp(tester, initialWidgetLink: 'cleartray://capture');

      expect(find.byType(InboxScreen), findsOneWidget);
      expect(find.text('Brain dump'), findsOneWidget);
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText).first)
            .focusNode
            .hasFocus,
        isTrue,
      );
      await tester.enterText(find.byType(TextField).first, 'Book a checkup');
      await tester.pump();
      await tester.tap(find.text('Add to inbox'));
      await tester.pumpAndSettle();

      expect(find.text('Brain dump'), findsNothing);
      expect(find.text('Book a checkup'), findsOneWidget);
      expect(find.text('1 item added to inbox'), findsOneWidget);
      final saved = (await items.allActive()).single;
      expect(saved.title, 'Book a checkup');
      expect(saved.status, ItemStatus.inbox);
    },
  );

  testWidgets(
    'completing an item opened from a cold-launch notification returns '
    'to the Inbox, not a black screen',
    (tester) async {
      await items.upsert(
        anItem(
          id: 'a',
          title: 'Pay rent',
          status: ItemStatus.inbox,
          dueAt: DateTime(2026, 5, 20, 9),
        ),
      );

      await bootFromColdNotification(tester, '/item/a');

      // The detail screen is up, with the Inbox tab anchored beneath it.
      // The anchored shell sits behind an opaque fullscreen route, so it is
      // offstage here — skipOffstage:false asserts the anchor exists, not that
      // it is currently painted (it is back onstage once the screen is left).
      expect(find.text('Edit'), findsOneWidget);
      expect(
        find.byType(AppShell, skipOffstage: false),
        findsOneWidget,
        reason: 'a shell tab must be anchored beneath the detail route',
      );

      await tester.scrollUntilVisible(
        find.text('Mark complete'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Mark complete'));
      await tester.pumpAndSettle();

      final saved = await items.getById('a');
      expect(saved!.status, ItemStatus.done);
      expect(
        find.text('Edit'),
        findsNothing,
        reason: 'the detail screen must be left after completing',
      );
      expect(
        find.byType(AppShell),
        findsOneWidget,
        reason: 'completing must land on a real tab, not a black screen',
      );
    },
  );

  testWidgets(
    'the plain back gesture from a cold-launch notification item does '
    'not black-screen',
    (tester) async {
      await items.upsert(anItem(id: 'a', title: 'Pay rent'));

      await bootFromColdNotification(tester, '/item/a');
      expect(find.text('Edit'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('Edit'), findsNothing);
      expect(
        find.byType(AppShell),
        findsOneWidget,
        reason: 'back from a deep-linked item must reveal a real tab',
      );
    },
  );

  testWidgets(
    'canceling a widget capture opened from another tab reveals Inbox',
    (tester) async {
      final container = await mountApp(tester);
      container.read(routerProvider).go('/do');
      await tester.pumpAndSettle();
      openAppLink(container, Uri.parse('cleartray://capture'));
      await tester.pumpAndSettle();

      expect(find.byType(InboxScreen), findsOneWidget);
      expect(find.text('Brain dump'), findsOneWidget);

      await tester.tap(find.tooltip('Cancel'));
      await tester.pumpAndSettle();

      expect(find.text('Brain dump'), findsNothing);
      expect(find.byType(InboxScreen), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    },
  );

  testWidgets(
    'continued capture from a home-widget tap keeps saved items and returns '
    'to the Inbox when done',
    (tester) async {
      await mountApp(tester, initialWidgetLink: 'cleartray://capture');

      await tester.enterText(find.byType(TextField).first, 'Book a checkup');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Add & continue'));
      await tester.tap(find.text('Add & continue'));
      await tester.pumpAndSettle();

      expect(find.text('Brain dump'), findsOneWidget);
      expect(find.text('1 item added to inbox'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        isEmpty,
      );

      await tester.enterText(find.byType(TextField).first, 'Unsaved draft');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.tooltip('Done'));
      await tester.tap(find.tooltip('Done'));
      await tester.pumpAndSettle();
      // Unsaved text asks before it is thrown away.
      expect(find.text('Discard this capture?'), findsOneWidget);
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();

      final saved = await items.allActive();
      expect(saved, hasLength(1));
      expect(saved.single.title, 'Book a checkup');
      expect(saved.single.status, ItemStatus.inbox);
      expect(find.text('Brain dump'), findsNothing);
      expect(find.byType(AppShell), findsOneWidget);
      expect(find.text('Book a checkup'), findsOneWidget);
      expect(tester.takeException(), null);
    },
  );

  testWidgets(
    'the Start review action opens the wizard and Back lands on Review '
    '(cold start)',
    (tester) async {
      await bootFromColdNotification(tester, '/review/weekly');

      expect(find.byType(WeeklyReviewScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(WeeklyReviewScreen), findsNothing);
      expect(find.byType(AppShell), findsOneWidget);
      expect(find.byType(ReviewScreen), findsOneWidget);
    },
  );

  testWidgets(
    'the Start review action from another tab, or with the wizard already '
    'open, shows one wizard and Back lands on Review',
    (tester) async {
      final container = await mountApp(tester);
      final router = container.read(routerProvider);
      router.go('/do');
      await tester.pumpAndSettle();

      unawaited(openDeepLink(router, '/review/weekly'));
      await tester.pumpAndSettle();
      expect(find.byType(WeeklyReviewScreen), findsOneWidget);

      unawaited(openDeepLink(router, '/review/weekly'));
      await tester.pumpAndSettle();
      expect(find.byType(WeeklyReviewScreen), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(WeeklyReviewScreen), findsNothing);
      expect(find.byType(ReviewScreen), findsOneWidget);
    },
  );
}
