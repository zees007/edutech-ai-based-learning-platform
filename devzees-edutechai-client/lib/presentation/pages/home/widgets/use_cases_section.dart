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
          _MobilePersonaSlider(personas: _personas)
        else
          Column(
            children: [
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _PersonaCard(
                        persona: _personas[0],
                        isMobile: false,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _PersonaCard(
                        persona: _personas[1],
                        isMobile: false,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _PersonaCard(
                        persona: _personas[2],
                        isMobile: false,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _PersonaCard(
                        persona: _personas[3],
                        isMobile: false,
                      ),
                    ),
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
  final bool isMobile;

  const _PersonaCard({
    required this.persona,
    required this.isMobile,
  });

  @override
  State<_PersonaCard> createState() => _PersonaCardState();
}

class _PersonaCardState extends State<_PersonaCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final persona = widget.persona;
    final bool isMobile = widget.isMobile;

    final Widget cardShell = MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.all(isMobile ? 16 : 24),
        decoration: BoxDecoration(
          color: _isHovered
              ? Color.alphaBlend(
                  persona.color.withValues(alpha: 0.045),
                  const Color(0xE0090A14),
                )
              : const Color(0xE0090A14),
          borderRadius: BorderRadius.circular(isMobile ? 18 : 22),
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
                // Header Row: Icon -> Persona Title right beside it -> Action Pill
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: isMobile ? 38 : 44,
                      height: isMobile ? 38 : 44,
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
                      child: Icon(
                        persona.icon,
                        color: persona.color,
                        size: isMobile ? 19 : 21,
                      ),
                    ),
                    SizedBox(width: isMobile ? 10 : 12),
                    Expanded(
                      child: Text(
                        persona.persona,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: persona.color,
                          fontSize: isMobile ? 10.0 : 10.8,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.05,
                          height: 1.25,
                        ),
                      ),
                    ),
                    SizedBox(width: isMobile ? 6 : 10),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isMobile ? 8 : 10,
                        vertical: isMobile ? 3.5 : 4,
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
                          fontSize: isMobile ? 9.0 : 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: isMobile ? 12 : 16),
                Text(
                  persona.headline,
                  style: TextStyle(
                    color: const Color(0xFFF8FAFC),
                    fontSize: isMobile ? 16 : 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: isMobile ? 6 : 8),
                Text(
                  persona.description,
                  style: TextStyle(
                    color: const Color(0xFF94A3B8),
                    fontSize: isMobile ? 12.8 : 13.5,
                    height: 1.5,
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.only(top: isMobile ? 12 : 14),
              child: Container(
                width: isMobile ? double.infinity : null,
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
                  style: TextStyle(
                    color: const Color(0xFFCBD5E1),
                    fontSize: isMobile ? 11.0 : 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (isMobile) return cardShell;

    return Interactive3DCard(
      maxTiltAngle: 0.05,
      perspective: 0.001,
      hoverScale: 1.015,
      glareColor: persona.color,
      maxGlareOpacity: 0.13,
      borderRadius: BorderRadius.circular(22),
      child: cardShell,
    );
  }
}

/// Mobile horizontal snap-slider showing each persona card with a right-edge peek,
/// animated dot indicators, and prev/next navigation buttons.
class _MobilePersonaSlider extends StatefulWidget {
  final List<_UseCasePersona> personas;

  const _MobilePersonaSlider({required this.personas});

  @override
  State<_MobilePersonaSlider> createState() => _MobilePersonaSliderState();
}

class _MobilePersonaSliderState extends State<_MobilePersonaSlider> {
  final ScrollController _scrollController = ScrollController();
  int _activeIndex = 0;
  double _lastStepExtent = 1.0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  void _handleScroll() {
    if (!_scrollController.hasClients || _lastStepExtent <= 0) return;
    final int nextIdx = (_scrollController.offset / _lastStepExtent)
        .round()
        .clamp(0, widget.personas.length - 1);
    if (nextIdx != _activeIndex) {
      setState(() {
        _activeIndex = nextIdx;
      });
    }
  }

  void _goToIndex(int index) {
    final int clamped = index.clamp(0, widget.personas.length - 1);
    setState(() {
      _activeIndex = clamped;
    });
    if (!_scrollController.hasClients) return;
    final double targetOffset = (clamped * _lastStepExtent).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    _scrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color activeColor = widget.personas[_activeIndex].color;

    return LayoutBuilder(
      builder: (context, constraints) {
        const double gap = 12.0;
        final double cardWidth = (constraints.maxWidth * 0.88).clamp(
          220.0,
          420.0,
        );
        final double stepExtent = cardWidth + gap;
        _lastStepExtent = stepExtent;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SingleChildScrollView(
              key: const Key('use_cases_mobile_slider'),
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              physics: _PersonaSnapScrollPhysics(itemExtent: stepExtent),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: List.generate(widget.personas.length, (i) {
                    return Padding(
                      padding: EdgeInsets.only(
                        right: i < widget.personas.length - 1 ? gap : 0.0,
                      ),
                      child: SizedBox(
                        width: cardWidth,
                        child: _PersonaCard(
                          persona: widget.personas[i],
                          isMobile: true,
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _SliderNavButton(
                  buttonKey: const Key('use_cases_slider_prev'),
                  icon: Icons.chevron_left_rounded,
                  accentColor: activeColor,
                  enabled: _activeIndex > 0,
                  onTap: () => _goToIndex(_activeIndex - 1),
                ),
                const SizedBox(width: 12),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(widget.personas.length, (i) {
                    final bool isSelected = i == _activeIndex;
                    final Color dotColor = widget.personas[i].color;
                    return GestureDetector(
                      key: ValueKey<String>('use_cases_slider_dot_$i'),
                      onTap: () => _goToIndex(i),
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 6,
                        ),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          width: isSelected ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? dotColor
                                : Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(9999),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: dotColor.withValues(alpha: 0.55),
                                      blurRadius: 8,
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(width: 12),
                _SliderNavButton(
                  buttonKey: const Key('use_cases_slider_next'),
                  icon: Icons.chevron_right_rounded,
                  accentColor: activeColor,
                  enabled: _activeIndex < widget.personas.length - 1,
                  onTap: () => _goToIndex(_activeIndex + 1),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _SliderNavButton extends StatelessWidget {
  final Key buttonKey;
  final IconData icon;
  final Color accentColor;
  final bool enabled;
  final VoidCallback onTap;

  const _SliderNavButton({
    required this.buttonKey,
    required this.icon,
    required this.accentColor,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: buttonKey,
      onTap: enabled ? onTap : null,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: enabled
              ? accentColor.withValues(alpha: 0.14)
              : Colors.white.withValues(alpha: 0.04),
          border: Border.all(
            color: enabled
                ? accentColor.withValues(alpha: 0.48)
                : Colors.white.withValues(alpha: 0.10),
          ),
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? accentColor : Colors.white.withValues(alpha: 0.28),
        ),
      ),
    );
  }
}

class _PersonaSnapScrollPhysics extends ScrollPhysics {
  final double itemExtent;

  const _PersonaSnapScrollPhysics({required this.itemExtent, super.parent});

  @override
  _PersonaSnapScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return _PersonaSnapScrollPhysics(
      itemExtent: itemExtent,
      parent: buildParent(ancestor),
    );
  }

  double _getTargetPixels(
    ScrollMetrics position,
    Tolerance tolerance,
    double velocity,
  ) {
    double page = position.pixels / itemExtent;
    if (velocity < -tolerance.velocity) {
      page -= 0.5;
    } else if (velocity > tolerance.velocity) {
      page += 0.5;
    }
    return (page.roundToDouble() * itemExtent).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
  }

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if ((velocity <= 0.0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0.0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final Tolerance tolerance = toleranceFor(position);
    final double target = _getTargetPixels(position, tolerance, velocity);
    if (target != position.pixels) {
      return ScrollSpringSimulation(
        spring,
        position.pixels,
        target,
        velocity,
        tolerance: tolerance,
      );
    }
    return null;
  }

  @override
  bool get allowImplicitScrolling => false;
}
