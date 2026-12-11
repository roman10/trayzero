import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Shows [child] whole, or not at all when the room given is narrower than
/// it needs: for a secondary label, such as a count beside a title, that
/// reads wrongly cut short ("3 open i…"). Hidden, it paints nothing, is not
/// hit and leaves the semantics tree. It takes no width unless its parent
/// forces one (tight constraints, as under [Expanded]), when it keeps that
/// width empty.
class FitOrHide extends SingleChildRenderObjectWidget {
  const FitOrHide({required Widget super.child, super.key});

  @override
  RenderFitOrHide createRenderObject(BuildContext context) => RenderFitOrHide();
}

class RenderFitOrHide extends RenderProxyBox {
  bool _fits = true;

  /// Whether the child is shown.
  bool get fits => _fits;

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    final height = constraints.hasBoundedHeight
        ? constraints.maxHeight
        : double.infinity;
    final fits =
        !constraints.hasBoundedWidth ||
        child.getMaxIntrinsicWidth(height) <= constraints.maxWidth + 0.5;
    if (fits != _fits) {
      _fits = fits;
      markNeedsSemanticsUpdate();
    }
    child.layout(constraints.loosen(), parentUsesSize: true);
    size = constraints.constrain(
      fits ? child.size : Size(0, child.size.height),
    );
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final height = constraints.hasBoundedHeight
        ? constraints.maxHeight
        : double.infinity;
    final fits =
        !constraints.hasBoundedWidth ||
        child.getMaxIntrinsicWidth(height) <= constraints.maxWidth + 0.5;
    final size = child.getDryLayout(constraints.loosen());
    return constraints.constrain(fits ? size : Size(0, size.height));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_fits) super.paint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      _fits && super.hitTestChildren(result, position: position);

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    if (_fits) super.visitChildrenForSemantics(visitor);
  }
}
