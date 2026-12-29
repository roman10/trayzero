import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Minimum height of an extended floating action button; it grows only when a
/// very large text size makes the label taller than this.
const double _fabMinHeight = 56;

/// Space kept between the last row and the floating button once a list is
/// scrolled to its end.
const double _fabGap = 24;

/// Bottom padding for a scrollable that sits under a floating action button.
///
/// Scrolled to the end, the last row and any trailing header control end
/// [_fabGap] above the button instead of beneath it. The button's height
/// follows the text scale (the label can outgrow its minimum height), and the
/// bottom safe area is added when this context has not already consumed it
/// (a body wrapped in `SafeArea`, or a Scaffold with a navigation bar, hands
/// the inset on as zero, so it is never counted twice).
double fabClearance(BuildContext context) {
  final labelHeight = MediaQuery.textScalerOf(context).scale(20);
  final fabHeight = math.max(_fabMinHeight, labelHeight);
  return kFloatingActionButtonMargin +
      fabHeight +
      _fabGap +
      MediaQuery.paddingOf(context).bottom;
}
