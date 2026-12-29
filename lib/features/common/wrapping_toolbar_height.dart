import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Material's `AppBar` clamps its title to this text scale (a private constant
/// in the framework), so the title never grows past it.
const double _appBarMaxTitleScale = 1.34;

/// Rule of thumb for a font's line box: close to Roboto and SF at the sizes
/// used for titles.
const double _titleLineHeightFactor = 1.2;

const double _titleVerticalPadding = 16;

/// `AppBar.toolbarHeight` for a title that may wrap onto [lines] lines.
///
/// The default 56dp toolbar centers a wrapped title and clips it, so at larger
/// text sizes the first line rides up into the status bar. This grows the
/// toolbar just enough for [lines] lines of the theme's title style at the
/// scale `AppBar` actually applies, and never below [kToolbarHeight], so the
/// bar is unchanged at default text sizes.
double wrappingToolbarHeight(BuildContext context, {int lines = 2}) {
  final style = Theme.of(context).appBarTheme.titleTextStyle;
  final fontSize = style?.fontSize ?? 22;
  final scaler = MediaQuery.textScalerOf(
    context,
  ).clamp(maxScaleFactor: _appBarMaxTitleScale);
  final lineHeight =
      scaler.scale(fontSize) * (style?.height ?? _titleLineHeightFactor);
  return math.max(kToolbarHeight, lines * lineHeight + _titleVerticalPadding);
}
