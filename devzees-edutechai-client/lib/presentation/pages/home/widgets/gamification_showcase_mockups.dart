import 'package:flutter/material.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';
import 'package:devzees_edutechai_client/core/providers/gamification_provider.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/core/utils/trophy_utils.dart';
import 'package:devzees_edutechai_client/presentation/widgets/gradient_circular_progress.dart';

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
  final VoidCallback? onInteraction;

  const GamificationMockupContent({
    super.key,
    required this.activeIndex,
    required this.accentColor,
    this.isCompact = false,
    this.onInteraction,
  });

  @override
  Widget build(BuildContext context) {
    final bool isMobile = isCompact || Responsive.isMobile(context);
    final bool isTablet = Responsive.isTablet(context);
    final bool isLargeDesktop = Responsive.isLargeDesktop(context);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 420),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (currentChild, previousChildren) => Stack(
        alignment: Alignment.center,
        children: [...previousChildren, ?currentChild],
      ),
      transitionBuilder: (child, animation) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.035, 0),
              end: Offset.zero,
            ).animate(curved),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.965, end: 1.0).animate(curved),
              child: child,
            ),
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
          onInteraction: onInteraction,
        );
      case 1:
        return _QuizFeedbackMockup(
          accentColor: accentColor,
          isMobile: isMobile,
          isTablet: isTablet,
          isLargeDesktop: isLargeDesktop,
          onInteraction: onInteraction,
        );
      case 2:
        return _MasteryLadderMockup(
          accentColor: accentColor,
          isMobile: isMobile,
          isTablet: isTablet,
          isLargeDesktop: isLargeDesktop,
          onInteraction: onInteraction,
        );
      case 3:
      default:
        return _PrestigeTrophyVaultMockup(
          accentColor: accentColor,
          isMobile: isMobile,
          isTablet: isTablet,
          isLargeDesktop: isLargeDesktop,
          onInteraction: onInteraction,
        );
    }
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// SHARED STUDIO PRIMITIVES & ENTRANCE HELPERS
// ═════════════════════════════════════════════════════════════════════════════

class _StaggeredEntrance extends StatefulWidget {
  final int order;
  final Widget child;

