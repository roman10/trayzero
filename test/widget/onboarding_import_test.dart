import 'dart:io';

import 'package:cleartray/app/router.dart';
import 'package:cleartray/app/theme.dart';
import 'package:cleartray/features/app_import/app_import_controller.dart';
import 'package:cleartray/features/settings/settings_controller.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';
import '../support/import_flow.dart';

void main() {
  late TestEnv env;
  setUp(() async => env = await TestEnv.create());
  tearDown(() => env.dispose());

  Future<ProviderContainer> openImport(
    WidgetTester tester, {
    String fixture = 'mindwtr_export.csv',
  }) async {
    final bytes = File('test/fixtures/import/$fixture').readAsBytesSync();
    final container = env.container([
      pickImportFileProvider.overrideWithValue(
        () async => (name: fixture, bytes: bytes),
      ),
    ]);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (_, ref, _) => MaterialApp.router(
            theme: AppTheme.light(),
            routerConfig: ref.watch(routerProvider),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final entry = find.text('Import from another app');
    await tester.ensureVisible(entry);
    await tester.tap(entry);
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('back from a source and backup footer returns to welcome', (
    tester,
  ) async {
    final container = await openImport(tester);
    await openSource(tester, 'Mindwtr');
    await tester.pageBack();
    await tester.pumpAndSettle();
    final footer = find.text('Restore a Trayzero backup');
    await tester.scrollUntilVisible(footer, 250);
    await tester.tap(footer);
    await tester.pumpAndSettle();
    expect(find.text('Restore from backup folder'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('onboarding_import')), findsOneWidget);
    expect(container.read(onboardingCompleteProvider), isFalse);
  });

  for (final exit in ['Done', 'Back', 'Undo', 'Review']) {
    testWidgets('welcome import → $exit preserves the first-run state', (
      tester,
    ) async {
      final inspect = exit == 'Review';
      final container = await openImport(
        tester,
        fixture: inspect ? 'mindwtr_gtd.csv' : 'mindwtr_export.csv',
      );
      await openSource(tester, 'Mindwtr');
      Future<void> perform(String action) async {
        await tester.tap(find.text(action));
        await tester.pump();
        for (
          var i = 0;
          i < 100 && container.read(appImportControllerProvider).busy;
          i++
        ) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pump();
        }
        await tester.pumpAndSettle();
      }

      await perform('Choose file');
      await perform(inspect ? 'Import 4 tasks' : 'Import 3 tasks');
      if (inspect) {
        await tester.tap(find.text('Calendar (2)'));
        await tester.pumpAndSettle();
        expect(find.text('Replace filter'), findsOneWidget);
        expect(find.text('Water plants'), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('Undo import'), findsOneWidget);
      }
      expect(
        find.text(inspect ? '4 tasks added' : '3 tasks added'),
        findsOneWidget,
      );
      expect(container.read(onboardingCompleteProvider), isFalse);
      if (exit == 'Undo') await perform('Undo import');
      if (exit == 'Back') {
        await tester.pageBack();
      } else {
        await tester.tap(find.text('Done'));
      }
      await tester.pumpAndSettle();
      final kept = exit != 'Undo';
      expect(
        container
            .read(routerProvider)
            .routerDelegate
            .currentConfiguration
            .last
            .matchedLocation,
        inspect
            ? '/review'
            : kept
            ? '/inbox'
            : '/onboarding',
      );
      expect(container.read(onboardingCompleteProvider), kept);
      expect(env.prefs.getBool('onboarding_complete_v1') ?? false, kept);
      expect(
        await tester.runAsync(() => env.db.select(env.db.items).get()),
        hasLength(
          inspect
              ? 4
              : kept
              ? 3
              : 0,
        ),
      );
    });
  }
}
