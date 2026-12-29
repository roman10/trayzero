import 'package:cleartray/app/theme.dart';
import 'package:cleartray/core/appearance_preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';

const _desktop = TargetPlatformVariant({
  TargetPlatform.macOS,
  TargetPlatform.windows,
  TargetPlatform.linux,
});
const _phones = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.iOS,
});

ThemeData _theme(Brightness brightness, AppPalette palette) =>
    brightness == Brightness.dark
    ? AppTheme.dark(palette: palette)
    : AppTheme.light(palette: palette);

/// [run] as if the app were on [platform]: the theme reads it when built.
void _on(TargetPlatform platform, VoidCallback run) {
  debugDefaultTargetPlatformOverride = platform;
  try {
    run();
  } finally {
    debugDefaultTargetPlatformOverride = null;
  }
}

List<TextStyle?> _styles(TextTheme t) => [
  t.displayLarge,
  t.displayMedium,
  t.displaySmall,
  t.headlineLarge,
  t.headlineMedium,
  t.headlineSmall,
  t.titleLarge,
  t.titleMedium,
  t.titleSmall,
  t.bodyLarge,
  t.bodyMedium,
  t.bodySmall,
  t.labelLarge,
  t.labelMedium,
  t.labelSmall,
];

/// Each channel of [color] within [tolerance] of [expected].
void _near(Color color, int expected, {int tolerance = 8}) {
  final want = Color(expected);
  for (final (a, b) in [
    (color.r, want.r),
    (color.g, want.g),
    (color.b, want.b),
  ]) {
    expect((a - b).abs() * 255, lessThanOrEqualTo(tolerance), reason: '$color');
  }
}

