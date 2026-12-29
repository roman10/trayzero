import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The small ✕ that closes a strip or note in a desktop page.
class CompactCloseButton extends StatelessWidget {
  const CompactCloseButton({
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final String tooltip;
  final VoidCallback onPressed;

  static double extent(BuildContext context) =>
      28 * math.max(1.0, MediaQuery.textScalerOf(context).scale(12) / 12);

  @override
  Widget build(BuildContext context) {
    final size = Size.square(extent(context));
    return IconButton(
      tooltip: tooltip,
      style: IconButton.styleFrom(
        visualDensity: VisualDensity.standard,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        minimumSize: size,
        maximumSize: size,
        padding: EdgeInsets.zero,
        foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      iconSize: size.width / 2,
      icon: const Icon(Icons.close_rounded),
      onPressed: onPressed,
    );
  }
}
