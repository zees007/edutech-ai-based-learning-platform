import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:devzees_edutechai_client/presentation/widgets/glow_background.dart';
import 'package:devzees_edutechai_client/presentation/widgets/scroll_fade_in.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/core/theme/app_theme.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';
import 'package:devzees_edutechai_client/core/services/subscription_service.dart';

import 'package:devzees_edutechai_client/presentation/widgets/promo_announcement_bar.dart';

import 'widgets/home_navbar.dart';
import 'widgets/hero_section.dart';
import 'widgets/hero_topic_try_bar.dart';
import 'widgets/trust_metrics_strip.dart';
import 'widgets/how_it_works_section.dart';
import 'widgets/comparison_section.dart';
import 'widgets/modes_and_levels_section.dart';
import 'widgets/analytics_showcase_section.dart';
import 'widgets/gamified_mastery_section.dart';
import 'widgets/use_cases_section.dart';
import 'widgets/wall_of_love_section.dart';
import 'widgets/pricing_section.dart';
import 'widgets/faq_section.dart';
import 'widgets/cta_footer.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final ScrollController _scrollController = ScrollController();
  bool _showScrollToTop = false;
  int _analyticsReplayToken = 0;

  final GlobalKey _topicTryKey = GlobalKey();
  final GlobalKey _trustKey = GlobalKey();
  final GlobalKey _howItWorksKey = GlobalKey();
  final GlobalKey _comparisonKey = GlobalKey();
  final GlobalKey _modesKey = GlobalKey();
  final GlobalKey _analyticsKey = GlobalKey();
  final GlobalKey _gamifiedKey = GlobalKey();
  final GlobalKey _useCasesKey = GlobalKey();
  final GlobalKey _testimonialsKey = GlobalKey();
  final GlobalKey _pricingKey = GlobalKey();
  final GlobalKey _faqKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    // Show arrow after scrolling down ~half a typical page height (e.g. 500 pixels)
    final show = _scrollController.offset > 500;
    if (show != _showScrollToTop) {
      setState(() {
        _showScrollToTop = show;
      });
    }
  }

  void _scrollToSection(String section) {
    if (section == 'top') {
      _scrollToTop();
      return;
    }
    BuildContext? targetContext;
    switch (section) {
      case 'try':
      case 'topic-try':
      case 'preview':
      case 'workspace':
      case 'demo':
        targetContext = _topicTryKey.currentContext;
        break;
      case 'trust':
        targetContext = _trustKey.currentContext;
        break;
      case 'how-it-works':
      case 'architecture':
      case 'agents':
        targetContext = _howItWorksKey.currentContext;
        break;
      case 'comparison':
      case 'compare':
        targetContext = _comparisonKey.currentContext;
        break;
      case 'features':
      case 'modes':
      case 'levels':
        targetContext = _modesKey.currentContext;
        break;
      case 'analytics':
      case 'dashboard':
        targetContext = _analyticsKey.currentContext;
        setState(() {
          _analyticsReplayToken++;
        });
        break;
      case 'mastery':
      case 'gamified':
      case 'gamification':
        targetContext = _gamifiedKey.currentContext;
        break;
      case 'use-cases':
      case 'personas':
        targetContext = _useCasesKey.currentContext;
        break;
      case 'testimonials':
      case 'reviews':
        targetContext = _testimonialsKey.currentContext;
        break;
      case 'pricing':
        targetContext = _pricingKey.currentContext;
        break;
      case 'faq':
        targetContext = _faqKey.currentContext;
        break;
    }

    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
        alignment: 0.08,
      );
    }
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);
    final bool isTablet = Responsive.isTablet(context);
    final bool isLargeDesktop = Responsive.isLargeDesktop(context);
    final double sectionGap = isMobile ? 52.0 : (isTablet ? 64.0 : 80.0);
    final double horizontalPadding =
        isMobile ? 16.0 : (isTablet ? 28.0 : 40.0);
    final double maxContentWidth = isLargeDesktop ? 1320.0 : 1200.0;

    return Theme(
      data: AppTheme.darkTheme,
      child: Scaffold(
        backgroundColor: AppColors.darkPalette.scaffoldBackground,
        body: GlowBackground(
          child: Stack(
            children: [
              CustomScrollView(
                controller: _scrollController,
                slivers: [
                  // ─── 1. Hero with 5-Slide Dynamic Product Storytelling Slider ───
                  SliverToBoxAdapter(
                    child: HeroSection(
                      header: const _HeroHeaderSpacer(),
                      onExploreTap: () => _scrollToSection('preview'),
                    ),
                  ),

                  // ─── 2. High-Converting SaaS Funnel Sections ───
                  SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxContentWidth),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            horizontalPadding,
                            isMobile ? 16.0 : 24.0,
                            horizontalPadding,
                            isMobile ? 32.0 : 40.0,
                          ),
                          child: Column(
                            children: [
                              // ─── 2. Interactive "Try Any Topic" Roadmap Hook ───
                              SizedBox(
                                height: isMobile
                                    ? 16.0
                                    : (isTablet ? 24.0 : 28.0),
                              ),
                              RepaintBoundary(
                                child: ScrollFadeIn(
                                  offset: const Offset(0, 30),
                                  duration: const Duration(milliseconds: 700),
                                  child: HeroTopicTryBar(key: _topicTryKey),
                                ),
                              ),

                              // ─── 3. Trust & Platform Coverage Strip ───
                              SizedBox(
                                height: isMobile
                                    ? 36.0
                                    : (isTablet ? 48.0 : 56.0),
                              ),
                              RepaintBoundary(
                                child: ScrollFadeIn(
                                  offset: const Offset(0, 30),
                                  duration: const Duration(milliseconds: 700),
                                  child: TrustMetricsStrip(key: _trustKey),
                                ),
                              ),

                              // ─── 4. How EduTech AI Works in 3 Steps ───
                              SizedBox(height: sectionGap),
                              RepaintBoundary(
                                child: ScrollFadeIn(
                                  offset: const Offset(0, 40),
                                  duration: const Duration(milliseconds: 800),
                                  child: HowItWorksSection(
                                    key: _howItWorksKey,
                                  ),
                                ),
                              ),

                              // ─── 6. Beyond Generic AI Chatbots (Comparison) ───
                              SizedBox(height: sectionGap),
                              RepaintBoundary(
                                child: ScrollFadeIn(
                                  offset: const Offset(0, 40),
                                  duration: const Duration(milliseconds: 800),
                                  child: ComparisonSection(
                                    key: _comparisonKey,
                                  ),
                                ),
                              ),

                              // ─── 7. Adaptive Learning Modes & All 5 Education Levels ───
                              SizedBox(height: sectionGap),
                              RepaintBoundary(
                                child: ScrollFadeIn(
                                  offset: const Offset(0, 40),
                                  duration: const Duration(milliseconds: 800),
                                  child: ModesAndLevelsSection(
                                    key: _modesKey,
                                    onTrySetupTap: () => _scrollToSection('try'),
                                  ),
                                ),
                              ),

                              // ─── 8. Performance & Weak-Concept Analytics Showcase ───
                              SizedBox(height: sectionGap),
                              RepaintBoundary(
                                child: ScrollFadeIn(
                                  offset: const Offset(0, 40),
                                  duration: const Duration(milliseconds: 800),
                                  child: AnalyticsShowcaseSection(
                                    key: _analyticsKey,
                                    replayToken: _analyticsReplayToken,
                                  ),
                                ),
                              ),

                              // ─── 9. Gamified Mastery & Portable Exports ───
                              SizedBox(height: sectionGap),
                              RepaintBoundary(
                                child: ScrollFadeIn(
                                  offset: const Offset(0, 40),
                                  duration: const Duration(milliseconds: 800),
                                  child: GamifiedMasterySection(
                                    key: _gamifiedKey,
                                  ),
                                ),
                              ),

                              // ─── 10. Built for Every Learner (Use Cases) ───
                              SizedBox(height: sectionGap),
                              RepaintBoundary(
                                child: ScrollFadeIn(
                                  offset: const Offset(0, 40),
                                  duration: const Duration(milliseconds: 800),
                                  child: UseCasesSection(key: _useCasesKey),
                                ),
                              ),

                              // ─── 11. Wall of Love / Testimonials ───
                              SizedBox(height: sectionGap),
                              RepaintBoundary(
                                child: ScrollFadeIn(
                                  offset: const Offset(0, 40),
                                  duration: const Duration(milliseconds: 800),
                                  child: WallOfLoveSection(
                                    key: _testimonialsKey,
                                  ),
                                ),
                              ),

                              // ─── 12. Transparent Tiered Pricing (Matched to SubscriptionPage) ───
                              SizedBox(height: sectionGap),
                              RepaintBoundary(
                                child: ScrollFadeIn(
                                  offset: const Offset(0, 40),
                                  duration: const Duration(milliseconds: 800),
                                  child: PricingSection(key: _pricingKey),
                                ),
                              ),

                              // ─── 13. Frequently Asked Questions (FAQ) ───
                              SizedBox(height: sectionGap),
                              RepaintBoundary(
                                child: ScrollFadeIn(
                                  offset: const Offset(0, 40),
                                  duration: const Duration(milliseconds: 800),
                                  child: FaqSection(key: _faqKey),
                                ),
                              ),

                              // ─── 14. Terminal CTA Footer ───
                              SizedBox(height: sectionGap),
                              RepaintBoundary(
                                child: ScrollFadeIn(
                                  offset: const Offset(0, 30),
                                  duration: const Duration(milliseconds: 700),
                                  child: CtaFooter(
                                    onComparePlansTap: () =>
                                        _scrollToSection('pricing'),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

          // ─── Floating Sticky Navigation Header (Pinned at top on scroll) ───
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _StickyHomeHeader(
              scrollController: _scrollController,
              onNavTap: _scrollToSection,
            ),
          ),
        ],
      ),
    ),
    floatingActionButton: _showScrollToTop
            ? Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.darkPalette.surface.withValues(alpha: 0.85),
                  border: Border.all(
                    color: AppColors.darkPalette.border,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.darkPalette.shadowColor,
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.2),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: ClipOval(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        mouseCursor: SystemMouseCursors.click,
                        onTap: _scrollToTop,
                        child: Center(
                          child: Icon(
                            Icons.arrow_upward_rounded,
                            color: AppColors.darkPalette.textPrimary,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }
}

/// Invisible placeholder in the Hero section foreground that reserves exact vertical space
/// for the floating sticky header at initial rest position.
class _HeroHeaderSpacer extends ConsumerWidget {
  const _HeroHeaderSpacer();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogAsync = ref.watch(pricingCatalogProvider);
    final isPromoDismissed = ref.watch(promoBannerDismissedProvider);
    final hasPromo =
        !isPromoDismissed && (catalogAsync.value?.promoBanner?.isActive ?? false);
    final isMobile = Responsive.isMobile(context);

    // Height of HomeNavbar (minHeight 56 + vertical padding 16 = ~72px, 64px on mobile)
    final double navbarHeight = isMobile ? 64.0 : 72.0;
    // Height of PromoAnnouncementBar when active (~68px desktop/tablet, ~104px two-row mobile + 12px margin)
    final double promoHeight = hasPromo ? (isMobile ? 104.0 : 68.0) : 0.0;

    return SizedBox(
      height: navbarHeight + promoHeight,
    );
  }
}

/// Ultra-premium sticky navigation header layer for the Home Page.
///
/// Features:
/// - Floats fixed above the scrollable page using frosted glass blur.
/// - When at the top of page, displays the promotional announcement bar (if active) above the navbar capsule.
/// - As the user scrolls down, the promo bar smoothly collapses and fades out over the initial scroll range,
///   allowing the navbar capsule to dock stickily at the top of the viewport.
/// - Once scrolled, the navbar capsule transitions to a deeper frosted tint, crisper border, and ambient shadow.
class _StickyHomeHeader extends ConsumerWidget {
  final ScrollController scrollController;
  final Function(String)? onNavTap;

  const _StickyHomeHeader({
    required this.scrollController,
    this.onNavTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogAsync = ref.watch(pricingCatalogProvider);
    final isPromoDismissed = ref.watch(promoBannerDismissedProvider);
    final hasPromo =
        !isPromoDismissed && (catalogAsync.value?.promoBanner?.isActive ?? false);
    final isMobile = Responsive.isMobile(context);
    final isTablet = Responsive.isTablet(context);

    final double horizontalPadding = isMobile ? 16.0 : (isTablet ? 28.0 : 40.0);
    final double topPadding = isMobile ? 12.0 : 20.0;

    return AnimatedBuilder(
      animation: scrollController,
      builder: (context, _) {
        final double scrollOffset = scrollController.hasClients
            ? scrollController.offset.clamp(0.0, double.infinity)
            : 0.0;

        final bool isScrolled = scrollOffset > 10.0;

        // When promo banner is active, it takes ~68px on desktop/tablet / ~104px on mobile
        final double promoHeight = hasPromo ? (isMobile ? 104.0 : 68.0) : 0.0;

        // Progressively collapse promo banner over the first [promoHeight] pixels of scroll
        final double promoFactor = hasPromo
            ? (1.0 - (scrollOffset / promoHeight)).clamp(0.0, 1.0)
            : 0.0;

        return SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.only(
              left: horizontalPadding,
              right: horizontalPadding,
              top: topPadding,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1320),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (hasPromo && promoFactor > 0.0)
                      ClipRect(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          heightFactor: promoFactor,
                          child: Opacity(
                            opacity: promoFactor,
                            child: const PromoAnnouncementBar(
                              margin: EdgeInsets.only(bottom: 12),
                            ),
                          ),
                        ),
                      ),
                    HomeNavbar(
                      key: const ValueKey('home_sticky_navbar'),
                      onNavTap: onNavTap,
                      isScrolled: isScrolled,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
