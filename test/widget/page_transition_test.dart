import 'package:cleartray/app/router.dart';
import 'package:cleartray/app/theme.dart';
import 'package:cleartray/domain/import/shared_project_text.dart';
import 'package:cleartray/features/app_import/shared_import_screen.dart';
import 'package:cleartray/features/review/reference_library.dart';
import 'package:cleartray/features/review/review_list_screen.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

/// Routes with a `builder` leave their page to go_router, which picks one by
/// the type of app above it. When it does not know that type, the page opens
/// with no transition and nothing else fails.
void main() {
  const text = 'Groceries:\n  - Milk\n  - Eggs\n';
  const SharedProjectImport shared = (original: text, text: text);

  late TestEnv env;
  setUp(
    () async => env = await TestEnv.create(
      prefsValues: {'onboarding_complete_v1': true},
    ),
  );
  tearDown(() => env.dispose());

  for (final (from, to, extra, screen) in [
    ('/inbox', '/import/shared', shared, SharedImportScreen),
    ('/reference', '/reference/list', null, ReferenceLibrary),
    ('/review', '/review/someday', null, ReviewListScreen),
  ]) {
    testWidgets(
      '$to opens with a transition',
      (tester) async {
        final container = env.container();
        final router = container.read(routerProvider);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              theme: AppTheme.light(),
              routerConfig: router,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        );
        router.go(from);
        await tester.pumpAndSettle();

        router.go(to, extra: extra);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        // Last: the page below may be of the same type.
        final opening = ModalRoute.of(
          tester.element(find.byType(screen, skipOffstage: false).last),
        )!;
        final progress = opening.animation!.value;

        // The import screen shows progress while it reads the shared text,
        // which takes real time.
        for (var i = 0; i < 100 && tester.hasRunningAnimations; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.pumpAndSettle();
        expect(opening.isCurrent, isTrue);
        expect(progress, inExclusiveRange(0, 1));
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
      }),
    );
  }
}
