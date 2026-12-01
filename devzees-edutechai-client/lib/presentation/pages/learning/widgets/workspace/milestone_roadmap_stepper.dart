import 'package:flutter/material.dart';
import '../../../../../data/models/learning/milestone_step.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_styles.dart';
import 'package:devzees_edutechai_client/core/theme/theme_palette.dart';

/// An ultra-premium, modern Chevron Pipeline Stepper.
/// Displays milestone roadmap steps as an interlocking, continuous chevron ribbon
/// inspired by enterprise workflow breadcrumb designs.
class MilestoneRoadmapStepper extends StatefulWidget {
  final List<MilestoneStep> steps;
  final int activeIndex;
  final int maxUnlockedIndex;
  final bool unlockAllForPreview;
  final ValueChanged<int> onStepTapped;
  final Animation<double>? entranceAnimation;

  const MilestoneRoadmapStepper({
    super.key,
    required this.steps,
    required this.activeIndex,
    this.maxUnlockedIndex = 0,
    this.unlockAllForPreview = false,
    required this.onStepTapped,
    this.entranceAnimation,
  });

  static const double _arrowWidth = 14.0;
  static const double _stepperHeight = 52.0;
  static const double _minItemWidth = 145.0;
  static const double _itemGap = 5.0;

  @override
  State<MilestoneRoadmapStepper> createState() =>
      _MilestoneRoadmapStepperState();
}

class _MilestoneRoadmapStepperState extends State<MilestoneRoadmapStepper> {
  final ScrollController _scrollController = ScrollController();
  double _lastAvailableWidth = 0.0;
  double _lastEffectiveItemWidth = 165.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToActiveStep(animate: false);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToActiveStep({bool animate = true}) {
    if (!_scrollController.hasClients) return;
    final double availableWidth = _lastAvailableWidth;
    if (availableWidth <= 0) return;

    final int index = widget.activeIndex;
    final double effectiveItemWidth = _lastEffectiveItemWidth;
    final double stepPitch =
        effectiveItemWidth -
        MilestoneRoadmapStepper._arrowWidth +
        MilestoneRoadmapStepper._itemGap;

    // Center the active step horizontally in the available viewport
    final double itemCenter = index * stepPitch + (effectiveItemWidth / 2);
    final double targetOffset = (itemCenter - (availableWidth / 2)).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );

