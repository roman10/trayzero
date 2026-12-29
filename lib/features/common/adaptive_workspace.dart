import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'window_title_bar.dart';

const _workspaceMinHeight = 480.0;
const _scrollableKeyboardMinHeight = 320.0;

/// Tab order for a desktop page and each pane beside an inspector: the
/// page's bar (`DesktopToolbar`) first, then the rest in reading order.
/// Reading order alone would put a scrolled list's out-of-view rows, above
/// the bar, first.
final desktopPageTraversalPolicy = OrderedTraversalPolicy(
  secondary: ReadingOrderTraversalPolicy(),
);

/// Makes each vertical scroll area of a desktop page its own Tab group, so
/// Tab and Shift+Tab finish a list before moving to the controls above it.
///
/// A lazy list keeps rows that have scrolled out of view, above its
/// viewport, laid out and focusable. In reading order those rows sit above
/// a filter strip over the list, so Shift+Tab from the top visible row went
/// to the strip, then back to the scrolled-out row (which scrolls into
/// view), and so on: one row per lap, never reaching the bar. As a group
/// the list is placed by its viewport, below the strip.
///
/// Every other choice is [parent]'s, including after `copyWith`.
class DesktopScrollTabGroups extends ScrollBehavior {
  const DesktopScrollTabGroups(this.parent);

  final ScrollBehavior parent;

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    final bar = parent.buildScrollbar(context, child, details);
    return axisDirectionToAxis(details.direction) == Axis.vertical
        ? FocusTraversalGroup(child: bar)
        : bar;
  }

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => parent.buildOverscrollIndicator(context, child, details);

  @override
  ScrollBehavior copyWith({
    bool? scrollbars,
    bool? overscroll,
    Set<PointerDeviceKind>? dragDevices,
    MultitouchDragStrategy? multitouchDragStrategy,
    Set<LogicalKeyboardKey>? pointerAxisModifiers,
    ScrollPhysics? physics,
    TargetPlatform? platform,
    ScrollViewKeyboardDismissBehavior? keyboardDismissBehavior,
  }) => DesktopScrollTabGroups(
    parent.copyWith(
      scrollbars: scrollbars,
      overscroll: overscroll,
      dragDevices: dragDevices,
      multitouchDragStrategy: multitouchDragStrategy,
      pointerAxisModifiers: pointerAxisModifiers,
      physics: physics,
      platform: platform,
      keyboardDismissBehavior: keyboardDismissBehavior,
    ),
  );

  @override
  Set<PointerDeviceKind> get dragDevices => parent.dragDevices;

  @override
  MultitouchDragStrategy getMultitouchDragStrategy(BuildContext context) =>
      parent.getMultitouchDragStrategy(context);

  @override
  Set<LogicalKeyboardKey> get pointerAxisModifiers =>
      parent.pointerAxisModifiers;

  @override
  TargetPlatform getPlatform(BuildContext context) =>
      parent.getPlatform(context);

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      parent.getScrollPhysics(context);

  @override
  ScrollViewKeyboardDismissBehavior getKeyboardDismissBehavior(
    BuildContext context,
  ) => parent.getKeyboardDismissBehavior(context);

  @override
  GestureVelocityTrackerBuilder velocityTrackerBuilder(BuildContext context) =>
      parent.velocityTrackerBuilder(context);

  @override
  bool shouldNotify(DesktopScrollTabGroups oldDelegate) =>
      parent.runtimeType != oldDelegate.parent.runtimeType ||
      parent.shouldNotify(oldDelegate.parent);
}

double _workspaceTextScale(MediaQueryData media) =>
    math.max(1.0, media.textScaler.scale(14) / 14);

/// Choose the rail from the window dimensions. Its scrollable viewport can
/// shrink independently when the keyboard takes up part of the window.
///
/// With [scaleHeight] off the height needed does not grow with the text: for
/// navigation that scrolls.
bool hasNavigationRailRoom(
  BuildContext context,
  BoxConstraints constraints, {
  required double railWidth,
  required double detailWidth,
  bool scaleHeight = true,
}) {
  final media = MediaQuery.of(context);
  final scale = _workspaceTextScale(media);
  final width = constraints.maxWidth - media.padding.horizontal;
  final height = math.min(
    constraints.maxHeight,
    media.size.height - media.viewPadding.vertical,
  );
  return width >= (railWidth + detailWidth) * scale + 1 &&
      height >= _workspaceMinHeight * (scaleHeight ? scale : 1);
}

