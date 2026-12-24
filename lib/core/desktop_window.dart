import 'package:flutter/services.dart';

/// Native → Flutter commands (`AppDelegate.swift`), and Flutter → native
/// `closeWindow`, `showWindow`, `raiseWindow`, `quitAccepted` and
/// `quitCancelled` (`MainFlutterWindow.swift`).
const desktopCommandsChannel = MethodChannel('app.trayzero/desktop_commands');

Future<void> invokeDesktopWindow(String method) async {
  try {
    await desktopCommandsChannel.invokeMethod<void>(method);
  } on MissingPluginException {
    // Widget tests and Linux/Windows have no such native window.
  }
}

/// Brings back a window hidden by closing it; nothing while it shows.
Future<void> showMainWindow() => invokeDesktopWindow('showWindow');

/// Shows the window if hidden or minimized and puts it in front, for a
/// question the person must see. With the menu-bar icon on, closing the window
/// only hides it (ADR 0024), so an exit guard asking inside it would be
/// invisible.
Future<void> raiseMainWindow() => invokeDesktopWindow('raiseWindow');
