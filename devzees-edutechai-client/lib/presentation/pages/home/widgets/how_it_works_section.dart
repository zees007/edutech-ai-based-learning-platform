import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/core/theme/text_styles.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/section_badge_pill.dart';
import 'package:devzees_edutechai_client/presentation/widgets/dock_tide_row.dart';
import 'package:devzees_edutechai_client/presentation/widgets/gradient_text.dart';
import 'package:devzees_edutechai_client/presentation/widgets/interactive_3d_card.dart';
import 'package:devzees_edutechai_client/presentation/widgets/staggered_spring_wave.dart';

class _StepInfo {
  final String number;
  final String eyebrow;
  final String title;
  final String description;
  final List<String> highlights;
  final IconData icon;
  final Color color;

  const _StepInfo({
    required this.number,
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.highlights,
    required this.icon,
    required this.color,
  });
}

/// Buyer-focused 3-step explanation of EduTech AI's multi-agent learning workflow,
/// replacing dense internal architecture diagrams and microservice cards.
class HowItWorksSection extends StatefulWidget {
  const HowItWorksSection({super.key});

  @override
  State<HowItWorksSection> createState() => _HowItWorksSectionState();
}

class _HowItWorksSectionState extends State<HowItWorksSection> {
  double? _cursorNormalizedX;
  int? _hoveredStepIndex;

  double _tideFactorForIndex(int index) {
    if (_cursorNormalizedX == null && _hoveredStepIndex == null) return 0.0;
    final double cursorCardPos = _cursorNormalizedX != null
        ? (_cursorNormalizedX! * _steps.length) - 0.5
        : _hoveredStepIndex!.toDouble();
    final double distance = (index - cursorCardPos).abs();
    return math.exp(-(distance * distance) / 1.15);
  }

