import 'dart:async' show scheduleMicrotask;

// `CupertinoPageTransitionsBuilder` is in cupertino_ui, not material_ui.
// Import that one symbol with `show`, to keep the Cupertino widgets out of this
// Material-themed file.
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

import '../core/appearance_preferences.dart';
import '../core/platform_capabilities.dart';

/// Trayzero palette. Warm, focused, energizing.
class AppColors {
  // Brand seed — a warm sunrise amber. This is the canonical brand colour,
  // but native surfaces can't read Dart constants, so when it changes the
  // following must be updated by hand to match (#D2601F):
  //   • android/app/src/main/res/drawable/widget_background.xml  (#D2601F)
  //   • ios/CleartrayInboxWidget/CleartrayInboxWidget.swift       (RGB form)
  //   • assets/icon/trayzero-source.svg + regenerate the 1024 PNG
  //   • pubspec.yaml flutter_launcher_icons.adaptive_icon_background
  //     (#C2531B, a deepened variant) then `dart run flutter_launcher_icons`
  static const Color seed = Color(trayzeroSeedArgb);
}

/// Semantic colours for the GTD workflow (buckets, the workflow diagram,
/// calendar accents). These are not derivable from the [ColorScheme], so they
/// ride along as a [ThemeExtension] with separate light and dark palettes.
///
/// Light values are the original, deliberately distinct from [AppColors.seed]
/// so the two warm tones don't collide in the workflow diagram. Dark values
/// are lightened/desaturated (~Material 300–400 tone) so they keep contrast
/// and their alpha washes stay visible on dark surfaces.
@immutable
class GtdColors extends ThemeExtension<GtdColors> {
  const GtdColors({
    required this.inbox,
    required this.nextAction,
    required this.project,
    required this.waiting,
    required this.someday,
    required this.reference,
    required this.calendar,
  });

  final Color inbox;
  final Color nextAction;
  final Color project;
  final Color waiting;
  final Color someday;
  final Color reference;
  final Color calendar;

  static const GtdColors light = GtdColors(
    inbox: Color(0xFFE64A19),
    nextAction: Color(0xFF2E7D32),
    project: Color(0xFF1565C0),
    waiting: Color(0xFF6A1B9A),
    someday: Color(0xFF455A64),
    reference: Color(0xFF00838F),
    calendar: Color(0xFFD81B60),
  );

  static const GtdColors dark = GtdColors(
    inbox: Color(0xFFFF7043),
    nextAction: Color(0xFF66BB6A),
    project: Color(0xFF64B5F6),
    waiting: Color(0xFFBA68C8),
    someday: Color(0xFF90A4AE),
    reference: Color(0xFF4DD0E1),
    calendar: Color(0xFFF06292),
  );

  @override
  GtdColors copyWith({
    Color? inbox,
    Color? nextAction,
    Color? project,
    Color? waiting,
    Color? someday,
    Color? reference,
    Color? calendar,
  }) {
    return GtdColors(
      inbox: inbox ?? this.inbox,
      nextAction: nextAction ?? this.nextAction,
      project: project ?? this.project,
      waiting: waiting ?? this.waiting,
      someday: someday ?? this.someday,
      reference: reference ?? this.reference,
      calendar: calendar ?? this.calendar,
    );
  }

  @override
  GtdColors lerp(ThemeExtension<GtdColors>? other, double t) {
    if (other is! GtdColors) return this;
    return GtdColors(
      inbox: Color.lerp(inbox, other.inbox, t)!,
      nextAction: Color.lerp(nextAction, other.nextAction, t)!,
      project: Color.lerp(project, other.project, t)!,
      waiting: Color.lerp(waiting, other.waiting, t)!,
      someday: Color.lerp(someday, other.someday, t)!,
      reference: Color.lerp(reference, other.reference, t)!,
      calendar: Color.lerp(calendar, other.calendar, t)!,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GtdColors &&
        other.inbox == inbox &&
        other.nextAction == nextAction &&
        other.project == project &&
        other.waiting == waiting &&
        other.someday == someday &&
        other.reference == reference &&
        other.calendar == calendar;
  }

  @override
  int get hashCode => Object.hash(
        inbox,
        nextAction,
        project,
        waiting,
        someday,
        reference,
        calendar,
      );
}

/// Surfaces only the desktop window has, derived from the chosen palette.
/// Registered on desktop alone; [of] answers for any theme.
@immutable
class DesktopColors extends ThemeExtension<DesktopColors> {
  const DesktopColors({required this.sidebar, required this.sidebarSelection});

