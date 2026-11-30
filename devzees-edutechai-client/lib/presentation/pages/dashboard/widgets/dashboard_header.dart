import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/dashboard_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/theme_palette.dart';
import '../../../../data/models/dashboard/dashboard_response.dart';
import '../../../widgets/date_range_filter_dropdown.dart';
import '../../../widgets/gradient_text.dart';
import '../../../widgets/theme_toggle_button.dart';
import 'learner_standing_hud.dart';

/// Consolidated, ultra-premium Analytics Command Hub Header.
///
/// Features a two-tier persistent architecture:
/// - TIER 1: All-Time Learner Standing HUD Top Bar with prestige trophy title,
///   total XP badge, next milestone progress, streaks, and the Theme Toggle Button
///   pinned at the top right.
/// - TIER 2: Analytics Filter Sub-Bar placed directly below Tier 1, featuring
///   the "Growth & Mastery Analytics" title, period date range dropdown, and sync button.
class DashboardHeader extends ConsumerWidget {
  final VoidCallback onRefresh;
  final bool isRefreshing;
  final DashboardSummary? fallbackSummary;
  final List<AchievementItem>? fallbackAchievements;

  const DashboardHeader({
    super.key,
    required this.onRefresh,
    this.isRefreshing = false,
    this.fallbackSummary,
    this.fallbackAchievements,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDarkMode;
    final dashboardState = ref.watch(dashboardProvider);
    final activeRange = dashboardState.timeRange;
    final customStart = dashboardState.customStart;
    final customEnd = dashboardState.customEnd;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 950;
        final isMobile = constraints.maxWidth < 600;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ─── TIER 1: Pinned Learner Standing Top Bar (With Theme Toggle at right) ───
            LearnerStandingHud(
              isTopBar: true,
              showBottomBorder: false,
              fallbackSummary: fallbackSummary,
              fallbackAchievements: fallbackAchievements,
              trailing: const ThemeToggleButton(size: 30),
            ),

            // ─── TIER 2: Analytics Filter Sub-Bar (Directly below Tier 1) ───
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 16 : (isMobile ? 10 : 14),
                vertical: isDesktop ? 8 : (isMobile ? 6 : 7),
              ),
              decoration: BoxDecoration(
                color: context.appColors.topBarBackground,
                border: Border(
                  bottom: BorderSide(
                    color: isDark
                        ? context.appColors.scaffoldBackground
                        : const Color(0xFFF1F5F9),
                    width: 1.0,
                  ),
                ),
              ),
              child: isDesktop
                  ? _buildDesktopSubBar(
                      context: context,
                      ref: ref,
                      activeRange: activeRange,
                      customStart: customStart,
                      customEnd: customEnd,
                      isCompact: constraints.maxWidth < 1100,
                    )
                  : isMobile
                  ? _buildMobileSubBar(
                      context: context,
                      ref: ref,
                      activeRange: activeRange,
                      customStart: customStart,
                      customEnd: customEnd,
                    )
                  : _buildTabletSubBar(
                      context: context,
                      ref: ref,
                      activeRange: activeRange,
                      customStart: customStart,
                      customEnd: customEnd,
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDateDropdown(
    WidgetRef ref, {
    required String activeRange,
    required DateTime? customStart,
    required DateTime? customEnd,
    bool isMobile = false,
    bool fullWidth = false,
  }) {
    return DateRangeFilterDropdown(
      activeRange: activeRange,
      customStart: customStart,
      customEnd: customEnd,
      isMobile: isMobile,
      fullWidth: fullWidth,
      onRangeChanged: (val) {
        ref.read(dashboardProvider.notifier).setTimeRange(val);
      },
      onCustomRangeSelected: (start, end) async {
        await ref
            .read(dashboardProvider.notifier)
            .setCustomDateRange(start, end);
      },
      onResetCustomRange: () {
        ref.read(dashboardProvider.notifier).setTimeRange('30d');
      },
    );
  }

  // ─── DESKTOP SUB-BAR ────────────────────────────────────────────────────────
  Widget _buildDesktopSubBar({
    required BuildContext context,
    required WidgetRef ref,
    required String activeRange,
    required DateTime? customStart,
    required DateTime? customEnd,
    bool isCompact = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Left: Context Block (Growth & Mastery Analytics) wrapped in Expanded
        Expanded(
          child: _buildContextBlock(
            context: context,
            isMobile: false,
            isCompact: isCompact,
          ),
        ),
        SizedBox(width: isCompact ? 8 : 12),
        // Right: Date Dropdown + Sync All Button
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDateDropdown(
              ref,
              activeRange: activeRange,
              customStart: customStart,
              customEnd: customEnd,
            ),
            const SizedBox(width: 8),
            _DashboardRefreshButton(
              isRefreshing: isRefreshing,
              onRefresh: onRefresh,
              isCompact: isCompact,
            ),
          ],
        ),
      ],
    );
  }

  // ─── TABLET SUB-BAR ─────────────────────────────────────────────────────────
  Widget _buildTabletSubBar({
    required BuildContext context,
    required WidgetRef ref,
    required String activeRange,
    required DateTime? customStart,
    required DateTime? customEnd,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: _buildContextBlock(
            context: context,
            isMobile: false,
            isCompact: true,
          ),
        ),
        const SizedBox(width: 8),
        _buildDateDropdown(
          ref,
          activeRange: activeRange,
          customStart: customStart,
          customEnd: customEnd,
          isMobile: true,
        ),
        const SizedBox(width: 6),
        _DashboardRefreshButton(
          isRefreshing: isRefreshing,
          onRefresh: onRefresh,
          isCompact: true,
        ),
      ],
    );
  }

  // ─── MOBILE SUB-BAR ─────────────────────────────────────────────────────────
  Widget _buildMobileSubBar({
    required BuildContext context,
    required WidgetRef ref,
    required String activeRange,
    required DateTime? customStart,
    required DateTime? customEnd,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: _buildContextBlock(
                context: context,
                isMobile: true,
                isCompact: true,
              ),
            ),
            const SizedBox(width: 6),
            _DashboardRefreshButton(
              isRefreshing: isRefreshing,
              onRefresh: onRefresh,
              isCompact: true,
            ),
          ],
        ),
        const SizedBox(height: 6),
        _buildDateDropdown(
          ref,
          activeRange: activeRange,
          customStart: customStart,
          customEnd: customEnd,
          isMobile: true,
          fullWidth: true,
        ),
      ],
    );
  }

  // ─── CONTEXT & IDENTITY BLOCK ──────────────────────────────────────────────
  Widget _buildContextBlock({
    required BuildContext context,
    bool isMobile = false,
    bool isCompact = false,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Glowing Gradient Hero Squircle Badge (Same in Light and Dark Mode)
        Container(
          width: isMobile ? 30 : (isCompact ? 32 : 36),
          height: isMobile ? 30 : (isCompact ? 32 : 36),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.28),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Center(
            child: Icon(
              Icons.leaderboard_rounded,
              color: Colors.white,
              size: isMobile ? 16 : (isCompact ? 17 : 19),
            ),
          ),
        ),
        SizedBox(width: isCompact ? 8 : 10),
        Flexible(
          child: Tooltip(
            triggerMode: TooltipTriggerMode.tap,
            message:
                'Growth & Mastery Analytics\nPerformance metrics, concept mastery, and quiz comprehension',
            child: GradientText(
              'Growth & Mastery Analytics',
              gradient: AppColors.primaryGradient,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.h4.copyWith(
                fontSize: isMobile ? 15.0 : (isCompact ? 17.0 : 19.0),
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Dynamic Live Sync / Refresh button with micro-animation and state feedback.
class _DashboardRefreshButton extends StatefulWidget {
  final bool isRefreshing;
  final VoidCallback onRefresh;
  final bool isCompact;

  const _DashboardRefreshButton({
    required this.isRefreshing,
    required this.onRefresh,
    this.isCompact = false,
  });

  @override
  State<_DashboardRefreshButton> createState() =>
      _DashboardRefreshButtonState();
}

class _DashboardRefreshButtonState extends State<_DashboardRefreshButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (widget.isRefreshing) {
      _animController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant _DashboardRefreshButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRefreshing && !_animController.isAnimating) {
      _animController.repeat();
    } else if (!widget.isRefreshing && _animController.isAnimating) {
      _animController.stop();
      _animController.reset();
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final primaryBlue = AppColors.primary;

    final Color borderColor = _isHovered
        ? primaryBlue
        : primaryBlue.withValues(alpha: 0.60);

    final Color iconColor = widget.isRefreshing
        ? (isDark ? const Color(0xFF22D3EE) : primaryBlue)
        : primaryBlue;

    return Tooltip(
      triggerMode: TooltipTriggerMode.tap,
      message: widget.isRefreshing
          ? 'Syncing learning analytics with latest progress...'
          : 'Sync All: refresh metrics and study records',
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        cursor: widget.isRefreshing
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        child: GestureDetector(
          onTap: widget.isRefreshing ? null : widget.onRefresh,
          child: Container(
            height: 32,
            padding: EdgeInsets.symmetric(
              horizontal: widget.isCompact ? 8 : 10,
            ),
            decoration: BoxDecoration(
              color: _isHovered
                  ? primaryBlue.withValues(alpha: 0.16)
                  : primaryBlue.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: borderColor, width: 1.0),
              boxShadow: [
                if (_isHovered)
                  BoxShadow(
                    color: primaryBlue.withValues(alpha: 0.30),
                    blurRadius: 8,
                    spreadRadius: 0.5,
                    offset: const Offset(0, 1),
                  ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: primaryBlue.withValues(
                      alpha: widget.isRefreshing ? 0.30 : 0.22,
                    ),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Center(
                    child: RotationTransition(
                      turns: _animController,
                      child: Icon(
                        Icons.sync_rounded,
                        size: 11.5,
                        color: iconColor,
                      ),
                    ),
                  ),
                ),
                if (!widget.isCompact) ...[
                  const SizedBox(width: 6),
                  Text(
                    widget.isRefreshing ? 'Syncing...' : 'Sync All',
                    style: AppTextStyles.subtitle2.copyWith(
                      color: context.appColors.textPrimary,
                      fontSize: 12.0,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
