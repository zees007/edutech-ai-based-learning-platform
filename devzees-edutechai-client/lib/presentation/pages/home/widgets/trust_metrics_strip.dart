import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/section_badge_pill.dart';
import 'package:devzees_edutechai_client/presentation/widgets/interactive_3d_card.dart';

class _TrustMetric {
  final String number;
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;

  const _TrustMetric({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
  });
}

/// 4-card credibility & coverage strip styled consistently with [HowItWorksSection]
/// and [UseCasesSection].
class TrustMetricsStrip extends StatefulWidget {
  const TrustMetricsStrip({super.key});

  @override
  State<TrustMetricsStrip> createState() => _TrustMetricsStripState();
}

class _TrustMetricsStripState extends State<TrustMetricsStrip> {
  double? _cursorNormalizedX;
  int? _hoveredCardIndex;

  static const List<_TrustMetric> _metrics = [
    _TrustMetric(
      number: '250M+',
      title: 'Research Papers',
      subtitle: 'arXiv, OpenAlex & Semantic Scholar',
      color: AppColors.blueLight,
      icon: Icons.menu_book_rounded,
    ),
    _TrustMetric(
      number: '5',
      title: 'Education Levels',
      subtitle: 'Middle School through Graduate',
      color: AppColors.purpleLight,
      icon: Icons.school_rounded,
    ),
    _TrustMetric(
      number: '3',
      title: 'Learning Modes',
      subtitle: 'Visual, Deep Dive & Bite-Sized',
      color: AppColors.accentAmber,
      icon: Icons.tune_rounded,
    ),
    _TrustMetric(
      number: '10',
      title: 'Free Study Journeys / Month',
      subtitle: 'Start free • No credit card needed',
      color: AppColors.emerald,
      icon: Icons.auto_awesome_rounded,
    ),
  ];

  double _tideFactorForIndex(int index) {
    if (_cursorNormalizedX == null && _hoveredCardIndex == null) return 0.0;
    final double cursorCardPos = _cursorNormalizedX != null
        ? (_cursorNormalizedX! * _metrics.length) - 0.5
        : _hoveredCardIndex!.toDouble();
    final double distance = (index - cursorCardPos).abs();
    return math.exp(-(distance * distance) / 1.15);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SectionBadgePill(
          label: 'PLATFORM SCALE & COVERAGE',
          dotColor: AppColors.emerald,
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final bool isCompact = !Responsive.isDesktop(context);
            if (isCompact) {
              return Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xE0090A14),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.09),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.45),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(21),
                  child: Column(
                    children: [
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _UnifiedMobileMetricCell(
                                metric: _metrics[0],
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(21),
                                ),
                              ),
                            ),
                            Container(
                              width: 1,
                              color: Colors.white.withValues(alpha: 0.08),
                            ),
                            Expanded(
                              child: _UnifiedMobileMetricCell(
                                metric: _metrics[1],
                                borderRadius: const BorderRadius.only(
                                  topRight: Radius.circular(21),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        height: 1,
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _UnifiedMobileMetricCell(
                                metric: _metrics[2],
                                borderRadius: const BorderRadius.only(
                                  bottomLeft: Radius.circular(21),
                                ),
                              ),
                            ),
                            Container(
                              width: 1,
                              color: Colors.white.withValues(alpha: 0.08),
                            ),
                            Expanded(
                              child: _UnifiedMobileMetricCell(
                                metric: _metrics[3],
                                borderRadius: const BorderRadius.only(
                                  bottomRight: Radius.circular(21),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            final List<double> tideFactors = List.generate(
              _metrics.length,
              _tideFactorForIndex,
            );

            return MouseRegion(
              onHover: (event) {
                if (constraints.maxWidth <= 0) return;
                final double norm =
                    (event.localPosition.dx / constraints.maxWidth).clamp(
                      0.0,
                      1.0,
                    );
                setState(() => _cursorNormalizedX = norm);
              },
              onExit: (_) {
                setState(() {
                  _cursorNormalizedX = null;
                  _hoveredCardIndex = null;
                });
              },
              child: _DockTideRow(
                gap: 16.0,
                tideFactors: tideFactors,
                children: List.generate(_metrics.length, (i) {
                  return _TrustMetricCard(
                    metric: _metrics[i],
                    tideFactor: tideFactors[i],
                    onHoverChanged: (hovering) {
                      setState(() {
                        if (hovering) {
                          _hoveredCardIndex = i;
                        } else if (_hoveredCardIndex == i) {
                          _hoveredCardIndex = null;
                        }
                      });
                    },
                  );
                }),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _TrustMetricCard extends StatefulWidget {
  final _TrustMetric metric;
  final double tideFactor;
  final ValueChanged<bool> onHoverChanged;

  const _TrustMetricCard({
    required this.metric,
    required this.tideFactor,
    required this.onHoverChanged,
  });

  @override
  State<_TrustMetricCard> createState() => _TrustMetricCardState();
}

class _TrustMetricCardState extends State<_TrustMetricCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final metric = widget.metric;
    final double tide = widget.tideFactor;
    final Color borderColor = _isHovered
        ? metric.color.withValues(alpha: 0.55)
        : Color.lerp(
            Colors.white.withValues(alpha: 0.09),
            metric.color.withValues(alpha: 0.36),
            tide,
          )!;

    return AnimatedScale(
      duration: const Duration(milliseconds: 145),
      curve: Curves.easeOutCubic,
      scale: 1.0 + (0.16 * tide),
      alignment: Alignment.center,
      child: Interactive3DCard(
        maxTiltAngle: 0.05,
        perspective: 0.001,
        hoverScale: 1.0,
        glareColor: metric.color,
        maxGlareOpacity: 0.13,
        borderRadius: BorderRadius.circular(22),
        child: MouseRegion(
          onEnter: (_) {
            setState(() => _isHovered = true);
            widget.onHoverChanged(true);
          },
          onExit: (_) {
            setState(() => _isHovered = false);
            widget.onHoverChanged(false);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: _isHovered
                  ? Color.alphaBlend(
                      metric.color.withValues(alpha: 0.055),
                      const Color(0xEE090A14),
                    )
                  : (tide > 0.10
                        ? Color.alphaBlend(
                            metric.color.withValues(alpha: 0.03 * tide),
                            const Color(0xEB090A14),
                          )
                        : const Color(0xE0090A14)),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: borderColor, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: _isHovered ? 0.65 : (0.42 + 0.16 * tide),
                  ),
                  blurRadius: _isHovered ? 34 : (20 + 12 * tide),
                  offset: Offset(0, _isHovered ? 16 : (8 + 6 * tide)),
                ),
                if (_isHovered || tide > 0.10)
                  BoxShadow(
                    color: metric.color.withValues(
                      alpha: _isHovered ? 0.18 : (0.11 * tide),
                    ),
                    blurRadius: _isHovered ? 26 : 20,
                  ),
              ],
            ),
            child: _MetricCardContent(
              metric: metric,
              isHovered: _isHovered,
              compact: false,
            ),
          ),
        ),
      ),
    );
  }
}

class _UnifiedMobileMetricCell extends StatefulWidget {
  final _TrustMetric metric;
  final BorderRadius borderRadius;

  const _UnifiedMobileMetricCell({
    required this.metric,
    required this.borderRadius,
  });

  @override
  State<_UnifiedMobileMetricCell> createState() =>
      _UnifiedMobileMetricCellState();
}

class _UnifiedMobileMetricCellState extends State<_UnifiedMobileMetricCell> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final metric = widget.metric;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: _isHovered
              ? metric.color.withValues(alpha: 0.06)
              : Colors.transparent,
          borderRadius: widget.borderRadius,
          border: Border.all(
            color: _isHovered
                ? metric.color.withValues(alpha: 0.55)
                : Colors.transparent,
            width: 1.2,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        child: _MetricCardContent(
          metric: metric,
          isHovered: _isHovered,
          compact: true,
        ),
      ),
    );
  }
}

