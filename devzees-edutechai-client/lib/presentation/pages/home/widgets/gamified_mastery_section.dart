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
  final String eyebrowBadge;
  final String title;
  final String description;

  const _GamificationTileItem({
    required this.icon,
    required this.accentColor,
    required this.eyebrowBadge,
    required this.title,
    required this.description,
  });
}

/// Metric summary pill displayed in the XP Economy strip.
class _XpEconomyPillData {
  final IconData icon;
  final String label;
  final Color color;

  const _XpEconomyPillData({
    required this.icon,
    required this.label,
    required this.color,
  });
}

/// Redesigned `GAMIFICATION & REWARDS` showcase section on the homepage.
///
/// Follows EduTech AI's obsidian glass aesthetic (`#090A14` glass surfaces,
/// top specular highlights, `#1F6CFA` -> `#C839F6` primary gradient, and
/// semantic electric accents) across all [Responsive] tiers:
/// - `isMobile` (`< 768px`): Stacked studio showcase + compact selector cards
/// - `isTablet` (`768px..1023px`): Stacked wide showcase + balanced selector cards
/// - `isDesktop` (`1024px..1439px`) & `isLargeDesktop` (`>= 1440px`):
///   Equal-height 5:7 Split Command Stage without `FittedBox` scaling distortion.
class GamifiedMasterySection extends StatefulWidget {
  const GamifiedMasterySection({super.key});

  @override
  State<GamifiedMasterySection> createState() => _GamifiedMasterySectionState();
}

