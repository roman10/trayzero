import 'dart:async';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/gen/app_localizations.dart';
import '../common/window_title_bar.dart';
import '../settings/settings_controller.dart' show sharedPreferencesProvider;
import 'desktop_toolbar.dart' show desktopToolbarHeight;
import 'shell_destinations.dart';

const _kSidebarWidth = 'sidebar_width_v1';

/// The grab area straddles the sidebar's end border, mostly on the page side
/// to stay clear of the sidebar's scrollbar.
const _grabWidth = 8.0;
const _grabInsideSidebar = 3.0;

/// How far an arrow key, or a screen reader's increase, moves the divider.
const _keyboardStep = 16.0;

/// Finds the divider between the desktop sidebar and the page in tests.
const sidebarDividerKey = ValueKey('sidebar-divider');

/// The width the user chose for the desktop sidebar, at 1x text. Kept on
/// this computer across launches. A window too narrow for it shows a
/// narrower sidebar without changing the choice.
class SidebarWidthPreference extends StateNotifier<double> {
  SidebarWidthPreference(this._prefs) : super(_read(_prefs));

  final SharedPreferences _prefs;

  static double _read(SharedPreferences prefs) {
    final saved = prefs.get(_kSidebarWidth);
    return saved is num && saved.isFinite
        ? _inRange(saved.toDouble())
        : desktopSidebarWidth;
  }

  static double _inRange(double width) =>
      width.clamp(desktopSidebarMinWidth, desktopSidebarMaxWidth);

  Future<void> set(double width) async {
    final next = _inRange(width);
    if (state == next) return;
    state = next;
    if (next == desktopSidebarWidth) {
      await _prefs.remove(_kSidebarWidth);
    } else {
      await _prefs.setDouble(_kSidebarWidth, next);
    }
  }
}

final sidebarWidthProvider =
    StateNotifierProvider<SidebarWidthPreference, double>(
      (ref) => SidebarWidthPreference(ref.watch(sharedPreferencesProvider)),
    );

/// The shell's navigation beside its page. With a [sidebar] the user sets
/// its width by the divider between them.
///
/// The width lives here, below the widgets it lays out, so a drag lays the
/// page and the sidebar out again without building them again.
class ShellPanes extends ConsumerStatefulWidget {
  const ShellPanes({
    required this.page,
    required this.rail,
    required this.railInset,
    required this.sidebar,
    required this.maxSidebarWidth,
    required this.scale,
    super.key,
  });

  final Widget page;

  /// Positioned by itself in a [Stack]; it may be offstage.
  final Widget rail;

  /// Room the page leaves at its start while there is no [sidebar].
  final double railInset;

  /// Null while the window shows the rail, or no navigation.
  final Widget? sidebar;

  /// The widest sidebar this window has room for, at 1x text. At least
  /// [desktopSidebarWidth] whenever there is a [sidebar].
  final double maxSidebarWidth;

  /// The text scale all the widths here are multiplied by.
  final double scale;

  @override
  ConsumerState<ShellPanes> createState() => _ShellPanesState();
}

class _ShellPanesState extends ConsumerState<ShellPanes> {
  /// The width under the pointer during a drag, which may be past a limit.
  double? _dragged;
  double _dragStartWidth = 0;
  double _dragStartX = 0;

  final _dividerFocus = FocusNode(debugLabel: 'Sidebar divider');
  late final _actions = <Type, Action<Intent>>{
    DirectionalFocusIntent: _DirectionalFocusPast(_dividerFocus),
  };

  @override
  void didUpdateWidget(ShellPanes oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The divider went away under the pointer: nothing was let go, so
    // nothing is saved.
    if (widget.sidebar == null) _dragged = null;
  }

  @override
  void dispose() {
    _dividerFocus.dispose();
    super.dispose();
  }

  /// [width] as this window can show it.
  double _fit(double width) =>
      width.clamp(desktopSidebarMinWidth, widget.maxSidebarWidth);

  void _save(double width) =>
      unawaited(ref.read(sidebarWidthProvider.notifier).set(width));

