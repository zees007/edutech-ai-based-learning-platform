import 'dart:async';
import 'package:flutter/material.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/core/theme/text_styles.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/gamification_showcase_mockups.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/section_badge_pill.dart';
import 'package:devzees_edutechai_client/presentation/widgets/gradient_text.dart';

/// Metadata definition for each gamification feature tile & live UI slide.
class _GamificationTileItem {
  final IconData icon;
  final Color accentColor;
  final String title;
  final String description;

  const _GamificationTileItem({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.description,
  });
}

/// Gamified Mastery Ladder section showcasing EduTech AI's motivation loop.
///
/// Features:
/// - Centered Header with 'GAMIFICATION & REWARDS' badge, gradient headline,
///   and motivational subtitle
/// - Two-panel responsive layout:
///   - Desktop (>= 960px): Side-by-side with 4 interactive feature cards on the
///     LEFT (flex: 4) and live animated Flutter UI mockup showcase on the RIGHT
///     (flex: 7) matched to the cards' height
///   - Mobile/Tablet (< 960px): Vertically stacked showcase on top, cards below
/// - Interactive controls: clicking any card, indicator pill, or prev/next
///   chevron navigates immediately and pauses auto-rotation on hover.
class GamifiedMasterySection extends StatefulWidget {
  const GamifiedMasterySection({super.key});

  @override
  State<GamifiedMasterySection> createState() => _GamifiedMasterySectionState();
}

class _GamifiedMasterySectionState extends State<GamifiedMasterySection> {
  static const List<_GamificationTileItem> _tiles = [
    _GamificationTileItem(
      icon: Icons.trending_up_rounded,
      accentColor: AppColors.accentAmber,
      title: 'Streak Multipliers (+10% Daily XP Boost)',
      description:
          'Build an unstoppable daily habit. Consecutive study days add +10% bonus XP on completed steps (up to 10 days).',
    ),
    _GamificationTileItem(
      icon: Icons.bolt_rounded,
      accentColor: AppColors.blueLight,
      title: 'Instant Quiz Feedback (+10 XP Accuracy Bonus)',
      description:
          'Test your comprehension at every step with 3-question quizzes, immediate rationales, and +10 XP bonus for 3/3 accuracy.',
    ),
    _GamificationTileItem(
      icon: Icons.military_tech_rounded,
      accentColor: AppColors.purpleLight,
      title: '10-Level Mastery Ladder',
      description:
          'Advance from Curious Explorer (Level 1) to Grand Sage (Level 10) by conquering milestones across every subject.',
    ),
    _GamificationTileItem(
      icon: Icons.download_for_offline_rounded,
      accentColor: AppColors.emerald,
      title: 'PDF, Interactive HTML & Markdown Export',
      description:
          'Own your knowledge forever. Export full sessions as clean Markdown (.md), standalone HTML, or styled PDFs with formulas and video links.',
    ),
  ];

  int _currentIndex = 0;
  Timer? _sliderTimer;
  bool _isSliderHovered = false;
  bool _isCardsHovered = false;

  bool get _shouldPauseRotation => _isSliderHovered || _isCardsHovered;

  @override
  void initState() {
    super.initState();
    _startSliderTimer();
  }

