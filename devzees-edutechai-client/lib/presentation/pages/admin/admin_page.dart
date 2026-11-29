import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';
import 'package:devzees_edutechai_client/core/providers/auth_provider.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/core/theme/text_styles.dart';
import 'package:devzees_edutechai_client/core/theme/theme_palette.dart';
import 'package:devzees_edutechai_client/presentation/widgets/glow_background.dart';
import 'package:devzees_edutechai_client/presentation/widgets/gradient_text.dart';
import 'package:devzees_edutechai_client/presentation/widgets/shimmer_app_shell.dart';
import 'package:devzees_edutechai_client/presentation/widgets/smooth_collapsible_sidebar.dart';
import 'package:devzees_edutechai_client/presentation/widgets/theme_toggle_button.dart';
import 'widgets/admin_sidebar.dart';
import 'widgets/analytics_tab.dart';
import 'widgets/feedback_management_tab.dart';
import 'widgets/role_privilege_tab.dart';
import 'widgets/settings_tab.dart';
import 'widgets/subscription_manager_tab.dart';
import 'widgets/user_directory_tab.dart';

/// Main Admin Console page with sidebar navigation and content area.
class AdminPage extends ConsumerStatefulWidget {
  const AdminPage({super.key});

  @override
  ConsumerState<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends ConsumerState<AdminPage> {
  AdminSection _currentSection = AdminSection.users;
  bool _isSidebarExpanded = true;
  bool? _lastWasTablet;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isTablet = Responsive.isTablet(context);
    if (_lastWasTablet != isTablet) {
      _lastWasTablet = isTablet;
      // Default sidebar to collapsed on Tablet (768-1023px) so content keeps >=688px.
      _isSidebarExpanded = !isTablet;
    }
  }

  Widget _buildContent() {
    switch (_currentSection) {
      case AdminSection.users:
        return const UserDirectoryTab(
          key: ValueKey('admin_users_tab'),
          showHeader: false,
        );
      case AdminSection.roles:
        return const RolePrivilegeTab(
          key: ValueKey('admin_roles_tab'),
          showHeader: false,
        );
      case AdminSection.subscriptions:
        return const SubscriptionManagerTab(
          key: ValueKey('admin_subscriptions_tab'),
          showHeader: false,
        );
      case AdminSection.settings:
        return const SettingsTab(
          key: ValueKey('admin_settings_tab'),
          showHeader: false,
        );
      case AdminSection.analytics:
        return const AnalyticsTab(
          key: ValueKey('admin_analytics_tab'),
          showHeader: false,
        );
      case AdminSection.feedbacks:
        return const FeedbackManagementTab(
          key: ValueKey('admin_feedbacks_tab'),
          showHeader: false,
        );
    }
  }

  String _getSectionTitle() {
    switch (_currentSection) {
      case AdminSection.users:
        return 'User Directory & Role Assignment';
      case AdminSection.roles:
        return 'Role & Privilege Management';
      case AdminSection.subscriptions:
        return 'Subscriptions & Tier Management';
      case AdminSection.settings:
        return 'System Settings & Parameters';
      case AdminSection.analytics:
        return 'Platform Metrics & Distribution';
      case AdminSection.feedbacks:
        return 'Feedback & Testimonials Moderation';
    }
  }

  String _getSectionSubtitle() {
    switch (_currentSection) {
      case AdminSection.users:
        return 'Assign system roles to users and manage platform directory accounts';
      case AdminSection.roles:
        return 'Create roles, assign privileges, and view the system privilege matrix';
      case AdminSection.subscriptions:
        return 'Manage user subscription tiers, commercial plans, and role sync';
      case AdminSection.settings:
        return 'Configure runtime parameters, AI LLM models, limits, and promotions';
      case AdminSection.analytics:
        return 'Real-time overview of your platform user base and subscription health';
      case AdminSection.feedbacks:
        return 'Moderate learner reviews, featured testimonials, and internal notes';
    }
  }