  void _onDragStart(DragStartDetails details) => setState(() {
    _dragStartX = details.globalPosition.dx;
    _dragStartWidth = _fit(ref.read(sidebarWidthProvider));
    _dragged = _dragStartWidth;
  });

  void _onDragUpdate(DragUpdateDetails details) {
    if (_dragged == null) return;
    final moved = details.globalPosition.dx - _dragStartX;
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final scale = widget.scale;
    // Whole pixels, so the sidebar's text stays sharp.
    final width =
        (_dragStartWidth * scale + (ltr ? moved : -moved)).roundToDouble() /
        scale;
    if (width != _dragged) setState(() => _dragged = width);
  }

  void _onDragEnd(DragEndDetails details) {
    final dragged = _dragged;
    if (dragged == null) return;
    final width = _fit(dragged);
    // Pushing against a narrow window's limit is not a new choice.
    if (width != _dragStartWidth) _save(width);
    setState(() => _dragged = null);
  }

  /// Moves the divider to [width], as far as the window allows.
  void _moveTo(double width) {
    if (_dragged != null) return;
    final next = _fit(width);
    if (next != _fit(ref.read(sidebarWidthProvider))) _save(next);
  }

  void _moveBy(double change) =>
      _moveTo(_fit(ref.read(sidebarWidthProvider)) + change);

