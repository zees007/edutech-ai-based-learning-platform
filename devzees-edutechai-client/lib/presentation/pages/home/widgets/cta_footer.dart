import 'package:flutter/material.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/core/theme/text_styles.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/section_badge_pill.dart';
import 'package:devzees_edutechai_client/presentation/widgets/gradient_text.dart';
import 'package:go_router/go_router.dart';

class _FreeQuotaTileData {
  final IconData icon;
  final Color color;
  final String metric;
  final String title;
  final String subtitle;

  const _FreeQuotaTileData({
    required this.icon,
    required this.color,
    required this.metric,
    required this.title,
    required this.subtitle,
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

/// Redesigned Terminal Conversion Banner (`START YOUR COGNITIVE JOURNEY TODAY`)
/// and Minimalist SaaS Footer.
///
/// Features a clean solid obsidian conversion container (`#090A14`) paired with
/// a modern Bento-style `Free Starter Workspace` (`INSTANT ACCESS`) card detailing
/// the exact Free tier entitlements from [SubscriptionPlansGrid] across all
/// [Responsive] breakpoints (`isMobile`, `isTablet`, `isDesktop`, `isLargeDesktop`).
class CtaFooter extends StatelessWidget {
  const CtaFooter({super.key});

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

  static const List<_FreeQuotaTileData> _freeQuotaTiles = [
    _FreeQuotaTileData(
      icon: Icons.auto_awesome_rounded,
      color: AppColors.emerald,
      metric: '10 / mo',
      title: 'AI Study Journeys',
      subtitle: 'Adaptive 4–7 step roadmaps',
    ),
    _FreeQuotaTileData(
      icon: Icons.smart_display_rounded,
      color: AppColors.blueLight,
      metric: '2 Modes',
      title: 'Visual & Bite-Sized',
      subtitle: 'Diagrams & fast summaries',
    ),
    _FreeQuotaTileData(
      icon: Icons.school_rounded,
      color: AppColors.purpleLight,
      metric: '5 Levels',
      title: 'Middle School → Grad',
      subtitle: 'Tailored depth & analogies',
    ),
    _FreeQuotaTileData(
      icon: Icons.play_circle_outline_rounded,
      color: AppColors.cyanLight,
      metric: '1 / step',
      title: 'Cued Video & Tutor Q&A',
      subtitle: 'Exact-second clip + follow-up',
    ),
  ];

  static const List<String> _includedPerks = [
    'Milestone Quizzes & XP Streaks',
    'Saved Session History & Trophies',
  ];

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);
    final bool isTablet = Responsive.isTablet(context);
    final bool isDesktop = Responsive.isDesktop(context);
    final bool isLargeDesktop = Responsive.isLargeDesktop(context);

    final double cardPadding = isMobile
        ? 18
        : (isTablet ? 28 : (isLargeDesktop ? 40 : 32));

    return Column(
      children: [
        // ─── 1. Clean Solid Obsidian Conversion Banner ───────────────────────
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xE0090A14),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.10),
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.50),
                blurRadius: 36,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(23),
            child: Stack(
              children: [
                // Subtle studio dot-matrix texture
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _CtaDotMatrixPainter(
                        color: Colors.white.withValues(alpha: 0.03),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(cardPadding),
                  child: isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              flex: 6,
                              child: _buildConversionCopyColumn(
                                context,
                                isMobile: false,
                                isTablet: false,
                                centered: false,
                              ),
                            ),
                            SizedBox(width: isLargeDesktop ? 36 : 26),
                            Expanded(
                              flex: 6,
                              child: _FreeInstantAccessCard(
                                isMobile: false,
                                isLargeDesktop: isLargeDesktop,
                              ),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildConversionCopyColumn(
                              context,
                              isMobile: isMobile,
                              isTablet: isTablet,
                              centered: true,
                            ),
                            SizedBox(height: isMobile ? 22 : 26),
                            _FreeInstantAccessCard(
                              isMobile: isMobile,
                              isLargeDesktop: false,
                            ),
                          ],
                        ),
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
                    Wrap(
                      spacing: 24,
                      runSpacing: 14,
                      alignment: WrapAlignment.end,
                      children: const [
                        _FooterLink('Terms of Service'),
                        _FooterLink('Privacy Policy'),
                        _FooterLink('Contact Support'),
                        _FooterLink('Documentation'),
                      ],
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

  Widget _buildConversionCopyColumn(
    BuildContext context, {
    required bool isMobile,
    required bool isTablet,
    required bool centered,
  }) {
    final CrossAxisAlignment align = centered
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start;
    final TextAlign textAlign = centered ? TextAlign.center : TextAlign.left;

    return Column(
      crossAxisAlignment: align,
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
            fontSize: isMobile ? 25 : (isTablet ? 32 : 36),
            fontWeight: FontWeight.w900,
            letterSpacing: -0.7,
            height: 1.15,
          ),
          textAlign: textAlign,
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Text(
            'Create your free workspace in seconds and start learning with adaptive AI roadmaps, timestamped video lessons, and interactive quizzes.',
            textAlign: textAlign,
            style: AppTextStyles.body1.copyWith(
              color: const Color(0xFF94A3B8),
              fontSize: isMobile ? 14 : 16,
              height: 1.55,
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Unified capsule trust pills
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: centered ? WrapAlignment.center : WrapAlignment.start,
          children: _trustPills.map((pill) {
            return Container(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 9 : 11,
                vertical: isMobile ? 4 : 5,
              ),
              decoration: BoxDecoration(
                color: pill.color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(9999),
                border: Border.all(color: pill.color.withValues(alpha: 0.30)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(pill.icon, color: pill.color, size: 12),
                  const SizedBox(width: 5),
                  Text(
                    pill.label,
                    style: TextStyle(
                      color: pill.color,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),

        // Primary & Secondary CTA Buttons
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: centered ? WrapAlignment.center : WrapAlignment.start,
          children: [
            _FooterPrimaryActionPill(
              text: 'Get Started Free →',
              onTap: () => context.go('/auth'),
            ),
            _FooterSecondaryActionPill(
              text: 'Compare Plans',
              onTap: () => context.go('/subscription'),
            ),
          ],
        ),
      ],
    );
  }
}

/// Modern Bento card displaying exact Free tier entitlements unlocked upon sign-up.
class _FreeInstantAccessCard extends StatelessWidget {
  final bool isMobile;
  final bool isLargeDesktop;

  const _FreeInstantAccessCard({
    required this.isMobile,
    required this.isLargeDesktop,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 14 : (isLargeDesktop ? 20 : 18)),
      decoration: BoxDecoration(
        color: AppColors.darkPalette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.emerald.withValues(alpha: 0.24),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top Header Row: Title + $0 / MO + INSTANT ACCESS pill
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.emerald.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.emerald.withValues(alpha: 0.35),
                  ),
                ),
                child: const Icon(
                  Icons.bolt_rounded,
                  color: AppColors.emerald,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Free Starter Workspace',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    SizedBox(height: 1),
                    Text(
                      'Unlocked immediately on sign-up',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.emerald.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(9999),
                      border: Border.all(
                        color: AppColors.emerald.withValues(alpha: 0.30),
                      ),
                    ),
                    child: const Text(
                      'INSTANT ACCESS',
                      style: TextStyle(
                        color: AppColors.emerald,
                        fontSize: 9.0,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    '\$0 / mo forever',
                    style: TextStyle(
                      color: Color(0xFFCBD5E1),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 2x2 Bento Grid of Core Free Quotas (1-col fallback below 360px)
          LayoutBuilder(
            builder: (context, constraints) {
              final bool singleCol = constraints.maxWidth < 310;
              final tiles = CtaFooter._freeQuotaTiles;

              if (singleCol) {
                return Column(
                  children: [
                    for (int i = 0; i < tiles.length; i++) ...[
                      if (i > 0) const SizedBox(height: 8),
                      _FreeQuotaBentoTile(tile: tiles[i]),
                    ],
                  ],
                );
              }

              return Column(
                children: [
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _FreeQuotaBentoTile(tile: tiles[0])),
                        const SizedBox(width: 9),
                        Expanded(child: _FreeQuotaBentoTile(tile: tiles[1])),
                      ],
                    ),
                  ),
                  const SizedBox(height: 9),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _FreeQuotaBentoTile(tile: tiles[2])),
                        const SizedBox(width: 9),
                        Expanded(child: _FreeQuotaBentoTile(tile: tiles[3])),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),

          // Included Gamification & History Strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.darkPalette.chipBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
            ),
            child: Wrap(
              spacing: 14,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              children: CtaFooter._includedPerks.map((perk) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.emerald,
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        perk,
                        style: const TextStyle(
                          color: Color(0xFFE2E8F0),
                          fontSize: 11.2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),

          // Setup Readiness Footer
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.emerald,
                ),
              ),
              const SizedBox(width: 7),
              const Expanded(
                child: Text(
                  'Ready in < 15 seconds • Upgrade to Pro or Ultra anytime',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 10.8,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FreeQuotaBentoTile extends StatelessWidget {
  final _FreeQuotaTileData tile;

  const _FreeQuotaBentoTile({required this.tile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: AppColors.darkPalette.chipBackground,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: tile.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: tile.color.withValues(alpha: 0.35),
                  ),
                ),
                child: Icon(tile.icon, color: tile.color, size: 14),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  tile.metric,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: tile.color,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            tile.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.2,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            tile.subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 10.5,
              height: 1.3,
            ),
          ),
        ],
      ),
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
  final VoidCallback onTap;

  const _FooterPrimaryActionPill({required this.text, required this.onTap});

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
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 26),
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
  final VoidCallback onTap;

  const _FooterSecondaryActionPill({required this.text, required this.onTap});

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
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 22),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _isHovered
                  ? Colors.white.withValues(alpha: 0.08)
                  : AppColors.darkPalette.surface,
              borderRadius: BorderRadius.circular(9999),
              border: Border.all(
                color: _isHovered
                    ? Colors.white.withValues(alpha: 0.28)
                    : Colors.white.withValues(alpha: 0.14),
              ),
            ),
            child: Text(
              widget.text,
              style: TextStyle(
                color: _isHovered ? Colors.white : const Color(0xFFCBD5E1),
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.1,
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
          onTap: () => _openInfoModal(context),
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