/// Shared metric body used by both desktop cards and unified mobile grid cells.
class _MetricCardContent extends StatelessWidget {
  final _TrustMetric metric;
  final bool isHovered;
  final bool compact;

  const _MetricCardContent({
    required this.metric,
    required this.isHovered,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final bool isVeryNarrow = MediaQuery.sizeOf(context).width < 360;
    final double iconBoxSize = compact ? (isVeryNarrow ? 26 : 30) : 40;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: iconBoxSize,
                  height: iconBoxSize,
                  decoration: BoxDecoration(
                    color: metric.color.withValues(
                      alpha: isHovered ? 0.22 : 0.14,
                    ),
                    borderRadius: BorderRadius.circular(compact ? 9 : 12),
                    border: Border.all(
                      color: metric.color.withValues(
                        alpha: isHovered ? 0.55 : 0.35,
                      ),
                    ),
                  ),
                  child: Icon(
                    metric.icon,
                    size: compact ? (isVeryNarrow ? 14 : 15) : 20,
                    color: metric.color,
                  ),
                ),
                SizedBox(width: compact ? (isVeryNarrow ? 6 : 8) : 12),
                Expanded(
                  child: Text(
                    metric.title,
                    maxLines: compact ? 3 : 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: compact ? (isVeryNarrow ? 11.5 : 12.5) : 14.5,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFFF8FAFC),
                      letterSpacing: compact ? 0.0 : -0.2,
                      height: 1.2,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 12 : 16),
            Text(
              metric.number,
              style: TextStyle(
                fontSize: compact ? 26 : 32,
                fontWeight: FontWeight.w900,
                color: metric.color,
                letterSpacing: -0.8,
                height: 1.05,
              ),
            ),
          ],
        ),
        Padding(
          padding: EdgeInsets.only(top: compact ? 6 : 10),
          child: Text(
            metric.subtitle,
            style: TextStyle(
              color: const Color(0xFF94A3B8),
              fontSize: compact ? 11.5 : 12.5,
              height: compact ? 1.35 : 1.4,
            ),
          ),
        ),
      ],
    );
  }
}

/// Equal-height horizontal row that paints and hit-tests cards ordered by their
/// [tideFactors] so magnified Dock-tide cards always rise cleanly above neighbors.
class _DockTideRow extends MultiChildRenderObjectWidget {
  final double gap;
  final List<double> tideFactors;

  const _DockTideRow({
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
    covariant _RenderDockTideRow renderObject,
  ) {
    renderObject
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
