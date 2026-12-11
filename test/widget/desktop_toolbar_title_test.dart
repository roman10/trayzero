import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/shell/desktop_toolbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';
import '../support/real_fonts.dart';

/// The page's title wins the desktop bar: the capture field shrinks, then
/// gives way to the capture button, before the title is cut short. Needs real
/// glyph widths (see `loadRealFonts`), so it has a test process to itself.
void main() {
  const mac = TargetPlatformVariant({TargetPlatform.macOS});
  const longProject = 'Renovate the upstairs bathroom and the hallway';
  setUpAll(() async {
    if (!await loadRealFonts()) {
      fail('The Flutter SDK fonts were not found (FLUTTER_ROOT).');
    }
  });

  Future<ProviderContainer> boot(
    WidgetTester tester, {
    required Size size,
    required double scale,
    required String locale,
    String start = '/do',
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
    final container = env.container();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TrayzeroApp(),
      ),
    );
    await tester.pumpAndSettle();
    await container
        .read(projectRepositoryProvider)
        .upsert(
          Project(
            id: 'pp',
            title: longProject,
            status: ProjectStatus.active,
            createdAt: DateTime(2026, 5, 14),
            updatedAt: DateTime(2026, 5, 14),
          ),
        );
    container.read(routerProvider).go(start);
    await tester.pumpAndSettle();
    return container;
  }

  /// The title in the bar, and whether it is cut short.
  RenderParagraph title(WidgetTester tester, String text) {
    final finder = find.descendant(
      of: find.byType(DesktopToolbar),
      matching: find.text(text),
    );
    expect(finder, findsOneWidget);
    return tester.renderObject<RenderParagraph>(finder);
  }

  for (final (locale, text) in const [
    ('de', 'Nächste Schritte'),
    ('ru', 'Следующие действия'),
    ('en', 'Next actions'),
  ]) {
    for (final scale in const [1.0, 1.3, 1.6]) {
      // Windows with room for the sidebar (232px and a 560px page, scaled).
      for (final width in const [
        1500.0,
        1280.0,
        1100.0,
        900.0,
        830.0,
      ].where((w) => w >= 800 * scale)) {
        testWidgets(
          '$text is whole in a ${width.round()}px window at ${scale}x text',
          (tester) async {
            await boot(
              tester,
              size: Size(width, 800),
              scale: scale,
              locale: locale,
            );
            expect(title(tester, text).didExceedMaxLines, isFalse);
            expect(tester.takeException(), isNull);
          },
          variant: mac,
        );
      }
    }
  }

  testWidgets(
    'the capture field shrinks, then collapses to the button, as room goes',
    (tester) async {
      await boot(
        tester,
        size: const Size(1150, 800),
        scale: 1.0,
        locale: 'de',
        start: '/project/pp',
      );
      final field = find.byKey(desktopCaptureFieldKey);
      expect(field, findsOneWidget);
      final wide = tester.getSize(field).width;
      expect(title(tester, longProject).didExceedMaxLines, isFalse);

      // Less room: a narrower field, the title still whole.
      tester.view.physicalSize = const Size(900, 800);
      await tester.pumpAndSettle();
      expect(field, findsOneWidget);
      expect(tester.getSize(field).width, lessThan(wide));
      expect(tester.getSize(field).width, greaterThan(100));
      expect(title(tester, longProject).didExceedMaxLines, isFalse);

      // Less again: the capture button in its place, the title still whole.
      tester.view.physicalSize = const Size(850, 800);
      await tester.pumpAndSettle();
      expect(field, findsNothing);
      expect(find.byIcon(Icons.inbox_outlined), findsWidgets);
      expect(title(tester, longProject).didExceedMaxLines, isFalse);
    },
    variant: mac,
  );
}
