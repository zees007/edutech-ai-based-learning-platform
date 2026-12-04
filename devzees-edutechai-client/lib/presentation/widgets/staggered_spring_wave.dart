import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

/// Crisp spring physics curve matching stiffness: 350, damping: 25 (mass: 1.0).
/// Settles within ~0.44s for physical tile snap transitions.
class CrispSpringCurve extends Curve {
  final SpringSimulation _sim = SpringSimulation(
    const SpringDescription(mass: 1.0, stiffness: 350.0, damping: 25.0),
    0.0,
    1.0,
    0.0,
  );
  static const double _settleSeconds = 0.44;

  CrispSpringCurve();

  @override
  double transformInternal(double t) => _sim.x(t * _settleSeconds);
}

/// Shared per-item wave transform values:
/// crisp spring snap + subtle elevation (`translateY(8px -> 0px)` + `scale(0.94 -> 1.0)`).
class SpringWaveFrame {
  final double localT;
  final double springT;
  final double easeT;
  final double opacity;
  final double translateY;
  final double scale;

  const SpringWaveFrame({
    required this.localT,
    required this.springT,
    required this.easeT,
    required this.opacity,
    required this.translateY,
    required this.scale,
  });

  static final CrispSpringCurve springCurve = CrispSpringCurve();
  static const Cubic expoOut = Cubic(0.22, 1.0, 0.36, 1.0);

  factory SpringWaveFrame.compute({
    required double progress,
    required int index,
    required double initialDelay,
    required double stepOffset,
    required double itemDuration,
  }) {
    final double start = (initialDelay + index * stepOffset).clamp(0.0, 0.92);
    final double end = (start + itemDuration).clamp(start + 0.01, 1.0);
    final double localT = ((progress - start) / (end - start)).clamp(0.0, 1.0);
    final double springT = springCurve.transform(localT);
    final double easeT = expoOut.transform(localT);
    final double opacity = Curves.easeOut.transform(
      (localT / 0.45).clamp(0.0, 1.0),
    );
    return SpringWaveFrame(
      localT: localT,
      springT: springT,
      easeT: easeT,
      opacity: opacity,
      translateY: 8.0 * (1.0 - springT),
      scale: 0.94 + 0.06 * springT,
    );
  }
}

/// Animates an item's staggered wave snap (`translateY(8px -> 0px)` + `scale(0.94 -> 1.0)`).
class StaggeredSpringWaveItem extends StatelessWidget {
  final Animation<double> animation;
  final int index;
  final double initialDelay;
  final double stepOffset;
  final double itemDuration;
  final Widget child;

  const StaggeredSpringWaveItem({
    super.key,
    required this.animation,
    required this.index,
    this.initialDelay = 0.08,
    this.stepOffset = 0.045,
    this.itemDuration = 0.44,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final frame = SpringWaveFrame.compute(
      progress: animation.value,
      index: index,
      initialDelay: initialDelay,
      stepOffset: stepOffset,
      itemDuration: itemDuration,
    );

    return Opacity(
      opacity: frame.opacity,
      child: Transform.translate(
        offset: Offset(0, frame.translateY),
        child: Transform.scale(scale: frame.scale, child: child),
      ),
    );
  }
}

/// Runs an [AnimationController] once when this widget enters the viewport
/// (respecting `MediaQuery.maybeDisableAnimationsOf`), rebuilding via [builder].
class ViewportWaveBuilder extends StatefulWidget {
  final Duration duration;
  final double viewportThreshold;
  final int replayToken;
  final Widget Function(BuildContext context, Animation<double> animation)
  builder;

  const ViewportWaveBuilder({
    super.key,
    required this.duration,
    this.viewportThreshold = 0.92,
    this.replayToken = 0,
    required this.builder,
  });

  @override
  State<ViewportWaveBuilder> createState() => _ViewportWaveBuilderState();
}

class _ViewportWaveBuilderState extends State<ViewportWaveBuilder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _hasTriggered = false;
  ScrollPosition? _scrollPosition;
  double _screenHeight = 1000.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkVisibility());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _screenHeight = MediaQuery.maybeSizeOf(context)?.height ?? 1000.0;
    final newPosition = Scrollable.maybeOf(context)?.position;
    if (newPosition != _scrollPosition) {
      _scrollPosition?.removeListener(_checkVisibility);
      _scrollPosition = newPosition;
      _scrollPosition?.addListener(_checkVisibility);
    }
    if (!_hasTriggered) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkVisibility());
    }
  }

  @override
  void didUpdateWidget(covariant ViewportWaveBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.replayToken != widget.replayToken && _hasTriggered) {
      _startReveal(reset: true);
    }
  }

  void _checkVisibility() {
    if (_hasTriggered || !mounted) return;
    final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.hasSize) return;
    final position = renderBox.localToGlobal(Offset.zero);
    final double sectionBottom = position.dy + renderBox.size.height;
    if (sectionBottom > 40.0 &&
        position.dy < _screenHeight * widget.viewportThreshold) {
      _hasTriggered = true;
      _scrollPosition?.removeListener(_checkVisibility);
      _startReveal();
    }
  }

  void _startReveal({bool reset = false}) {
    if (!mounted) return;
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disableAnimations) {
      _controller.value = 1.0;
    } else {
      if (reset) _controller.reset();
      _controller.forward(from: 0.0);
    }
  }

  @override
  void deactivate() {
    _scrollPosition?.removeListener(_checkVisibility);
    super.deactivate();
  }

  @override
  void dispose() {
    _scrollPosition?.removeListener(_checkVisibility);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => widget.builder(context, _controller),
    );
  }
}