    if (animate) {
      _scrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _scrollController.jumpTo(targetOffset);
    }
  }

  @override
  void didUpdateWidget(covariant MilestoneRoadmapStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeIndex != widget.activeIndex ||
        oldWidget.steps.length != widget.steps.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToActiveStep(animate: true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.steps.isEmpty) {
      return const SizedBox.shrink();
    }

    final maxUnlocked = widget.maxUnlockedIndex.clamp(
      0,
      widget.steps.length - 1,
    );
    final int count = widget.steps.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double availableWidth = constraints.maxWidth;
        // Total formula: totalWidth = N * itemWidth - (N - 1) * (arrowWidth - itemGap)
        // => itemWidth = (totalWidth + (N - 1) * (arrowWidth - itemGap)) / N
        const double arrowDiff =
            MilestoneRoadmapStepper._arrowWidth -
            MilestoneRoadmapStepper._itemGap;
        final double calculatedItemWidth = count > 1
            ? (availableWidth + (count - 1) * arrowDiff) / count
            : availableWidth;

        final bool fitsInAvailableWidth =
            calculatedItemWidth >= MilestoneRoadmapStepper._minItemWidth;
        final double effectiveItemWidth = fitsInAvailableWidth
            ? calculatedItemWidth
            : 165.0;
        final double totalContentWidth = count > 1
            ? (count * effectiveItemWidth - (count - 1) * arrowDiff)
            : effectiveItemWidth;

        _lastAvailableWidth = availableWidth;
        _lastEffectiveItemWidth = effectiveItemWidth;

        Widget content = SizedBox(
          width: totalContentWidth,
          height: MilestoneRoadmapStepper._stepperHeight,
          child: Stack(
            children: List.generate(count, (index) {
              final step = widget.steps[index];
              final bool isActive = index == widget.activeIndex;
              final bool isJourneyComplete =
                  count > 0 && widget.steps.every((s) => s.status == 'complete');
              final bool isCompleted = widget.unlockAllForPreview
                  ? step.status == 'complete'
                  : (step.status == 'complete' || index < maxUnlocked);
              final bool isInProgress = !isJourneyComplete &&
                  !isCompleted &&
                  (widget.unlockAllForPreview
                      ? step.status == 'in_progress'
                      : (index == maxUnlocked || step.status == 'in_progress'));
              final bool isUnlocked = widget.unlockAllForPreview ||
                  index <= maxUnlocked ||
                  isCompleted ||
                  step.status == 'in_progress';
              final bool isLocked = !isUnlocked;
              final bool isFirst = index == 0;
              final bool isLast = index == count - 1;

              final double leftPos = index * (effectiveItemWidth - arrowDiff);

              final Widget chevronItem = _ChevronStepItem(
                index: index,
                step: step,
                isActive: isActive,
                isCompleted: isCompleted,
                isInProgress: isInProgress,
                isUnlocked: isUnlocked,
                isLocked: isLocked,
                isFirst: isFirst,
                isLast: isLast,
                arrowWidth: MilestoneRoadmapStepper._arrowWidth,
                onTap: isLocked ? null : () => widget.onStepTapped(index),
              );

              final entrance = widget.entranceAnimation;
              final Widget animatedChevron = entrance == null
                  ? chevronItem
                  : AnimatedBuilder(
                      animation: entrance,
                      builder: (context, child) {
                        final double start = (index * 0.10).clamp(0.0, 0.50);
                        final double end = (start + 0.45).clamp(0.0, 1.0);
                        final double rawT =
                            ((entrance.value - start) / (end - start)).clamp(
                              0.0,
                              1.0,
                            );
                        final double curvedT = Curves.easeOutCubic.transform(
                          rawT,
                        );
                        return Opacity(
                          opacity: curvedT,
                          child: Transform.translate(
                            offset: Offset((1.0 - curvedT) * -14.0, 0),
                            child: child,
                          ),
                        );
                      },
                      child: chevronItem,
                    );

              return Positioned(
                left: leftPos,
                top: 0,
                bottom: 0,
                width: effectiveItemWidth,
                child: animatedChevron,
              );
            }),
          ),
        );

        return SizedBox(
          height: MilestoneRoadmapStepper._stepperHeight,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: fitsInAvailableWidth
                ? content
                : SingleChildScrollView(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    scrollDirection: Axis.horizontal,
                    child: content,
                  ),
          ),
        );
      },
    );
  }
}

/// An individual interactive chevron segment
class _ChevronStepItem extends StatefulWidget {
  final int index;
  final MilestoneStep step;
  final bool isActive;
  final bool isCompleted;
  final bool isInProgress;
  final bool isUnlocked;
  final bool isLocked;
  final bool isFirst;
  final bool isLast;
  final double arrowWidth;
  final VoidCallback? onTap;

  const _ChevronStepItem({
    required this.index,
    required this.step,
    required this.isActive,
    required this.isCompleted,
    required this.isInProgress,
    required this.isUnlocked,
    required this.isLocked,
    required this.isFirst,
    required this.isLast,
    required this.arrowWidth,
    required this.onTap,
  });

  @override
  State<_ChevronStepItem> createState() => _ChevronStepItemState();
}

