import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/mobile_store_badges.dart';
import 'package:devzees_edutechai_client/presentation/widgets/word_by_word_reveal.dart';
import 'package:devzees_edutechai_client/presentation/widgets/gradient_text.dart';
import 'package:devzees_edutechai_client/presentation/widgets/gradient_button.dart';
import 'package:go_router/go_router.dart';

class _HeroSlideData {
  final String imagePath;
  final String eyebrow;
  final String shortLabel;
  final String headingLine1;
  final String headingHighlight;
  final String subheading;
  final bool preserveFullHeightOnDesktop;

  const _HeroSlideData({
    required this.imagePath,
    required this.eyebrow,
    required this.shortLabel,
    required this.headingLine1,
    required this.headingHighlight,
    required this.subheading,
    this.preserveFullHeightOnDesktop = true,
  });
}

/// Ultra-premium SaaS hero section with a 5-slide dynamic product showcase.
///
/// Features:
/// - 5 sequentially ordered hero visuals with directional scrim and aspect-aware framing.
/// - Responsive 4-tier + viewport-height sizing so 14-inch laptops and large desktops
///   both display the full hero above the fold without vertical scrolling.
/// - Strict left-half copy / right-half visual layout alignment on tablet & desktop.
/// - Masked editorial curtain reveal + staggered glide per slide for crisp SaaS typography.
/// - Hover-to-pause on desktop/web, prev/next + indicator pills, and mobile swipe support.
class HeroSection extends StatefulWidget {
  final VoidCallback? onExploreTap;
  final Widget? header;

