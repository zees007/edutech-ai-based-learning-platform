import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/core/theme/text_styles.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/section_badge_pill.dart';
import 'package:devzees_edutechai_client/presentation/widgets/gradient_text.dart';
import 'package:devzees_edutechai_client/presentation/widgets/interactive_3d_card.dart';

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
class HowItWorksSection extends StatelessWidget {
  const HowItWorksSection({super.key});

  static const List<_StepInfo> _steps = [
    _StepInfo(
      number: '01',
      eyebrow: 'PERSONALIZED PLAN',
      title: 'Map Any Topic Into Clear Milestones',
      description:
          'Enter what you want to learn and pick your mode and grade level. Our planner detects missing prerequisites and builds a 4–7 step study roadmap.',
      highlights: ['Auto Prerequisite Warmup', '4–7 Progressive Milestones'],
      icon: Icons.alt_route_rounded,
      color: AppColors.blueLight,
    ),
    _StepInfo(
      number: '02',
      eyebrow: 'MULTI-MODAL GUIDANCE',
      title: 'Learn Actively—Zero Scrubbing',
      description:
          'Explore Socratic analogies and visual diagrams alongside YouTube clips cued to the exact explanation second and open-access arXiv/OpenAlex papers.',
      highlights: ['Socratic Tutor & Diagrams', 'Timestamped Video & Papers'],
      icon: Icons.psychology_rounded,
      color: AppColors.emerald,
    ),
    _StepInfo(
      number: '03',
      eyebrow: 'MEASURABLE MASTERY',
      title: 'Test Understanding & Export Study Kits',
      description:
          'Pass grounded step quizzes for instant XP and streaks, spot weak concepts in your analytics hub, and download clean PDF, HTML, or Markdown notes.',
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
            final bool isHorizontalScroll = !Responsive.isDesktop(context);
            if (isHorizontalScroll) {
              final double minCardWidth = math.min(280.0, constraints.maxWidth);
              final double cardWidth = (constraints.maxWidth * 0.84).clamp(
                minCardWidth,
                350.0,
              );
              return Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(9999),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.22),
                      ),
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.swap_horiz_rounded,
                            size: 15,
                            color: AppColors.blueLight,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Swipe horizontally to explore all 3 steps',
                            style: TextStyle(
                              color: Color(0xFFCBD5E1),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: List.generate(_steps.length, (i) {
                          return [
                            SizedBox(
                              width: cardWidth,
                              child: _HowItWorksCard(step: _steps[i]),
                            ),
                            if (i < _steps.length - 1)
                              _StepConnector(
                                fromColor: _steps[i].color,
                                toColor: _steps[i + 1].color,
                              ),
                          ];
                        }).expand((e) => e).toList(),
                      ),
                    ),
                  ),
                ],
              );
            }

            final double desktopCardWidth =
                ((constraints.maxWidth - ((_steps.length - 1) * 40.0)) /
                        _steps.length)
                    .floorToDouble();

            return IntrinsicHeight(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: List.generate(_steps.length, (i) {
                  return [
                    SizedBox(
                      width: desktopCardWidth,
                      child: _HowItWorksCard(step: _steps[i]),
                    ),
                    if (i < _steps.length - 1)
                      _StepConnector(
                        fromColor: _steps[i].color,
                        toColor: _steps[i + 1].color,
                      ),
                  ];
                }).expand((e) => e).toList(),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _StepConnector extends StatelessWidget {
  final Color fromColor;
  final Color toColor;

  const _StepConnector({required this.fromColor, required this.toColor});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      child: Center(
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xE0090A14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 8,
              ),
            ],
          ),
          child: Icon(
            Icons.arrow_forward_rounded,
            size: 14,
            color: Color.lerp(fromColor, toColor, 0.5),
          ),
        ),
      ),
    );
  }
}

class _HowItWorksCard extends StatefulWidget {
  final _StepInfo step;

  const _HowItWorksCard({required this.step});

  @override
  State<_HowItWorksCard> createState() => _HowItWorksCardState();
}

class _HowItWorksCardState extends State<_HowItWorksCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final step = widget.step;

    return Interactive3DCard(
      maxTiltAngle: 0.05,
      perspective: 0.001,
      hoverScale: 1.015,
      glareColor: step.color,
      maxGlareOpacity: 0.13,
      borderRadius: BorderRadius.circular(22),
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: _isHovered
                ? Color.alphaBlend(
                    step.color.withValues(alpha: 0.045),
                    const Color(0xE0090A14),
                  )
                : const Color(0xE0090A14),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: _isHovered
                  ? step.color.withValues(alpha: 0.55)
                  : Colors.white.withValues(alpha: 0.09),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: _isHovered ? 0.55 : 0.42),
                blurRadius: _isHovered ? 28 : 20,
                offset: Offset(0, _isHovered ? 12 : 8),
              ),
              if (_isHovered)
                BoxShadow(
                  color: step.color.withValues(alpha: 0.14),
                  blurRadius: 22,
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                  const SizedBox(height: 18),
                  Text(
                    step.eyebrow,
                    style: TextStyle(
                      color: step.color,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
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
    );
  }
}
