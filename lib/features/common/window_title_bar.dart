import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform_capabilities.dart';

/// Where the window has no title bar of its own (macOS, ADR 0029): the app
/// draws to the top, with the traffic lights over it, and moves the window
/// itself. Everywhere else the widgets here add nothing.
bool get hasMergedTitleBar =>
    isDesktop && defaultTargetPlatform == TargetPlatform.macOS;

/// Height kept free below the window's top where the traffic lights are over
/// a page. `TitleBar.swift` centres them in it, as in the desktop bar. Fixed
/// points, like the lights: text scale does not change it.
const titleBarHeight = 52.0;

/// The same in the sidebar and the rail, whose first row has its own space
/// above it.
const _navigationTitleBarHeight = 40.0;

/// Between the last traffic light and what follows it in a bar.
const _buttonsGap = 12.0;

const _channel = MethodChannel('app.trayzero/title_bar');

Future<Object?> _invoke(String method) async {
  try {
    return await _channel.invokeMethod<Object?>(method);
  } on PlatformException {
    return null;
  } on MissingPluginException {
    // Widget tests have no native window.
    return null;
  }
}

/// The window's width taken by the traffic lights, from its left edge: zero
/// in full screen, where they are hidden, and without a merged title bar.
final titleBarButtonsProvider =
    NotifierProvider<TitleBarButtonsController, double>(
      TitleBarButtonsController.new,
    );

class TitleBarButtonsController extends Notifier<double> {
  @override
  double build() {
    if (!hasMergedTitleBar) return 0;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'stateChanged') _apply(call.arguments);
    });
    ref.onDispose(() => _channel.setMethodCallHandler(null));
    unawaited(load());
    return 0;
  }

  /// Asks the window. `main` waits for it, so the first page is laid out with
  /// the traffic lights in mind.
  Future<void> load() async {
    if (hasMergedTitleBar) _apply(await _invoke('getState'));
  }

  void _apply(Object? value) {
    if (value case {
      'fullScreen': final bool fullScreen,
      'buttonsEnd': final num end,
    }) {
      state = fullScreen || end <= 0 ? 0 : end + _buttonsGap;
    }
  }
}

/// Dialogs over the whole window, and over the desktop shell's page.
final rootTitleBarDialogs = TitleBarDialogs();
final shellTitleBarDialogs = TitleBarDialogs();

/// Whether a dialog is in front on the navigator this observes. Its
/// barrier covers the bars, so a strip over it moves the window meanwhile.
class TitleBarDialogs extends NavigatorObserver {
  final _open = ValueNotifier(false);

  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    // Not a bottom sheet: a tall one may reach the window's top.
    final dialog = topRoute is RawDialogRoute;
    // Pages can change while the tree is being built.
    scheduleMicrotask(() => _open.value = dialog);
  }
}

/// Room for the traffic lights in this part of the window.
///
/// The free height travels as [MediaQuery]'s top padding, as a phone's status
/// bar does: every page, dialog and [SafeArea] keeps clear of the lights
/// without knowing about them. A bar made with [TitleBarAppBar.inTitleBar]
/// moves up beside them instead.
class _TitleBar extends InheritedWidget {
  const _TitleBar({required this.buttons, required super.child});

  /// Width the lights take from this part's left edge.
  final double buttons;

  static double? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TitleBar>()?.buttons;

  @override
  bool updateShouldNotify(_TitleBar oldWidget) => buttons != oldWidget.buttons;
}

/// Put around the whole app.
class TitleBarScope extends ConsumerWidget {
  const TitleBarScope({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!hasMergedTitleBar) return child;
    final buttons = ref.watch(titleBarButtonsProvider);
    return _TitleBar(
      buttons: buttons,
      child: _withTop(
        context,
        buttons > 0 ? titleBarHeight : 0,
        TitleBarStrip(dialogs: rootTitleBarDialogs, child: child),
      ),
    );
  }
}

Widget _withTop(BuildContext context, double top, Widget child) {
  final media = MediaQuery.of(context);
  return MediaQuery(
    data: media.copyWith(
      padding: media.padding.copyWith(top: top),
      viewPadding: media.viewPadding.copyWith(top: top),
    ),
    child: child,
  );
}

/// The part of the window [start] pixels after its start edge. The traffic
/// lights can lie over the navigation before it, or reach past it.
class TitleBarPart extends StatelessWidget {
  const TitleBarPart({
    required this.start,
    required this.child,
    this.dialogs,
    super.key,
  });

  final double start;

