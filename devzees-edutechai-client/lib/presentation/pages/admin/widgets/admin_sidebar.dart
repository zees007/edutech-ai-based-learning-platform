import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme_palette.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../widgets/gradient_text.dart';

enum AdminSection {
  users,
  roles,
  subscriptions,
  settings,
  analytics,
  feedbacks,
}

/// Admin sidebar navigation matching the main [LearningSidebar] brand logo,
/// tab hover/selection micro-interactions, and theme-adaptive color aesthetics.
class AdminSidebar extends StatelessWidget {
  final AdminSection selected;
  final ValueChanged<AdminSection> onSectionChanged;
  final bool expanded;
  final VoidCallback? onToggle;
  final VoidCallback? onClose;

  const AdminSidebar({
    super.key,
    required this.selected,
    required this.onSectionChanged,
    this.expanded = true,
    this.onToggle,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header (mirrors SidebarHeader in LearningSidebar)
          _buildBrandHeader(context, colors),
          SizedBox(height: expanded ? 16 : 12),

          // Navigation Items
          _buildNavItem(
            context,
            icon: Icons.people_outline_rounded,
            label: 'User Directory',
            section: AdminSection.users,
          ),
          _buildNavItem(
            context,
            icon: Icons.shield_outlined,
            label: 'Roles & Privileges',
            section: AdminSection.roles,
          ),
          _buildNavItem(
            context,
            icon: Icons.credit_card_outlined,
            label: 'Subscriptions',
            section: AdminSection.subscriptions,
          ),
          _buildNavItem(
            context,
            icon: Icons.tune_outlined,
            label: 'System Settings',
            section: AdminSection.settings,
          ),
          _buildNavItem(
            context,
            icon: Icons.bar_chart_rounded,
            label: 'Analytics',
            section: AdminSection.analytics,
          ),
          _buildNavItem(
            context,
            icon: Icons.rate_review_outlined,
            label: 'Feedbacks & Reviews',
            section: AdminSection.feedbacks,
          ),
          const Spacer(),

          // Back to Learning Workspace
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: expanded ? 12 : 16,
              vertical: 16,
            ),
            child: _BackToLearningButton(expanded: expanded),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandHeader(BuildContext context, AppThemeColors colors) {
    if (!expanded && onClose == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Tooltip(
            message: 'Expand sidebar',
            waitDuration: const Duration(milliseconds: 300),
            child: IconButton(
              onPressed: onToggle,
              icon: Icon(
                Icons.menu,
                color: colors.textSecondary,
                size: 20,
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 16, left: 16, right: 12, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Text(
                      '⚡ ',
                      style: AppTextStyles.h4.copyWith(fontWeight: FontWeight.w900),
                    ),
                    Flexible(
                      child: GradientText(
                        'EduTech',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.h3.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.2),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.4),
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'AI',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: context.isDarkMode
                              ? AppColors.blueLight
                              : AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (onClose != null)
                IconButton(
                  tooltip: 'Close menu',
                  onPressed: onClose,
                  icon: Icon(
                    Icons.menu_open,
                    color: colors.textSecondary,
                  ),
                )
              else if (onToggle != null)
                IconButton(
                  tooltip: 'Collapse sidebar',
                  onPressed: onToggle,
                  icon: Icon(
                    Icons.menu_open,
                    color: colors.textSecondary,
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 4, top: 2),
            child: Text(
              'ADMIN CONSOLE',
              style: AppTextStyles.captionBold.copyWith(
                fontSize: 10,
                letterSpacing: 1.2,
                color: colors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required AdminSection section,
  }) {
    final isSelected = selected == section;

    return _NavItemTile(
      icon: icon,
      label: label,
      isSelected: isSelected,
      expanded: expanded,
      onTap: () => onSectionChanged(section),
    );
  }
}

class _NavItemTile extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final bool expanded;
  final VoidCallback onTap;

  const _NavItemTile({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.expanded,
    required this.onTap,
  });

  @override
  State<_NavItemTile> createState() => _NavItemTileState();
}

class _NavItemTileState extends State<_NavItemTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    if (!widget.expanded) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Center(
          child: Tooltip(
            message: widget.label,
            waitDuration: const Duration(milliseconds: 300),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              onEnter: (_) => setState(() => _isHovered = true),
              onExit: (_) => setState(() => _isHovered = false),
              child: InkWell(
                onTap: widget.onTap,
                borderRadius: BorderRadius.circular(12),
                hoverColor: Colors.transparent,
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  curve: Curves.easeOut,
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: widget.isSelected
                        ? AppColors.primary.withValues(alpha: 0.14)
                        : (_isHovered
                              ? AppColors.primary.withValues(alpha: 0.05)
                              : (isDark
                                    ? Colors.white.withValues(alpha: 0.05)
                                    : colors.surfaceSubtle)),
                    border: Border.all(
                      color: widget.isSelected
                          ? AppColors.primary.withValues(alpha: 0.38)
                          : (_isHovered
                                ? AppColors.primary.withValues(alpha: 0.10)
                                : (isDark
                                      ? Colors.white.withValues(alpha: 0.08)
                                      : colors.border)),
                      width: 1,
                    ),
                    boxShadow: widget.isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.15),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    widget.icon,
                    size: 20,
                    color: widget.isSelected
                        ? AppColors.primary
                        : (_isHovered
                              ? AppColors.primary.withValues(alpha: 0.8)
                              : (isDark
                                    ? Colors.white.withValues(alpha: 0.7)
                                    : colors.textSecondary)),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3.0),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(8),
          hoverColor: Colors.transparent,
          splashColor: AppColors.primary.withValues(alpha: 0.12),
          highlightColor: Colors.transparent,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: widget.isSelected
                  ? AppColors.primary.withValues(alpha: 0.14)
                  : (_isHovered
                        ? AppColors.primary.withValues(alpha: 0.05)
                        : Colors.transparent),
              border: Border.all(
                color: widget.isSelected
                    ? AppColors.primary.withValues(alpha: 0.38)
                    : (_isHovered
                          ? AppColors.primary.withValues(alpha: 0.10)
                          : Colors.transparent),
              ),
              boxShadow: widget.isSelected
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  widget.icon,
                  color: widget.isSelected
                      ? AppColors.primary
                      : (_isHovered
                            ? AppColors.primary.withValues(alpha: 0.8)
                            : colors.textSecondary.withValues(alpha: 0.7)),
                  size: 18,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.label,
                    style: AppTextStyles.label.copyWith(
                      color: (widget.isSelected || _isHovered)
                          ? colors.textPrimary
                          : colors.textSecondary,
                      fontWeight: (widget.isSelected || _isHovered)
                          ? FontWeight.w600
                          : FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BackToLearningButton extends StatefulWidget {
  final bool expanded;

  const _BackToLearningButton({required this.expanded});

  @override
  State<_BackToLearningButton> createState() => _BackToLearningButtonState();
}

class _BackToLearningButtonState extends State<_BackToLearningButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    if (!widget.expanded) {
      return Tooltip(
        message: 'Learning Workspace',
        waitDuration: const Duration(milliseconds: 300),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: InkWell(
            onTap: () => context.go('/learning'),
            borderRadius: BorderRadius.circular(12),
            hoverColor: Colors.transparent,
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOut,
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: _isHovered
                    ? AppColors.primary.withValues(alpha: 0.10)
                    : (isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : colors.surfaceSubtle),
                border: Border.all(
                  color: _isHovered
                      ? AppColors.primary.withValues(alpha: 0.30)
                      : (isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : colors.border),
                ),
              ),
              child: Icon(
                Icons.school_outlined,
                color: _isHovered ? AppColors.primary : colors.textSecondary,
                size: 20,
              ),
            ),
          ),
        ),
      );
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      opaque: true,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: InkWell(
        onTap: () => context.go('/learning'),
        mouseCursor: SystemMouseCursors.click,
        borderRadius: BorderRadius.circular(8),
        hoverColor: Colors.transparent,
        splashColor: AppColors.primary.withValues(alpha: 0.12),
        highlightColor: Colors.transparent,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: _isHovered
                ? AppColors.primary.withValues(alpha: 0.08)
                : Colors.transparent,
            border: Border.all(
              color: _isHovered
                  ? AppColors.primary.withValues(alpha: 0.25)
                  : colors.border,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.school_outlined,
                color: _isHovered ? AppColors.primary : colors.textSecondary,
                size: 18,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Learning Workspace',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label.copyWith(
                    color: _isHovered ? colors.textPrimary : colors.textSecondary,
                    fontWeight: _isHovered ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
