import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every test file runs through here.
///
/// The app builds a `PlatformMenuBar` on macOS, and the test engine has no
/// menu plugin: without an answer on `flutter/menu` every macOS-variant test
/// would fail with a MissingPluginException. Tests that read the menus set
/// their own handler.
///
/// Only where a test binding already exists (`testWidgets` creates one when
/// it is declared): plain Dart tests keep running without one, with real
/// sockets and HTTP.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  setUp(() {
    if (BindingBase.debugBindingType() == null) return;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.menu, (_) async => null);
  });
  await testMain();
}
