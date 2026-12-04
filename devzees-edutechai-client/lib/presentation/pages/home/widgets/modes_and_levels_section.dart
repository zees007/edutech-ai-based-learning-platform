import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/core/theme/text_styles.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/section_badge_pill.dart';
import 'package:devzees_edutechai_client/presentation/widgets/gradient_text.dart';
import 'package:devzees_edutechai_client/presentation/widgets/interactive_3d_card.dart';
import 'package:devzees_edutechai_client/presentation/widgets/staggered_spring_wave.dart';

class _LearningModeSpec {
  final String label;
  final String body;

  const _LearningModeSpec({required this.label, required this.body});
}

class _LearningModeConfig {
  final String name;
  final String shortName;
  final String tag;
  final IconData icon;
  final Color color;
  final String stepsStat;
  final String durationStat;
  final int depthLevel;
  final String depthLabel;
  final String bestFor;
  final String description;
  final List<_LearningModeSpec> specs;

  const _LearningModeConfig({
    required this.name,
    required this.shortName,
    required this.tag,
    required this.icon,
    required this.color,
    required this.stepsStat,
    required this.durationStat,
    required this.depthLevel,
    required this.depthLabel,
    required this.bestFor,
    required this.description,
    required this.specs,
  });
}

class _EducationLevelConfig {
  final String name;
  final IconData icon;
  final Color color;
  final String badge;
  final String detail;
  final String vocabularyCalibration;
  final String mathCalibration;
  final String sourcesCalibration;
  final String quizCalibration;

  const _EducationLevelConfig({
    required this.name,
    required this.icon,
    required this.color,
    required this.badge,
    required this.detail,
    required this.vocabularyCalibration,
    required this.mathCalibration,
    required this.sourcesCalibration,
    required this.quizCalibration,
  });
}

class ModesAndLevelsSection extends StatefulWidget {
  final VoidCallback? onTrySetupTap;

  const ModesAndLevelsSection({super.key, this.onTrySetupTap});

  @override
  State<ModesAndLevelsSection> createState() => _ModesAndLevelsSectionState();
}

class _ModesAndLevelsSectionState extends State<ModesAndLevelsSection> {
  static const Color _visualCyan = Color(0xFF00F5D4);

  int _selectedMode = 0; // 0: Visual, 1: Deep Dive, 2: Bite-Sized
  int _selectedLevel = 2; // Default: Undergraduate
  int? _hoveredMode;
  Timer? _modeTimer;
  bool _isHovered = false;
  bool _hasManualSelection = false;

  static const List<_EducationLevelConfig> _educationLevels = [
    _EducationLevelConfig(
      name: 'Middle School',
      icon: Icons.apartment_rounded,
      color: _visualCyan,
      badge: 'AGES 11–14 • FOUNDATION',
      detail:
          'Everyday analogies, approachable vocabulary, and visual intuition—skips dense research papers to prevent overload.',
      vocabularyCalibration: 'Everyday Analogies',
      mathCalibration: 'Visual Intuition',
      sourcesCalibration: 'Skipped (No Overload)',
      quizCalibration: 'Confidence Checks',
    ),
    _EducationLevelConfig(
      name: 'High School',
      icon: Icons.backpack_rounded,
      color: AppColors.blueLight,
      badge: 'EXAM & AP READY',
      detail:
          'Clear formulas, guided problem-solving hints, and focused video segments tailored for class mastery and test prep.',
      vocabularyCalibration: 'Clear Academic Terms',
      mathCalibration: 'Core Formulas & Steps',
      sourcesCalibration: 'Curated Guides & Clips',
      quizCalibration: 'Exam & AP Practice',
    ),
    _EducationLevelConfig(
      name: 'Undergraduate',
      icon: Icons.account_balance_rounded,
      color: AppColors.purpleLight,
      badge: 'UNIVERSITY RIGOR',
      detail:
          'Full theoretical mechanics, Mermaid architecture diagrams, and 3–4 curated scholarly papers from arXiv & OpenAlex.',
      vocabularyCalibration: 'Technical Precision',
      mathCalibration: 'Theory & Mermaid Flows',
      sourcesCalibration: '3–4 arXiv & OpenAlex',
      quizCalibration: 'Conceptual Mastery',
    ),
    _EducationLevelConfig(
      name: 'Graduate',
      icon: Icons.school_rounded,
      color: AppColors.accentAmber,
      badge: 'RESEARCH & SEMINAR',
      detail:
          'Formal derivations, peer-reviewed preprints with DOIs, and probing Socratic challenges built for thesis-level depth.',
      vocabularyCalibration: 'Domain & Seminar Rigor',
      mathCalibration: 'Formal Derivations',
      sourcesCalibration: 'Preprints & Direct DOIs',
      quizCalibration: 'Socratic Challenges',
    ),
    _EducationLevelConfig(
      name: 'General Curious',
      icon: Icons.lightbulb_rounded,
      color: AppColors.emerald,
      badge: 'LIFELONG LEARNER',
      detail:
          'Jargon-free big-picture mental models and real-world case studies—learn any new domain without academic prerequisites.',
      vocabularyCalibration: 'Jargon-Free Clarity',
      mathCalibration: 'Mental Models Only',
      sourcesCalibration: 'Real-World Case Studies',
      quizCalibration: 'Quick Insight Checks',
    ),
  ];

