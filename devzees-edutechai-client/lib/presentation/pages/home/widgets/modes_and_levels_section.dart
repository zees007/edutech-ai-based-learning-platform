import 'dart:async';
import 'package:flutter/material.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/core/theme/text_styles.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/section_badge_pill.dart';
import 'package:devzees_edutechai_client/presentation/widgets/gradient_text.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';

class ModesAndLevelsSection extends StatefulWidget {
  const ModesAndLevelsSection({super.key});

  @override
  State<ModesAndLevelsSection> createState() => _ModesAndLevelsSectionState();
}

class _ModesAndLevelsSectionState extends State<ModesAndLevelsSection> {
  int _selectedMode = 0; // 0: Visual, 1: Deep Dive, 2: Bite-Sized
  int _selectedLevel = 2; // Default: Undergraduate
  Timer? _modeTimer;
  bool _isHovered = false;
  bool _hasManualSelection = false;

  @override
  void initState() {
    super.initState();
    _startModeTimer();
  }

  void _startModeTimer() {
    _modeTimer?.cancel();
    if (_hasManualSelection) return;
    _modeTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!mounted) return;
      if (_isHovered || _hasManualSelection) return;
      setState(() {
        _selectedMode = (_selectedMode + 1) % _modes.length;
      });
    });
  }

  void _onModeSelected(int index) {
    _hasManualSelection = true;
    _modeTimer?.cancel();
    if (_selectedMode == index) return;
    setState(() {
      _selectedMode = index;
    });
  }

  static const List<Map<String, dynamic>> _educationLevels = [
    {
      'name': 'Middle School',
      'icon': Icons.apartment_rounded,
      'color': Color(0xFF00F5D4),
      'badge': 'AGES 11–14 • FOUNDATION',
      'detail':
          'Everyday analogies, approachable vocabulary, and visual intuition—skips dense research papers to prevent overload.',
    },
    {
      'name': 'High School',
      'icon': Icons.backpack_rounded,
      'color': AppColors.blueLight,
      'badge': 'EXAM & AP READY',
      'detail':
          'Clear formulas, guided problem-solving hints, and focused video segments tailored for class mastery and test prep.',
    },
    {
      'name': 'Undergraduate',
      'icon': Icons.account_balance_rounded,
      'color': AppColors.purpleLight,
      'badge': 'UNIVERSITY RIGOR',
      'detail':
          'Full theoretical mechanics, Mermaid architecture diagrams, and 3–4 curated scholarly papers from arXiv & OpenAlex.',
    },
    {
      'name': 'Graduate',
      'icon': Icons.school_rounded,
      'color': Color(0xFFF59E0B),
      'badge': 'RESEARCH & SEMINAR',
      'detail':
          'Formal derivations, peer-reviewed preprints with DOIs, and probing Socratic challenges built for thesis-level depth.',
    },
    {
      'name': 'General Curious',
      'icon': Icons.lightbulb_rounded,
      'color': Color(0xFF10B981),
      'badge': 'LIFELONG LEARNER',
      'detail':
          'Jargon-free big-picture mental models and real-world case studies—learn any new domain without academic prerequisites.',
    },
  ];

  @override
  void dispose() {
    _modeTimer?.cancel();
    super.dispose();
  }

  final List<Map<String, dynamic>> _modes = [
    {
      'name': 'Visual Mode',
      'icon': Icons.smart_display_rounded,
      'tag': 'Video & Diagram-First Learning',
      'color': Color(0xFF00F5D4),
      'description':
          'Designed for visual learners who understand concepts faster through video demonstrations, clean flowcharts, and relatable real-world comparisons.',
      'specs': [
        'Ideal Pace: 5 to 7 visual steps (around 20 minutes total)',
        'Interactive Visuals: Clean concept flowcharts and diagrams embedded directly into each lesson',
        'Exact Video Moments: Up to 3 curated YouTube clips that start playing at the exact second the concept is explained',
        'Light Reading: Up to 3 short article summaries so you are never overwhelmed with dense text',
        'Everyday Analogies: Friendly step-by-step explanations using real-world examples to help tricky ideas click easily',
      ],
    },
    {
      'name': 'Deep Dive Mode',
      'icon': Icons.biotech_rounded,
      'tag': 'Comprehensive & Academic Depth',
      'color': AppColors.purpleLight,
      'description':
          'Engineered for students, researchers, and professionals who require rigorous proofs, deep technical depth, and peer-reviewed citations.',
      'specs': [
        'Ideal Pace: 6 to 10 comprehensive steps (around 45 minutes total)',
        'Formulas & Clear Proofs: Complete mathematical formulas, calculations, and in-depth explanations for why things work',
        'Real Published Research: Up to 4 in-depth research papers and preprints with 1-click direct PDF links',
        'Thought-Provoking Questions: Deep Socratic questions at every step that guide you to think like a subject-matter expert',
        'Challenging Quizzes: In-depth quizzes that test your true understanding, not just surface memorization',
      ],
    },
    {
      'name': 'Bite-Sized Mode',
      'icon': Icons.bolt_rounded,
      'tag': 'Fast Revision (<10 Mins)',
      'color': Color(0xFFF59E0B),
      'description':
          'Built for busy schedules and fast exam prep. Get the core takeaways and key concepts in quick, easy-to-digest breakdowns.',
      'specs': [
        'Ideal Pace: Strictly capped at 4 quick steps (under 10 minutes total)',
        'Straight to the Point: Crisp, high-impact summaries covering only essential concepts — no fluff, no unnecessary reading',
        'Single Best Video: Handpicks the single best clip for fast, focused viewing',
        'Distraction-Free: Skips heavy academic papers and complex charts so you can focus purely on the key takeaway',
        'Quick Knowledge Checks: 30-second rapid quizzes to lock in what you just learned',
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);

    return Column(
      children: [
        // Section Header Badge
        const SectionBadgePill(label: 'ADAPTIVE LEARNING MODES'),
        const SizedBox(height: 18),
        GradientText(
          'Learn At Your Pace, In Your Style',
          style: (isMobile ? AppTextStyles.h3 : AppTextStyles.h2).copyWith(
            fontWeight: FontWeight.w900,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: Text(
            'Whether you absorb concepts faster with interactive diagrams, demand rigorous university-level proofs, or need rapid 10-minute revisions, our multi-agent squad dynamically calibrates to how you learn best.',
            textAlign: TextAlign.center,
            style: AppTextStyles.body1.copyWith(
              color: const Color(0xFF94A3B8),
              fontSize: isMobile ? 15 : 17,
              height: 1.6,
            ),
          ),
        ),
        SizedBox(height: isMobile ? 24 : 36),

        MouseRegion(
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: Column(
            children: [
              _buildModeSwitcher(isMobile),
              SizedBox(height: isMobile ? 18 : 24),

              // Mode Specs Card (Approach 1: Height-locked to prevent layout shift)
              LayoutBuilder(
                builder: (context, constraints) {
                  final double minHeight = _calculateCardMinHeight(
                    constraints.maxWidth,
                    isMobile,
                    Responsive.isTablet(context),
                  );

                  return ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: minHeight,
                      minWidth: double.infinity,
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: Container(
                        key: ValueKey<int>(_selectedMode),
                        constraints: BoxConstraints(
                          minHeight: minHeight,
                          minWidth: double.infinity,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xE0090A14),
                          borderRadius: BorderRadius.circular(
                            isMobile ? 18 : 22,
                          ),
                          border: Border.all(
                            color: (_modes[_selectedMode]['color'] as Color)
                                .withValues(alpha: 0.35),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (_modes[_selectedMode]['color'] as Color)
                                  .withValues(alpha: 0.12),
                              blurRadius: isMobile ? 20 : 32,
                            ),
                          ],
                        ),
                        padding: EdgeInsets.all(isMobile ? 18 : 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: isMobile ? 38 : 44,
                                  height: isMobile ? 38 : 44,
                                  decoration: BoxDecoration(
                                    color:
                                        (_modes[_selectedMode]['color']
                                                as Color)
                                            .withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(
                                      isMobile ? 10 : 12,
                                    ),
                                    border: Border.all(
                                      color:
                                          (_modes[_selectedMode]['color']
                                                  as Color)
                                              .withValues(alpha: 0.4),
                                    ),
                                  ),
                                  child: Icon(
                                    _modes[_selectedMode]['icon'] as IconData,
                                    color:
                                        _modes[_selectedMode]['color'] as Color,
                                    size: isMobile ? 19 : 22,
                                  ),
                                ),
                                SizedBox(width: isMobile ? 12 : 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _modes[_selectedMode]['name'],
                                        style: TextStyle(
                                          color: const Color(0xFFF8FAFC),
                                          fontSize: isMobile ? 17 : 20,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _modes[_selectedMode]['tag'],
                                        style: TextStyle(
                                          color:
                                              _modes[_selectedMode]['color']
                                                  as Color,
                                          fontSize: isMobile ? 10.5 : 11,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.6,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: isMobile ? 14 : 16),
                            Text(
                              _modes[_selectedMode]['description'],
                              style: TextStyle(
                                color: const Color(0xFF94A3B8),
                                fontSize: isMobile ? 13 : 14,
                                height: 1.5,
                              ),
                            ),
                            SizedBox(height: isMobile ? 16 : 22),
                            Divider(
                              color: Colors.white.withValues(alpha: 0.08),
                            ),
                            SizedBox(height: isMobile ? 12 : 16),
                            Text(
                              'HOW THIS MODE WORKS:',
                              style: TextStyle(
                                color: AppColors.darkPalette.textSecondary,
                                fontSize: isMobile ? 10 : 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                              ),
                            ),
                            SizedBox(height: isMobile ? 12 : 14),
                            ...(_modes[_selectedMode]['specs'] as List<String>)
                                .map((spec) {
                                  final int colonIndex = spec.indexOf(':');
                                  final bool hasLabel = colonIndex != -1;
                                  final String label = hasLabel
                                      ? spec.substring(0, colonIndex + 1)
                                      : '';
                                  final String body = hasLabel
                                      ? spec.substring(colonIndex + 1)
                                      : spec;

                                  return Padding(
                                    padding: EdgeInsets.only(
                                      bottom: isMobile ? 11 : 10,
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          margin: const EdgeInsets.only(
                                            top: 2.5,
                                          ),
                                          width: isMobile ? 15 : 16,
                                          height: isMobile ? 15 : 16,
                                          decoration: BoxDecoration(
                                            color:
                                                (_modes[_selectedMode]['color']
                                                        as Color)
                                                    .withValues(alpha: 0.18),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            Icons.check_rounded,
                                            size: isMobile ? 10 : 11,
                                            color:
                                                _modes[_selectedMode]['color']
                                                    as Color,
                                          ),
                                        ),
                                        SizedBox(width: isMobile ? 10 : 12),
                                        Expanded(
                                          child: Text.rich(
                                            TextSpan(
                                              children: [
                                                if (hasLabel)
                                                  TextSpan(
                                                    text: label,
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      fontSize: isMobile
                                                          ? 12.5
                                                          : 13.5,
                                                    ),
                                                  ),
                                                TextSpan(
                                                  text: body,
                                                  style: TextStyle(
                                                    color: const Color(
                                                      0xFFCBD5E1,
                                                    ),
                                                    fontSize: isMobile
                                                        ? 12.5
                                                        : 13.5,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            style: const TextStyle(
                                              height: 1.45,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        SizedBox(height: isMobile ? 28 : 36),
        _buildEducationLevelsBlock(isMobile),
      ],
    );
  }

  Widget _buildEducationLevelsBlock(bool isMobile) {
    final activeLevel = _educationLevels[_selectedLevel];
    final Color accent = activeLevel['color'] as Color;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 18 : 26),
      decoration: BoxDecoration(
        color: const Color(0xE0090A14),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: accent.withValues(alpha: 0.30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'CALIBRATED ACROSS ALL 5 EDUCATION LEVELS',
            style: TextStyle(
              color: accent,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.3,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: List.generate(_educationLevels.length, (i) {
              final lvl = _educationLevels[i];
              final isSelected = _selectedLevel == i;
              final Color c = lvl['color'] as Color;
              return MouseRegion(
                cursor: SystemMouseCursors.click,
                child: InkWell(
                  onTap: () => setState(() => _selectedLevel = i),
                  borderRadius: BorderRadius.circular(9999),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? c.withValues(alpha: 0.18)
                          : Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(9999),
                      border: Border.all(
                        color: isSelected
                            ? c
                            : Colors.white.withValues(alpha: 0.10),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          lvl['icon'] as IconData,
                          size: 15,
                          color: isSelected ? c : const Color(0xFF94A3B8),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          lvl['name'] as String,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFFCBD5E1),
                            fontSize: 12.5,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Container(
              key: ValueKey(_selectedLevel),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.darkPalette.chipBackground,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Wrap(
                spacing: 12,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      activeLevel['badge'] as String,
                      style: TextStyle(
                        color: accent,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  Text(
                    activeLevel['detail'] as String,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFCBD5E1),
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Calculates a snug, height-locked viewport for the card based on actual content dimensions,
  /// guaranteeing that all 3 modes maintain the exact same height without ugly blank space.
  double _calculateCardMinHeight(
    double cardWidth,
    bool isMobile,
    bool isTablet,
  ) {
    if (isMobile) {
      // Mobile view: 18px padding, compact typography (~470-510px natural content height)
      if (cardWidth < 340) return 545; // Very narrow screens (e.g. 320px Fold)
      if (cardWidth < 380) return 515; // Standard mobile (e.g. 360-375px)
      return 490; // Modern mobile / phablets (390px - 767px)
    }

    // Tablet & Desktop view: 32px padding, relaxed typography (~420-460px natural content height)
    if (isTablet) return 470; // Tablet (768 - 1023)
    return 440; // Desktop (>= 1024)
  }

  Widget _buildModeSwitcher(bool isMobile) {
    if (isMobile) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xE0090A14),
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.10),
            width: 1.0,
          ),
        ),
        child: Row(
          children: List.generate(_modes.length, (i) {
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i < _modes.length - 1 ? 4 : 0),
                child: _buildSegmentItem(i, isMobile: true),
              ),
            );
          }),
        ),
      );
    }

    // Desktop pill track
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: const Color(0xE0090A14),
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.10),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(_modes.length, (i) {
            return Padding(
              padding: EdgeInsets.only(right: i < _modes.length - 1 ? 6 : 0),
              child: _buildSegmentItem(i, isMobile: false),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildSegmentItem(int i, {required bool isMobile}) {
    final m = _modes[i];
    final isSelected = _selectedMode == i;
    final Color color = m['color'];

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      opaque: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _onModeSelected(i),
          mouseCursor: SystemMouseCursors.click,
          borderRadius: BorderRadius.circular(9999),
          splashColor: color.withValues(alpha: 0.20),
          hoverColor: color.withValues(alpha: 0.08),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 4 : 22,
              vertical: isMobile ? 11 : 12,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? color.withValues(alpha: 0.16)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(9999),
              border: Border.all(
                color: isSelected
                    ? color.withValues(alpha: 0.45)
                    : Colors.transparent,
                width: 1.2,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: color.withValues(alpha: 0.28),
                        blurRadius: isMobile ? 10 : 16,
                      ),
                    ]
                  : null,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    m['icon'] as IconData,
                    size: isMobile ? 15 : 19,
                    color: isSelected ? color : const Color(0xFF94A3B8),
                  ),
                  SizedBox(width: isMobile ? 4 : 9),
                  Text(
                    m['name'],
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFFCBD5E1),
                      fontSize: isMobile ? 11.5 : 14,
                      fontWeight: isSelected
                          ? FontWeight.w800
                          : FontWeight.w600,
                      letterSpacing: -0.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