/// Use content budgets to keep short windows and large text usable.
bool hasWorkspaceRoom(
  BuildContext context,
  BoxConstraints constraints, {
  double primaryWidth = 240,
  double detailWidth = 320,
  double gap = 1,
  bool scrollablePanes = false,
}) {
  final media = MediaQuery.of(context);
  final scale = _workspaceTextScale(media);
  final keyboard = media.viewInsets.bottom;
  final usableHeight = math.min(
    constraints.maxHeight,
    media.size.height - media.padding.vertical - keyboard,
  );
  final windowHeight = math.min(
    constraints.maxHeight,
    media.size.height - media.viewPadding.vertical,
  );
  // An editor and its list can scroll in a shorter viewport while typing.
  // The full window still needs room for both panes before the keyboard opens.
  final minHeight =
      scrollablePanes &&
          keyboard > 0 &&
          windowHeight >= _workspaceMinHeight * scale
      ? _scrollableKeyboardMinHeight
      : _workspaceMinHeight;
  return constraints.maxWidth >= (primaryWidth + detailWidth) * scale + gap &&
      usableHeight >= minHeight * scale;
}

/// Tells an [AdaptiveWorkspace] detail whether it sits beside its list (a
/// side pane) or fills the window on its own.
class WorkspaceDetailScope extends InheritedWidget {
  const WorkspaceDetailScope({
    required this.sidePane,
    required super.child,
    super.key,
  });
  final bool sidePane;

  static bool sidePaneOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<WorkspaceDetailScope>()
          ?.sidePane ??
      false;

  @override
  bool updateShouldNotify(WorkspaceDetailScope oldWidget) =>
      sidePane != oldWidget.sidePane;
}

/// Tells each pane of an [AdaptiveWorkspace] whether its bar is the one that
/// holds the desktop toolbar's capture field and search: a window shows them
/// once. The list holds them beside an inspector, as in the desktop mock;
/// otherwise the wider detail does, or whichever pane is on screen alone.
class WorkspaceToolbarScope extends InheritedWidget {
  const WorkspaceToolbarScope({
    required this.hostsToolbar,
    required super.child,
    super.key,
  });
  final bool hostsToolbar;

  /// True outside any workspace: a page on its own holds the toolbar.
  static bool hostsToolbarOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<WorkspaceToolbarScope>()
          ?.hostsToolbar ??
      true;

  @override
  bool updateShouldNotify(WorkspaceToolbarScope oldWidget) =>
      hostsToolbar != oldWidget.hostsToolbar;
}

/// The detail always occupies the same element slot. Hiding the primary pane
/// therefore does not recreate editors, focus nodes, controllers or routes.
///
/// With [inspectorWidth] (the desktop inspector) the detail is a pane of
/// at least that width, growing with the window to 34% of it but no more
/// than 1.3 times that width, beside a list that takes the rest and never
/// less than [minPrimaryWidth]; both panes share
/// the messenger above (the desktop shell's) under one Scaffold: the list's
/// Undo snackbars then outlive the inspector closing and show once, across
/// the workspace.
/// Without it the list gets 40% and its own messenger, as on tablets.
class AdaptiveWorkspace extends StatelessWidget {
  const AdaptiveWorkspace({
    required this.primary,
    required this.detail,
    this.minPrimaryWidth = 240,
    this.scrollablePanes = false,
    this.inspectorWidth,
    super.key,
  });
  final Widget primary;
  final Widget detail;
  final double minPrimaryWidth;
  final bool scrollablePanes;
  final double? inspectorWidth;

  /// The share of a wide window the inspector grows to, up to
  /// [_inspectorMaxGrowth] times its width.
  static const _inspectorShare = .34;
  static const _inspectorMaxGrowth = 1.3;