  const HeroSection({
    super.key,
    this.onExploreTap,
    this.header,
  });

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection> {
  static const double _heroImageAspect = 2752.0 / 1536.0;

  int _currentSlideIndex = 0;
  bool _hasSwitchedSlide = false;
  bool _isHovered = false;
  bool _didPrecache = false;
  Timer? _bgTimer;

  static const List<_HeroSlideData> _slides = [
    _HeroSlideData(
      imagePath: 'assets/images/home/hero_01_ai_learning_workspace.jpg',
      eyebrow: 'YOUR AI LEARNING TEAM',
      shortLabel: 'AI Learning Team',
      headingLine1: 'Master Any Subject with a',
      headingHighlight: 'Team of AI Agents',
      subheading:
          'Stop skimming walls of chatbot text. EduTech AI turns any topic into a step-by-step learning journey—with personal AI tutoring, exact-moment video clips, research papers, and quizzes.',
      preserveFullHeightOnDesktop: false,
    ),
    _HeroSlideData(
      imagePath: 'assets/images/home/hero_02_milestone_tutor_workspace.jpg',
      eyebrow: 'GUIDED LEARNING WORKSPACE',
      shortLabel: 'Guided Workspace',
      headingLine1: 'Step-by-Step Roadmaps &',
      headingHighlight: 'Personal AI Tutoring',
      subheading:
          'Every topic is broken into clear milestones tailored to your level. Ask questions anytime, jump straight to exact video explanations, explore research papers, and test what you learned.',
    ),
    _HeroSlideData(
      imagePath: 'assets/images/home/hero_03_dashboard_analytics_preview.jpg',
      eyebrow: 'UNIFIED PROGRESS HUB',
      shortLabel: 'Unified Dashboard',
      headingLine1: 'One Unified Dashboard to',
      headingHighlight: 'Track Every Milestone',
      subheading:
          'See your entire learning journey in one unified dashboard—track study time, follow completed milestones, and spot tricky topics early so you know what to focus on next.',
    ),
    _HeroSlideData(
      imagePath: 'assets/images/home/hero_04_gamification_rewards.jpg',
      eyebrow: 'FUN & MOTIVATING',
      shortLabel: 'Streaks & Trophies',
      headingLine1: 'Level Up Every Day with',
      headingHighlight: 'Streaks, XP & Trophies',
      subheading:
          'Turn everyday studying into a habit you look forward to. Learn in the style that clicks for you, keep your daily streak alive, and collect trophies as you level up.',
    ),
    _HeroSlideData(
      imagePath: 'assets/images/home/hero_05_mobile_app_preview.jpg',
      eyebrow: 'LEARN ANYWHERE',
      shortLabel: 'Web, iOS & Android',
      headingLine1: 'Your AI Study Companion',
      headingHighlight: 'Across Every Device',
      subheading:
          'Start a lesson on your laptop and pick up right where you left off on iOS or Android. Study on the go, stay synced everywhere, and save clean study notes anytime.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _startBgTimer();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didPrecache) {
      _didPrecache = true;
      for (final slide in _slides) {
        precacheImage(AssetImage(slide.imagePath), context).catchError((_) {});
      }
    }
  }

  void _startBgTimer() {
    _bgTimer?.cancel();
    _bgTimer = Timer.periodic(const Duration(seconds: 6), (timer) {
      if (mounted && !_isHovered) {
        setState(() {
          _hasSwitchedSlide = true;
          _currentSlideIndex = (_currentSlideIndex + 1) % _slides.length;
        });
      }
    });
  }

  void _setSlideIndex(int index) {
    final normalized = (index % _slides.length + _slides.length) % _slides.length;
    if (_currentSlideIndex != normalized) {
      setState(() {
        _hasSwitchedSlide = true;
        _currentSlideIndex = normalized;
      });
    }
    _startBgTimer();
  }

  void _nextSlide() => _setSlideIndex(_currentSlideIndex + 1);

  void _previousSlide() => _setSlideIndex(_currentSlideIndex - 1);

  @override
  void dispose() {
    _bgTimer?.cancel();
    super.dispose();
  }

  BoxFit _getBgFit(int index, bool isDesktop, double heroAspect) {
    if (isDesktop &&
        _slides[index].preserveFullHeightOnDesktop &&
        heroAspect >= _heroImageAspect) {
      return BoxFit.fitHeight;
    }
    return BoxFit.cover;
  }

  Alignment _getBgAlignment(int index, bool isMobile) {
    if (isMobile) return Alignment.topCenter;
    if (_slides[index].preserveFullHeightOnDesktop) {
      return Alignment.centerRight;
    }
    return Alignment.topRight;
  }

  Widget _buildDynamicSlideCopy(
    _HeroSlideData slide, {
    required bool isMobile,
    required bool isTablet,
    required bool isCompactDesktop,
  }) {
    final double minCopyHeight = isMobile
        ? 210.0
        : (isTablet ? 204.0 : (isCompactDesktop ? 196.0 : 238.0));

    final double headingLine1Size = isMobile
        ? 28
        : (isTablet ? 35 : (isCompactDesktop ? 38 : 48));
    final double headingHighlightSize = isMobile
        ? 30
        : (isTablet ? 37 : (isCompactDesktop ? 40 : 50));
    final double subheadingSize = isMobile
        ? 14.5
        : (isTablet ? 15.0 : (isCompactDesktop ? 15.0 : 16.5));

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minCopyHeight),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 620),
        reverseDuration: const Duration(milliseconds: 240),
        switchInCurve: Curves.linear,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (currentChild, previousChildren) {
          return Stack(
            alignment: isMobile ? Alignment.topCenter : Alignment.topLeft,
            children: <Widget>[
              ...previousChildren,
              ?currentChild,
            ],
          );
        },
        transitionBuilder: (child, animation) {
          final isCurrent = child.key == ValueKey<int>(_currentSlideIndex);
          if (isCurrent) {
            return child;
          }
          // Outgoing slide copy softly fades out and drifts slightly upward
          final exitSlide = Tween<Offset>(
            begin: const Offset(0, -0.03),
            end: Offset.zero,
          ).animate(animation);
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: exitSlide,
              child: child,
            ),
          );
        },
        child: _EditorialSlideCopy(
          key: ValueKey<int>(_currentSlideIndex),
          slide: slide,
          isMobile: isMobile,
          isTablet: isTablet,
          isCompactDesktop: isCompactDesktop,
          headingLine1Size: headingLine1Size,
          headingHighlightSize: headingHighlightSize,
          subheadingSize: subheadingSize,
          delayEntranceSlightly: _hasSwitchedSlide,
        ),
      ),
    );
  }

  Widget _buildIndicatorPills({required bool isMobile}) {
    final pills = Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(_slides.length, (index) {
        final bool isActive = _currentSlideIndex == index;
        final slide = _slides[index];
        final pill = MouseRegion(
          cursor: SystemMouseCursors.click,
          opaque: true,
          child: GestureDetector(
            key: ValueKey<String>('hero_slide_pill_$index'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _setSlideIndex(index),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 4,
                vertical: 6,
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutCubic,
                width: isActive ? (isMobile ? 24 : 28) : (isMobile ? 7 : 8),
                height: isMobile ? 7 : 8,
                decoration: BoxDecoration(
                  gradient: isActive ? AppColors.primaryGradient : null,
                  color: isActive
                      ? null
                      : Colors.white.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(9999),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.5),
                            blurRadius: 8,
                            offset: const Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
              ),
            ),
          ),
        );

        if (isMobile) return pill;
        return Tooltip(
          message: '${index + 1}. ${slide.shortLabel}',
          waitDuration: const Duration(milliseconds: 250),
          child: pill,
        );
      }),
    );

    if (isMobile) {
      return pills;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xB8090A14),
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.40),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SliderArrowButton(
            key: const ValueKey<String>('hero_slide_prev'),
            icon: Icons.chevron_left_rounded,
            tooltip: 'Previous slide',
            onTap: _previousSlide,
          ),
          const SizedBox(width: 4),
          pills,
          const SizedBox(width: 4),
          _SliderArrowButton(
            key: const ValueKey<String>('hero_slide_next'),
            icon: Icons.chevron_right_rounded,
            tooltip: 'Next slide',
            onTap: _nextSlide,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);
    final bool isTablet = Responsive.isTablet(context);
    final bool isDesktop = Responsive.isDesktop(context);
    final bool isLargeDesktop = Responsive.isLargeDesktop(context);

    final Size viewportSize = MediaQuery.sizeOf(context);
    final double viewportWidth = viewportSize.width;
    final double viewportHeight = viewportSize.height;

    final bool isCompactDesktop =
        isDesktop && (!isLargeDesktop || viewportHeight < 820);

    final double heroMinHeight = isMobile
        ? 520.0
        : (isTablet
            ? 640.0
            : (isCompactDesktop
                ? viewportHeight.clamp(600.0, 720.0)
                : viewportHeight.clamp(760.0, 860.0)));

    final double heroAspect = viewportWidth / heroMinHeight;

    final double topMargin = isMobile
        ? 24.0
        : (isTablet ? 56.0 : (isCompactDesktop ? 26.0 : 92.0));
    final double bottomMargin = isMobile
        ? 24.0
        : (isTablet ? 56.0 : (isCompactDesktop ? 30.0 : 92.0));

    final double copyMaxWidth = isMobile
        ? 540.0
        : (isTablet
            ? math.min(480.0, viewportWidth * 0.54)
            : (isCompactDesktop
                ? math.min(500.0, viewportWidth * 0.44)
                : math.min(580.0, viewportWidth * 0.44)));

    final _HeroSlideData currentSlide = _slides[_currentSlideIndex];

    final heroContent = MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragEnd: (details) {
          final velocity = details.primaryVelocity;
          if (velocity == null) return;
          if (velocity < -250) {
            _nextSlide();
          } else if (velocity > 250) {
            _previousSlide();
          }
        },
        child: Container(
          width: double.infinity,
          color: const Color(0xFF04050C),
          constraints: BoxConstraints(minHeight: heroMinHeight),
          child: Stack(
            children: [
              // ─── 1. Full-Width Background Image Animated Carousel / Cross-Fade ───
              Positioned.fill(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    for (int i = 0; i < _slides.length; i++)
                      AnimatedOpacity(
                        key: ValueKey<String>(_slides[i].imagePath),
                        opacity: _currentSlideIndex == i ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 1400),
                        curve: Curves.easeInOutCubic,
                        child: Image.asset(
                          _slides[i].imagePath,
                          fit: _getBgFit(i, isDesktop, heroAspect),
                          alignment: _getBgAlignment(i, isMobile),
                        ),
                      ),
                  ],
                ),
              ),

              // ─── Directional Scrim Overlay (Protects Left-Half Copy, Preserves Right-Half Art) ───
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: isMobile
                        ? LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              const Color(0xFF04050C).withValues(alpha: 0.78),
                              const Color(0xFF04050C).withValues(alpha: 0.66),
                              const Color(0xFF04050C).withValues(alpha: 0.72),
                              const Color(0xFF04050C).withValues(alpha: 0.92),
                            ],
                            stops: const [0.0, 0.25, 0.70, 1.0],
                          )
                        : LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              const Color(0xFF04050C).withValues(
                                alpha: isTablet ? 0.86 : 0.96,
                              ),
                              const Color(0xFF04050C).withValues(
                                alpha: isTablet ? 0.58 : 0.56,
                              ),
                              const Color(0xFF04050C).withValues(
                                alpha: isTablet ? 0.16 : 0.10,
                              ),
                              Colors.transparent,
                            ],
                            stops: isTablet
                                ? const [0.0, 0.38, 0.58, 0.80]
                                : const [0.0, 0.36, 0.54, 1.0],
                          ),
                  ),
                ),
              ),

              // ─── Bottom Edge Fade into GlowBackground Canvas (#04050C) ───
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 72,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          const Color(0xFF04050C).withValues(alpha: 0.96),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // ─── 2. Foreground Content (Header + Dynamic Hero Copy & Anchored CTAs) ───
              SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Overlaid Header (Promo Bar & Floating Glass Navbar)
                    if (widget.header != null)
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 16.0 : (isTablet ? 28.0 : 40.0),
                          vertical: isMobile
                              ? 12.0
                              : (isCompactDesktop ? 12.0 : 20.0),
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1320),
                            child: widget.header!,
                          ),
                        ),
                      ),

                    SizedBox(height: topMargin),

                    // Hero Content (Centered on mobile; strictly left-half aligned on tablet/desktop)
                    Padding(
                      padding: EdgeInsets.only(
                        left: isMobile
                            ? 16.0
                            : (isTablet ? 28.0 : (isCompactDesktop ? 40.0 : 56.0)),
                        right: isMobile ? 16.0 : (isTablet ? 28.0 : 40.0),
                      ),
                      child: Align(
                        alignment: isMobile
                            ? Alignment.center
                            : Alignment.centerLeft,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: copyMaxWidth),
                          child: Column(
                            crossAxisAlignment: isMobile
                                ? CrossAxisAlignment.center
                                : CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Dynamic Masked Editorial Reveal per slide
                              _buildDynamicSlideCopy(
                                currentSlide,
                                isMobile: isMobile,
                                isTablet: isTablet,
                                isCompactDesktop: isCompactDesktop,
                              ),
                              SizedBox(height: isCompactDesktop ? 20 : 26),

                              // Action Buttons: Start Learning for Free & Watch a Demo
                              SpringEntranceBlock(
                                delayMs: 360,
                                durationMs: 650,
                                fromOffset: const Offset(0, 14),
                                child: Wrap(
                                  spacing: 14,
                                  runSpacing: 12,
                                  alignment: isMobile
                                      ? WrapAlignment.center
                                      : WrapAlignment.start,
                                  crossAxisAlignment:
                                      WrapCrossAlignment.center,
                                  children: [
                                    GradientButton(
                                      text: 'Start Learning for Free',
                                      icon: Icons.arrow_forward_rounded,
                                      iconSize: 18,
                                      height: (isMobile || isCompactDesktop)
                                          ? 48
                                          : 52,
                                      padding: EdgeInsets.symmetric(
                                        horizontal:
                                            (isMobile || isCompactDesktop)
                                                ? 22
                                                : 28,
                                      ),
                                      borderRadius: BorderRadius.circular(9999),
                                      textStyle: TextStyle(
                                        color: Colors.white,
                                        fontSize: (isMobile || isCompactDesktop)
                                            ? 14
                                            : 15,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -0.2,
                                      ),
                                      onPressed: () => context.go('/auth'),
                                    ),
                                    _HeroSecondaryDemoButton(
                                      text: 'Watch a Demo',
                                      onTap: () => widget.onExploreTap?.call(),
                                      isCompact: isMobile || isCompactDesktop,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(
                                height: isMobile
                                    ? 20
                                    : (isCompactDesktop ? 16 : 24),
                              ),

                              // Mobile App Store & Google Play Availability
                              SpringEntranceBlock(
                                delayMs: 480,
                                durationMs: 650,
                                fromOffset: const Offset(0, 12),
                                child: MobileStoreBadges(
                                  centered: isMobile,
                                  isCompact: isMobile || isCompactDesktop,
                                  label: 'Available on Web, iOS & Android',
                                ),
                              ),

                              // Compact Mobile Slider Indicator Dots
                              if (isMobile) ...[
                                const SizedBox(height: 16),
                                _buildIndicatorPills(isMobile: true),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: bottomMargin),
                  ],
                ),
              ),

              // ─── 3. Desktop & Tablet Floating Slider Control Bar (Bottom-Right) ───
              if (!isMobile)
                Positioned(
                  bottom: isCompactDesktop ? 20 : 28,
                  right: isCompactDesktop ? 28 : 36,
                  child: _buildIndicatorPills(isMobile: false),
                ),
            ],
          ),
        ),
      ),
    );

    return heroContent;
  }
}