  static const List<_LearningModeConfig> _modes = [
    _LearningModeConfig(
      name: 'Visual Mode',
      shortName: 'Visual',
      tag: 'Video & Diagram-First Learning',
      icon: Icons.smart_display_rounded,
      color: _visualCyan,
      stepsStat: '5–7 Steps',
      durationStat: '~20 mins',
      depthLevel: 3,
      depthLabel: 'Visual Intuition',
      bestFor: 'Visual learners & conceptual clarity',
      description:
          'Designed for visual learners who understand concepts faster through video demonstrations, clean flowcharts, and relatable real-world comparisons.',
      specs: [
        _LearningModeSpec(
          label: 'Ideal Pace:',
          body: ' 5 to 7 visual steps (around 20 minutes total)',
        ),
        _LearningModeSpec(
          label: 'Interactive Visuals:',
          body:
              ' Clean concept flowcharts and diagrams embedded directly into each lesson',
        ),
        _LearningModeSpec(
          label: 'Exact Video Moments:',
          body:
              ' Up to 3 curated YouTube clips that start playing at the exact second the concept is explained',
        ),
        _LearningModeSpec(
          label: 'Light Reading:',
          body:
              ' Up to 3 short article summaries so you are never overwhelmed with dense text',
        ),
        _LearningModeSpec(
          label: 'Everyday Analogies:',
          body:
              ' Friendly step-by-step explanations using real-world examples to help tricky ideas click easily',
        ),
      ],
    ),
    _LearningModeConfig(
      name: 'Deep Dive Mode',
      shortName: 'Deep Dive',
      tag: 'Comprehensive & Academic Depth',
      icon: Icons.biotech_rounded,
      color: AppColors.purpleLight,
      stepsStat: '6–10 Steps',
      durationStat: '~45 mins',
      depthLevel: 5,
      depthLabel: 'Maximum Rigor',
      bestFor: 'STEM courses, exams & research depth',
      description:
          'Engineered for students, researchers, and professionals who require rigorous proofs, deep technical depth, and peer-reviewed citations.',
      specs: [
        _LearningModeSpec(
          label: 'Ideal Pace:',
          body: ' 6 to 10 comprehensive steps (around 45 minutes total)',
        ),
        _LearningModeSpec(
          label: 'Formulas & Clear Proofs:',
          body:
              ' Complete mathematical formulas, calculations, and in-depth explanations for why things work',
        ),
        _LearningModeSpec(
          label: 'Real Published Research:',
          body:
              ' Up to 4 in-depth research papers and preprints with 1-click direct PDF links',
        ),
        _LearningModeSpec(
          label: 'Thought-Provoking Questions:',
          body:
              ' Deep Socratic questions at every step that guide you to think like a subject-matter expert',
        ),
        _LearningModeSpec(
          label: 'Challenging Quizzes:',
          body:
              ' In-depth quizzes that test your true understanding, not just surface memorization',
        ),
      ],
    ),
    _LearningModeConfig(
      name: 'Bite-Sized Mode',
      shortName: 'Bite-Sized',
      tag: 'Fast Revision (<10 Mins)',
      icon: Icons.bolt_rounded,
      color: AppColors.accentAmber,
      stepsStat: '4 Steps',
      durationStat: '<10 mins',
      depthLevel: 2,
      depthLabel: 'Rapid Recall',
      bestFor: 'Busy schedules & fast exam prep',
      description:
          'Built for busy schedules and fast exam prep. Get the core takeaways and key concepts in quick, easy-to-digest breakdowns.',
      specs: [
        _LearningModeSpec(
          label: 'Ideal Pace:',
          body: ' Strictly capped at 4 quick steps (under 10 minutes total)',
        ),
        _LearningModeSpec(
          label: 'Straight to the Point:',
          body:
              ' Crisp, high-impact summaries covering only essential concepts — no fluff, no unnecessary reading',
        ),
        _LearningModeSpec(
          label: 'Single Best Video:',
          body: ' Handpicks the single best clip for fast, focused viewing',
        ),
        _LearningModeSpec(
          label: 'Distraction-Free:',
          body:
              ' Skips heavy academic papers and complex charts so you can focus purely on the key takeaway',
        ),
        _LearningModeSpec(
          label: 'Quick Knowledge Checks:',
          body: ' 30-second rapid quizzes to lock in what you just learned',
        ),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _startModeTimer();
  }

  void _startModeTimer() {
    _modeTimer?.cancel();
    if (_hasManualSelection) return;
    _modeTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (!mounted || _isHovered || _hasManualSelection) return;
      setState(() {
        _selectedMode = (_selectedMode + 1) % _modes.length;
      });
    });
  }

