import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/responsive.dart';
import '../../../../core/providers/feedback_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/theme_palette.dart';
import '../../../../data/models/feedback/feedback_model.dart';
import '../../../widgets/center_toast.dart';
import '../../../widgets/gradient_button.dart';
import 'admin_data_table.dart';
import 'admin_loading_skeleton.dart';
import 'admin_ui_components.dart';

/// Admin Tab for moderating student feedback, selecting featured homepage testimonials,
/// and recording internal administrative moderation notes.
class FeedbackManagementTab extends ConsumerStatefulWidget {
  final bool showHeader;

  const FeedbackManagementTab({super.key, this.showHeader = true});

  @override
  ConsumerState<FeedbackManagementTab> createState() =>
      _FeedbackManagementTabState();
}

class _FeedbackManagementTabState extends ConsumerState<FeedbackManagementTab> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatus = 'pending';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(adminFeedbackProvider.notifier).loadFeedbacks(status: 'pending');
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onStatusFilterChanged(String status) {
    setState(() {
      _selectedStatus = status;
    });
    ref
        .read(adminFeedbackProvider.notifier)
        .loadFeedbacks(
          status: status,
          query: _searchController.text.trim(),
          page: 0,
        );
  }

  void _onSearchSubmitted(String query) {
    ref
        .read(adminFeedbackProvider.notifier)
        .loadFeedbacks(status: _selectedStatus, query: query.trim(), page: 0);
  }

  void _clearSearch() {
    _searchController.clear();
    ref
        .read(adminFeedbackProvider.notifier)
        .loadFeedbacks(status: _selectedStatus, query: '', page: 0);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(adminFeedbackProvider);
    final metrics = state.metrics;
    final colors = context.appColors;
    final isMobile = Responsive.isMobile(context);

    return AdminPageBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.showHeader) ...[
            // Section Header
            const AdminSectionHeader(
              icon: Icons.rate_review_rounded,
              title: 'Feedback & Testimonials Moderation',
              subtitle:
                  'Review feedback submitted by learners upon session completion, manage homepage featured testimonials, and maintain internal notes.',
            ),
            SizedBox(height: isMobile ? 16 : 24),
          ],

          // KPI Cards
          _buildMetricsRow(context, metrics, isMobile),
          SizedBox(height: isMobile ? 20 : 32),

          Container(width: double.infinity, height: 1, color: colors.border),
          SizedBox(height: isMobile ? 16 : 24),

          // Filter bar & Search box
          _buildFilterAndSearchRow(state, isMobile),
          const SizedBox(height: 12),

          // Background re-fetch subtle indicator
          if (state.isLoading && state.items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ClipRRect(
                borderRadius: const BorderRadius.all(Radius.circular(2)),
                child: LinearProgressIndicator(
                  minHeight: 2,
                  backgroundColor: Colors.transparent,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.primary,
                  ),
                ),
              ),
            )
          else
            const SizedBox(height: 8),

          // Data Table / Loading / Error
          if (state.isLoading && state.items.isEmpty)
            const AdminTableSkeleton(rowCount: 5)
          else if (state.errorMessage != null && state.items.isEmpty)
            AdminErrorCard(
              message: state.errorMessage!,
              onRetry: () =>
                  ref.read(adminFeedbackProvider.notifier).loadFeedbacks(),
            )
          else
            _buildFeedbackTable(state, isMobile),
        ],
      ),
    );
  }

  Widget _buildMetricsRow(
    BuildContext context,
    AdminFeedbackSummaryMetrics? metrics,
    bool isMobile,
  ) {
    final total = metrics?.totalCount ?? 0;
    String pctLabel(int count) {
      if (total <= 0) return '0%';
      return '${((count / total) * 100).round()}%';
    }

    double shareFraction(int count) {
      if (total <= 0) return 0.0;
      return (count / total).clamp(0.0, 1.0);
    }

    final avgRating = metrics?.averageRating ?? 0.0;

    final cards = [
      (
        label: 'Total Reviews',
        value: metrics != null ? '${metrics.totalCount}' : '0',
        icon: Icons.rate_review_rounded,
        iconColor: AppColors.primary,
        badgeText: '100% Pool',
        progress: total > 0 ? 1.0 : 0.0,
        statusId: 'all',
      ),
      (
        label: 'Pending Review',
        value: metrics != null ? '${metrics.pendingCount}' : '0',
        icon: Icons.hourglass_top_rounded,
        iconColor: AppColors.accentAmber,
        badgeText: pctLabel(metrics?.pendingCount ?? 0),
        progress: shareFraction(metrics?.pendingCount ?? 0),
        statusId: 'pending',
      ),
      (
        label: 'Featured on Homepage',
        value: metrics != null ? '${metrics.featuredCount}' : '0',
        icon: Icons.star_rounded,
        iconColor: AppColors.accentGreen,
        badgeText: pctLabel(metrics?.featuredCount ?? 0),
        progress: shareFraction(metrics?.featuredCount ?? 0),
        statusId: 'featured',
      ),
      (
        label: 'Archived',
        value: metrics != null ? '${metrics.archivedCount}' : '0',
        icon: Icons.archive_outlined,
        iconColor: AppColors.slate400,
        badgeText: pctLabel(metrics?.archivedCount ?? 0),
        progress: shareFraction(metrics?.archivedCount ?? 0),
        statusId: 'archived',
      ),
      (
        label: 'Average Rating',
        value: metrics != null
            ? '${metrics.averageRating.toStringAsFixed(1)} ★'
            : '0.0 ★',
        icon: Icons.grade_rounded,
        iconColor: AppColors.accentAmber,
        badgeText: '${((avgRating / 5.0) * 100).round()}% Score',
        progress: (avgRating / 5.0).clamp(0.0, 1.0),
        statusId: null,
      ),
    ];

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
          crossAxisCount = 5;
        }
        final spacing = isMobile ? 12.0 : 16.0;
        final width =
            (constraints.maxWidth - (crossAxisCount - 1) * spacing) /
            crossAxisCount;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards.map((card) {
            final bool isSelected =
                card.statusId != null && _selectedStatus == card.statusId;
            return SizedBox(
              width: width,
              child: AdminKpiCard(
                label: card.label,
                value: card.value,
                icon: card.icon,
                iconColor: card.iconColor,
                badgeText: card.badgeText,
                progress: card.progress,
                isSelected: isSelected,
                onTap: card.statusId != null
                    ? () => _onStatusFilterChanged(card.statusId!)
                    : null,
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildFilterAndSearchRow(AdminFeedbackState state, bool isMobile) {
    final metrics = state.metrics;
    final colors = context.appColors;

    final chipsList = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildStatusChip(
            id: 'pending',
            label: 'Pending',
            count: metrics?.pendingCount,
            badgeColor: AppColors.accentAmber,
          ),
          const SizedBox(width: 8),
          _buildStatusChip(
            id: 'featured',
            label: 'Featured',
            icon: Icons.star_rounded,
            count: metrics?.featuredCount,
            badgeColor: AppColors.accentGreen,
          ),
          const SizedBox(width: 8),
          _buildStatusChip(
            id: 'archived',
            label: 'Archived',
            count: metrics?.archivedCount,
            badgeColor: AppColors.slate400,
          ),
          const SizedBox(width: 8),
          _buildStatusChip(
            id: 'all',
            label: 'All',
            count: metrics?.totalCount,
            badgeColor: AppColors.primary,
          ),
        ],
      ),
    );

    final searchBox = AdminSearchField(
      controller: _searchController,
      height: 40,
      hintText: 'Search quote, student, topic...',
      onSubmitted: _onSearchSubmitted,
      showClearButton: _searchController.text.isNotEmpty,
      onClear: _clearSearch,
    );

    final refreshButton = IconButton(
      tooltip: 'Refresh Feedbacks',
      icon: Icon(Icons.refresh_rounded, color: colors.textSecondary),
      onPressed: () {
        ref.read(adminFeedbackProvider.notifier).loadFeedbacks();
      },
    );

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          chipsList,
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: searchBox),
              const SizedBox(width: 8),
              refreshButton,
            ],
          ),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool canFitSingleRow = constraints.maxWidth >= 760;
        if (canFitSingleRow) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: chipsList),
              const SizedBox(width: 12),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(width: 260, child: searchBox),
                  const SizedBox(width: 8),
                  refreshButton,
                ],
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            chipsList,
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: searchBox),
                const SizedBox(width: 8),
                refreshButton,
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatusChip({
    required String id,
    required String label,
    IconData? icon,
    int? count,
    required Color badgeColor,
  }) {
    final isSelected = _selectedStatus == id;
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      opaque: true,
      child: InkWell(
        onTap: () => _onStatusFilterChanged(id),
        mouseCursor: SystemMouseCursors.click,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? badgeColor.withValues(alpha: 0.16)
                : colors.surfaceSubtle,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? badgeColor : colors.border,
              width: isSelected ? 1.4 : 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 14,
                  color: isSelected ? badgeColor : colors.textSecondary,
                ),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: AppTextStyles.captionBold.copyWith(
                  color: isSelected ? badgeColor : colors.textSecondary,
                ),
              ),
              if (count != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? badgeColor
                        : (isDark ? AppColors.slate700 : colors.border),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$count',
                    style: AppTextStyles.badge.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeedbackTable(AdminFeedbackState state, bool isMobile) {
    final colors = context.appColors;
    final adaptivePurple = AppColors.adaptiveBlueLight;

    if (state.items.isEmpty) {
      return AdminSurfaceCard(
        child: SizedBox(
          height: 220,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inbox_outlined,
                  size: 48,
                  color: colors.textSecondary,
                ),
                const SizedBox(height: 12),
                Text(
                  'No feedback records found',
                  style: AppTextStyles.subtitle2.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Try adjusting your search query or filter criteria',
                  style: AppTextStyles.caption.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final totalPages = (state.total / state.pageSize).ceil().clamp(1, 9999);

    return AdminDataTable(
      minWidth: 1100,
      columns: const [
        'Student',
        'Level & Region',
        'Rating',
        'Topic',
        'Quote (Max 250)',
        'Status',
        'Admin Notes',
        'Actions',
      ],
      columnWidths: const [1.5, 1.2, 0.8, 1.2, 2.2, 1.3, 1.3, 1.5],
      currentPage: state.page,
      totalPages: totalPages,
      totalItems: state.total,
      pageSize: state.pageSize,
      onPageChanged: (newPage) {
        ref.read(adminFeedbackProvider.notifier).loadFeedbacks(page: newPage);
      },
      onPageSizeChanged: (newSize) {
        ref.read(adminFeedbackProvider.notifier).setPageSize(newSize);
      },
      rows: state.items.map<List<Widget>>((item) {
        return [
          // Student
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                item.userName,
                style: AppTextStyles.body2.copyWith(
                  color: context.appColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                item.userEmail,
                style: AppTextStyles.caption.copyWith(
                  color: context.appColors.textSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),

          // Education Level & Region
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                item.educationLevel,
                style: AppTextStyles.captionBold.copyWith(
                  color: context.appColors.textSecondary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                item.country != null && item.country!.isNotEmpty
                    ? item.country!
                    : 'Global / Not Set',
                style: AppTextStyles.caption.copyWith(
                  color: context.appColors.textSecondary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),

          // Rating
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.star_rounded,
                color: AppColors.accentAmber,
                size: 16,
              ),
              const SizedBox(width: 4),
              Text(
                '${item.rating}.0',
                style: AppTextStyles.captionBold.copyWith(
                  color: context.appColors.textPrimary,
                ),
              ),
            ],
          ),

          // Topic Tag (with hover Tooltip showing full topic)
          Tooltip(
            message: item.topicTag,
            waitDuration: const Duration(milliseconds: 200),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: adaptivePurple.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: adaptivePurple.withValues(alpha: 0.28),
                ),
              ),
              child: Text(
                item.topicTag,
                style: AppTextStyles.badge.copyWith(
                  color: adaptivePurple,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ),

          // Quote (Quoted & Italicized)
          Tooltip(
            message: item.quote,
            child: Text(
              '"${item.quote}"',
              style: AppTextStyles.caption.copyWith(
                color: colors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Status Badge
          _buildStatusBadge(item.status),

          // Admin Notes preview
          if (item.adminNotes != null && item.adminNotes!.isNotEmpty)
            Tooltip(
              message: item.adminNotes!,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.notes_rounded, size: 14, color: adaptivePurple),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      item.adminNotes!,
                      style: AppTextStyles.caption.copyWith(
                        color: adaptivePurple,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            )
          else
            Text(
              '—',
              style: AppTextStyles.caption.copyWith(
                color: colors.textSecondary,
              ),
            ),

          // Actions
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Feature / Unfeature Button
              if (state.isFeedbackUpdating(item.feedbackId))
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: Center(
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.accentAmber,
                        ),
                      ),
                    ),
                  ),
                )
              else if (item.status == 'featured')
                IconButton(
                  tooltip: 'Unfeature (Archive)',
                  visualDensity: VisualDensity.compact,
                  style: IconButton.styleFrom(
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    minimumSize: const Size(28, 28),
                    padding: EdgeInsets.zero,
                  ),
                  icon: const Icon(
                    Icons.star_rounded,
                    color: AppColors.accentAmber,
                    size: 18,
                  ),
                  onPressed: () => _updateFeedbackStatus(item, 'archived'),
                )
              else
                IconButton(
                  tooltip: 'Feature on Homepage',
                  visualDensity: VisualDensity.compact,
                  style: IconButton.styleFrom(
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    minimumSize: const Size(28, 28),
                    padding: EdgeInsets.zero,
                  ),
                  icon: Icon(
                    Icons.star_outline_rounded,
                    color: context.appColors.textSecondary,
                    size: 18,
                  ),
                  onPressed: () => _updateFeedbackStatus(item, 'featured'),
                ),

              const SizedBox(width: 2),

              // Add / Edit Note Button
              IconButton(
                tooltip: 'Add / Edit Internal Note',
                visualDensity: VisualDensity.compact,
                style: IconButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  minimumSize: const Size(28, 28),
                  padding: EdgeInsets.zero,
                ),
                icon: Icon(
                  Icons.edit_note_rounded,
                  color: AppColors.adaptiveBlueLight,
                  size: 18,
                ),
                onPressed: () => _showModerationDialog(item),
              ),

              const SizedBox(width: 2),

              // View Details
              IconButton(
                tooltip: 'Review Details & Moderation',
                visualDensity: VisualDensity.compact,
                style: IconButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  minimumSize: const Size(28, 28),
                  padding: EdgeInsets.zero,
                ),
                icon: Icon(
                  Icons.visibility_outlined,
                  color: context.appColors.textSecondary,
                  size: 17,
                ),
                onPressed: () => _showModerationDialog(item),
              ),
            ],
          ),
        ];
      }).toList(),
    );
  }

  Widget _buildStatusBadge(String status) {
    final isDark = context.isDarkMode;
    Color bg;
    Color fg;
    String label;
    IconData icon;

    switch (status.toLowerCase()) {
      case 'featured':
        bg = AppColors.accentGreen.withValues(alpha: 0.15);
        fg = AppColors.accentGreen;
        label = 'Featured';
        icon = Icons.star_rounded;
        break;
      case 'archived':
        bg = (isDark ? AppColors.slate700 : AppColors.slate300).withValues(
          alpha: 0.35,
        );
        fg = isDark ? AppColors.slate400 : AppColors.slate600;
        label = 'Archived';
        icon = Icons.archive_outlined;
        break;
      case 'pending':
      default:
        bg = AppColors.accentAmber.withValues(alpha: 0.15);
        fg = AppColors.accentAmber;
        label = 'Pending';
        icon = Icons.hourglass_top_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: fg.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: AppTextStyles.badge.copyWith(
                color: fg,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _updateFeedbackStatus(
    AdminFeedbackModel item,
    String newStatus,
  ) async {
    final success = await ref
        .read(adminFeedbackProvider.notifier)
        .updateStatus(
          feedbackId: item.feedbackId,
          newStatus: newStatus,
          adminNotes: item.adminNotes,
        );

    if (mounted) {
      if (success) {
        CenterToast.showSuccess(
          context,
          newStatus == 'featured'
              ? 'Feedback is now featured on the homepage!'
              : 'Feedback status updated to $newStatus',
          title: newStatus == 'featured'
              ? 'Featured Testimonial'
              : 'Status Updated',
        );
      } else {
        CenterToast.showError(
          context,
          'Failed to update feedback status.',
          title: 'Update Failed',
        );
      }
    }
  }

  void _showModerationDialog(AdminFeedbackModel item) {
    final notesController = TextEditingController(text: item.adminNotes ?? '');
    String currentStatus = item.status;

    showDialog(
      context: context,
      builder: (dialogContext) {
        final colors = context.appColors;
        final isDark = context.isDarkMode;
        final isMobile = Responsive.isMobile(context);
        final adaptivePurple = AppColors.adaptiveBlueLight;

        return StatefulBuilder(
          builder: (modalContext, setDialogState) {
            return AlertDialog(
              backgroundColor: colors.popoverBackground,
              insetPadding: EdgeInsets.symmetric(
                horizontal: isMobile ? 16 : 32,
                vertical: 24,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: colors.border),
              ),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: adaptivePurple.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.rate_review_rounded,
                      color: adaptivePurple,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Moderation & Admin Notes',
                          style: AppTextStyles.subtitle1.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'ID: ${item.feedbackId.substring(0, item.feedbackId.length > 8 ? 8 : item.feedbackId.length)}... • Session: ${item.sessionId.isNotEmpty ? item.sessionId : 'N/A (External / Seed)'}',
                          style: AppTextStyles.caption.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              content: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Learner Feedback Details Box (READ-ONLY)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: colors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        item.userName,
                                        style: AppTextStyles.body1.copyWith(
                                          color: colors.textPrimary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '(${item.educationLevel})',
                                      style: AppTextStyles.caption.copyWith(
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: List.generate(
                                    5,
                                    (i) => Icon(
                                      i < item.rating
                                          ? Icons.star_rounded
                                          : Icons.star_border_rounded,
                                      size: 16,
                                      color: i < item.rating
                                          ? AppColors.accentAmber
                                          : AppColors.slate500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 12,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.location_on_outlined,
                                      size: 14,
                                      color: colors.textSecondary,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        item.country != null &&
                                                item.country!.isNotEmpty
                                            ? item.country!
                                            : 'Country not provided',
                                        style: AppTextStyles.caption.copyWith(
                                          color: colors.textSecondary,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.school_outlined,
                                      size: 14,
                                      color: colors.textSecondary,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Tooltip(
                                        message: item.topicTag,
                                        waitDuration: const Duration(
                                          milliseconds: 200,
                                        ),
                                        child: Text(
                                          item.topicTag,
                                          style: AppTextStyles.caption.copyWith(
                                            color: adaptivePurple,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Container(
                              width: double.infinity,
                              height: 1,
                              color: colors.border.withValues(alpha: 0.7),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '"${item.quote}"',
                              style: AppTextStyles.body2.copyWith(
                                color: colors.textSecondary,
                                fontStyle: FontStyle.italic,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Status Selector
                      Text(
                        'Publication Status',
                        style: AppTextStyles.captionBold.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _buildStatusSelectButton(
                            label: 'Pending',
                            active: currentStatus == 'pending',
                            color: AppColors.accentAmber,
                            onTap: () =>
                                setDialogState(() => currentStatus = 'pending'),
                          ),
                          _buildStatusSelectButton(
                            label: 'Featured',
                            icon: Icons.star_rounded,
                            active: currentStatus == 'featured',
                            color: AppColors.accentGreen,
                            onTap: () => setDialogState(
                              () => currentStatus = 'featured',
                            ),
                          ),
                          _buildStatusSelectButton(
                            label: 'Archived',
                            active: currentStatus == 'archived',
                            color: isDark
                                ? AppColors.slate400
                                : AppColors.slate600,
                            onTap: () => setDialogState(
                              () => currentStatus = 'archived',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Admin Private Notes Field
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Internal Administrative Notes',
                              style: AppTextStyles.captionBold.copyWith(
                                color: colors.textPrimary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          ValueListenableBuilder<TextEditingValue>(
                            valueListenable: notesController,
                            builder: (context, val, _) {
                              return Text(
                                '${val.text.length}/255',
                                style: AppTextStyles.caption.copyWith(
                                  color: val.text.length > 255
                                      ? AppColors.rose
                                      : colors.textSecondary,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: notesController,
                        maxLength: 255,
                        maxLines: 3,
                        buildCounter:
                            (
                              context, {
                              required currentLength,
                              required isFocused,
                              maxLength,
                            }) => null,
                        style: AppTextStyles.body2.copyWith(
                          color: colors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText:
                              'Add internal moderation note (private, never visible to student)...',
                          hintStyle: AppTextStyles.caption.copyWith(
                            color: colors.textSecondary,
                          ),
                          filled: true,
                          fillColor: colors.surfaceSubtle,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: colors.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: colors.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: AppColors.primary),
                          ),
                          contentPadding: const EdgeInsets.all(12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(
                    'Cancel',
                    style: AppTextStyles.button.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                GradientButton(
                  height: 38,
                  borderRadius: BorderRadius.circular(10),
                  text: 'Save Moderation',
                  onPressed: () async {
                    Navigator.of(dialogContext).pop();
                    final success = await ref
                        .read(adminFeedbackProvider.notifier)
                        .updateStatus(
                          feedbackId: item.feedbackId,
                          newStatus: currentStatus,
                          adminNotes: notesController.text.trim().isNotEmpty
                              ? notesController.text.trim()
                              : null,
                        );
                    if (mounted) {
                      if (success) {
                        CenterToast.showSuccess(
                          context,
                          'Feedback status and moderation notes saved!',
                          title: 'Changes Saved',
                        );
                      } else {
                        CenterToast.showError(
                          context,
                          'Failed to save feedback updates.',
                          title: 'Save Failed',
                        );
                      }
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildStatusSelectButton({
    required String label,
    IconData? icon,
    required bool active,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: active ? color.withValues(alpha: 0.18) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? color : context.appColors.border,
            width: active ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: active ? color : context.appColors.textSecondary,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: AppTextStyles.captionBold.copyWith(
                color: active ? color : context.appColors.textSecondary,
                fontSize: 12,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
