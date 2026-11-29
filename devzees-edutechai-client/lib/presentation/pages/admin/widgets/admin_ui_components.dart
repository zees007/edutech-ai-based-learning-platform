import 'package:flutter/material.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/core/theme/text_styles.dart';
import 'package:devzees_edutechai_client/core/theme/theme_palette.dart';
import 'package:devzees_edutechai_client/presentation/widgets/gradient_text.dart';

/// Responsive scrollable body wrapper for Admin Console tabs.
///
/// Applies canonical [Responsive] padding across Mobile (`< 768`),
/// Tablet (`768–1023`), Desktop (`1024–1439`), and Large Desktop (`>= 1440`),
/// and centers content within a clean maximum width on ultra-wide viewports.
class AdminPageBody extends StatelessWidget {
  final Widget child;
  final ScrollController? controller;
  final ScrollPhysics? physics;

  const AdminPageBody({
    super.key,
    required this.child,
    this.controller,
    this.physics,
  });

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);
    final bool isLargeDesktop = Responsive.isLargeDesktop(context);

    return SingleChildScrollView(
      controller: controller,
      physics: physics,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : (isLargeDesktop ? 32 : 24),
        vertical: isMobile ? 16 : 24,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isLargeDesktop ? 1480 : 1280,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Theme-reactive elevated surface card for Admin Console panels and forms.
class AdminSurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final Color? borderColor;

  const AdminSurfaceCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius = 16.0,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final isMobile = Responsive.isMobile(context);

    return Container(
      padding: padding ?? EdgeInsets.all(isMobile ? 16 : 22),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor ?? colors.border),
        boxShadow: isDark ? null : colors.cardShadow,
      ),
      child: child,
    );
  }
}

/// Unified Dashboard-grade KPI metric card for Admin Console tabs (Analytics, Feedbacks, etc.).
class AdminKpiCard extends StatefulWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final String? badgeText;
  final String? subtitle;
  final double? progress;
  final VoidCallback? onTap;
  final bool isSelected;

  const AdminKpiCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    this.badgeText,
    this.subtitle,
    this.progress,
    this.onTap,
    this.isSelected = false,
  });

  @override
  State<AdminKpiCard> createState() => _AdminKpiCardState();
}