  void _onModeSelected(int index) {
    _hasManualSelection = true;
    _modeTimer?.cancel();
    if (_selectedMode == index) {
      setState(() {});
      return;
    }
    setState(() {
      _selectedMode = index;
    });
  }

  @override
  void dispose() {
    _modeTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);
    final bool isTablet = Responsive.isTablet(context);
    final bool isDesktop = Responsive.isDesktop(context);
    final bool isLargeDesktop = Responsive.isLargeDesktop(context);

    return Column(
      children: [
        const SectionBadgePill(label: 'ADAPTIVE LEARNING MODES'),
        const SizedBox(height: 18),
        GradientText(
          'Learn At Your Pace, In Your Style',
          style: (isMobile ? AppTextStyles.h3 : AppTextStyles.h2).copyWith(
            fontWeight: FontWeight.w900,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: Text(
            'Whether you absorb concepts faster with interactive diagrams, demand rigorous university-level proofs, or need rapid 10-minute revisions, our multi-agent squad dynamically calibrates to how you learn best.',
            textAlign: TextAlign.center,
            style: AppTextStyles.body1.copyWith(
              color: AppColors.slate400,
              fontSize: isMobile ? 15 : 17,
              height: 1.6,
            ),
          ),
        ),
        SizedBox(height: isMobile ? 22 : 34),

        MouseRegion(
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: isDesktop
              ? _buildDesktopComparisonStage(isLargeDesktop: isLargeDesktop)
              : _buildCompactModeStage(isMobile: isMobile, isTablet: isTablet),
        ),

        SizedBox(height: isMobile ? 24 : 32),
        _buildEducationLevelsBlock(
          isMobile: isMobile,
          isTablet: isTablet,
          isDesktop: isDesktop,
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // DESKTOP: 3-COLUMN SIDE-BY-SIDE MODE COMPARISON STAGE
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildDesktopComparisonStage({required bool isLargeDesktop}) {
    final double gap = isLargeDesktop ? 22.0 : 18.0;
    const double totalMs = 740.0;

    return ViewportWaveBuilder(
      duration: Duration(milliseconds: totalMs.round()),
      builder: (context, animation) {
        return _EqualHeightDesktopRow(
          gap: gap,
          children: List.generate(_modes.length, (i) {
            return StaggeredSpringWaveItem(
              animation: animation,
              index: i,
              initialDelay: 100.0 / totalMs,
              stepOffset: 48.0 / totalMs,
              itemDuration: 460.0 / totalMs,
              child: _ModeComparisonCard(
                mode: _modes[i],
                isSelected: _selectedMode == i,
                isHovered: _hoveredMode == i,
                isCompact: false,
                stretchFooter: true,
                onHoverChanged: (hovering) {
                  setState(() => _hoveredMode = hovering ? i : null);
                },
                onTap: () => _onModeSelected(i),
              ),
            );
          }),
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // MOBILE & TABLET: UNIFORM SEGMENTED SWITCHER + ANIMATED MODE CARD
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildCompactModeStage({
    required bool isMobile,
    required bool isTablet,
  }) {
    return Column(
      children: [
        _buildCompactModeSwitcher(isMobile: isMobile),
        const SizedBox(height: 10),
        _buildAutoCycleHint(isMobile: isMobile),
        SizedBox(height: isMobile ? 14 : 18),
        AnimatedSize(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            layoutBuilder: (currentChild, previousChildren) {
              return Stack(
                alignment: Alignment.topCenter,
                children: [
                  ...previousChildren,
                  ?currentChild,
                ],
              );
            },
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.025),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: ConstrainedBox(
              key: ValueKey<int>(_selectedMode),
              constraints: BoxConstraints(
                maxWidth: isTablet ? 720 : double.infinity,
              ),
              child: _ModeComparisonCard(
                mode: _modes[_selectedMode],
                isSelected: true,
                isHovered: _hoveredMode == _selectedMode,
                isCompact: isMobile,
                stretchFooter: false,
                onHoverChanged: (hovering) {
                  setState(
                    () => _hoveredMode = hovering ? _selectedMode : null,
                  );
                },
                onTap: () => _onModeSelected(_selectedMode),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAutoCycleHint({required bool isMobile}) {
    final _LearningModeConfig activeMode = _modes[_selectedMode];
    final String label = _hasManualSelection
        ? 'LOCKED TO ${activeMode.name.toUpperCase()}'
        : 'AUTO-PREVIEWING MODES • TAP TO LOCK';

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _hasManualSelection
                ? Icons.lock_rounded
                : Icons.autorenew_rounded,
            size: 12,
            color: _hasManualSelection ? activeMode.color : AppColors.slate400,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            maxLines: 1,
            style: TextStyle(
              color: _hasManualSelection
                  ? activeMode.color.withValues(alpha: 0.92)
                  : AppColors.slate400,
              fontSize: isMobile ? 10 : 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.9,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactModeSwitcher({required bool isMobile}) {
    final Widget switcher = Container(
      width: isMobile ? double.infinity : null,
      padding: EdgeInsets.all(isMobile ? 4 : 5),
      decoration: BoxDecoration(
        color: const Color(0xE0090A14),
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.11),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: isMobile ? MainAxisSize.max : MainAxisSize.min,
        children: List.generate(_modes.length, (i) {
          final Widget pill = _buildSegmentItem(i, isMobile: isMobile);
          if (isMobile) {
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i < _modes.length - 1 ? 4 : 0),
                child: pill,
              ),
            );
          }
          return Padding(
            padding: EdgeInsets.only(right: i < _modes.length - 1 ? 6 : 0),
            child: pill,
          );
        }),
      ),
    );

    if (isMobile) return switcher;
    return FittedBox(fit: BoxFit.scaleDown, child: switcher);
  }

  Widget _buildSegmentItem(int i, {required bool isMobile}) {
    final _LearningModeConfig mode = _modes[i];
    final bool isSelected = _selectedMode == i;
    final Color color = mode.color;

    return Semantics(
      button: true,
      selected: isSelected,
      label: mode.name,
      child: MouseRegion(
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
                horizontal: isMobile ? 8 : 20,
                vertical: isMobile ? 10 : 11,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? color.withValues(alpha: 0.16)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(9999),
                border: Border.all(
                  color: isSelected
                      ? color.withValues(alpha: 0.50)
                      : Colors.transparent,
                  width: 1.2,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: color.withValues(alpha: 0.26),
                          blurRadius: isMobile ? 10 : 14,
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    mode.icon,
                    size: isMobile ? 15 : 18,
                    color: isSelected ? color : AppColors.slate400,
                  ),
                  SizedBox(width: isMobile ? 5 : 8),
                  Flexible(
                    child: Text(
                      isMobile ? mode.shortName : mode.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppColors.slate300,
                        fontSize: isMobile ? 12 : 13.5,
                        fontWeight: isSelected
                            ? FontWeight.w800
                            : FontWeight.w600,
                        letterSpacing: -0.1,
                      ),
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

  // ═══════════════════════════════════════════════════════════════════════════
  // 5-EDUCATION-LEVEL CALIBRATION SPECTRUM & 4-DIAL TELEMETRY
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildEducationLevelsBlock({
    required bool isMobile,
    required bool isTablet,
    required bool isDesktop,
  }) {
    final _EducationLevelConfig activeLevel = _educationLevels[_selectedLevel];
    final _LearningModeConfig activeMode = _modes[_selectedMode];
    final Color accent = activeLevel.color;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 18 : 28),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          accent.withValues(alpha: 0.03),
          const Color(0xE6090A14),
        ),
        borderRadius: BorderRadius.circular(isMobile ? 20 : 24),
        border: Border.all(
          color: accent.withValues(alpha: 0.55),
          width: 1.35,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: accent.withValues(alpha: 0.14),
            blurRadius: 26,
            spreadRadius: -4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'CALIBRATED ACROSS ALL 5 EDUCATION LEVELS',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: accent,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.3,
            ),
          ),
          const SizedBox(height: 16),

          // 5-Level Selector Spectrum
          _buildLevelSpectrumSelector(
            isMobile: isMobile,
            isDesktop: isDesktop,
          ),
          const SizedBox(height: 18),

          // Level Calibration Panel + 4 Structural Dials
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 160),
              child: Container(
                key: ValueKey<int>(_selectedLevel),
                width: double.infinity,
                padding: EdgeInsets.all(isMobile ? 14 : 20),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.025),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: accent.withValues(alpha: 0.24),
                    width: 1.0,
                  ),
                ),
                child: Column(
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(7),
                            border: Border.all(
                              color: accent.withValues(alpha: 0.40),
                            ),
                          ),
                          child: Text(
                            activeLevel.badge,
                            style: TextStyle(
                              color: accent,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ),
                        ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: 760,
                          ),
                          child: Text(
                            activeLevel.detail,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.slate300,
                              fontSize: isMobile ? 12.5 : 13.5,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ViewportWaveBuilder(
                      key: ValueKey<int>(_selectedLevel),
                      duration: const Duration(milliseconds: 780),
                      builder: (context, animation) =>
                          _buildCalibrationDialsGrid(
                        level: activeLevel,
                        isMobile: isMobile,
                        animation: animation,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),
          _buildActiveCalibrationSummaryBar(
            activeMode: activeMode,
            activeLevel: activeLevel,
            isMobile: isMobile,
          ),
        ],
      ),
    );
  }

  Widget _buildLevelSpectrumSelector({
    required bool isMobile,
    required bool isDesktop,
  }) {
    final List<Widget> pills = List.generate(_educationLevels.length, (i) {
      final _EducationLevelConfig lvl = _educationLevels[i];
      final bool isSelected = _selectedLevel == i;
      final Color c = lvl.color;

      return Semantics(
        button: true,
        selected: isSelected,
        label: lvl.name,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          opaque: true,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => setState(() => _selectedLevel = i),
              mouseCursor: SystemMouseCursors.click,
              borderRadius: BorderRadius.circular(9999),
              splashColor: c.withValues(alpha: 0.18),
              hoverColor: c.withValues(alpha: 0.08),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 12 : 15,
                  vertical: isMobile ? 8 : 9,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? c.withValues(alpha: 0.18)
                      : const Color(0xFF101220),
                  borderRadius: BorderRadius.circular(9999),
                  border: Border.all(
                    color: isSelected
                        ? c
                        : Colors.white.withValues(alpha: 0.12),
                    width: isSelected ? 1.3 : 1.0,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: c.withValues(alpha: 0.25),
                            blurRadius: 12,
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      lvl.icon,
                      size: 15,
                      color: isSelected ? c : AppColors.slate400,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      lvl.name,
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppColors.slate300,
                        fontSize: isMobile ? 12 : 12.5,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });

    if (isMobile) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: pills,
      );
    }

    // Desktop & Tablet: Explicit spectrum connectors strictly between adjacent pills
    final double connectorWidth = isDesktop ? 22.0 : 10.0;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (int i = 0; i < pills.length; i++) ...[
            pills[i],
            if (i < pills.length - 1)
              _LevelConnector(
                leftColor: _educationLevels[i].color,
                rightColor: _educationLevels[i + 1].color,
                isHighlighted: i == _selectedLevel || i + 1 == _selectedLevel,
                width: connectorWidth,
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildCalibrationDialsGrid({
    required _EducationLevelConfig level,
    required bool isMobile,
    required Animation<double> animation,
  }) {
    final List<({IconData icon, String title, String value})> dials = [
      (
        icon: Icons.record_voice_over_rounded,
        title: 'VOCABULARY',
        value: level.vocabularyCalibration,
      ),
      (
        icon: Icons.functions_rounded,
        title: 'MATH & VISUALS',
        value: level.mathCalibration,
      ),
      (
        icon: Icons.menu_book_rounded,
        title: 'SOURCES',
        value: level.sourcesCalibration,
      ),
      (
        icon: Icons.psychology_alt_rounded,
        title: 'QUIZ STYLE',
        value: level.quizCalibration,
      ),
    ];
    const double totalMs = 780.0;
    const double initialDelay = 120.0 / totalMs;
    const double stepOffset = 48.0 / totalMs;
    const double itemDuration = 460.0 / totalMs;

    Widget buildDialItem(int i) {
      final d = dials[i];
      return StaggeredSpringWaveItem(
        animation: animation,
        index: i,
        initialDelay: initialDelay,
        stepOffset: stepOffset,
        itemDuration: itemDuration,
        child: _CalibrationDialCell(
          icon: d.icon,
          title: d.title,
          value: d.value,
          accent: level.color,
        ),
      );
    }

    if (isMobile) {
      return Column(
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: buildDialItem(0)),
                const SizedBox(width: 8),
                Expanded(child: buildDialItem(1)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: buildDialItem(2)),
                const SizedBox(width: 8),
                Expanded(child: buildDialItem(3)),
              ],
            ),
          ),
        ],
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: List.generate(dials.length, (i) {
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i < dials.length - 1 ? 10 : 0),
              child: buildDialItem(i),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildActiveCalibrationSummaryBar({
    required _LearningModeConfig activeMode,
    required _EducationLevelConfig activeLevel,
    required bool isMobile,
  }) {
    final Color accent = activeLevel.color;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 18,
        vertical: isMobile ? 10 : 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.025),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accent.withValues(alpha: 0.24),
          width: 1.0,
        ),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(activeMode.icon, size: 14, color: activeMode.color),
              const SizedBox(width: 5),
              Text(
                activeMode.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          Text(
            '×',
            style: TextStyle(
              color: AppColors.slate400,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(activeLevel.icon, size: 14, color: activeLevel.color),
              const SizedBox(width: 5),
              Text(
                activeLevel.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.65),
              shape: BoxShape.circle,
            ),
          ),
          Text(
            '${activeMode.stepsStat} • ${activeMode.durationStat} • ${activeLevel.badge}',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.slate300,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (widget.onTrySetupTap != null)
            _TryInPreviewButton(
              accent: accent,
              onTap: widget.onTrySetupTap!,
            ),
        ],
      ),
    );
  }
}

class _ModeComparisonCard extends StatelessWidget {
  final _LearningModeConfig mode;
  final bool isSelected;
  final bool isHovered;
  final bool isCompact;
  final bool stretchFooter;
  final ValueChanged<bool> onHoverChanged;
  final VoidCallback onTap;

  const _ModeComparisonCard({
    required this.mode,
    required this.isSelected,
    required this.isHovered,
    required this.isCompact,
    required this.stretchFooter,
    required this.onHoverChanged,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isElevated = isSelected || isHovered;
    final Color accent = mode.color;
    final double radius = isCompact ? 18 : 22;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '${mode.name} — ${mode.tag}',
      child: Interactive3DCard(
        maxTiltAngle: isCompact ? 0.0 : 0.05,
        perspective: 0.001,
        hoverScale: isCompact ? 1.0 : 1.015,
        glareColor: accent,
        maxGlareOpacity: 0.13,
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          opaque: true,
          onEnter: (_) => onHoverChanged(true),
          onExit: (_) => onHoverChanged(false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.all(isCompact ? 18 : 24),
            decoration: BoxDecoration(
              color: isHovered
                  ? Color.alphaBlend(
                      accent.withValues(alpha: 0.045),
                      const Color(0xE0090A14),
                    )
                  : const Color(0xE0090A14),
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: isHovered
                    ? accent.withValues(alpha: 0.55)
                    : (isSelected
                          ? accent.withValues(alpha: 0.35)
                          : Colors.white.withValues(alpha: 0.09)),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: isHovered ? 0.55 : 0.42,
                  ),
                  blurRadius: isHovered ? 28 : 20,
                  offset: Offset(0, isHovered ? 12 : 8),
                ),
                if (isElevated)
                  BoxShadow(
                    color: accent.withValues(alpha: isHovered ? 0.14 : 0.08),
                    blurRadius: isCompact ? 18 : 22,
                  ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              mainAxisSize: stretchFooter ? MainAxisSize.max : MainAxisSize.min,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Card Header
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: isCompact ? 38 : 42,
                          height: isCompact ? 38 : 42,
                          decoration: BoxDecoration(
                            color: accent.withValues(
                              alpha: isHovered ? 0.22 : 0.14,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: accent.withValues(
                                alpha: isHovered ? 0.55 : 0.35,
                              ),
                            ),
                          ),
                          child: Icon(
                            mode.icon,
                            color: accent,
                            size: isCompact ? 19 : 21,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                mode.name,
                                style: TextStyle(
                                  color: const Color(0xFFF8FAFC),
                                  fontSize: isCompact ? 17 : 18.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                mode.tag,
                                style: TextStyle(
                                  color: accent,
                                  fontSize: isCompact ? 10.5 : 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: isCompact ? 12 : 14),

                    // Description
                    Text(
                      mode.description,
                      style: TextStyle(
                        color: AppColors.slate400,
                        fontSize: isCompact ? 13 : 13.5,
                        height: 1.5,
                      ),
                    ),
                    SizedBox(height: isCompact ? 14 : 16),

                    // Quick Telemetry Bar (Pace + Depth Meter)
                    _ModeTelemetryStrip(mode: mode, isCompact: isCompact),
                    SizedBox(height: isCompact ? 14 : 16),

                    Divider(
                      height: 1,
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                    SizedBox(height: isCompact ? 12 : 14),

                    Text(
                      'HOW THIS MODE WORKS:',
                      style: TextStyle(
                        color: AppColors.darkPalette.textSecondary,
                        fontSize: isCompact ? 10 : 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Exact Mode Bullet Points
                    ...mode.specs.map((spec) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(top: 2.5),
                              width: isCompact ? 15 : 16,
                              height: isCompact ? 15 : 16,
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.18),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.check_rounded,
                                size: isCompact ? 10 : 11,
                                color: accent,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: spec.label,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: isCompact ? 12.5 : 13,
                                      ),
                                    ),
                                    TextSpan(
                                      text: spec.body,
                                      style: TextStyle(
                                        color: AppColors.slate300,
                                        fontSize: isCompact ? 12.5 : 13,
                                      ),
                                    ),
                                  ],
                                ),
                                style: const TextStyle(height: 1.45),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),

                // Best For Footer Chip
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(
                        alpha: isElevated ? 0.12 : 0.07,
                      ),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: accent.withValues(
                          alpha: isElevated ? 0.35 : 0.18,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 13.5,
                          color: accent,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            'Best for: ${mode.bestFor}',
                            style: TextStyle(
                              color: isElevated
                                  ? Colors.white
                                  : AppColors.slate300,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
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

class _ModeTelemetryStrip extends StatelessWidget {
  final _LearningModeConfig mode;
  final bool isCompact;

  const _ModeTelemetryStrip({required this.mode, required this.isCompact});

  @override
  Widget build(BuildContext context) {
    final Color accent = mode.color;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 10 : 12,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.035),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.schedule_rounded, size: 13, color: accent),
                  const SizedBox(width: 5),
                  Text(
                    '${mode.stepsStat} • ${mode.durationStat}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(5, (idx) {
                      final bool filled = idx < mode.depthLevel;
                      return Container(
                        width: 10,
                        height: 4,
                        margin: EdgeInsets.only(right: idx < 4 ? 3 : 0),
                        decoration: BoxDecoration(
                          color: filled
                              ? accent
                              : Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(9999),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    mode.depthLabel,
                    style: TextStyle(
                      color: AppColors.slate400,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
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
}

class _CalibrationDialCell extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color accent;

  const _CalibrationDialCell({
    required this.icon,
    required this.title,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          accent.withValues(alpha: 0.025),
          const Color(0xFF0A0B14),
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, size: 12.5, color: accent),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.slate400,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelConnector extends StatelessWidget {
  final Color leftColor;
  final Color rightColor;
  final bool isHighlighted;
  final double width;

  const _LevelConnector({
    required this.leftColor,
    required this.rightColor,
    required this.isHighlighted,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 20,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: width,
          height: isHighlighted ? 2.0 : 1.5,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9999),
            gradient: LinearGradient(
              colors: [
                leftColor.withValues(alpha: isHighlighted ? 0.72 : 0.28),
                rightColor.withValues(alpha: isHighlighted ? 0.72 : 0.28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TryInPreviewButton extends StatefulWidget {
  final Color accent;
  final VoidCallback onTap;

  const _TryInPreviewButton({
    required this.accent,
    required this.onTap,
  });

  @override
  State<_TryInPreviewButton> createState() => _TryInPreviewButtonState();
}

class _TryInPreviewButtonState extends State<_TryInPreviewButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final Color accent = widget.accent;

    return Semantics(
      button: true,
      label: 'Try this setup in Live Workspace Preview',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        opaque: true,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            mouseCursor: SystemMouseCursors.click,
            borderRadius: BorderRadius.circular(9999),
            splashColor: accent.withValues(alpha: 0.24),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: _isHovered ? 0.24 : 0.14),
                borderRadius: BorderRadius.circular(9999),
                border: Border.all(
                  color: accent.withValues(alpha: _isHovered ? 0.85 : 0.50),
                  width: 1.1,
                ),
                boxShadow: _isHovered
                    ? [
                        BoxShadow(
                          color: accent.withValues(alpha: 0.22),
                          blurRadius: 12,
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Try in Preview',
                    style: TextStyle(
                      color: _isHovered ? Colors.white : accent,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.1,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Icon(
                    Icons.north_rounded,
                    size: 13,
                    color: _isHovered ? Colors.white : accent,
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

/// Lays out children in an equal-width horizontal row where every child matches
/// the real laid-out height of the tallest sibling, avoiding `IntrinsicHeight`
/// dry-measure vs layout wrapping mismatches across web fonts and text scaling.
class _EqualHeightDesktopRow extends MultiChildRenderObjectWidget {
  final double gap;

  const _EqualHeightDesktopRow({
    required this.gap,
    required super.children,
  });

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderEqualHeightDesktopRow(gap);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderEqualHeightDesktopRow renderObject,
  ) {
    renderObject.gap = gap;
  }
}

class _EqualHeightRowParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderEqualHeightDesktopRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _EqualHeightRowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _EqualHeightRowParentData> {
  double _gap;

  _RenderEqualHeightDesktopRow(this._gap);

  double get gap => _gap;
  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _EqualHeightRowParentData) {
      child.parentData = _EqualHeightRowParentData();
    }
  }

  double _cardWidthFor(double totalWidth) {
    if (childCount == 0) return 0.0;
    return ((totalWidth - (_gap * (childCount - 1))) / childCount)
        .floorToDouble()
        .clamp(0.0, double.infinity);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    if (childCount == 0) return constraints.constrain(Size.zero);
    final double cardWidth = _cardWidthFor(constraints.maxWidth);
    final BoxConstraints childConstraints = BoxConstraints(
      minWidth: cardWidth,
      maxWidth: cardWidth,
      minHeight: 0.0,
      maxHeight: double.infinity,
    );
    double maxHeight = 0.0;
    RenderBox? child = firstChild;
    while (child != null) {
      maxHeight = math.max(
        maxHeight,
        child.getDryLayout(childConstraints).height,
      );
      child = childAfter(child);
    }
    return Size(constraints.maxWidth, constraints.constrainHeight(maxHeight));
  }

  @override
  void performLayout() {
    if (childCount == 0) {
      size = constraints.constrain(Size.zero);
      return;
    }

    final double totalWidth = constraints.maxWidth;
    final double cardWidth = _cardWidthFor(totalWidth);

    // Pass 1: Measure real laid-out height of each card without height cap.
    final BoxConstraints naturalConstraints = BoxConstraints(
      minWidth: cardWidth,
      maxWidth: cardWidth,
      minHeight: 0.0,
      maxHeight: double.infinity,
    );

    double maxHeight = 0.0;
    RenderBox? child = firstChild;
    while (child != null) {
      child.layout(naturalConstraints, parentUsesSize: true);
      maxHeight = math.max(maxHeight, child.size.height);
      child = childAfter(child);
    }

    // Pass 2: Stretch shorter cards to match the tallest card's exact height.
    final double finalHeight = constraints.constrainHeight(maxHeight);
    final BoxConstraints stretchedConstraints = BoxConstraints.tightFor(
      width: cardWidth,
      height: finalHeight,
    );

    final double totalUsedWidth =
        (cardWidth * childCount) + (_gap * (childCount - 1));
    double dx = math.max(0.0, (totalWidth - totalUsedWidth) / 2.0);

    child = firstChild;
    while (child != null) {
      if ((child.size.height - finalHeight).abs() > 0.01) {
        child.layout(stretchedConstraints, parentUsesSize: true);
      }
      final _EqualHeightRowParentData childParentData =
          child.parentData! as _EqualHeightRowParentData;
      childParentData.offset = Offset(dx, 0.0);
      dx += cardWidth + _gap;
      child = childAfter(child);
    }

    size = Size(totalWidth, finalHeight);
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