  @override
  Widget build(BuildContext context) {
    final inspector = inspectorWidth;
    final hostsToolbar = WorkspaceToolbarScope.hostsToolbarOf(context);
    final panes = SafeArea(
      top: false,
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = hasWorkspaceRoom(
            context,
            constraints,
            primaryWidth: minPrimaryWidth,
            detailWidth: inspector ?? 320,
            scrollablePanes: scrollablePanes,
          );
          final scale = _workspaceTextScale(MediaQuery.of(context));
          final double width;
          if (!wide) {
            width = minPrimaryWidth * scale;
          } else if (inspector != null) {
            final detail = (constraints.maxWidth * _inspectorShare).clamp(
              inspector * scale,
              inspector * _inspectorMaxGrowth * scale,
            );
            width = math.max(
              minPrimaryWidth * scale,
              constraints.maxWidth - detail - 1,
            );
          } else {
            width = (constraints.maxWidth * .4).clamp(
              minPrimaryWidth * scale,
              constraints.maxWidth - 320 * scale - 1,
            );
          }
          // Beside the desktop inspector, Tab finishes one pane before the
          // next instead of weaving between their rows.
          Widget pane(Widget child) => inspector == null
              ? child
              : FocusTraversalGroup(
                  policy: desktopPageTraversalPolicy,
                  child: child,
                );
          // Beside an inspector the list holds the toolbar; otherwise the
          // detail does, which is also the pane left on its own.
          final listHostsToolbar = wide && inspector != null;
          final list = TickerMode(
            enabled: wide,
            child: HeroMode(
              enabled: false,
              child: WorkspaceToolbarScope(
                hostsToolbar: hostsToolbar && listHostsToolbar,
                child: pane(primary),
              ),
            ),
          );
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Offstage(
                offstage: !wide,
                child: SizedBox(
                  width: width,
                  child: ExcludeFocus(
                    excluding: !wide,
                    child: inspector == null
                        ? ScaffoldMessenger(child: list)
                        : list,
                  ),
                ),
              ),
              SizedBox(
                width: wide ? 1 : 0,
                child: ColoredBox(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              // Always wrapped, so the detail keeps its element slot when the
              // window crosses the threshold.
              Expanded(
                child: WorkspaceDetailScope(
                  sidePane: wide,
                  child: WorkspaceToolbarScope(
                    hostsToolbar: hostsToolbar && !listHostsToolbar,
                    child: TitleBarPart(
                      start: wide ? width + 1 : 0,
                      child: pane(detail),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
    final background = Theme.of(context).scaffoldBackgroundColor;
    // The route owns the surface even where system insets exclude its panes.
    if (inspector == null) return Material(color: background, child: panes);
    // An outer Scaffold makes the panes' own Scaffolds nested ones, so the
    // shared messenger shows each snackbar once, here.
    return Scaffold(
      backgroundColor: background,
      resizeToAvoidBottomInset: false,
      body: panes,
    );
  }
}

/// One scrollable reading order in compact windows; two content columns when
/// space permits. Flex retains children when its direction changes.
class AdaptiveWorkbench extends StatelessWidget {
  const AdaptiveWorkbench({
    required this.primary,
    required this.detail,
    this.padding = EdgeInsets.zero,
    super.key,
  });
  final Widget primary;
  final Widget detail;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, viewport) => SingleChildScrollView(
      padding: padding,
      child: LayoutBuilder(
        builder: (context, content) {
          // Measure before introducing the scroll view's unbounded height. The
          // app bar, safe areas and content padding all consume usable room.
          final insets = padding.resolve(Directionality.of(context));
          final constraints = BoxConstraints(
            maxWidth: content.maxWidth,
            maxHeight: math.max(0, viewport.maxHeight - insets.vertical),
          );
          final wide = hasWorkspaceRoom(context, constraints, gap: 20);
          final scale = _workspaceTextScale(MediaQuery.of(context));
          final primaryWidth = wide
              ? (content.maxWidth * .42).clamp(
                  240 * scale,
                  content.maxWidth - 320 * scale - 20,
                )
              : content.maxWidth;
          return Flex(
            direction: wide ? Axis.horizontal : Axis.vertical,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: primaryWidth, child: primary),
              SizedBox(width: wide ? 20 : 0, height: wide ? 0 : 20),
              SizedBox(
                width: wide
                    ? content.maxWidth - primaryWidth - 20
                    : content.maxWidth,
                child: detail,
              ),
            ],
          );
        },
      ),
    ),
  );
}
