import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/appearance_controller.dart';
import '../../core/appearance_preferences.dart';
import '../../core/platform_capabilities.dart';

/// Applies the chosen text size to everything in the window (ADR 0035), on
/// top of the system's own: Windows and Linux report one, macOS does not.
/// Icons follow it (see `AppTheme`). Phones and tablets get [child] as is.
class DesktopTextSize extends ConsumerWidget {
  const DesktopTextSize({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!isDesktop) return child;
    final percent = ref.watch(appearanceProvider.select((a) => a.textSize));
    final system = MediaQuery.textScalerOf(context);
    // Always wrapped, so changing the size keeps the pages' state.
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: percent == defaultTextSizePercent
            ? system
            : TextScaler.linear(system.scale(14) / 14 * percent / 100),
      ),
      child: child,
    );
  }
}
