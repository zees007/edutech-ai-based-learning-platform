import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/core/theme/text_styles.dart';
import 'package:devzees_edutechai_client/data/models/dashboard/dashboard_response.dart';
import 'package:devzees_edutechai_client/presentation/pages/dashboard/widgets/dashboard_kpi_cards.dart';
import 'package:devzees_edutechai_client/presentation/pages/dashboard/widgets/learner_standing_hud.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/section_badge_pill.dart';
import 'package:devzees_edutechai_client/presentation/widgets/gradient_text.dart';

class _WeakConceptPreview {
  final String topic;
  final String stepTitle;
  final int scorePercent;

  const _WeakConceptPreview({
    required this.topic,
    required this.stepTitle,
    required this.scorePercent,
  });
}

/// Showcases EduTech AI's built-in Performance & Weak-Concept Dashboard
/// directly on the homepage using the real [LearnerStandingHud] and
/// [DashboardKpiCards] components.
class AnalyticsShowcaseSection extends StatelessWidget {
  const AnalyticsShowcaseSection({super.key});

  static const List<double> _trendPoints = [
    0.58,
    0.67,
    0.72,
    0.80,
    0.85,
    0.92,
    0.96,
  ];

  static const LearnerStanding _previewStanding = LearnerStanding(
    totalXp: 1450,
    highestTrophyId: 'gold',
    highestTrophyTitle: 'Gold Trophy',
    nextTrophyId: 'platinum',
    nextTrophyTitle: 'Platinum Trophy',
    trophyProgressFraction: 0.67,
    currentStreak: 7,
    longestStreak: 14,
    achievements: [
      AchievementItem(
        id: 'bronze',
        title: 'Bronze Trophy',
        description: 'Complete your first learning journey',
        unlocked: true,
        icon: 'bronze',
      ),
      AchievementItem(
        id: 'silver',
        title: 'Silver Trophy',
        description: 'Master 10 milestone checkpoints',
        unlocked: true,
        icon: 'silver',
      ),
      AchievementItem(
        id: 'gold',
        title: 'Gold Trophy',
        description: 'Maintain a 7-day learning streak',
        unlocked: true,
        icon: 'gold',
      ),
      AchievementItem(
        id: 'platinum',
        title: 'Platinum Trophy',
        description: 'Complete 6 learning topics with 85%+ quiz accuracy',
        unlocked: true,
        icon: 'platinum',
      ),
      AchievementItem(
        id: 'sapphire',
        title: 'Sapphire Trophy',
        description: 'Earn 2,500 lifetime XP',
        unlocked: false,
        icon: 'sapphire',
      ),
      AchievementItem(
        id: 'diamond',
        title: 'Diamond Trophy',
        description: 'Achieve mastery across 15 topics',
        unlocked: false,
        icon: 'diamond',
      ),
    ],
  );

  static const DashboardSummary _previewSummary = DashboardSummary(
    totalSessions: 8,
    completedSessions: 6,
    completionRate: 75.0,
    totalStepsMastered: 24,
    totalStudyMinutes: 260,
    averageQuizScoreOverall: 88.0,
    totalXp: 1450,
    currentStreak: 7,
    longestStreak: 14,
  );