  @override
  Widget build(BuildContext context) {
    final sidebar = widget.sidebar;
    final scale = widget.scale;
    final dragging = _dragged != null;
    final width = sidebar == null
        ? 0.0
        : _fit(_dragged ?? ref.watch(sidebarWidthProvider));
    return Actions(
      actions: _actions,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: sidebar == null ? widget.railInset : width * scale,
            ),
            child: widget.page,
          ),
          widget.rail,
          if (sidebar != null) ...[
            PositionedDirectional(
              key: const ValueKey('sidebar'),
              start: 0,
              top: 0,
              bottom: 0,
              width: width * scale,
              child: sidebar,
            ),
            // The pointer leaves the divider when it is dragged past a
            // limit; until it is let go, nothing under it reacts and the
            // cursor stays the same.
            if (dragging)
              const Positioned.fill(
                key: ValueKey('sidebar-drag'),
                child: MouseRegion(cursor: SystemMouseCursors.resizeLeftRight),
              ),
            PositionedDirectional(
              key: const ValueKey('sidebar-divider-place'),
              start: width * scale - _grabInsideSidebar,
              // In a merged title bar, the page's bar moves the window.
              top: hasMergedTitleBar ? desktopToolbarHeight * scale : 0,
              bottom: 0,
              width: _grabWidth,
              // A press on it is not a click outside the field being typed
              // in, which would lose the caret.
              child: TextFieldTapRegion(
                child: _SidebarDivider(
                  key: sidebarDividerKey,
                  focusNode: _dividerFocus,
                  width: width,
                  maxWidth: widget.maxSidebarWidth,
                  dragging: dragging,
                  onDragStart: _onDragStart,
                  onDragUpdate: _onDragUpdate,
                  onDragEnd: _onDragEnd,
                  onReset: () => _save(desktopSidebarWidth),
                  onMoveBy: _moveBy,
                  onMoveTo: _moveTo,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Moves focus with the arrow keys as if the divider were not there: it is
/// next to every row of the sidebar and the page, so ← and → would otherwise
/// always land on it. Tab reaches it.
class _DirectionalFocusPast extends DirectionalFocusAction {
  _DirectionalFocusPast(this.divider);

  final FocusNode divider;

  @override
  void invoke(DirectionalFocusIntent intent) {
    divider.skipTraversal = true;
    super.invoke(intent);
    divider.skipTraversal = false;
  }
}

/// The sidebar's edge as a control. At rest it draws nothing over the
/// sidebar's own border.
class _SidebarDivider extends StatefulWidget {
  const _SidebarDivider({
    required this.focusNode,
    required this.width,
    required this.maxWidth,
    required this.dragging,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.onReset,
    required this.onMoveBy,
    required this.onMoveTo,
    super.key,
  });

  final FocusNode focusNode;

  /// The sidebar's width, and the widest it can be now, at 1x text.
  final double width;
  final double maxWidth;
  final bool dragging;
  final GestureDragStartCallback onDragStart;
  final GestureDragUpdateCallback onDragUpdate;
  final GestureDragEndCallback onDragEnd;
  final VoidCallback onReset;
  final ValueChanged<double> onMoveBy;
  final ValueChanged<double> onMoveTo;

  @override
  State<_SidebarDivider> createState() => _SidebarDividerState();
}

class _SidebarDividerState extends State<_SidebarDivider> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final width = widget.width;
    final canGrow = width < widget.maxWidth;
    final canShrink = width > desktopSidebarMinWidth;
    String value(double width) =>
        '${width.clamp(desktopSidebarMinWidth, widget.maxWidth).round()} px';
    final active = widget.dragging || _focused;
    final still = MediaQuery.disableAnimationsOf(context);
    final line = active ? scheme.primary : scheme.onSurfaceVariant;
    // ← and → move the divider that way, whatever the reading direction.
    void step(double right) => widget.onMoveBy(ltr ? right : -right);

    final control = CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            step(-_keyboardStep),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            step(_keyboardStep),
        const SingleActivator(LogicalKeyboardKey.home): () =>
            widget.onMoveTo(desktopSidebarMinWidth),
        const SingleActivator(LogicalKeyboardKey.end): () =>
            widget.onMoveTo(widget.maxWidth),
      },
      child: FocusableActionDetector(
        focusNode: widget.focusNode,
        mouseCursor: SystemMouseCursors.resizeLeftRight,
        onShowHoverHighlight: (value) => setState(() => _hovered = value),
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          // Measured from the press, so the edge stays under the pointer.
          dragStartBehavior: DragStartBehavior.down,
          // Not a trackpad's two-finger scroll.
          supportedDevices: const {
            PointerDeviceKind.mouse,
            PointerDeviceKind.touch,
            PointerDeviceKind.stylus,
            PointerDeviceKind.invertedStylus,
          },
          onDoubleTap: widget.onReset,
          onHorizontalDragStart: widget.onDragStart,
          onHorizontalDragUpdate: widget.onDragUpdate,
          onHorizontalDragEnd: widget.onDragEnd,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              // Over the sidebar's 1px border and the pixel after it.
              padding: const EdgeInsetsDirectional.only(
                start: _grabInsideSidebar - 1,
              ),
              child: AnimatedContainer(
                width: 2,
                height: double.infinity,
                // A pointer only passing over it shows nothing.
                duration: active || still
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                curve: const Interval(.4, 1),
                color: active || _hovered ? line : line.withValues(alpha: 0),
              ),
            ),
          ),
        ),
      ),
    );
    final strings = AppLocalizations.of(context);
    void grow() => widget.onMoveBy(_keyboardStep);
    void shrink() => widget.onMoveBy(-_keyboardStep);

    // Flutter's macOS bridge forwards AXPress, but drops AXIncrement and
    // AXDecrement. Give each action its own non-overlapping accessibility
    // frame without adding pointer handlers or keyboard focus stops.
    if (Theme.of(context).platform == TargetPlatform.macOS) {
      Widget action(String label, bool enabled, VoidCallback onTap) {
        return Expanded(
          child: Semantics(
            container: true,
            button: true,
            enabled: enabled,
            label: label,
            value: value(width),
            onTap: enabled ? onTap : null,
            child: const SizedBox.expand(),
          ),
        );
      }

      return Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(child: control),
          Column(
            children: [
              action(strings.widenSidebar, canGrow, grow),
              action(strings.narrowSidebar, canShrink, shrink),
            ],
          ),
        ],
      );
    }
    return Semantics(
      container: true,
      slider: true,
      label: strings.sidebarWidth,
      value: value(width),
      increasedValue: canGrow ? value(width + _keyboardStep) : null,
      decreasedValue: canShrink ? value(width - _keyboardStep) : null,
      onIncrease: canGrow ? grow : null,
      onDecrease: canShrink ? shrink : null,
      child: control,
    );
  }
}