  /// The dialogs shown over this part alone.
  final TitleBarDialogs? dialogs;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final outer = _TitleBar._of(context);
    if (outer == null) return child;
    // The lights are on the left whatever the reading direction.
    final left = Directionality.of(context) == TextDirection.ltr ? start : 0.0;
    final buttons = math.max(0.0, outer - left);
    final top = buttons > 0 ? MediaQuery.paddingOf(context).top : 0.0;
    return _TitleBar(
      buttons: buttons,
      child: _withTop(
        context,
        top,
        dialogs == null ? child : TitleBarStrip(dialogs: dialogs, child: child),
      ),
    );
  }
}

/// The sidebar or rail, below the traffic lights, with an empty strip beside
/// them that moves the window.
class TitleBarNavigation extends StatelessWidget {
  const TitleBarNavigation({required this.child, this.color, super.key});

  /// Drawn behind the traffic lights too, when [child] only starts below them.
  final Color? color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (_TitleBar._of(context) == null) return child;
    final top = math.min(
      MediaQuery.paddingOf(context).top,
      _navigationTitleBarHeight,
    );
    final navigation = _withTop(context, top, TitleBarStrip(child: child));
    final color = this.color;
    return color == null
        ? navigation
        : ColoredBox(color: color, child: navigation);
  }
}

/// Moves the window by the free height over [child], a page without a bar;
/// with [dialogs], only while one is open. Dialogs keep clear of that height.
class TitleBarStrip extends StatelessWidget {
  const TitleBarStrip({required this.child, this.dialogs, super.key});

  final Widget child;
  final TitleBarDialogs? dialogs;

  @override
  Widget build(BuildContext context) {
    if (_TitleBar._of(context) == null) return child;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          // From here on, where the free height is set.
          child: Builder(
            builder: (context) => ValueListenableBuilder(
              valueListenable:
                  dialogs?._open ?? const AlwaysStoppedAnimation(true),
              builder: (context, show, _) => SizedBox(
                height: show ? MediaQuery.paddingOf(context).top : 0,
                child: const WindowDragArea(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

extension TitleBarAppBar on AppBar {
  /// This bar at the very top of the window, beside the traffic lights where
  /// they reach into it; its empty parts move the window.
  PreferredSizeWidget inTitleBar(BuildContext context) =>
      _TitleBar._of(context) == null ? this : _TitleBarAppBar(this);
}

class _TitleBarAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _TitleBarAppBar(this.appBar);

  final AppBar appBar;

  @override
  Size get preferredSize => appBar.preferredSize;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // Without free height the lights are not over this bar: it is a pane
    // beside another, or in full screen.
    final left = media.padding.top > 0 ? _TitleBar._of(context) ?? 0.0 : 0.0;
    return WindowDragArea(
      child: SizedBox(
        height: preferredSize.height,
        // As padding, so the bar's own background reaches the window's edge.
        child: MediaQuery(
          data: media.copyWith(
            padding: media.padding.copyWith(
              left: math.max(media.padding.left, left),
              top: 0,
            ),
          ),
          child: appBar,
        ),
      ),
    );
  }
}

/// Moves the window when dragged by an empty part, and does what System
/// Settings says on a double-click, as a title bar does.
///
/// It watches the pointer instead of joining the gesture arena, so a control
/// in [child] answers a click at once. A press on a control, or on anything
/// else that listens to the pointer, is not this area's.
class WindowDragArea extends SingleChildRenderObjectWidget {
  const WindowDragArea({super.child, super.key});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      hasMergedTitleBar ? _RenderWindowDragArea() : RenderProxyBox();
}

class _RenderWindowDragArea extends RenderProxyBoxWithHitTestBehavior {
  _RenderWindowDragArea() : super(behavior: HitTestBehavior.opaque);

  /// Where a press on an empty part began, until it becomes a drag.
  Offset? _press;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    final before = result.path.length;
    hitTestChildren(result, position: position);
    final control = result.path.skip(before).any((entry) {
      final target = entry.target;
      return target is RenderPointerListener ||
          target is TextSpan && target.recognizer != null;
    });
    result.add(_DragAreaEntry(this, position, empty: !control));
    return true;
  }

  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    switch (event) {
      case PointerDownEvent():
        _press =
            entry is _DragAreaEntry &&
                entry.empty &&
                event.buttons == kPrimaryButton
            ? event.position
            : null;
      case PointerMoveEvent():
        if (_press case final press?
            when (event.position - press).distance > kPrecisePointerPanSlop) {
          _press = null;
          unawaited(_invoke('startDrag'));
        }
      case PointerUpEvent():
        // The window counts the clicks, at the system's double-click speed.
        if (_press != null) unawaited(_invoke('click'));
        _press = null;
      case PointerCancelEvent():
        _press = null;
    }
  }
}

class _DragAreaEntry extends BoxHitTestEntry {
  _DragAreaEntry(super.target, super.localPosition, {required this.empty});

  /// Nothing under the pointer answers to it.
  final bool empty;
}
