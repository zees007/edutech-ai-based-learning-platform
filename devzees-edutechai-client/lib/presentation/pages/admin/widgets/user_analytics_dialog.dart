import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/responsive.dart';
import '../../../../core/providers/dashboard_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/theme_palette.dart';
import '../../../../data/models/admin/user_response.dart';
import '../../../../data/models/dashboard/dashboard_response.dart';
import '../../../widgets/app_gradient_spinner.dart';
import '../../../widgets/date_range_filter_dropdown.dart';
import '../../../widgets/gradient_button.dart';
import '../../dashboard/widgets/daily_activity_heatmap_card.dart';
import '../../dashboard/widgets/dashboard_kpi_cards.dart';
import '../../dashboard/widgets/learner_standing_hud.dart';
import '../../dashboard/widgets/learning_mode_distribution_card.dart';
import '../../dashboard/widgets/milestone_achievements_card.dart';
import '../../dashboard/widgets/quiz_trend_card.dart';
import '../../dashboard/widgets/topic_breakdown_card.dart';
import '../../dashboard/widgets/weak_concepts_card.dart';
import 'tier_badge.dart';

/// Modal inspection dialog that enables admins to inspect any registered learner's
/// all-time gamification standing, KPI metrics, quiz accuracy curves, weak concepts,
/// and permanent 6-tier prestige trophies without leaving the User Directory.
class UserAnalyticsDialog extends ConsumerStatefulWidget {
  final AdminUserResponse user;

  const UserAnalyticsDialog({super.key, required this.user});

  static Future<void> show(BuildContext context, AdminUserResponse user) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => UserAnalyticsDialog(user: user),
    );
  }

  @override
  ConsumerState<UserAnalyticsDialog> createState() =>
      _UserAnalyticsDialogState();
}

class _UserAnalyticsDialogState extends ConsumerState<UserAnalyticsDialog> {
  String _selectedTimeRange = '30d';
  DateTime? _customStartDate;
  DateTime? _customEndDate;

  UserDashboardParams _buildParams() {
    return UserDashboardParams(
      userId: widget.user.id,
      timeRange: _selectedTimeRange,
      startDate: _selectedTimeRange == 'custom' ? _customStartDate : null,
      endDate: _selectedTimeRange == 'custom' ? _customEndDate : null,
    );
  }

