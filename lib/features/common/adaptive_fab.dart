import 'package:material_ui/material_ui.dart';

/// Text scale above which an extended floating button collapses to its icon.
///
/// An extended button grows with its label, so at large system text sizes it
/// would span the screen (or run off it) and cover the rows beneath. Up to this
/// scale the button looks exactly like a plain `FloatingActionButton.extended`.
const double adaptiveFabMaxTextScale = 1.3;

/// An extended floating action button that stays a sane size at any text scale.
///
/// At normal text sizes this is a standard extended button. Past
/// [adaptiveFabMaxTextScale] it falls back to a regular icon-only button that
/// keeps [label] as its tooltip and semantics label, so it stays fully on screen
/// and remains announced by screen readers.
///
/// [labelWidget] replaces the plain [label] text in the extended form only.
class AdaptiveExtendedFab extends StatelessWidget {
  const AdaptiveExtendedFab({
    required this.onPressed,
    required this.icon,
    required this.label,
    this.labelWidget,
    this.heroTag,
    super.key,
  });

  final VoidCallback? onPressed;
  final Widget icon;
  final String label;
  final Widget? labelWidget;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    if (scale > adaptiveFabMaxTextScale) {
      return FloatingActionButton(
        heroTag: heroTag,
        onPressed: onPressed,
        tooltip: label,
        child: Semantics(label: label, excludeSemantics: true, child: icon),
      );
    }
    return FloatingActionButton.extended(
      heroTag: heroTag,
      onPressed: onPressed,
      icon: icon,
      label: labelWidget ?? Text(label),
    );
  }
}
