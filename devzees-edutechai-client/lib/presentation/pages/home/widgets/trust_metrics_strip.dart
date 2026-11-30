import 'package:flutter/material.dart';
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

/// Compact credibility & coverage strip replacing the standalone AboutSection.
class TrustMetricsStrip extends StatelessWidget {
  const TrustMetricsStrip({super.key});

  static const List<_TrustMetric> _metrics = [
    _TrustMetric(
      number: '250M+',
      title: 'Research Papers',
      subtitle: 'arXiv, OpenAlex & Semantic Scholar',
      color: AppColors.emerald,
      icon: Icons.menu_book_rounded,
    ),
    _TrustMetric(
      number: '5',
      title: 'Education Levels',
      subtitle: 'Middle School through Graduate',
      color: Color(0xFF00F5D4),
      icon: Icons.school_rounded,
    ),
    _TrustMetric(
      number: '3',
      title: 'Learning Modes',
      subtitle: 'Visual, Deep Dive & Bite-Sized',
      color: AppColors.blueLight,
      icon: Icons.tune_rounded,
    ),
    _TrustMetric(
      number: '10',
      title: 'Free Sessions / Mo',
      subtitle: 'Start free • No credit card needed',
      color: AppColors.purpleLight,
      icon: Icons.auto_awesome_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);

    final Widget cards = isMobile
        ? Column(
            children: [
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _TrustMetricCard(metric: _metrics[0])),
                    const SizedBox(width: 12),
                    Expanded(child: _TrustMetricCard(metric: _metrics[1])),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _TrustMetricCard(metric: _metrics[2])),
                    const SizedBox(width: 12),
                    Expanded(child: _TrustMetricCard(metric: _metrics[3])),
                  ],
                ),
              ),
            ],
          )
        : IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List.generate(_metrics.length, (i) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: i < _metrics.length - 1 ? 16 : 0,
                    ),
                    child: _TrustMetricCard(metric: _metrics[i]),
                  ),
                );
              }),
            ),
          );

    return Column(
      children: [
        const SectionBadgePill(
          label: 'PLATFORM SCALE & COVERAGE',
          dotColor: AppColors.emerald,
        ),
        const SizedBox(height: 20),
        cards,
      ],
    );
  }
}

class _TrustMetricCard extends StatelessWidget {
  final _TrustMetric metric;

  const _TrustMetricCard({required this.metric});

  @override
  Widget build(BuildContext context) {
    return Interactive3DCard(
      maxTiltAngle: 0.06,
      perspective: 0.001,
      hoverScale: 1.02,
      glareColor: metric.color,
      maxGlareOpacity: 0.14,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xE0090A14),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.09),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    metric.title,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFCBD5E1),
                    ),
                  ),
                ),
                Icon(
                  metric.icon,
                  size: 16,
                  color: metric.color.withValues(alpha: 0.85),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (bounds) => LinearGradient(
                colors: [Colors.white, metric.color],
              ).createShader(
                Rect.fromLTWH(
                  0,
                  0,
                  bounds.width > 0 ? bounds.width : 100,
                  40,
                ),
              ),
              child: Text(
                metric.number,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: -0.8,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              metric.subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 11,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