  static const List<_StepInfo> _steps = [
    _StepInfo(
      number: '01',
      eyebrow: 'PERSONALIZED PLAN',
      title: 'Map Any Topic Into Clear Milestones',
      description:
          'Enter what you want to learn and pick your mode and grade level. Our planner detects missing prerequisites and builds a 4–10 step study roadmap.',
      highlights: ['Auto Prerequisite Warmup', '4–10 Progressive Milestones'],
      icon: Icons.alt_route_rounded,
      color: AppColors.blueLight,
    ),
    _StepInfo(
      number: '02',
      eyebrow: 'MULTI-MODAL GUIDANCE',
      title: 'Learn Actively—Zero Scrubbing',
      description:
          'Explore guided analogies and visual diagrams alongside YouTube clips cued to the exact explanation second and open-access arXiv/OpenAlex papers.',
      highlights: ['Guided Tutor & Diagrams', 'Timestamped Video & Papers'],
      icon: Icons.psychology_rounded,
      color: AppColors.emerald,
    ),
    _StepInfo(
      number: '03',
      eyebrow: 'MEASURABLE MASTERY',
      title: 'Test Understanding & Export Study Kits',
      description:
          'Pass quick step quizzes for instant XP and streaks, spot weak concepts in your Performance Dashboard, and download clean PDF, HTML, or Markdown notes.',
      highlights: ['Weak-Spot Detection', 'PDF, HTML & Markdown Export'],
      icon: Icons.verified_rounded,
      color: AppColors.purpleLight,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);

    return Column(
      children: [
        const SectionBadgePill(
          label: 'HOW EDUTECH AI WORKS',
          dotColor: AppColors.purpleLight,
        ),
        const SizedBox(height: 18),
        GradientText(
          'From Curious Question to True Mastery in 3 Steps',
          style: (isMobile ? AppTextStyles.h3 : AppTextStyles.h2).copyWith(
            fontWeight: FontWeight.w900,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: Text(
            'Behind the scenes, specialized AI tutors, video curators, academic researchers, and quiz engines collaborate automatically so you learn faster with zero tab-switching.',
            textAlign: TextAlign.center,
            style: AppTextStyles.body1.copyWith(
              color: const Color(0xFF94A3B8),
              fontSize: isMobile ? 15 : 17,
              height: 1.6,
            ),
          ),
        ),
        SizedBox(height: isMobile ? 24 : 36),

        LayoutBuilder(
          builder: (context, constraints) {
            final bool isCompact = !Responsive.isDesktop(context);
            const double totalMs = 720.0;
            const double initialDelay = 100.0 / totalMs;
            const double stepOffset = 48.0 / totalMs;
            const double itemDuration = 460.0 / totalMs;

            return ViewportWaveBuilder(
              duration: Duration(milliseconds: totalMs.round()),
              builder: (context, animation) {
                if (isCompact) {
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: List.generate(_steps.length, (i) {
                          return [
                            StaggeredSpringWaveItem(
                              animation: animation,
                              index: i,
                              initialDelay: initialDelay,
                              stepOffset: stepOffset,
                              itemDuration: itemDuration,
                              child: _HowItWorksCard(step: _steps[i]),
                            ),
                            if (i < _steps.length - 1)
                              Opacity(
                                opacity: SpringWaveFrame.compute(
                                  progress: animation.value,
                                  index: i + 1,
                                  initialDelay: initialDelay,
                                  stepOffset: stepOffset,
                                  itemDuration: itemDuration,
                                ).opacity,
                                child: _VerticalStepConnector(
                                  fromColor: _steps[i].color,
                                  toColor: _steps[i + 1].color,
                                ),
                              ),
                          ];
                        }).expand((e) => e).toList(),
                      ),
                    ),
                  );
                }

                const double connectorGap = 56.0;
                final double desktopCardWidth =
                    ((constraints.maxWidth -
                                ((_steps.length - 1) * connectorGap)) /
                            _steps.length)
                        .floorToDouble();
                final List<double> tideFactors = List.generate(
                  _steps.length,
                  _tideFactorForIndex,
                );

                return MouseRegion(
                  onHover: (event) {
                    if (constraints.maxWidth <= 0) return;
                    final double norm =
                        (event.localPosition.dx / constraints.maxWidth).clamp(
                          0.0,
                          1.0,
                        );
                    setState(() => _cursorNormalizedX = norm);
                  },
                  onExit: (_) {
                    setState(() {
                      _cursorNormalizedX = null;
                      _hoveredStepIndex = null;
                    });
                  },
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      DockTideRow(
                        gap: connectorGap,
                        tideFactors: tideFactors,
                        children: List.generate(_steps.length, (i) {
                          return StaggeredSpringWaveItem(
                            animation: animation,
                            index: i,
                            initialDelay: initialDelay,
                            stepOffset: stepOffset,
                            itemDuration: itemDuration,
                            child: _HowItWorksCard(
                              step: _steps[i],
                              tideFactor: tideFactors[i],
                              onHoverChanged: (hovering) {
                                setState(() {
                                  if (hovering) {
                                    _hoveredStepIndex = i;
                                  } else if (_hoveredStepIndex == i) {
                                    _hoveredStepIndex = null;
                                  }
                                });
                              },
                            ),
                          );
                        }),
                      ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(width: desktopCardWidth),
                              Opacity(
                                opacity: SpringWaveFrame.compute(
                                  progress: animation.value,
                                  index: 1,
                                  initialDelay: initialDelay,
                                  stepOffset: stepOffset,
                                  itemDuration: itemDuration,
                                ).opacity,
                                child: _StepConnector(
                                  width: connectorGap,
                                  fromColor: _steps[0].color,
                                  toColor: _steps[1].color,
                                  isHighlighted:
                                      tideFactors[0] > 0.35 ||
                                      tideFactors[1] > 0.35,
                                ),
                              ),
                              SizedBox(width: desktopCardWidth),
                              Opacity(
                                opacity: SpringWaveFrame.compute(
                                  progress: animation.value,
                                  index: 2,
                                  initialDelay: initialDelay,
                                  stepOffset: stepOffset,
                                  itemDuration: itemDuration,
                                ).opacity,
                                child: _StepConnector(
                                  width: connectorGap,
                                  fromColor: _steps[1].color,
                                  toColor: _steps[2].color,
                                  isHighlighted:
                                      tideFactors[1] > 0.35 ||
                                      tideFactors[2] > 0.35,
                                ),
                              ),
                              SizedBox(width: desktopCardWidth),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _StepConnector extends StatelessWidget {
  final double width;
  final Color fromColor;
  final Color toColor;
  final bool isHighlighted;

  const _StepConnector({
    required this.width,
    required this.fromColor,
    required this.toColor,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color blended = Color.lerp(fromColor, toColor, 0.5)!;

    return SizedBox(
      width: width,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xEE090A14),
            border: Border.all(
              color: isHighlighted
                  ? blended.withValues(alpha: 0.72)
                  : blended.withValues(alpha: 0.30),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: isHighlighted
                    ? blended.withValues(alpha: 0.32)
                    : Colors.black.withValues(alpha: 0.45),
                blurRadius: isHighlighted ? 14 : 8,
              ),
            ],
          ),
          child: Icon(
            Icons.arrow_forward_rounded,
            size: 15,
            color: isHighlighted ? Colors.white : blended,
          ),
        ),
      ),
    );
  }
}

class _VerticalStepConnector extends StatelessWidget {
  final Color fromColor;
  final Color toColor;

  const _VerticalStepConnector({
    required this.fromColor,
    required this.toColor,
  });

  @override
  Widget build(BuildContext context) {
    final Color blended = Color.lerp(fromColor, toColor, 0.5)!;

    return SizedBox(
      height: 38,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 1.5,
            height: 38,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  fromColor.withValues(alpha: 0.45),
                  toColor.withValues(alpha: 0.45),
                ],
              ),
            ),
          ),
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xEE090A14),
              border: Border.all(
                color: blended.withValues(alpha: 0.40),
                width: 1.1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.45),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Icon(
              Icons.arrow_downward_rounded,
              size: 14,
              color: blended,
            ),
          ),
        ],
      ),
    );
  }
}

