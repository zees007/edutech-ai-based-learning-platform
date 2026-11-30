import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/core/theme/app_theme.dart';
import 'package:devzees_edutechai_client/core/theme/theme_palette.dart';
import 'package:devzees_edutechai_client/core/theme/text_styles.dart';
import '../../../core/providers/auth_provider.dart';
import '../../widgets/glass_loader_overlay.dart';
import '../../widgets/center_toast.dart';
import '../../widgets/shimmer_loading.dart';

import 'widgets/auth_canvas.dart';
import 'widgets/auth_top_navbar.dart';
import 'widgets/auth_intro_header.dart';
import 'widgets/auth_form_card.dart';

class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key});

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  bool _isLogin = true;
  bool _isPreviewExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authProvider.notifier).clearError();
    });
  }

  void _toggleAuthMode() {
    setState(() {
      _isLogin = !_isLogin;
    });
  }

  void _setAuthMode(bool isLogin) {
    setState(() {
      _isLogin = isLogin;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final authState = ref.watch(authProvider);

    ref.listen<AuthState>(authProvider, (previous, next) {
      if (next.error != null &&
          next.error != previous?.error &&
          !next.isLoading &&
          (previous?.status == AuthStatus.authenticated &&
              next.status == AuthStatus.unauthenticated)) {
        CenterToast.showError(
          context,
          next.error!,
          title: 'Session Expired',
          duration: const Duration(milliseconds: 6000),
        );
      }
    });
    return Theme(
      data: AppTheme.darkTheme,
      child: Builder(
        builder: (themedContext) {
          final isDark = themedContext.isDarkMode;

          return Scaffold(
            backgroundColor: AppColors.darkPalette.scaffoldBackground,
            body: GlassLoaderOverlay(
              isLoading: authState.isLoading,
              title: authState.loadingMessage ?? 'Authenticating',
              child: Stack(
                children: [
                  // Light Mode Ambient Background
                  Positioned.fill(
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        opacity: !isDark ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        child: CustomPaint(
                          painter: _AmbientBackgroundPainter(isDark: false),
                        ),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Column(
                      children: [
                        AuthTopNavbar(isMobile: isMobile),
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.symmetric(
                              horizontal: isMobile ? 16 : 32,
                              vertical: isMobile ? 16 : 24,
                            ),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 1240,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    AuthIntroHeader(isMobile: isMobile),
                                    SizedBox(height: isMobile ? 24 : 28),
                                    AnimatedSwitcher(
                                      duration: const Duration(
                                        milliseconds: 280,
                                      ),
                                      switchInCurve: Curves.easeOut,
                                      switchOutCurve: Curves.easeIn,
                                      child: authState.isInitial
                                          ? _buildRefreshSkeleton(
                                              themedContext,
                                              isMobile: isMobile,
                                              isDark: isDark,
                                            )
                                          : KeyedSubtree(
                                              key: const ValueKey(
                                                'auth_form_body',
                                              ),
                                              child: isMobile
                                                  ? _buildMobileLayout(
                                                      themedContext,
                                                    )
                                                  : _buildDesktopLayout(),
                                            ),
                                    ),
                                    const SizedBox(height: 48),
                                    _buildSiteFooter(
                                      themedContext,
                                      isMobile: isMobile,
                                      isDark: isDark,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRefreshSkeleton(
    BuildContext context, {
    required bool isMobile,
    required bool isDark,
  }) {
    final colors = context.appColors;
    Widget buildCard({required double height}) {
      return Container(
        height: height,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colors.border),
          boxShadow: isDark ? null : colors.cardShadow,
        ),
        child: ShimmerLoading(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              ShimmerBox(width: 140, height: 20),
              SizedBox(height: 16),
              ShimmerBox(width: double.infinity, height: 42),
              SizedBox(height: 14),
              ShimmerBox(width: double.infinity, height: 42),
              SizedBox(height: 14),
              ShimmerBox(width: 180, height: 14),
              Spacer(),
              ShimmerBox(
                width: double.infinity,
                height: 46,
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ],
          ),
        ),
      );
    }

    if (isMobile) {
      return KeyedSubtree(
        key: const ValueKey('auth_refresh_skeleton_mobile'),
        child: buildCard(height: 360),
      );
    }

    return KeyedSubtree(
      key: const ValueKey('auth_refresh_skeleton_desktop'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 11, child: buildCard(height: 420)),
          const SizedBox(width: 32),
          Expanded(flex: 11, child: buildCard(height: 420)),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Column: Auth Canvas Flowchart
        Expanded(
          flex: 11,
          child: AuthCanvas(isLogin: _isLogin, onAuthModeChanged: _setAuthMode),
        ),
        const SizedBox(width: 32),
        // Right Column: Auth Form Card
        Expanded(
          flex: 11,
          child: AuthFormCard(
            isLogin: _isLogin,
            isMobile: false,
            onToggleMode: _toggleAuthMode,
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Form Card First for mobile
        AuthFormCard(
          isLogin: _isLogin,
          isMobile: true,
          onToggleMode: _toggleAuthMode,
        ),
        const SizedBox(height: 24),
        // Expandable Workspace Preview Toggle
        Center(
          child: OutlinedButton.icon(
            onPressed: () {
              setState(() {
                _isPreviewExpanded = !_isPreviewExpanded;
              });
            },
            icon: Icon(
              _isPreviewExpanded
                  ? Icons.keyboard_arrow_up
                  : Icons.keyboard_arrow_down,
              color: context.appColors.textSecondary,
            ),
            label: Text(
              _isPreviewExpanded
                  ? "Hide Workspace Preview"
                  : "See What You Unlock",
              style: AppTextStyles.subtitle2.copyWith(
                color: context.appColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              side: BorderSide(color: AppColors.primary.withValues(alpha: 0.4)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              backgroundColor: AppColors.primary.withValues(alpha: 0.08),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Expanded Content
        AnimatedSize(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: _isPreviewExpanded
              ? AuthCanvas(isLogin: _isLogin, onAuthModeChanged: _setAuthMode)
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }

  Widget _buildSiteFooter(
    BuildContext context, {
    required bool isMobile,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: isDark
                ? context.appColors.border
                : const Color(0xFFE2E8F0).withValues(alpha: 0.6),
          ),
        ),
      ),
      child: Center(
        child: Text(
          '© 2025 EduTechAI Inc. Autonomous Academic Swarms & Adaptive Pedagogy.',
          style: TextStyle(
            fontSize: isMobile ? 11.5 : 12,
            color: isDark
                ? context.appColors.textSecondary
                : const Color(0xFF94A3B8),
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _AmbientBackgroundPainter extends CustomPainter {
  final bool isDark;

  const _AmbientBackgroundPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    if (isDark) return;

    // Soft violet ambient aura at top left
    final paint1 = Paint()
      ..shader =
          RadialGradient(
            colors: [
              const Color(0xFF8B5CF6).withValues(alpha: 0.07),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.18, size.height * 0.12),
              radius: size.width * 0.4,
            ),
          );
    canvas.drawRect(Offset.zero & size, paint1);

    // Soft blue ambient aura at mid right
    final paint2 = Paint()
      ..shader =
          RadialGradient(
            colors: [
              const Color(0xFF3B82F6).withValues(alpha: 0.06),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.82, size.height * 0.40),
              radius: size.width * 0.45,
            ),
          );
    canvas.drawRect(Offset.zero & size, paint2);

    // Soft purple ambient aura at bottom
    final paint3 = Paint()
      ..shader =
          RadialGradient(
            colors: [
              const Color(0xFFA855F7).withValues(alpha: 0.05),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.50, size.height * 0.90),
              radius: size.width * 0.5,
            ),
          );
    canvas.drawRect(Offset.zero & size, paint3);
  }

  @override
  bool shouldRepaint(covariant _AmbientBackgroundPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
