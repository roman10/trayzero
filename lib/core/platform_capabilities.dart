import 'package:flutter/foundation.dart';

/// Native desktop runner classification, independent of window size.
bool isDesktopPlatform(TargetPlatform platform) => switch (platform) {
  TargetPlatform.macOS ||
  TargetPlatform.windows ||
  TargetPlatform.linux => true,
  _ => false,
};

bool get isDesktop => !kIsWeb && isDesktopPlatform(defaultTargetPlatform);

/// Platforms with Trayzero home-screen widgets (Android and iOS).
bool get hasHomeScreenWidgets =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);
