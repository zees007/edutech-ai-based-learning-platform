import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/responsive.dart';
import '../../../../core/providers/admin_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/theme_palette.dart';
import '../../../widgets/center_toast.dart';
import 'admin_loading_skeleton.dart';
import 'admin_ui_components.dart';

/// Dashboard-grade Analytics & Metrics hub with share-progress KPI cards,
/// left-side refresh control, interactive Tier Composition Donut + Legend,
/// and Subscription Tier Distribution bar chart.
class AnalyticsTab extends ConsumerStatefulWidget {
  final bool showHeader;

  const AnalyticsTab({super.key, this.showHeader = true});

  @override
  ConsumerState<AnalyticsTab> createState() => _AnalyticsTabState();
}

class _AnalyticsTabState extends ConsumerState<AnalyticsTab> {
  int _touchedPieIndex = -1;

  Color _tierColor(String tierKey, int index) {
    if (tierKey == 'free') return AppColors.slate400;
    if (tierKey == 'pro') return AppColors.adaptiveBlueLight;
    if (tierKey == 'ultra') return AppColors.adaptivePurpleLight;
    final customColors = <Color>[
      AppColors.adaptiveCyanLight,
      AppColors.accentAmber,
      AppColors.accentPink,
      AppColors.accentGreen,
    ];
    return customColors[index % customColors.length];
  }

  int _tierCount(AdminMetrics metrics, String tierKey) {
    if (metrics.tierCounts.containsKey(tierKey)) {
      return metrics.tierCounts[tierKey]!;
    }
    if (tierKey == 'free') return metrics.freeCount;
    if (tierKey == 'pro') return metrics.proCount;
    if (tierKey == 'ultra') return metrics.ultraCount;
    return 0;
  }

  String _shortTierName(AdminMetrics metrics, String tierKey) {
    final raw = metrics.tierNames[tierKey] ?? tierKey;
    final stripped = raw
        .replaceAll(RegExp(r'\s+(Tier|Subscribers)', caseSensitive: false), '')
        .trim();
    if (stripped.isEmpty) return tierKey.toUpperCase();
    return stripped[0].toUpperCase() + stripped.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final metricsAsync = ref.watch(adminMetricsProvider);
    final colors = context.appColors;
    final isMobile = Responsive.isMobile(context);

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: colors.popoverBackground,
      onRefresh: () async {
        ref.invalidate(adminMetricsProvider);
        try {
          await ref.read(adminMetricsProvider.future);
        } catch (_) {}
      },
      child: AdminPageBody(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Header: Reload Icon on the LEFT, followed by Title & Live/Conversion pills ───
            if (widget.showHeader)
              AdminSectionHeader(
                leading: _buildReloadButton(metricsAsync, context),
                title: 'Platform Metrics & Subscription Distribution',
                subtitle:
                    'Real-time overview of your platform\'s user base and subscription health',
                badge: _buildHeaderBadges(metricsAsync.asData?.value),
              )
            else
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  _buildReloadButton(metricsAsync, context),
                  _buildLiveBadge(),
                  if (metricsAsync.asData?.value != null)
                    _buildPaidConversionBadge(
                      context,
                      metricsAsync.asData!.value,
                    ),
                ],
              ),
            SizedBox(height: isMobile ? 20 : 28),

