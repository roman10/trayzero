import 'package:flutter/foundation.dart';

/// Native desktop runner classification, independent of window size.
bool isDesktopPlatform(TargetPlatform platform) => switch (platform) {
  TargetPlatform.macOS ||
  TargetPlatform.windows ||
  TargetPlatform.linux => true,
  _ => false,
};

bool get isDesktop => !kIsWeb && isDesktopPlatform(defaultTargetPlatform);

bool get isPhonePlatform =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.android);

bool get hasAndroidWidgetClock =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// Platforms with Trayzero home-screen widgets (Android and iOS).
bool get hasHomeScreenWidgets =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// The Mac's desktop and Notification Center widgets (ADR 0036). Whether this
/// copy may use them (macOS version, signature) is for the native side to say.
bool get hasMacWidgets =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;
