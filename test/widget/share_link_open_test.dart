import 'package:cleartray/app/app_links.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/app/theme.dart';
import 'package:cleartray/domain/share/share_link.dart';
import 'package:cleartray/features/app_import/app_import_controller.dart';
import 'package:cleartray/features/app_import/app_import_source_screen.dart';
import 'package:cleartray/features/inbox/inbox_screen.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

/// A `cleartray://share#v1.…` link (ADR 0018) opens the shared list in the
/// import preview, at cold and warm start; nothing is written until the
/// user confirms.
void main() {
  late TestEnv env;

  setUp(() async {
    env = await TestEnv.create(
      now: DateTime(2026, 12, 4, 9),
      prefsValues: {'onboarding_complete_v1': true},
    );
  });
  tearDown(() => env.dispose());

  const shared = 'Plan the trip:\n\t- Book flights\n\t- Pack bags\n';
  Uri appLink(String text) => appShareLink(buildShareLink(text)!.fragment);

  Future<ProviderContainer> mountApp(
    WidgetTester tester, {
    Uri? initialLink,
  }) async {
    final container = ProviderContainer(overrides: env.overrides());
    addTearDown(container.dispose);
    final router = container.read(routerProvider);
    if (initialLink != null) openAppLink(container, initialLink);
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
    // A link's preview spins until Drift answers; settlePreview waits.
    initialLink == null ? await tester.pumpAndSettle() : await tester.pump();
    return container;
  }

  /// Drift answers outside the fake clock: let real time pass until the
  /// preview is ready.
  Future<void> settlePreview(
    WidgetTester tester,
    ProviderContainer container,
  ) async {
    for (var i = 0; i < 500; i++) {
      if (container.read(appImportControllerProvider).step ==
          AppImportStep.preview) {
        break;
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  Future<int> itemCount(WidgetTester tester) async =>
      (await tester.runAsync(() => env.db.select(env.db.items).get()))!
          .length;

  void expectPreview() {
    expect(find.byType(AppImportSourceScreen), findsOneWidget);
    expect(find.text('Review import'), findsOneWidget);
    expect(find.textContaining('Plan the trip'), findsWidgets);
  }

  testWidgets('a share link at warm start opens the import preview',
      (tester) async {
    final container = await mountApp(tester);
    final before = await itemCount(tester);

    openAppLink(container, appLink(shared));
    await settlePreview(tester, container);

    expectPreview();
    expect(await itemCount(tester), before, reason: 'preview writes nothing');

    // Closing the preview leaves a real page beneath.
    await tester.tap(find.tooltip('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Review import'), findsNothing);
  });

  testWidgets('a share link received before the first frame opens the preview',
      (tester) async {
    final container = await mountApp(tester, initialLink: appLink(shared));
    await settlePreview(tester, container);

    expectPreview();
  });

  testWidgets('the https page link is accepted too', (tester) async {
    final container = await mountApp(tester);

    openAppLink(container, buildShareLink(shared)!);
    await settlePreview(tester, container);

    expectPreview();
  });

  testWidgets('a broken share link opens the Inbox and says why',
      (tester) async {
    final container = await mountApp(tester);
    container.read(routerProvider).go('/do');
    await tester.pumpAndSettle();

    final fragment = buildShareLink(shared)!.fragment;
    openAppLink(
      container,
      appShareLink(fragment.substring(0, fragment.length - 6)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(InboxScreen), findsOneWidget);
    expect(
      find.text(
        'This shared list link is incomplete or needs a newer version of '
        'Trayzero.',
      ),
      findsOneWidget,
    );
    expect(find.byType(AppImportSourceScreen), findsNothing);
  });

  test('share links are not ordinary app links', () {
    expect(isShareLink(Uri.parse('cleartray://share#v1.abc')), isTrue);
    expect(isShareLink(Uri.parse('cleartray://today')), isFalse);
  });
}
