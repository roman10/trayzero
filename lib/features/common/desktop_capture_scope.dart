import 'package:flutter/widgets.dart';

/// Marks the part of the desktop window whose toolbar shows the persistent
/// "Capture to Inbox" field.
///
/// While [active], the floating Capture button stands down (the field does
/// its job) and ⌘N / Ctrl+N focuses the field instead of opening the capture
/// sheet. The scope stays in the tree while the window is too narrow for the
/// sidebar, with [active] false, so the shell's content keeps its place.
class DesktopCaptureScope extends InheritedWidget {
  const DesktopCaptureScope({
    required this.active,
    required this.focusField,
    required super.child,
    super.key,
  });

  /// Whether the capture field is on screen.
  final bool active;

  /// Moves keyboard focus to the capture field.
  final VoidCallback focusField;

  /// The active scope around [context], without depending on it. For
  /// commands that run outside a build.
  static DesktopCaptureScope? activeOf(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<DesktopCaptureScope>();
    return scope != null && scope.active ? scope : null;
  }

  /// Whether a capture field is on screen around [context]; rebuilds the
  /// caller when that changes.
  static bool isActive(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<DesktopCaptureScope>()
          ?.active ??
      false;

  @override
  bool updateShouldNotify(DesktopCaptureScope oldWidget) =>
      active != oldWidget.active;
}
