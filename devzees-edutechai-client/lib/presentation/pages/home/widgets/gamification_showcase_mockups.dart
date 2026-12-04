import 'package:flutter/material.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';
import 'package:devzees_edutechai_client/core/providers/gamification_provider.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/core/utils/trophy_utils.dart';
import 'package:devzees_edutechai_client/presentation/widgets/gradient_circular_progress.dart';
import 'package:devzees_edutechai_client/presentation/widgets/staggered_spring_wave.dart';

/// Interactive code-rendered Flutter UI studio mockups for the homepage
/// `GAMIFICATION & REWARDS` showcase section.
///
/// Adapts across all [Responsive] tiers (`isMobile`, `isTablet`, `isDesktop`,
/// `isLargeDesktop`) without `FittedBox` distortion and provides tactile
/// interactive controls + staggered entrance animations on every slide.
class GamificationMockupContent extends StatelessWidget {
  final int activeIndex;
  final Color accentColor;
  final bool isCompact;
  final bool isVisible;
  final int replayToken;
  final VoidCallback? onInteraction;

  const GamificationMockupContent({
    super.key,
    required this.activeIndex,
    required this.accentColor,
    this.isCompact = false,
    this.isVisible = true,
    this.replayToken = 0,
    this.onInteraction,
  });

  @override
  Widget build(BuildContext context) {
    final bool isMobile = isCompact || Responsive.isMobile(context);
    final bool isTablet = Responsive.isTablet(context);
    final bool isLargeDesktop = Responsive.isLargeDesktop(context);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (currentChild, previousChildren) => Stack(
        alignment: Alignment.center,
        children: [...previousChildren, ?currentChild],
      ),
      transitionBuilder: (child, animation) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: SpringWaveFrame.expoOut,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.015, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
      child: KeyedSubtree(
        key: ValueKey<String>('gamification_mockup_$activeIndex'),
        child: _buildSlide(
          activeIndex,
          isMobile: isMobile,
          isTablet: isTablet,
          isLargeDesktop: isLargeDesktop,
        ),
      ),
    );
  }

  Widget _buildSlide(
    int index, {
    required bool isMobile,
    required bool isTablet,
    required bool isLargeDesktop,
  }) {
    switch (index) {
      case 0:
        return _StreakMultiplierMockup(
          accentColor: accentColor,
          isMobile: isMobile,
          isTablet: isTablet,
          isLargeDesktop: isLargeDesktop,
          isVisible: isVisible,
          replayToken: replayToken,
          onInteraction: onInteraction,
        );
      case 1:
        return _QuizFeedbackMockup(
          accentColor: accentColor,
          isMobile: isMobile,
          isTablet: isTablet,
          isLargeDesktop: isLargeDesktop,
          isVisible: isVisible,
          replayToken: replayToken,
          onInteraction: onInteraction,
        );
      case 2:
        return _MasteryLadderMockup(
          accentColor: accentColor,
          isMobile: isMobile,
          isTablet: isTablet,
          isLargeDesktop: isLargeDesktop,
          isVisible: isVisible,
          replayToken: replayToken,
          onInteraction: onInteraction,
        );
      case 3:
      default:
        return _PrestigeTrophyVaultMockup(
          accentColor: accentColor,
          isMobile: isMobile,
          isTablet: isTablet,
          isLargeDesktop: isLargeDesktop,
          isVisible: isVisible,
          replayToken: replayToken,
          onInteraction: onInteraction,
        );
    }
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// SHARED STUDIO PRIMITIVES & ENTRANCE HELPERS
// ═════════════════════════════════════════════════════════════════════════════

/// Starts or replays a slide entrance [controller], respecting reduced-motion.
void _runSlideReveal(
  BuildContext context,
  AnimationController controller, {
  bool reset = false,
}) {
  final disableAnimations =
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  if (disableAnimations) {
    controller.value = 1.0;
  } else {
    if (reset) controller.reset();
    controller.forward(from: 0.0);
  }
}

class _StaggeredEntrance extends StatefulWidget {
  final int order;
  final bool isVisible;
  final int replayToken;
  final Widget child;

  const _StaggeredEntrance({
    required this.order,
    this.isVisible = true,
    this.replayToken = 0,
    required this.child,
  });

  @override
  State<_StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<_StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  bool _hasStarted = false;

  @override
  void initState() {
    super.initState();
    const int baseMs = 320;
    final int delayMs = (widget.order * 65).clamp(0, 260);
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: baseMs + delayMs),
    );
    final double startFraction = delayMs / (baseMs + delayMs);
    final curve = CurvedAnimation(
      parent: _controller,
      curve: Interval(startFraction, 1.0, curve: SpringWaveFrame.expoOut),
    );
    _opacity = curve;
    _slide = Tween<Offset>(
      begin: const Offset(0, 10),
      end: Offset.zero,
    ).animate(curve);
    if (widget.isVisible) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _start());
    }
  }

  @override
  void didUpdateWidget(covariant _StaggeredEntrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isVisible && widget.isVisible && !_hasStarted) {
      _start();
    } else if (oldWidget.replayToken != widget.replayToken &&
        widget.isVisible) {
      _hasStarted = false;
      _start(reset: true);
    }
  }

  void _start({bool reset = false}) {
    if (_hasStarted || !mounted) return;
    _hasStarted = true;
    _runSlideReveal(context, _controller, reset: reset);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.translate(
            offset: _slide.value,
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

class _MockupWindowHeader extends StatelessWidget {
  final Color accentColor;
  final IconData icon;
  final String eyebrow;
  final String interactiveHint;
  final String badgeText;

  const _MockupWindowHeader({
    required this.accentColor,
    required this.icon,
    required this.eyebrow,
    required this.interactiveHint,
    required this.badgeText,
  });

  @override
  Widget build(BuildContext context) {
    final bool isNarrow = Responsive.isMobile(context);

    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: accentColor.withValues(alpha: 0.45)),
          ),
          child: Icon(icon, color: accentColor, size: 15),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accentColor,
                      boxShadow: [
                        BoxShadow(
                          color: accentColor.withValues(alpha: 0.8),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      eyebrow,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.84),
                        fontSize: isNarrow ? 10 : 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 1),
              Text(
                interactiveHint,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: const Color(0xFF94A3B8).withValues(alpha: 0.9),
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _AccentBadgePill(text: badgeText, color: accentColor),
      ],
    );
  }
}

class _AccentBadgePill extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;

  const _AccentBadgePill({
    required this.text,
    required this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: color.withValues(alpha: 0.45)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.14),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: color, size: 12),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ObsidianSubPanel extends StatelessWidget {
  final Widget child;
  final Color? borderColor;
  final Color? glowColor;
  final EdgeInsetsGeometry padding;

  const _ObsidianSubPanel({
    required this.child,
    this.borderColor,
    this.glowColor,
    this.padding = const EdgeInsets.all(14),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.darkPalette.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: borderColor ?? Colors.white.withValues(alpha: 0.08),
        ),
        boxShadow: glowColor != null
            ? [
                BoxShadow(
                  color: glowColor!.withValues(alpha: 0.10),
                  blurRadius: 14,
                  spreadRadius: -4,
                ),
              ]
            : null,
      ),
      child: child,
    );
  }
}

class _AnimatedProgressTrack extends StatelessWidget {
  final double targetValue;
  final double revealFactor;
  final bool isRevealing;
  final Color color;
  final Color? secondaryColor;

  const _AnimatedProgressTrack({
    required this.targetValue,
    this.revealFactor = 1.0,
    this.isRevealing = false,
    required this.color,
    this.secondaryColor,
  });

