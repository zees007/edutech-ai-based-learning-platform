import 'package:flutter/material.dart';
import 'package:devzees_edutechai_client/core/constants/app_store_links.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/core/theme/text_styles.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/mobile_store_badges.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/section_badge_pill.dart';
import 'package:devzees_edutechai_client/presentation/widgets/gradient_text.dart';
import 'package:devzees_edutechai_client/presentation/widgets/staggered_spring_wave.dart';
import 'package:go_router/go_router.dart';

class _FreeAccessRowData {
  final Color color;
  final String heading;
  final String subheading;
  final String pillText;

  const _FreeAccessRowData({
    required this.color,
    required this.heading,
    required this.subheading,
    required this.pillText,
  });
}

class _CtaTrustPillData {
  final IconData icon;
  final String label;
  final Color color;

  const _CtaTrustPillData({
    required this.icon,
    required this.label,
    required this.color,
  });
}

/// Redesigned Terminal Conversion Section (`START YOUR COGNITIVE JOURNEY TODAY`)
/// and Minimalist SaaS Footer.
///
/// Uses a clean two-panel layout (no nested card-in-card wrappers or 2x2 grids):
/// - Left Panel: Badge, headline, subheading, trust pills, and primary/secondary CTAs.
/// - Right Panel: `Free Starter Workspace` (`INSTANT ACCESS`) with a crisp
///   row-by-row breakdown (Icon + Heading + Subheading + Pill).
/// Adapts across all [Responsive] tiers (`isMobile`, `isTablet`, `isDesktop`, `isLargeDesktop`).
class CtaFooter extends StatelessWidget {
  final VoidCallback? onComparePlansTap;

  const CtaFooter({super.key, this.onComparePlansTap});

  static const List<_CtaTrustPillData> _trustPills = [
    _CtaTrustPillData(
      icon: Icons.auto_awesome_rounded,
      label: '10 FREE SESSIONS / MO',
      color: AppColors.emerald,
    ),
    _CtaTrustPillData(
      icon: Icons.credit_card_off_rounded,
      label: 'NO CARD REQUIRED',
      color: AppColors.blueLight,
    ),
    _CtaTrustPillData(
      icon: Icons.school_rounded,
      label: 'ALL 5 EDUCATION LEVELS',
      color: AppColors.purpleLight,
    ),
  ];

