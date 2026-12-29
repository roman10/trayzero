import 'dart:async';

import 'package:cleartray/app/router.dart';
import 'package:cleartray/app/theme.dart';
import 'package:cleartray/application/providers.dart'
    show itemRepositoryProvider, referenceSectionRepositoryProvider;
import 'package:cleartray/data/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/empty_state.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/features/projects/projects_screen.dart';
import 'package:cleartray/features/review/reference_library.dart';
import 'package:cleartray/features/settings/settings_controller.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  for (final width in [390.0, 1100.0]) {
    testWidgets('third tab switches and restores at width $width', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(Size(width, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final env = await TestEnv.create(
        prefsValues: {'onboarding_complete_v1': true},
      );
      addTearDown(env.dispose);
      final container = env.container();
      await container.read(referenceSectionRepositoryProvider).create('Songs');
      final router = container.read(routerProvider);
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
      final nav = find.byType(width < 500 ? NavigationBar : NavigationRail);
      Finder tab(String name) =>
          find.descendant(of: nav, matching: find.text(name));
      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      Future<void> choose(String name) async {
        await tap(find.text('Third tab'));
        await tap(find.widgetWithText(RadioListTile<bool>, name));
      }

      expect(tab('Projects'), findsOneWidget);
      await tap(tab('More'));
      await choose('Reference');
      expect(tab('Projects'), findsNothing);
      expect(tab('Reference'), findsOneWidget);
      expect(env.container().read(referenceTabEnabledProvider), isTrue);
      await tap(tab('Reference'));
      expect(find.byType(ReferenceLibrary), findsOneWidget);
      await tap(find.text('Songs'));
      expect(find.text('Songs'), findsOneWidget);
      expect(nav, findsOneWidget, reason: 'section list keeps the nav');
      expect(tab('Reference'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('All references'), findsOneWidget);
      expect(tab('Reference'), findsOneWidget);
      await tap(tab('More'));
      await tap(find.widgetWithText(ListTile, 'Projects'));
      expect(find.byType(ProjectsScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await choose('Projects');
      expect(tab('Reference'), findsNothing);
      expect(env.container().read(referenceTabEnabledProvider), isFalse);
      await tap(tab('Projects'));
      expect(find.byType(ProjectsScreen), findsOneWidget);
    });
  }

  for (final width in [390.0, 1100.0]) {
    testWidgets('opening a reference item keeps the tab at width $width', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(Size(width, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final env = await TestEnv.create(
        prefsValues: {
          'onboarding_complete_v1': true,
          'reference_tab_enabled_v1': true,
        },
      );
      addTearDown(env.dispose);
      final container = env.container();
      final sections = container.read(referenceSectionRepositoryProvider);
      final songs = await sections.create('Songs');
      await container
          .read(itemRepositoryProvider)
          .upsert(
            anItem(id: 'r', title: 'Teardrop', status: ItemStatus.reference),
          );
      await sections.file('r', songs);
      final router = container.read(routerProvider);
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
      router.go('/reference');
      await tester.pumpAndSettle();
      final nav = find.byType(width < 500 ? NavigationBar : NavigationRail);
      await tester.tap(find.text('Songs'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Teardrop'));
      await tester.pumpAndSettle();
      expect(find.byType(ItemEditScreen), findsOneWidget);
      if (width > 500) {
        // The wide workspace keeps the section list and the nav beside it.
        expect(nav, findsOneWidget);
        expect(find.byType(ReferenceLibrary), findsOneWidget);
        expect(find.text('Teardrop'), findsWidgets);
      } else {
        expect(nav, findsNothing);
      }
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(ItemEditScreen), findsNothing);
      expect(nav, findsOneWidget);
      expect(find.text('Teardrop'), findsOneWidget);
    });
  }

  testWidgets('Review browse still opens the library without the tab', (
    tester,
  ) async {
    final env = await TestEnv.create(
      prefsValues: {'onboarding_complete_v1': true},
    );
    addTearDown(env.dispose);
    final container = env.container();
    await container.read(referenceSectionRepositoryProvider).create('Songs');
    final router = container.read(routerProvider);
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
    router.go('/review');
    await tester.pumpAndSettle();
    unawaited(router.push('/review/reference'));
    await tester.pumpAndSettle();
    expect(find.byType(ReferenceLibrary), findsOneWidget);
    await tester.tap(find.text('Songs'));
    await tester.pumpAndSettle();
    expect(find.byType(ReferenceLibrary), findsOneWidget);
    expect(router.state.uri.path, '/review/reference/list');
  });

  testWidgets('an empty library explains how items arrive', (tester) async {
    final env = await TestEnv.create(
      prefsValues: {'onboarding_complete_v1': true},
    );
    addTearDown(env.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: env.container(),
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ReferenceLibrary(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.text('No reference items yet'), findsOneWidget);
    expect(find.textContaining('Clarify an Inbox item'), findsOneWidget);
  });

  testWidgets('Review browse switches to the Reference tab when it is on', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 3000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final env = await TestEnv.create(
      prefsValues: {
        'onboarding_complete_v1': true,
        'reference_tab_enabled_v1': true,
      },
    );
    addTearDown(env.dispose);
    final container = env.container();
    final router = container.read(routerProvider);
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
    router.go('/review');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ExpansionTile, 'Reference'));
    await tester.pumpAndSettle();
    final browse = find.text('Browse all');
    await tester.ensureVisible(browse);
    await tester.tap(browse);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/reference');
    expect(find.byType(ReferenceLibrary), findsOneWidget);
  });
}