// -----------------------------------------------------------------------------
// MASKED EDITORIAL REVEAL SLIDE COPY
// -----------------------------------------------------------------------------

class _EditorialSlideCopy extends StatefulWidget {
  final _HeroSlideData slide;
  final bool isMobile;
  final bool isTablet;
  final bool isCompactDesktop;
  final double headingLine1Size;
  final double headingHighlightSize;
  final double subheadingSize;
  final bool delayEntranceSlightly;

  const _EditorialSlideCopy({
    super.key,
    required this.slide,
    required this.isMobile,
    required this.isTablet,
    required this.isCompactDesktop,
    required this.headingLine1Size,
    required this.headingHighlightSize,
    required this.subheadingSize,
    required this.delayEntranceSlightly,
  });

  @override
  State<_EditorialSlideCopy> createState() => _EditorialSlideCopyState();
}

class _EditorialSlideCopyState extends State<_EditorialSlideCopy>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: widget.delayEntranceSlightly ? 820 : 700,
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final disableAnimations =
          MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (disableAnimations) {
        _controller.value = 1.0;
      } else {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _maskedGlideReveal({
    required double begin,
    required double end,
    required double offsetY,
    required Widget child,
    bool maskClip = true,
  }) {
    final glide = CurvedAnimation(
      parent: _controller,
      curve: Interval(begin, end, curve: Curves.easeOutQuart),
    );
    final fade = CurvedAnimation(
      parent: _controller,
      curve: Interval(
        begin,
        (begin + (end - begin) * 0.65).clamp(0.0, 1.0),
        curve: Curves.easeOut,
      ),
    );

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, builtChild) {
        final Widget content = Opacity(
          opacity: fade.value,
          child: Transform.translate(
            offset: Offset(0, offsetY * (1.0 - glide.value)),
            child: builtChild,
          ),
        );
        return maskClip ? ClipRect(child: content) : content;
      },
      child: child,
    );
  }

  Widget _buildEyebrowPill(String eyebrow) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: widget.isMobile ? 11 : (widget.isCompactDesktop ? 11 : 13),
        vertical: widget.isMobile ? 5 : (widget.isCompactDesktop ? 4.5 : 6),
      ),
      decoration: BoxDecoration(
        color: const Color(0xCC090A14),
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.42),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.18),
            blurRadius: 14,
            spreadRadius: -2,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryViolet.withValues(alpha: 0.8),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            eyebrow,
            style: TextStyle(
              color: const Color(0xFFE2E8F0),
              fontSize: widget.isMobile
                  ? 10.5
                  : (widget.isCompactDesktop ? 10.5 : 11.5),
              fontWeight: FontWeight.w700,
              letterSpacing: 1.05,
            ),
          ),
        ],
      ),
    );
  }

  Widget _singleLineHeading(Widget child) {
    if (widget.isMobile) return child;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    // When switching slides, wait ~12% (~100ms) so the outgoing text fades cleanly first
    final double offset = widget.delayEntranceSlightly ? 0.12 : 0.0;

    return Column(
      crossAxisAlignment:
          widget.isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _maskedGlideReveal(
          begin: offset,
          end: (offset + 0.48).clamp(0.0, 1.0),
          offsetY: 10.0,
          maskClip: false,
          child: _buildEyebrowPill(widget.slide.eyebrow),
        ),
        SizedBox(
          height: widget.isMobile ? 12 : (widget.isCompactDesktop ? 10 : 14),
        ),
        _maskedGlideReveal(
          begin: (offset + 0.08).clamp(0.0, 0.90),
          end: (offset + 0.62).clamp(0.0, 1.0),
          offsetY: 20.0,
          child: _singleLineHeading(
            Text(
              widget.slide.headingLine1,
              maxLines: widget.isMobile ? 2 : 1,
              textAlign: widget.isMobile ? TextAlign.center : TextAlign.start,
              style: TextStyle(
                fontSize: widget.headingLine1Size,
                fontWeight: FontWeight.w900,
                color: const Color(0xFFF8FAFC),
                letterSpacing: -1.2,
                height: 1.12,
                shadows: (widget.isMobile || widget.isTablet)
                    ? [
                        Shadow(
                          color: Colors.black.withValues(
                            alpha: widget.isMobile ? 0.90 : 0.68,
                          ),
                          blurRadius: widget.isMobile ? 4 : 6,
                          offset: const Offset(0, 1),
                        ),
                        Shadow(
                          color: Colors.black.withValues(
                            alpha: widget.isMobile ? 0.75 : 0.50,
                          ),
                          blurRadius: widget.isMobile ? 14 : 12,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
            ),
          ),
        ),
        const SizedBox(height: 3),
        _maskedGlideReveal(
          begin: (offset + 0.16).clamp(0.0, 0.90),
          end: (offset + 0.74).clamp(0.0, 1.0),
          offsetY: 22.0,
          child: _singleLineHeading(
            GradientText(
              widget.slide.headingHighlight,
              maxLines: widget.isMobile ? 2 : 1,
              textAlign: widget.isMobile ? TextAlign.center : TextAlign.start,
              gradient: AppColors.primaryGradient,
              style: TextStyle(
                fontSize: widget.headingHighlightSize,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.2,
                height: 1.18,
              ),
            ),
          ),
        ),
        SizedBox(height: widget.isCompactDesktop ? 12 : 16),
        _maskedGlideReveal(
          begin: (offset + 0.25).clamp(0.0, 0.90),
          end: 1.0,
          offsetY: 10.0,
          maskClip: false,
          child: Text(
            widget.slide.subheading,
            textAlign: widget.isMobile ? TextAlign.center : TextAlign.start,
            style: TextStyle(
              fontSize: widget.subheadingSize,
              color: widget.isMobile
                  ? const Color(0xFFE2E8F0)
                  : const Color(0xFFCBD5E1),
              fontWeight: widget.isMobile ? FontWeight.w500 : FontWeight.w400,
              height: widget.isCompactDesktop ? 1.56 : 1.62,
              letterSpacing: -0.2,
              shadows: (widget.isMobile || widget.isTablet)
                  ? [
                      Shadow(
                        color: Colors.black.withValues(
                          alpha: widget.isMobile ? 0.85 : 0.65,
                        ),
                        blurRadius: widget.isMobile ? 4 : 6,
                        offset: const Offset(0, 1),
                      ),
                      Shadow(
                        color: Colors.black.withValues(
                          alpha: widget.isMobile ? 0.65 : 0.45,
                        ),
                        blurRadius: widget.isMobile ? 12 : 10,
                        offset: const Offset(0, 1),
                      ),
                    ]
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// SHARED MICRO-COMPONENTS
// -----------------------------------------------------------------------------

class _SliderArrowButton extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _SliderArrowButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  State<_SliderArrowButton> createState() => _SliderArrowButtonState();
}

class _SliderArrowButtonState extends State<_SliderArrowButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      waitDuration: const Duration(milliseconds: 250),
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        cursor: SystemMouseCursors.click,
        opaque: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _isHovered
                  ? Colors.white.withValues(alpha: 0.16)
                  : Colors.transparent,
            ),
            child: Icon(
              widget.icon,
              size: 18,
              color: _isHovered
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.72),
            ),
          ),
        ),
      ),
    );
  }
}