  static const List<_FreeAccessRowData> _freeAccessRows = [
    _FreeAccessRowData(
      color: AppColors.emerald,
      heading: 'AI Study Journeys',
      subheading: 'Adaptive 4–7 step personalized roadmaps',
      pillText: '10 / MO',
    ),
    _FreeAccessRowData(
      color: AppColors.blueLight,
      heading: 'Learning Modes',
      subheading: 'Visual diagrams & Bite-Sized summaries',
      pillText: '2 MODES',
    ),
    _FreeAccessRowData(
      color: AppColors.purpleLight,
      heading: 'Education Levels',
      subheading: 'Middle School through Graduate depth',
      pillText: '5 LEVELS',
    ),
    _FreeAccessRowData(
      color: AppColors.cyanLight,
      heading: 'Video & Tutor Q&A',
      subheading: 'Timestamped clip + follow-up per step',
      pillText: '1 / STEP',
    ),
    _FreeAccessRowData(
      color: AppColors.accentAmber,
      heading: 'Quizzes, XP & History',
      subheading: 'Streaks, 10 mastery levels, trophies & recovery',
      pillText: 'INCLUDED',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);
    final bool isTablet = Responsive.isTablet(context);
    final bool isDesktop = Responsive.isDesktop(context);
    final bool isLargeDesktop = Responsive.isLargeDesktop(context);

    final double panelGap = isLargeDesktop ? 26.0 : 20.0;

    return Column(
      children: [
        // ─── 1. Two-Panel Conversion Section ─────────────────────────────────
        if (isDesktop)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 6,
                  child: _ConversionCtaPanel(
                    isMobile: false,
                    isTablet: false,
                    isLargeDesktop: isLargeDesktop,
                    centered: false,
                    onComparePlansTap: onComparePlansTap,
                  ),
                ),
                SizedBox(width: panelGap),
                Expanded(
                  flex: 6,
                  child: _InstantAccessRowsPanel(
                    isMobile: false,
                    isTablet: false,
                    isLargeDesktop: isLargeDesktop,
                  ),
                ),
              ],
            ),
          )
        else
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isTablet ? 720 : double.infinity,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ConversionCtaPanel(
                    isMobile: isMobile,
                    isTablet: isTablet,
                    isLargeDesktop: false,
                    centered: true,
                    onComparePlansTap: onComparePlansTap,
                  ),
                  SizedBox(height: isMobile ? 16 : 20),
                  _InstantAccessRowsPanel(
                    isMobile: isMobile,
                    isTablet: isTablet,
                    isLargeDesktop: false,
                  ),
                ],
              ),
            ),
          ),

        SizedBox(height: isMobile ? 48 : 72),

        // ─── 2. Minimalist SaaS Footer Bar ───────────────────────────────────
        Container(
          padding: const EdgeInsets.only(top: 32, bottom: 28),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: Colors.white.withValues(alpha: 0.08),
                width: 1.0,
              ),
            ),
          ),
          child: isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _buildBrandLockup(),
                    const SizedBox(height: 6),
                    Text(
                      '© ${DateTime.now().year} EduTech AI — engineered for autonomous deep work & mastery.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF8E94A8),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Wrap(
                      spacing: 22,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: const [
                        _FooterLink('iOS App'),
                        _FooterLink('Android App'),
                        _FooterLink('Terms of Service'),
                        _FooterLink('Privacy Policy'),
                        _FooterLink('Contact Support'),
                        _FooterLink('Documentation'),
                      ],
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildBrandLockup(),
                          const SizedBox(height: 6),
                          Text(
                            '© ${DateTime.now().year} EduTech AI — engineered for autonomous deep work & mastery.',
                            style: const TextStyle(
                              color: Color(0xFF8E94A8),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    Flexible(
                      child: Wrap(
                        spacing: 24,
                        runSpacing: 14,
                        alignment: WrapAlignment.end,
                        children: const [
                          _FooterLink('iOS App'),
                          _FooterLink('Android App'),
                          _FooterLink('Terms of Service'),
                          _FooterLink('Privacy Policy'),
                          _FooterLink('Contact Support'),
                          _FooterLink('Documentation'),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildBrandLockup() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFF00F5D4),
            boxShadow: [
              BoxShadow(
                color: Color(0xFF00F5D4),
                blurRadius: 6,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        const Text(
          'EduTech AI',
          style: TextStyle(
            color: Color(0xFFEEF0F6),
            fontWeight: FontWeight.w800,
            fontSize: 16,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }
}

/// Left Panel: Conversion Headline, Copy, Trust Pills & Action Buttons.
class _ConversionCtaPanel extends StatelessWidget {
  final bool isMobile;
  final bool isTablet;
  final bool isLargeDesktop;
  final bool centered;
  final VoidCallback? onComparePlansTap;

  const _ConversionCtaPanel({
    required this.isMobile,
    required this.isTablet,
    required this.isLargeDesktop,
    required this.centered,
    this.onComparePlansTap,
  });

  @override
  Widget build(BuildContext context) {
    final CrossAxisAlignment align = centered
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start;
    final TextAlign textAlign = centered ? TextAlign.center : TextAlign.left;
    final double panelPadding = isMobile
        ? 20
        : (isTablet ? 28 : (isLargeDesktop ? 36 : 30));

    return Container(
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          AppColors.primary.withValues(alpha: 0.03),
          const Color(0xE6090A14),
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.45),
          width: 1.35,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.48),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.14),
            blurRadius: 28,
            spreadRadius: -4,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21),
        child: CustomPaint(
          painter: _CtaDotMatrixPainter(
            color: Colors.white.withValues(alpha: 0.03),
          ),
          child: Padding(
            padding: EdgeInsets.all(panelPadding),
            child: Column(
              crossAxisAlignment: align,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                const SectionBadgePill(
                  label: 'START YOUR COGNITIVE JOURNEY TODAY',
                  dotColor: AppColors.emerald,
                ),
                const SizedBox(height: 18),
                GradientText(
                  'Ready to Master Any Subject with AI?',
                  style: AppTextStyles.h2.copyWith(
                    fontSize: isMobile ? 25 : (isTablet ? 31 : 34),
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.7,
                    height: 1.15,
                  ),
                  textAlign: textAlign,
                ),
                const SizedBox(height: 14),
                Text(
                  'Create your free workspace in seconds and start learning with adaptive AI roadmaps, timestamped video lessons, and interactive quizzes.',
                  textAlign: textAlign,
                  style: AppTextStyles.body1.copyWith(
                    color: const Color(0xFF94A3B8),
                    fontSize: isMobile ? 14 : 15.5,
                    height: 1.58,
                  ),
                ),
                const SizedBox(height: 20),

                // Unified capsule trust pills
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: centered
                      ? WrapAlignment.center
                      : WrapAlignment.start,
                  children: CtaFooter._trustPills.map((pill) {
                    return Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isMobile ? 9 : 11,
                        vertical: isMobile ? 4 : 5,
                      ),
                      decoration: BoxDecoration(
                        color: pill.color.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(9999),
                        border: Border.all(
                          color: pill.color.withValues(alpha: 0.30),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(pill.icon, color: pill.color, size: 12),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              pill.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: pill.color,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 26),

                // Primary & Secondary CTA Buttons (centered)
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _FooterPrimaryActionPill(
                        text: 'Get Started Free →',
                        isMobile: isMobile,
                        onTap: () => context.go('/auth'),
                      ),
                      _FooterSecondaryActionPill(
                        text: 'Compare Plans',
                        isMobile: isMobile,
                        onTap: onComparePlansTap ?? () => context.go('/'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                MobileStoreBadges(
                  centered: centered,
                  isCompact: true,
                  label: 'Sync your workspace across Web, iOS & Android',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Right Panel: `Free Starter Workspace` (`INSTANT ACCESS`) row-by-row entitlements.
class _InstantAccessRowsPanel extends StatelessWidget {
  final bool isMobile;
  final bool isTablet;
  final bool isLargeDesktop;

  const _InstantAccessRowsPanel({
    required this.isMobile,
    required this.isTablet,
    required this.isLargeDesktop,
  });

  static const double _totalMs = 860.0;
  static const double _initialDelay = 150.0 / _totalMs;
  static const double _stepOffset = 48.0 / _totalMs;
  static const double _itemDuration = 460.0 / _totalMs;

  @override
  Widget build(BuildContext context) {
    final double panelPadding = isMobile
        ? 18
        : (isTablet ? 24 : (isLargeDesktop ? 28 : 24));
    final rows = CtaFooter._freeAccessRows;

    return Container(
      padding: EdgeInsets.all(panelPadding),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          AppColors.emerald.withValues(alpha: 0.03),
          const Color(0xE6090A14),
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.emerald.withValues(alpha: 0.45),
          width: 1.35,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.48),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: AppColors.emerald.withValues(alpha: 0.12),
            blurRadius: 28,
            spreadRadius: -4,
          ),
        ],
      ),
      child: ViewportWaveBuilder(
        duration: Duration(milliseconds: _totalMs.round()),
        builder: (context, animation) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Header Row
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.emerald,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.emerald.withValues(alpha: 0.40),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.bolt_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 11),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Free Starter Workspace',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Unlocked immediately upon sign-up • \$0 / mo',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 11.2,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.emerald,
                          borderRadius: BorderRadius.circular(9999),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.emerald.withValues(alpha: 0.35),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: const Text(
                          'INSTANT ACCESS',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Divider(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                  const SizedBox(height: 12),

                  // Clean Row-by-Row Entitlement List (Staggered Spring Wave)
                  for (int i = 0; i < rows.length; i++) ...[
                    if (i > 0)
                      Opacity(
                        opacity: SpringWaveFrame.compute(
                          progress: animation.value,
                          index: i,
                          initialDelay: _initialDelay,
                          stepOffset: _stepOffset,
                          itemDuration: _itemDuration,
                        ).opacity,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: isMobile ? 9 : 10,
                          ),
                          child: Divider(
                            height: 1,
                            color: Colors.white.withValues(alpha: 0.06),
                          ),
                        ),
                      ),
                    StaggeredSpringWaveItem(
                      animation: animation,
                      index: i,
                      initialDelay: _initialDelay,
                      stepOffset: _stepOffset,
                      itemDuration: _itemDuration,
                      child: _FreeAccessRowTile(
                        key: ValueKey<String>('instant_access_row_$i'),
                        row: rows[i],
                        isMobile: isMobile,
                      ),
                    ),
                  ],
                ],
              ),

              // Footer Readiness Line
              StaggeredSpringWaveItem(
                animation: animation,
                index: rows.length,
                initialDelay: _initialDelay,
                stepOffset: _stepOffset,
                itemDuration: _itemDuration,
                child: Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.darkPalette.chipBackground,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.emerald.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.emerald,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Ready in < 15 seconds • Synced on Web, iOS & Android',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FreeAccessRowTile extends StatelessWidget {
  final _FreeAccessRowData row;
  final bool isMobile;

  const _FreeAccessRowTile({
    super.key,
    required this.row,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: isMobile ? 22 : 24,
          height: isMobile ? 22 : 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.emerald,
            boxShadow: [
              BoxShadow(
                color: AppColors.emerald.withValues(alpha: 0.38),
                blurRadius: 8,
              ),
            ],
          ),
          child: Icon(
            Icons.check_rounded,
            color: Colors.white,
            size: isMobile ? 14 : 15,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                row.heading,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isMobile ? 13 : 13.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.1,
                ),
              ),
              const SizedBox(height: 1.5),
              Text(
                row.subheading,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: const Color(0xFF94A3B8),
                  fontSize: isMobile ? 11 : 11.5,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: row.color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(9999),
            border: Border.all(color: row.color.withValues(alpha: 0.30)),
          ),
          child: Text(
            row.pillText,
            style: TextStyle(
              color: row.color,
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _CtaDotMatrixPainter extends CustomPainter {
  final Color color;

  const _CtaDotMatrixPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const double step = 24.0;
    for (double x = 16.0; x < size.width; x += step) {
      for (double y = 16.0; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CtaDotMatrixPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _FooterPrimaryActionPill extends StatefulWidget {
  final String text;
  final bool isMobile;
  final VoidCallback onTap;

  const _FooterPrimaryActionPill({
    required this.text,
    required this.isMobile,
    required this.onTap,
  });

  @override
  State<_FooterPrimaryActionPill> createState() =>
      _FooterPrimaryActionPillState();
}

class _FooterPrimaryActionPillState extends State<_FooterPrimaryActionPill>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  late final AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SelectionContainer.disabled(
      child: MouseRegion(
        onEnter: (_) {
          setState(() => _isHovered = true);
          _shimmerController.forward(from: 0);
        },
        onExit: (_) {
          setState(() => _isHovered = false);
          _shimmerController.stop();
        },
        cursor: SystemMouseCursors.click,
        opaque: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _isHovered ? 1.025 : 1.0,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            child: Container(
              clipBehavior: Clip.antiAlias,
              height: widget.isMobile ? 46 : 48,
              padding: EdgeInsets.symmetric(
                horizontal: widget.isMobile ? 22 : 26,
              ),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(9999),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(
                      alpha: _isHovered ? 0.50 : 0.30,
                    ),
                    blurRadius: _isHovered ? 22 : 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    widget.text,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14.0,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                  ),
                  if (_isHovered)
                    AnimatedBuilder(
                      animation: _shimmerController,
                      builder: (context, _) {
                        return Positioned.fill(
                          child: FractionallySizedBox(
                            widthFactor: 0.45,
                            alignment: Alignment(
                              -1.0 + _shimmerController.value * 3.0,
                              0,
                            ),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.white.withValues(alpha: 0.0),
                                    Colors.white.withValues(alpha: 0.38),
                                    Colors.white.withValues(alpha: 0.0),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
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

class _FooterSecondaryActionPill extends StatefulWidget {
  final String text;
  final bool isMobile;
  final VoidCallback onTap;

  const _FooterSecondaryActionPill({
    required this.text,
    required this.isMobile,
    required this.onTap,
  });

  @override
  State<_FooterSecondaryActionPill> createState() =>
      _FooterSecondaryActionPillState();
}

class _FooterSecondaryActionPillState
    extends State<_FooterSecondaryActionPill> {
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
              height: widget.isMobile ? 46 : 48,
              padding: EdgeInsets.symmetric(
                horizontal: widget.isMobile ? 20 : 24,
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
                    Icons.compare_arrows_rounded,
                    color: Color(0xFF00F5D4),
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    widget.text,
                    style: TextStyle(
                      color: const Color(0xFFF1F5F9),
                      fontSize: widget.isMobile ? 14 : 15,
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

class _FooterLink extends StatefulWidget {
  final String text;

  const _FooterLink(this.text);

  @override
  State<_FooterLink> createState() => _FooterLinkState();
}

class _FooterLinkState extends State<_FooterLink> {
  bool _isHovered = false;

  void _openInfoModal(BuildContext context) {
    final details = _footerDialogContent(widget.text);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkPalette.popoverBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
        ),
        title: Row(
          children: [
            Icon(details.icon, color: const Color(0xFF00F5D4), size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.text,
                style: const TextStyle(
                  color: Color(0xFFF8FAFC),
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Text(
            details.body,
            style: const TextStyle(
              color: Color(0xFFCBD5E1),
              fontSize: 13.5,
              height: 1.6,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Close',
              style: TextStyle(color: Color(0xFF94A3B8)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.go('/auth');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Open EduTech AI'),
          ),
        ],
      ),
    );
  }

  static ({IconData icon, String body}) _footerDialogContent(String link) {
    switch (link) {
      case 'Terms of Service':
        return (
          icon: Icons.gavel_rounded,
          body:
              'EduTech AI provides adaptive AI tutoring, curated public educational video links, open-access academic references, and study note exports for personal educational use.\n\n'
              'Paid subscriptions renew automatically according to your chosen billing cycle and may be cancelled in one click from Billing & Settings at any time without losing access through the end of your active period.',
        );
      case 'Privacy Policy':
        return (
          icon: Icons.shield_outlined,
          body:
              'We store only the profile details, learning sessions, quiz scores, and XP progression needed to deliver and sync your workspace across sessions.\n\n'
              'Your study history and exported Markdown, HTML, or PDF guides belong to you and are never sold to third-party advertisers.',
        );
      case 'Contact Support':
        return (
          icon: Icons.support_agent_rounded,
          body:
              'Need help with your account, billing, or a learning session?\n\n'
              'Sign in to submit feedback directly from any session or manage billing in your Subscription settings, or reach our support team at support@edutechai.app.',
        );
      case 'Documentation':
      default:
        return (
          icon: Icons.menu_book_rounded,
          body:
              'Quick Start Guide:\n'
              '1. Create a free account (10 sessions/month, no card required).\n'
              '2. Enter any topic and select a Learning Mode (Visual, Deep Dive, Bite-Sized) + Education Level (Middle School through Graduate).\n'
              '3. Complete each milestone step, pass the comprehension quiz to earn XP, and export completed journeys as PDF, HTML, or Markdown.',
        );
    }
  }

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
          onTap: () {
            if (widget.text == 'iOS App') {
              AppStoreLinks.openStoreUrl(AppStoreLinks.iosAppStoreUrl);
              return;
            }
            if (widget.text == 'Android App') {
              AppStoreLinks.openStoreUrl(AppStoreLinks.androidPlayStoreUrl);
              return;
            }
            _openInfoModal(context);
          },
          child: Text(
            widget.text,
            style: TextStyle(
              color: _isHovered
                  ? const Color(0xFFEEF0F6)
                  : const Color(0xFF8E94A8),
              fontSize: 13,
              fontWeight: _isHovered ? FontWeight.w600 : FontWeight.w500,
              letterSpacing: -0.1,
            ),
          ),
        ),
      ),
    );
  }
}
