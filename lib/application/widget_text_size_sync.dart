import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/home_widget_bridge.dart';
import '../features/settings/settings_controller.dart';

/// Mirrors Appearance › Widget text to native widget storage: once at
/// startup, so widgets placed before an update or reinstall pick it up, and
/// after every change. A failed write is retried on the next launch.
ProviderSubscription<WidgetTextSize> syncWidgetTextSize(
  ProviderContainer container,
  HomeWidgetBridge bridge,
) => container.listen<WidgetTextSize>(
  widgetTextSizeProvider,
  (_, size) => unawaited(
    bridge.publishWidgetTextSize(size).catchError((Object error) {
      debugPrint('[widget] text size publish FAILED: $error');
    }),
  ),
  fireImmediately: true,
);
