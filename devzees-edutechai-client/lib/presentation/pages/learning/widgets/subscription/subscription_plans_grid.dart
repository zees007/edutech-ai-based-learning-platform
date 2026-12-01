import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/theme_palette.dart';
import '../../../../../data/models/admin/subscription_tier_model.dart';
import '../../../../../data/models/subscription/payment_models.dart';
import 'mobile_plan_deck.dart';
import 'plan_card.dart';

/// Shared Monthly/Annual billing toggle + Free / Pro / Ultra [PlanCard] deck.
///
/// Reused by both [SubscriptionPage] and homepage [PricingSection] so plan cards,
/// typography, badges, feature lists, and mobile swipe controls stay identical.
class SubscriptionPlansGrid extends StatelessWidget {
  final PricingCatalogModel catalog;
  final List<SubscriptionTierModel> publicTiers;
  final String billingCycle;
  final ValueChanged<String> onBillingCycleChanged;
  final bool isMobile;

  /// Active tier slug (e.g. `'free'`, `'pro'`, `'ultra'`) when viewing inside
  /// [SubscriptionPage], or `null` when browsing marketing pricing unauthenticated.
  final String? currentTier;

  /// When `true` (homepage marketing view), Free plan acts as a primary CTA
  /// (`'Start Free Now'`) unless [currentTier] explicitly matches.
  final bool isMarketingMode;

  /// Called when the user selects a plan (`'free'`, `'pro'`, or `'ultra'`).
  final void Function(String tierSlug, double rawPrice) onSelectPlan;

  /// Optional extra widget rendered directly beneath the billing toggle
  /// (e.g., risk-reversal trust chips on the homepage).
  final Widget? belowToggleWidget;

  /// Optional highlighted tier slug (`'free'`, `'pro'`, `'ultra'`) used as the
  /// initial mobile deck card index.
  final String? highlightedTier;

  const SubscriptionPlansGrid({
    super.key,
    required this.catalog,
    required this.publicTiers,
    required this.billingCycle,
    required this.onBillingCycleChanged,
    required this.isMobile,
    required this.onSelectPlan,
    this.currentTier,
    this.isMarketingMode = false,
    this.belowToggleWidget,
    this.highlightedTier,
  });

