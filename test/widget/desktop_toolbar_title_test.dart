import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/projects/projects_table_filter.dart';
import 'package:cleartray/features/shell/desktop_toolbar.dart';
import 'package:material_ui/material_ui.dart';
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
  // The Projects bar also on Windows and Linux, whose search button is
  // wider and whose shortcuts read Ctrl.
  const desktops = TargetPlatformVariant({
    TargetPlatform.macOS,
    TargetPlatform.windows,
    TargetPlatform.linux,
  });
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
  for (final width in const [1280.0, 1100.0, 1000.0]) {
    testWidgets('the Projects title and filter keep their room in a '
        '${width.round()}px window', (tester) async {
      await boot(
        tester,
        size: Size(width, 800),
        scale: 1.0,
        locale: 'en',
        start: '/projects',
      );
      expect(title(tester, 'Projects').didExceedMaxLines, isFalse);
      final filter = find.byType(ProjectsFilter);
      expect(filter, findsOneWidget);
      // Whole, at a readable size, and clear of the sort button.
      final shown = tester.getRect(filter);
      expect(shown.width / tester.getSize(filter).width, greaterThan(0.8));
      final sort = find.byKey(const Key('projects-sort'));
      expect(shown.right, lessThanOrEqualTo(tester.getRect(sort).left));
      // The sort button keeps its label while there is room for it.
      expect(
        find.descendant(of: sort, matching: find.text('Sort: Name')),
        width >= 1280 ? findsOneWidget : findsNothing,
      );
      // Then the find field narrows; New project keeps its label longest.
      expect(
        tester.getSize(find.byKey(const Key('projects-find'))).width,
        greaterThanOrEqualTo(120),
      );
      final newProject = find.byKey(const Key('projects-new-project'));
      expect(newProject, findsOneWidget);
      expect(
        find.descendant(of: newProject, matching: find.text('New project')),
        width >= 1100 ? findsOneWidget : findsNothing,
      );
      expect(tester.takeException(), isNull);
    }, variant: desktops);
  }
  testWidgets(
    'the Projects title is whole beside the list in an 820px window',
    (tester) async {
      await boot(
        tester,
        size: const Size(820, 800),
        scale: 1.0,
        locale: 'en',
        start: '/projects',
      );
      expect(title(tester, 'Projects').didExceedMaxLines, isFalse);
      expect(tester.takeException(), isNull);
    },
    variant: desktops,
  );
}