  @override
  Widget build(BuildContext context) {
    Widget buildTrack(double widthFactor) {
      return Container(
        height: 8,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(9999),
        ),
        child: Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: widthFactor.clamp(0.03, 1.0),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9999),
                gradient: LinearGradient(
                  colors: [
                    color,
                    secondaryColor ?? color.withValues(alpha: 0.78),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.55),
                    blurRadius: 10,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (isRevealing) {
      return buildTrack((targetValue * revealFactor).clamp(0.0, 1.0));
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: targetValue.clamp(0.0, 1.0),
        end: targetValue.clamp(0.0, 1.0),
      ),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => buildTrack(value),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// SLIDE 0: INTERACTIVE STREAK MULTIPLIERS (+10% DAILY STEP XP BOOST)
// ═════════════════════════════════════════════════════════════════════════════

class _StreakMultiplierMockup extends StatefulWidget {
  final Color accentColor;
  final bool isMobile;
  final bool isTablet;
  final bool isLargeDesktop;
  final bool isVisible;
  final int replayToken;
  final VoidCallback? onInteraction;

  const _StreakMultiplierMockup({
    required this.accentColor,
    required this.isMobile,
    required this.isTablet,
    required this.isLargeDesktop,
    this.isVisible = true,
    this.replayToken = 0,
    this.onInteraction,
  });

  @override
  State<_StreakMultiplierMockup> createState() =>
      _StreakMultiplierMockupState();
}

class _StreakMultiplierMockupState extends State<_StreakMultiplierMockup>
    with SingleTickerProviderStateMixin {
  int _selectedDay = 7;
  int? _hoveredDay;
  late final AnimationController _revealController;
  bool _hasStartedReveal = false;

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    if (widget.isVisible) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _startReveal());
    }
  }

