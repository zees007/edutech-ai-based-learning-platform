import 'package:flutter/material.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/section_badge_pill.dart';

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

/// Unified obsidian-glass credibility & coverage strip matching [HeroTopicTryBar].
class TrustMetricsStrip extends StatefulWidget {
  const TrustMetricsStrip({super.key});

  @override
  State<TrustMetricsStrip> createState() => _TrustMetricsStripState();
}

class _TrustMetricsStripState extends State<TrustMetricsStrip> {
  bool _isHovered = false;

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
      color: AppColors.fuchsia,
      icon: Icons.tune_rounded,
    ),
    _TrustMetric(
      number: '10',
      title: 'Free Sessions / Mo',
      subtitle: 'Start free • No credit card needed',
      color: AppColors.cyanLight,
      icon: Icons.auto_awesome_rounded,
    ),
  ];

  Widget _buildVerticalDivider() {
    return Container(
      width: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.02),
            Colors.white.withValues(alpha: 0.11),
            Colors.white.withValues(alpha: 0.02),
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalDivider() {
    return Container(
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.02),
            Colors.white.withValues(alpha: 0.11),
            Colors.white.withValues(alpha: 0.02),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);

    final Widget gridContent = isMobile
        ? Column(
            children: [
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _TrustMetricCell(
                        metric: _metrics[0],
                        isMobile: true,
                      ),
                    ),
                    _buildVerticalDivider(),
                    Expanded(
                      child: _TrustMetricCell(
                        metric: _metrics[1],
                        isMobile: true,
                      ),
                    ),
                  ],
                ),
              ),
              _buildHorizontalDivider(),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _TrustMetricCell(
                        metric: _metrics[2],
                        isMobile: true,
                      ),
                    ),
                    _buildVerticalDivider(),
                    Expanded(
                      child: _TrustMetricCell(
                        metric: _metrics[3],
                        isMobile: true,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          )
        : IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < _metrics.length; i++) ...[
                  if (i > 0) _buildVerticalDivider(),
                  Expanded(
                    child: _TrustMetricCell(
                      metric: _metrics[i],
                      isMobile: false,
                    ),
                  ),
                ],
              ],
            ),
          );

    return Column(
      children: [
        const SectionBadgePill(
          label: 'PLATFORM SCALE & COVERAGE',
          dotColor: AppColors.blueLight,
          glowColor: AppColors.primary,
        ),
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1020),
          child: MouseRegion(
            onEnter: (_) => setState(() => _isHovered = true),
            onExit: (_) => setState(() => _isHovered = false),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              margin: EdgeInsets.symmetric(horizontal: isMobile ? 4 : 16),
              decoration: BoxDecoration(
                color: const Color(0xEB090A14),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.primary.withValues(
                    alpha: _isHovered ? 0.50 : 0.28,
                  ),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(
                      alpha: _isHovered ? 0.20 : 0.11,
                    ),
                    blurRadius: _isHovered ? 38 : 28,
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.48),
                    blurRadius: 28,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(19),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Signature blue-to-magenta top accent hairline
                    Container(
                      height: 1.5,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            AppColors.primary.withValues(alpha: 0.55),
                            AppColors.primaryPink.withValues(alpha: 0.48),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                    gridContent,
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TrustMetricCell extends StatefulWidget {
  final _TrustMetric metric;
  final bool isMobile;

  const _TrustMetricCell({
    required this.metric,
    required this.isMobile,
  });

  @override
  State<_TrustMetricCell> createState() => _TrustMetricCellState();
}

class _TrustMetricCellState extends State<_TrustMetricCell> {
  bool _isCellHovered = false;

  @override
  Widget build(BuildContext context) {
    final metric = widget.metric;

    return MouseRegion(
      onEnter: (_) => setState(() => _isCellHovered = true),
      onExit: (_) => setState(() => _isCellHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        color: _isCellHovered
            ? metric.color.withValues(alpha: 0.045)
            : Colors.transparent,
        padding: EdgeInsets.symmetric(
          horizontal: widget.isMobile ? 16 : 22,
          vertical: widget.isMobile ? 16 : 20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: metric.color.withValues(
                      alpha: _isCellHovered ? 0.22 : 0.14,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: metric.color.withValues(
                        alpha: _isCellHovered ? 0.55 : 0.35,
                      ),
                    ),
                  ),
                  child: Icon(
                    metric.icon,
                    size: 15,
                    color: metric.color,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    metric.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFE2E8F0),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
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
                style: TextStyle(
                  fontSize: widget.isMobile ? 26 : 30,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: -0.8,
                  height: 1.1,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              metric.subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 11.5,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
