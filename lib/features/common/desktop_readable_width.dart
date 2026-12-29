import 'package:material_ui/material_ui.dart';

import '../../core/platform_capabilities.dart';

/// Widest a desktop settings list or editor form should grow.
const desktopReadableMaxWidth = 840.0;

/// On desktop, centres [child] at no more than [maxWidth] so rows and fields
/// do not stretch across a wide window. Phones and tablets get [child]
/// unchanged: the gate is the platform, never the window size.
class DesktopReadableWidth extends StatelessWidget {
  const DesktopReadableWidth({
    required this.child,
    this.maxWidth = desktopReadableMaxWidth,
    super.key,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    if (!isDesktop) return child;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