  Widget _buildDateFilterDropdown({
    required bool isMobile,
    bool fullWidth = false,
  }) {
    return DateRangeFilterDropdown(
      activeRange: _selectedTimeRange,
      customStart: _customStartDate,
      customEnd: _customEndDate,
      isMobile: isMobile,
      fullWidth: fullWidth,
      onRangeChanged: (val) {
        setState(() {
          _selectedTimeRange = val;
          if (val != 'custom') {
            _customStartDate = null;
            _customEndDate = null;
          }
        });
      },
      onCustomRangeSelected: (start, end) {
        setState(() {
          _selectedTimeRange = 'custom';
          _customStartDate = start;
          _customEndDate = end;
        });
      },
      onResetCustomRange: () {
        setState(() {
          _selectedTimeRange = '30d';
          _customStartDate = null;
          _customEndDate = null;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isMobile = Responsive.isMobile(context);
    final user = widget.user;
    final tier = user.subscription?.tier ?? 'free';
    final params = _buildParams();
    final dashboardAsync = ref.watch(userDashboardFutureProvider(params));
    final standingAsync = ref.watch(userStandingFutureProvider(user.id));

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 20,
        vertical: isMobile ? 16 : 24,
      ),
      child: Container(
        width: isMobile ? double.maxFinite : 1140,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.92,
        ),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(isMobile ? 18 : 24),
          border: Border.all(
            color: colors.border,
            width: 1.2,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(isMobile ? 17 : 23),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ─── DIALOG HEADER ──────────────────────────────────────────
                _buildHeader(context, user, tier, standingAsync),

                Divider(height: 1, color: colors.border),

                // ─── DIALOG BODY ────────────────────────────────────────────
                Expanded(
                  child: dashboardAsync.when(
                    data: (data) => _buildDashboardContent(
                      context,
                      data,
                      standingAsync,
                    ),
                    loading: () => _buildLoadingSkeleton(),
                    error: (err, _) =>
                        _buildErrorView(context, err.toString()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    AdminUserResponse user,
    String tier,
    AsyncValue<LearnerStanding> standingAsync,
  ) {
    final colors = context.appColors;

    final refreshButton = IconButton(
      tooltip: 'Refresh Analytics',
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 32, height: 32),
      visualDensity: VisualDensity.compact,
      icon: Icon(
        Icons.refresh_rounded,
        size: 20,
        color: colors.textSecondary,
      ),
      onPressed: () {
        final params = _buildParams();
        ref.invalidate(userDashboardFutureProvider(params));
        ref.invalidate(userStandingFutureProvider(user.id));
      },
    );
    final closeButton = IconButton(
      tooltip: 'Close',
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 32, height: 32),
      visualDensity: VisualDensity.compact,
      icon: Icon(
        Icons.close_rounded,
        size: 20,
        color: colors.textSecondary,
      ),
      onPressed: () => Navigator.of(context).pop(),
    );

    final userIdentity = Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                '${user.firstName} ${user.lastName}',
                style: AppTextStyles.h4.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              TierBadge(tier: tier),
            ],
          ),
          const SizedBox(height: 3),
          Row(
            children: [
              Flexible(
                child: Text(
                  user.country != null && user.country!.isNotEmpty
                      ? '${user.email} • ${user.country}'
                      : user.email,
                  style: AppTextStyles.caption.copyWith(
                    color: colors.textSecondary,
                    fontSize: 12,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    final avatar = Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        gradient: colors.primaryGradient,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.28),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Text(
          '${user.firstName.isNotEmpty ? user.firstName[0] : ""}${user.lastName.isNotEmpty ? user.lastName[0] : ""}'
              .toUpperCase(),
          style: AppTextStyles.subtitle2.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= Responsive.mobileBreakpoint;

        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 24 : 16,
            vertical: isWide ? 16 : 14,
          ),
          decoration: BoxDecoration(
            color: colors.topBarBackground,
          ),
          child: isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    avatar,
                    const SizedBox(width: 14),
                    userIdentity,
                    const SizedBox(width: 16),
                    _buildDateFilterDropdown(isMobile: false),
                    const SizedBox(width: 8),
                    refreshButton,
                    const SizedBox(width: 4),
                    closeButton,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        avatar,
                        const SizedBox(width: 12),
                        userIdentity,
                        const SizedBox(width: 8),
                        closeButton,
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: _buildDateFilterDropdown(
                            isMobile: true,
                            fullWidth: true,
                          ),
                        ),
                        const SizedBox(width: 8),
                        refreshButton,
                      ],
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildDashboardContent(
    BuildContext context,
    dynamic data,
    AsyncValue<LearnerStanding> standingAsync,
  ) {
    final isMobile = Responsive.isMobile(context);

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 14 : 24,
        vertical: isMobile ? 16 : 20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. All-Time Gamification Standing HUD
          LearnerStandingHud(
            standingOverride: standingAsync,
            fallbackSummary: data.summary,
            fallbackAchievements: data.achievements,
          ),
          const SizedBox(height: 20),

          // 2. 4-KPI Summary Grid
          DashboardKpiCards(summary: data.summary),
          const SizedBox(height: 20),

          // 3. Quiz Accuracy Trendline
          QuizTrendCard(quizMetrics: data.quizMetrics),
          const SizedBox(height: 20),

          // 4. Full-Width Topic Mastery Breakdown
          TopicBreakdownCard(
            topicBreakdown: data.topicBreakdown,
            isReadOnly: true,
          ),
          const SizedBox(height: 20),

          // 5. Learning Mode Distribution & Milestone Trophies
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= Responsive.mobileBreakpoint;
              if (isWide) {
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 4,
                        child: LearningModeDistributionCard(
                          modeDistribution: data.modeDistribution,
                          isCompact:
                              constraints.maxWidth < Responsive.tabletBreakpoint,
                          stretchHeight: true,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 8,
                        child: MilestoneAchievementsCard(
                          achievements: data.achievements,
                          crossAxisCount:
                              constraints.maxWidth >= Responsive.tabletBreakpoint
                              ? 3
                              : 2,
                        ),
                      ),
                    ],
                  ),
                );
              } else {
                return Column(
                  children: [
                    LearningModeDistributionCard(
                      modeDistribution: data.modeDistribution,
                    ),
                    const SizedBox(height: 16),
                    MilestoneAchievementsCard(achievements: data.achievements),
                  ],
                );
              }
            },
          ),
          const SizedBox(height: 20),

          // 6. Daily Activity Log & Weak Concepts (Exact Same Height on Wide)
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= Responsive.mobileBreakpoint;
              if (isWide) {
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 5,
                        child: DailyActivityHeatmapCard(
                          activityHeatmap: data.activityHeatmap,
                          stretchHeight: true,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 7,
                        child: WeakConceptsCard(
                          weakConcepts:
                              data.quizMetrics.conceptsNeedingReinforcement,
                          stretchHeight: true,
                          showReviewButton: false,
                        ),
                      ),
                    ],
                  ),
                );
              } else {
                return Column(
                  children: [
                    DailyActivityHeatmapCard(
                      activityHeatmap: data.activityHeatmap,
                    ),
                    const SizedBox(height: 16),
                    WeakConceptsCard(
                      weakConcepts:
                          data.quizMetrics.conceptsNeedingReinforcement,
                      showReviewButton: false,
                    ),
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return const Center(
      child: AppGradientSpinner(
        label: 'Loading learner analytics...',
      ),
    );
  }

  Widget _buildErrorView(BuildContext context, String errorMsg) {
    final colors = context.appColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 44,
              color: AppColors.adaptiveRoseLight,
            ),
            const SizedBox(height: 12),
            Text(
              'Failed to Load Learner Analytics',
              style: AppTextStyles.h4.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              errorMsg,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            GradientButton(
              height: 40,
              borderRadius: BorderRadius.circular(12),
              icon: Icons.refresh_rounded,
              iconFirst: true,
              text: 'Try Again',
              onPressed: () {
                final params = _buildParams();
                ref.invalidate(userDashboardFutureProvider(params));
                ref.invalidate(userStandingFutureProvider(widget.user.id));
              },
            ),
          ],
        ),
      ),
    );
  }
}
