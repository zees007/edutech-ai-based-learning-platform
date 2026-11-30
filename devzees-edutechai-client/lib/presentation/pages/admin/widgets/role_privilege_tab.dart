import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';
import 'package:devzees_edutechai_client/core/theme/theme_palette.dart';
import '../../../../core/providers/admin_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../data/models/admin/privilege_response.dart';
import '../../../../data/models/admin/role_create_request.dart';
import '../../../../data/models/admin/role_edit_request.dart';
import '../../../widgets/center_toast.dart';
import '../../../widgets/gradient_button.dart';
import 'admin_data_table.dart';
import 'admin_loading_skeleton.dart';
import 'admin_ui_components.dart';

/// Role & Privilege Matrix tab.
class RolePrivilegeTab extends ConsumerStatefulWidget {
  final bool showHeader;

  const RolePrivilegeTab({super.key, this.showHeader = true});

  @override
  ConsumerState<RolePrivilegeTab> createState() => _RolePrivilegeTabState();
}

class _RolePrivilegeTabState extends ConsumerState<RolePrivilegeTab> {
  final _roleNameController = TextEditingController();
  List<int> _selectedPrivilegeIds = [];
  bool _isCreating = false;
  String? _editingRoleId;
  bool _isPrivilegesExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(adminRolesProvider.notifier).loadRoles();
    });
  }

  @override
  void dispose() {
    _roleNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rolesState = ref.watch(adminRolesProvider);
    final privilegesAsync = ref.watch(adminPrivilegesProvider);
    final colors = context.appColors;
    final isMobile = Responsive.isMobile(context);

    return AdminPageBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.showHeader) ...[
            const AdminSectionHeader(
              icon: Icons.shield_outlined,
              title: 'Role & Privilege Management',
              subtitle:
                  'Create roles, assign privileges, and view the system privilege matrix',
            ),
            SizedBox(height: isMobile ? 18 : 24),
          ],

          // Roles Table
          _buildRolesTable(rolesState),
          SizedBox(height: isMobile ? 24 : 32),
          // Create Role Form
          _buildRoleForm(privilegesAsync),

          SizedBox(height: isMobile ? 24 : 32),

          // All Privileges Section
          Container(
            width: double.infinity,
            height: 1,
            color: colors.border,
          ),
          SizedBox(height: isMobile ? 20 : 24),
          Text(
            'All Available Privilege Codes',
            style: (isMobile ? AppTextStyles.subtitle1 : AppTextStyles.h4)
                .copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 16),
          _buildPrivilegesTable(privilegesAsync),
        ],
      ),
    );
  }

  Widget _buildRolesTable(AdminRolesState rolesState) {
    final colors = context.appColors;

    if (rolesState.isLoading && rolesState.data == null) {
      return const AdminTableSkeleton(rowCount: 4);
    }
    if (rolesState.error != null) {
      return AdminErrorCard(
        message: rolesState.error!,
        onRetry: () => ref.read(adminRolesProvider.notifier).loadRoles(),
      );
    }

    final roles = rolesState.data?.items ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'System Roles Overview',
          style: AppTextStyles.subtitle1.copyWith(
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        AdminDataTable(
          columns: const [
            'Role Name',
            'Privileges',
            'Assigned Privileges',
            'Created',
            'Actions',
          ],
          columnWidths: const [1.2, 2.5, 2.3, 1.0, 0.8],
          sortBy: rolesState.sortBy,
          isDesc: rolesState.isDesc,
          onSort: (colName) {
            String field = colName.toLowerCase();
            if (colName == 'Role Name') field = 'name';
            if (colName == 'Created') field = 'created_at';
            ref.read(adminRolesProvider.notifier).setSort(field);
          },
          currentPage: rolesState.page,
          totalPages: rolesState.data!.totalPages,
          totalItems: rolesState.data!.total,
          pageSize: rolesState.pageSize,
          onPageChanged: (newPage) {
            ref.read(adminRolesProvider.notifier).setPage(newPage);
          },
          onPageSizeChanged: (newSize) {
            ref.read(adminRolesProvider.notifier).setPageSize(newSize);
          },
          rows: roles.map<List<Widget>>((r) {
            final privNames = r.privileges.isNotEmpty
                ? r.privileges.map((p) => p.name).join(', ')
                : 'No Privileges';
            return [
              Text(
                r.name,
                style: AppTextStyles.body2.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              _PrivilegeExpandableCell(privileges: r.privileges),
              Text(
                privNames,
                style: AppTextStyles.caption.copyWith(
                  color: colors.textSecondary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                _formatDate(r.createdAt),
                style: AppTextStyles.caption.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.edit,
                      color: AppColors.adaptiveBlueLight,
                      size: 18,
                    ),
                    onPressed: () {
                      setState(() {
                        _editingRoleId = r.id;
                        _roleNameController.text = r.name;
                        _selectedPrivilegeIds = r.privileges
                            .map((p) => p.id)
                            .toList();
                      });
                    },
                    tooltip: 'Edit Role',
                  ),
                ],
              ),
            ];
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildRoleForm(AsyncValue<List<PrivilegeResponse>> privilegesAsync) {
    final colors = context.appColors;
    final isMobile = Responsive.isMobile(context);
    final accentViolet = AppColors.primary;

    return AdminSurfaceCard(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  _editingRoleId == null ? 'Create New Role' : 'Edit Role',
                  style: AppTextStyles.subtitle1.copyWith(
                    color: colors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Wrap(
                spacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (_editingRoleId != null)
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _editingRoleId = null;
                          _roleNameController.clear();
                          _selectedPrivilegeIds = [];
                        });
                      },
                      icon: Icon(
                        Icons.close,
                        size: 16,
                        color: colors.textSecondary,
                      ),
                      label: Text(
                        'Cancel Edit',
                        style: AppTextStyles.caption.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  // Zoom / Expand in-place icon
                  IconButton(
                    tooltip: _isPrivilegesExpanded
                        ? 'Collapse Privileges'
                        : 'Zoom / Expand Privileges',
                    icon: Icon(
                      _isPrivilegesExpanded
                          ? Icons.close_fullscreen
                          : Icons.open_in_full,
                      size: 18,
                      color: _isPrivilegesExpanded
                          ? accentViolet
                          : colors.textSecondary,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: _isPrivilegesExpanded
                          ? accentViolet.withValues(alpha: 0.15)
                          : colors.surfaceSubtle,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(
                          color: _isPrivilegesExpanded
                              ? accentViolet.withValues(alpha: 0.4)
                              : colors.border,
                        ),
                      ),
                    ),
                    onPressed: () {
                      setState(() {
                        _isPrivilegesExpanded = !_isPrivilegesExpanded;
                      });
                    },
                  ),
                  // Fullscreen dialog popup
                  IconButton(
                    tooltip: 'Open in Full Dialog Window',
                    icon: const Icon(Icons.fullscreen, size: 20),
                    color: colors.textSecondary,
                    style: IconButton.styleFrom(
                      backgroundColor: colors.surfaceSubtle,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(color: colors.border),
                      ),
                    ),
                    onPressed: () => _openPrivilegeDialog(privilegesAsync),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Role Name
          Text(
            'Role Name *',
            style: AppTextStyles.label.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _roleNameController,
            style: AppTextStyles.body2.copyWith(
              color: colors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'e.g. Content Editor',
              hintStyle: AppTextStyles.body2.copyWith(
                color: colors.textSecondary,
              ),
              filled: true,
              fillColor: colors.surfaceSubtle,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colors.accentBlue, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Privilege Selection
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(
                'Assign Privileges (${_selectedPrivilegeIds.length} selected):',
                style: AppTextStyles.label.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              if (privilegesAsync.hasValue)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () {
                        setState(() {
                          _selectedPrivilegeIds = privilegesAsync.value!
                              .map((p) => p.id)
                              .toList();
                        });
                      },
                      child: Text(
                        'Select All',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.adaptiveBlueLight,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () {
                        setState(() {
                          _selectedPrivilegeIds = [];
                        });
                      },
                      child: Text(
                        'Clear',
                        style: AppTextStyles.caption.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
          privilegesAsync.when(
            data: (privileges) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                constraints: BoxConstraints(
                  maxHeight: _isPrivilegesExpanded ? 650 : 300,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: colors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _isPrivilegesExpanded
                          ? accentViolet.withValues(alpha: 0.5)
                          : colors.border,
                    ),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: SingleChildScrollView(
                    child: _PrivilegeTreeView(
                      allPrivileges: privileges,
                      selectedIds: _selectedPrivilegeIds,
                      onChanged: (newSelections) {
                        setState(() {
                          _selectedPrivilegeIds = newSelections;
                        });
                      },
                    ),
                  ),
                ),
              );
            },
            loading: () => const AdminCompactSectionSkeleton(height: 80),
            error: (err, _) => Text(
              'Failed to load privileges',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.adaptiveRoseLight,
              ),
            ),
          ),
          const SizedBox(height: 20),
          GradientButton(
            width: double.infinity,
            height: 44,
            borderRadius: BorderRadius.circular(12),
            isLoading: _isCreating,
            text: _editingRoleId == null ? 'Create Role' : 'Update Role',
            onPressed: _submitRole,
          ),
        ],
      ),
    );
  }

  Widget _buildPrivilegesTable(
    AsyncValue<List<PrivilegeResponse>> privilegesAsync,
  ) {
    final colors = context.appColors;
    final adaptiveAccent = AppColors.adaptiveBlueLight;

    return privilegesAsync.when(
      data: (privileges) => AdminDataTable(
        columns: const ['ID', 'Code', 'Name', 'Order'],
        columnWidths: const [0.5, 2.0, 2.0, 0.5],
        rows: privileges.map<List<Widget>>((p) {
          return [
            Text(
              '${p.id}',
              style: AppTextStyles.caption.copyWith(
                color: colors.textSecondary,
              ),
            ),
            Text(
              p.code,
              style: AppTextStyles.code.copyWith(
                fontSize: 12,
                color: adaptiveAccent,
              ),
            ),
            Text(
              p.name,
              style: AppTextStyles.body2.copyWith(
                color: colors.textSecondary,
              ),
            ),
            Text(
              '${p.orderNumber}',
              style: AppTextStyles.caption.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ];
        }).toList(),
      ),
      loading: () => const AdminTableSkeleton(rowCount: 4),
      error: (err, _) => AdminErrorCard(
        message: 'Failed to load privileges',
        onRetry: () => ref.invalidate(adminPrivilegesProvider),
      ),
    );
  }

  Future<void> _submitRole() async {
    final name = _roleNameController.text.trim();
    if (name.isEmpty) {
      CenterToast.showWarning(
        context,
        'Role name is required',
        title: 'Validation Error',
      );
      return;
    }

    setState(() => _isCreating = true);
    try {
      if (_editingRoleId == null) {
        final request = RoleCreateRequest(
          name: name,
          privilegeIds: _selectedPrivilegeIds,
        );
        await ref.read(adminRolesProvider.notifier).createRole(request);
      } else {
        final request = RoleEditRequest(
          name: name,
          privilegeIds: _selectedPrivilegeIds,
        );
        await ref
            .read(adminRolesProvider.notifier)
            .editRole(_editingRoleId!, request);
      }

      _editingRoleId = null;
      _roleNameController.clear();
      _selectedPrivilegeIds = [];
      if (mounted) {
        CenterToast.showSuccess(
          context,
          'Role "$name" saved successfully!',
          title: 'Role Saved',
        );
      }
    } catch (e) {
      if (mounted) {
        CenterToast.showError(
          context,
          e.toString().replaceAll('Exception: ', ''),
          title: 'Role Error',
        );
      }
    } finally {
      if (mounted) setState(() => _isCreating = false);
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  void _openPrivilegeDialog(
    AsyncValue<List<PrivilegeResponse>> privilegesAsync,
  ) {
    if (!privilegesAsync.hasValue) return;
    final allPrivs = privilegesAsync.value!;

    showDialog(
      context: context,
      builder: (ctx) {
        final colors = context.appColors;
        final isMobile = Responsive.isMobile(context);
        final dialogHeight =
            (MediaQuery.of(context).size.height * 0.65).clamp(280.0, 520.0);

        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return AlertDialog(
              backgroundColor: colors.popoverBackground,
              insetPadding: EdgeInsets.symmetric(
                horizontal: isMobile ? 16 : 32,
                vertical: 24,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: colors.border),
              ),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          color: AppColors.primary,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Assign Privileges (${_selectedPrivilegeIds.length} / ${allPrivs.length})',
                            style: AppTextStyles.subtitle1.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.close,
                      color: colors.textSecondary,
                      size: 20,
                    ),
                    onPressed: () => Navigator.of(dialogCtx).pop(),
                  ),
                ],
              ),
              content: SizedBox(
                width: isMobile ? double.maxFinite : 650,
                height: dialogHeight,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton.icon(
                          onPressed: () {
                            setDialogState(() {
                              setState(() {
                                _selectedPrivilegeIds = allPrivs
                                    .map((p) => p.id)
                                    .toList();
                              });
                            });
                          },
                          icon: const Icon(Icons.select_all, size: 16),
                          label: const Text('Select All'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.adaptiveBlueLight,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            setDialogState(() {
                              setState(() {
                                _selectedPrivilegeIds = [];
                              });
                            });
                          },
                          icon: const Icon(Icons.clear_all, size: 16),
                          label: const Text('Clear All'),
                          style: TextButton.styleFrom(
                            foregroundColor: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: colors.border),
                        ),
                        child: SingleChildScrollView(
                          child: _PrivilegeTreeView(
                            allPrivileges: allPrivs,
                            selectedIds: _selectedPrivilegeIds,
                            onChanged: (newSelections) {
                              setDialogState(() {
                                setState(() {
                                  _selectedPrivilegeIds = newSelections;
                                });
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                GradientButton(
                  height: 38,
                  borderRadius: BorderRadius.circular(10),
                  text: 'Done',
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _PrivilegeExpandableCell extends StatefulWidget {
  final List<dynamic> privileges;

  const _PrivilegeExpandableCell({required this.privileges});

  @override
  State<_PrivilegeExpandableCell> createState() =>
      _PrivilegeExpandableCellState();
}

class _PrivilegeExpandableCellState extends State<_PrivilegeExpandableCell> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: () {
            if (widget.privileges.isNotEmpty) {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            }
          },
          borderRadius: BorderRadius.circular(8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${widget.privileges.length}',
                  style: AppTextStyles.badge.copyWith(
                    color: AppColors.adaptiveBlueLight,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              if (widget.privileges.isNotEmpty) ...[
                const SizedBox(width: 8),
                Icon(
                  _isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  size: 18,
                  color: context.appColors.textSecondary,
                ),
              ],
            ],
          ),
        ),
        if (_isExpanded)
          Container(
            constraints: const BoxConstraints(maxHeight: 220),
            margin: const EdgeInsets.only(top: 8.0),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: context.appColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: context.appColors.border),
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: widget.privileges.map((p) {
                  final hasName =
                      p.name != null &&
                      p.name.toString().isNotEmpty &&
                      p.name.toString().toLowerCase() !=
                          p.code.toString().toLowerCase();
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 5,
                          height: 5,
                          margin: const EdgeInsets.only(top: 5, right: 8),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: p.code,
                                  style: AppTextStyles.code.copyWith(
                                    color: AppColors.adaptiveBlueLight,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (hasName)
                                  TextSpan(
                                    text: ' — ${p.name}',
                                    style: AppTextStyles.caption.copyWith(
                                      color: context.appColors.textSecondary,
                                      fontSize: 10.5,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
      ],
    );
  }
}

class _PrivilegeTreeView extends StatefulWidget {
  final List<PrivilegeResponse> allPrivileges;
  final List<int> selectedIds;
  final ValueChanged<List<int>> onChanged;

  const _PrivilegeTreeView({
    required this.allPrivileges,
    required this.selectedIds,
    required this.onChanged,
  });

  @override
  State<_PrivilegeTreeView> createState() => _PrivilegeTreeViewState();
}

class _PrivilegeTreeViewState extends State<_PrivilegeTreeView> {
  // Map of parentId -> list of children
  late Map<int?, List<PrivilegeResponse>> _tree;

  @override
  void initState() {
    super.initState();
    _buildTree();
  }

  @override
  void didUpdateWidget(covariant _PrivilegeTreeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.allPrivileges != widget.allPrivileges) {
      _buildTree();
    }
  }

  void _buildTree() {
    _tree = {};
    for (final p in widget.allPrivileges) {
      if (!_tree.containsKey(p.parentId)) {
        _tree[p.parentId] = [];
      }
      _tree[p.parentId]!.add(p);
    }
  }

  void _toggleSelection(int id, bool? selected) {
    final newSelections = List<int>.from(widget.selectedIds);
    final bool isSelected = selected ?? false;

    void toggleRecursive(int nodeId) {
      if (isSelected) {
        if (!newSelections.contains(nodeId)) newSelections.add(nodeId);
      } else {
        newSelections.remove(nodeId);
      }

      final children = _tree[nodeId] ?? [];
      for (final child in children) {
        toggleRecursive(child.id);
      }
    }

    toggleRecursive(id);
    widget.onChanged(newSelections);
  }

  Widget _buildNode(PrivilegeResponse node, int depth) {
    final children = _tree[node.id] ?? [];
    final isSelected = widget.selectedIds.contains(node.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: depth * 14.0, top: 3, bottom: 3),
          child: InkWell(
            onTap: () => _toggleSelection(node.id, !isSelected),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: Checkbox(
                      value: isSelected,
                      onChanged: (val) => _toggleSelection(node.id, val),
                      activeColor: AppColors.primary,
                      checkColor: Colors.white,
                      fillColor: WidgetStateProperty.resolveWith<Color>((
                        states,
                      ) {
                        if (states.contains(WidgetState.selected)) {
                          return AppColors.primary;
                        }
                        return context.appColors.surface;
                      }),
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.primary
                            : context.appColors.textSecondary,
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          node.code,
                          style: AppTextStyles.code.copyWith(
                            color: isSelected
                                ? context.appColors.textPrimary
                                : context.appColors.textSecondary,
                            fontWeight: children.isNotEmpty
                                ? FontWeight.w700
                                : FontWeight.w600,
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (node.name.isNotEmpty &&
                            node.name.toLowerCase() != node.code.toLowerCase())
                          Text(
                            node.name,
                            style: AppTextStyles.caption.copyWith(
                              color: context.appColors.textSecondary,
                              fontSize: 11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (children.isNotEmpty)
          ...children.map((c) => _buildNode(c, depth + 1)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final rootNodes = _tree[null] ?? [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: rootNodes.map((node) => _buildNode(node, 0)).toList(),
    );
  }
}