  const _StaggeredEntrance({
    required this.order,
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

  @override
  void initState() {
    super.initState();
    const int baseMs = 340;
    final int delayMs = (widget.order * 65).clamp(0, 320);
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: baseMs + delayMs),
    );
    final double startFraction = delayMs / (baseMs + delayMs);
    final curve = CurvedAnimation(
      parent: _controller,
      curve: Interval(startFraction, 1.0, curve: Curves.easeOutCubic),
    );
    _opacity = curve;
    _slide = Tween<Offset>(
      begin: const Offset(0, 12),
      end: Offset.zero,
    ).animate(curve);
    _controller.forward();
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
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                accentColor.withValues(alpha: 0.28),
                AppColors.primaryViolet.withValues(alpha: 0.16),
              ],
            ),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: accentColor.withValues(alpha: 0.50)),
            boxShadow: [
              BoxShadow(
                color: accentColor.withValues(alpha: 0.22),
                blurRadius: 10,
              ),
            ],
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
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xD9121526), Color(0xCC0A0C18)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: borderColor ?? Colors.white.withValues(alpha: 0.09),
        ),
        boxShadow: glowColor != null
            ? [
                BoxShadow(
                  color: glowColor!.withValues(alpha: 0.14),
                  blurRadius: 18,
                  spreadRadius: -4,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Stack(
          children: [
            // Subtle top specular highlight
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 1,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.white.withValues(alpha: 0.14),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

class _AnimatedProgressTrack extends StatelessWidget {
  final double targetValue;
  final Color color;
  final Color? secondaryColor;

  const _AnimatedProgressTrack({
    required this.targetValue,
    required this.color,
    this.secondaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: targetValue.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 620),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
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
              widthFactor: value.clamp(0.03, 1.0),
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
      },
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
  final VoidCallback? onInteraction;

  const _StreakMultiplierMockup({
    required this.accentColor,
    required this.isMobile,
    required this.isTablet,
    required this.isLargeDesktop,
    this.onInteraction,
  });

  @override
  State<_StreakMultiplierMockup> createState() =>
      _StreakMultiplierMockupState();
}

class _StreakMultiplierMockupState extends State<_StreakMultiplierMockup> {
  int _selectedDay = 7;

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
    final int bonusPct = _selectedDay * 10;
    final int totalStepXp = 10 + _selectedDay;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StaggeredEntrance(
          order: 0,
          child: _MockupWindowHeader(
            accentColor: accent,
            icon: Icons.local_fire_department_rounded,
            eyebrow: 'DAILY HABIT ENGINE',
            interactiveHint: 'Tap any day (1–10) to preview XP boost',
            badgeText: '+$bonusPct% BOOST',
          ),
        ),
        SizedBox(height: widget.isMobile ? 12 : 14),

        // Hero Streak Summary Banner
        _StaggeredEntrance(
          order: 1,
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
                  builder: (context, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: Container(
                    width: widget.isMobile ? 42 : 46,
                    height: widget.isMobile ? 42 : 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          accent.withValues(alpha: 0.42),
                          accent.withValues(alpha: 0.10),
                        ],
                      ),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.80),
                        width: 1.4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: accent.withValues(
                            alpha: 0.20 + (_selectedDay * 0.025),
                          ),
                          blurRadius: 18,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.local_fire_department_rounded,
                      color: _selectedDay >= 8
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
                            '$_selectedDay-Day Study Streak',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: widget.isMobile ? 14.5 : 16,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                          _AccentBadgePill(
                            text: '+$bonusPct% Step XP',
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

        // Interactive 10-Day Milestone Strip (2 clean rows of 5 on every viewport)
        _StaggeredEntrance(
          order: 2,
          child: Column(
            children: [
              _buildDayRow(startDay: 1, endDay: 5, accent: accent),
              SizedBox(height: widget.isMobile ? 6 : 8),
              _buildDayRow(startDay: 6, endDay: 10, accent: accent),
            ],
          ),
        ),
        SizedBox(height: widget.isMobile ? 10 : 12),

        // Live Step XP Calculation Breakdown
        _StaggeredEntrance(
          order: 3,
          child: _ObsidianSubPanel(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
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
                        return Text(
                          '10 base + $_selectedDay = +$animatedXp XP',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: accent,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _AnimatedProgressTrack(
                  targetValue: _selectedDay / 10.0,
                  color: accent,
                  secondaryColor: const Color(0xFFF87171),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDayRow({
    required int startDay,
    required int endDay,
    required Color accent,
  }) {
    final int count = endDay - startDay + 1;
    return Row(
      children: List.generate(count, (idx) {
        final int day = startDay + idx;
        final bool isSelected = day == _selectedDay;
        final bool isActive = day <= _selectedDay;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: idx == count - 1 ? 0 : (widget.isMobile ? 5 : 7),
            ),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                key: ValueKey<String>('streak_day_$day'),
                onTap: () => _selectDay(day),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.isMobile ? 2 : 6,
                    vertical: widget.isMobile ? 7 : 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? accent.withValues(alpha: 0.24)
                        : (isActive
                              ? accent.withValues(alpha: 0.11)
                              : Colors.white.withValues(alpha: 0.03)),
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: isSelected
                          ? accent
                          : (isActive
                                ? accent.withValues(alpha: 0.35)
                                : Colors.white.withValues(alpha: 0.08)),
                      width: isSelected ? 1.4 : 1.0,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: accent.withValues(alpha: 0.30),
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
                        color: isSelected
                            ? const Color(0xFFFCA5A5)
                            : (isActive
                                  ? accent
                                  : Colors.white.withValues(alpha: 0.22)),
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
                                      ? accent.withValues(alpha: 0.9)
                                      : const Color(0xFF64748B)),
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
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
  final VoidCallback? onInteraction;

  const _QuizFeedbackMockup({
    required this.accentColor,
    required this.isMobile,
    required this.isTablet,
    required this.isLargeDesktop,
    this.onInteraction,
  });

  @override
  State<_QuizFeedbackMockup> createState() => _QuizFeedbackMockupState();
}

class _QuizFeedbackMockupState extends State<_QuizFeedbackMockup> {
  // Option B (index 1) is the correct answer; default selected so the +70 XP reward shines immediately.
  int _selectedOption = 1;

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
  ];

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

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StaggeredEntrance(
          order: 0,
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
        SizedBox(height: widget.isMobile ? 11 : 13),

        // Interactive Question & Options Card
        _StaggeredEntrance(
          order: 1,
          child: _ObsidianSubPanel(
            borderColor: widget.accentColor.withValues(alpha: 0.34),
            glowColor: widget.accentColor,
            padding: EdgeInsets.all(widget.isMobile ? 12 : 13),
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
                const SizedBox(height: 7),
                Text(
                  "According to Einstein's equivalence principle in general relativity, why does a beam of light bend when passing near a massive star?",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: widget.isMobile ? 12.2 : 12.8,
                    fontWeight: FontWeight.w700,
                    height: 1.32,
                  ),
                ),
                const SizedBox(height: 9),
                for (int i = 0; i < _options.length; i++) ...[
                  if (i > 0) const SizedBox(height: 6),
                  _QuizOptionRow(
                    optionKey: ValueKey<String>('quiz_option_${_options[i].label}'),
                    label: _options[i].label,
                    text: _options[i].text,
                    isSelected: _selectedOption == i,
                    isCorrectOption: _options[i].isCorrect,
                    onTap: () => _selectOption(i),
                  ),
                ],
              ],
            ),
          ),
        ),
        SizedBox(height: widget.isMobile ? 9 : 11),

        // Instant Rationale Callout
        _StaggeredEntrance(
          order: 2,
          child: _ObsidianSubPanel(
            borderColor: statusColor.withValues(alpha: 0.38),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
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
                        fontSize: 11,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: widget.isMobile ? 9 : 11),

        // Exact XP Breakdown Chips
        _StaggeredEntrance(
          order: 3,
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
      ],
    );
  }
}

class _QuizOptionRow extends StatelessWidget {
  final Key optionKey;
  final String label;
  final String text;
  final bool isSelected;
  final bool isCorrectOption;
  final VoidCallback onTap;

  const _QuizOptionRow({
    required this.optionKey,
    required this.label,
    required this.text,
    required this.isSelected,
    required this.isCorrectOption,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color activeColor = isCorrectOption
        ? AppColors.emerald
        : AppColors.accentRose;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        key: optionKey,
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7.5),
          decoration: BoxDecoration(
            color: isSelected
                ? activeColor.withValues(alpha: 0.14)
                : Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected
                  ? activeColor.withValues(alpha: 0.78)
                  : Colors.white.withValues(alpha: 0.08),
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
  final VoidCallback? onInteraction;

  const _MasteryLadderMockup({
    required this.accentColor,
    required this.isMobile,
    required this.isTablet,
    required this.isLargeDesktop,
    this.onInteraction,
  });

  @override
  State<_MasteryLadderMockup> createState() => _MasteryLadderMockupState();
}

class _MasteryLadderMockupState extends State<_MasteryLadderMockup> {
  // Default: Level 6 (Concept Master, index 5)
  int _selectedIndex = 5;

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

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StaggeredEntrance(
          order: 0,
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
          child: _ObsidianSubPanel(
            borderColor: widget.accentColor.withValues(alpha: 0.44),
            glowColor: widget.accentColor,
            padding: EdgeInsets.all(widget.isMobile ? 11 : 13),
            child: Row(
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: ringProgress),
                  duration: const Duration(milliseconds: 520),
                  curve: Curves.easeOutCubic,
                  builder: (context, animatedPct, _) {
                    final double ringSize = widget.isMobile ? 48 : 54;
                    return SizedBox(
                      width: ringSize,
                      height: ringSize,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          GradientCircularProgress(
                            progress: animatedPct,
                            size: ringSize,
                            strokeWidth: 4.5,
                            trackColor: Colors.white.withValues(alpha: 0.10),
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

        // Interactive 10-Level Ascending Ladder Chart (All 10 Levels Visible)
        _StaggeredEntrance(
          order: 2,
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
                    Flexible(
                      child: Text(
                        'ALL 10 LEVELS · 0 → 1,000 XP',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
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
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 620),
                    curve: Curves.easeOutCubic,
                    builder: (context, reveal, _) {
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

                          // Interactive Ladder Canvas + 10 Rungs
                          Expanded(
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: IgnorePointer(
                                    child: CustomPaint(
                                      painter: _MasteryLadderChartPainter(
                                        levels: levels,
                                        selectedIndex: _selectedIndex,
                                        revealProgress: reveal,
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
                                    final bool isUnlocked = i < _selectedIndex;
                                    final double normH =
                                        _normalizedRungHeight(xpReq) * reveal;
                                    final double barHeight =
                                        (plotHeight * normH).clamp(
                                          6.0,
                                          plotHeight,
                                        );

                                    return Expanded(
                                      child: MouseRegion(
                                        cursor: SystemMouseCursors.click,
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
                                                  child: isSelected
                                                      ? FittedBox(
                                                          fit: BoxFit.scaleDown,
                                                          child: Padding(
                                                            padding:
                                                                const EdgeInsets.only(
                                                                  bottom: 4,
                                                                ),
                                                            child: Text(
                                                              xpReq >= 1000
                                                                  ? '1K'
                                                                  : '$xpReq',
                                                              style: TextStyle(
                                                                color: widget
                                                                    .accentColor,
                                                                fontSize: 9.5,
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
                                                                padding:
                                                                    EdgeInsets.only(
                                                                      bottom: 4,
                                                                    ),
                                                                child: Icon(
                                                                  Icons
                                                                      .workspace_premium_rounded,
                                                                  color: AppColors
                                                                      .accentAmber,
                                                                  size: 12,
                                                                ),
                                                              )
                                                            : const SizedBox.shrink()),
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
                                                    child: AnimatedContainer(
                                                      duration: const Duration(
                                                        milliseconds: 220,
                                                      ),
                                                      curve:
                                                          Curves.easeOutCubic,
                                                      height: barHeight,
                                                      decoration: BoxDecoration(
                                                        color: isSelected
                                                            ? widget.accentColor
                                                            : (isUnlocked
                                                                  ? widget
                                                                        .accentColor
                                                                        .withValues(
                                                                          alpha:
                                                                              0.40,
                                                                        )
                                                                  : Colors.white
                                                                        .withValues(
                                                                          alpha:
                                                                              0.08,
                                                                        )),
                                                        borderRadius:
                                                            const BorderRadius.vertical(
                                                              top:
                                                                  Radius.circular(
                                                                    5,
                                                                  ),
                                                              bottom:
                                                                  Radius.circular(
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
                                                                            alpha:
                                                                                0.60,
                                                                          )
                                                                    : Colors
                                                                          .white
                                                                          .withValues(
                                                                            alpha:
                                                                                0.10,
                                                                          )),
                                                          width: isSelected
                                                              ? 1.2
                                                              : 0.8,
                                                        ),
                                                        boxShadow: isSelected
                                                            ? [
                                                                BoxShadow(
                                                                  color: widget
                                                                      .accentColor
                                                                      .withValues(
                                                                        alpha:
                                                                            0.45,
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

                                              // Bottom Level Tick (L1..L10)
                                              SizedBox(
                                                height: bottomSpace,
                                                child: Center(
                                                  child: FittedBox(
                                                    fit: BoxFit.scaleDown,
                                                    child: Text(
                                                      'L$levelNum',
                                                      style: TextStyle(
                                                        color: isSelected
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
                                                        fontWeight: isSelected
                                                            ? FontWeight.w900
                                                            : FontWeight.w700,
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
  }
}

/// Paints the horizontal reference gridlines, stepped ascending ladder curve,
/// and glowing milestone nodes aligned to the 10 interactive level rungs.
class _MasteryLadderChartPainter extends CustomPainter {
  final List<Map<String, Object>> levels;
  final int selectedIndex;
  final double revealProgress;
  final Color accentColor;
  final double topSpace;
  final double bottomSpace;

  const _MasteryLadderChartPainter({
    required this.levels,
    required this.selectedIndex,
    required this.revealProgress,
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
      final double normH =
          _MasteryLadderMockupState._normalizedRungHeight(xp) * revealProgress;
      final double barH = (plotHeight * normH).clamp(6.0, plotHeight);
      final double x = (i + 0.5) * colWidth;
      final double y = bottomY - barH;
      return Offset(x, y);
    });

    // 2. Stepped ascending path for remaining (upcoming) levels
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
    canvas.drawPath(
      futurePath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // 3. Glowing emerald stepped ascending path up to selectedIndex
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
    canvas.drawPath(
      activePath,
      Paint()
        ..color = accentColor.withValues(alpha: 0.90)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // 4. Node dots at top of every rung
    for (int i = 0; i < points.length; i++) {
      final bool isSelected = i == selectedIndex;
      final bool isUnlocked = i <= selectedIndex;
      if (isSelected) {
        canvas.drawCircle(
          points[i],
          6.0,
          Paint()..color = accentColor.withValues(alpha: 0.30),
        );
        canvas.drawCircle(points[i], 3.2, Paint()..color = Colors.white);
      } else {
        canvas.drawCircle(
          points[i],
          2.2,
          Paint()
            ..color = isUnlocked
                ? accentColor
                : Colors.white.withValues(alpha: 0.25),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MasteryLadderChartPainter oldDelegate) {
    return oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.revealProgress != revealProgress ||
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
  final VoidCallback? onInteraction;

  const _PrestigeTrophyVaultMockup({
    required this.accentColor,
    required this.isMobile,
    required this.isTablet,
    required this.isLargeDesktop,
    this.onInteraction,
  });

  @override
  State<_PrestigeTrophyVaultMockup> createState() =>
      _PrestigeTrophyVaultMockupState();
}

class _PrestigeTrophyVaultMockupState
    extends State<_PrestigeTrophyVaultMockup> {
  // Default to Gold Trophy (index 2)
  int _selectedTierIndex = 2;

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
          child: _MockupWindowHeader(
            accentColor: widget.accentColor,
            icon: Icons.emoji_events_rounded,
            eyebrow: '6-TIER PRESTIGE TROPHY VAULT',
            interactiveHint: 'Tap any crest to inspect unlock milestones',
            badgeText: '3 / 6 UNLOCKED',
          ),
        ),
        SizedBox(height: widget.isMobile ? 10 : 12),

        // 3x2 Interactive Trophy Pedestal Grid
        _StaggeredEntrance(
          order: 1,
          child: Column(
            children: [
              _buildTrophyRow(0, 3),
              SizedBox(height: widget.isMobile ? 6 : 8),
              _buildTrophyRow(3, 6),
            ],
          ),
        ),
        SizedBox(height: widget.isMobile ? 10 : 12),

        // Selected Trophy Spotlight Detail Panel
        _StaggeredEntrance(
          order: 2,
          child: _ObsidianSubPanel(
            borderColor: activeStyle.color.withValues(alpha: 0.45),
            glowColor: activeStyle.color,
            padding: EdgeInsets.all(widget.isMobile ? 11 : 13),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: Row(
                key: ValueKey<String>(activeTier.id),
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: widget.isMobile ? 50 : 58,
                    height: widget.isMobile ? 50 : 58,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          activeStyle.color.withValues(alpha: 0.34),
                          activeStyle.color.withValues(alpha: 0.06),
                        ],
                      ),
                      border: Border.all(
                        color: activeStyle.color.withValues(alpha: 0.65),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: activeStyle.color.withValues(alpha: 0.28),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                    child: _TrophyArtwork(
                      style: activeStyle,
                      unlocked: activeTier.sampleUnlocked,
                      size: widget.isMobile ? 34 : 40,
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
      ],
    );
  }

  Widget _buildTrophyRow(int start, int end) {
    final int count = end - start;
    return Row(
      children: List.generate(count, (idx) {
        final int tierIdx = start + idx;
        final _TrophyTierSpec tier = _tiers[tierIdx];
        final TrophyStyle style = getTrophyStyle(tier.id);
        final bool isSelected = tierIdx == _selectedTierIndex;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: idx == count - 1 ? 0 : 8),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                key: ValueKey<String>('trophy_tile_${tier.id}'),
                onTap: () => _selectTier(tierIdx),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  transform: Matrix4.translationValues(
                    0,
                    isSelected ? -2.0 : 0.0,
                    0,
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.isMobile ? 6 : 10,
                    vertical: widget.isMobile ? 8 : 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Color.alphaBlend(
                            style.color.withValues(alpha: 0.14),
                            const Color(0xFF0E101E),
                          )
                        : Colors.white.withValues(
                            alpha: tier.sampleUnlocked ? 0.045 : 0.02,
                          ),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: isSelected
                          ? style.color
                          : (tier.sampleUnlocked
                                ? style.color.withValues(alpha: 0.35)
                                : Colors.white.withValues(alpha: 0.08)),
                      width: isSelected ? 1.4 : 1.0,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: style.color.withValues(alpha: 0.26),
                              blurRadius: 12,
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          _TrophyArtwork(
                            style: style,
                            unlocked: tier.sampleUnlocked,
                            size: widget.isMobile ? 28 : 34,
                          ),
                          Positioned(
                            right: -4,
                            bottom: -2,
                            child: tier.sampleUnlocked
                                ? Container(
                                    padding: const EdgeInsets.all(2),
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
                                          ).withValues(alpha: 0.40),
                                          blurRadius: 4,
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
                                    padding: const EdgeInsets.all(2),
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
                      const SizedBox(height: 6),
                      Text(
                        tier.title.replaceAll(' Trophy', ''),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isSelected || tier.sampleUnlocked
                              ? Colors.white
                              : const Color(0xFF94A3B8),
                          fontSize: widget.isMobile ? 10.5 : 11.5,
                          fontWeight: isSelected
                              ? FontWeight.w800
                              : FontWeight.w700,
                        ),
                      ),
                    ],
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
