import 'dart:async';
import 'dart:ui' show AppExitResponse;

import 'package:flutter/widgets.dart';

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
    return response;
  }
}