/// Frosted glass secondary action button for demo trigger
class _HeroSecondaryDemoButton extends StatefulWidget {
  final String text;
  final VoidCallback onTap;
  final bool isCompact;

  const _HeroSecondaryDemoButton({
    required this.text,
    required this.onTap,
    required this.isCompact,
  });

  @override
  State<_HeroSecondaryDemoButton> createState() =>
      _HeroSecondaryDemoButtonState();
}

class _HeroSecondaryDemoButtonState extends State<_HeroSecondaryDemoButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return SelectionContainer.disabled(
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        cursor: SystemMouseCursors.click,
        opaque: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _isHovered ? 1.03 : 1.0,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            child: Container(
              height: widget.isCompact ? 48 : 52,
              padding: EdgeInsets.symmetric(
                horizontal: widget.isCompact ? 20 : 24,
              ),
              decoration: BoxDecoration(
                color: _isHovered
                    ? Colors.white.withValues(alpha: 0.15)
                    : Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(9999),
                border: Border.all(
                  color: _isHovered
                      ? Colors.white.withValues(alpha: 0.40)
                      : Colors.white.withValues(alpha: 0.20),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.30),
                    blurRadius: 12,
                    offset: const Offset(0, 3),
                  ),
                  if (_isHovered)
                    BoxShadow(
                      color: const Color(0xFF00F5D4).withValues(alpha: 0.20),
                      blurRadius: 18,
                    ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.play_circle_fill_rounded,
                    color: Color(0xFF00F5D4),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    widget.text,
                    style: TextStyle(
                      color: const Color(0xFFF1F5F9),
                      fontSize: widget.isCompact ? 14 : 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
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
