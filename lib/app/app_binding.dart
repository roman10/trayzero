import 'dart:async';
import 'dart:ui' show AppExitResponse;

import 'package:flutter/widgets.dart';

import '../core/desktop_window.dart';

/// The app's binding: runs [beforeExit] once a desktop quit is certain.
///
/// An exit listener cannot do this. Every listener is asked, and a later one
/// (an unsaved capture draft) can still cancel the quit.
class TrayzeroBinding extends WidgetsFlutterBinding {
  static TrayzeroBinding? _instance;

  static TrayzeroBinding ensureInitialized() => _instance ??= TrayzeroBinding();

  /// Closes what must not outlive the Dart VM: SQLite calls back into Dart
  /// as it closes, which aborts the process if the VM is already going down.
  Future<void> Function()? beforeExit;

  /// A quit never waits longer than this for [beforeExit].
  static const exitTimeout = Duration(seconds: 3);

  /// Tells the Mac app how a quit was answered, once [beforeExit] is done:
  /// until then it ignores further quits (`AppDelegate.swift`).
  Future<void> Function(bool quits) reportAnswer = (quits) =>
      invokeDesktopWindow(quits ? 'quitAccepted' : 'quitCancelled');

  @override
  Future<AppExitResponse> handleRequestAppExit() async {
    final response = await super.handleRequestAppExit();
    if (response == AppExitResponse.exit) {
      try {
        await beforeExit?.call().timeout(exitTimeout);
      } catch (error) {
        debugPrint('[exit] cleanup FAILED: $error');
      }
    }
    try {
      await reportAnswer(response == AppExitResponse.exit);
    } catch (error) {
      debugPrint('[exit] answer not reported: $error');
    }
    return response;
  }
}