            metricsAsync.when(
              skipLoadingOnRefresh: true,
              data: (metrics) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Dashboard-style Metric Cards
                  _buildMetricCardsRow(context, metrics, isMobile),
                  SizedBox(height: isMobile ? 24 : 32),

                  // Interactive Dual-Panel Analytics Hub (Donut Composition + Bar Distribution)
                  _buildAnalyticsChartsHub(context, metrics, isMobile),
                ],
              ),
              loading: () =>
                  const AdminTableSkeleton(showMetricsRow: true, rowCount: 4),
              error: (err, _) => AdminErrorCard(
                message: err.toString(),
                onRetry: () => ref.invalidate(adminMetricsProvider),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderBadges(AdminMetrics? metrics) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _buildLiveBadge(),
        if (metrics != null) _buildPaidConversionBadge(context, metrics),
      ],
    );
  }

  Widget _buildLiveBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.accentGreen.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.accentGreen.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.accentGreen,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            'Live',
            style: AppTextStyles.captionBold.copyWith(
              color: AppColors.accentGreen,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaidConversionBadge(BuildContext context, AdminMetrics metrics) {
    final total = metrics.totalUsers;
    final free = _tierCount(metrics, 'free');
    final paid = (total - free).clamp(0, total);
    final paidPct = total > 0 ? (paid / total) * 100 : 0.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.auto_graph_rounded,
            size: 13,
            color: AppColors.adaptiveBlueLight,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              '${paidPct.toStringAsFixed(1)}% Paid',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.captionBold.copyWith(
                color: AppColors.adaptiveBlueLight,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReloadButton(
    AsyncValue<AdminMetrics> metricsAsync,
    BuildContext context,
  ) {
    final isLoading = metricsAsync.isLoading;
    final colors = context.appColors;
    final accent = AppColors.primary;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Tooltip(
        message: 'Reload analytics',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: isLoading
                ? null
                : () {
                    ref.invalidate(adminMetricsProvider);
                    CenterToast.showInfo(
                      context,
                      'Reloading platform analytics...',
                      title: 'Refreshing Metrics',
                    );
                  },
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colors.surfaceSubtle,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isLoading
                      ? accent.withValues(alpha: 0.6)
                      : colors.border,
                ),
              ),
              child: Center(
                child: isLoading
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: accent,
                        ),
                      )
                    : Icon(Icons.refresh_rounded, color: accent, size: 22),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCardsRow(
    BuildContext context,
    AdminMetrics metrics,
    bool isMobile,
  ) {
    final total = metrics.totalUsers;
    String shareBadge(int count) {
      if (total <= 0) return '0% share';
      return '${((count / total) * 100).round()}% share';
    }

    double shareFraction(int count) {
      if (total <= 0) return 0.0;
      return (count / total).clamp(0.0, 1.0);
    }

    final cards = <_MetricCardData>[
      _MetricCardData(
        label: 'Total Users',
        value: metrics.totalUsers,
        icon: Icons.people_rounded,
        iconColor: AppColors.primary,
        badgeText: 'All Accounts',
        progress: metrics.totalUsers > 0 ? 1.0 : 0.0,
      ),
    ];

    final tierKeys = metrics.tierCounts.isNotEmpty
        ? metrics.tierCounts.keys.toList()
        : ['free', 'pro', 'ultra'];

    int customIndex = 0;
    for (final tier in tierKeys) {
      if (tier == 'free') {
        final count = metrics.tierCounts['free'] ?? metrics.freeCount;
        cards.add(
          _MetricCardData(
            label: 'Free Tier',
            value: count,
            icon: Icons.person_outline_rounded,
            iconColor: AppColors.slate400,
            badgeText: shareBadge(count),
            progress: shareFraction(count),
          ),
        );
      } else if (tier == 'pro') {
        final count = metrics.tierCounts['pro'] ?? metrics.proCount;
        cards.add(
          _MetricCardData(
            label: 'Pro Subscribers',
            value: count,
            icon: Icons.star_outline_rounded,
            iconColor: AppColors.adaptiveBlueLight,
            badgeText: shareBadge(count),
            progress: shareFraction(count),
          ),
        );
      } else if (tier == 'ultra') {
        final count = metrics.tierCounts['ultra'] ?? metrics.ultraCount;
        cards.add(
          _MetricCardData(
            label: 'Ultra Subscribers',
            value: count,
            icon: Icons.diamond_outlined,
            iconColor: AppColors.adaptivePurpleLight,
            badgeText: shareBadge(count),
            progress: shareFraction(count),
          ),
        );
      } else {
        final tierName =
            metrics.tierNames[tier] ?? '${tier.toUpperCase()} Subscribers';
        final color = _tierColor(tier, customIndex);
        customIndex++;
        final count = metrics.tierCounts[tier] ?? 0;
        cards.add(
          _MetricCardData(
            label: tierName.endsWith('Tier') || tierName.endsWith('Subscribers')
                ? tierName
                : '$tierName Subscribers',
            value: count,
            icon: Icons.workspace_premium_outlined,
            iconColor: color,
            badgeText: shareBadge(count),
            progress: shareFraction(count),
          ),
        );
      }
    }

    cards.add(
      _MetricCardData(
        label: 'System Roles',
        value: metrics.totalRoles,
        icon: Icons.shield_outlined,
        iconColor: AppColors.accentGreen,
        badgeText: 'Active RBAC',
        progress: metrics.totalRoles > 0 ? 1.0 : 0.0,
      ),
    );

    final isDesktopOrLarge =
        Responsive.isDesktop(context) || Responsive.isLargeDesktop(context);
    final isTablet = Responsive.isTablet(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final int crossAxisCount;
        if (constraints.maxWidth < 340) {
          crossAxisCount = 1;
        } else if (isMobile) {
          crossAxisCount = 2;
        } else if (isTablet || !isDesktopOrLarge) {
          crossAxisCount = 3;
        } else {
          crossAxisCount = cards.length > 5 ? 5 : cards.length;
        }

        final spacing = isMobile ? 12.0 : 16.0;
        final width =
            (constraints.maxWidth - (crossAxisCount - 1) * spacing) /
            crossAxisCount;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards.map((card) {
            return SizedBox(
              width: width,
              child: AdminKpiCard(
                label: card.label,
                value: '${card.value}',
                icon: card.icon,
                iconColor: card.iconColor,
                badgeText: card.badgeText,
                progress: card.progress,
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildAnalyticsChartsHub(
    BuildContext context,
    AdminMetrics metrics,
    bool isMobile,
  ) {
    final isDesktop =
        Responsive.isDesktop(context) || Responsive.isLargeDesktop(context);
    final tiers = metrics.tierCounts.isNotEmpty
        ? metrics.tierCounts.keys.toList()
        : ['free', 'pro', 'ultra'];

    final total = tiers.fold<int>(
      0,
      (sum, t) => sum + _tierCount(metrics, t),
    );

    if (total == 0) {
      return AdminSurfaceCard(
        borderRadius: 20,
        child: SizedBox(
          height: 240,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.pie_chart_outline_rounded,
                  size: 40,
                  color: context.appColors.textSecondary.withValues(alpha: 0.5),
                ),
                const SizedBox(height: 10),
                Text(
                  'No subscription data available yet',
                  style: AppTextStyles.body2.copyWith(
                    color: context.appColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final compositionCard = _buildCompositionDonutCard(
      context,
      metrics,
      tiers,
      total,
      isMobile,
    );
    final barChartCard = _buildDistributionBarCard(
      context,
      metrics,
      tiers,
      isMobile,
    );

    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 5, child: compositionCard),
          const SizedBox(width: 20),
          Expanded(flex: 7, child: barChartCard),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [compositionCard, const SizedBox(height: 20), barChartCard],
    );
  }

  Widget _buildCompositionDonutCard(
    BuildContext context,
    AdminMetrics metrics,
    List<String> tiers,
    int total,
    bool isMobile,
  ) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final accent = AppColors.adaptivePurpleLight;

    final focusedTier =
        (_touchedPieIndex >= 0 && _touchedPieIndex < tiers.length)
        ? tiers[_touchedPieIndex]
        : null;
    final focusedCount = focusedTier != null
        ? _tierCount(metrics, focusedTier)
        : total;
    final focusedPct = total > 0 ? (focusedCount / total) * 100 : 0.0;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
        boxShadow: isDark ? null : colors.cardShadow,
      ),
      padding: EdgeInsets.all(isMobile ? 16 : 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.donut_large_rounded, color: accent, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tier Composition',
                      style: AppTextStyles.h4.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: isMobile ? 16 : 18,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Interactive account breakdown by plan',
                      style: AppTextStyles.caption.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 380;
              final donut = SizedBox(
                width: 150,
                height: 150,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      PieChartData(
                        pieTouchData: PieTouchData(
                          touchCallback: (event, response) {
                            setState(() {
                              if (!event.isInterestedForInteractions ||
                                  response == null ||
                                  response.touchedSection == null) {
                                _touchedPieIndex = -1;
                                return;
                              }
                              _touchedPieIndex =
                                  response.touchedSection!.touchedSectionIndex;
                            });
                          },
                        ),
                        borderData: FlBorderData(show: false),
                        sectionsSpace: 3,
                        centerSpaceRadius: 46,
                        sections: tiers.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final tierKey = entry.value;
                          final count = _tierCount(metrics, tierKey).toDouble();
                          final isTouched = idx == _touchedPieIndex;
                          final color = _tierColor(tierKey, idx);
                          return PieChartSectionData(
                            color: color,
                            value: count > 0 ? count : 0.001,
                            title: '',
                            radius: isTouched ? 24 : 18,
                          );
                        }).toList(),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          focusedTier != null
                              ? '${focusedPct.toStringAsFixed(0)}%'
                              : '$total accts',
                          style: AppTextStyles.subtitle1.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          focusedTier != null
                              ? _shortTierName(metrics, focusedTier)
                              : 'Active Split',
                          style: AppTextStyles.caption.copyWith(
                            color: colors.textSecondary,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );

              final legend = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: tiers.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final tierKey = entry.value;
                  final count = _tierCount(metrics, tierKey);
                  final pct = total > 0 ? (count / total) * 100 : 0.0;
                  final color = _tierColor(tierKey, idx);
                  final shortName = _shortTierName(metrics, tierKey);
                  final isFocused = _touchedPieIndex == idx;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isFocused
                            ? color.withValues(alpha: 0.12)
                            : colors.surfaceSubtle.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isFocused
                              ? color.withValues(alpha: 0.5)
                              : colors.border.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              shortName,
                              style: AppTextStyles.captionBold.copyWith(
                                color: colors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            '$count users (${pct.toStringAsFixed(0)}%)',
                            style: AppTextStyles.caption.copyWith(
                              color: colors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );

              if (compact) {
                return Column(
                  children: [
                    Center(child: donut),
                    const SizedBox(height: 18),
                    legend,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  donut,
                  const SizedBox(width: 20),
                  Expanded(child: legend),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDistributionBarCard(
    BuildContext context,
    AdminMetrics metrics,
    List<String> tiers,
    bool isMobile,
  ) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    final barWidth = isMobile
        ? (tiers.length > 4 ? 20.0 : 28.0)
        : (tiers.length > 4 ? 28.0 : 38.0);

    final total = tiers.fold<int>(
      0,
      (sum, t) => sum + _tierCount(metrics, t),
    );

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
        boxShadow: isDark ? null : colors.cardShadow,
      ),
      padding: EdgeInsets.all(isMobile ? 16 : 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.bar_chart_rounded,
                  color: AppColors.adaptiveBlueLight,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Subscription Tier Distribution',
                      style: AppTextStyles.h4.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: isMobile ? 16 : 18,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Subscriber volume comparison across active tiers',
                      style: AppTextStyles.caption.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: isMobile ? 220 : 240,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceEvenly,
                maxY: metrics.totalUsers > 0
                    ? (metrics.totalUsers * 1.2).toDouble()
                    : 10.0,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) =>
                        colors.popoverBackground.withValues(alpha: 0.96),
                    tooltipRoundedRadius: 10,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      if (groupIndex < 0 || groupIndex >= tiers.length) {
                        return null;
                      }
                      final tierKey = tiers[groupIndex];
                      final name =
                          metrics.tierNames[tierKey] ?? tierKey.toUpperCase();
                      final count = rod.toY.toInt();
                      final pct = total > 0 ? (count / total) * 100 : 0.0;
                      return BarTooltipItem(
                        '$name\n$count users (${pct.toStringAsFixed(1)}%)',
                        AppTextStyles.caption.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: AppTextStyles.caption.copyWith(
                            color: colors.textSecondary,
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 34,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx >= 0 && idx < tiers.length) {
                          final tierKey = tiers[idx];
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              _shortTierName(metrics, tierKey),
                              style: AppTextStyles.label.copyWith(
                                color: colors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: (metrics.totalUsers / 4)
                      .ceilToDouble()
                      .clamp(1.0, double.infinity),
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: colors.border.withValues(alpha: 0.7),
                    strokeWidth: 0.5,
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: tiers.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final tierKey = entry.value;
                  final count = _tierCount(metrics, tierKey).toDouble();
                  final color = _tierColor(tierKey, idx);
                  return _makeBarGroup(context, idx, count, color, barWidth);
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  BarChartGroupData _makeBarGroup(
    BuildContext context,
    int x,
    double y,
    Color color,
    double barWidth,
  ) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          width: barWidth,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(8),
            topRight: Radius.circular(8),
          ),
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [color.withValues(alpha: 0.55), color],
          ),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            color: context.appColors.border.withValues(alpha: 0.22),
          ),
        ),
      ],
    );
  }
}

class _MetricCardData {
  final String label;
  final int value;
  final IconData icon;
  final Color iconColor;
  final String badgeText;
  final double progress;

  _MetricCardData({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.badgeText,
    required this.progress,
  });
}
