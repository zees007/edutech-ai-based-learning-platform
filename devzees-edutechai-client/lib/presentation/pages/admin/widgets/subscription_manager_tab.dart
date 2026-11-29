import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';
import 'package:devzees_edutechai_client/core/theme/theme_palette.dart';

import '../../../../core/providers/admin_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../data/models/admin/subscription_tier_model.dart';
import '../../../../data/models/admin/subscription_update_request.dart';
import '../../../../data/models/admin/user_response.dart';
import '../../../widgets/center_toast.dart';
import '../../../widgets/gradient_button.dart';
import 'admin_data_table.dart';
import 'admin_loading_skeleton.dart';
import 'admin_ui_components.dart';
import 'searchable_user_dropdown.dart';
import 'tier_badge.dart';

/// Subscription & Tier Manager hub with dual tabs:
/// Tab 0: User Subscriptions (assign/change user tier dynamically)
/// Tab 1: Subscription Tiers CRUD (manage commercial plans, limits, and role bindings)
class SubscriptionManagerTab extends ConsumerStatefulWidget {
  final bool showHeader;

  const SubscriptionManagerTab({super.key, this.showHeader = true});

  @override
  ConsumerState<SubscriptionManagerTab> createState() =>
      _SubscriptionManagerTabState();
}

class _SubscriptionManagerTabState
    extends ConsumerState<SubscriptionManagerTab> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _formKey = GlobalKey();

  int _activeSubTab = 0; // 0 = User Subscriptions, 1 = Subscription Tiers

  AdminUserResponse? _selectedUser;
  String? _selectedUserId;
  String _selectedTier = 'free';
  String _selectedStatus = 'active';
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(adminUsersProvider.notifier).loadUsers();
      ref.read(adminTiersProvider.notifier).loadTiers(includeRetired: true);
      ref.read(adminRolesProvider.notifier).loadRoles();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _selectUser(AdminUserResponse? user) {
    setState(() {
      _selectedUser = user;
      _selectedUserId = user?.id;
      if (user != null) {
        _selectedTier = user.subscription?.tier.toLowerCase() ?? 'free';
        _selectedStatus = user.subscription?.status.toLowerCase() ?? 'active';
      }
    });
  }

  void _selectUserFromTable(AdminUserResponse user) {
    _selectUser(user);
    if (_formKey.currentContext != null) {
      Scrollable.ensureVisible(
        _formKey.currentContext!,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminPageBody(
      controller: _scrollController,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sub-Tab Segmented Selector
          _buildSegmentedHeader(),
          const SizedBox(height: 24),

          if (_activeSubTab == 0)
            _buildUserSubscriptionsView()
          else
            _buildTierPlansCrudView(),
        ],
      ),
    );
  }

  // ─── Header & Segmented Tabs ─────────────────────────────────────────

  Widget _buildSegmentedHeader() {
    return Wrap(
      spacing: 12,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _buildSegmentButton(
          tabIndex: 0,
          label: 'User Subscriptions',
          icon: Icons.people_alt_outlined,
        ),
        _buildSegmentButton(
          tabIndex: 1,
          label: 'Subscription Tiers (Plans)',
          icon: Icons.loyalty_outlined,
        ),
      ],
    );
  }

  Widget _buildSegmentButton({
    required int tabIndex,
    required String label,
    required IconData icon,
  }) {
    final bool isSelected = _activeSubTab == tabIndex;
    final colors = context.appColors;
    final accent = AppColors.primary;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      opaque: true,
      child: InkWell(
        onTap: () {
          setState(() => _activeSubTab = tabIndex);
        },
        mouseCursor: SystemMouseCursors.click,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? accent.withValues(alpha: 0.16)
                : colors.surfaceSubtle,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? accent : colors.border,
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? accent : colors.textSecondary,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.subtitle2.copyWith(
                    color: isSelected
                        ? colors.textPrimary
                        : colors.textSecondary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── TAB 0: USER SUBSCRIPTIONS ───────────────────────────────────────

  Widget _buildUserSubscriptionsView() {
    final usersState = ref.watch(adminUsersProvider);
    final colors = context.appColors;
    final isMobile = Responsive.isMobile(context);
    final totalUsers = usersState.data?.total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showHeader) ...[
          const AdminSectionHeader(
            icon: Icons.credit_card_outlined,
            title: 'User Subscription Directory',
            subtitle:
                'View and manage user subscription tiers with automatic role synchronization',
          ),
          SizedBox(height: isMobile ? 18 : 24),
        ],

        // Tier Update Section (On Top of Table)
        Text(
          'Upgrade / Change User Subscription Tier',
          style: (isMobile ? AppTextStyles.subtitle1 : AppTextStyles.h4)
              .copyWith(color: colors.textPrimary, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        if (usersState.data != null)
          _buildTierUpdateForm(usersState.data!.items, totalUsers: totalUsers),

        SizedBox(height: isMobile ? 24 : 32),
        Container(width: double.infinity, height: 1, color: colors.border),
        SizedBox(height: isMobile ? 20 : 24),

        if (usersState.isLoading && usersState.data == null)
          const AdminTableSkeleton(rowCount: 5)
        else if (usersState.error != null)
          AdminErrorCard(
            message: usersState.error!,
            onRetry: () {
              ref.read(adminUsersProvider.notifier).loadUsers();
              ref
                  .read(adminTiersProvider.notifier)
                  .loadTiers(includeRetired: true);
            },
          )
        else if (usersState.data != null)
          _buildSubscriptionTable(usersState),
      ],
    );
  }

  Widget _buildSubscriptionTable(AdminUsersState state) {
    final users = state.data!.items;
    final adaptiveAccent = AppColors.adaptiveBlueLight;

    return AdminDataTable(
      minWidth: 820,
      columns: const [
        'Name',
        'Email',
        'Current Tier',
        'Status',
        'Assigned Roles',
        'Actions',
      ],
      columnWidths: const [1.5, 2.0, 1.0, 1.0, 1.7, 1.3],
      sortBy: state.sortBy,
      isDesc: state.isDesc,
      onSort: (colName) {
        String field = colName.toLowerCase();
        if (colName == 'Name') field = 'first_name';
        if (colName == 'Current Tier') field = 'tier';
        if (colName == 'Status') field = 'status';
        ref.read(adminUsersProvider.notifier).setSort(field);
      },
      currentPage: state.page,
      totalPages: state.data!.totalPages,
      totalItems: state.data!.total,
      pageSize: state.pageSize,
      onPageChanged: (newPage) {
        ref.read(adminUsersProvider.notifier).setPage(newPage);
      },
      onPageSizeChanged: (newSize) {
        ref.read(adminUsersProvider.notifier).setPageSize(newSize);
      },
      rows: users.map<List<Widget>>((u) {
        final tier = u.subscription?.tier ?? 'free';
        final status = u.subscription?.status ?? 'active';
        final rolesStr = u.roles
            .where((r) => !r.retired)
            .map((r) => r.name)
            .join(', ');
        return [
          Text(
            '${u.firstName} ${u.lastName}',
            style: AppTextStyles.body2.copyWith(
              color: context.appColors.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            u.email,
            style: AppTextStyles.caption.copyWith(
              color: context.appColors.textSecondary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          TierBadge(tier: tier),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: status == 'active'
                  ? AppColors.accentGreen.withValues(alpha: 0.1)
                  : AppColors.accentAmber.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              status.toUpperCase(),
              style: AppTextStyles.badge.copyWith(
                color: status == 'active'
                    ? AppColors.accentGreen
                    : AppColors.accentAmber,
              ),
            ),
          ),
          Text(
            rolesStr.isEmpty ? 'None' : rolesStr,
            style: AppTextStyles.caption.copyWith(
              color: context.appColors.textSecondary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Tooltip(
              message: 'Upgrade / Change Tier',
              child: InkWell(
                onTap: () => _selectUserFromTable(u),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: adaptiveAccent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: adaptiveAccent.withValues(alpha: 0.35),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.edit_calendar_rounded,
                        size: 14,
                        color: adaptiveAccent,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'Change',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption.copyWith(
                            color: adaptiveAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ];
      }).toList(),
    );
  }

  Widget _buildTierUpdateForm(
    List<AdminUserResponse> users, {
    int? totalUsers,
  }) {
    final tiersState = ref.watch(adminTiersProvider);
    final activeTiers = tiersState.tiers.where((t) => !t.retired).toList();
    final colors = context.appColors;
    final isMobile = Responsive.isMobile(context);

    // Prepare dropdown items with safety fallback
    final List<DropdownMenuItem<String>> tierMenuItems;
    if (activeTiers.isNotEmpty) {
      tierMenuItems = activeTiers.map((t) {
        return DropdownMenuItem<String>(
          value: t.slug,
          child: Text('${t.name} (${t.slug.toUpperCase()})'),
        );
      }).toList();
      if (!tierMenuItems.any((item) => item.value == _selectedTier)) {
        tierMenuItems.add(
          DropdownMenuItem<String>(
            value: _selectedTier,
            child: Text('${_selectedTier.toUpperCase()} (Current/Custom)'),
          ),
        );
      }
    } else {
      // No active tiers loaded — show current selection only as a fallback.
      tierMenuItems = [
        DropdownMenuItem<String>(
          value: _selectedTier,
          child: Text('${_selectedTier.toUpperCase()} (No tiers loaded)'),
        ),
      ];
    }

    final tierSelectorField = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'New Subscription Tier:',
          style: AppTextStyles.label.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: colors.surfaceSubtle,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.border),
          ),
          child: DropdownButton<String>(
            value: _selectedTier,
            isExpanded: true,
            dropdownColor: colors.popoverBackground,
            underline: const SizedBox.shrink(),
            style: AppTextStyles.body2.copyWith(color: colors.textPrimary),
            items: tierMenuItems,
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedTier = value);
              }
            },
          ),
        ),
      ],
    );

    final statusSelectorField = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Status:',
          style: AppTextStyles.label.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: colors.surfaceSubtle,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.border),
          ),
          child: DropdownButton<String>(
            value: _selectedStatus,
            isExpanded: true,
            dropdownColor: colors.popoverBackground,
            underline: const SizedBox.shrink(),
            style: AppTextStyles.body2.copyWith(color: colors.textPrimary),
            items: const [
              DropdownMenuItem(value: 'active', child: Text('Active')),
              DropdownMenuItem(value: 'canceled', child: Text('Canceled')),
              DropdownMenuItem(value: 'expired', child: Text('Expired')),
              DropdownMenuItem(value: 'past_due', child: Text('Past Due')),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedStatus = value);
              }
            },
          ),
        ),
      ],
    );

    return AdminSurfaceCard(
      key: _formKey,
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select User:',
            style: AppTextStyles.label.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: 8),

          SearchableUserDropdown(
            users: users,
            selectedUser: _selectedUser,
            initialTotalUsers: totalUsers,
            hintText: 'Search or select a user to update tier...',
            onUserSelected: _selectUser,
            onLoadPage: (query, page, size) {
              return ref.read(adminServiceProvider).searchUsers(
                    page: page,
                    size: size,
                    lookupText: query.isEmpty ? null : query,
                  );
            },
          ),
          const SizedBox(height: 16),

          if (_selectedUser != null) ...[
            _buildSelectedUserDetails(_selectedUser!),
            const SizedBox(height: 20),

            if (isMobile) ...[
              tierSelectorField,
              const SizedBox(height: 14),
              statusSelectorField,
            ] else
              Row(
                children: [
                  Expanded(child: tierSelectorField),
                  const SizedBox(width: 16),
                  Expanded(child: statusSelectorField),
                ],
              ),
            const SizedBox(height: 20),
            GradientButton(
              height: 46,
              width: isMobile ? double.infinity : null,
              borderRadius: BorderRadius.circular(12),
              isLoading: _isUpdating,
              icon: Icons.sync,
              iconFirst: true,
              text: 'Apply Tier Change & Sync Role',
              onPressed: () => _confirmAndApplyTierChange(users),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSelectedUserDetails(AdminUserResponse user) {
    final colors = context.appColors;
    final isMobile = Responsive.isMobile(context);
    final accent = AppColors.primary;
    final initials =
        '${user.firstName.isNotEmpty ? user.firstName[0].toUpperCase() : ''}${user.lastName.isNotEmpty ? user.lastName[0].toUpperCase() : ''}';
    final tier = user.subscription?.tier ?? 'free';
    final status = user.subscription?.status ?? 'active';

    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: accent.withValues(alpha: 0.2),
            child: Text(
              initials.isEmpty ? 'U' : initials,
              style: AppTextStyles.body2.copyWith(
                color: accent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '${user.firstName} ${user.lastName}',
                      style: AppTextStyles.subtitle2.copyWith(
                        color: colors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: status == 'active'
                            ? AppColors.accentGreen.withValues(alpha: 0.15)
                            : AppColors.accentAmber.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        status.toUpperCase(),
                        style: AppTextStyles.caption.copyWith(
                          color: status == 'active'
                              ? AppColors.accentGreen
                              : AppColors.accentAmber,
                          fontWeight: FontWeight.w700,
                          fontSize: 9,
                        ),
                      ),
                    ),
                    if (isMobile) TierBadge(tier: tier),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  user.email,
                  style: AppTextStyles.caption.copyWith(
                    color: colors.textSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (!isMobile) ...[
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'CURRENT TIER',
                  style: AppTextStyles.caption.copyWith(
                    color: colors.textSecondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                TierBadge(tier: tier),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmAndApplyTierChange(List<AdminUserResponse> users) async {
    final user =
        _selectedUser ?? users.firstWhere((u) => u.id == _selectedUserId);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.appColors.popoverBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Confirm Tier Change',
          style: AppTextStyles.subtitle1.copyWith(
            color: context.appColors.textPrimary,
          ),
        ),
        content: Text(
          'Change ${user.firstName} ${user.lastName}\'s subscription to ${_selectedTier.toUpperCase()} ($_selectedStatus)?\n\nThis will automatically synchronize their database roles and grant corresponding privileges.',
          style: AppTextStyles.body2.copyWith(
            color: context.appColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Cancel',
              style: AppTextStyles.button.copyWith(
                color: context.appColors.textSecondary,
              ),
            ),
          ),
          GradientButton(
            height: 38,
            text: 'Apply',
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isUpdating = true);
    try {
      final service = ref.read(adminServiceProvider);
      final request = SubscriptionUpdateRequest(
        tier: _selectedTier,
        status: _selectedStatus,
      );
      await service.updateSubscriptionTier(user.id, request);
      await ref.read(adminUsersProvider.notifier).loadUsers();
      await ref
          .read(adminTiersProvider.notifier)
          .loadTiers(includeRetired: true);

      final updatedUsers = ref.read(adminUsersProvider).data?.items ?? [];
      final match = updatedUsers.where((u) => u.id == user.id);
      if (match.isNotEmpty) {
        setState(() {
          _selectedUser = match.first;
          _selectedTier =
              match.first.subscription?.tier.toLowerCase() ?? _selectedTier;
          _selectedStatus =
              match.first.subscription?.status.toLowerCase() ?? _selectedStatus;
        });
      }

      if (mounted) {
        CenterToast.showSuccess(
          context,
          'Updated ${user.email} to ${_selectedTier.toUpperCase()}. Roles & privileges synchronized!',
          title: 'Subscription Updated',
        );
      }
    } catch (e) {
      if (mounted) {
        CenterToast.showError(
          context,
          e.toString().replaceAll('Exception: ', ''),
          title: 'Update Error',
        );
      }
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  // ─── TAB 1: SUBSCRIPTION TIERS (PLANS CRUD) ──────────────────────────

  Widget _buildTierPlansCrudView() {
    final tiersState = ref.watch(adminTiersProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showHeader) ...[
          AdminSectionHeader(
            icon: Icons.loyalty_outlined,
            title: 'Subscription Plans & Tiers',
            subtitle:
                'Create custom commercial plans, configure pricing and limits, and bind to database roles.',
            trailing: GradientButton(
              height: 42,
              borderRadius: BorderRadius.circular(12),
              icon: Icons.add_circle_outline_rounded,
              iconFirst: true,
              text: 'Create New Tier',
              onPressed: () => _showCreateTierDialog(context),
            ),
          ),
          const SizedBox(height: 24),
        ] else ...[
          Align(
            alignment: Alignment.centerRight,
            child: GradientButton(
              height: 40,
              borderRadius: BorderRadius.circular(12),
              icon: Icons.add_circle_outline_rounded,
              iconFirst: true,
              text: 'Create New Tier',
              onPressed: () => _showCreateTierDialog(context),
            ),
          ),
          const SizedBox(height: 16),
        ],

        if (tiersState.isLoading && tiersState.tiers.isEmpty)
          const AdminTableSkeleton(rowCount: 4)
        else if (tiersState.error != null)
          AdminErrorCard(
            message: tiersState.error!,
            onRetry: () {
              ref.read(adminUsersProvider.notifier).loadUsers();
              ref
                  .read(adminTiersProvider.notifier)
                  .loadTiers(includeRetired: true);
            },
          )
        else if (tiersState.tiers.isEmpty)
          _buildEmptyTiersCard()
        else
          _buildTiersTable(tiersState.tiers),
      ],
    );
  }

  Widget _buildTiersTable(List<SubscriptionTierModel> tiers) {
    final adaptiveAccent = AppColors.adaptiveBlueLight;

    return AdminDataTable(
      minWidth: 1120,
      columns: const [
        'Tier Name',
        'Slug',
        'Bound Role',
        'Price (Mo / Yr)',
        'Sessions Quota',
        'Follow-ups',
        'YouTube',
        'Streak XP',
        'Subscribers',
        'Actions',
      ],
      columnWidths: const [1.8, 1.0, 1.4, 1.3, 1.2, 1.1, 1.0, 1.0, 1.0, 1.4],
      rows: tiers.map<List<Widget>>((t) {
        return [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                t.name,
                style: AppTextStyles.body2.copyWith(
                  color: context.appColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              if (t.description != null && t.description!.isNotEmpty)
                Text(
                  t.description!,
                  style: AppTextStyles.caption.copyWith(
                    color: context.appColors.textSecondary,
                    fontSize: 10,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
            ],
          ),
          TierBadge(tier: t.slug),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: adaptiveAccent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: adaptiveAccent.withValues(alpha: 0.3)),
            ),
            child: Text(
              t.roleName ?? 'None',
              style: AppTextStyles.badge.copyWith(color: adaptiveAccent),
            ),
          ),
          Text(
            '\$${t.priceMonthly.toInt()} / \$${t.priceAnnual.toInt()}',
            style: AppTextStyles.body2.copyWith(
              color: AppColors.emerald,
              fontWeight: FontWeight.bold,
            ),
          ),
          _buildLimitChip(
            isUnlimited: t.isUnlimitedSessions,
            limitText: '${t.monthlySessionLimit ?? 0}/mo',
          ),
          _buildLimitChip(
            isUnlimited: t.isUnlimitedFollowUps,
            limitText: '${t.followUpLimitPerStep ?? 0}/step',
          ),
          _buildLimitChip(
            isUnlimited: t.isUnlimitedYoutube,
            limitText: '${t.youtubeLimitPerStep ?? 0}/step',
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.accentAmber.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.accentAmber.withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              '${t.streakMultiplier}x',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.accentAmber,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            '${t.activeSubscribersCount} users',
            style: AppTextStyles.caption.copyWith(
              color: context.appColors.textSecondary,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: adaptiveAccent,
                ),
                tooltip: 'Edit Tier',
                onPressed: () => _showEditTierDialog(context, t),
              ),
              if (t.slug != 'free')
                IconButton(
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: AppColors.adaptiveRoseLight,
                  ),
                  tooltip: 'Retire Tier',
                  onPressed: () => _confirmRetireTier(context, t),
                ),
            ],
          ),
        ];
      }).toList(),
    );
  }

  Widget _buildLimitChip({
    required bool isUnlimited,
    required String limitText,
  }) {
    if (isUnlimited) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.accentGreen.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          'Unlimited',
          style: AppTextStyles.caption.copyWith(
            color: AppColors.accentGreen,
            fontWeight: FontWeight.bold,
            fontSize: 10,
          ),
        ),
      );
    }
    return Text(
      limitText,
      style: AppTextStyles.caption.copyWith(
        color: context.appColors.textSecondary,
      ),
    );
  }

  Widget _buildEmptyTiersCard() {
    final colors = context.appColors;
    return AdminSurfaceCard(
      padding: const EdgeInsets.all(40),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.loyalty_outlined, size: 48, color: colors.textSecondary),
            const SizedBox(height: 16),
            Text(
              'No Subscription Tiers Found',
              style: AppTextStyles.subtitle1.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Click "Create New Tier" to define your first subscription plan.',
              style: AppTextStyles.body2.copyWith(color: colors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ─── TIER CREATION & EDIT DIALOGS ────────────────────────────────────

  void _showCreateTierDialog(BuildContext context) {
    _showTierFormDialog(context: context);
  }

  void _showEditTierDialog(BuildContext context, SubscriptionTierModel tier) {
    _showTierFormDialog(context: context, existingTier: tier);
  }

  void _showTierFormDialog({
    required BuildContext context,
    SubscriptionTierModel? existingTier,
  }) {
    final bool isEdit = existingTier != null;
    final nameCtrl = TextEditingController(text: existingTier?.name ?? '');
    final slugCtrl = TextEditingController(text: existingTier?.slug ?? '');
    final descCtrl = TextEditingController(
      text: existingTier?.description ?? '',
    );
    final priceMoCtrl = TextEditingController(
      text: existingTier?.priceMonthly.toString() ?? '19.0',
    );
    final priceYrCtrl = TextEditingController(
      text: existingTier?.priceAnnual.toString() ?? '180.0',
    );

    bool unlimitedSessions = existingTier?.isUnlimitedSessions ?? false;
    final sessionsCtrl = TextEditingController(
      text: existingTier?.monthlySessionLimit?.toString() ?? '25',
    );

    bool unlimitedFollowups = existingTier?.isUnlimitedFollowUps ?? false;
    final followupsCtrl = TextEditingController(
      text: existingTier?.followUpLimitPerStep?.toString() ?? '5',
    );

    bool unlimitedYoutube = existingTier?.isUnlimitedYoutube ?? false;
    final youtubeCtrl = TextEditingController(
      text: existingTier?.youtubeLimitPerStep?.toString() ?? '3',
    );

    final streakMultiplierCtrl = TextEditingController(
      text: existingTier?.streakMultiplier.toString() ?? '1.0',
    );

    bool isPublic = existingTier?.isPublic ?? true;

    final rolesState = ref.read(adminRolesProvider);
    final activeRoles =
        rolesState.data?.items.where((r) => !r.retired).toList() ?? [];
    String selectedRoleId =
        existingTier?.roleId ??
        (activeRoles.isNotEmpty ? activeRoles.first.id : '');

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final colors = context.appColors;
          final isMobile = Responsive.isMobile(context);
          final adaptivePurple = AppColors.adaptiveBlueLight;

          final nameField = _buildDialogTextField(
            label: 'Tier Name',
            controller: nameCtrl,
            hint: 'e.g. Researcher Pro',
          );
          final slugField = _buildDialogTextField(
            label: 'Slug Identifier',
            controller: slugCtrl,
            hint: 'e.g. researcher-pro',
            enabled: !isEdit,
          );
          final priceMoField = _buildDialogTextField(
            label: 'Monthly Price (\$)',
            controller: priceMoCtrl,
            hint: '0.0',
            keyboardType: TextInputType.number,
          );
          final priceYrField = _buildDialogTextField(
            label: 'Annual Price (\$)',
            controller: priceYrCtrl,
            hint: '0.0',
            keyboardType: TextInputType.number,
          );

          return Dialog(
            backgroundColor: colors.popoverBackground,
            insetPadding: EdgeInsets.symmetric(
              horizontal: isMobile ? 16 : 32,
              vertical: 24,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: colors.border),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 580,
                maxHeight: MediaQuery.of(context).size.height * 0.88,
              ),
              child: Padding(
                padding: EdgeInsets.all(isMobile ? 18 : 24),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              isEdit
                                  ? 'Edit Subscription Tier'
                                  : 'Create New Subscription Tier',
                              style: AppTextStyles.subtitle1.copyWith(
                                color: colors.textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.close,
                              color: colors.textSecondary,
                            ),
                            onPressed: () => Navigator.of(ctx).pop(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Tier Name & Slug
                      if (isMobile) ...[
                        nameField,
                        const SizedBox(height: 12),
                        slugField,
                      ] else
                        Row(
                          children: [
                            Expanded(child: nameField),
                            const SizedBox(width: 14),
                            Expanded(child: slugField),
                          ],
                        ),
                      const SizedBox(height: 14),

                      // Bound Role Dropdown
                      Text(
                        'Bound Database Role (Grants Privileges):',
                        style: AppTextStyles.caption.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: colors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: colors.border),
                        ),
                        child: DropdownButton<String>(
                          value:
                              selectedRoleId.isNotEmpty &&
                                  activeRoles.any((r) => r.id == selectedRoleId)
                              ? selectedRoleId
                              : (activeRoles.isNotEmpty
                                    ? activeRoles.first.id
                                    : null),
                          isExpanded: true,
                          dropdownColor: colors.popoverBackground,
                          underline: const SizedBox.shrink(),
                          style: AppTextStyles.body2.copyWith(
                            color: colors.textPrimary,
                          ),
                          items: activeRoles.map((r) {
                            return DropdownMenuItem(
                              value: r.id,
                              child: Text(
                                '${r.name} (${r.privileges.length} privileges)',
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setDialogState(() => selectedRoleId = val);
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Pricing
                      if (isMobile) ...[
                        priceMoField,
                        const SizedBox(height: 12),
                        priceYrField,
                      ] else
                        Row(
                          children: [
                            Expanded(child: priceMoField),
                            const SizedBox(width: 14),
                            Expanded(child: priceYrField),
                          ],
                        ),
                      const SizedBox(height: 16),

                      // Quota Limits Section
                      Text(
                        'Entitlements & Feature Limits:',
                        style: AppTextStyles.label.copyWith(
                          color: adaptivePurple,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Monthly Session Quota
                      _buildQuotaRow(
                        label: 'Monthly Sessions',
                        isUnlimited: unlimitedSessions,
                        controller: sessionsCtrl,
                        isMobile: isMobile,
                        onToggle: (val) =>
                            setDialogState(() => unlimitedSessions = val),
                      ),
                      const SizedBox(height: 10),

                      // Follow-ups Quota
                      _buildQuotaRow(
                        label: 'Follow-ups / Step',
                        isUnlimited: unlimitedFollowups,
                        controller: followupsCtrl,
                        isMobile: isMobile,
                        onToggle: (val) =>
                            setDialogState(() => unlimitedFollowups = val),
                      ),
                      const SizedBox(height: 10),

                      // YouTube Videos Quota
                      _buildQuotaRow(
                        label: 'YouTube Videos / Step',
                        isUnlimited: unlimitedYoutube,
                        controller: youtubeCtrl,
                        isMobile: isMobile,
                        onToggle: (val) =>
                            setDialogState(() => unlimitedYoutube = val),
                      ),
                      const SizedBox(height: 14),

                      // Daily Streak Multiplier
                      _buildDialogTextField(
                        label:
                            'Daily Streak XP Multiplier (e.g. 1.0, 1.5, 2.0)',
                        controller: streakMultiplierCtrl,
                        hint: '1.0',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Public Catalog Switch
                      Row(
                        children: [
                          Switch(
                            value: isPublic,
                            activeThumbColor: adaptivePurple,
                            onChanged: (val) =>
                                setDialogState(() => isPublic = val),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Show on Public Pricing Page',
                              style: AppTextStyles.body2.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Buttons
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            child: Text(
                              'Cancel',
                              style: AppTextStyles.button.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ),
                          GradientButton(
                            height: 42,
                            borderRadius: BorderRadius.circular(12),
                            text: isEdit ? 'Save Changes' : 'Create Tier',
                            onPressed: () async {
                              final name = nameCtrl.text.trim();
                              final slug = slugCtrl.text.trim().toLowerCase();
                              if (name.isEmpty ||
                                  slug.isEmpty ||
                                  selectedRoleId.isEmpty) {
                                CenterToast.showWarning(
                                  context,
                                  'Name, Slug, and Bound Role are required.',
                                );
                                return;
                              }

                              final payload = {
                                'name': name,
                                'slug': slug,
                                'description': descCtrl.text.trim(),
                                'role_id': selectedRoleId,
                                'price_monthly':
                                    double.tryParse(priceMoCtrl.text.trim()) ??
                                    0.0,
                                'price_annual':
                                    double.tryParse(priceYrCtrl.text.trim()) ??
                                    0.0,
                                'currency': 'USD',
                                'monthly_session_limit': unlimitedSessions
                                    ? null
                                    : int.tryParse(sessionsCtrl.text.trim()),
                                'follow_up_limit_per_step': unlimitedFollowups
                                    ? null
                                    : int.tryParse(followupsCtrl.text.trim()),
                                'youtube_limit_per_step': unlimitedYoutube
                                    ? null
                                    : int.tryParse(youtubeCtrl.text.trim()),
                                'streak_multiplier':
                                    double.tryParse(
                                      streakMultiplierCtrl.text.trim(),
                                    ) ??
                                    1.0,
                                'is_public': isPublic,
                              };

                              bool success;
                              if (isEdit) {
                                success = await ref
                                    .read(adminTiersProvider.notifier)
                                    .updateTier(existingTier.id, payload);
                              } else {
                                success = await ref
                                    .read(adminTiersProvider.notifier)
                                    .createTier(payload);
                              }

                              if (success && ctx.mounted) {
                                Navigator.of(ctx).pop();
                                CenterToast.showSuccess(
                                  context,
                                  isEdit
                                      ? "Tier '$name' updated."
                                      : "Tier '$name' created successfully.",
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDialogTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    bool enabled = true,
    TextInputType keyboardType = TextInputType.text,
  }) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.caption.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          enabled: enabled,
          keyboardType: keyboardType,
          style: AppTextStyles.body2.copyWith(
            color: enabled ? colors.textPrimary : colors.textSecondary,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextStyles.caption.copyWith(
              color: colors.textSecondary,
            ),
            filled: true,
            fillColor: colors.surfaceSubtle,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: colors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: colors.border),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuotaRow({
    required String label,
    required bool isUnlimited,
    required TextEditingController controller,
    required ValueChanged<bool> onToggle,
    bool isMobile = false,
  }) {
    final colors = context.appColors;
    final controls = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Checkbox(
          value: isUnlimited,
          activeColor: AppColors.accentGreen,
          onChanged: (val) => onToggle(val ?? false),
        ),
        Text(
          'Unlimited',
          style: AppTextStyles.caption.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(width: 12),
        if (!isUnlimited)
          SizedBox(
            width: 84,
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: AppTextStyles.body2.copyWith(color: colors.textPrimary),
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                filled: true,
                fillColor: colors.surfaceSubtle,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: colors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: colors.border),
                ),
              ),
            ),
          )
        else
          Text(
            '(No limit)',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.accentGreen,
              fontStyle: FontStyle.italic,
            ),
          ),
      ],
    );

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.body2.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: 4),
          controls,
        ],
      );
    }

    return Row(
      children: [
        SizedBox(
          width: 160,
          child: Text(
            label,
            style: AppTextStyles.body2.copyWith(color: colors.textPrimary),
          ),
        ),
        controls,
      ],
    );
  }

  Future<void> _confirmRetireTier(
    BuildContext context,
    SubscriptionTierModel tier,
  ) async {
    if (tier.priceMonthly <= 0 && tier.priceAnnual <= 0) {
      CenterToast.showWarning(
        context,
        "The default free tier '${tier.name}' cannot be retired.",
      );
      return;
    }

    if (tier.activeSubscribersCount > 0) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: context.appColors.popoverBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Cannot Retire Tier',
            style: AppTextStyles.subtitle1.copyWith(
              color: AppColors.adaptiveRoseLight,
            ),
          ),
          content: Text(
            "There are currently ${tier.activeSubscribersCount} active subscribers on '${tier.name}'. Please reassign them to another tier in User Subscriptions before retiring.",
            style: AppTextStyles.body2.copyWith(
              color: context.appColors.textSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(
                'OK',
                style: AppTextStyles.button.copyWith(
                  color: context.appColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.appColors.popoverBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Confirm Retire Tier',
          style: AppTextStyles.subtitle1.copyWith(
            color: AppColors.adaptiveRoseLight,
          ),
        ),
        content: Text(
          "Are you sure you want to retire tier '${tier.name}' (${tier.slug})? It will no longer be visible or purchasable.",
          style: AppTextStyles.body2.copyWith(
            color: context.appColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Cancel',
              style: AppTextStyles.button.copyWith(
                color: context.appColors.textSecondary,
              ),
            ),
          ),
          GradientButton(
            height: 38,
            borderRadius: BorderRadius.circular(10),
            text: 'Retire Tier',
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await ref
          .read(adminTiersProvider.notifier)
          .retireTier(tier.id);
      if (success && context.mounted) {
        CenterToast.showSuccess(context, "Tier '${tier.name}' retired.");
      }
    }
  }
}
