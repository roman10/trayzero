import 'dart:async';

import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/features/process/clarify_one_screen.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';
import '../support/real_fonts.dart';

/// One-screen Clarify's not-actionable buttons: a label never wraps inside
/// its button; whole buttons move to the next row instead. Needs real glyph
/// widths (see `loadRealFonts`), so it has a test process to itself.
void main() {
  const mac = TargetPlatformVariant({TargetPlatform.macOS});
  setUpAll(() async {
    if (!await loadRealFonts()) {
      fail('The Flutter SDK fonts were not found (FLUTTER_ROOT).');
    }
  });

  Future<void> boot(
    WidgetTester tester, {
    required Size size,
    required double scale,
    required String locale,
  }) async {
    ReceiveSharingIntent.setMockValues(
      initialMedia: [],
      mediaStream: const Stream.empty(),
    );
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final env = await TestEnv.create(
      now: DateTime(2026, 5, 14, 9),
      prefsValues: {'onboarding_complete_v1': true, 'app_locale': locale},
    );
    addTearDown(env.dispose);
    await ItemRepository(env.db, env.clock).upsert(
      anItem(id: 'a', title: 'Alpha', createdAt: DateTime(2026, 5, 14, 8)),
    );
    final container = env.container();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TrayzeroApp(),
      ),
    );
    await tester.pumpAndSettle();
    container.read(routerProvider).go('/inbox');
    await tester.pumpAndSettle();
    unawaited(container.read(routerProvider).push('/process'));
    await tester.pumpAndSettle();
  }

  for (final locale in ['en', 'de', 'ru']) {
    // 1280 beside the sidebar; at 1.3x, about the narrowest window with the
    // queue beside the outcomes.
    for (final (scale, width) in [(1.0, 1280.0), (1.3, 1440.0)]) {
      testWidgets('each label stays on one line, whole, in order '
          '($locale, ${scale}x, $width)', (tester) async {
        await boot(
          tester,
          size: Size(width, 800),
          scale: scale,
          locale: locale,
        );
        expect(find.byType(ClarifyOneScreen), findsOneWidget);
        final l10n = lookupAppLocalizations(Locale(locale));
        final outcomes = [
          (ClarifyOutcome.reference, l10n.clarifyKeepAsReference),
          (ClarifyOutcome.someday, l10n.somedayMaybe),
          (ClarifyOutcome.trash, l10n.actionableTrash),
        ];
        RenderParagraph label(ClarifyOutcome o, String text) {
          final finder = find.descendant(
            of: find.byKey(ValueKey(o)),
            matching: find.text(text),
          );
          expect(finder, findsOneWidget, reason: text);
          return tester.renderObject<RenderParagraph>(finder);
        }

        final oneLine = label(
          ClarifyOutcome.trash,
          l10n.actionableTrash,
        ).size.height;
        Offset? previous;
        for (final (o, text) in outcomes) {
          final paragraph = label(o, text);
          expect(paragraph.size.height, oneLine, reason: text);
          expect(paragraph.didExceedMaxLines, isFalse, reason: text);
          final at = tester.getTopLeft(find.byKey(ValueKey(o)));
          if (previous != null) {
            expect(
              at.dy > previous.dy ||
                  (at.dy == previous.dy && at.dx > previous.dx),
              isTrue,
              reason: '$text follows the one before',
            );
          }
          previous = at;
        }
        expect(tester.takeException(), isNull);
        await tester.pumpAndSettle(const Duration(seconds: 6));
      }, variant: mac);
    }
  }
}