class _GamifiedMasterySectionState extends State<GamifiedMasterySection>
    with SingleTickerProviderStateMixin {
  static const List<_GamificationTileItem> _tiles = [
    _GamificationTileItem(
      icon: Icons.local_fire_department_rounded,
      accentColor: Color(0xFFEF4444),
      eyebrowBadge: 'UP TO +100% XP',
      title: 'Streak Multipliers (+10% Daily XP Boost)',
      description:
          'Build an unstoppable daily habit. Consecutive study days add +10% bonus XP on completed steps (up to 10 days).',
    ),
    _GamificationTileItem(
      icon: Icons.bolt_rounded,
      accentColor: AppColors.blueLight,
      eyebrowBadge: '+70 XP / QUIZ',
      title: 'Instant Quiz Feedback (+10 XP Accuracy Bonus)',
      description:
          'Test your comprehension at every step with 3-question quizzes, immediate rationales, and +10 XP bonus for 3/3 accuracy.',
    ),
    _GamificationTileItem(
      icon: Icons.military_tech_rounded,
      accentColor: AppColors.emerald,
      eyebrowBadge: '0 – 1,000 XP',
      title: '10-Level Mastery Ladder',
      description:
          'Advance from Curious Explorer (Level 1) to Grand Sage (Level 10) by conquering milestones across every subject.',
    ),
    _GamificationTileItem(
      icon: Icons.emoji_events_rounded,
      accentColor: AppColors.accentAmber,
      eyebrowBadge: 'BRONZE → DIAMOND',
      title: '6-Tier Prestige Trophy Vault',
      description:
          'Unlock 3D honorary crests from Bronze to Diamond as you complete journeys, maintain streaks, and master quizzes.',
    ),
  ];

  static const List<_XpEconomyPillData> _economyPills = [
    _XpEconomyPillData(
      icon: Icons.check_circle_rounded,
      label: '+10 XP / STEP',
      color: AppColors.emerald,
    ),
    _XpEconomyPillData(
      icon: Icons.quiz_rounded,
      label: '+20 XP / QUIZ ANSWER',
      color: AppColors.blueLight,
    ),
    _XpEconomyPillData(
      icon: Icons.verified_rounded,
      label: '+10 XP 3/3 BONUS',
      color: AppColors.purpleLight,
    ),
    _XpEconomyPillData(
      icon: Icons.local_fire_department_rounded,
      label: '+10% / STREAK DAY',
      color: Color(0xFFEF4444),
    ),
    _XpEconomyPillData(
      icon: Icons.military_tech_rounded,
      label: '10 MASTERY RANKS',
      color: AppColors.emerald,
    ),
    _XpEconomyPillData(
      icon: Icons.emoji_events_rounded,
      label: '6 PRESTIGE TROPHIES',
      color: AppColors.accentAmber,
    ),
  ];

  late final AnimationController _entranceController;
  int _currentIndex = 0;
  int _slideReplayToken = 0;
  Timer? _sliderTimer;
  bool _isSliderHovered = false;
  bool _isCardsHovered = false;
  bool _hasEnteredViewport = false;
  ScrollPosition? _scrollPosition;
  double _screenHeight = 1000.0;

  bool get _shouldPauseRotation => _isSliderHovered || _isCardsHovered;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..forward();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkVisibility());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _screenHeight = MediaQuery.maybeSizeOf(context)?.height ?? 1000.0;
    final newPosition = Scrollable.maybeOf(context)?.position;
    if (newPosition != _scrollPosition) {
      _scrollPosition?.removeListener(_checkVisibility);
      _scrollPosition = newPosition;
      _scrollPosition?.addListener(_checkVisibility);
    }
    if (!_hasEnteredViewport) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkVisibility());
    }
  }

  void _checkVisibility() {
    if (_hasEnteredViewport || !mounted) return;
    final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.hasSize) return;
    final position = renderBox.localToGlobal(Offset.zero);
    final double sectionBottom = position.dy + renderBox.size.height;
    // Trigger once the showcase is clearly inside the viewport (after
    // ScrollFadeIn has revealed the section, not at the bottom edge).
    if (sectionBottom > 40.0 && position.dy < _screenHeight * 0.68) {
      setState(() {
        _hasEnteredViewport = true;
      });
      _startSliderTimer();
      _scrollPosition?.removeListener(_checkVisibility);
    }
  }

  @override
  void deactivate() {
    _scrollPosition?.removeListener(_checkVisibility);
    super.deactivate();
  }

  void _startSliderTimer() {
    _sliderTimer?.cancel();
    _sliderTimer = Timer.periodic(const Duration(seconds: 7), (timer) {
      if (!mounted || _shouldPauseRotation) return;
      setState(() {
        _currentIndex = (_currentIndex + 1) % _tiles.length;
      });
    });
  }

  void _onTileSelected(int index) {
    setState(() {
      _hasEnteredViewport = true;
      if (_currentIndex == index) {
        _slideReplayToken++;
      } else {
        _currentIndex = index;
      }
    });
    _startSliderTimer();
  }

  void _navigateSlide(int direction) {
    setState(() {
      _hasEnteredViewport = true;
      _currentIndex =
          (_currentIndex + direction + _tiles.length) % _tiles.length;
    });
    _startSliderTimer();
  }

  void _onMockupInteraction() {
    // Reset auto-rotation timer whenever the user interacts inside a studio slide
    _startSliderTimer();
  }

  @override
  void dispose() {
    _scrollPosition?.removeListener(_checkVisibility);
    _sliderTimer?.cancel();
    _entranceController.dispose();
    super.dispose();
  }

  Animation<double> _intervalCurve(double begin, double end) {
    return CurvedAnimation(
      parent: _entranceController,
      curve: Interval(begin, end, curve: Curves.easeOutCubic),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);
    final bool isTablet = Responsive.isTablet(context);
    final bool isDesktop = Responsive.isDesktop(context);
    final bool isLargeDesktop = Responsive.isLargeDesktop(context);
    final double stageGap = isLargeDesktop ? 28.0 : 22.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // 1. Section Header & Subtitle
        _EntranceSlideFade(
          animation: _intervalCurve(0.0, 0.55),
          offset: const Offset(0, 18),
          child: Center(
            child: _buildSectionHeader(
              context,
              isMobile: isMobile,
              isTablet: isTablet,
            ),
          ),
        ),
        SizedBox(height: isMobile ? 18 : 24),

        // 2. Compact XP Economy Summary Strip
        _EntranceSlideFade(
          animation: _intervalCurve(0.15, 0.70),
          offset: const Offset(0, 14),
          child: _buildXpEconomyStrip(isMobile: isMobile),
        ),
        SizedBox(height: isMobile ? 24 : (isTablet ? 32 : 38)),

        // 3. Responsive Split Command Stage
        if (isDesktop)
          Stack(
            clipBehavior: Clip.none,
            children: [
              // Base Layer: Selector Cards on LEFT establish exact natural height
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 5,
                    child: _buildFeatureCardsList(
                      context,
                      isMobile: false,
                      isTablet: false,
                    ),
                  ),
                  SizedBox(width: stageGap),
                  const Expanded(flex: 7, child: SizedBox.shrink()),
                ],
              ),

              // Overlay Layer: Interactive Obsidian Glass Studio on RIGHT matches height
              Positioned.fill(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Expanded(
                      flex: 5,
                      child: IgnorePointer(child: SizedBox.shrink()),
                    ),
                    SizedBox(width: stageGap),
                    Expanded(
                      flex: 7,
                      child: _EntranceSlideFade(
                        animation: _intervalCurve(0.22, 0.92),
                        offset: const Offset(0, 22),
                        child: _buildShowcaseSlider(
                          context,
                          isMobile: false,
                          isTablet: false,
                          isLargeDesktop: isLargeDesktop,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          )
        else ...[
          _EntranceSlideFade(
            animation: _intervalCurve(0.20, 0.85),
            offset: const Offset(0, 18),
            child: _buildShowcaseSlider(
              context,
              isMobile: isMobile,
              isTablet: isTablet,
              isLargeDesktop: false,
            ),
          ),
          SizedBox(height: isMobile ? 18 : 22),
          _buildFeatureCardsList(
            context,
            isMobile: isMobile,
            isTablet: isTablet,
          ),
        ],
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // SECTION HEADER & XP ECONOMY STRIP
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildSectionHeader(
    BuildContext context, {
    required bool isMobile,
    required bool isTablet,
  }) {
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
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isTablet ? 680 : 800),
          child: Text(
            'Traditional learning apps rely on hollow notifications. EduTechAI keeps you genuinely motivated with interactive quizzes, streak multipliers, 10 progressive mastery levels, and prestige trophies.',
            textAlign: TextAlign.center,
            style: AppTextStyles.body1.copyWith(
              color: const Color(0xFF94A3B8),
              fontSize: isMobile ? 14.5 : (isTablet ? 16 : 17),
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildXpEconomyStrip({required bool isMobile}) {
    if (isMobile) {
      final int rowCount = (_economyPills.length / 2).ceil();
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(rowCount, (rowIndex) {
          final int leftIdx = rowIndex * 2;
          final int rightIdx = leftIdx + 1;
          return Padding(
            padding: EdgeInsets.only(bottom: rowIndex < rowCount - 1 ? 8 : 0),
            child: Row(
              children: [
                Expanded(
                  child: _buildEconomyPillChip(
                    _economyPills[leftIdx],
                    isMobile: true,
                    expand: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: rightIdx < _economyPills.length
                      ? _buildEconomyPillChip(
                          _economyPills[rightIdx],
                          isMobile: true,
                          expand: true,
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          );
        }),
      );
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: _economyPills
          .map((pill) => _buildEconomyPillChip(pill, isMobile: false))
          .toList(),
    );
  }

  Widget _buildEconomyPillChip(
    _XpEconomyPillData pill, {
    required bool isMobile,
    bool expand = false,
  }) {
    final rowContent = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(pill.icon, color: pill.color, size: isMobile ? 11.5 : 12.5),
        const SizedBox(width: 5),
        Text(
          pill.label,
          maxLines: 1,
          style: TextStyle(
            color: pill.color,
            fontSize: isMobile ? 9.0 : 9.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );

    return Container(
      constraints: expand ? const BoxConstraints(minHeight: 30) : null,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 9 : 11,
        vertical: isMobile ? 5 : 5,
      ),
      decoration: BoxDecoration(
        color: pill.color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: pill.color.withValues(alpha: 0.30)),
      ),
      child: expand
          ? Center(
              child: FittedBox(fit: BoxFit.scaleDown, child: rowContent),
            )
          : rowContent,
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // RIGHT PANEL (DESKTOP) / TOP (MOBILE & TABLET): OBSIDIAN GLASS STUDIO STAGE
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildShowcaseSlider(
    BuildContext context, {
    required bool isMobile,
    required bool isTablet,
    required bool isLargeDesktop,
  }) {
    final _GamificationTileItem activeTile = _tiles[_currentIndex];
    final bool isDesktop = Responsive.isDesktop(context);
    final double studioPadding = isMobile
        ? 14
        : (isTablet ? 20 : (isLargeDesktop ? 24 : 20));

    final Widget mockupWidget = GamificationMockupContent(
      activeIndex: _currentIndex,
      accentColor: activeTile.accentColor,
      isCompact: isMobile,
      isVisible: _hasEnteredViewport,
      replayToken: _slideReplayToken,
      onInteraction: _onMockupInteraction,
    );

    final Widget stageBody = Padding(
      padding: EdgeInsets.all(studioPadding),
      child: Column(
        mainAxisSize: isDesktop ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isDesktop)
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Center(child: mockupWidget),
                    ),
                  );
                },
              ),
            )
          else
            mockupWidget,
          SizedBox(height: isMobile ? 12 : 14),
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
        child: AnimatedScale(
          scale: _isSliderHovered ? 1.008 : 1.0,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            width: double.infinity,
            height: isDesktop ? double.infinity : null,
            decoration: BoxDecoration(
              color: const Color(0xE0090A14),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: activeTile.accentColor.withValues(
                  alpha: _isSliderHovered ? 0.65 : 0.34,
                ),
                width: 1.25,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.52),
                  blurRadius: 36,
                  offset: const Offset(0, 14),
                ),
                BoxShadow(
                  color: activeTile.accentColor.withValues(
                    alpha: _isSliderHovered ? 0.20 : 0.10,
                  ),
                  blurRadius: _isSliderHovered ? 30 : 20,
                  spreadRadius: -4,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(21),
              child: Stack(
                children: [
                  // Subtle dot-grid studio texture
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _DotMatrixPainter(
                          color: Colors.white.withValues(alpha: 0.035),
                        ),
                      ),
                    ),
                  ),
                  stageBody,
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (!isDesktop) {
      return Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isTablet ? 720 : 620),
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
        SelectionContainer.disabled(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(_tiles.length, (index) {
              final bool isActive = index == _currentIndex;
              final Color dotColor = _tiles[index].accentColor;
              return GestureDetector(
                onTap: () => _onTileSelected(index),
                behavior: HitTestBehavior.opaque,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  opaque: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutCubic,
                      width: isActive ? 28 : 8,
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

  // ═══════════════════════════════════════════════════════════════════════════
  // LEFT PANEL (DESKTOP) / BOTTOM (MOBILE & TABLET): 4 SELECTOR CARDS
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildFeatureCardsList(
    BuildContext context, {
    required bool isMobile,
    required bool isTablet,
  }) {
    final double bottomSpacing = isMobile ? 10 : 12;

    final Widget cardsColumn = MouseRegion(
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
          final double start = 0.24 + (index * 0.08);
          final double end = (start + 0.45).clamp(0.0, 1.0);

          return _EntranceSlideFade(
            animation: _intervalCurve(start, end),
            offset: const Offset(-14, 0),
            child: Padding(
              padding: EdgeInsets.only(
                bottom: index == _tiles.length - 1 ? 0 : bottomSpacing,
              ),
              child: _HighlightableFeatureCard(
                index: index,
                icon: item.icon,
                iconColor: item.accentColor,
                eyebrowBadge: item.eyebrowBadge,
                title: item.title,
                description: item.description,
                isSelected: isSelected,
                onTap: () => _onTileSelected(index),
              ),
            ),
          );
        }),
      ),
    );

    if (isTablet) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: cardsColumn,
        ),
      );
    }

    return cardsColumn;
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// ENTRANCE ANIMATION & STUDIO TEXTURE HELPERS
// ═════════════════════════════════════════════════════════════════════════════

class _EntranceSlideFade extends StatelessWidget {
  final Animation<double> animation;
  final Offset offset;
  final Widget child;

  const _EntranceSlideFade({
    required this.animation,
    required this.offset,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final double t = animation.value;
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(offset.dx * (1.0 - t), offset.dy * (1.0 - t)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class _DotMatrixPainter extends CustomPainter {
  final Color color;

  const _DotMatrixPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const double step = 22.0;
    for (double x = 14.0; x < size.width; x += step) {
      for (double y = 14.0; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotMatrixPainter oldDelegate) =>
      oldDelegate.color != color;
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

    return SelectionContainer.disabled(
      child: MouseRegion(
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
              padding: const EdgeInsets.all(6.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isHovered
                    ? widget.accentColor.withValues(alpha: 0.22)
                    : Colors.white.withValues(alpha: emphasized ? 0.09 : 0.05),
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
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// OBSIDIAN GLASS SELECTOR FEATURE CARD
// ═════════════════════════════════════════════════════════════════════════════

class _HighlightableFeatureCard extends StatefulWidget {
  final int index;
  final IconData icon;
  final Color iconColor;
  final String eyebrowBadge;
  final String title;
  final String description;
  final bool isSelected;
  final VoidCallback onTap;

  const _HighlightableFeatureCard({
    required this.index,
    required this.icon,
    required this.iconColor,
    required this.eyebrowBadge,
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

    return SelectionContainer.disabled(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        opaque: true,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              gradient: widget.isSelected
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color.alphaBlend(
                          widget.iconColor.withValues(alpha: 0.16),
                          const Color(0xEB0B0D18),
                        ),
                        Color.alphaBlend(
                          widget.iconColor.withValues(alpha: 0.05),
                          const Color(0xE6090A14),
                        ),
                      ],
                    )
                  : null,
              color: widget.isSelected
                  ? null
                  : (_isHovered
                        ? Color.alphaBlend(
                            widget.iconColor.withValues(alpha: 0.06),
                            const Color(0xE0090A14),
                          )
                        : const Color(0xE0090A14)),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: widget.isSelected
                    ? widget.iconColor.withValues(alpha: 0.72)
                    : (_isHovered
                          ? widget.iconColor.withValues(alpha: 0.40)
                          : Colors.white.withValues(alpha: 0.08)),
                width: widget.isSelected ? 1.5 : 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: highlighted ? 0.48 : 0.30,
                  ),
                  blurRadius: highlighted ? 22 : 12,
                  offset: const Offset(0, 6),
                ),
                if (widget.isSelected)
                  BoxShadow(
                    color: widget.iconColor.withValues(alpha: 0.18),
                    blurRadius: 22,
                    spreadRadius: -4,
                  )
                else if (_isHovered)
                  BoxShadow(
                    color: widget.iconColor.withValues(alpha: 0.09),
                    blurRadius: 16,
                    spreadRadius: -4,
                  ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Stack(
                children: [
                  // Top Specular Highlight Hairline on Selection
                  if (widget.isSelected)
                    Positioned(
                      top: 0,
                      left: 24,
                      right: 24,
                      child: Container(
                        height: 1.5,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              widget.iconColor.withValues(alpha: 0.0),
                              widget.iconColor.withValues(alpha: 0.85),
                              Colors.white.withValues(alpha: 0.70),
                              widget.iconColor.withValues(alpha: 0.85),
                              widget.iconColor.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // Card Content
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 14 : 18,
                      vertical: isMobile ? 12 : 14,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Illuminated Obsidian Icon Badge
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          width: isMobile ? 38 : 42,
                          height: isMobile ? 38 : 42,
                          decoration: BoxDecoration(
                            gradient: widget.isSelected
                                ? LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      widget.iconColor.withValues(alpha: 0.34),
                                      widget.iconColor.withValues(alpha: 0.16),
                                    ],
                                  )
                                : null,
                            color: widget.isSelected
                                ? null
                                : (_isHovered
                                      ? widget.iconColor.withValues(alpha: 0.16)
                                      : widget.iconColor.withValues(
                                          alpha: 0.10,
                                        )),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: widget.isSelected
                                  ? widget.iconColor.withValues(alpha: 0.85)
                                  : (_isHovered
                                        ? widget.iconColor.withValues(
                                            alpha: 0.55,
                                          )
                                        : widget.iconColor.withValues(
                                            alpha: 0.24,
                                          )),
                              width: widget.isSelected ? 1.35 : 1.0,
                            ),
                            boxShadow: widget.isSelected
                                ? [
                                    BoxShadow(
                                      color: widget.iconColor.withValues(
                                        alpha: 0.32,
                                      ),
                                      blurRadius: 12,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Icon(
                            widget.icon,
                            color: widget.isSelected
                                ? Color.lerp(
                                    widget.iconColor,
                                    Colors.white,
                                    0.45,
                                  )
                                : widget.iconColor,
                            size: isMobile ? 19 : 21,
                          ),
                        ),
                        SizedBox(width: isMobile ? 12 : 15),

                        // Eyebrow Pill, Title, Description
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: widget.iconColor.withValues(
                                    alpha: widget.isSelected ? 0.18 : 0.10,
                                  ),
                                  borderRadius: BorderRadius.circular(9999),
                                  border: Border.all(
                                    color: widget.iconColor.withValues(
                                      alpha: widget.isSelected ? 0.62 : 0.28,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (widget.isSelected) ...[
                                      Container(
                                        width: 5.5,
                                        height: 5.5,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: widget.iconColor,
                                          boxShadow: [
                                            BoxShadow(
                                              color: widget.iconColor
                                                  .withValues(alpha: 0.80),
                                              blurRadius: 5,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                    ],
                                    Text(
                                      widget.eyebrowBadge,
                                      style: TextStyle(
                                        color: widget.isSelected
                                            ? Color.lerp(
                                                widget.iconColor,
                                                Colors.white,
                                                0.30,
                                              )
                                            : widget.iconColor,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 5.5),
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
                              const SizedBox(height: 3.5),
                              Text(
                                widget.description,
                                style: TextStyle(
                                  color: widget.isSelected
                                      ? const Color(0xFFE2E8F0)
                                      : const Color(0xFF94A3B8),
                                  fontSize: isMobile ? 11.8 : 12.4,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Tactile Right Indicator Pill
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          width: isMobile ? 26 : 28,
                          height: isMobile ? 26 : 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: widget.isSelected
                                ? widget.iconColor.withValues(alpha: 0.20)
                                : (_isHovered
                                      ? Colors.white.withValues(alpha: 0.06)
                                      : Colors.white.withValues(alpha: 0.03)),
                            border: Border.all(
                              color: widget.isSelected
                                  ? widget.iconColor.withValues(alpha: 0.65)
                                  : Colors.white.withValues(
                                      alpha: _isHovered ? 0.18 : 0.08,
                                    ),
                            ),
                            boxShadow: widget.isSelected
                                ? [
                                    BoxShadow(
                                      color: widget.iconColor.withValues(
                                        alpha: 0.28,
                                      ),
                                      blurRadius: 8,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Icon(
                            Icons.chevron_right_rounded,
                            color: widget.isSelected
                                ? Color.lerp(
                                    widget.iconColor,
                                    Colors.white,
                                    0.40,
                                  )
                                : Colors.white.withValues(
                                    alpha: _isHovered ? 0.65 : 0.28,
                                  ),
                            size: isMobile ? 17 : 18,
                          ),
                        ),
                      ],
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
