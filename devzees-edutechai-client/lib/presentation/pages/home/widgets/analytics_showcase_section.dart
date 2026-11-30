import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/core/theme/text_styles.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/section_badge_pill.dart';
import 'package:devzees_edutechai_client/presentation/widgets/gradient_text.dart';

class _WeakConceptPreview {
  final String topic;
  final String stepTitle;
  final int scorePercent;
  final String suggestion;

  const _WeakConceptPreview({
    required this.topic,
    required this.stepTitle,
    required this.scorePercent,
    required this.suggestion,
  });
}

/// Showcases EduTech AI's built-in Performance & Weak-Concept Dashboard
/// ([LearningDashboardView]) directly on the homepage.
class AnalyticsShowcaseSection extends StatefulWidget {
  const AnalyticsShowcaseSection({super.key});

  @override
  State<AnalyticsShowcaseSection> createState() =>
      _AnalyticsShowcaseSectionState();
}

class _AnalyticsShowcaseSectionState extends State<AnalyticsShowcaseSection> {
  int _selectedFilter = 0; // 0: All Subjects, 1: STEM & CS, 2: Exam Prep
  int? _reviewedWeakIndex;

  static const List<String> _filters = [
    'All Subjects',
    'STEM & CS',
    'Exam Prep',
  ];

  static const List<List<double>> _trendSeries = [
    [0.58, 0.67, 0.72, 0.80, 0.85, 0.92, 0.96],
    [0.52, 0.64, 0.74, 0.78, 0.86, 0.91, 0.95],
    [0.62, 0.70, 0.78, 0.84, 0.88, 0.93, 0.98],
  ];

  static const List<List<String>> _kpis = [
    ['88%', '7 Days', '24 Steps', 'Lvl 6 • Concept Master'],
    ['91%', '12 Days', '36 Steps', 'Lvl 7 • Wisdom Weaver'],
    ['94%', '5 Days', '18 Steps', 'Lvl 5 • Rising Scholar'],
  ];

  static const List<_WeakConceptPreview> _weakConcepts = [
    _WeakConceptPreview(
      topic: 'Linear Algebra',
      stepTitle: 'Step 4: Eigenvector Decomposition',
      scorePercent: 58,
      suggestion:
          'Recommended: Revisit the 90s visual clip and regenerate simplified analogy.',
    ),
    _WeakConceptPreview(
      topic: 'Thermodynamics',
      stepTitle: 'Step 3: Carnot Cycle & Entropy',
      scorePercent: 67,
      suggestion:
          'Recommended: Practice 2 follow-up Socratic questions before final quiz.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);
    final kpis = _kpis[_selectedFilter];
    final points = _trendSeries[_selectedFilter];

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
            'Generic AI chats forget what you struggled with five minutes later. EduTech AI logs your quiz accuracy, study streaks, and weak concepts in a dedicated analytics dashboard.',
            textAlign: TextAlign.center,
            style: AppTextStyles.body1.copyWith(
              color: const Color(0xFF94A3B8),
              fontSize: isMobile ? 15 : 17,
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: 28),

        // Filter Pills
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: List.generate(_filters.length, (i) {
            final selected = _selectedFilter == i;
            return MouseRegion(
              cursor: SystemMouseCursors.click,
              child: InkWell(
                onTap: () => setState(() => _selectedFilter = i),
                borderRadius: BorderRadius.circular(9999),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primary.withValues(alpha: 0.22)
                        : Colors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(9999),
                    border: Border.all(
                      color: selected
                          ? AppColors.primary
                          : Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Text(
                    _filters[i],
                    style: TextStyle(
                      color: selected ? Colors.white : const Color(0xFF94A3B8),
                      fontSize: 12.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 28),

        // Interactive Dashboard Container
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isMobile ? 16 : 28),
          decoration: BoxDecoration(
            color: const Color(0xE0090A14),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.55),
                blurRadius: 40,
                offset: const Offset(0, 14),
              ),
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.10),
                blurRadius: 32,
                spreadRadius: -4,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top KPI Row
              if (isMobile)
                Column(
                  children: [
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _buildKpiTile(
                              'Quiz Accuracy',
                              kpis[0],
                              AppColors.emerald,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildKpiTile(
                              'Active Streak',
                              kpis[1],
                              AppColors.accentAmber,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _buildKpiTile(
                              'Steps Mastered',
                              kpis[2],
                              AppColors.blueLight,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildKpiTile(
                              'Mastery Rank',
                              kpis[3],
                              AppColors.purpleLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: _buildKpiTile(
                        'Quiz Accuracy',
                        kpis[0],
                        AppColors.emerald,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildKpiTile(
                        'Active Streak',
                        kpis[1],
                        AppColors.accentAmber,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildKpiTile(
                        'Steps Mastered',
                        kpis[2],
                        AppColors.blueLight,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildKpiTile(
                        'Mastery Rank',
                        kpis[3],
                        AppColors.purpleLight,
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 22),

              // Two-Column Analytics Content
              if (isMobile) ...[
                _buildAccuracyTrendCard(points),
                const SizedBox(height: 16),
                _buildWeakConceptsPanel(context),
              ] else
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 6, child: _buildAccuracyTrendCard(points)),
                      const SizedBox(width: 18),
                      Expanded(
                        flex: 5,
                        child: _buildWeakConceptsPanel(context),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildKpiTile(String label, String value, Color accent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.darkPalette.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: accent,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccuracyTrendCard(List<double> points) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.darkPalette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: const [
              Text(
                'Quiz Accuracy Curve',
                style: TextStyle(
                  color: Color(0xFFF8FAFC),
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '+34% Retention Lift',
                style: TextStyle(
                  color: Color(0xFF10B981),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Tracks comprehension step-by-step across sessions',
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

  Widget _buildWeakConceptsPanel(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.darkPalette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.radar_rounded, color: Color(0xFFF59E0B), size: 16),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Concepts Needing Reinforcement',
                  style: TextStyle(
                    color: Color(0xFFF8FAFC),
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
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
            final isReviewed = _reviewedWeakIndex == i;
            return Padding(
              padding: EdgeInsets.only(bottom: i == 0 ? 10 : 0),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.darkPalette.chipBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.accentAmber.withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${item.topic} • ${item.stepTitle}',
                            style: const TextStyle(
                              color: Color(0xFFF1F5F9),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accentRose.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${item.scorePercent}%',
                            style: const TextStyle(
                              color: AppColors.roseLight,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (isReviewed) ...[
                      const SizedBox(height: 8),
                      Text(
                        item.suggestion,
                        style: const TextStyle(
                          color: Color(0xFF00F5D4),
                          fontSize: 11.5,
                          height: 1.4,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        alignment: WrapAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _reviewedWeakIndex = isReviewed ? null : i;
                              });
                            },
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              isReviewed ? 'Hide Tip' : 'Preview Remediation',
                              style: const TextStyle(
                                color: Color(0xFF60A5FA),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.go('/auth'),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text(
                              'Review Step →',
                              style: TextStyle(
                                color: Color(0xFFFBBF24),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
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
