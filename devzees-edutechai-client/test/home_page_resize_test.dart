import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:devzees_edutechai_client/core/services/subscription_service.dart';
import 'package:devzees_edutechai_client/data/models/subscription/payment_models.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/home_page.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/analytics_showcase_section.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/cta_footer.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/gamified_mastery_section.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/pricing_section.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/use_cases_section.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/wall_of_love_section.dart';

void main() {
  testWidgets('reproduce resize error on HomePage with scrolling and multiple breakpoints', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: HomePage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Scroll through the full page to mount all sections
    for (double offset = 0; offset <= 6600; offset += 600) {
      final scrollable = find.byType(Scrollable).first;
      await tester.drag(scrollable, const Offset(0, -600));
      await tester.pump(const Duration(milliseconds: 100));

      // Resize at various scroll positions across desktop, tablet, and mobile breakpoints
      final widths = [1400.0, 1024.0, 768.0, 500.0, 375.0, 1200.0];
      for (final w in widths) {
        tester.view.physicalSize = Size(w, 850);
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    // Let any remaining animations and delayed reveals settle
    await tester.pump(const Duration(milliseconds: 300));
  });

  testWidgets('homepage sections align to Responsive breakpoints (320, 768, 1024, 1440) without overflow or clipping', (tester) async {
    addTearDown(() => tester.view.resetPhysicalSize());

    for (final width in [320.0, 375.0, 768.0, 1024.0, 1440.0]) {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            pricingCatalogProvider.overrideWith(
              (ref) => Future.value(PricingCatalogModel.defaultCatalog),
            ),
            publicTiersProvider.overrideWith((ref) => Future.value([])),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: const [
                    AnalyticsShowcaseSection(),
                    GamifiedMasterySection(),
                    UseCasesSection(),
                    WallOfLoveSection(),
                    PricingSection(),
                    CtaFooter(),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pumpAndSettle();

      // Verify Pro CTA button is completely inside MobilePlanDeck bounds on mobile
      if (width < 768) {
        final ctaFinder = find.text('Upgrade to Pro ⚡');
        expect(ctaFinder, findsOneWidget);
        final ctaRect = tester.getRect(ctaFinder);
        final pageViewRect = tester.getRect(find.byType(PageView));
        expect(
          ctaRect.bottom,
          lessThanOrEqualTo(pageViewRect.bottom),
          reason: 'Pro CTA clipped on mobile width $width',
        );
      }

      // Verify GamifiedMasterySection is stacked on Mobile/Tablet (< 1024) and side-by-side on Desktop (>= 1024)
      final sliderRect = tester.getRect(find.byKey(const Key('slider_showcase_container')));
      final cardsKey = width < 768
          ? const Key('feature_cards_column_mobile')
          : const Key('feature_cards_column_desktop');
      final cardsRect = tester.getRect(find.byKey(cardsKey));
      if (width < 1024) {
        expect(sliderRect.bottom, lessThanOrEqualTo(cardsRect.top));
      } else {
        expect(cardsRect.right, lessThan(sliderRect.left));
        expect(sliderRect.height, equals(cardsRect.height));
      }

      expect(tester.takeException(), isNull, reason: 'Exception at width $width');
    }
  });
}