  IconData _getSectionIcon() {
    switch (_currentSection) {
      case AdminSection.users:
        return Icons.people_outline_rounded;
      case AdminSection.roles:
        return Icons.shield_outlined;
      case AdminSection.subscriptions:
        return Icons.credit_card_outlined;
      case AdminSection.settings:
        return Icons.tune_outlined;
      case AdminSection.analytics:
        return Icons.bar_chart_rounded;
      case AdminSection.feedbacks:
        return Icons.rate_review_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    final authState = ref.watch(authProvider);
    if (authState.isInitial || (authState.isAuthenticated && authState.user == null)) {
      return const ShimmerAppShell(
        key: ValueKey('admin_shimmer_skeleton'),
        variant: ShimmerShellVariant.admin,
      );
    }

    final bool isMobile = Responsive.isMobile(context);

    if (isMobile) {
      return Scaffold(
        backgroundColor: colors.workspaceBackground,
        appBar: AppBar(
          backgroundColor: colors.topBarBackground,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: colors.border),
          ),
          leading: Builder(
            builder: (context) => IconButton(
              icon: Icon(Icons.menu_rounded, color: colors.textSecondary),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          title: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  gradient: colors.primaryGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(_getSectionIcon(), color: Colors.white, size: 16),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: GradientText(
                  _getSectionTitle(),
                  gradient: colors.primaryGradient,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.subtitle2.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          actions: const [
            ThemeToggleButton(size: 30),
            SizedBox(width: 10),
          ],
        ),
        drawer: Drawer(
          backgroundColor: colors.sidebarBackground,
          child: AdminSidebar(
            selected: _currentSection,
            onClose: () => Navigator.of(context).pop(),
            onSectionChanged: (section) {
              setState(() => _currentSection = section);
              Navigator.of(context).pop();
            },
          ),
        ),
        body: GlowBackground(child: _buildContent()),
      );
    }

    final bool isTablet = Responsive.isTablet(context);

    return Scaffold(
      backgroundColor: colors.workspaceBackground,
      body: GlowBackground(
        child: Row(
          children: [
            // Sidebar
            SmoothCollapsibleSidebar(
              expanded: _isSidebarExpanded,
              expandedWidth: 260,
              collapsedWidth: 80,
              backgroundColor: colors.sidebarBackground,
              borderColor: colors.border,
              expandedBuilder: (_) => AdminSidebar(
                selected: _currentSection,
                expanded: true,
                onToggle: () {
                  setState(() {
                    _isSidebarExpanded = !_isSidebarExpanded;
                  });
                },
                onSectionChanged: (section) {
                  setState(() => _currentSection = section);
                },
              ),
              collapsedBuilder: (_) => AdminSidebar(
                selected: _currentSection,
                expanded: false,
                onToggle: () {
                  setState(() {
                    _isSidebarExpanded = !_isSidebarExpanded;
                  });
                },
                onSectionChanged: (section) {
                  setState(() => _currentSection = section);
                },
              ),
            ),
            // Main Content
            Expanded(
              child: Column(
                children: [
                  // Top Bar (displays active tab heading & subtitle)
                  Container(
                    height: 64,
                    padding: EdgeInsets.symmetric(horizontal: isTablet ? 16 : 24),
                    decoration: BoxDecoration(
                      color: colors.topBarBackground,
                      border: Border(
                        bottom: BorderSide(
                          color: colors.border,
                          width: 1,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            gradient: colors.primaryGradient,
                            borderRadius: BorderRadius.circular(9),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.25),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            _getSectionIcon(),
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GradientText(
                                _getSectionTitle(),
                                gradient: colors.primaryGradient,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.subtitle1.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: isTablet ? 15.5 : 17.5,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _getSectionSubtitle(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.caption.copyWith(
                                  color: colors.textSecondary,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        const ThemeToggleButton(size: 32),
                      ],
                    ),
                  ),
                  // Content Area
                  Expanded(child: _buildContent()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
