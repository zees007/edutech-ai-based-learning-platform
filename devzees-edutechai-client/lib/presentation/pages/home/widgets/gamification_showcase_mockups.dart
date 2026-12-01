import 'package:flutter/material.dart';
import 'package:devzees_edutechai_client/core/providers/gamification_provider.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';

/// Live code-rendered Flutter UI mockups for the homepage Gamified Mastery
/// showcase, replacing heavy raster PNGs with crisp, animated components.
class GamificationMockupContent extends StatelessWidget {
  final int activeIndex;
  final Color accentColor;
  final bool isCompact;

  const GamificationMockupContent({
    super.key,
    required this.activeIndex,
    required this.accentColor,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 380),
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
              begin: const Offset(0.03, 0),
              end: Offset.zero,
            ).animate(curved),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.975, end: 1.0).animate(curved),
              child: child,
            ),
          ),
        );
      },
      child: KeyedSubtree(
        key: ValueKey<String>('gamification_mockup_$activeIndex'),
        child: _buildSlide(activeIndex),
      ),
    );
  }

  Widget _buildSlide(int index) {
    switch (index) {
      case 0:
        return _StreakMultiplierMockup(
          accentColor: accentColor,
          isCompact: isCompact,
        );
      case 1:
        return _QuizFeedbackMockup(
          accentColor: accentColor,
          isCompact: isCompact,
        );
      case 2:
        return _MasteryLadderMockup(
          accentColor: accentColor,
          isCompact: isCompact,
        );
      case 3:
      default:
        return _ExportFormatsMockup(
          accentColor: accentColor,
          isCompact: isCompact,
        );
    }
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// SHARED MOCKUP PRIMITIVES
// ═════════════════════════════════════════════════════════════════════════════

class _MockupWindowHeader extends StatelessWidget {
  final Color accentColor;
  final IconData icon;
  final String eyebrow;
  final String badgeText;

  const _MockupWindowHeader({
    required this.accentColor,
    required this.icon,
    required this.eyebrow,
    required this.badgeText,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: accentColor.withValues(alpha: 0.45)),
          ),
          child: Icon(icon, color: accentColor, size: 15),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accentColor,
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withValues(alpha: 0.7),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  eyebrow,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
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
                fontSize: 11,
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

class _GlassSubPanel extends StatelessWidget {
  final Widget child;
  final Color? borderColor;
  final EdgeInsetsGeometry padding;

  const _GlassSubPanel({
    required this.child,
    this.borderColor,
    this.padding = const EdgeInsets.all(14),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: borderColor ?? Colors.white.withValues(alpha: 0.09),
        ),
      ),
      child: child,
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
      duration: const Duration(milliseconds: 700),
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
              widthFactor: value,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(9999),
                  gradient: LinearGradient(
                    colors: [color, secondaryColor ?? color.withValues(alpha: 0.75)],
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
// SLIDE 0: STREAK MULTIPLIERS (+10% DAILY STEP XP BOOST)
// ═════════════════════════════════════════════════════════════════════════════

class _StreakMultiplierMockup extends StatelessWidget {
  final Color accentColor;
  final bool isCompact;

  const _StreakMultiplierMockup({
    required this.accentColor,
    required this.isCompact,
  });

  static const List<String> _days = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MockupWindowHeader(
          accentColor: accentColor,
          icon: Icons.local_fire_department_rounded,
          eyebrow: 'DAILY HABIT ENGINE',
          badgeText: '+10% / DAY',
        ),
        SizedBox(height: isCompact ? 14 : 18),

        // Hero Streak Summary Banner
        _GlassSubPanel(
          borderColor: accentColor.withValues(alpha: 0.35),
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 12 : 16,
            vertical: isCompact ? 12 : 14,
          ),
          child: Row(
            children: [
              Container(
                width: isCompact ? 42 : 48,
                height: isCompact ? 42 : 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      accentColor.withValues(alpha: 0.38),
                      accentColor.withValues(alpha: 0.10),
                    ],
                  ),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.75),
                    width: 1.4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withValues(alpha: 0.35),
                      blurRadius: 16,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.local_fire_department_rounded,
                  color: accentColor,
                  size: isCompact ? 22 : 25,
                ),
              ),
              const SizedBox(width: 14),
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
                          '7-Day Study Streak',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isCompact ? 15 : 16.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                        ),
                        _AccentBadgePill(
                          text: '+70% Step XP',
                          color: accentColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Consecutive study days stack +10% bonus on milestone step completions (capped at 10 days).',
                      style: TextStyle(
                        color: const Color(0xFF94A3B8),
                        fontSize: isCompact ? 11.5 : 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: isCompact ? 12 : 14),

        // 7-Day Streak Strip
        Row(
          children: List.generate(_days.length, (i) {
            final bool isToday = i == _days.length - 1;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: i == _days.length - 1 ? 0 : (isCompact ? 3 : 6),
                ),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.88, end: 1.0),
                  duration: Duration(milliseconds: 280 + (i * 55)),
                  curve: Curves.easeOutBack,
                  builder: (context, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isCompact ? 2 : 4,
                      vertical: isCompact ? 8 : 10,
                    ),
                    decoration: BoxDecoration(
                      color: isToday
                          ? accentColor.withValues(alpha: 0.22)
                          : accentColor.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: isToday
                            ? accentColor
                            : accentColor.withValues(alpha: 0.35),
                        width: isToday ? 1.4 : 1.0,
                      ),
                      boxShadow: isToday
                          ? [
                              BoxShadow(
                                color: accentColor.withValues(alpha: 0.28),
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
                            _days[i],
                            style: TextStyle(
                              color: isToday
                                  ? Colors.white
                                  : const Color(0xFFCBD5E1),
                              fontSize: 10.5,
                              fontWeight:
                                  isToday ? FontWeight.w800 : FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Icon(
                          Icons.local_fire_department_rounded,
                          color: isToday
                              ? const Color(0xFFFBBF24)
                              : accentColor,
                          size: isCompact ? 15 : 18,
                        ),
                        const SizedBox(height: 3),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '+${(i + 1) * 10}%',
                            style: TextStyle(
                              color: isToday
                                  ? const Color(0xFFFDE68A)
                                  : accentColor.withValues(alpha: 0.9),
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        SizedBox(height: isCompact ? 12 : 14),

        // Live Step XP Calculation Breakdown
        _GlassSubPanel(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Step Reward (Day 7 / 10)',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Color(0xFFCBD5E1),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      '10 base + 7 = +17 XP',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: accentColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _AnimatedProgressTrack(
                targetValue: 0.70,
                color: accentColor,
                secondaryColor: const Color(0xFFFBBF24),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// SLIDE 1: INSTANT QUIZ FEEDBACK (+10 XP ACCURACY BONUS)
// ═════════════════════════════════════════════════════════════════════════════

class _QuizFeedbackMockup extends StatelessWidget {
  final Color accentColor;
  final bool isCompact;

  const _QuizFeedbackMockup({
    required this.accentColor,
    required this.isCompact,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MockupWindowHeader(
          accentColor: accentColor,
          icon: Icons.bolt_rounded,
          eyebrow: 'STEP QUIZ · 3 / 3 CORRECT',
          badgeText: '+70 XP EARNED',
        ),
        SizedBox(height: isCompact ? 12 : 15),

        // Question & Answer Card
        _GlassSubPanel(
          borderColor: accentColor.withValues(alpha: 0.30),
          padding: EdgeInsets.all(isCompact ? 12 : 14),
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
                        color: accentColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const _AccentBadgePill(
                    text: '100% Accuracy',
                    color: AppColors.emerald,
                    icon: Icons.verified_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Why does gradient clipping prevent exploding gradients during training?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isCompact ? 12.5 : 13.5,
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 10),
              _QuizOptionRow(
                label: 'A',
                text: 'Freezes early network layers after each epoch',
                isCorrect: false,
              ),
              const SizedBox(height: 6),
              _QuizOptionRow(
                label: 'B',
                text: 'Caps gradient norm before applying weight updates',
                isCorrect: true,
              ),
            ],
          ),
        ),
        SizedBox(height: isCompact ? 10 : 12),

        // Instant Rationale Callout
        _GlassSubPanel(
          borderColor: AppColors.emerald.withValues(alpha: 0.35),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.lightbulb_rounded,
                color: AppColors.emerald,
                size: 16,
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'Analysis: Rescaling the gradient vector when ||g|| exceeds the threshold keeps updates bounded and stable.',
                  style: TextStyle(
                    color: Color(0xFFCBD5E1),
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: isCompact ? 10 : 12),

        // Exact XP Breakdown Chips (3 * 20 + 10 bonus = 70 XP)
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _XpBreakdownChip(
              label: '3 × 20 Base XP',
              value: '+60 XP',
              color: accentColor,
            ),
            const _XpBreakdownChip(
              label: '3/3 Accuracy Bonus',
              value: '+10 XP',
              color: AppColors.accentAmber,
            ),
            const _XpBreakdownChip(
              label: 'Total Quiz Reward',
              value: '70 XP',
              color: AppColors.emerald,
              isHighlighted: true,
            ),
          ],
        ),
      ],
    );
  }
}

class _QuizOptionRow extends StatelessWidget {
  final String label;
  final String text;
  final bool isCorrect;

  const _QuizOptionRow({
    required this.label,
    required this.text,
    required this.isCorrect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isCorrect
            ? AppColors.emerald.withValues(alpha: 0.14)
            : Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isCorrect
              ? AppColors.emerald.withValues(alpha: 0.70)
              : Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCorrect
                  ? AppColors.emerald
                  : Colors.white.withValues(alpha: 0.08),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: isCorrect ? const Color(0xFF06281E) : Colors.white70,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: isCorrect ? Colors.white : const Color(0xFF94A3B8),
                fontSize: 11.5,
                fontWeight: isCorrect ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
          if (isCorrect)
            const Icon(
              Icons.check_circle_rounded,
              color: AppColors.emerald,
              size: 16,
            ),
        ],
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isHighlighted ? 0.18 : 0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: color.withValues(alpha: isHighlighted ? 0.70 : 0.30),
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
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// SLIDE 2: 10-LEVEL MASTERY LADDER (SYNCED WITH GamificationUtils.levels)
// ═════════════════════════════════════════════════════════════════════════════

class _MasteryLadderMockup extends StatelessWidget {
  final Color accentColor;
  final bool isCompact;

  const _MasteryLadderMockup({
    required this.accentColor,
    required this.isCompact,
  });

  // Representative progression milestones pulled straight from GamificationUtils.levels
  static const List<int> _milestoneLevelNumbers = [1, 4, 6, 8, 10];
  static const int _sampleTotalXp = 580; // Level 6 (Concept Master: 520..670)

  @override
  Widget build(BuildContext context) {
    final levelData = GamificationUtils.calculateLevelData(_sampleTotalXp);
    final int currentLevel = levelData['level'] as int;
    final String currentTitle = levelData['title'] as String;
    final int nextXp = levelData['xp_for_next_level'] as int;
    final double progress = levelData['progress'] as double;
    final String nextTitle = GamificationUtils.getLevelTitle(currentLevel + 1);

    final milestoneLevels = GamificationUtils.levels
        .where((lvl) => _milestoneLevelNumbers.contains(lvl['level'] as int))
        .toList()
        .reversed
        .toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MockupWindowHeader(
          accentColor: accentColor,
          icon: Icons.military_tech_rounded,
          eyebrow: '10-LEVEL PROGRESSION SYSTEM',
          badgeText: 'LVL $currentLevel / 10',
        ),
        SizedBox(height: isCompact ? 12 : 14),

        // Active Level Progress Card
        _GlassSubPanel(
          borderColor: accentColor.withValues(alpha: 0.40),
          padding: EdgeInsets.all(isCompact ? 12 : 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [accentColor, AppColors.primaryViolet],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: accentColor.withValues(alpha: 0.40),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    child: Text(
                      '$currentLevel',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${nextXp - _sampleTotalXp} XP to $nextTitle',
                          style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '$_sampleTotalXp / $nextXp XP',
                    style: TextStyle(
                      color: accentColor,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _AnimatedProgressTrack(
                targetValue: progress,
                color: accentColor,
                secondaryColor: AppColors.accentBlue,
              ),
            ],
          ),
        ),
        SizedBox(height: isCompact ? 10 : 12),

        // Ladder Tiers
        Column(
          children: List.generate(milestoneLevels.length, (i) {
            final lvl = milestoneLevels[i];
            final int num = lvl['level'] as int;
            final String title = lvl['title'] as String;
            final int req = lvl['xp_required'] as int;
            final bool isCurrent = num == currentLevel;
            final bool isUnlocked = num < currentLevel;

            return Padding(
              padding: EdgeInsets.only(
                bottom: i == milestoneLevels.length - 1 ? 0 : 6,
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7.5,
                ),
                decoration: BoxDecoration(
                  color: isCurrent
                      ? accentColor.withValues(alpha: 0.16)
                      : Colors.white.withValues(alpha: isUnlocked ? 0.04 : 0.02),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isCurrent
                        ? accentColor.withValues(alpha: 0.80)
                        : Colors.white.withValues(alpha: 0.07),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      num == 10
                          ? Icons.workspace_premium_rounded
                          : (isCurrent
                              ? Icons.bolt_rounded
                              : (isUnlocked
                                  ? Icons.check_circle_rounded
                                  : Icons.lock_outline_rounded)),
                      color: isCurrent
                          ? accentColor
                          : (isUnlocked
                              ? AppColors.emerald
                              : (num == 10
                                  ? AppColors.accentAmber
                                  : Colors.white38)),
                      size: 15,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Level $num · $title',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isCurrent || isUnlocked
                              ? Colors.white
                              : const Color(0xFF94A3B8),
                          fontSize: 12,
                          fontWeight:
                              isCurrent ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '$req XP',
                      style: TextStyle(
                        color: isCurrent
                            ? accentColor
                            : const Color(0xFF94A3B8),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// SLIDE 3: PDF, INTERACTIVE HTML & MARKDOWN EXPORT
// ═════════════════════════════════════════════════════════════════════════════

class _ExportFormatsMockup extends StatelessWidget {
  final Color accentColor;
  final bool isCompact;

  const _ExportFormatsMockup({
    required this.accentColor,
    required this.isCompact,
  });

  static const List<String> _includedItems = [
    'LaTeX Math',
    'Mermaid Diagrams',
    'Videos & Papers',
    'Quiz Rationales',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MockupWindowHeader(
          accentColor: accentColor,
          icon: Icons.download_for_offline_rounded,
          eyebrow: 'PORTABLE SESSION EXPORTS',
          badgeText: 'ZERO LOCK-IN',
        ),
        SizedBox(height: isCompact ? 14 : 18),

        // 3 Export Format Cards
        Row(
          children: [
            Expanded(
              child: _ExportFormatTile(
                extensionLabel: '.MD',
                title: 'Markdown',
                subtitle: 'Obsidian & Notion ready',
                icon: Icons.description_rounded,
                color: AppColors.purpleLight,
                isCompact: isCompact,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ExportFormatTile(
                extensionLabel: '.HTML',
                title: 'Interactive HTML',
                subtitle: 'Standalone web bundle',
                icon: Icons.code_rounded,
                color: AppColors.blueLight,
                isCompact: isCompact,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ExportFormatTile(
                extensionLabel: '.PDF',
                title: 'Styled PDF',
                subtitle: 'Print-ready study guide',
                icon: Icons.picture_as_pdf_rounded,
                color: accentColor,
                isCompact: isCompact,
              ),
            ),
          ],
        ),
        SizedBox(height: isCompact ? 12 : 14),

        // Included Artifacts Strip
        _GlassSubPanel(
          padding: EdgeInsets.all(isCompact ? 11 : 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'INCLUDED IN EVERY EXPORT',
                style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: _includedItems.map((item) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: accentColor.withValues(alpha: 0.28),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_rounded,
                          color: accentColor,
                          size: 13,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            item,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFE2E8F0),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        SizedBox(height: isCompact ? 12 : 14),

        // Export Confirmation Footer Bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                accentColor.withValues(alpha: 0.18),
                AppColors.accentCyan.withValues(alpha: 0.10),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: accentColor.withValues(alpha: 0.45)),
          ),
          child: Row(
            children: [
              Icon(Icons.check_circle_rounded, color: accentColor, size: 17),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Full roadmap, tutor explanations & formulas saved cleanly',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '1-Click',
                style: TextStyle(
                  color: accentColor,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ExportFormatTile extends StatelessWidget {
  final String extensionLabel;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool isCompact;

  const _ExportFormatTile({
    required this.extensionLabel,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.isCompact,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 8 : 12,
        vertical: isCompact ? 12 : 14,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withValues(alpha: 0.50)),
            ),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(height: 9),
          Text(
            extensionLabel,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 10.5,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}
