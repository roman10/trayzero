import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme.dart';

/// Gives Android a default system bar style based on the painted surface.
/// An AppBar can still supply its own status bar style at the top of the view.
class AndroidSystemBars extends StatelessWidget {
  const AndroidSystemBars({
    required this.backgroundColor,
    required this.child,
    super.key,
  });

  final Color backgroundColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return child;

    final iconBrightness = backgroundColor.contrastingForeground == Colors.black
        ? Brightness.dark
        : Brightness.light;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarIconBrightness: iconBrightness,
        systemNavigationBarColor: backgroundColor,
        systemNavigationBarIconBrightness: iconBrightness,
        // Android's three-button scrim follows the device theme, which can
        // differ from the app's selected appearance.
        systemNavigationBarContrastEnforced: false,
      ),
      child: child,
    );
  }
}