class _AdminKpiCardState extends State<AdminKpiCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final isMobile = Responsive.isMobile(context);
    final highlighted = _isHovered || widget.isSelected;
    final accent = widget.iconColor;

    final cardContent = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      transform: Matrix4.translationValues(0, _isHovered ? -3.0 : 0.0, 0),
      padding: EdgeInsets.all(isMobile ? 14 : 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: highlighted
              ? [
                  accent.withValues(alpha: isDark ? 0.16 : 0.09),
                  colors.surface,
                ]
              : [
                  accent.withValues(alpha: isDark ? 0.06 : 0.03),
                  colors.surface,
                ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: widget.isSelected
              ? accent.withValues(alpha: 0.75)
              : (_isHovered ? accent.withValues(alpha: 0.45) : colors.border),
          width: widget.isSelected ? 1.5 : 1.0,
        ),
        boxShadow: highlighted
            ? [
                BoxShadow(
                  color: accent.withValues(alpha: isDark ? 0.22 : 0.14),
                  blurRadius: 20,
                  spreadRadius: -4,
                  offset: const Offset(0, 8),
                ),
              ]
            : (isDark ? null : colors.cardShadow),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: isMobile ? 34 : 38,
                height: isMobile ? 34 : 38,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      accent.withValues(alpha: isDark ? 0.28 : 0.18),
                      accent.withValues(alpha: isDark ? 0.10 : 0.07),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: accent.withValues(alpha: 0.25),
                  ),
                ),
                child: Icon(
                  widget.icon,
                  color: accent,
                  size: isMobile ? 18 : 20,
                ),
              ),
              if (widget.badgeText != null) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: isDark ? 0.16 : 0.10),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: accent.withValues(alpha: 0.28),
                        ),
                      ),
                      child: Text(
                        widget.badgeText!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.badge.copyWith(
                          color: accent,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: isMobile ? 12 : 14),
          Text(
            widget.value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (isMobile ? AppTextStyles.subtitle1 : AppTextStyles.h3)
                .copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: isMobile ? 21 : 25,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.label,
            style: AppTextStyles.caption.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (widget.subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              widget.subtitle!,
              style: AppTextStyles.caption.copyWith(
                color: colors.textSecondary.withValues(alpha: 0.8),
                fontSize: 11,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (widget.progress != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Container(
                height: 4,
                width: double.infinity,
                color: colors.border.withValues(alpha: isDark ? 0.5 : 0.45),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: widget.progress!.clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          accent.withValues(alpha: 0.65),
                          accent,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );

    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: widget.onTap != null
          ? GestureDetector(
              onTap: widget.onTap,
              child: cardContent,
            )
          : cardContent,
    );
  }
}

/// Consistent section header matching the app's gradient squircle + typography aesthetic.
class AdminSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? badge;
  final Widget? leading;
  final Widget? trailing;
  final bool useGradientTitle;

  const AdminSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.badge,
    this.leading,
    this.trailing,
    this.useGradientTitle = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isMobile = Responsive.isMobile(context);

    final titleStyle = (isMobile ? AppTextStyles.subtitle1 : AppTextStyles.h4)
        .copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w800,
        );

    final Widget titleWidget = useGradientTitle
        ? GradientText(
            title,
            gradient: colors.primaryGradient,
            style: titleStyle.copyWith(color: Colors.white),
          )
        : Text(title, style: titleStyle);

    final Widget textColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 6,
          children: [
            titleWidget,
            ?badge,
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            style: AppTextStyles.body2.copyWith(
              color: colors.textSecondary,
              fontSize: isMobile ? 13 : 14,
            ),
          ),
        ],
      ],
    );

    final Widget? heroIcon = icon != null
        ? Container(
            width: isMobile ? 34 : 38,
            height: isMobile ? 34 : 38,
            decoration: BoxDecoration(
              gradient: colors.primaryGradient,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                icon,
                color: Colors.white,
                size: isMobile ? 18 : 20,
              ),
            ),
          )
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: 14),
            ] else if (heroIcon != null) ...[
              heroIcon,
              const SizedBox(width: 12),
            ],
            Expanded(child: textColumn),
            if (trailing != null && !isMobile) ...[
              const SizedBox(width: 16),
              trailing!,
            ],
          ],
        ),
        if (trailing != null && isMobile) ...[
          const SizedBox(height: 12),
          trailing!,
        ],
      ],
    );
  }
}

/// Unified error banner for Admin Console tabs.
class AdminErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const AdminErrorCard({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final errorColor = AppColors.adaptiveRoseLight;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.rose.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.rose.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: errorColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.body2.copyWith(color: errorColor),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onRetry,
            child: Text(
              'Retry',
              style: AppTextStyles.button.copyWith(color: errorColor),
            ),
          ),
        ],
      ),
    );
  }
}

/// Unified theme-reactive search box for Admin Console tabs.
class AdminSearchField extends StatelessWidget {
  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final bool showClearButton;
  final double height;
  final double iconSize;
  final double borderRadius;

  const AdminSearchField({
    super.key,
    this.controller,
    required this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.showClearButton = false,
    this.height = 44,
    this.iconSize = 18,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: colors.border),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        style: AppTextStyles.body2.copyWith(color: colors.textPrimary),
        decoration: InputDecoration(
          isDense: true,
          filled: false,
          hintText: hintText,
          hintStyle: AppTextStyles.body2.copyWith(color: colors.textSecondary),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: colors.textSecondary,
            size: iconSize,
          ),
          suffixIcon: showClearButton && onClear != null
              ? IconButton(
                  icon: Icon(
                    Icons.clear_rounded,
                    color: colors.textSecondary,
                    size: 16,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: onClear,
                )
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            vertical: height <= 40 ? 10 : 12,
            horizontal: 8,
          ),
        ),
      ),
    );
  }
}