  @override
  void didUpdateWidget(covariant _StreakMultiplierMockup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isVisible && widget.isVisible && !_hasStartedReveal) {
      _startReveal();
    } else if (oldWidget.replayToken != widget.replayToken &&
        widget.isVisible) {
      _hasStartedReveal = false;
      _startReveal(reset: true);
    }
  }

  void _startReveal({bool reset = false}) {
    if (_hasStartedReveal || !mounted) return;
    _hasStartedReveal = true;
    _runSlideReveal(context, _revealController, reset: reset);
  }

  @override
  void dispose() {
    _revealController.dispose();
    super.dispose();
  }

  void _selectDay(int day) {
    widget.onInteraction?.call();
    if (_selectedDay == day) return;
    setState(() {
      _selectedDay = day;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Color accent = widget.accentColor;

    return AnimatedBuilder(
      animation: _revealController,
      builder: (context, _) {
        final double revealValue = _revealController.value;
        final double heroT = const Interval(
          0.12,
          0.90,
          curve: SpringWaveFrame.expoOut,
        ).transform(revealValue);
        final double trackT = const Interval(
          0.22,
          0.98,
          curve: SpringWaveFrame.expoOut,
        ).transform(revealValue);

        final int displayedDay = _selectedDay <= 1
            ? _selectedDay
            : (1 + ((_selectedDay - 1) * heroT)).round();
        final int displayedBonusPct = displayedDay * 10;
        final int totalStepXp = 10 + _selectedDay;
        final int displayedStepXp = (10 + _selectedDay * heroT).round().clamp(
          10,
          totalStepXp,
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _StaggeredEntrance(
              order: 0,
              isVisible: widget.isVisible,
              replayToken: widget.replayToken,
              child: _MockupWindowHeader(
                accentColor: accent,
                icon: Icons.local_fire_department_rounded,
                eyebrow: 'DAILY HABIT ENGINE',
                interactiveHint: 'Tap any day (1–10) to preview XP boost',
                badgeText: '+$displayedBonusPct% BOOST',
              ),
            ),
            SizedBox(height: widget.isMobile ? 12 : 14),

            // Hero Streak Summary Banner
            _StaggeredEntrance(
              order: 1,
              isVisible: widget.isVisible,
              replayToken: widget.replayToken,
              child: _ObsidianSubPanel(
                borderColor: accent.withValues(alpha: 0.38),
                glowColor: accent,
                padding: EdgeInsets.symmetric(
                  horizontal: widget.isMobile ? 12 : 15,
                  vertical: widget.isMobile ? 11 : 13,
                ),
                child: Row(
                  children: [
                    TweenAnimationBuilder<double>(
                      key: ValueKey<int>(_selectedDay),
                      tween: Tween<double>(begin: 0.86, end: 1.0),
                      duration: const Duration(milliseconds: 340),
                      curve: Curves.easeOutBack,
                      builder: (context, scale, child) {
                        final double crestPop =
                            0.72 +
                            0.28 *
                                const Interval(
                                  0.0,
                                  0.45,
                                  curve: Curves.easeOutBack,
                                ).transform(revealValue);
                        return Transform.scale(
                          scale: scale * crestPop,
                          child: child,
                        );
                      },
                      child: Container(
                        width: widget.isMobile ? 42 : 46,
                        height: widget.isMobile ? 42 : 46,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: accent.withValues(alpha: 0.16),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.75),
                            width: 1.4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: accent.withValues(alpha: 0.32 * heroT),
                              blurRadius: 14,
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.local_fire_department_rounded,
                          color: displayedDay >= 8
                              ? const Color(0xFFFCA5A5)
                              : accent,
                          size: widget.isMobile ? 22 : 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                '$displayedDay-Day Study Streak',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: widget.isMobile ? 14.5 : 16,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              _AccentBadgePill(
                                text: '+$displayedBonusPct% Step XP',
                                color: accent,
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _selectedDay == 10
                                ? 'Maximum 10-day streak unlocked! +100% step bonus (scales 1.5× Pro / 2.0× Ultra).'
                                : 'Consecutive study days stack +10% bonus XP on completed steps (capped at 10 days • 1.5× Pro / 2.0× Ultra).',
                            style: TextStyle(
                              color: const Color(0xFF94A3B8),
                              fontSize: widget.isMobile ? 11 : 11.5,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: widget.isMobile ? 10 : 12),

            // Interactive 10-Day Milestone Strip (sequential one-by-one pop-up wave)
            Column(
              children: [
                _buildDayRow(
                  startDay: 1,
                  endDay: 5,
                  accent: accent,
                  revealValue: revealValue,
                ),
                SizedBox(height: widget.isMobile ? 6 : 8),
                _buildDayRow(
                  startDay: 6,
                  endDay: 10,
                  accent: accent,
                  revealValue: revealValue,
                ),
              ],
            ),
            SizedBox(height: widget.isMobile ? 10 : 12),

            // Live Step XP Calculation Breakdown
            _StaggeredEntrance(
              order: 3,
              isVisible: widget.isVisible,
              replayToken: widget.replayToken,
              child: _ObsidianSubPanel(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Step Reward (Day $_selectedDay / 10)',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFCBD5E1),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TweenAnimationBuilder<int>(
                          tween: IntTween(begin: 10, end: totalStepXp),
                          duration: const Duration(milliseconds: 350),
                          builder: (context, animatedXp, _) {
                            final int shownXp = _revealController.isCompleted
                                ? animatedXp
                                : displayedStepXp;
                            return Text(
                              '10 base + $_selectedDay = +$shownXp XP',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: accent,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _AnimatedProgressTrack(
                      targetValue: _selectedDay / 10.0,
                      revealFactor: trackT,
                      isRevealing: !_revealController.isCompleted,
                      color: accent,
                      secondaryColor: const Color(0xFFF87171),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDayRow({
    required int startDay,
    required int endDay,
    required Color accent,
    required double revealValue,
  }) {
    final int count = endDay - startDay + 1;
    return Row(
      children: List.generate(count, (idx) {
        final int day = startDay + idx;
        final bool isSelected = day == _selectedDay;
        final bool isActive = day <= _selectedDay;
        final bool isHovered = _hoveredDay == day;

        const double initialDelay = 150.0 / 1100.0;
        const double stepOffset = 48.0 / 1100.0;
        const double popDuration = 460.0 / 1100.0;
        final double start = (initialDelay + (day - 1) * stepOffset).clamp(
          0.0,
          0.92,
        );
        final double end = (start + popDuration).clamp(start + 0.01, 1.0);
        final double litT = isActive
            ? Interval(
                (start + 0.04).clamp(0.0, 0.96),
                end,
                curve: SpringWaveFrame.expoOut,
              ).transform(revealValue).clamp(0.0, 1.0)
            : 0.0;

        final Color targetBg = isSelected
            ? accent.withValues(alpha: 0.24)
            : (isActive
                  ? accent.withValues(alpha: isHovered ? 0.17 : 0.11)
                  : Colors.white.withValues(alpha: isHovered ? 0.07 : 0.03));
        final Color targetBorder = isSelected
            ? accent
            : (isActive
                  ? accent.withValues(alpha: isHovered ? 0.65 : 0.35)
                  : Colors.white.withValues(alpha: isHovered ? 0.22 : 0.08));

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: idx == count - 1 ? 0 : (widget.isMobile ? 5 : 7),
            ),
            child: StaggeredSpringWaveItem(
              animation: _revealController,
              index: day - 1,
              initialDelay: initialDelay,
              stepOffset: stepOffset,
              itemDuration: popDuration,
              child: Transform.translate(
                offset: Offset(0, isHovered && !isSelected ? -2.0 : 0.0),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  onEnter: (_) => setState(() => _hoveredDay = day),
                  onExit: (_) {
                    if (_hoveredDay == day) {
                      setState(() => _hoveredDay = null);
                    }
                  },
                  child: GestureDetector(
                    key: ValueKey<String>('streak_day_$day'),
                    onTap: () => _selectDay(day),
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: _revealController.isCompleted
                          ? const Duration(milliseconds: 200)
                          : Duration.zero,
                      curve: Curves.easeOutCubic,
                      padding: EdgeInsets.symmetric(
                        horizontal: widget.isMobile ? 2 : 6,
                        vertical: widget.isMobile ? 7 : 8,
                      ),
                      decoration: BoxDecoration(
                        color: isActive
                            ? Color.lerp(
                                Colors.white.withValues(alpha: 0.03),
                                targetBg,
                                litT,
                              )
                            : targetBg,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                          color: isActive
                              ? (Color.lerp(
                                      Colors.white.withValues(alpha: 0.08),
                                      targetBorder,
                                      litT,
                                    ) ??
                                    targetBorder)
                              : targetBorder,
                          width: isSelected ? 1.4 : 1.0,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: accent.withValues(alpha: 0.30 * litT),
                                  blurRadius: 12,
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Day $day',
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : (isActive
                                          ? const Color(0xFFCBD5E1)
                                          : const Color(0xFF64748B)),
                                fontSize: 10,
                                fontWeight: isSelected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Icon(
                            isActive
                                ? Icons.local_fire_department_rounded
                                : Icons.local_fire_department_outlined,
                            color: isActive
                                ? Color.lerp(
                                    Colors.white.withValues(alpha: 0.22),
                                    isSelected
                                        ? const Color(0xFFFCA5A5)
                                        : accent,
                                    litT,
                                  )
                                : Colors.white.withValues(alpha: 0.22),
                            size: widget.isMobile ? 14 : 16,
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '+${day * 10}%',
                              style: TextStyle(
                                color: isSelected
                                    ? const Color(0xFFFECACA)
                                    : (isActive
                                          ? accent.withValues(
                                              alpha: 0.4 + 0.5 * litT,
                                            )
                                          : const Color(0xFF64748B)),
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// SLIDE 1: INTERACTIVE QUIZ FEEDBACK (+10 XP ACCURACY BONUS)
// ═════════════════════════════════════════════════════════════════════════════

class _QuizFeedbackMockup extends StatefulWidget {
  final Color accentColor;
  final bool isMobile;
  final bool isTablet;
  final bool isLargeDesktop;
  final bool isVisible;
  final int replayToken;
  final VoidCallback? onInteraction;

  const _QuizFeedbackMockup({
    required this.accentColor,
    required this.isMobile,
    required this.isTablet,
    required this.isLargeDesktop,
    this.isVisible = true,
    this.replayToken = 0,
    this.onInteraction,
  });

  @override
  State<_QuizFeedbackMockup> createState() => _QuizFeedbackMockupState();
}

class _QuizFeedbackMockupState extends State<_QuizFeedbackMockup>
    with SingleTickerProviderStateMixin {
  // Option B (index 1) is the correct answer; default selected so the +70 XP reward shines immediately.
  int _selectedOption = 1;
  int? _hoveredOption;
  late final AnimationController _revealController;
  bool _hasStartedReveal = false;

  static const List<({String label, String text, bool isCorrect})> _options = [
    (
      label: 'A',
      text: 'Photons carry rest mass that couples directly to Newtonian gravity',
      isCorrect: false,
    ),
    (
      label: 'B',
      text: 'Gravity curves spacetime so light follows null geodesics, matching an accelerating frame',
      isCorrect: true,
    ),
    (
      label: 'C',
      text: 'Solar vacuum refracts all electromagnetic wavelengths equally',
      isCorrect: false,
    ),
    (
      label: 'D',
      text: 'Stellar magnetic fields bend neutral light waves by Lorentz force',
      isCorrect: false,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 820),
    );
    if (widget.isVisible) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _startReveal());
    }
  }

  @override
  void didUpdateWidget(covariant _QuizFeedbackMockup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isVisible && widget.isVisible && !_hasStartedReveal) {
      _startReveal();
    } else if (oldWidget.replayToken != widget.replayToken &&
        widget.isVisible) {
      _hasStartedReveal = false;
      _startReveal(reset: true);
    }
  }

  void _startReveal({bool reset = false}) {
    if (_hasStartedReveal || !mounted) return;
    _hasStartedReveal = true;
    _runSlideReveal(context, _revealController, reset: reset);
  }

  @override
  void dispose() {
    _revealController.dispose();
    super.dispose();
  }

  void _selectOption(int index) {
    widget.onInteraction?.call();
    if (_selectedOption == index) return;
    setState(() {
      _selectedOption = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isCorrect = _options[_selectedOption].isCorrect;
    final int baseXp = isCorrect ? 60 : 40;
    final int bonusXp = isCorrect ? 10 : 0;
    final int totalXp = baseXp + bonusXp;
    final Color statusColor = isCorrect
        ? AppColors.emerald
        : AppColors.accentAmber;

    return AnimatedBuilder(
      animation: _revealController,
      builder: (context, _) {
        final double footerT = const Interval(
          0.42,
          0.98,
          curve: SpringWaveFrame.expoOut,
        ).transform(_revealController.value);

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _StaggeredEntrance(
              order: 0,
              isVisible: widget.isVisible,
              replayToken: widget.replayToken,
              child: _MockupWindowHeader(
                accentColor: widget.accentColor,
                icon: Icons.bolt_rounded,
                eyebrow: isCorrect
                    ? 'STEP QUIZ · 3 / 3 CORRECT'
                    : 'STEP QUIZ · 2 / 3 CORRECT',
                interactiveHint: 'Tap an option below to test instant feedback',
                badgeText: '+$totalXp XP EARNED',
              ),
            ),
            SizedBox(height: widget.isMobile ? 9 : 11),

            // Interactive Question & 4-Option Wave Card
            _ObsidianSubPanel(
              borderColor: widget.accentColor.withValues(alpha: 0.34),
              glowColor: widget.accentColor,
              padding: EdgeInsets.all(widget.isMobile ? 11 : 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'Question 3 of 3',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: widget.accentColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _AccentBadgePill(
                        text: isCorrect ? '100% Accuracy' : 'Try Option B',
                        color: statusColor,
                        icon: isCorrect
                            ? Icons.verified_rounded
                            : Icons.info_outline_rounded,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "According to Einstein's equivalence principle in general relativity, why does a beam of light bend when passing near a massive star?",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: widget.isMobile ? 12.0 : 12.5,
                      fontWeight: FontWeight.w700,
                      height: 1.30,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (int i = 0; i < _options.length; i++) ...[
                    if (i > 0) const SizedBox(height: 5),
                    StaggeredSpringWaveItem(
                      animation: _revealController,
                      index: i,
                      initialDelay: 150.0 / 820.0,
                      stepOffset: 48.0 / 820.0,
                      itemDuration: 460.0 / 820.0,
                      child: _QuizOptionRow(
                        optionKey: ValueKey<String>(
                          'quiz_option_${_options[i].label}',
                        ),
                        label: _options[i].label,
                        text: _options[i].text,
                        isSelected: _selectedOption == i,
                        isHovered: _hoveredOption == i,
                        isCorrectOption: _options[i].isCorrect,
                        isRevealing: !_revealController.isCompleted,
                        onHoverChange: (hovering) {
                          setState(() {
                            _hoveredOption = hovering
                                ? i
                                : (_hoveredOption == i ? null : _hoveredOption);
                          });
                        },
                        onTap: () => _selectOption(i),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: widget.isMobile ? 8 : 10),

            // Instant Rationale Callout
            Opacity(
              opacity: footerT.clamp(0.0, 1.0),
              child: Transform.translate(
                offset: Offset(0, 8.0 * (1.0 - footerT)),
                child: _ObsidianSubPanel(
                  borderColor: statusColor.withValues(alpha: 0.38),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8.5,
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    child: Row(
                      key: ValueKey<bool>(isCorrect),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          isCorrect
                              ? Icons.lightbulb_rounded
                              : Icons.psychology_alt_rounded,
                          color: statusColor,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isCorrect
                                ? 'Rationale: By the equivalence principle, a freely falling frame is locally flat while an accelerating frame bends light—so spacetime curvature deflects null geodesics near massive stars.'
                                : 'Hint: Photons are massless and vacuum has no optical refraction—spacetime curvature bends null geodesics. Select Option B for +10 XP!',
                            style: const TextStyle(
                              color: Color(0xFFCBD5E1),
                              fontSize: 10.8,
                              height: 1.32,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: widget.isMobile ? 8 : 10),

            // Exact XP Breakdown Chips
            Opacity(
              opacity: footerT.clamp(0.0, 1.0),
              child: Transform.translate(
                offset: Offset(0, 6.0 * (1.0 - footerT)),
                child: Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _XpBreakdownChip(
                      label: isCorrect ? '3 × 20 Base' : '2 × 20 Base',
                      value: '+$baseXp XP',
                      color: widget.accentColor,
                    ),
                    _XpBreakdownChip(
                      label: '3/3 Bonus',
                      value: '+$bonusXp XP',
                      color: AppColors.accentAmber,
                    ),
                    _XpBreakdownChip(
                      label: 'Total',
                      value: '$totalXp XP',
                      color: statusColor,
                      isHighlighted: true,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _QuizOptionRow extends StatelessWidget {
  final Key optionKey;
  final String label;
  final String text;
  final bool isSelected;
  final bool isHovered;
  final bool isCorrectOption;
  final bool isRevealing;
  final ValueChanged<bool> onHoverChange;
  final VoidCallback onTap;

  const _QuizOptionRow({
    required this.optionKey,
    required this.label,
    required this.text,
    required this.isSelected,
    required this.isHovered,
    required this.isCorrectOption,
    required this.isRevealing,
    required this.onHoverChange,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color activeColor = isCorrectOption
        ? AppColors.emerald
        : AppColors.accentRose;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => onHoverChange(true),
      onExit: (_) => onHoverChange(false),
      child: GestureDetector(
        key: optionKey,
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: isRevealing
              ? Duration.zero
              : const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6.5),
          decoration: BoxDecoration(
            color: isSelected
                ? activeColor.withValues(alpha: 0.14)
                : Colors.white.withValues(alpha: isHovered ? 0.065 : 0.03),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected
                  ? activeColor.withValues(alpha: 0.78)
                  : Colors.white.withValues(alpha: isHovered ? 0.22 : 0.08),
              width: isSelected ? 1.25 : 1.0,
            ),
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? activeColor
                      : Colors.white.withValues(alpha: 0.09),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: isSelected
                        ? (isCorrectOption
                              ? const Color(0xFF06281E)
                              : Colors.white)
                        : Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : const Color(0xFF94A3B8),
                    fontSize: 11.2,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
              if (isSelected)
                Icon(
                  isCorrectOption
                      ? Icons.check_circle_rounded
                      : Icons.cancel_rounded,
                  color: activeColor,
                  size: 16,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _XpBreakdownChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool isHighlighted;

  const _XpBreakdownChip({
    required this.label,
    required this.value,
    required this.color,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isHighlighted ? 0.18 : 0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: color.withValues(alpha: isHighlighted ? 0.72 : 0.30),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              '$label: ',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFFCBD5E1),
                fontSize: 10.8,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 11.2,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// SLIDE 2: INTERACTIVE 10-LEVEL MASTERY LADDER (SYNCED WITH GamificationUtils)
// ═════════════════════════════════════════════════════════════════════════════

class _MasteryLadderMockup extends StatefulWidget {
  final Color accentColor;
  final bool isMobile;
  final bool isTablet;
  final bool isLargeDesktop;
  final bool isVisible;
  final int replayToken;
  final VoidCallback? onInteraction;

  const _MasteryLadderMockup({
    required this.accentColor,
    required this.isMobile,
    required this.isTablet,
    required this.isLargeDesktop,
    this.isVisible = true,
    this.replayToken = 0,
    this.onInteraction,
  });

  @override
  State<_MasteryLadderMockup> createState() => _MasteryLadderMockupState();
}

class _MasteryLadderMockupState extends State<_MasteryLadderMockup>
    with SingleTickerProviderStateMixin {
  // Default: Level 6 (Concept Master, index 5)
  int _selectedIndex = 5;
  int? _hoveredIndex;
  late final AnimationController _revealController;
  bool _hasStartedReveal = false;

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    if (widget.isVisible) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _startReveal());
    }
  }

  @override
  void didUpdateWidget(covariant _MasteryLadderMockup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isVisible && widget.isVisible && !_hasStartedReveal) {
      _startReveal();
    } else if (oldWidget.replayToken != widget.replayToken &&
        widget.isVisible) {
      _hasStartedReveal = false;
      _startReveal(reset: true);
    }
  }

  void _startReveal({bool reset = false}) {
    if (_hasStartedReveal || !mounted) return;
    _hasStartedReveal = true;
    _runSlideReveal(context, _revealController, reset: reset);
  }

  @override
  void dispose() {
    _revealController.dispose();
    super.dispose();
  }

  void _selectLevel(int index) {
    widget.onInteraction?.call();
    if (_selectedIndex == index) return;
    setState(() {
      _selectedIndex = index;
    });
  }

  /// Normalized visual step height for each level (L1: 0 XP -> L10: 1000 XP),
  /// keeping L1 cleanly visible and clickable as the first rung.
  static double _normalizedRungHeight(int xpRequired) {
    return (0.12 + (xpRequired / 1000.0) * 0.88).clamp(0.12, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final levels = GamificationUtils.levels;
    final currentMap = levels[_selectedIndex];
    final int currentLevel = currentMap['level'] as int;
    final String currentTitle = currentMap['title'] as String;
    final int currentXpReq = currentMap['xp_required'] as int;
    final bool isMax = _selectedIndex == levels.length - 1;
    final int nextXp = isMax
        ? 1000
        : (levels[_selectedIndex + 1]['xp_required'] as int);
    final String nextTitle = isMax
        ? 'Apex Rank'
        : (levels[_selectedIndex + 1]['title'] as String);
    final double ringProgress = isMax ? 1.0 : (currentLevel / 10.0);
    final String description = GamificationUtils.getLevelDescription(
      currentLevel,
    );
    final double chartHeight = widget.isMobile
        ? 162
        : (widget.isLargeDesktop ? 186 : 174);

    return AnimatedBuilder(
      animation: _revealController,
      builder: (context, _) {
        final double revealValue = _revealController.value;
        final double heroT = const Interval(
          0.12,
          0.90,
          curve: SpringWaveFrame.expoOut,
        ).transform(revealValue);
        final double chartOpacity = const Interval(
          0.0,
          0.14,
          curve: Curves.easeOut,
        ).transform(revealValue);
        final double pathT = const Interval(
          0.16,
          0.96,
          curve: SpringWaveFrame.expoOut,
        ).transform(revealValue);
        final List<SpringWaveFrame> rungFrames = List.generate(
          levels.length,
          (i) => SpringWaveFrame.compute(
            progress: revealValue,
            index: i,
            initialDelay: 150.0 / 1100.0,
            stepOffset: 48.0 / 1100.0,
            itemDuration: 460.0 / 1100.0,
          ),
        );
        final List<double> rungReveals = rungFrames
            .map((f) => f.easeT)
            .toList(growable: false);
        final int animatedLevelNum = _revealController.isCompleted
            ? currentLevel
            : (1 + ((currentLevel - 1) * heroT)).round().clamp(1, currentLevel);

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _StaggeredEntrance(
              order: 0,
              isVisible: widget.isVisible,
              replayToken: widget.replayToken,
              child: _MockupWindowHeader(
                accentColor: widget.accentColor,
                icon: Icons.military_tech_rounded,
                eyebrow: '10-LEVEL PROGRESSION LADDER',
                interactiveHint: 'Tap any rung (L1–L10) on the ladder chart',
                badgeText: 'LVL $currentLevel / 10',
              ),
            ),
            SizedBox(height: widget.isMobile ? 10 : 12),

            // Hero Active Rank Summary Card (App Theme Green)
            _StaggeredEntrance(
              order: 1,
              isVisible: widget.isVisible,
              replayToken: widget.replayToken,
              child: _ObsidianSubPanel(
                borderColor: widget.accentColor.withValues(alpha: 0.44),
                glowColor: widget.accentColor,
                padding: EdgeInsets.all(widget.isMobile ? 11 : 13),
                child: Row(
                  children: [
                    Builder(
                      builder: (context) {
                        final double ringSize = widget.isMobile ? 48 : 54;
                        return SizedBox(
                          width: ringSize,
                          height: ringSize,
                          child: _revealController.isCompleted
                              ? TweenAnimationBuilder<double>(
                                  tween: Tween<double>(
                                    begin: ringProgress,
                                    end: ringProgress,
                                  ),
                                  duration: const Duration(milliseconds: 420),
                                  curve: Curves.easeOutCubic,
                                  builder: (context, animatedPct, _) {
                                    return Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        GradientCircularProgress(
                                          progress: animatedPct,
                                          size: ringSize,
                                          strokeWidth: 4.5,
                                          trackColor: Colors.white.withValues(
                                            alpha: 0.10,
                                          ),
                                          gradient: LinearGradient(
                                            colors: [
                                              widget.accentColor,
                                              AppColors.greenMint,
                                            ],
                                          ),
                                        ),
                                        Text(
                                          '$currentLevel',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: widget.isMobile ? 15 : 17,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                )
                              : Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    GradientCircularProgress(
                                      progress: (ringProgress * heroT).clamp(
                                        0.0,
                                        1.0,
                                      ),
                                      size: ringSize,
                                      strokeWidth: 4.5,
                                      trackColor: Colors.white.withValues(
                                        alpha: 0.10,
                                      ),
                                      gradient: LinearGradient(
                                        colors: [
                                          widget.accentColor,
                                          AppColors.greenMint,
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '$animatedLevelNum',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: widget.isMobile ? 15 : 17,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ),
                        );
                      },
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 3,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                currentTitle,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: widget.isMobile ? 13.5 : 14.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                isMax ? '1,000+ XP' : '$currentXpReq XP',
                                style: TextStyle(
                                  color: widget.accentColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFCBD5E1),
                              fontSize: 11,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            isMax
                                ? 'Maximum Scholarly Rank Unlocked'
                                : 'Next Rank: $nextTitle at $nextXp XP',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: widget.accentColor.withValues(alpha: 0.92),
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: widget.isMobile ? 10 : 12),

            // Interactive 10-Level Ascending Ladder Chart (Staggered Equalizer Climb)
            Opacity(
              opacity: chartOpacity,
              child: _ObsidianSubPanel(
                borderColor: widget.accentColor.withValues(alpha: 0.30),
                padding: EdgeInsets.fromLTRB(
                  widget.isMobile ? 10 : 13,
                  11,
                  widget.isMobile ? 10 : 13,
                  10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Flexible(
                          child: Text(
                            'ALL 10 LEVELS · 0 → 1,000 XP',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.9,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _AccentBadgePill(
                          text: 'L$currentLevel · $currentXpReq XP',
                          color: widget.accentColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: chartHeight,
                      child: Builder(
                        builder: (context) {
                          const double topSpace = 22.0;
                          const double bottomSpace = 20.0;
                          final double plotHeight =
                              chartHeight - topSpace - bottomSpace;

                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Y-Axis Labels (1K, 500, 0)
                              SizedBox(
                                width: widget.isMobile ? 24 : 28,
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    top: topSpace - 5,
                                    bottom: bottomSpace - 4,
                                  ),
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: const [
                                      Text(
                                        '1K',
                                        style: TextStyle(
                                          color: Color(0xFF64748B),
                                          fontSize: 9,
                                          fontWeight: FontWeight.w700,
                                          fontFeatures: [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        '500',
                                        style: TextStyle(
                                          color: Color(0xFF64748B),
                                          fontSize: 9,
                                          fontWeight: FontWeight.w700,
                                          fontFeatures: [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        '0',
                                        style: TextStyle(
                                          color: Color(0xFF64748B),
                                          fontSize: 9,
                                          fontWeight: FontWeight.w700,
                                          fontFeatures: [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),

                              // Interactive Ladder Canvas + 10 Staggered Rungs
                              Expanded(
                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                      child: IgnorePointer(
                                        child: CustomPaint(
                                          painter: _MasteryLadderChartPainter(
                                            levels: levels,
                                            selectedIndex: _selectedIndex,
                                            rungReveals: rungReveals,
                                            pathProgress: pathT,
                                            accentColor: widget.accentColor,
                                            topSpace: topSpace,
                                            bottomSpace: bottomSpace,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: List.generate(levels.length, (i) {
                                        final int levelNum =
                                            levels[i]['level'] as int;
                                        final int xpReq =
                                            levels[i]['xp_required'] as int;
                                        final bool isSelected =
                                            i == _selectedIndex;
                                        final bool isUnlocked =
                                            i < _selectedIndex;
                                        final bool isHovered =
                                            _hoveredIndex == i;
                                        final SpringWaveFrame rungFrame =
                                            rungFrames[i];
                                        final double rungReveal =
                                            rungFrame.easeT;
                                        final double normH =
                                            _normalizedRungHeight(xpReq) *
                                            rungReveal;
                                        final double barHeight =
                                            rungReveal <= 0.01
                                            ? 0.0
                                            : (plotHeight * normH).clamp(
                                                2.0,
                                                plotHeight,
                                              );

                                        return Expanded(
                                          child: MouseRegion(
                                            cursor: SystemMouseCursors.click,
                                            onEnter: (_) => setState(
                                              () => _hoveredIndex = i,
                                            ),
                                            onExit: (_) {
                                              if (_hoveredIndex == i) {
                                                setState(
                                                  () => _hoveredIndex = null,
                                                );
                                              }
                                            },
                                            child: GestureDetector(
                                              key: ValueKey<String>(
                                                'ladder_level_$levelNum',
                                              ),
                                              onTap: () => _selectLevel(i),
                                              behavior: HitTestBehavior.opaque,
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.end,
                                                children: [
                                                  // Floating XP callout on selected rung or apex L10
                                                  SizedBox(
                                                    height: topSpace,
                                                    child: Align(
                                                      alignment:
                                                          Alignment.bottomCenter,
                                                      child: Opacity(
                                                        opacity: rungReveal
                                                            .clamp(0.0, 1.0),
                                                        child: isSelected
                                                            ? FittedBox(
                                                                fit: BoxFit
                                                                    .scaleDown,
                                                                child: Padding(
                                                                  padding:
                                                                      const EdgeInsets.only(
                                                                        bottom:
                                                                            4,
                                                                      ),
                                                                  child: Text(
                                                                    xpReq >=
                                                                            1000
                                                                        ? '1K'
                                                                        : '$xpReq',
                                                                    style: TextStyle(
                                                                      color: widget
                                                                          .accentColor,
                                                                      fontSize:
                                                                          9.5,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w900,
                                                                      fontFeatures: const [
                                                                        FontFeature.tabularFigures(),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ),
                                                              )
                                                            : (levelNum == 10
                                                                  ? const Padding(
                                                                      padding: EdgeInsets.only(
                                                                        bottom:
                                                                            4,
                                                                      ),
                                                                      child: Icon(
                                                                        Icons
                                                                            .workspace_premium_rounded,
                                                                        color: AppColors
                                                                            .accentAmber,
                                                                        size:
                                                                            12,
                                                                      ),
                                                                    )
                                                                  : const SizedBox.shrink()),
                                                      ),
                                                    ),
                                                  ),

                                                  // Remaining flexible space above rung
                                                  Expanded(
                                                    child: Align(
                                                      alignment:
                                                          Alignment.bottomCenter,
                                                      child: Padding(
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              horizontal:
                                                                  widget.isMobile
                                                                  ? 2.5
                                                                  : 4.5,
                                                            ),
                                                        child: Opacity(
                                                          opacity:
                                                              rungFrame.opacity,
                                                          child: Transform.translate(
                                                            offset: Offset(
                                                              0,
                                                              rungFrame
                                                                  .translateY,
                                                            ),
                                                            child: Transform.scale(
                                                              scale: rungFrame
                                                                  .scale,
                                                              alignment: Alignment
                                                                  .bottomCenter,
                                                              child: SizedBox(
                                                                width: double
                                                                    .infinity,
                                                                height:
                                                                    barHeight,
                                                                child: AnimatedContainer(
                                                                  duration:
                                                                      _revealController
                                                                          .isCompleted
                                                                      ? const Duration(
                                                                          milliseconds:
                                                                              180,
                                                                        )
                                                                      : Duration
                                                                            .zero,
                                                                  curve: Curves
                                                                      .easeOutCubic,
                                                            transform:
                                                                Matrix4.translationValues(
                                                                  0,
                                                                  isHovered &&
                                                                          !isSelected
                                                                      ? -2.0
                                                                      : 0.0,
                                                                  0,
                                                                ),
                                                            decoration: BoxDecoration(
                                                            color: isSelected
                                                                ? widget
                                                                      .accentColor
                                                                : (isUnlocked
                                                                      ? widget
                                                                            .accentColor
                                                                            .withValues(
                                                                              alpha: isHovered
                                                                                  ? 0.56
                                                                                  : 0.40,
                                                                            )
                                                                      : Colors.white.withValues(
                                                                          alpha: isHovered
                                                                              ? 0.18
                                                                              : 0.08,
                                                                        )),
                                                            borderRadius:
                                                                const BorderRadius.vertical(
                                                                  top: Radius.circular(
                                                                    5,
                                                                  ),
                                                                  bottom: Radius.circular(
                                                                    2,
                                                                  ),
                                                                ),
                                                            border: Border.all(
                                                              color: isSelected
                                                                  ? Colors.white
                                                                        .withValues(
                                                                          alpha:
                                                                              0.75,
                                                                        )
                                                                  : (isUnlocked
                                                                        ? widget
                                                                              .accentColor
                                                                              .withValues(
                                                                                alpha: isHovered
                                                                                    ? 0.85
                                                                                    : 0.60,
                                                                              )
                                                                        : Colors.white.withValues(
                                                                            alpha: isHovered
                                                                                ? 0.30
                                                                                : 0.10,
                                                                          )),
                                                              width: isSelected
                                                                  ? 1.2
                                                                  : 0.8,
                                                            ),
                                                            boxShadow:
                                                                isSelected ||
                                                                    isHovered
                                                                ? [
                                                                    BoxShadow(
                                                                      color: widget
                                                                          .accentColor
                                                                          .withValues(
                                                                            alpha: isSelected
                                                                                ? 0.45
                                                                                : 0.24,
                                                                          ),
                                                                      blurRadius:
                                                                          12,
                                                                    ),
                                                                  ]
                                                                : null,
                                                            ),
                                                          ),
                                                          ),
                                                        ),
                                                        ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),

                                                  // Bottom Level Tick (L1..L10)
                                                  SizedBox(
                                                    height: bottomSpace,
                                                    child: Center(
                                                      child: FittedBox(
                                                        fit: BoxFit.scaleDown,
                                                        child: Text(
                                                          'L$levelNum',
                                                          style: TextStyle(
                                                            color:
                                                                isSelected ||
                                                                    isHovered
                                                                ? Colors.white
                                                                : (isUnlocked
                                                                      ? widget
                                                                            .accentColor
                                                                      : const Color(
                                                                          0xFF64748B,
                                                                        )),
                                                            fontSize:
                                                                widget.isMobile
                                                                ? 8.5
                                                                : 9.5,
                                                            fontWeight:
                                                                isSelected
                                                                ? FontWeight
                                                                      .w900
                                                                : FontWeight
                                                                      .w700,
                                                            fontFeatures: const [
                                                              FontFeature.tabularFigures(),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      }),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Paints the horizontal reference gridlines, stepped ascending ladder curve,
/// and glowing milestone nodes aligned to the 10 interactive level rungs.
class _MasteryLadderChartPainter extends CustomPainter {
  final List<Map<String, Object>> levels;
  final int selectedIndex;
  final List<double> rungReveals;
  final double pathProgress;
  final Color accentColor;
  final double topSpace;
  final double bottomSpace;

  const _MasteryLadderChartPainter({
    required this.levels,
    required this.selectedIndex,
    required this.rungReveals,
    required this.pathProgress,
    required this.accentColor,
    required this.topSpace,
    required this.bottomSpace,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double plotHeight = (size.height - topSpace - bottomSpace).clamp(
      1.0,
      size.height,
    );
    final double bottomY = size.height - bottomSpace;

    // 1. Subtle horizontal reference gridlines (0, 500, 1000 XP)
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..strokeWidth = 1.0;

    for (final fraction in [0.0, 0.5, 1.0]) {
      final double y = bottomY - (plotHeight * fraction);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (levels.isEmpty) return;
    final double colWidth = size.width / levels.length;

    // Compute exact top-center points for each of the 10 rungs
    final List<Offset> points = List.generate(levels.length, (i) {
      final int xp = levels[i]['xp_required'] as int;
      final double rungFactor = i < rungReveals.length ? rungReveals[i] : 1.0;
      final double normH =
          _MasteryLadderMockupState._normalizedRungHeight(xp) * rungFactor;
      final double barH = rungFactor <= 0.01
          ? 0.0
          : (plotHeight * normH).clamp(2.0, plotHeight);
      final double x = (i + 0.5) * colWidth;
      final double y = bottomY - barH;
      return Offset(x, y);
    });

    final double clampedPath = pathProgress.clamp(0.0, 1.0);
    if (clampedPath <= 0.0) return;

    // Build full stepped path across all levels and extract active/future segments smoothly
    final Path activePath = Path();
    for (int i = 0; i <= selectedIndex && i < points.length; i++) {
      final p = points[i];
      if (i == 0) {
        activePath.moveTo(p.dx, p.dy);
      } else {
        activePath.lineTo(p.dx, points[i - 1].dy);
        activePath.lineTo(p.dx, p.dy);
      }
    }

    final Path futurePath = Path();
    for (int i = selectedIndex; i < points.length; i++) {
      final p = points[i];
      if (i == selectedIndex) {
        futurePath.moveTo(p.dx, p.dy);
      } else {
        futurePath.lineTo(p.dx, points[i - 1].dy);
        futurePath.lineTo(p.dx, p.dy);
      }
    }

    final double splitRatio = selectedIndex / (levels.length - 1);
    final double activeSweep = splitRatio <= 0
        ? 1.0
        : (clampedPath / splitRatio).clamp(0.0, 1.0);
    final double futureSweep = splitRatio >= 1.0
        ? 0.0
        : ((clampedPath - splitRatio) / (1.0 - splitRatio)).clamp(0.0, 1.0);

    // 2. Stepped ascending path for upcoming levels
    if (futureSweep > 0.0) {
      final futureMetrics = futurePath.computeMetrics().toList();
      if (futureMetrics.isNotEmpty) {
        final Path partialFuture = futureSweep >= 1.0
            ? futurePath
            : futureMetrics.first.extractPath(
                0,
                futureMetrics.first.length * futureSweep,
              );
        canvas.drawPath(
          partialFuture,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.18)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );
      }
    }

    // 3. Glowing emerald stepped ascending path up to selectedIndex
    Offset? tipPos;
    if (activeSweep > 0.0) {
      final activeMetrics = activePath.computeMetrics().toList();
      if (activeMetrics.isNotEmpty) {
        final metric = activeMetrics.first;
        final double drawLen = metric.length * activeSweep;
        final Path partialActive = activeSweep >= 1.0
            ? activePath
            : metric.extractPath(0, drawLen);
        if (clampedPath < 0.98) {
          tipPos = metric.getTangentForOffset(drawLen)?.position;
        }
        canvas.drawPath(
          partialActive,
          Paint()
            ..color = accentColor.withValues(alpha: 0.90)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );
      }
    }

    // 4. Node dots at top of every rung popping with its staggered reveal
    for (int i = 0; i < points.length; i++) {
      final double reveal = i < rungReveals.length ? rungReveals[i] : 1.0;
      if (reveal <= 0.05) continue;
      final bool isSelected = i == selectedIndex;
      final bool isUnlocked = i <= selectedIndex;
      if (isSelected) {
        canvas.drawCircle(
          points[i],
          6.0 * reveal,
          Paint()..color = accentColor.withValues(alpha: 0.30 * reveal),
        );
        canvas.drawCircle(
          points[i],
          3.2 * reveal,
          Paint()..color = Colors.white.withValues(alpha: reveal),
        );
      } else {
        canvas.drawCircle(
          points[i],
          2.2 * reveal,
          Paint()
            ..color =
                (isUnlocked
                        ? accentColor
                        : Colors.white.withValues(alpha: 0.25))
                    .withValues(alpha: reveal),
        );
      }
    }

    if (tipPos != null && clampedPath > 0.02 && activeSweep < 0.99) {
      canvas.drawCircle(
        tipPos,
        6.5,
        Paint()..color = AppColors.greenMint.withValues(alpha: 0.35),
      );
      canvas.drawCircle(tipPos, 3.0, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _MasteryLadderChartPainter oldDelegate) {
    return oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.pathProgress != pathProgress ||
        oldDelegate.rungReveals != rungReveals ||
        oldDelegate.accentColor != accentColor;
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// SLIDE 3: INTERACTIVE 6-TIER PRESTIGE TROPHY VAULT (BRONZE -> DIAMOND)
// ═════════════════════════════════════════════════════════════════════════════

class _TrophyTierSpec {
  final String id;
  final String title;
  final String rankSubtitle;
  final bool sampleUnlocked;
  final List<String> requirements;

  const _TrophyTierSpec({
    required this.id,
    required this.title,
    required this.rankSubtitle,
    required this.sampleUnlocked,
    required this.requirements,
  });
}

class _PrestigeTrophyVaultMockup extends StatefulWidget {
  final Color accentColor;
  final bool isMobile;
  final bool isTablet;
  final bool isLargeDesktop;
  final bool isVisible;
  final int replayToken;
  final VoidCallback? onInteraction;

  const _PrestigeTrophyVaultMockup({
    required this.accentColor,
    required this.isMobile,
    required this.isTablet,
    required this.isLargeDesktop,
    this.isVisible = true,
    this.replayToken = 0,
    this.onInteraction,
  });

  @override
  State<_PrestigeTrophyVaultMockup> createState() =>
      _PrestigeTrophyVaultMockupState();
}

class _PrestigeTrophyVaultMockupState extends State<_PrestigeTrophyVaultMockup>
    with SingleTickerProviderStateMixin {
  // Default to Gold Trophy (index 2)
  int _selectedTierIndex = 2;
  int? _hoveredTierIndex;
  late final AnimationController _revealController;
  bool _hasStartedReveal = false;

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (widget.isVisible) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _startReveal());
    }
  }

  @override
  void didUpdateWidget(covariant _PrestigeTrophyVaultMockup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isVisible && widget.isVisible && !_hasStartedReveal) {
      _startReveal();
    } else if (oldWidget.replayToken != widget.replayToken &&
        widget.isVisible) {
      _hasStartedReveal = false;
      _startReveal(reset: true);
    }
  }

  void _startReveal({bool reset = false}) {
    if (_hasStartedReveal || !mounted) return;
    _hasStartedReveal = true;
    _runSlideReveal(context, _revealController, reset: reset);
  }

  @override
  void dispose() {
    _revealController.dispose();
    super.dispose();
  }

  static const List<_TrophyTierSpec> _tiers = [
    _TrophyTierSpec(
      id: 'bronze',
      title: 'Bronze Trophy',
      rankSubtitle: 'First Milestone Mastery',
      sampleUnlocked: true,
      requirements: ['1 Session', '5 Steps', '3 Perfect Quizzes'],
    ),
    _TrophyTierSpec(
      id: 'silver',
      title: 'Silver Trophy',
      rankSubtitle: 'Active Study Consistency',
      sampleUnlocked: true,
      requirements: ['5 Sessions', '25 Steps', '8 Perfect Quizzes', '2-Day Streak'],
    ),
    _TrophyTierSpec(
      id: 'gold',
      title: 'Gold Trophy',
      rankSubtitle: 'Grand Sage Dedication',
      sampleUnlocked: true,
      requirements: ['10 Sessions', '60 Steps', '15 Perfect Quizzes', '1,000 XP'],
    ),
    _TrophyTierSpec(
      id: 'platinum',
      title: 'Platinum Trophy',
      rankSubtitle: 'Knowledge Marathoner',
      sampleUnlocked: false,
      requirements: ['25 Sessions', '150 Steps', '25 Perfect Quizzes', '7-Day Streak'],
    ),
    _TrophyTierSpec(
      id: 'sapphire',
      title: 'Sapphire Trophy',
      rankSubtitle: 'Dedicated Polymath Scholar',
      sampleUnlocked: false,
      requirements: ['50 Sessions', '250 Steps', '40 Perfect Quizzes', '14-Day Streak'],
    ),
    _TrophyTierSpec(
      id: 'diamond',
      title: 'Diamond Trophy',
      rankSubtitle: 'Apex Century Master',
      sampleUnlocked: false,
      requirements: ['100 Sessions', '500 Steps', '75 Perfect Quizzes', '30-Day Streak'],
    ),
  ];

  void _selectTier(int index) {
    widget.onInteraction?.call();
    if (_selectedTierIndex == index) return;
    setState(() {
      _selectedTierIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final _TrophyTierSpec activeTier = _tiers[_selectedTierIndex];
    final TrophyStyle activeStyle = getTrophyStyle(activeTier.id);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StaggeredEntrance(
          order: 0,
          isVisible: widget.isVisible,
          replayToken: widget.replayToken,
          child: _MockupWindowHeader(
            accentColor: widget.accentColor,
            icon: Icons.emoji_events_rounded,
            eyebrow: '6-TIER PRESTIGE TROPHY VAULT',
            interactiveHint: 'Tap any crest below to inspect unlock milestones',
            badgeText: '3 / 6 UNLOCKED',
          ),
        ),
        SizedBox(height: widget.isMobile ? 10 : 12),

        // 1. Selected Trophy Spotlight Card (Gold Trophy UNLOCKED on Top)
        _StaggeredEntrance(
          order: 1,
          isVisible: widget.isVisible,
          replayToken: widget.replayToken,
          child: _ObsidianSubPanel(
            borderColor: activeStyle.color.withValues(alpha: 0.45),
            glowColor: activeStyle.color,
            padding: EdgeInsets.all(widget.isMobile ? 12 : 14),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: Row(
                key: ValueKey<String>(activeTier.id),
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: widget.isMobile ? 60 : 68,
                    height: widget.isMobile ? 60 : 68,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: activeStyle.color.withValues(alpha: 0.14),
                      border: Border.all(
                        color: activeStyle.color.withValues(alpha: 0.65),
                      ),
                    ),
                    child: _TrophyArtwork(
                      style: activeStyle,
                      unlocked: activeTier.sampleUnlocked,
                      size: widget.isMobile ? 44 : 52,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              activeTier.title,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: widget.isMobile ? 13.5 : 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            _AccentBadgePill(
                              text: activeTier.sampleUnlocked
                                  ? 'UNLOCKED'
                                  : 'PRESTIGE GOAL',
                              color: activeTier.sampleUnlocked
                                  ? const Color(0xFFF59E0B)
                                  : activeStyle.color,
                              icon: activeTier.sampleUnlocked
                                  ? Icons.verified_rounded
                                  : Icons.flag_rounded,
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          activeTier.rankSubtitle,
                          style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 5,
                          runSpacing: 5,
                          children: activeTier.requirements.map((req) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7.5,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: activeStyle.color.withValues(
                                  alpha: 0.11,
                                ),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: activeStyle.color.withValues(
                                    alpha: 0.30,
                                  ),
                                ),
                              ),
                              child: Text(
                                req,
                                style: const TextStyle(
                                  color: Color(0xFFE2E8F0),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: widget.isMobile ? 14 : 18),

        // 2. Cardless Showcase of All 6 Larger Trophy Crests
        AnimatedBuilder(
          animation: _revealController,
          builder: (context, _) {
            if (widget.isMobile) {
              return Column(
                children: [
                  _buildTrophyRow(0, 3),
                  const SizedBox(height: 12),
                  _buildTrophyRow(3, 6),
                ],
              );
            }
            return _buildTrophyRow(0, 6);
          },
        ),
      ],
    );
  }

  Widget _buildTrophyRow(int start, int end) {
    final int count = end - start;
    final double artworkSize = widget.isMobile
        ? 52.0
        : (widget.isLargeDesktop ? 64.0 : 58.0);
    final double haloSize = artworkSize + 14.0;

    return Row(
      children: List.generate(count, (idx) {
        final int tierIdx = start + idx;
        final _TrophyTierSpec tier = _tiers[tierIdx];
        final TrophyStyle style = getTrophyStyle(tier.id);
        final bool isSelected = tierIdx == _selectedTierIndex;
        final bool isHovered = _hoveredTierIndex == tierIdx;
        final double interactiveScale = isSelected
            ? 1.10
            : (isHovered ? 1.05 : 1.0);

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: idx == count - 1 ? 0 : (widget.isMobile ? 6 : 6),
            ),
            child: StaggeredSpringWaveItem(
              animation: _revealController,
              index: tierIdx,
              initialDelay: 150.0 / 900.0,
              stepOffset: 48.0 / 900.0,
              itemDuration: 460.0 / 900.0,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                onEnter: (_) => setState(() => _hoveredTierIndex = tierIdx),
                onExit: (_) {
                  if (_hoveredTierIndex == tierIdx) {
                    setState(() => _hoveredTierIndex = null);
                  }
                },
                child: GestureDetector(
                  key: ValueKey<String>('trophy_tile_${tier.id}'),
                  onTap: () => _selectTier(tierIdx),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: _revealController.isCompleted
                              ? const Duration(milliseconds: 220)
                              : Duration.zero,
                          curve: Curves.easeOutCubic,
                          transform: Matrix4.translationValues(
                            0,
                            isSelected ? -4.0 : (isHovered ? -2.0 : 0.0),
                            0,
                          ),
                          child: AnimatedScale(
                            duration: _revealController.isCompleted
                                ? const Duration(milliseconds: 220)
                                : Duration.zero,
                            curve: Curves.easeOutCubic,
                            scale: interactiveScale,
                            child: SizedBox(
                              width: haloSize,
                              height: haloSize,
                              child: Stack(
                                alignment: Alignment.center,
                                clipBehavior: Clip.none,
                                children: [
                                  if (isSelected ||
                                      isHovered ||
                                      tier.sampleUnlocked)
                                    Positioned.fill(
                                      child: IgnorePointer(
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: RadialGradient(
                                              colors: [
                                                style.color.withValues(
                                                  alpha: isSelected
                                                      ? 0.34
                                                      : (isHovered
                                                            ? 0.22
                                                            : 0.12),
                                                ),
                                                style.color.withValues(
                                                  alpha: 0.0,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  _TrophyArtwork(
                                    style: style,
                                    unlocked: tier.sampleUnlocked,
                                    size: artworkSize,
                                  ),
                                  Positioned(
                                    right: 2,
                                    bottom: 2,
                                    child: tier.sampleUnlocked
                                        ? Container(
                                            padding: const EdgeInsets.all(2.5),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: const Color(0xFF1C1917),
                                              border: Border.all(
                                                color: const Color(0xFFFFD700),
                                                width: 1.1,
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: const Color(
                                                    0xFFF59E0B,
                                                  ).withValues(alpha: 0.45),
                                                  blurRadius: 5,
                                                ),
                                              ],
                                            ),
                                            child: const Icon(
                                              Icons.verified_rounded,
                                              color: Color(0xFFF59E0B),
                                              size: 11,
                                            ),
                                          )
                                        : Container(
                                            padding: const EdgeInsets.all(2.5),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: const Color(0xFF0F111D),
                                              border: Border.all(
                                                color: const Color(0xFF475569),
                                                width: 1.1,
                                              ),
                                            ),
                                            child: const Icon(
                                              Icons.lock_rounded,
                                              color: Color(0xFF94A3B8),
                                              size: 10,
                                            ),
                                          ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          tier.title.replaceAll(' Trophy', ''),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : (tier.sampleUnlocked
                                      ? const Color(0xFFE2E8F0)
                                      : const Color(0xFF94A3B8)),
                            fontSize: widget.isMobile ? 11.0 : 11.5,
                            fontWeight: isSelected
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          width: isSelected ? 22 : (isHovered ? 12 : 0),
                          height: 2.5,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? style.color
                                : style.color.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(9999),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: style.color.withValues(alpha: 0.65),
                                      blurRadius: 6,
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _TrophyArtwork extends StatelessWidget {
  final TrophyStyle style;
  final bool unlocked;
  final double size;

  const _TrophyArtwork({
    required this.style,
    required this.unlocked,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final Widget fallback = Icon(
      style.icon,
      color: unlocked ? style.color : const Color(0xFF64748B),
      size: size * 0.82,
    );

    if (style.assetPath == null) return fallback;

    final Widget image = Image.asset(
      style.assetPath!,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => fallback,
    );

    if (unlocked) return image;

    return Opacity(
      opacity: 0.55,
      child: ColorFiltered(
        colorFilter: const ColorFilter.matrix(<double>[
          0.2126, 0.7152, 0.0722, 0, 0,
          0.2126, 0.7152, 0.0722, 0, 0,
          0.2126, 0.7152, 0.0722, 0, 0,
          0, 0, 0, 1, 0,
        ]),
        child: image,
      ),
    );
  }
}