void main() {
  for (final palette in AppPalette.values) {
    for (final brightness in Brightness.values) {
      final name = '${palette.id} ${brightness.name}';

      test('$name: desktop text reads on every surface it is drawn on', () {
        _on(TargetPlatform.macOS, () {
          final theme = _theme(brightness, palette);
          final s = theme.colorScheme;
          final window = theme.extension<DesktopColors>()!;
          final tints = [
            s.secondaryContainer,
            s.primaryContainer,
            window.sidebarSelection,
          ];
          final surfaces = [
            s.surface,
            s.surfaceContainerLowest,
            s.surfaceContainerLow,
            s.surfaceContainer,
            s.surfaceContainerHigh,
            s.surfaceContainerHighest,
            window.sidebar,
            ...tints,
          ];
          for (final (text, backgrounds) in [
            (s.onSurface, surfaces),
            (s.onSurfaceVariant, surfaces),
            (s.primary, surfaces),
            (s.error, surfaces),
            (s.onPrimary, [s.primary]),
            (s.onPrimaryContainer, [s.primaryContainer]),
            (s.onSecondaryContainer, [s.secondaryContainer]),
            (s.onTertiaryContainer, [s.tertiaryContainer]),
            (s.onErrorContainer, [s.errorContainer]),
            (s.onInverseSurface, [s.inverseSurface]),
            (s.inversePrimary, [s.inverseSurface]),
          ]) {
            for (final background in backgrounds) {
              expect(
                text.contrastAgainst(background),
                greaterThanOrEqualTo(4.5),
                reason: '$text on $background',
              );
            }
          }
          // Unchecked rings and boxes are controls, not text.
          expect(s.outline.contrastAgainst(s.surface), greaterThanOrEqualTo(3));
        });
      });

      test('$name: neutral page, with the palette in the tints', () {
        _on(TargetPlatform.windows, () {
          final theme = _theme(brightness, palette);
          final s = theme.colorScheme;
          final window = theme.extension<DesktopColors>()!;
          final light = brightness == Brightness.light;
          expect(s.surface, Color(light ? 0xFFFFFFFF : 0xFF1D1C1B));
          expect(theme.scaffoldBackgroundColor, s.surface);
          expect(s.outlineVariant, Color(light ? 0xFFE2E0DE : 0xFF383634));
          final hue = HSLColor.fromColor(palette.seed).hue;
          for (final tint in [
            s.primary,
            s.secondaryContainer,
            window.sidebarSelection,
          ]) {
            final off = (HSLColor.fromColor(tint).hue - hue).abs();
            // The dark tints pass through the scheme's own, shifted, tone.
            expect(off > 180 ? 360 - off : off, lessThan(light ? 6 : 40));
          }
        });
      });

      test('$name: phones keep the seeded Material theme', () {
        for (final platform in _phones.values) {
          _on(platform, () {
            final theme = _theme(brightness, palette);
            final scheme = ColorScheme.fromSeed(
              seedColor: palette.seed,
              brightness: brightness,
            );
            expect(theme.colorScheme, scheme);
            expect(theme.extension<DesktopColors>(), isNull);
            expect(theme.listTileTheme, const ListTileThemeData());
            for (final style in _styles(theme.textTheme)) {
              expect(style!.letterSpacing, isNull);
            }
            for (final style in [
              theme.filledButtonTheme.style!,
              theme.outlinedButtonTheme.style!,
            ]) {
              expect(style.minimumSize!.resolve({}), const Size(64, 48));
              expect(style.padding, isNull);
              expect(
                style.shape!.resolve({}),
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              );
            }
            expect(
              theme.filledButtonTheme.style!.textStyle!.resolve({}),
              const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600),
            );
            expect(theme.outlinedButtonTheme.style!.textStyle, isNull);
            expect(theme.textButtonTheme.style!.textStyle, isNull);
            expect(
              theme.dividerTheme.color,
              scheme.outlineVariant.withValues(alpha: 0.6),
            );
            expect(theme.dividerTheme.thickness, 0.5);
            expect(
              theme.inputDecorationTheme.border,
              OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: scheme.outlineVariant),
              ),
            );
          });
        }
      });
    }
  }

  test('amber lands near the values of the mock', () {
    _on(TargetPlatform.linux, () {
      final light = AppTheme.light();
      _near(light.extension<DesktopColors>()!.sidebar, 0xFFFBF5F1);
      _near(light.extension<DesktopColors>()!.sidebarSelection, 0xFFF3DDD0);
      _near(light.colorScheme.secondaryContainer, 0xFFF9E6DB);
      _near(light.colorScheme.primary, 0xFFA8480F, tolerance: 12);
      final dark = AppTheme.dark();
      _near(dark.extension<DesktopColors>()!.sidebar, 0xFF272220);
      _near(
        dark.extension<DesktopColors>()!.sidebarSelection,
        0xFF4B3527,
        tolerance: 14,
      );
      _near(dark.colorScheme.secondaryContainer, 0xFF422F23, tolerance: 12);
      _near(dark.colorScheme.primary, 0xFFFFA875, tolerance: 32);
    });
  });

  testWidgets('desktop type has no tracking, and controls are compact', (
    tester,
  ) async {
    late BuildContext context;
    Future<void> pump(double scale) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: MediaQuery.withClampedTextScaling(
          minScaleFactor: scale,
          maxScaleFactor: scale,
          child: Scaffold(
            body: Builder(
              builder: (c) {
                context = c;
                return Column(
                  children: [
                    FilledButton(onPressed: () {}, child: const Text('Save')),
                    OutlinedButton(onPressed: () {}, child: const Text('Open')),
                    TextButton(onPressed: () {}, child: const Text('Cancel')),
                    const Chip(label: Text('Chip')),
                    const ListTile(
                      title: Text('Title'),
                      subtitle: Text('Second line'),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
    await pump(1);
    for (final style in _styles(Theme.of(context).textTheme)) {
      expect(style!.letterSpacing, 0);
    }
    // As painted, whatever default each component starts from.
    TextStyle painted(String text) =>
        tester.renderObject<RenderParagraph>(find.text(text)).text.style!;
    for (final text in ['Save', 'Open', 'Cancel', 'Chip', 'Title']) {
      expect(painted(text).letterSpacing ?? 0, 0, reason: text);
    }
    expect(painted('Save').fontSize, 13);
    expect(painted('Title').fontSize, 13);
    expect(painted('Second line').fontSize, 11.5);
    for (final type in [FilledButton, OutlinedButton]) {
      expect(tester.getSize(find.byType(type)).height, 32, reason: '$type');
    }
    // The minimum is not a fixed height.
    await pump(2);
    for (final type in [FilledButton, OutlinedButton, TextButton]) {
      final text = find.descendant(
        of: find.byType(type),
        matching: find.byType(Text),
      );
      expect(
        tester.getSize(find.byType(type)).height,
        greaterThanOrEqualTo(tester.getSize(text).height + 8),
        reason: '$type',
      );
    }
  }, variant: _desktop);

  testWidgets('a focused desktop button shows it', (tester) async {
    final theme = AppTheme.light();
    for (final style in [
      theme.filledButtonTheme.style!,
      theme.outlinedButtonTheme.style!,
      theme.textButtonTheme.style!,
    ]) {
      // Nothing in the theme takes the place of Material's focus overlay.
      expect(style.overlayColor, isNull);
    }
    expect(theme.focusColor.a, greaterThanOrEqualTo(0.1));
  }, variant: _desktop);
}
