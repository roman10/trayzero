import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/locale_resolution.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/core/home_widget_bridge.dart';
import 'package:cleartray/features/settings/appearance_screen.dart';
import 'package:cleartray/features/settings/settings_controller.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/harness.dart';

class _MockPreferences extends Mock implements SharedPreferences {}

void main() {
  late TestEnv env;

  setUp(() async {
    ReceiveSharingIntent.setMockValues(
      initialMedia: [],
      mediaStream: const Stream.empty(),
    );
    PackageInfo.setMockInitialValues(
      appName: 'Trayzero',
      packageName: 'app.cleartray',
      version: '1.0.5',
      buildNumber: '41',
      buildSignature: '',
    );
    env = await TestEnv.create(prefsValues: {'onboarding_complete_v1': true});
  });
  tearDown(() => env.dispose());

  Future<ProviderContainer> boot(
    WidgetTester tester, {
    List<Override> overrides = const [],
  }) async {
    final container = env.container(overrides);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TrayzeroApp(),
      ),
    );
    container.read(routerProvider).go('/settings/appearance');
    await tester.pumpAndSettle();
    return container;
  }

  // The Appearance list builds lazily: scroll the group into view first.
  Future<void> reveal(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      150,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapSegment(WidgetTester tester, String label) async {
    final finder = find.descendant(
      of: find.byType(SegmentedButton<WidgetTextSize>),
      matching: find.text(label),
    );
    await reveal(tester, finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Widget text defaults to Standard and persists Compact',
    (tester) async {
      final container = await boot(tester);
      await reveal(tester, find.byType(SegmentedButton<WidgetTextSize>));
      expect(find.text('Home screen widgets'), findsOneWidget);
      expect(find.text('Widget text'), findsOneWidget);
      expect(
        find.text(
          "Compact fits more tasks. Widgets still follow your phone's text size.",
        ),
        findsOneWidget,
      );
      final segments = tester.widget<SegmentedButton<WidgetTextSize>>(
        find.byType(SegmentedButton<WidgetTextSize>),
      );
      expect(segments.selected, {WidgetTextSize.standard});

      await tapSegment(tester, 'Compact');
      expect(container.read(widgetTextSizeProvider), WidgetTextSize.compact);
      expect(env.prefs.getString('widget_text_size'), 'compact');
      expect(
        tester
            .widget<SegmentedButton<WidgetTextSize>>(
              find.byType(SegmentedButton<WidgetTextSize>),
            )
            .selected,
        {WidgetTextSize.compact},
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets(
    'the Android widget clock defaults to off and persists both choices',
    (tester) async {
      final container = await boot(tester);
      final label = find.text('Show time and date');
      await reveal(tester, label);
      final tile = find.ancestor(of: label, matching: find.byType(SwitchListTile));
      expect(tester.widget<SwitchListTile>(tile).value, isFalse);

      for (final enabled in [true, false]) {
        await tester.tap(label);
        await tester.pumpAndSettle();
        expect(tester.widget<SwitchListTile>(tile).value, enabled);
        expect(env.prefs.getBool('widget_clock_enabled'), enabled);
        container.invalidate(widgetClockProvider);
        await tester.pumpAndSettle();
        expect(tester.widget<SwitchListTile>(tile).value, enabled);
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'Android widget colors persist together and reset to the original palette',
    (tester) async {
      final container = await boot(tester);
      final tones = find.byType(SegmentedButton<WidgetTone>);
      await reveal(tester, find.text('Reset colors'));
      await tester.tap(
        find.descendant(of: tones.last, matching: find.text('Light')),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('At 75% opacity'), findsOneWidget);
      await tester.drag(find.byType(Slider), const Offset(-500, 0));
      await tester.pumpAndSettle();
      container.invalidate(widgetColorsProvider);
      await tester.pumpAndSettle();
      final saved = container.read(widgetColorsProvider);
      expect(saved.foreground, WidgetTone.light);
      expect(saved.opacity, 0);
      expect(find.textContaining('At 75% opacity'), findsNothing);
      await reveal(tester, find.text('Reset colors'));
      await tester.tap(find.text('Reset colors'));
      await tester.pumpAndSettle();
      expect(
        container.read(widgetColorsProvider).encode(),
        const WidgetColors().encode(),
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'the iOS Appearance screen has widget text but no clock toggle',
    (tester) async {
      await boot(tester);
      await reveal(tester, find.byType(SegmentedButton<WidgetTextSize>));
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(find.text('Show time and date'), findsNothing);
      expect(find.byType(SegmentedButton<WidgetTone>), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'the widget group is hidden on desktop',
    (tester) async {
      await boot(tester);
      // The page's own list, beside the desktop sidebar's.
      await tester.drag(
        find.descendant(
          of: find.byType(AppearanceScreen),
          matching: find.byType(ListView),
        ),
        const Offset(0, -2000),
      );
      await tester.pumpAndSettle();
      expect(find.text('Home screen widgets'), findsNothing);
      expect(find.byType(SegmentedButton<WidgetTextSize>), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('a failed save keeps Standard and shows a snackbar', (
    tester,
  ) async {
    final prefs = _MockPreferences();
    when(() => prefs.get(any())).thenReturn(null);
    when(() => prefs.setString(any(), any())).thenAnswer((_) async => false);
    final container = await boot(
      tester,
      overrides: [
        widgetTextSizeProvider.overrideWith(
          (ref) => WidgetTextSizeController(prefs),
        ),
      ],
    );
    await tapSegment(tester, 'Compact');
    expect(container.read(widgetTextSizeProvider), WidgetTextSize.standard);
    expect(
      find.textContaining('Could not save your appearance'),
      findsOneWidget,
    );
  });

  testWidgets('segments are announced under the setting name', (tester) async {
    final semantics = tester.ensureSemantics();
    await boot(tester);
    await reveal(tester, find.byType(SegmentedButton<WidgetTextSize>));
    expect(find.bySemanticsLabel(RegExp('Widget text')), findsWidgets);
    semantics.dispose();
  });

  testWidgets(
    'translated widget text setting fits at large text on a narrow screen',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final container = await boot(tester);
      for (final locale in appSupportedLocales) {
        await env.prefs.setString('app_locale', localeToTag(locale));
        container.invalidate(localeOverrideProvider);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$locale');
        final l10n = lookupAppLocalizations(locale);
        final next =
            container.read(widgetTextSizeProvider) == WidgetTextSize.standard
            ? l10n.widgetTextCompact
            : l10n.widgetTextStandard;
        await tapSegment(tester, next);
        expect(tester.takeException(), isNull, reason: '$locale');
      }
    },
  );
}
