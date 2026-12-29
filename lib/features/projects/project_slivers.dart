import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';

import '../../domain/entities/entities.dart';

/// A project's steps as a sliver of the page, so only the rows near the
/// viewport are built. It behaves as a `ReorderableListView` with its own
/// drag handles (the same lifted look, screen-reader moves and row state
/// kept through a move), and, because it shares the page's scrolling with
/// what comes after it:
/// - a dragged row stays within about a row's height of the steps, so holding
///   it at the screen's edge stops scrolling where the steps end;
/// - scrolling the page during a drag moves the drop place with it.
class ProjectStepsSliver extends SliverReorderableList {
  ProjectStepsSliver({
    required super.itemCount,
    required super.onReorderItem,
    required IndexedWidgetBuilder rowBuilder,
    ReorderItemProxyDecorator? proxyDecorator,
    super.key,
  }) : super(
         itemBuilder: (context, index) {
           final row = rowBuilder(context, index);
           return KeyedSubtree(
             key: _StepRowKey(row.key!, SliverReorderableList.of(context)),
             child: row,
           );
         },
         proxyDecorator: proxyDecorator ?? _lifted,
         dragBoundaryProvider: _StepsBoundary.new,
       );

  /// `ReorderableListView`'s default look for the row being dragged.
  static Widget _lifted(Widget child, int _, Animation<double> animation) =>
      AnimatedBuilder(
        animation: animation,
        builder: (_, child) => Material(
          elevation: lerpDouble(
            0,
            6,
            Curves.easeInOut.transform(animation.value),
          )!,
          child: child,
        ),
        child: child,
      );

  @override
  ProjectStepsSliverState createState() => ProjectStepsSliverState();
}

class ProjectStepsSliverState extends SliverReorderableListState {
  Drag? _drag;
  ScrollPosition? _dragScroll;
  bool _refreshScheduled = false;

  @override
  void startItemDragReorder({
    required int index,
    required PointerDownEvent event,
    required MultiDragGestureRecognizer recognizer,
  }) {
    super.startItemDragReorder(
      index: index,
      event: event,
      recognizer: recognizer,
    );
    final start = recognizer.onStart;
    recognizer.onStart = (position) {
      final drag = start?.call(position);
      if (drag == null) return null;
      _drag = drag;
      _dragScroll = Scrollable.of(context).position
        ..addListener(_onScrollDuringDrag);
      return _StepDrag(drag, _dragEnded);
    };
  }

  @override
  void cancelReorder() {
    _dragEnded();
    super.cancelReorder();
  }

  @override
  void dispose() {
    _dragEnded();
    super.dispose();
  }

  void _dragEnded() {
    _drag = null;
    _dragScroll?.removeListener(_onScrollDuringDrag);
    _dragScroll = null;
  }

  /// The pointer may rest while the rows move under it: judge the drop place
  /// and the steps' edges again once they are laid out.
  void _onScrollDuringDrag() {
    if (_refreshScheduled) return;
    _refreshScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshScheduled = false;
      if (mounted) _drag?.update(DragUpdateDetails(globalPosition: Offset.zero));
    });
  }

  /// Scrolls until row [index] is built, then calls [onBuilt]. Row heights
  /// vary, so each jump goes by the average row and the next one corrects it.
  void buildRow(int index, VoidCallback onBuilt, {int attempts = 12}) {
    final sliver = context.findRenderObject()! as RenderSliverMultiBoxAdaptor;
    final first = sliver.firstChild;
    if (first == null || attempts == 0) return onBuilt();
    final firstIndex = sliver.indexOf(first);
    final lastIndex = sliver.indexOf(sliver.lastChild!);
    if (index >= firstIndex && index <= lastIndex) return onBuilt();

    final below = index > lastIndex;
    final known = below ? sliver.lastChild! : first;
    final average = sliver.geometry!.scrollExtent / widget.itemCount;
    final offset =
        sliver.constraints.precedingScrollExtent +
        sliver.childScrollOffset(known)! +
        (index - sliver.indexOf(known)) * average;
    final position = Scrollable.of(context).position;
    position.jumpTo(
      (below ? offset - position.viewportDimension : offset).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) buildRow(index, onBuilt, attempts: attempts - 1);
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }
}

/// Keeps a row's state when it moves: the list's own key for a row changes
/// with its index.
class _StepRowKey extends GlobalObjectKey {
  const _StepRowKey(this.row, this.list) : super(row);

  final Key row;
  final State list;

  @override
  bool operator ==(Object other) =>
      other is _StepRowKey && other.row == row && other.list == list;

  @override
  int get hashCode => Object.hash(row, list);
}

class _StepDrag implements Drag {
  _StepDrag(this._drag, this._onDone);

  final Drag _drag;
  final VoidCallback _onDone;

  @override
  void update(DragUpdateDetails details) => _drag.update(details);

  @override
  void end(DragEndDetails details) {
    _onDone();
    _drag.end(details);
  }

  @override
  void cancel() {
    _onDone();
    _drag.cancel();
  }
}

/// The steps' extent on screen, and a little over one dragged row more on
/// either side: wholly past the first or last step, it drops there.
class _StepsBoundary implements DragBoundaryDelegate<Rect> {
  _StepsBoundary(this._list);

  /// The [ProjectStepsSliver]'s context.
  final BuildContext _list;

  @override
  bool isWithinBoundary(Rect row) => nearestPositionWithinBoundary(row) == row;

  @override
  Rect nearestPositionWithinBoundary(Rect row) {
    final sliver = _list.findRenderObject()! as RenderSliver;
    final scrollable = Scrollable.of(_list);
    final page = scrollable.context.findRenderObject()! as RenderBox;
    final start =
        page.localToGlobal(Offset.zero).dy +
        sliver.constraints.precedingScrollExtent -
        scrollable.position.pixels;
    final end = start + sliver.geometry!.scrollExtent;
    const slack = 8.0;
    final top = math.max(
      start - row.height - slack,
      math.min(row.top, end + slack),
    );
    return Offset(row.left, top) & row.size;
  }
}

/// A project's list of [items] below its steps, built as it scrolls into
/// view. A row keeps its state when the rows around it change.
Widget projectItemsSliver(List<Item> items, Widget Function(Item item) row) {
  late final indices = {
    for (final (index, item) in items.indexed) _itemKey(item): index,
  };
  return SliverList.builder(
    itemCount: items.length,
    findChildIndexCallback: (key) => indices[key],
    itemBuilder: (_, index) =>
        KeyedSubtree(key: _itemKey(items[index]), child: row(items[index])),
  );
}

ValueKey<(String,)> _itemKey(Item item) => ValueKey((item.id,));
