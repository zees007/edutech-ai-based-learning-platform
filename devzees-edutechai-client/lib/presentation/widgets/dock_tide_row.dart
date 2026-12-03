import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Equal-height horizontal row that lays out equal-width cards using their
/// real laid-out height and paints/hit-tests them in ascending [tideFactors]
/// order so magnified Dock-tide cards always rise cleanly above neighbors.
class DockTideRow extends MultiChildRenderObjectWidget {
  final double gap;
  final List<double> tideFactors;

  const DockTideRow({
    super.key,
    required this.gap,
    required this.tideFactors,
    required super.children,
  });

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderDockTideRow(gap, tideFactors);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) {
    (renderObject as _RenderDockTideRow)
      ..gap = gap
      ..tideFactors = tideFactors;
  }
}

class _DockTideParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderDockTideRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _DockTideParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _DockTideParentData> {
  double _gap;
  List<double> _tideFactors;

  _RenderDockTideRow(this._gap, this._tideFactors);

  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  set tideFactors(List<double> value) {
    _tideFactors = value;
    markNeedsPaint();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _DockTideParentData) {
      child.parentData = _DockTideParentData();
    }
  }

  double _cardWidthFor(double totalWidth) {
    if (childCount == 0) return 0.0;
    return ((totalWidth - (_gap * (childCount - 1))) / childCount)
        .floorToDouble()
        .clamp(0.0, double.infinity);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    if (childCount == 0) return constraints.constrain(Size.zero);
    final double cardWidth = _cardWidthFor(constraints.maxWidth);
    final BoxConstraints childConstraints = BoxConstraints(
      minWidth: cardWidth,
      maxWidth: cardWidth,
      minHeight: 0.0,
      maxHeight: double.infinity,
    );
    double maxHeight = 0.0;
    RenderBox? child = firstChild;
    while (child != null) {
      maxHeight = math.max(
        maxHeight,
        child.getDryLayout(childConstraints).height,
      );
      child = childAfter(child);
    }
    return Size(constraints.maxWidth, constraints.constrainHeight(maxHeight));
  }

  @override
  void performLayout() {
    if (childCount == 0) {
      size = constraints.constrain(Size.zero);
      return;
    }

    final double totalWidth = constraints.maxWidth;
    final double cardWidth = _cardWidthFor(totalWidth);
    final BoxConstraints naturalConstraints = BoxConstraints(
      minWidth: cardWidth,
      maxWidth: cardWidth,
      minHeight: 0.0,
      maxHeight: double.infinity,
    );

    double maxHeight = 0.0;
    RenderBox? child = firstChild;
    while (child != null) {
      child.layout(naturalConstraints, parentUsesSize: true);
      maxHeight = math.max(maxHeight, child.size.height);
      child = childAfter(child);
    }

    final double finalHeight = constraints.constrainHeight(maxHeight);
    final BoxConstraints stretchedConstraints = BoxConstraints.tightFor(
      width: cardWidth,
      height: finalHeight,
    );

    final double totalUsedWidth =
        (cardWidth * childCount) + (_gap * (childCount - 1));
    double dx = math.max(0.0, (totalWidth - totalUsedWidth) / 2.0);

    child = firstChild;
    while (child != null) {
      if ((child.size.height - finalHeight).abs() > 0.01) {
        child.layout(stretchedConstraints, parentUsesSize: true);
      }
      final _DockTideParentData childParentData =
          child.parentData! as _DockTideParentData;
      childParentData.offset = Offset(dx, 0.0);
      dx += cardWidth + _gap;
      child = childAfter(child);
    }

    size = Size(totalWidth, finalHeight);
  }

  List<({int index, RenderBox child, double tide})> _sortedChildren() {
    final List<({int index, RenderBox child, double tide})> list = [];
    int idx = 0;
    RenderBox? child = firstChild;
    while (child != null) {
      final double tide = idx < _tideFactors.length ? _tideFactors[idx] : 0.0;
      list.add((index: idx, child: child, tide: tide));
      idx++;
      child = childAfter(child);
    }
    list.sort((a, b) => a.tide.compareTo(b.tide));
    return list;
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final sorted = _sortedChildren();
    for (int i = sorted.length - 1; i >= 0; i--) {
      final child = sorted[i].child;
      final _DockTideParentData childParentData =
          child.parentData! as _DockTideParentData;
      final bool isHit = result.addWithPaintOffset(
        offset: childParentData.offset,
        position: position,
        hitTest: (BoxHitTestResult result, Offset transformed) {
          return child.hitTest(result, position: transformed);
        },
      );
      if (isHit) return true;
    }
    return false;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final entry in _sortedChildren()) {
      final _DockTideParentData childParentData =
          entry.child.parentData! as _DockTideParentData;
      context.paintChild(entry.child, childParentData.offset + offset);
    }
  }
}
