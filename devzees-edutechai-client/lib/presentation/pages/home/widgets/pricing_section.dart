import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:devzees_edutechai_client/core/constants/responsive.dart';
import 'package:devzees_edutechai_client/core/providers/auth_provider.dart';
import 'package:devzees_edutechai_client/core/services/subscription_service.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/core/theme/text_styles.dart';
import 'package:devzees_edutechai_client/data/models/admin/subscription_tier_model.dart';
import 'package:devzees_edutechai_client/data/models/subscription/payment_models.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/section_badge_pill.dart';
import 'package:devzees_edutechai_client/presentation/pages/learning/widgets/subscription/subscription_plans_grid.dart';
import 'package:devzees_edutechai_client/presentation/widgets/gradient_text.dart';

class PricingSection extends ConsumerStatefulWidget {
  const PricingSection({super.key});

  @override
  ConsumerState<PricingSection> createState() => _PricingSectionState();
}

class _PricingSectionState extends ConsumerState<PricingSection> {
  String _billingCycle = 'annual';

  void _handlePlanSelected(String tierSlug) {
    final authState = ref.read(authProvider);
    final isAuthenticated = authState.isAuthenticated;

    if (tierSlug == 'free') {
      context.go(isAuthenticated ? '/learning' : '/auth');
      return;
    }

    final upgradeTarget = '/subscription?tier=$tierSlug&cycle=$_billingCycle';
    if (isAuthenticated) {
      context.go(upgradeTarget);
    } else {
      context.go('/auth?redirect=${Uri.encodeComponent(upgradeTarget)}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = Responsive.isMobile(context);

    final catalogAsync = ref.watch(pricingCatalogProvider);
    final catalog = catalogAsync.value ?? PricingCatalogModel.defaultCatalog;
    final publicTiers =
        ref.watch(publicTiersProvider).value ?? const <SubscriptionTierModel>[];
    final authState = ref.watch(authProvider);

    return Column(
      children: [
        // Section Header Badge
        const SectionBadgePill(
          label: 'TRANSPARENT TIERED PLANS',
          dotColor: AppColors.blueLight,
        ),
        const SizedBox(height: 18),
        GradientText(
          'Predictable Pricing. Exponential Growth.',
          style: (isMobile ? AppTextStyles.h3 : AppTextStyles.h2).copyWith(
            fontWeight: FontWeight.w900,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Text(
            'Start free with 10 sessions every month. Upgrade anytime as your study goals and research depth expand.',
            textAlign: TextAlign.center,
            style: AppTextStyles.body1.copyWith(
              color: const Color(0xFF94A3B8),
              fontSize: isMobile ? 15 : 17,
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: 32),

        // Shared Plan Cards Matching SubscriptionPage 1:1
        SubscriptionPlansGrid(
          catalog: catalog,
          publicTiers: publicTiers,
          billingCycle: _billingCycle,
          onBillingCycleChanged: (cycle) =>
              setState(() => _billingCycle = cycle),
          isMobile: isMobile,
          currentTier: authState.isAuthenticated
              ? authState.user?.subscription?.tier
              : null,
          isMarketingMode: true,
          belowToggleWidget: Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: const [
              _PricingTrustChip(text: '10 Free Sessions Monthly'),
              _PricingTrustChip(text: 'No Credit Card Required'),
              _PricingTrustChip(text: '1-Click Cancellation Anytime'),
            ],
          ),
          onSelectPlan: (tierSlug, _) => _handlePlanSelected(tierSlug),
        ),

        const SizedBox(height: 40),

        // Risk-Free Guarantee Strip
        Container(
          padding: EdgeInsets.all(isMobile ? 20 : 28),
          decoration: BoxDecoration(
            color: const Color(0xE0090A14),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 30,
              ),
            ],
          ),
          child: Wrap(
            spacing: 24,
            runSpacing: 16,
            alignment: WrapAlignment.spaceEvenly,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: const [
              _GuaranteeItem(
                icon: Icons.verified_user_rounded,
                color: AppColors.emerald,
                title: 'Zero Lock-In Exports',
                subtitle:
                    'Keep all exported PDF, HTML & Markdown notes forever.',
              ),
              _GuaranteeItem(
                icon: Icons.swap_horiz_rounded,
                color: AppColors.blueLight,
                title: 'Flexible Upgrades',
                subtitle: 'Switch plans or cancel auto-renewal with one click.',
              ),
              _GuaranteeItem(
                icon: Icons.history_edu_rounded,
                color: AppColors.purpleLight,
                title: 'Saved Progress',
                subtitle: 'Your sessions, streaks & XP stay safe even on Free.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PricingTrustChip extends StatelessWidget {
  final String text;
  const _PricingTrustChip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: Color(0xFF10B981),
            size: 13,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GuaranteeItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  const _GuaranteeItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withValues(alpha: 0.35)),
            ),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFFF1F5F9),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