class _HowItWorksCard extends StatefulWidget {
  final _StepInfo step;
  final double tideFactor;
  final ValueChanged<bool>? onHoverChanged;

  const _HowItWorksCard({
    required this.step,
    this.tideFactor = 0.0,
    this.onHoverChanged,
  });

  @override
  State<_HowItWorksCard> createState() => _HowItWorksCardState();
}

class _HowItWorksCardState extends State<_HowItWorksCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final step = widget.step;
    final double tide = widget.tideFactor;
    final Color borderColor = _isHovered
        ? step.color.withValues(alpha: 0.55)
        : Color.lerp(
            step.color.withValues(alpha: 0.24),
            step.color.withValues(alpha: 0.42),
            tide,
          )!;

    return AnimatedScale(
      duration: const Duration(milliseconds: 145),
      curve: Curves.easeOutCubic,
      scale: 1.0 + (0.09 * tide),
      alignment: Alignment.center,
      child: Interactive3DCard(
        maxTiltAngle: 0.05,
        perspective: 0.001,
        hoverScale: 1.0,
        glareColor: step.color,
        maxGlareOpacity: 0.13,
        borderRadius: BorderRadius.circular(22),
        child: MouseRegion(
          onEnter: (_) {
            setState(() => _isHovered = true);
            widget.onHoverChanged?.call(true);
          },
          onExit: (_) {
            setState(() => _isHovered = false);
            widget.onHoverChanged?.call(false);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: _isHovered
                  ? Color.alphaBlend(
                      step.color.withValues(alpha: 0.055),
                      const Color(0xEE090A14),
                    )
                  : (tide > 0.10
                        ? Color.alphaBlend(
                            step.color.withValues(alpha: 0.03 * tide),
                            const Color(0xEB090A14),
                          )
                        : const Color(0xE0090A14)),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: borderColor, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: _isHovered ? 0.65 : (0.42 + 0.16 * tide),
                  ),
                  blurRadius: _isHovered ? 34 : (20 + 12 * tide),
                  offset: Offset(0, _isHovered ? 16 : (8 + 6 * tide)),
                ),
                if (_isHovered || tide > 0.10)
                  BoxShadow(
                    color: step.color.withValues(
                      alpha: _isHovered ? 0.18 : (0.11 * tide),
                    ),
                    blurRadius: _isHovered ? 26 : 20,
                  ),
              ],
            ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: step.color.withValues(
                            alpha: _isHovered ? 0.22 : 0.14,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: step.color.withValues(
                              alpha: _isHovered ? 0.55 : 0.35,
                            ),
                          ),
                        ),
                        child: Icon(step.icon, color: step.color, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          step.eyebrow,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: step.color,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.15,
                            height: 1.25,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        step.number,
                        style: TextStyle(
                          color: step.color.withValues(
                            alpha: _isHovered ? 0.60 : 0.35,
                          ),
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    step.title,
                    style: const TextStyle(
                      color: Color(0xFFF8FAFC),
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    step.description,
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 13.5,
                      height: 1.55,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(top: 18),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: step.highlights.map((tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: step.color.withValues(alpha: 0.22),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            size: 12,
                            color: step.color,
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              tag,
                              style: const TextStyle(
                                color: Color(0xFFCBD5E1),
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
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}
