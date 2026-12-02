import 'package:flutter/material.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/core/theme/text_styles.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/section_badge_pill.dart';
import 'package:devzees_edutechai_client/presentation/widgets/gradient_text.dart';
import 'package:devzees_edutechai_client/presentation/widgets/interactive_3d_card.dart';

class _UseCasePersona {
  final String persona;
  final String badge;
  final String headline;
  final String description;
  final String recommendedSetup;
  final IconData icon;
  final Color color;

  const _UseCasePersona({
    required this.persona,
    required this.badge,
    required this.headline,
    required this.description,
    required this.recommendedSetup,
    required this.icon,
    required this.color,
  });
}

/// Shows tailored value propositions across EduTech AI's core customer personas.
class UseCasesSection extends StatelessWidget {
  const UseCasesSection({super.key});

  static const List<_UseCasePersona> _personas = [
    _UseCasePersona(
      persona: 'HIGH SCHOOL & EXAM PREP',
      badge: 'FAST REVISION',
      headline: 'Master Tough Chapters Before Finals',
      description:
          'Turn overwhelming textbook units into clear 10-minute bite-sized milestones with everyday analogies and rapid knowledge checks.',
      recommendedSetup: 'Bite-Sized Mode • Middle & High School',
      icon: Icons.bolt_rounded,
      color: AppColors.accentAmber,
    ),
    _UseCasePersona(
      persona: 'UNIVERSITY & STEM MAJORS',
      badge: 'DEEP PROOFS',
      headline: 'Build Intuition for Complex Courses',
      description:
          'Break down calculus, algorithms, organic chemistry, or physics step-by-step with visual Mermaid flowcharts and guided Socratic questions.',
      recommendedSetup: 'Visual & Deep Dive Modes • Undergraduate',
      icon: Icons.functions_rounded,
      color: AppColors.blueLight,
    ),
    _UseCasePersona(
      persona: 'RESEARCHERS & ENGINEERS',
      badge: 'ZERO SCRUBBING',
      headline: 'Go Straight to Verified Papers & Clips',
      description:
          'Skip generic blog summaries. Pull open-access arXiv, OpenAlex, and Semantic Scholar PDFs alongside exact-timestamp lecture explanations.',
      recommendedSetup: 'Deep Dive + Paper Search • Graduate',
      icon: Icons.biotech_rounded,
      color: AppColors.emerald,
    ),
    _UseCasePersona(
      persona: 'LIFELONG & CAREER LEARNERS',
      badge: 'KEEP YOUR NOTES',
      headline: 'Learn New Skills at Your Own Pace',
      description:
          'Explore AI, finance, or system architecture with saved session history, streak motivation, and 1-click PDF/HTML/Markdown study guides.',
      recommendedSetup: 'Visual Mode • General Curious',
      icon: Icons.lightbulb_rounded,
      color: AppColors.purpleLight,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);

    return Column(
      children: [
        const SectionBadgePill(
          label: 'BUILT FOR EVERY LEARNER',
        ),
        const SizedBox(height: 18),
        GradientText(
          'One Workspace. Calibrated for Every Goal.',
          style: (isMobile ? AppTextStyles.h3 : AppTextStyles.h2).copyWith(
            fontWeight: FontWeight.w900,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: Text(
            'Whether you are preparing for tomorrow\'s exam or synthesizing graduate literature, EduTech AI calibrates depth, pacing, and sources to your goal.',
            textAlign: TextAlign.center,
            style: AppTextStyles.body1.copyWith(
              color: const Color(0xFF94A3B8),
              fontSize: isMobile ? 15 : 17,
              height: 1.6,
            ),
          ),
        ),
        SizedBox(height: isMobile ? 24 : 36),

        if (isMobile)
          Column(
            children: List.generate(_personas.length, (i) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: i < _personas.length - 1 ? 14 : 0,
                ),
                child: _PersonaCard(persona: _personas[i]),
              );
            }),
          )
        else
          Column(
            children: [
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _PersonaCard(persona: _personas[0])),
                    const SizedBox(width: 20),
                    Expanded(child: _PersonaCard(persona: _personas[1])),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _PersonaCard(persona: _personas[2])),
                    const SizedBox(width: 20),
                    Expanded(child: _PersonaCard(persona: _personas[3])),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _PersonaCard extends StatefulWidget {
  final _UseCasePersona persona;

  const _PersonaCard({required this.persona});

  @override
  State<_PersonaCard> createState() => _PersonaCardState();
}

class _PersonaCardState extends State<_PersonaCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final persona = widget.persona;

    return Interactive3DCard(
      maxTiltAngle: 0.05,
      perspective: 0.001,
      hoverScale: 1.015,
      glareColor: persona.color,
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
                    persona.color.withValues(alpha: 0.045),
                    const Color(0xE0090A14),
                  )
                : const Color(0xE0090A14),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: _isHovered
                  ? persona.color.withValues(alpha: 0.55)
                  : Colors.white.withValues(alpha: 0.09),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: _isHovered ? 0.55 : 0.45),
                blurRadius: _isHovered ? 28 : 20,
                offset: Offset(0, _isHovered ? 12 : 8),
              ),
              if (_isHovered)
                BoxShadow(
                  color: persona.color.withValues(alpha: 0.14),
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
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: persona.color.withValues(
                            alpha: _isHovered ? 0.22 : 0.14,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: persona.color.withValues(
                              alpha: _isHovered ? 0.55 : 0.38,
                            ),
                          ),
                        ),
                        child: Icon(persona.icon, color: persona.color, size: 21),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: persona.color.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(9999),
                          border: Border.all(
                            color: persona.color.withValues(alpha: 0.30),
                          ),
                        ),
                        child: Text(
                          persona.badge,
                          style: TextStyle(
                            color: persona.color,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    persona.persona,
                    style: TextStyle(
                      color: persona.color,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    persona.headline,
                    style: const TextStyle(
                      color: Color(0xFFF8FAFC),
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    persona.description,
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 13.5,
                      height: 1.55,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.darkPalette.chipBackground,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Text(
                    persona.recommendedSetup,
                    style: const TextStyle(
                      color: Color(0xFFCBD5E1),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
