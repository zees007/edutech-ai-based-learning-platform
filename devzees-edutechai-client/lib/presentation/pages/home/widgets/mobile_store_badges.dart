import 'package:flutter/material.dart';
import 'package:devzees_edutechai_client/core/constants/app_store_links.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';

/// Obsidian-glass App Store and Google Play download badge row used across
/// the homepage Hero and terminal CTA footer.
class MobileStoreBadges extends StatelessWidget {
  final bool centered;
  final bool isCompact;
  final String? label;

  const MobileStoreBadges({
    super.key,
    this.centered = false,
    this.isCompact = false,
    this.label = 'Also available on',
  });

  @override
  Widget build(BuildContext context) {
    final WrapAlignment wrapAlignment = centered
        ? WrapAlignment.center
        : WrapAlignment.start;

    return Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.emerald,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.emerald.withValues(alpha: 0.70),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label!,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: const Color(0xFF94A3B8),
                    fontSize: isCompact ? 11.5 : 12.0,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: wrapAlignment,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _StoreBadgePill(
              icon: Icons.apple_rounded,
              eyebrow: 'Download on the',
              storeName: 'App Store',
              accentColor: const Color(0xFFE2E8F0),
              isCompact: isCompact,
              onTap: () =>
                  AppStoreLinks.openStoreUrl(AppStoreLinks.iosAppStoreUrl),
            ),
            _StoreBadgePill(
              icon: Icons.android_rounded,
              eyebrow: 'Get it on',
              storeName: 'Google Play',
              accentColor: AppColors.emerald,
              isCompact: isCompact,
              onTap: () =>
                  AppStoreLinks.openStoreUrl(AppStoreLinks.androidPlayStoreUrl),
            ),
          ],
        ),
      ],
    );
  }
}

class _StoreBadgePill extends StatefulWidget {
  final IconData icon;
  final String eyebrow;
  final String storeName;
  final Color accentColor;
  final bool isCompact;
  final VoidCallback onTap;

  const _StoreBadgePill({
    required this.icon,
    required this.eyebrow,
    required this.storeName,
    required this.accentColor,
    required this.isCompact,
    required this.onTap,
  });

  @override
  State<_StoreBadgePill> createState() => _StoreBadgePillState();
}

class _StoreBadgePillState extends State<_StoreBadgePill> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return SelectionContainer.disabled(
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        cursor: SystemMouseCursors.click,
        opaque: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _isHovered ? 1.03 : 1.0,
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOutCubic,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(
                horizontal: widget.isCompact ? 12 : 14,
                vertical: widget.isCompact ? 7 : 8,
              ),
              decoration: BoxDecoration(
                color: _isHovered
                    ? Color.alphaBlend(
                        widget.accentColor.withValues(alpha: 0.12),
                        const Color(0xE60B0D18),
                      )
                    : const Color(0xCC090A14),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _isHovered
                      ? widget.accentColor.withValues(alpha: 0.60)
                      : Colors.white.withValues(alpha: 0.18),
                  width: 1.1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                  if (_isHovered)
                    BoxShadow(
                      color: widget.accentColor.withValues(alpha: 0.18),
                      blurRadius: 16,
                      spreadRadius: -2,
                    ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    widget.icon,
                    color: widget.accentColor,
                    size: widget.isCompact ? 20 : 22,
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.eyebrow,
                        style: TextStyle(
                          color: const Color(0xFF94A3B8),
                          fontSize: widget.isCompact ? 8.5 : 9.0,
                          fontWeight: FontWeight.w600,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        widget.storeName,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: widget.isCompact ? 12.5 : 13.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                          height: 1.15,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