  static String _formatPrice(double raw) {
    return raw == raw.toInt()
        ? '\$${raw.toInt()}'
        : '\$${raw.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final isAnnual = billingCycle == 'annual';

    final proRawPrice = catalog.getPrice('pro', billingCycle);
    final ultraRawPrice = catalog.getPrice('ultra', billingCycle);

    final proPrice = _formatPrice(proRawPrice);
    final ultraPrice = _formatPrice(ultraRawPrice);

    final cardPadding = isMobile
        ? const EdgeInsets.symmetric(horizontal: 20, vertical: 22)
        : const EdgeInsets.all(28);

    final activeTier = currentTier?.toLowerCase();
    final bool isFreeCurrent = !isMarketingMode && activeTier == 'free';
    final bool isProCurrent = activeTier == 'pro';
    final bool isUltraCurrent = activeTier == 'ultra';

    final String freeButtonText;
    if (isMarketingMode) {
      freeButtonText = activeTier != null ? 'Open Workspace →' : 'Start Free Now';
    } else {
      freeButtonText = isFreeCurrent ? 'Current Plan' : 'Downgrade to Free';
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWideDesktop = constraints.maxWidth >= 1080;
        final double? cardWidth = isMobile
            ? double.infinity
            : (isWideDesktop ? null : 350.0);

        final cardFree = PlanCard(
          key: const ValueKey('plan_card_free'),
          title: 'Free',
          price: '\$0',
          billingCycle: isAnnual ? 'yr' : 'mo',
          description: 'Essential AI tutoring for curious learners starting out.',
          features: [
            '10 AI Sessions / month',
            SubscriptionTierModel.followUpLabelForSlug(
              publicTiers,
              'free',
              fallbackLimit: 1,
            ),
            '1 YouTube Video / step',
            'Bite-Sized & Visual Modes',
            'Milestone Quizzes & XP',
            'All 5 Education Levels',
            'Session History & Recovery',
          ],
          buttonText: freeButtonText,
          isCurrentPlan: isFreeCurrent,
          badgeText: 'STARTER',
          useSpacer: isWideDesktop,
          onButtonTap: isFreeCurrent ? null : () => onSelectPlan('free', 0.0),
          padding: cardPadding,
          width: cardWidth,
        );

        final cardPro = PlanCard(
          key: const ValueKey('plan_card_pro'),
          title: 'Pro',
          price: proPrice,
          billingCycle: isAnnual ? 'yr' : 'mo',
          description:
              'Full agent squad, deep dive modes, & Markdown + HTML export.',
          features: [
            'Unlimited AI Sessions',
            SubscriptionTierModel.followUpLabelForSlug(
              publicTiers,
              'pro',
              fallbackLimit: 5,
            ),
            '3 YouTube Videos / step',
            'Unlock Deep Dive Mode',
            'Read Academic Papers & PDFs',
            'Step Content Regeneration',
            'Markdown & Interactive HTML Export',
            '1.5x Daily Streak XP Multiplier',
          ],
          buttonText: isProCurrent ? 'Current Plan' : 'Upgrade to Pro ⚡',
          isCurrentPlan: isProCurrent,
          isFeatured: true,
          badgeText: isAnnual
              ? 'SAVE ${catalog.getAnnualSavingsPercent("pro")}% • MOST POPULAR'
              : 'MOST POPULAR',
          useSpacer: isWideDesktop,
          onButtonTap:
              isProCurrent ? null : () => onSelectPlan('pro', proRawPrice),
          padding: cardPadding,
          width: cardWidth,
        );

        final cardUltra = PlanCard(
          key: const ValueKey('plan_card_ultra'),
          title: 'Ultra',
          price: ultraPrice,
          billingCycle: isAnnual ? 'yr' : 'mo',
          description:
              'Unrestricted multi-agent squad, live research search, PDF export & 2x Streak XP.',
          features: [
            'Everything in Pro +',
            SubscriptionTierModel.followUpLabelForSlug(
              publicTiers,
              'ultra',
              fallbackLimit: null,
            ),
            '5 YouTube Videos / step',
            'Live Academic Paper Search',
            'Styled PDF (.pdf) Study Export',
            'Priority Multi-Agent Exec',
            '2x Daily Streak XP Multiplier',
          ],
          buttonText: isUltraCurrent ? 'Current Plan' : 'Select Ultra ✨',
          isCurrentPlan: isUltraCurrent,
          badgeText: isAnnual
              ? 'SAVE ${catalog.getAnnualSavingsPercent("ultra")}% • MAX POWER'
              : 'MAX POWER',
          useSpacer: isWideDesktop,
          onButtonTap: isUltraCurrent
              ? null
              : () => onSelectPlan('ultra', ultraRawPrice),
          padding: cardPadding,
          width: cardWidth,
        );

        final int mobileInitialIdx;
        final focusSlug = (highlightedTier ?? activeTier)?.toLowerCase();
        if (focusSlug == 'ultra') {
          mobileInitialIdx = 2;
        } else if (focusSlug == 'free') {
          mobileInitialIdx = 0;
        } else {
          mobileInitialIdx = 1; // Pro centered by default
        }

        return Column(
          children: [
            _buildBillingToggle(context, isAnnual: isAnnual),
            if (belowToggleWidget != null) ...[
              const SizedBox(height: 20),
              belowToggleWidget!,
            ],
            SizedBox(height: isMobile ? 28 : 36),
            if (isWideDesktop)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(child: cardFree),
                    const SizedBox(width: 24),
                    Expanded(child: cardPro),
                    const SizedBox(width: 24),
                    Expanded(child: cardUltra),
                  ],
                ),
              )
            else if (constraints.maxWidth >= 720)
              Wrap(
                spacing: 24,
                runSpacing: 24,
                alignment: WrapAlignment.center,
                children: [
                  SizedBox(
                    width: (constraints.maxWidth - 24) / 2,
                    child: cardFree,
                  ),
                  SizedBox(
                    width: (constraints.maxWidth - 24) / 2,
                    child: cardPro,
                  ),
                  SizedBox(width: constraints.maxWidth, child: cardUltra),
                ],
              )
            else
              MobilePlanDeck(
                cards: [cardFree, cardPro, cardUltra],
                planTitles: const ['Starter', 'Pro ⭐', 'Ultra ✨'],
                initialIndex: mobileInitialIdx,
                cardHeight: 650,
              ),
          ],
        );
      },
    );
  }

  Widget _buildBillingToggle(
    BuildContext context, {
    required bool isAnnual,
  }) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.isDarkMode
            ? AppColors.darkPalette.chipBackground
            : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: context.appColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: InkWell(
              borderRadius: BorderRadius.circular(26),
              onTap: () => onBillingCycleChanged('monthly'),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 12 : 20,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: !isAnnual ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Text(
                  isMobile ? 'Monthly' : 'Monthly Billing',
                  style: TextStyle(
                    color: !isAnnual
                        ? Colors.white
                        : context.appColors.textSecondary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: InkWell(
              borderRadius: BorderRadius.circular(26),
              onTap: () => onBillingCycleChanged('annual'),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 12 : 20,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isAnnual ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Row(
                  children: [
                    Text(
                      isMobile ? 'Annual' : 'Annual Billing',
                      style: TextStyle(
                        color: isAnnual
                            ? Colors.white
                            : context.appColors.textSecondary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentAmber,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        catalog.getGlobalAnnualDiscountBadge(),
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