  static const List<_WeakConceptPreview> _weakConcepts = [
    _WeakConceptPreview(
      topic: 'Linear Algebra',
      stepTitle: 'Step 4: Eigenvector Decomposition',
      scorePercent: 33,
    ),
    _WeakConceptPreview(
      topic: 'Thermodynamics',
      stepTitle: 'Step 3: Carnot Cycle & Entropy',
      scorePercent: 0,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);
    final bool isTablet = Responsive.isTablet(context);
    final bool isDesktop = Responsive.isDesktop(context);

    return Column(
      children: [
        // Badge
        const SectionBadgePill(
          label: 'PERFORMANCE & WEAK-SPOT ANALYTICS',
          dotColor: AppColors.emerald,
        ),
        const SizedBox(height: 18),
        GradientText(
          'Track Every Quiz & Spot Weak Concepts Automatically',
          style: (isMobile ? AppTextStyles.h3 : AppTextStyles.h2).copyWith(
            fontWeight: FontWeight.w900,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Text(
            'Generic AI chats forget what you struggled with five minutes later. EduTech AI logs your quiz accuracy, study streaks, trophies, XP rewards, and weak concepts in one unified dashboard.',
            textAlign: TextAlign.center,
            style: AppTextStyles.body1.copyWith(
              color: const Color(0xFF94A3B8),
              fontSize: isMobile ? 15 : 17,
              height: 1.6,
            ),
          ),
        ),
        SizedBox(height: isMobile ? 24 : 30),

        // Unified Dashboard Showcase Container
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isMobile ? 14 : (isTablet ? 20 : 24)),
          decoration: BoxDecoration(
            color: Color.alphaBlend(
              AppColors.emerald.withValues(alpha: 0.025),
              const Color(0xE6090A14),
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppColors.emerald.withValues(alpha: 0.42),
              width: 1.35,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.52),
                blurRadius: 36,
                offset: const Offset(0, 14),
              ),
              BoxShadow(
                color: AppColors.emerald.withValues(alpha: 0.12),
                blurRadius: 30,
                spreadRadius: -4,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Real Learner Standing HUD (Trophy Crest, Trophies Unlocked, Total XP Rewards, Streak)
              const LearnerStandingHud(
                isTopBar: false,
                useGlassCard: false,
                standingOverride: AsyncValue.data(_previewStanding),
              ),
              const SizedBox(height: 18),

              // 2. Real Concentric Activity Donut & 4 Interactive KPI Cards
              const DashboardKpiCards(
                summary: _previewSummary,
                journeysLabel: 'Learning Topics Completed',
              ),
              const SizedBox(height: 18),

              // 3. Analytics Content: Stacked on Mobile & Tablet, Two-Column on Desktop
              if (!isDesktop) ...[
                _buildAccuracyTrendCard(_trendPoints),
                const SizedBox(height: 16),
                _buildWeakConceptsPanel(context),
              ] else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final double available =
                        (constraints.maxWidth - 18.0).clamp(0.0, double.infinity);
                    final double leftWidth =
                        (available * (6 / 11)).floorToDouble();
                    final double rightWidth =
                        (available - leftWidth).floorToDouble();

                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: leftWidth,
                            child: _buildAccuracyTrendCard(_trendPoints),
                          ),
                          const SizedBox(width: 18),
                          SizedBox(
                            width: rightWidth,
                            child: _buildWeakConceptsPanel(context),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAccuracyTrendCard(List<double> points) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.darkPalette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.emerald.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Quiz Comprehension & Accuracy Curve',
                style: TextStyle(
                  color: Color(0xFFF8FAFC),
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  _buildQuizStatPill(
                    label: 'Quizzes',
                    value: '12',
                    color: AppColors.purpleLight,
                  ),
                  _buildQuizStatPill(
                    label: 'Questions',
                    value: '36',
                    color: AppColors.blueLight,
                  ),
                  _buildQuizStatPill(
                    label: 'Perfect (3/3)',
                    value: '8',
                    color: AppColors.emerald,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Performance progression across milestone quizzes',
            style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11.5),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 130,
            width: double.infinity,
            child: CustomPaint(painter: _AccuracyCurvePainter(points)),
          ),
          const SizedBox(height: 14),
          // Compact Daily Activity Heatmap row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Daily Study Activity:',
                style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: List.generate(14, (i) {
                    final opacity = [0.2, 0.5, 0.8, 1.0, 0.3, 0.7, 0.9][i % 7];
                    return Container(
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        color: const Color(
                          0xFF10B981,
                        ).withValues(alpha: opacity),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuizStatPill({
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: color.withValues(alpha: 0.30)),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildWeakConceptsPanel(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.darkPalette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.accentAmber.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColors.accentAmber.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.lightbulb_outline_rounded,
                  color: AppColors.accentAmber,
                  size: 17,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Concepts to Review',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Color(0xFFF8FAFC),
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(9999),
                  border: Border.all(
                    color: const Color(0xFFEF4444).withValues(alpha: 0.32),
                  ),
                ),
                child: Text(
                  '${_weakConcepts.length} to review',
                  style: const TextStyle(
                    color: Color(0xFFEF4444),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Jump straight back to steps where quiz scores dipped',
            style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11.5),
          ),
          const SizedBox(height: 14),
          ...List.generate(_weakConcepts.length, (i) {
            final item = _weakConcepts[i];
            return Padding(
              padding: EdgeInsets.only(bottom: i == 0 ? 10 : 0),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.darkPalette.chipBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(
                            0xFFEF4444,
                          ).withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text(
                        '${item.scorePercent}%',
                        style: const TextStyle(
                          color: Color(0xFFEF4444),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.topic,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.accentCyan,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.stepTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFF1F5F9),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => context.go('/auth'),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accentAmber.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.accentAmber.withValues(
                              alpha: 0.40,
                            ),
                          ),
                        ),
                        child: const Text(
                          'Review →',
                          style: TextStyle(
                            color: AppColors.accentAmber,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _AccuracyCurvePainter extends CustomPainter {
  final List<double> points;

  _AccuracyCurvePainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 1.0;
    for (int i = 0; i <= 3; i++) {
      final y = (size.height / 3) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final path = Path();
    final fillPath = Path();
    final stepX = size.width / (points.length - 1);

    final offsets = <Offset>[];
    for (int i = 0; i < points.length; i++) {
      final x = i * stepX;
      final y = size.height * (1.0 - points[i].clamp(0.1, 1.0));
      offsets.add(Offset(x, y));
    }

    path.moveTo(offsets.first.dx, offsets.first.dy);
    fillPath.moveTo(offsets.first.dx, size.height);
    fillPath.lineTo(offsets.first.dx, offsets.first.dy);

    for (int i = 1; i < offsets.length; i++) {
      final prev = offsets[i - 1];
      final curr = offsets[i];
      final midX = (prev.dx + curr.dx) / 2;
      path.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
      fillPath.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
    }

    fillPath.lineTo(offsets.last.dx, size.height);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF10B981).withValues(alpha: 0.28),
          const Color(0xFF10B981).withValues(alpha: 0.0),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = const Color(0xFF10B981)
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, linePaint);

    final dotPaint = Paint()..color = const Color(0xFF00F5D4);
    for (final pt in offsets) {
      canvas.drawCircle(pt, 3.6, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AccuracyCurvePainter oldDelegate) =>
      oldDelegate.points != points;
}
