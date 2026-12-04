import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
import 'package:devzees_edutechai_client/presentation/widgets/staggered_spring_wave.dart';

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
class AnalyticsShowcaseSection extends StatefulWidget {
  /// Incrementing this triggers a fresh chart/ring entrance reveal the next
  /// time (or immediately if) the section is visible in the viewport.
  final int replayToken;

  const AnalyticsShowcaseSection({super.key, this.replayToken = 0});

  @override
  State<AnalyticsShowcaseSection> createState() =>
      _AnalyticsShowcaseSectionState();
}

class _AnalyticsShowcaseSectionState extends State<AnalyticsShowcaseSection>
    with SingleTickerProviderStateMixin {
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

  late final AnimationController _revealController;
  bool _hasEnteredViewport = false;
  int _revealRunCount = 0;
  ScrollPosition? _scrollPosition;
  double _screenHeight = 1000.0;

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkVisibility());
  }

  @override
  void didUpdateWidget(covariant AnalyticsShowcaseSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.replayToken != oldWidget.replayToken && _hasEnteredViewport) {
      _hasEnteredViewport = false;
      _revealController.reset();
      _scrollPosition?.removeListener(_checkVisibility);
      _scrollPosition?.addListener(_checkVisibility);
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkVisibility());
    }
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
    if (!_hasEnteredViewport) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkVisibility());
    }
  }

  void _checkVisibility() {
    if (_hasEnteredViewport || !mounted) return;
    final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.hasSize) return;
    final position = renderBox.localToGlobal(Offset.zero);
    final double sectionBottom = position.dy + renderBox.size.height;
    final bool isInViewport =
        sectionBottom > 40.0 && position.dy < _screenHeight * 0.96;
    if (isInViewport) {
      setState(() {
        _hasEnteredViewport = true;
        _revealRunCount++;
      });
      final disableAnimations =
          MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (disableAnimations) {
        _revealController.value = 1.0;
      } else {
        _revealController.forward(from: 0.0);
      }
      _scrollPosition?.removeListener(_checkVisibility);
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
    _revealController.dispose();
    super.dispose();
  }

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
              DashboardKpiCards(
                key: ValueKey<int>(_revealRunCount),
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
                _EqualHeightAnalyticsRow(
                  gap: 18.0,
                  leftFlex: 6,
                  rightFlex: 5,
                  leftChild: _buildAccuracyTrendCard(_trendPoints),
                  rightChild: _buildWeakConceptsPanel(context),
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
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
          AnimatedBuilder(
            animation: _revealController,
            builder: (context, _) {
              final double curveProgress = const Interval(
                0.08,
                0.78,
                curve: Curves.easeOutCubic,
              ).transform(_revealController.value);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRect(
                    child: SizedBox(
                      height: 130,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _AccuracyCurvePainter(
                          points,
                          progress: curveProgress,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Compact Daily Activity Heatmap row
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      const Text(
                        'Daily Study Activity:',
                        style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: List.generate(14, (i) {
                            final baseOpacity = [
                              0.2,
                              0.5,
                              0.8,
                              1.0,
                              0.3,
                              0.7,
                              0.9,
                            ][i % 7];
                            final double start = 0.25 + (i / 13) * 0.42;
                            final double end = (start + 0.24).clamp(0.0, 1.0);
                            final double t = Interval(
                              start,
                              end,
                              curve: Curves.easeOutBack,
                            ).transform(_revealController.value);
                            final double tileOpacity =
                                baseOpacity * t.clamp(0.0, 1.0);
                            final double tileScale =
                                0.35 + 0.65 * t.clamp(0.0, 1.15);

                            return Transform.scale(
                              scale: tileScale,
                              child: Container(
                                width: 11,
                                height: 11,
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF10B981,
                                  ).withValues(alpha: tileOpacity),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            );
                          }),
                      ),
                    ],
                  ),
                ],
              );
            },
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
          AnimatedBuilder(
            animation: _revealController,
            builder: (context, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: List.generate(_weakConcepts.length, (i) {
                  final item = _weakConcepts[i];
                  final double start = 0.22 + i * 0.16;
                  final double scoreT = Interval(
                    start + 0.05,
                    (start + 0.55).clamp(0.0, 1.0),
                    curve: Curves.easeOutCubic,
                  ).transform(_revealController.value);
                  final int displayScore = (item.scorePercent * scoreT).round();

                  return Padding(
                    padding: EdgeInsets.only(bottom: i == 0 ? 10 : 0),
                    child: StaggeredSpringWaveItem(
                      animation: _revealController,
                      index: i,
                      initialDelay: 220.0 / 1400.0,
                      stepOffset: 48.0 / 1400.0,
                      itemDuration: 460.0 / 1400.0,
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
                                  color: const Color(
                                    0xFFEF4444,
                                  ).withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: const Color(
                                      0xFFEF4444,
                                    ).withValues(alpha: 0.35),
                                  ),
                                ),
                                child: Text(
                                  '$displayScore%',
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
                                    color: AppColors.accentAmber.withValues(
                                      alpha: 0.10,
                                    ),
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
                      ),
                    );
                  }),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AccuracyCurvePainter extends CustomPainter {
  final List<double> points;
  final double progress;

  _AccuracyCurvePainter(this.points, {this.progress = 1.0});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2 || size.width <= 0 || size.height <= 0) return;

    const double padX = 4.0;
    const double padTop = 6.0;
    const double padBottom = 6.0;
    final double plotWidth = (size.width - padX * 2).clamp(1.0, size.width);
    final double plotHeight = (size.height - padTop - padBottom).clamp(
      1.0,
      size.height,
    );
    final double bottomY = padTop + plotHeight;

    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 1.0;
    for (int i = 0; i <= 3; i++) {
      final y = padTop + (plotHeight / 3) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final double clampedProgress = progress.clamp(0.0, 1.0);
    if (clampedProgress <= 0.0) return;

    final path = Path();
    final fillPath = Path();
    final stepX = plotWidth / (points.length - 1);

    final offsets = <Offset>[];
    for (int i = 0; i < points.length; i++) {
      final x = padX + i * stepX;
      final y = padTop + plotHeight * (1.0 - points[i].clamp(0.1, 1.0));
      offsets.add(Offset(x, y));
    }

    path.moveTo(offsets.first.dx, offsets.first.dy);
    fillPath.moveTo(offsets.first.dx, bottomY);
    fillPath.lineTo(offsets.first.dx, offsets.first.dy);

    for (int i = 1; i < offsets.length; i++) {
      final prev = offsets[i - 1];
      final curr = offsets[i];
      final midX = (prev.dx + curr.dx) / 2;
      path.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
      fillPath.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
    }

    fillPath.lineTo(offsets.last.dx, bottomY);
    fillPath.close();

    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final metric = metrics.first;
    final double drawLength = metric.length * clampedProgress;
    final Path partialPath = clampedProgress >= 1.0
        ? path
        : metric.extractPath(0, drawLength);
    final tangent = metric.getTangentForOffset(drawLength);
    final double tipX = clampedProgress >= 1.0
        ? size.width
        : (tangent?.position.dx ?? size.width * clampedProgress);

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF10B981).withValues(alpha: 0.28),
          const Color(0xFF10B981).withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, padTop, size.width, plotHeight));

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, tipX, size.height));
    canvas.drawPath(fillPath, fillPaint);
    canvas.restore();

    final linePaint = Paint()
      ..color = const Color(0xFF10B981)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(partialPath, linePaint);

    final dotPaint = Paint()..color = const Color(0xFF00F5D4);
    for (int i = 0; i < offsets.length; i++) {
      final double threshold = ((offsets[i].dx - padX) / plotWidth) * 0.90;
      final double localT =
          ((clampedProgress - threshold) / 0.10).clamp(0.0, 1.0);
      if (localT > 0.0) {
        final double radius =
            3.6 * Curves.easeOutBack.transform(localT).clamp(0.0, 1.25);
        canvas.drawCircle(offsets[i], radius, dotPaint);
      }
    }

    if (tangent != null && clampedProgress > 0.01 && clampedProgress < 0.99) {
      canvas.drawCircle(
        tangent.position,
        6.5,
        Paint()..color = const Color(0xFF00F5D4).withValues(alpha: 0.28),
      );
      canvas.drawCircle(
        tangent.position,
        3.2,
        Paint()..color = const Color(0xFF00F5D4),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AccuracyCurvePainter oldDelegate) =>
      oldDelegate.points != points || oldDelegate.progress != progress;
}