  /// The sidebar: the page with a faint wash of the palette.
  final Color sidebar;

  /// The sidebar's selected row: a soft tint of the palette, stronger than a
  /// list's ([ColorScheme.secondaryContainer]) as it sits on [sidebar].
  final Color sidebarSelection;

  static DesktopColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<DesktopColors>() ??
        DesktopColors(
          sidebar: theme.colorScheme.surfaceContainerLow,
          sidebarSelection: theme.colorScheme.secondaryContainer,
        );
  }

  @override
  DesktopColors copyWith({Color? sidebar, Color? sidebarSelection}) =>
      DesktopColors(
        sidebar: sidebar ?? this.sidebar,
        sidebarSelection: sidebarSelection ?? this.sidebarSelection,
      );

  @override
  DesktopColors lerp(ThemeExtension<DesktopColors>? other, double t) {
    if (other is! DesktopColors) return this;
    return DesktopColors(
      sidebar: Color.lerp(sidebar, other.sidebar, t)!,
      sidebarSelection: Color.lerp(
        sidebarSelection,
        other.sidebarSelection,
        t,
      )!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DesktopColors &&
      other.sidebar == sidebar &&
      other.sidebarSelection == sidebarSelection;

  @override
  int get hashCode => Object.hash(sidebar, sidebarSelection);
}

extension GtdColorsX on BuildContext {
  /// The [GtdColors] for the active theme. Always present — registered on
  /// both [AppTheme.light] and [AppTheme.dark].
  GtdColors get gtd => Theme.of(this).extension<GtdColors>()!;
}

extension SurfaceLegibleColor on Color {
  /// An arbitrary (often user-chosen) colour adjusted to stay legible when
  /// used as a *foreground or tint* on the active theme's surfaces.
  ///
  /// Light mode is returned unchanged (zero regression). In dark mode, dark
  /// colours are lightened so chip text and low-alpha washes don't vanish on
  /// dark cards. Do not use this for solid swatches where the true colour
  /// must be shown (e.g. a colour picker).
  Color onSurfaceOf(Brightness brightness) {
    if (brightness == Brightness.light) return this;
    final hsl = HSLColor.fromColor(this);
    if (hsl.lightness >= 0.6) return this;
    return hsl.withLightness(0.72).toColor();
  }
}

extension AppearanceModeTheme on AppearanceMode {
  ThemeMode get themeMode => switch (this) {
    AppearanceMode.system => ThemeMode.system,
    AppearanceMode.light => ThemeMode.light,
    AppearanceMode.dark => ThemeMode.dark,
  };
}

extension AppPaletteColor on AppPalette {
  Color get seed => Color(seedArgb);
}

/// Contrast against the actual rendered background, including alpha washes.
/// Keep the hue of semantic/user colors and change only lightness when needed.
extension ColorContrast on Color {
  double contrastAgainst(Color background) {
    final a = computeLuminance();
    final b = background.computeLuminance();
    return a > b ? (a + 0.05) / (b + 0.05) : (b + 0.05) / (a + 0.05);
  }

  Color get contrastingForeground =>
      Colors.black.contrastAgainst(this) >= Colors.white.contrastAgainst(this)
      ? Colors.black
      : Colors.white;

  Color foregroundOn(Color background, {double minimumContrast = 4.5}) {
    if (contrastAgainst(background) >= minimumContrast) return this;
    final hsl = HSLColor.fromColor(this);
    final target = background.contrastingForeground == Colors.black ? 0.0 : 1.0;
    var insufficient = hsl.lightness;
    var sufficient = target;
    // Find the closest readable tone. The passing endpoint is returned to
    // avoid falling just below the threshold due to channel quantization.
    for (var i = 0; i < 16; i++) {
      final candidate = (insufficient + sufficient) / 2;
      if (hsl.withLightness(candidate).toColor().contrastAgainst(background) >=
          minimumContrast) {
        sufficient = candidate;
      } else {
        insufficient = candidate;
      }
    }
    return hsl.withLightness(sufficient).toColor();
  }
}

/// On desktop a pushed page replaces the window's content in place, as it
/// does in native desktop apps: no zoom, fade or slide, and no transition
/// time. Without an entry here Flutter animates the whole window, sidebar and
/// toolbar included. Dialogs, sheets and menus are not page routes and keep
/// their own transitions.
class _InstantPageTransitionsBuilder extends PageTransitionsBuilder {
  const _InstantPageTransitionsBuilder();

  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _FocusOnArrival(route: route, child: child);
}

/// Asks again, once its first frame has settled, for the focus a pushed page
/// asks for while it builds. A request later in that frame can win: a deep
/// link that goes to a section and pushes a page over it replaces the
/// section's page, and the focused widget that goes with it hands focus back
/// to the page underneath. An animated push asks again after its first frame
/// (the hero controller takes the page offstage and back); an instant push
/// does not, so focus, and with it the keyboard, would stay on the hidden
/// page.
class _FocusOnArrival extends StatefulWidget {
  const _FocusOnArrival({required this.route, required this.child});

  final PageRoute<dynamic> route;
  final Widget child;

  @override
  State<_FocusOnArrival> createState() => _FocusOnArrivalState();
}

class _FocusOnArrivalState extends State<_FocusOnArrival> {
  @override
  void initState() {
    super.initState();
    // The frame's focus requests are applied in a microtask queued before
    // this one.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => scheduleMicrotask(_claimFocus),
    );
  }

  void _claimFocus() {
    final route = widget.route;
    final navigator = route.navigator;
    if (!mounted ||
        navigator == null ||
        !route.isCurrent ||
        !route.requestFocus) {
      return;
    }
    // The page's own scope. A page that has focus keeps what it chose. As
    // with the route's own request, focus moves only if it is already within
    // the page's navigator, so a page in a covered navigator (the shell's,
    // under a full-window page) does not take it.
    final scope = FocusScope.of(context, createDependency: false);
    if (scope.hasFocus) return;
    navigator.focusNode.enclosingScope?.setFirstFocus(scope);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class AppTheme {
  static ThemeData light({AppPalette palette = AppPalette.amber}) =>
      _build(Brightness.light, palette);
  static ThemeData dark({AppPalette palette = AppPalette.amber}) =>
      _build(Brightness.dark, palette);

  static ThemeData _build(Brightness brightness, AppPalette palette) {
    final seeded = ColorScheme.fromSeed(
      seedColor: palette.seed,
      brightness: brightness,
    );
    final desktop = isDesktop ? _desktopColors(seeded, palette.seed) : null;
    final scheme = desktop?.scheme ?? seeded;
    final barrier = scheme.scrim.withValues(alpha: 0.32);
    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      textTheme: isDesktop ? _untrackedTextTheme : null,
      primaryTextTheme: isDesktop ? _untrackedTextTheme : null,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.macOS: _InstantPageTransitionsBuilder(),
        TargetPlatform.windows: _InstantPageTransitionsBuilder(),
        TargetPlatform.linux: _InstantPageTransitionsBuilder(),
      }),
    );
    return base.copyWith(
      extensions: [
        brightness == Brightness.dark ? GtdColors.dark : GtdColors.light,
        ?desktop?.window,
      ],
      // Icons grow with the text beside them (ADR 0035).
      iconTheme: isDesktop
          ? base.iconTheme.copyWith(applyTextScaling: true)
          : null,
      primaryIconTheme: isDesktop
          ? base.primaryIconTheme.copyWith(applyTextScaling: true)
          : null,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
      ),
      // Material's own default, set here for the routes that are built without
      // showDialog or showModalBottomSheet: those would use a darker one.
      dialogTheme: DialogThemeData(barrierColor: barrier),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        side: BorderSide(color: scheme.outlineVariant),
        labelStyle: TextStyle(color: scheme.onSurface, fontSize: 12.5),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        backgroundColor: scheme.surface,
        selectedColor: scheme.primaryContainer,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(isDesktop ? 8 : 14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(isDesktop ? 8 : 14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(isDesktop ? 8 : 14),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected
                ? scheme.onSurface
                : scheme.onSurfaceVariant,
          );
        }),
        height: 64,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: isDesktop ? _desktopButtonSize : const Size(64, 48),
          padding: isDesktop ? _desktopButtonPadding : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              isDesktop ? _desktopButtonRadius : 14,
            ),
          ),
          textStyle: isDesktop
              ? _desktopButtonText(base, FontWeight.w600)
              : const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: isDesktop ? _desktopButtonSize : const Size(64, 48),
          padding: isDesktop ? _desktopButtonPadding : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              isDesktop ? _desktopButtonRadius : 14,
            ),
          ),
          side: BorderSide(color: scheme.outlineVariant),
          textStyle: isDesktop
              ? _desktopButtonText(base, FontWeight.w500)
              : null,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          padding: isDesktop
              ? const EdgeInsets.symmetric(horizontal: 12, vertical: 14)
              : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          shape: isDesktop
              ? RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(_desktopButtonRadius),
                )
              : null,
          textStyle: isDesktop
              ? _desktopButtonText(base, FontWeight.w500)
              : null,
        ),
      ),
      listTileTheme: isDesktop ? _desktopListTileTheme(base) : null,
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(
          color: scheme.onInverseSurface,
          fontSize: isDesktop ? 13 : null,
        ),
        // A compact toast, centred in the page, not a full-width bar.
        width: isDesktop ? desktopSnackBarWidth : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      popupMenuTheme: isDesktop ? _desktopPopupMenuTheme(scheme) : null,
      menuTheme: isDesktop ? _desktopMenuTheme(scheme) : null,
      menuButtonTheme: isDesktop ? _desktopMenuButtonTheme() : null,
      dividerTheme: DividerThemeData(
        color: isDesktop
            ? scheme.outlineVariant
            : scheme.outlineVariant.withValues(alpha: 0.6),
        space: 1,
        thickness: isDesktop ? 1 : 0.5,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        modalBarrierColor: barrier,
        backgroundColor: scheme.surface,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
    );
  }

  /// Desktop's calmer colours: neutral surfaces, dividers and text, with the
  /// chosen palette left for the sidebar's faint wash, the selection tint and
  /// the accent. With amber they land on the values of the design mock
  /// (docs/mobile/design/desktop-chrome-before-after.html).
  ///
  /// In light mode the wash, the tints and the accent come straight from
  /// [seed]: the seeded scheme's own tones are duller than the palette the
  /// user picked. In dark mode its light primary already is the accent.
  static ({ColorScheme scheme, DesktopColors window}) _desktopColors(
    ColorScheme seeded,
    Color seed,
  ) {
    if (seeded.brightness == Brightness.light) {
      const page = Color(0xFFFFFFFF);
      Color tint(double alpha) =>
          Color.alphaBlend(seed.withValues(alpha: alpha), page);
      final strong = tint(0.21);
      const text = Color(0xFF1D1C1B);
      return (
        scheme: seeded.copyWith(
          // Readable on the strongest tint, so on every lighter surface too.
          primary: seed.foregroundOn(strong, minimumContrast: 4.6),
          primaryContainer: strong,
          secondaryContainer: tint(0.15),
          onSecondaryContainer: text,
          surface: page,
          surfaceBright: page,
          surfaceDim: const Color(0xFFDEDCDA),
          surfaceContainerLowest: page,
          surfaceContainerLow: const Color(0xFFF8F7F6),
          surfaceContainer: const Color(0xFFF5F4F3),
          surfaceContainerHigh: const Color(0xFFF2F0EF),
          surfaceContainerHighest: const Color(0xFFEFEDEB),
          onSurface: text,
          onSurfaceVariant: const Color(0xFF5F5C59),
          outline: const Color(0xFF85817E),
          outlineVariant: const Color(0xFFE2E0DE),
          inverseSurface: const Color(0xFF32302F),
          onInverseSurface: const Color(0xFFF4F2F0),
        ),
        window: DesktopColors(sidebar: tint(0.063), sidebarSelection: strong),
      );
    }
    const page = Color(0xFF1D1C1B);
    Color tint(double alpha) =>
        Color.alphaBlend(seeded.primary.withValues(alpha: alpha), page);
    const text = Color(0xFFF1EFED);
    return (
      scheme: seeded.copyWith(
        primaryContainer: tint(0.2),
        secondaryContainer: tint(0.15),
        onSecondaryContainer: text,
        surface: page,
        surfaceDim: page,
        surfaceBright: const Color(0xFF43403E),
        // Fields, which are lighter than the dark page they sit on.
        surfaceContainerLowest: const Color(0xFF262524),
        surfaceContainerLow: const Color(0xFF242322),
        surfaceContainer: const Color(0xFF282625),
        surfaceContainerHigh: const Color(0xFF2C2A29),
        surfaceContainerHighest: const Color(0xFF333130),
        onSurface: text,
        onSurfaceVariant: const Color(0xFFB0ACA8),
        outline: const Color(0xFF8F8B87),
        outlineVariant: const Color(0xFF383634),
        inverseSurface: const Color(0xFFEFEDEB),
        onInverseSurface: const Color(0xFF32302F),
      ),
      window: DesktopColors(sidebar: tint(0.045), sidebarSelection: tint(0.2)),
    );
  }

  /// Material tracks small text out for touch screens; at desktop sizes the
  /// platform's own spacing reads better. Only the tracking is set: sizes and
  /// weights still come from Material.
  static const _untracked = TextStyle(letterSpacing: 0);
  static const _untrackedTextTheme = TextTheme(
    displayLarge: _untracked,
    displayMedium: _untracked,
    displaySmall: _untracked,
    headlineLarge: _untracked,
    headlineMedium: _untracked,
    headlineSmall: _untracked,
    titleLarge: _untracked,
    titleMedium: _untracked,
    titleSmall: _untracked,
    bodyLarge: _untracked,
    bodyMedium: _untracked,
    bodySmall: _untracked,
    labelLarge: _untracked,
    labelMedium: _untracked,
    labelSmall: _untracked,
  );

  /// 32px tall: the compact density desktop uses takes 8 off a button's
  /// minimum size and off the padding above and below its label. A minimum,
  /// so a button still grows with the text size.
  static const _desktopButtonSize = Size(64, 40);
  static const _desktopButtonPadding = EdgeInsets.symmetric(
    horizontal: 14,
    vertical: 14,
  );
  static const _desktopButtonRadius = 7.0;

  static TextStyle? _desktopButtonText(ThemeData base, FontWeight weight) =>
      base.textTheme.labelLarge?.copyWith(fontSize: 13, fontWeight: weight);

  /// 13px rows with an 11.5px second line. The tile keeps its own minimum
  /// height where it sets one.
  static ListTileThemeData _desktopListTileTheme(ThemeData base) =>
      ListTileThemeData(
        minTileHeight: 40,
        titleTextStyle: base.textTheme.bodyMedium?.copyWith(
          fontSize: 13,
          color: base.colorScheme.onSurface,
        ),
        subtitleTextStyle: base.textTheme.bodySmall?.copyWith(
          fontSize: 11.5,
          color: base.colorScheme.onSurfaceVariant,
        ),
        leadingAndTrailingTextStyle: base.textTheme.labelSmall?.copyWith(
          fontSize: 12,
          color: base.colorScheme.onSurfaceVariant,
        ),
      );

  /// Desktop menus (macOS, Windows, Linux) are compact: 13px text, 30px items
  /// (see `AppMenuItem`), a tight panel. Phones and tablets keep Material's.
  static PopupMenuThemeData _desktopPopupMenuTheme(ColorScheme scheme) =>
      PopupMenuThemeData(
        menuPadding: const EdgeInsets.symmetric(vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: states.contains(WidgetState.disabled)
                ? scheme.onSurface.withValues(alpha: 0.38)
                : scheme.onSurface,
          ),
        ),
      );

  static MenuThemeData _desktopMenuTheme(ColorScheme scheme) => MenuThemeData(
    style: MenuStyle(
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 4)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
    ),
  );

  static MenuButtonThemeData _desktopMenuButtonTheme() =>
      const MenuButtonThemeData(
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(Size(0, 30)),
          padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
          textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 13)),
        ),
      );
}

/// Width of a desktop snackbar, which floats in the page's centre.
const desktopSnackBarWidth = 420.0;
