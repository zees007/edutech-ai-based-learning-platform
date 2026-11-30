import 'package:flutter/material.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';

/// Unified frosted-glass section header pill matching `LIVE WORKSPACE PREVIEW`.
///
/// Renders a neutral translucent obsidian glass capsule (`white` 5% fill, 12%
/// hairline border, subtle ambient shadow) with a 6px glowing accent dot and
/// crisp uppercase tracking typography.
class SectionBadgePill extends StatelessWidget {
  final String label;
  final Color dotColor;
  final Color glowColor;

  const SectionBadgePill({
    super.key,
    required this.label,
    this.dotColor = const Color(0xFF00F5D4),
    this.glowColor = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: glowColor.withValues(alpha: 0.12),
            blurRadius: 16,
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: dotColor,
                boxShadow: [
                  BoxShadow(color: dotColor, blurRadius: 6),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFFD4D8E8),
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
