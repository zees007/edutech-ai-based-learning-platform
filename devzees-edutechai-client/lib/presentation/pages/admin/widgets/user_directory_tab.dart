import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';
import 'package:devzees_edutechai_client/core/theme/theme_palette.dart';
import '../../../../core/providers/admin_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../data/models/admin/user_response.dart';
import '../../../widgets/center_toast.dart';
import '../../../widgets/gradient_button.dart';
import 'admin_data_table.dart';
import 'admin_loading_skeleton.dart';
import 'admin_ui_components.dart';
import 'searchable_user_dropdown.dart';
import 'tier_badge.dart';
import 'user_analytics_dialog.dart';

/// User Directory & Role Assignment tab.
/// Displays Manage User Role section first with a searchable user dropdown,
/// followed by the full User Directory table below.
class UserDirectoryTab extends ConsumerStatefulWidget {
  final bool showHeader;

  const UserDirectoryTab({super.key, this.showHeader = true});

  @override
  ConsumerState<UserDirectoryTab> createState() => _UserDirectoryTabState();
}

class _UserDirectoryTabState extends ConsumerState<UserDirectoryTab> {
  final ScrollController _scrollController = ScrollController();

  AdminUserResponse? _selectedUser;
  String? _selectedUserId;
  List<String> _selectedRoleIds = [];
  String _roleSearchQuery = '';
  bool _isSavingRoles = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(adminUsersProvider.notifier).loadUsers();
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
        _selectedRoleIds = user.roles
            .where((r) => !r.retired)
            .map((r) => r.id)
            .toList();
      } else {
        _selectedRoleIds = [];
      }
    });
  }

  void _selectUserFromTable(AdminUserResponse user) {
    _selectUser(user);
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  void _resetRoles() {
    if (_selectedUser != null) {
      setState(() {
        _selectedRoleIds = _selectedUser!.roles
            .where((r) => !r.retired)
            .map((r) => r.id)
            .toList();
      });
    }
  }

  bool get _hasUnsavedRoleChanges {
    if (_selectedUser == null) return false;
    final originalRoleIds = _selectedUser!.roles
        .where((r) => !r.retired)
        .map((r) => r.id)
        .toSet();
    final currentRoleIds = _selectedRoleIds.toSet();
    return originalRoleIds.length != currentRoleIds.length ||
        !originalRoleIds.containsAll(currentRoleIds);
  }

  @override
  Widget build(BuildContext context) {
    final usersState = ref.watch(adminUsersProvider);
    final rolesState = ref.watch(adminRolesProvider);
    final usersList = usersState.data?.items ?? [];
    final colors = context.appColors;
    final isMobile = Responsive.isMobile(context);

    return AdminPageBody(
      controller: _scrollController,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.showHeader) ...[
            // Section Header
            const AdminSectionHeader(
              icon: Icons.people_outline_rounded,
              title: 'User Directory & Role Assignment',
              subtitle:
                  'Assign system roles to users and manage platform directory accounts',
            ),
            SizedBox(height: isMobile ? 18 : 24),
          ],

          // ─── 1. Manage User Roles Section (First) ─────────────────────────
          _buildRoleAssignmentCard(
            usersList,
            rolesState,
            totalUsers: usersState.data?.total,
          ),

          SizedBox(height: isMobile ? 24 : 32),

          // Divider
          Container(width: double.infinity, height: 1, color: colors.border),

          SizedBox(height: isMobile ? 20 : 28),

          // ─── 2. User Directory Table Section ──────────────────────────────
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'User Directory',
                    style:
                        (isMobile ? AppTextStyles.subtitle1 : AppTextStyles.h4)
                            .copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Browse, filter, and inspect registered users across the platform',
                    style: AppTextStyles.body2.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
              if (usersState.data != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colors.chipBackground,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: colors.border),
                  ),
                  child: Text(
                    'Showing ${usersState.data!.items.length} of ${usersState.data!.total} users',
                    style: AppTextStyles.caption.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // Directory Search Bar
          _buildSearchBar(),
          const SizedBox(height: 16),

          // Users Table
          if (usersState.isLoading && usersState.data == null)
            const AdminTableSkeleton(rowCount: 6)
          else if (usersState.error != null)
            AdminErrorCard(
              message: usersState.error!,
              onRetry: () => ref.read(adminUsersProvider.notifier).loadUsers(),
            )
          else if (usersState.data != null)
            _buildUsersTable(usersState),
        ],
      ),
    );
  }

  Widget _buildRoleAssignmentCard(
    List<AdminUserResponse> users,
    AdminRolesState rolesState, {
    int? totalUsers,
  }) {
    final colors = context.appColors;
    final isMobile = Responsive.isMobile(context);
    final accent = AppColors.primary;

    return AdminSurfaceCard(
      padding: EdgeInsets.all(isMobile ? 16 : 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: accent.withValues(alpha: 0.3)),
                ),
                child: Icon(
                  Icons.admin_panel_settings_rounded,
                  color: accent,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Manage User Roles',
                      style: AppTextStyles.h4.copyWith(
                        color: colors.textPrimary,
                        fontSize: isMobile ? 16 : 18,
                      ),
                    ),
                    Text(
                      'Select a user to review and update their assigned roles',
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

          // User Selector Label
          Text(
            'Select User to Manage:',
            style: AppTextStyles.label.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: 8),

          // Searchable User Dropdown
          SearchableUserDropdown(
            users: users,
            selectedUser: _selectedUser,
            initialTotalUsers: totalUsers,
            hintText: 'Search or select a user to update roles...',
            onUserSelected: _selectUser,
            onLoadPage: (query, page, size) {
              return ref
                  .read(adminServiceProvider)
                  .searchUsers(
                    page: page,
                    size: size,
                    lookupText: query.isEmpty ? null : query,
                  );
            },
          ),

          const SizedBox(height: 16),

          // When a user is selected: Show user detail banner + role selection controls
          if (_selectedUser != null) ...[
            _buildSelectedUserDetails(_selectedUser!),
            const SizedBox(height: 20),

            // Roles Header with Search Bar
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Assigned System Roles:',
                      style: AppTextStyles.label.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    if (_hasUnsavedRoleChanges) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          'Unsaved changes',
                          style: AppTextStyles.caption.copyWith(
                            color: accent,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(
                  width: isMobile ? double.infinity : 220,
                  child: _buildRoleSearchBar(),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Role Chips
            if (rolesState.isLoading && rolesState.data == null)
              const AdminCompactSectionSkeleton(height: 56)
            else if (rolesState.data != null)
              _buildRoleChips(rolesState.data!.items),

            const SizedBox(height: 20),

            // Actions Row (wraps safely on mobile)
            Wrap(
              spacing: 12,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                GradientButton(
                  height: 44,
                  borderRadius: BorderRadius.circular(12),
                  isLoading: _isSavingRoles,
                  icon: Icons.check,
                  iconFirst: true,
                  text: 'Save Role Assignments',
                  onPressed: _saveRoleAssignment,
                ),
                if (_hasUnsavedRoleChanges)
                  SizedBox(
                    height: 44,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.undo, size: 16),
                      label: Text('Reset', style: AppTextStyles.button),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colors.textSecondary,
                        side: BorderSide(color: colors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      onPressed: _isSavingRoles ? null : _resetRoles,
                    ),
                  ),
              ],
            ),
          ] else ...[
            // Empty placeholder state prompting the user to select a user
            _buildEmptyUserPrompt(),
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
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: user.retired
                            ? AppColors.rose.withValues(alpha: 0.15)
                            : AppColors.accentGreen.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        user.retired ? 'Retired' : 'Active',
                        style: AppTextStyles.badge.copyWith(
                          color: user.retired
                              ? AppColors.adaptiveRoseLight
                              : AppColors.accentGreen,
                          fontSize: 10,
                        ),
                      ),
                    ),
                    if (isMobile) TierBadge(tier: tier),
                  ],
                ),
                const SizedBox(height: 3),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    Text(
                      user.email,
                      style: AppTextStyles.caption.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    if (user.mobile != null && user.mobile!.isNotEmpty)
                      Text(
                        '• ${user.mobile}',
                        style: AppTextStyles.caption.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    if (user.country != null && user.country!.isNotEmpty)
                      Text(
                        '• ${user.country}',
                        style: AppTextStyles.caption.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (!isMobile) ...[const SizedBox(width: 12), TierBadge(tier: tier)],
        ],
      ),
    );
  }

  Widget _buildEmptyUserPrompt() {
    final colors = context.appColors;
    final accent = AppColors.primary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.person_search_outlined,
            size: 38,
            color: accent.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 10),
          Text(
            'No User Selected',
            style: AppTextStyles.subtitle2.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Text(
              'Search and choose a user from the dropdown above, or click "Manage" on any user in the directory table below to view and update their system roles.',
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleChips(List<dynamic> roles) {
    final colors = context.appColors;
    final accent = AppColors.primary;
    final query = _roleSearchQuery.trim().toLowerCase();
    final filteredRoles = roles.where((role) {
      if (query.isEmpty) return true;
      return role.name.toLowerCase().contains(query);
    }).toList();

    if (filteredRoles.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'No roles match "$_roleSearchQuery"',
          style: AppTextStyles.caption.copyWith(color: colors.textSecondary),
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: filteredRoles.map((role) {
        final isSelected = _selectedRoleIds.contains(role.id);
        return FilterChip(
          label: Text(role.name),
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              if (selected) {
                _selectedRoleIds.add(role.id);
              } else {
                _selectedRoleIds.remove(role.id);
              }
            });
          },
          selectedColor: accent.withValues(alpha: 0.18),
          checkmarkColor: accent,
          backgroundColor: colors.chipBackground,
          side: BorderSide(
            color: isSelected ? accent.withValues(alpha: 0.6) : colors.border,
          ),
          labelStyle: AppTextStyles.caption.copyWith(
            color: isSelected ? colors.textPrimary : colors.textSecondary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSearchBar() {
    return AdminSearchField(
      hintText: 'Search users by name, email, or mobile...',
      onChanged: (value) {
        ref.read(adminUsersProvider.notifier).updateSearch(value);
      },
    );
  }

  Widget _buildRoleSearchBar() {
    return AdminSearchField(
      height: 38,
      iconSize: 16,
      borderRadius: 10,
      hintText: 'Search roles...',
      showClearButton: _roleSearchQuery.isNotEmpty,
      onChanged: (value) {
        setState(() {
          _roleSearchQuery = value;
        });
      },
      onClear: () {
        setState(() {
          _roleSearchQuery = '';
        });
      },
    );
  }

  Widget _buildUsersTable(AdminUsersState state) {
    final users = state.data!.items;
    return AdminDataTable(
      columns: const [
        'Name',
        'Email',
        'Country',
        'Tier',
        'Roles',
        'Status',
        'Created',
        'Actions',
      ],
      columnWidths: const [1.3, 1.6, 0.8, 0.8, 1.5, 0.8, 1.0, 1.8],
      sortBy: state.sortBy,
      isDesc: state.isDesc,
      onSort: (colName) {
        String field = colName.toLowerCase();
        if (colName == 'Name') field = 'first_name';
        if (colName == 'Created') field = 'created_at';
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
        final rolesStr = u.roles
            .where((r) => !r.retired)
            .map((r) => r.name)
            .join(', ');
        final tier = u.subscription?.tier ?? 'free';
        final isSelected = _selectedUserId == u.id;
        final rowAccent = AppColors.adaptiveBlueLight;

        return [
          Text(
            '${u.firstName} ${u.lastName}',
            style: AppTextStyles.body2.copyWith(
              color: isSelected ? rowAccent : context.appColors.textPrimary,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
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
          Text(
            u.country ?? 'N/A',
            style: AppTextStyles.caption.copyWith(
              color: context.appColors.textSecondary,
            ),
          ),
          TierBadge(tier: tier),
          Text(
            rolesStr.isEmpty ? 'None' : rolesStr,
            style: AppTextStyles.caption.copyWith(
              color: context.appColors.textSecondary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: u.retired
                  ? AppColors.rose.withValues(alpha: 0.1)
                  : AppColors.accentGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              u.retired ? 'Retired' : 'Active',
              style: AppTextStyles.badge.copyWith(
                color: u.retired ? AppColors.rose : AppColors.accentGreen,
              ),
            ),
          ),
          Text(
            _formatDate(u.createdAt),
            style: AppTextStyles.caption.copyWith(
              color: context.appColors.textSecondary,
            ),
          ),
          // Actions: Analytics Icon Button + Manage Roles button
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // View Learner Dashboard Button
              Tooltip(
                message: 'View ${u.firstName}\'s Dashboard & Analytics',
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => UserAnalyticsDialog.show(context, u),
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        Icons.insights_rounded,
                        size: 15,
                        color: rowAccent,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),

              // Manage Roles Button
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: OutlinedButton.icon(
                  icon: Icon(
                    isSelected ? Icons.check : Icons.shield_outlined,
                    size: 14,
                    color: isSelected ? AppColors.accentGreen : rowAccent,
                  ),
                  label: Text(
                    isSelected ? 'Selected' : 'Manage',
                    style: AppTextStyles.caption.copyWith(
                      color: isSelected ? AppColors.accentGreen : rowAccent,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    minimumSize: const Size(0, 30),
                    side: BorderSide(
                      color: isSelected
                          ? AppColors.accentGreen.withValues(alpha: 0.6)
                          : AppColors.primary.withValues(alpha: 0.4),
                    ),
                    backgroundColor: isSelected
                        ? AppColors.accentGreen.withValues(alpha: 0.1)
                        : Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () => _selectUserFromTable(u),
                ),
              ),
            ],
          ),
        ];
      }).toList(),
    );
  }

  Future<void> _saveRoleAssignment() async {
    if (_selectedUserId == null) return;
    setState(() => _isSavingRoles = true);
    try {
      await ref
          .read(adminUsersProvider.notifier)
          .assignRoles(_selectedUserId!, _selectedRoleIds);

      final rolesState = ref.read(adminRolesProvider);
      if (_selectedUser != null && rolesState.data != null) {
        final assignedRoles = rolesState.data!.items
            .where((r) => _selectedRoleIds.contains(r.id))
            .toList();
        setState(() {
          _selectedUser = _selectedUser!.copyWith(roles: assignedRoles);
        });
      }

      if (mounted) {
        CenterToast.showSuccess(
          context,
          _selectedUser != null
              ? 'Roles updated successfully for ${_selectedUser!.firstName} ${_selectedUser!.lastName}!'
              : 'Roles updated successfully!',
          title: 'Roles Updated',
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
      if (mounted) setState(() => _isSavingRoles = false);
    }
  }

  String _formatDate(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }
}