class _ChevronStepItemState extends State<_ChevronStepItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final bool isActive = widget.isActive;
    final bool isCompleted = widget.isCompleted;
    final bool isInProgress = widget.isInProgress;
    final bool isReviewing = isActive && isCompleted;
    final bool isLocked = widget.isLocked;
    final bool isFirst = widget.isFirst;
    final bool isLast = widget.isLast;
    final double arrowWidth = widget.arrowWidth;

    // Tooltip message
    final InlineSpan tooltipRichMsg;
    if (isLocked) {
      tooltipRichMsg = TextSpan(
        text:
            '🔒 Step ${widget.index + 1}${widget.step.isPrerequisite ? " • Prerequisite" : ""}: Complete previous step to unlock\n${widget.step.title}',
      );
    } else if (isReviewing) {
      tooltipRichMsg = TextSpan(
        children: [
          const WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: EdgeInsets.only(right: 4.0),
              child: Icon(
                Icons.history_rounded,
                size: 14,
                color: Colors.white,
              ),
            ),
          ),
          TextSpan(
            text:
                'Reviewing Completed Step (Step ${widget.index + 1}${widget.step.isPrerequisite ? " • Prerequisite" : ""})\n${widget.step.title}\n${widget.step.description}',
          ),
        ],
      );
    } else if (isCompleted) {
      tooltipRichMsg = TextSpan(
        children: [
          const WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: EdgeInsets.only(right: 4.0),
              child: Icon(
                Icons.check_circle_rounded,
                size: 14,
                color: AppColors.greenMint,
              ),
            ),
          ),
          TextSpan(
            text:
                'Completed (Step ${widget.index + 1}${widget.step.isPrerequisite ? " • Prerequisite" : ""}) — Tap to review\n${widget.step.title}',
          ),
        ],
      );
    } else if (isActive) {
      tooltipRichMsg = TextSpan(
        text:
            '⭐ Active (Step ${widget.index + 1}${widget.step.isPrerequisite ? " • Prerequisite" : ""})\n${widget.step.title}\n${widget.step.description}',
      );
    } else if (isInProgress) {
      tooltipRichMsg = TextSpan(
        text:
            '⚡ In Process (Step ${widget.index + 1}${widget.step.isPrerequisite ? " • Prerequisite" : ""}) — Tap to resume\n${widget.step.title}\n${widget.step.description}',
      );
    } else {
      tooltipRichMsg = TextSpan(
        text:
            '⚡ Step ${widget.index + 1}${widget.step.isPrerequisite ? " • Prerequisite" : ""}\n${widget.step.title}\n${widget.step.description}',
      );
    }

    // Status icon
    final Widget statusIcon = Icon(
      isCompleted
          ? (isReviewing ? Icons.history_rounded : Icons.check_circle_rounded)
          : (isActive
                ? Icons.explore_rounded
                : (isInProgress
                      ? Icons.play_arrow_rounded
                      : (isLocked ? Icons.lock_rounded : Icons.bolt_rounded))),
      size: 13,
      color: isActive
          ? Colors.white
          : (isCompleted
                ? Colors.white
                : (isLocked
                      ? (context.isDarkMode
                            ? Colors.white.withValues(alpha: 0.35)
                            : context.appColors.textSecondary.withValues(alpha: 0.6))
                      : (isInProgress
                            ? (context.isDarkMode
                                  ? AppColors.purpleLight
                                  : AppColors.primaryViolet)
                            : AppColors.primaryViolet))),
    );

    // Primary Text Color
    final Color stepColor = isActive
        ? Colors.white
        : (isCompleted
              ? AppColors.greenMint
              : (isLocked
                    ? (context.isDarkMode
                          ? Colors.white.withValues(alpha: 0.4)
                          : context.appColors.textSecondary.withValues(alpha: 0.6))
                    : (isInProgress
                          ? (context.isDarkMode
                                ? AppColors.purpleLight
                                : AppColors.primaryViolet)
                          : AppColors.primaryViolet)));

    final Color titleColor = isActive
        ? Colors.white
        : (isCompleted
              ? Colors.white
              : (isLocked
                    ? (context.isDarkMode
                          ? Colors.white.withValues(alpha: 0.35)
                          : context.appColors.textSecondary.withValues(alpha: 0.6))
                    : (isInProgress
                          ? (context.isDarkMode
                                ? AppColors.slate200
                                : context.appColors.textPrimary)
                          : (context.isDarkMode
                                ? AppColors.slate200
                                : context.appColors.textPrimary))));

    // Background decoration
    Decoration backgroundDecoration;
    if (isActive) {
      backgroundDecoration = BoxDecoration(
        gradient: AppColors.primaryGradient,
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withValues(alpha: 0.45),
            blurRadius: 12,
            offset: const Offset(0, 1),
          ),
        ],
      );
    } else if (isCompleted) {
      // Vibrant Glassy Green
      backgroundDecoration = BoxDecoration(
        gradient: AppColors.emeraldGradient,
        boxShadow: [
          BoxShadow(
            color: AppColors.accentGreen.withValues(
              alpha: _isHovered ? 0.45 : 0.28,
            ),
            blurRadius: 10,
            offset: const Offset(0, 1),
          ),
        ],
      );
    } else if (isInProgress) {
      // In-process step when reviewing another step (not on primaryGradient)
      backgroundDecoration = BoxDecoration(
        color: _isHovered
            ? (context.isDarkMode
                  ? AppColors.primary.withValues(alpha: 0.22)
                  : const Color(0xFFEDE9FE))
            : (context.isDarkMode
                  ? AppColors.primary.withValues(alpha: 0.10)
                  : const Color(0xFFF5F3FF)),
        boxShadow: [
          BoxShadow(
            color: (context.isDarkMode ? AppColors.primary : AppColors.primaryViolet)
                .withValues(alpha: _isHovered ? 0.22 : 0.10),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      );
    } else if (!isLocked) {
      backgroundDecoration = BoxDecoration(
        color: _isHovered
            ? (context.isDarkMode
                  ? AppColors.darkPalette.chipBackground
                  : context.appColors.surfaceSubtle)
            : (context.isDarkMode
                  ? AppColors.darkPalette.surface
                  : context.appColors.surface),
      );
    } else {
      backgroundDecoration = BoxDecoration(
        color: _isHovered
            ? (context.isDarkMode
                  ? const Color(0xFF1E2135)
                  : const Color(0xFFF1F5F9))
            : (context.isDarkMode
                  ? const Color(0xFF161828)
                  : const Color(0xFFF8FAFC)),
      );
    }

    // Divider color at the right arrow tip
    final Color dividerColor = isActive
        ? AppColors.blueSoft.withValues(alpha: 0.8)
        : (isCompleted
              ? AppColors.greenMint.withValues(alpha: 0.75)
              : context.appColors.border);

    // Operational status label & badge styling
    final String statusLabel;
    final Color statusBadgeBg;
    final Color statusBadgeBorder;
    final Color statusBadgeText;

    if (isCompleted) {
      statusLabel = isReviewing ? 'REVIEWING' : 'COMPLETED';
      statusBadgeBg = Colors.white.withValues(alpha: 0.20);
      statusBadgeBorder = Colors.white.withValues(alpha: 0.40);
      statusBadgeText = Colors.white;
    } else if (isActive) {
      // Actively selected in-process step (on primaryGradient)
      statusLabel = 'IN PROCESS';
      statusBadgeBg = Colors.white.withValues(alpha: 0.22);
      statusBadgeBorder = Colors.white.withValues(alpha: 0.45);
      statusBadgeText = Colors.white;
    } else if (isInProgress) {
      // In-process step when reviewing another step (NOT on primaryGradient)
      statusLabel = 'IN PROCESS';
      statusBadgeBg = context.isDarkMode
          ? AppColors.primary.withValues(alpha: 0.22)
          : const Color(0xFFEDE9FE);
      statusBadgeBorder = context.isDarkMode
          ? AppColors.primary.withValues(alpha: 0.45)
          : const Color(0xFFC4B5FD);
      statusBadgeText = context.isDarkMode
          ? AppColors.purpleLight
          : AppColors.primaryViolet;
    } else if (isLocked) {
      statusLabel = 'LOCKED';
      statusBadgeBg = context.isDarkMode
          ? Colors.white.withValues(alpha: 0.06)
          : context.appColors.surfaceSubtle;
      statusBadgeBorder = context.isDarkMode
          ? Colors.white.withValues(alpha: 0.15)
          : context.appColors.border;
      statusBadgeText = context.isDarkMode
          ? Colors.white.withValues(alpha: 0.45)
          : context.appColors.textSecondary;
    } else {
      statusLabel = 'PENDING';
      statusBadgeBg = AppColors.purpleLight.withValues(alpha: 0.15);
      statusBadgeBorder = AppColors.purpleLight.withValues(alpha: 0.35);
      statusBadgeText = context.isDarkMode
          ? AppColors.lavender
          : AppColors.primaryViolet;
    }

    final clipper = _ChevronClipper(
      isFirst: isFirst,
      isLast: isLast,
      arrowWidth: arrowWidth,
    );

    return Tooltip(
      richMessage: tooltipRichMsg,
      child: MouseRegion(
        cursor: isLocked
            ? SystemMouseCursors.forbidden
            : SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: Stack(
            children: [
              // 1. Clipped Background Fill
              Positioned.fill(
                child: ClipPath(
                  clipper: clipper,
                  child: Container(decoration: backgroundDecoration),
                ),
              ),

              // 2. Chevron Border Outline or Divider Line
              if (!isActive && !isCompleted)
                Positioned.fill(
                  child: CustomPaint(
                    painter: _ChevronOutlinePainter(
                      borderColor: isInProgress
                          ? (context.isDarkMode
                              ? AppColors.primary.withValues(alpha: 0.55)
                              : const Color(0xFFC4B5FD))
                          : (context.isDarkMode
                              ? const Color(0x26FFFFFF)
                              : const Color(0xFFE2E8F0)),
                      arrowWidth: arrowWidth,
                      isFirst: isFirst,
                      isLast: isLast,
                      strokeWidth: isInProgress ? 1.4 : 1.0,
                    ),
                  ),
                )
              else if (!isLast)
                Positioned.fill(
                  child: CustomPaint(
                    painter: _ChevronDividerPainter(
                      dividerColor: dividerColor,
                      arrowWidth: arrowWidth,
                      strokeWidth: isActive ? 2.0 : 1.2,
                    ),
                  ),
                ),

              // 3. Step Content (Padded to clear the arrow indent & tip)
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: isFirst ? 14.0 : (arrowWidth + 8.0),
                    right: isLast ? 14.0 : (arrowWidth + 8.0),
                    top: 5.0,
                    bottom: 5.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Top Row: Status Icon + Step Label + Prereq Tag + Status Badge
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            statusIcon,
                            const SizedBox(width: 5),
                            Text(
                              'STEP ${widget.index + 1}',
                              style: AppTextStyles.badge.copyWith(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                                color: stepColor,
                              ),
                            ),
                            if (widget.step.isPrerequisite) ...[
                              const SizedBox(width: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  gradient: AppColors.amberGradient,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                                child: Text(
                                  'PREREQ',
                                  style: AppTextStyles.badge.copyWith(
                                    color: Colors.white,
                                    fontSize: 7.5,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4.5,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: statusBadgeBg,
                                borderRadius: BorderRadius.circular(3),
                                border: Border.all(
                                  color: statusBadgeBorder,
                                  width: 0.6,
                                ),
                              ),
                              child: Text(
                                statusLabel,
                                style: AppTextStyles.badge.copyWith(
                                  fontSize: 7.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.3,
                                  color: statusBadgeText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 2),
                      // Bottom: Title
                      Text(
                        widget.step.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.label.copyWith(
                          fontSize: 11.5,
                          fontWeight: isActive
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: titleColor,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom clipper that cuts out the chevron shape with interlocking left indent and right arrow tip.
class _ChevronClipper extends CustomClipper<Path> {
  final bool isFirst;
  final bool isLast;
  final double arrowWidth;

  const _ChevronClipper({
    required this.isFirst,
    required this.isLast,
    required this.arrowWidth,
  });

  @override
  Path getClip(Size size) {
    final path = Path();
    final double w = size.width;
    final double h = size.height;
    final double d = arrowWidth;

    // Start at Top-Left
    if (isFirst) {
      path.moveTo(0, 0);
      path.lineTo(0, h);
    } else {
      // Indent going to the right
      path.moveTo(0, 0);
      path.lineTo(d, h / 2);
      path.lineTo(0, h);
    }

    // Bottom-Right
    if (isLast) {
      path.lineTo(w, h);
      path.lineTo(w, 0);
    } else {
      // Arrow pointing to the right
      path.lineTo(w - d, h);
      path.lineTo(w, h / 2);
      path.lineTo(w - d, 0);
    }

    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant _ChevronClipper oldClipper) => true;
}

/// Paints a crisp chevron divider stroke along the right edge
class _ChevronDividerPainter extends CustomPainter {
  final Color dividerColor;
  final double arrowWidth;
  final double strokeWidth;

  const _ChevronDividerPainter({
    required this.dividerColor,
    required this.arrowWidth,
    this.strokeWidth = 1.2,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = dividerColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.miter;

    final path = Path();
    path.moveTo(size.width - arrowWidth, 0);
    path.lineTo(size.width, size.height / 2);
    path.lineTo(size.width - arrowWidth, size.height);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ChevronDividerPainter oldDelegate) =>
      oldDelegate.dividerColor != dividerColor ||
      oldDelegate.arrowWidth != arrowWidth ||
      oldDelegate.strokeWidth != strokeWidth;
}

/// Paints a clean 1px border stroke around the full perimeter of the chevron shape.
class _ChevronOutlinePainter extends CustomPainter {
  final Color borderColor;
  final double arrowWidth;
  final bool isFirst;
  final bool isLast;
  final double strokeWidth;

  const _ChevronOutlinePainter({
    required this.borderColor,
    required this.arrowWidth,
    required this.isFirst,
    required this.isLast,
    this.strokeWidth = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = borderColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = _ChevronClipper(
      isFirst: isFirst,
      isLast: isLast,
      arrowWidth: arrowWidth,
    ).getClip(size);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ChevronOutlinePainter oldDelegate) =>
      oldDelegate.borderColor != borderColor ||
      oldDelegate.arrowWidth != arrowWidth ||
      oldDelegate.isFirst != isFirst ||
      oldDelegate.isLast != isLast ||
      oldDelegate.strokeWidth != strokeWidth;
}