/// Equal-height two-column row measured via real layout (avoiding
/// `IntrinsicHeight` + nested `Wrap` mismatches on web fonts & text scaling).
class _EqualHeightAnalyticsRow extends MultiChildRenderObjectWidget {
  final double gap;
  final int leftFlex;
  final int rightFlex;

  _EqualHeightAnalyticsRow({
    required this.gap,
    required this.leftFlex,
    required this.rightFlex,
    required Widget leftChild,
    required Widget rightChild,
  }) : super(children: [leftChild, rightChild]);

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderEqualHeightAnalyticsRow(gap, leftFlex, rightFlex);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderEqualHeightAnalyticsRow renderObject,
  ) {
    renderObject
      ..gap = gap
      ..leftFlex = leftFlex
      ..rightFlex = rightFlex;
  }
}

class _AnalyticsRowParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderEqualHeightAnalyticsRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _AnalyticsRowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _AnalyticsRowParentData> {
  double _gap;
  int _leftFlex;
  int _rightFlex;

  _RenderEqualHeightAnalyticsRow(this._gap, this._leftFlex, this._rightFlex);

  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  set leftFlex(int value) {
    if (_leftFlex == value) return;
    _leftFlex = value;
    markNeedsLayout();
  }

  set rightFlex(int value) {
    if (_rightFlex == value) return;
    _rightFlex = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _AnalyticsRowParentData) {
      child.parentData = _AnalyticsRowParentData();
    }
  }

  (double, double) _widthsFor(double totalWidth) {
    final double available = (totalWidth - _gap).clamp(0.0, double.infinity);
    final int totalFlex = math.max(1, _leftFlex + _rightFlex);
    final double leftW = (available * (_leftFlex / totalFlex)).floorToDouble();
    final double rightW = (available - leftW).clamp(0.0, double.infinity);
    return (leftW, rightW);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final RenderBox? left = firstChild;
    final RenderBox? right = left != null ? childAfter(left) : null;
    if (left == null || right == null) return constraints.constrain(Size.zero);

    final (leftW, rightW) = _widthsFor(constraints.maxWidth);
    final double leftH = left
        .getDryLayout(BoxConstraints.tightFor(width: leftW))
        .height;
    final double rightH = right
        .getDryLayout(BoxConstraints.tightFor(width: rightW))
        .height;
    final double maxH = math.max(leftH, rightH);
    return Size(constraints.maxWidth, constraints.constrainHeight(maxH));
  }

  @override
  void performLayout() {
    final RenderBox? left = firstChild;
    final RenderBox? right = left != null ? childAfter(left) : null;
    if (left == null || right == null) {
      size = constraints.constrain(Size.zero);
      return;
    }

    final (leftW, rightW) = _widthsFor(constraints.maxWidth);
    left.layout(BoxConstraints.tightFor(width: leftW), parentUsesSize: true);
    right.layout(BoxConstraints.tightFor(width: rightW), parentUsesSize: true);

    final double maxH = math.max(left.size.height, right.size.height);
    if (left.size.height < maxH) {
      left.layout(
        BoxConstraints.tightFor(width: leftW, height: maxH),
        parentUsesSize: true,
      );
    }
    if (right.size.height < maxH) {
      right.layout(
        BoxConstraints.tightFor(width: rightW, height: maxH),
        parentUsesSize: true,
      );
    }

    (left.parentData! as _AnalyticsRowParentData).offset = Offset.zero;
    (right.parentData! as _AnalyticsRowParentData).offset = Offset(
      leftW + _gap,
      0,
    );
    size = Size(constraints.maxWidth, constraints.constrainHeight(maxH));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return defaultHitTestChildren(result, position: position);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
  }
}
