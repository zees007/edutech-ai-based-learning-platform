import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:devzees_edutechai_client/core/services/subscription_service.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/core/theme/text_styles.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';
import 'package:devzees_edutechai_client/core/providers/auth_provider.dart';
import 'promo_countdown_clock.dart';

/// Top announcement banner for festive and promotional sales campaigns (e.g. Diwali Mega Sale).
/// Controlled dynamically via backend system settings (PROMO_BANNER_ENABLED, PROMO_BANNER_TEXT, etc.).
class PromoAnnouncementBar extends ConsumerStatefulWidget {
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onClaim;
  final VoidCallback? onDismiss;

  const PromoAnnouncementBar({
    super.key,
    this.margin,
    this.onClaim,
    this.onDismiss,
  });

  @override
  ConsumerState<PromoAnnouncementBar> createState() => _PromoAnnouncementBarState();
}

class _PromoAnnouncementBarState extends ConsumerState<PromoAnnouncementBar> {
  bool _localDismissed = false;

  void _dismissBanner() {
    setState(() => _localDismissed = true);
    ref.read(promoBannerDismissedProvider.notifier).dismiss();
    widget.onDismiss?.call();
  }

  void _handleClaim(BuildContext context) {
    if (widget.onClaim != null) {
      widget.onClaim!();
      return;
    }
    final authState = ref.read(authProvider);
    if (authState.isAuthenticated) {
      context.push('/subscription?claim=true');
    } else {
      context.go('/auth?redirect=/subscription&claim=true');
    }
  }

  void _copyCoupon(BuildContext context, String code) {
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.emerald, size: 18),
            const SizedBox(width: 8),
            Text(
              'Coupon "$code" copied to clipboard!',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        backgroundColor: AppColors.darkPalette.popoverBackground,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: AppColors.accentAmber.withValues(alpha: 0.45)),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isGloballyDismissed = ref.watch(promoBannerDismissedProvider);
    if (_localDismissed || isGloballyDismissed) return const SizedBox.shrink();

    final catalogAsync = ref.watch(pricingCatalogProvider);
    final catalog = catalogAsync.value;
    final banner = catalog?.promoBanner;

    if (banner == null || !banner.isActive) {
      return const SizedBox.shrink();
    }

    final isMobile = Responsive.isMobile(context);
    final text = banner.text.isNotEmpty
        ? banner.text
        : 'Limited Time Festive Offer: Upgrade today and save big!';
    final coupon = banner.couponCode;
    final remainingTime = banner.remainingTimeLabel;
    final validUntilDate = banner.validUntilDate;

    return Container(
      margin: widget.margin ?? const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xF20B0D1D), // Deep obsidian midnight
            Color(0xF215122B), // Royal violet dark glass
            Color(0xF20D1426), // Deep royal blue glass
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.accentAmber.withValues(alpha: 0.35),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.20),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            // Ambient glowing accent
            Positioned(
              right: -20,
              top: -20,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accentPink.withValues(alpha: 0.16),
                ),
              ),
            ),

            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 12 : 18,
                vertical: isMobile ? 10 : 10,
              ),
              child: isMobile
                  ? _buildMobileLayout(context, text, coupon, remainingTime, validUntilDate)
                  : _buildDesktopLayout(context, text, coupon, remainingTime, validUntilDate),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopLayout(
    BuildContext context,
    String text,
    String coupon,
    String? remainingTime,
    DateTime? validUntilDate,
  ) {
    return Row(
      children: [
        // Special Offer Sparkle Icon
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFFCD34D).withValues(alpha: 0.4)),
          ),
          child: const Icon(Icons.bolt_rounded, color: Color(0xFFFBBF24), size: 18),
        ),
        const SizedBox(width: 12),

        // Campaign Text
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.body2.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 12),

        // Countdown / Validity Clock
        if (validUntilDate != null) ...[
          PromoCountdownClock(
            targetDate: validUntilDate,
            onExpired: () {
              if (mounted) setState(() {});
            },
          ),
          const SizedBox(width: 10),
        ] else if (remainingTime != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFFFBBF24).withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.timer_outlined, size: 13, color: Color(0xFFFBBF24)),
                const SizedBox(width: 5),
                Text(
                  'Ends in $remainingTime',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFDE68A),
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
        ],

        // Coupon Chip
        if (coupon.isNotEmpty) ...[
          InkWell(
            onTap: () => _copyCoupon(context, coupon),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFFFCD34D).withValues(alpha: 0.6),
                  style: BorderStyle.solid,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'USE CODE: ',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFDE68A),
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    coupon,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFFBBF24),
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.copy_rounded,
                    size: 13,
                    color: Color(0xFFFDE68A),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],

        // CTA Button
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(9999),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: () => _handleClaim(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9999),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                  'Claim Offer',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                SizedBox(width: 4),
                Icon(Icons.arrow_forward_rounded, size: 14),
              ],
            ),
          ),
        ),

        const SizedBox(width: 8),

        // Dismiss X button
        IconButton(
          onPressed: _dismissBanner,
          icon: const Icon(Icons.close_rounded, size: 18, color: Colors.white70),
          splashRadius: 16,
          tooltip: 'Dismiss banner',
        ),
      ],
    );
  }

  Widget _buildMobileLayout(
    BuildContext context,
    String text,
    String coupon,
    String? remainingTime,
    DateTime? validUntilDate,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.bolt_rounded, color: Color(0xFFFBBF24), size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: AppTextStyles.caption.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            InkWell(
              onTap: _dismissBanner,
              child: const Padding(
                padding: EdgeInsets.all(2.0),
                child: Icon(Icons.close_rounded, size: 16, color: Colors.white70),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (coupon.isNotEmpty)
              InkWell(
                onTap: () => _copyCoupon(context, coupon),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: const Color(0xFFFCD34D).withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'CODE: ',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFDE68A),
                        ),
                      ),
                      Text(
                        coupon,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFFBBF24),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.copy_rounded, size: 11, color: Color(0xFFFDE68A)),
                    ],
                  ),
                ),
              )
            else
              const SizedBox.shrink(),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (validUntilDate != null) ...[
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: PromoCountdownClock(
                      targetDate: validUntilDate,
                      isCompact: true,
                      onExpired: () {
                        if (mounted) setState(() {});
                      },
                    ),
                  ),
                ] else if (remainingTime != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: const Color(0xFFFBBF24).withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.timer_outlined, size: 10, color: Color(0xFFFBBF24)),
                        const SizedBox(width: 3),
                        Text(
                          remainingTime,
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFFDE68A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                InkWell(
                  onTap: () => _handleClaim(context),
                  borderRadius: BorderRadius.circular(9999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Text(
                          'Claim Offer',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(Icons.arrow_forward_rounded, size: 12, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