  void _startSliderTimer() {
    _sliderTimer?.cancel();
    _sliderTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!mounted || _shouldPauseRotation) return;
      setState(() {
        _currentIndex = (_currentIndex + 1) % _tiles.length;
      });
    });
  }

  void _onTileSelected(int index) {
    if (_currentIndex == index) {
      _startSliderTimer();
      return;
    }
    setState(() {
      _currentIndex = index;
    });
    _startSliderTimer();
  }

  void _navigateSlide(int direction) {
    setState(() {
      _currentIndex =
          (_currentIndex + direction + _tiles.length) % _tiles.length;
    });
    _startSliderTimer();
  }

  @override
  void dispose() {
    _sliderTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = Responsive.isMobile(context);
    final bool isDesktop = screenWidth >= 960;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Center(child: _buildSectionHeader(context, isMobile: isMobile)),
        SizedBox(height: isMobile ? 32 : 48),
        if (isDesktop)
          Stack(
            clipBehavior: Clip.none,
            children: [
              // Base Layer: Feature Cards on the LEFT define the natural section height
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 4,
                    child: _buildFeatureCardsList(context, isMobile: false),
                  ),
                  const SizedBox(width: 24),
                  const Expanded(flex: 7, child: SizedBox.shrink()),
                ],
              ),

              // Overlay Layer: Live UI Mockup Showcase on the RIGHT matches exact card height
              Positioned.fill(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Expanded(
                      flex: 4,
                      child: IgnorePointer(child: SizedBox.shrink()),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 7,
                      child: _buildShowcaseSlider(context, isMobile: false),
                    ),
                  ],
                ),
              ),
            ],
          )
        else ...[
          _buildShowcaseSlider(context, isMobile: isMobile),
          const SizedBox(height: 24),
          _buildFeatureCardsList(context, isMobile: isMobile),
        ],
      ],
    );
  }

  // ═════════════════════════════════════════════════════════════════════════════
  // SECTION HEADER
  // ═════════════════════════════════════════════════════════════════════════════

  Widget _buildSectionHeader(BuildContext context, {required bool isMobile}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SectionBadgePill(
          label: 'GAMIFICATION & REWARDS',
          dotColor: AppColors.accentAmber,
        ),
        const SizedBox(height: 18),
        GradientText(
          'Gamified Mastery Ladders That Make Hard Subjects Addictive',
          style: (isMobile ? AppTextStyles.h3 : AppTextStyles.h2).copyWith(
            fontWeight: FontWeight.w900,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Text(
            'Traditional learning apps rely on hollow notifications. EduTechAI keeps you genuinely motivated with interactive quizzes, streak multipliers, 10 progressive mastery levels, and zero lock-in exports.',
            textAlign: TextAlign.center,
            style: AppTextStyles.body1.copyWith(
              color: const Color(0xFF94A3B8),
              fontSize: isMobile ? 15 : 17,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }

  // ═════════════════════════════════════════════════════════════════════════════
  // RIGHT PANEL (DESKTOP) / TOP (MOBILE): LIVE UI MOCKUP SHOWCASE SLIDER
  // ═════════════════════════════════════════════════════════════════════════════

  Widget _buildShowcaseSlider(BuildContext context, {required bool isMobile}) {
    final _GamificationTileItem activeTile = _tiles[_currentIndex];
    final bool isDesktop = MediaQuery.of(context).size.width >= 960;

    final Widget stageBody = Padding(
      padding: EdgeInsets.all(isMobile ? 16 : 22),
      child: Column(
        mainAxisSize: isDesktop ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isDesktop)
            Expanded(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: 620,
                    child: GamificationMockupContent(
                      activeIndex: _currentIndex,
                      accentColor: activeTile.accentColor,
                      isCompact: false,
                    ),
                  ),
                ),
              ),
            )
          else
            GamificationMockupContent(
              activeIndex: _currentIndex,
              accentColor: activeTile.accentColor,
              isCompact: isMobile,
            ),
          SizedBox(height: isMobile ? 14 : 12),
          _buildStageControls(activeTile.accentColor),
        ],
      ),
    );

    final Widget interactiveFrame = MouseRegion(
      onEnter: (_) => setState(() => _isSliderHovered = true),
      onExit: (_) => setState(() => _isSliderHovered = false),
      child: SizedBox(
        key: const Key('slider_showcase_container'),
        width: double.infinity,
        height: isDesktop ? double.infinity : null,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Soft ambient volumetric glow smoothly morphing with active tile accent color
            Positioned.fill(
              child: IgnorePointer(
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutCubic,
                    width: isMobile ? 280 : 520,
                    height: isMobile ? 220 : 360,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          activeTile.accentColor.withValues(
                            alpha: _isSliderHovered ? 0.24 : 0.16,
                          ),
                          activeTile.accentColor.withValues(alpha: 0.04),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.55, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Frosted Obsidian Glass Showcase Card
            AnimatedScale(
              scale: _isSliderHovered ? 1.012 : 1.0,
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                width: double.infinity,
                height: isDesktop ? double.infinity : null,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xF20D1020),
                      const Color(0xE8080A14),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: activeTile.accentColor.withValues(
                      alpha: _isSliderHovered ? 0.65 : 0.35,
                    ),
                    width: 1.25,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.50),
                      blurRadius: 34,
                      offset: const Offset(0, 14),
                    ),
                    BoxShadow(
                      color: activeTile.accentColor.withValues(
                        alpha: _isSliderHovered ? 0.22 : 0.12,
                      ),
                      blurRadius: _isSliderHovered ? 32 : 22,
                      spreadRadius: -4,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(21),
                  child: stageBody,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (!isDesktop) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: interactiveFrame,
        ),
      );
    }

    return interactiveFrame;
  }

  Widget _buildStageControls(Color accentColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _SliderChevronButton(
          buttonKey: const Key('slider_prev_chevron'),
          icon: Icons.chevron_left_rounded,
          accentColor: accentColor,
          isContainerHovered: _isSliderHovered,
          onTap: () => _navigateSlide(-1),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(_tiles.length, (index) {
            final bool isActive = index == _currentIndex;
            final Color dotColor = _tiles[index].accentColor;
            return GestureDetector(
              onTap: () => _onTileSelected(index),
              behavior: HitTestBehavior.opaque,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 6,
                  ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    width: isActive ? 26 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isActive
                          ? dotColor
                          : Colors.white.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(9999),
                      boxShadow: isActive
                          ? [
                              BoxShadow(
                                color: dotColor.withValues(alpha: 0.65),
                                blurRadius: 10,
                              ),
                            ]
                          : null,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        _SliderChevronButton(
          buttonKey: const Key('slider_next_chevron'),
          icon: Icons.chevron_right_rounded,
          accentColor: accentColor,
          isContainerHovered: _isSliderHovered,
          onTap: () => _navigateSlide(1),
        ),
      ],
    );
  }

  // ═════════════════════════════════════════════════════════════════════════════
  // LEFT PANEL (DESKTOP) / BOTTOM (MOBILE): 4 HIGHLIGHTABLE FEATURE CARDS
  // ═════════════════════════════════════════════════════════════════════════════

  Widget _buildFeatureCardsList(
    BuildContext context, {
    required bool isMobile,
  }) {
    final double bottomSpacing = isMobile ? 10 : 12;

    return MouseRegion(
      onEnter: (_) => setState(() => _isCardsHovered = true),
      onExit: (_) => setState(() => _isCardsHovered = false),
      child: Column(
        key: isMobile
            ? const Key('feature_cards_column_mobile')
            : const Key('feature_cards_column_desktop'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: List.generate(_tiles.length, (index) {
          final _GamificationTileItem item = _tiles[index];
          final bool isSelected = index == _currentIndex;

          return Padding(
            padding: EdgeInsets.only(
              bottom: index == _tiles.length - 1 ? 0 : bottomSpacing,
            ),
            child: _HighlightableFeatureCard(
              icon: item.icon,
              iconColor: item.accentColor,
              title: item.title,
              description: item.description,
              isSelected: isSelected,
              onTap: () => _onTileSelected(index),
            ),
          );
        }),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// STAGE NAVIGATION CHEVRON BUTTON
// ═════════════════════════════════════════════════════════════════════════════

class _SliderChevronButton extends StatefulWidget {
  final Key buttonKey;
  final IconData icon;
  final Color accentColor;
  final bool isContainerHovered;
  final VoidCallback onTap;

  const _SliderChevronButton({
    required this.buttonKey,
    required this.icon,
    required this.accentColor,
    required this.isContainerHovered,
    required this.onTap,
  });

  @override
  State<_SliderChevronButton> createState() => _SliderChevronButtonState();
}

class _SliderChevronButtonState extends State<_SliderChevronButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final bool emphasized = _isHovered || widget.isContainerHovered;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      opaque: true,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        key: widget.buttonKey,
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 160),
          scale: _isHovered ? 1.10 : 1.0,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _isHovered
                  ? widget.accentColor.withValues(alpha: 0.20)
                  : Colors.white.withValues(alpha: emphasized ? 0.08 : 0.05),
              border: Border.all(
                color: _isHovered
                    ? widget.accentColor.withValues(alpha: 0.90)
                    : widget.accentColor.withValues(
                        alpha: emphasized ? 0.45 : 0.22,
                      ),
              ),
              boxShadow: _isHovered
                  ? [
                      BoxShadow(
                        color: widget.accentColor.withValues(alpha: 0.35),
                        blurRadius: 12,
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              widget.icon,
              color: emphasized
                  ? widget.accentColor
                  : Colors.white.withValues(alpha: 0.65),
              size: 19,
            ),
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// REUSABLE HIGHLIGHTABLE FEATURE TILE (SLEEK & COMPACT)
// ═════════════════════════════════════════════════════════════════════════════

/// Interactive feature card that highlights when hovered or when its
/// corresponding UI mockup slide is active.
class _HighlightableFeatureCard extends StatefulWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;
  final bool isSelected;
  final VoidCallback onTap;

  const _HighlightableFeatureCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_HighlightableFeatureCard> createState() =>
      _HighlightableFeatureCardState();
}

class _HighlightableFeatureCardState extends State<_HighlightableFeatureCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);
    final bool highlighted = widget.isSelected || _isHovered;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      opaque: true,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(
            widget.isSelected ? 3.0 : (_isHovered ? 1.5 : 0.0),
            0.0,
            0.0,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 14 : 18,
            vertical: isMobile ? 10 : 12,
          ),
          decoration: BoxDecoration(
            color: widget.isSelected
                ? widget.iconColor.withValues(alpha: 0.13)
                : (_isHovered
                      ? widget.iconColor.withValues(alpha: 0.09)
                      : const Color(0xE0090A14)),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: widget.isSelected
                  ? widget.iconColor.withValues(alpha: 0.90)
                  : (_isHovered
                        ? widget.iconColor.withValues(alpha: 0.65)
                        : Colors.white.withValues(alpha: 0.08)),
              width: widget.isSelected ? 1.5 : 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.isSelected
                    ? widget.iconColor.withValues(alpha: 0.28)
                    : (_isHovered
                          ? widget.iconColor.withValues(alpha: 0.20)
                          : Colors.black.withValues(alpha: 0.35)),
                blurRadius: highlighted ? 20 : 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Sleek Vector Icon Badge
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                width: isMobile ? 34 : 38,
                height: isMobile ? 34 : 38,
                decoration: BoxDecoration(
                  color: widget.isSelected
                      ? widget.iconColor.withValues(alpha: 0.24)
                      : (_isHovered
                          ? widget.iconColor.withValues(alpha: 0.18)
                          : widget.iconColor.withValues(alpha: 0.10)),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: widget.isSelected
                        ? widget.iconColor
                        : (_isHovered
                            ? widget.iconColor.withValues(alpha: 0.60)
                            : widget.iconColor.withValues(alpha: 0.25)),
                    width: 1.1,
                  ),
                  boxShadow: widget.isSelected
                      ? [
                          BoxShadow(
                            color: widget.iconColor.withValues(alpha: 0.35),
                            blurRadius: 10,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  widget.icon,
                  color: widget.isSelected ? Colors.white : widget.iconColor,
                  size: isMobile ? 17 : 19,
                ),
              ),
              SizedBox(width: isMobile ? 12 : 15),

              // Title and Description in a compact, sleek vertical column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isMobile ? 14.0 : 15.0,
                        fontWeight: widget.isSelected
                            ? FontWeight.w900
                            : FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.description,
                      style: TextStyle(
                        color: widget.isSelected
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFF94A3B8),
                        fontSize: isMobile ? 12.0 : 12.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              // Smooth Active Right Chevron (fixed reserved slot prevents text reflow!)
              SizedBox(
                width: isMobile ? 20 : 24,
                height: isMobile ? 20 : 24,
                child: Center(
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    opacity: widget.isSelected ? 1.0 : 0.0,
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color: widget.iconColor,
                      size: isMobile ? 20 : 22,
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
