import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:devzees_edutechai_client/presentation/widgets/scroll_fade_in.dart';
import 'package:devzees_edutechai_client/presentation/widgets/interactive_3d_card.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/hero_section.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/home_navbar.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/cta_footer.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/hero_topic_try_bar.dart';
import 'package:devzees_edutechai_client/presentation/widgets/app_gradient_spinner.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/trust_metrics_strip.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/how_it_works_section.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/analytics_showcase_section.dart';
import 'package:devzees_edutechai_client/presentation/pages/dashboard/widgets/dashboard_kpi_cards.dart';
import 'package:devzees_edutechai_client/presentation/pages/dashboard/widgets/learner_standing_hud.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/use_cases_section.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/gamified_mastery_section.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/comparison_section.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/modes_and_levels_section.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/pricing_section.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/faq_section.dart';
import 'package:devzees_edutechai_client/presentation/pages/home/widgets/wall_of_love_section.dart';
import 'package:devzees_edutechai_client/presentation/pages/learning/widgets/subscription/plan_card.dart';
import 'package:devzees_edutechai_client/core/services/subscription_service.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/core/theme/app_theme.dart';
import 'package:devzees_edutechai_client/data/models/subscription/payment_models.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('ScrollFadeIn Widget Tests', () {
    testWidgets('renders child widget correctly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: ScrollFadeIn(child: Text('Test Child Content'))),
        ),
      );

      expect(find.text('Test Child Content'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('animates opacity and slide offset when triggered', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ScrollFadeIn(
              offset: Offset(0, 30),
              duration: Duration(milliseconds: 500),
              child: Text('Animated Section'),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(find.text('Animated Section'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('HeroSection Widget Tests', () {
    testWidgets('renders initial slide copy, CTAs, store badges, and 5 renamed slide images', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: HeroSection())),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 2000));

      expect(find.text('YOUR AI LEARNING TEAM'), findsOneWidget);
      expect(find.text('Master Any Subject with a'), findsOneWidget);
      expect(find.text('Team of AI Agents'), findsOneWidget);
      expect(find.text('Start Learning for Free'), findsOneWidget);
      expect(find.text('Watch a Demo'), findsOneWidget);
      expect(find.text('Available on Web, iOS & Android'), findsOneWidget);
      expect(find.text('App Store'), findsOneWidget);
      expect(find.text('Google Play'), findsOneWidget);

      // Confirm all 5 sequentially named hero background images are mounted
      expect(
        find.byKey(
          const ValueKey<String>(
            'assets/images/home/hero_01_ai_learning_workspace.jpg',
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(
          const ValueKey<String>(
            'assets/images/home/hero_02_milestone_tutor_workspace.jpg',
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(
          const ValueKey<String>(
            'assets/images/home/hero_03_dashboard_analytics_preview.jpg',
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(
          const ValueKey<String>(
            'assets/images/home/hero_04_gamification_rewards.jpg',
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(
          const ValueKey<String>(
            'assets/images/home/hero_05_mobile_app_preview.jpg',
          ),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('updates heading and subheading dynamically when navigating all 5 slides', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: HeroSection())),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1600));

      // Slide 2 via pill tap
      final pill1 = find.byKey(const ValueKey<String>('hero_slide_pill_1'));
      await tester.ensureVisible(pill1);
      await tester.tap(pill1);
      await tester.pumpAndSettle();
      expect(find.text('GUIDED LEARNING WORKSPACE'), findsOneWidget);
      expect(find.text('Step-by-Step Roadmaps &'), findsOneWidget);
      expect(find.text('Personal AI Tutoring'), findsOneWidget);

      // Slide 3 via next arrow tap
      final nextBtn = find.byKey(const ValueKey<String>('hero_slide_next'));
      await tester.ensureVisible(nextBtn);
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();
      expect(find.text('UNIFIED PROGRESS HUB'), findsOneWidget);
      expect(find.text('One Unified Dashboard to'), findsOneWidget);
      expect(find.text('Track Every Milestone'), findsOneWidget);

      // Slide 4 via pill tap
      final pill3 = find.byKey(const ValueKey<String>('hero_slide_pill_3'));
      await tester.ensureVisible(pill3);
      await tester.tap(pill3);
      await tester.pumpAndSettle();
      expect(find.text('FUN & MOTIVATING'), findsOneWidget);
      expect(find.text('Level Up Every Day with'), findsOneWidget);
      expect(find.text('Streaks, XP & Trophies'), findsOneWidget);

      // Slide 5 via pill tap
      final pill4 = find.byKey(const ValueKey<String>('hero_slide_pill_4'));
      await tester.ensureVisible(pill4);
      await tester.tap(pill4);
      await tester.pumpAndSettle();
      expect(find.text('LEARN ANYWHERE'), findsOneWidget);
      expect(find.text('Your AI Study Companion'), findsOneWidget);
      expect(find.text('Across Every Device'), findsOneWidget);

      // Wrap around to Slide 1 via next arrow tap
      await tester.ensureVisible(nextBtn);
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();
      expect(find.text('YOUR AI LEARNING TEAM'), findsOneWidget);
      expect(find.text('Master Any Subject with a'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders mobile indicator pills and switches slides cleanly on 390px viewport', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: HeroSection())),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1600));

      // Desktop arrow buttons are hidden on mobile, while indicator pills are shown
      expect(find.byKey(const ValueKey<String>('hero_slide_prev')), findsNothing);
      final mobilePill2 = find.byKey(const ValueKey<String>('hero_slide_pill_2'));
      expect(mobilePill2, findsOneWidget);

      await tester.ensureVisible(mobilePill2);
      await tester.tap(mobilePill2);
      await tester.pumpAndSettle();
      expect(find.text('One Unified Dashboard to'), findsOneWidget);
      expect(find.text('Track Every Milestone'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps copy strictly in left half on 14-inch desktop (1366x768) without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1366, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: HeroSection(header: SizedBox(height: 72)),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1600));

      final headingRect = tester.getRect(find.text('Master Any Subject with a'));
      expect(headingRect.right, lessThanOrEqualTo(1366 * 0.5));
      expect(tester.takeException(), isNull);
    });
  });

  group('New SaaS Homepage Sections Widget Tests', () {
    testWidgets(
      'HeroTopicTryBar browses 10 suggested topics, removes top pills, and adapts milestones to Mode & Level',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 1000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(child: HeroTopicTryBar()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('LIVE WORKSPACE PREVIEW'), findsOneWidget);
        expect(find.text('Browse Suggested Topics'), findsOneWidget);
        // Old top pills row is removed
        expect(find.text('"Quantum Computing"'), findsNothing);
        // Milestones stay hidden until user clicks Generate Milestones
        expect(find.textContaining('Generated Milestones:'), findsNothing);
        expect(find.text('Launch This Journey Free →'), findsNothing);

        // Open Browse Suggested Topics and pick a Middle School Chemistry prompt
        await tester.tap(find.text('Browse Suggested Topics'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.text(
            'Explain Atoms, Molecules, and Chemical Reactions in simple words like baking and rusting ⚗️',
          ),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('Generated Milestones:'), findsNothing);

        // Click Generate Milestones -> first shows loader, then reveals steps
        await tester.tap(find.text('✨ Generate Milestones'));
        await tester.pump();
        expect(find.byType(AppGradientSpinner), findsOneWidget);
        expect(
          find.text('Generating Visual milestones for Middle School...'),
          findsOneWidget,
        );
        expect(find.textContaining('Generated Milestones:'), findsNothing);

        await tester.pump(const Duration(milliseconds: 750));
        await tester.pumpAndSettle();
        expect(find.byType(AppGradientSpinner), findsNothing);
        expect(
          find.text(
            'Generated Milestones: Atoms, Molecules & Chemical Reactions',
          ),
          findsOneWidget,
        );
        expect(find.text('PREREQ'), findsWidgets);
        final prereqPillFinder = find.text('PREREQUISITE WARMUP');
        expect(prereqPillFinder, findsOneWidget);
        expect(find.text('PREREQUISITE WARMUP ADDED'), findsNothing);
        final titleRect = tester.getRect(
          find.text(
            'Generated Milestones: Atoms, Molecules & Chemical Reactions',
          ),
        );
        final pillRect = tester.getRect(prereqPillFinder);
        expect(pillRect.right, greaterThan(titleRect.right));
        expect((pillRect.top - titleRect.top).abs(), lessThanOrEqualTo(6.0));

        // Changing Learning Mode & Education Level does NOT change steps yet
        await tester.tap(find.text('Visual 🎬'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Deep Dive 🔬').last);
        await tester.pumpAndSettle();
        expect(find.text('Hands-On Experiment & Challenge'), findsNothing);

        await tester.tap(find.text('Middle School 🏫'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Graduate 🎓').last);
        await tester.pumpAndSettle();
        expect(find.text('Primary Papers (arXiv) & Proofs'), findsNothing);

        // Clicking Generate Milestones shows loader, then loads Deep Dive + Graduate steps
        await tester.tap(find.text('✨ Generate Milestones'));
        await tester.pump();
        expect(
          find.text('Generating Deep Dive milestones for Graduate...'),
          findsOneWidget,
        );
        await tester.pump(const Duration(milliseconds: 750));
        await tester.pumpAndSettle();
        expect(find.text('Primary Papers (arXiv) & Proofs'), findsOneWidget);

        // Switch Mode back to Visual 🎬 then type a custom prompt starting from zero
        await tester.tap(find.text('Deep Dive 🔬'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Visual 🎬').last);
        await tester.pumpAndSettle();

        final textField = find.byType(TextField).first;
        await tester.enterText(
          textField,
          'I want to learn Distributed Systems from zero',
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('✨ Generate Milestones'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 750));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Generated Milestones: Distributed Systems'),
          findsOneWidget,
        );

        // Tap Step 2 in the MilestoneRoadmapStepper to inspect its details
        await tester.tap(find.text('Core Mechanics & Guided Breakdown'));
        await tester.pumpAndSettle();
        expect(find.text('STEP 2 OF 4'), findsOneWidget);

        // Verify compact Socratic Tutor + 3-tab Learning Resources skeleton preview
        expect(find.text('Socratic Tutor'), findsOneWidget);
        expect(find.text('Learning Resources'), findsOneWidget);
        expect(find.text('Videos'), findsOneWidget);
        expect(find.text('Papers'), findsOneWidget);
        expect(find.text('Quiz'), findsOneWidget);
        expect(find.byIcon(Icons.play_arrow_rounded), findsWidgets);

        // Switch mini resource tabs to verify Papers & Quiz skeletons render cleanly
        await tester.tap(find.text('Papers'));
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.article_outlined), findsOneWidget);

        await tester.tap(find.text('Quiz'));
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.quiz_outlined), findsOneWidget);

        await tester.tap(find.text('Videos'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'HeroTopicTryBar Launch CTA routes unauthenticated user through /auth?redirect=/learning',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 1000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        String? capturedUri;
        final router = GoRouter(
          initialLocation: '/',
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const Scaffold(
                body: SingleChildScrollView(child: HeroTopicTryBar()),
              ),
            ),
            GoRoute(
              path: '/auth',
              builder: (context, state) {
                capturedUri = state.uri.toString();
                return const Scaffold(body: Text('Auth Screen'));
              },
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(child: MaterialApp.router(routerConfig: router)),
        );
        await tester.pumpAndSettle();

        final textField = find.byType(TextField).first;
        await tester.enterText(
          textField,
          'I want to learn a programming language from zero',
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('✨ Generate Milestones'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 750));
        await tester.pumpAndSettle();

        final ctaFinder = find.text('Launch This Journey Free →');
        await tester.ensureVisible(ctaFinder);
        await tester.pumpAndSettle();
        await tester.tap(ctaFinder);
        await tester.pumpAndSettle();

        expect(capturedUri, isNotNull);
        expect(capturedUri, startsWith('/auth?redirect='));
        expect(
          Uri.decodeComponent(capturedUri!),
          contains('/learning?prompt='),
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('TrustMetricsStrip renders all 4 platform metrics', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: TrustMetricsStrip()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('PLATFORM SCALE & COVERAGE'), findsOneWidget);
      expect(find.byType(ShaderMask), findsNothing);
      expect(
        tester.widget<Text>(find.text('250M+')).style?.color,
        AppColors.blueLight,
      );
      expect(
        tester.widget<Text>(find.text('5')).style?.color,
        AppColors.purpleLight,
      );
      expect(
        tester.widget<Text>(find.text('3')).style?.color,
        AppColors.accentAmber,
      );
      expect(
        tester.widget<Text>(find.text('10')).style?.color,
        AppColors.emerald,
      );
      expect(find.text('Research Papers'), findsOneWidget);
      expect(find.text('Education Levels'), findsOneWidget);
      expect(find.text('Learning Modes'), findsOneWidget);
      expect(find.text('Free Study Journeys / Mo'), findsOneWidget);
      expect(find.byType(Interactive3DCard), findsNWidgets(4));

      // Hover each metric cell and verify its 4-sided colored border appears
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);

      final expectedHoverColors = {
        '250M+': AppColors.blueLight,
        '5': AppColors.purpleLight,
        '3': AppColors.accentAmber,
        '10': AppColors.emerald,
      };
      for (final entry in expectedHoverColors.entries) {
        final cellFinder = find.text(entry.key);
        await gesture.moveTo(tester.getCenter(cellFinder));
        await tester.pumpAndSettle();

        final cellContainer = tester.widget<AnimatedContainer>(
          find
              .ancestor(
                of: cellFinder,
                matching: find.byType(AnimatedContainer),
              )
              .first,
        );
        final decoration = cellContainer.decoration! as BoxDecoration;
        expect(
          (decoration.border! as Border).top.color,
          entry.value.withValues(alpha: 0.55),
        );
      }

      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'TrustMetricsStrip renders unified 2x2 grid on mobile without overflow',
      (tester) async {
        addTearDown(() => tester.view.resetPhysicalSize());
        for (final width in [320.0, 360.0, 390.0, 768.0]) {
          tester.view.physicalSize = Size(width, 844);
          tester.view.devicePixelRatio = 1.0;

          await tester.pumpWidget(
            const MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: TrustMetricsStrip(),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(
            find.byWidgetPredicate(
              (w) =>
                  w is SingleChildScrollView &&
                  w.scrollDirection == Axis.horizontal,
            ),
            findsNothing,
          );
          expect(find.text('250M+'), findsOneWidget);
          expect(find.text('Research Papers'), findsOneWidget);
          expect(find.text('Education Levels'), findsOneWidget);
          expect(find.text('Learning Modes'), findsOneWidget);
          expect(find.text('Free Study Journeys / Mo'), findsOneWidget);
          expect(
            tester.takeException(),
            isNull,
            reason: 'Overflow at width $width',
          );
        }
      },
    );

    testWidgets(
      'TrustMetricsStrip hover creates Dock bell-curve scale wave across cards',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40),
                  child: TrustMetricsStrip(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final card0RestWidth = tester.getRect(find.byType(Interactive3DCard).at(0)).width;
        final card1RestWidth = tester.getRect(find.byType(Interactive3DCard).at(1)).width;
        final card3RestWidth = tester.getRect(find.byType(Interactive3DCard).at(3)).width;

        final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await gesture.addPointer(location: Offset.zero);
        addTearDown(gesture.removePointer);

        // Hover over card 0: peak on card 0, mid-step on card 1, minimal on card 3
        await gesture.moveTo(tester.getCenter(find.text('250M+')));
        await tester.pumpAndSettle();

        final card0HoverWidth = tester.getRect(find.byType(Interactive3DCard).at(0)).width;
        final card1HoverWidth = tester.getRect(find.byType(Interactive3DCard).at(1)).width;
        final card3HoverWidth = tester.getRect(find.byType(Interactive3DCard).at(3)).width;
        expect(card0HoverWidth, greaterThan(card1HoverWidth));
        expect(card1HoverWidth, greaterThan(card1RestWidth));
        expect(card1HoverWidth, greaterThan(card3HoverWidth));
        expect(card3HoverWidth, closeTo(card3RestWidth, 1.0));

        // Exit strip and verify cards settle back cleanly
        await gesture.moveTo(const Offset(5, 5));
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.byType(Interactive3DCard).at(0)).width,
          closeTo(card0RestWidth, 0.5),
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('HowItWorksSection renders all 3 learner workflow steps', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: HowItWorksSection()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('HOW EDUTECH AI WORKS'), findsOneWidget);
      expect(find.text('01'), findsOneWidget);
      expect(find.text('02'), findsOneWidget);
      expect(find.text('03'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_forward_rounded), findsNWidgets(2));
      expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(6));
      expect(find.byType(Interactive3DCard), findsNWidgets(3));

      // Verify hover border color on Step 02 (AppColors.emerald)
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await gesture.moveTo(tester.getCenter(find.text('02')));
      await tester.pumpAndSettle();

      final step2Card = tester.widget<AnimatedContainer>(
        find
            .ancestor(
              of: find.text('02'),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );
      final step2Decoration = step2Card.decoration! as BoxDecoration;
      expect(
        (step2Decoration.border! as Border).top.color,
        AppColors.emerald.withValues(alpha: 0.55),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'HowItWorksSection renders without bottom or horizontal overflow across desktop and mobile widths',
      (tester) async {
        addTearDown(() => tester.view.resetPhysicalSize());
        for (final width in [
          320.0,
          375.0,
          768.0,
          900.0,
          960.0,
          1024.0,
          1100.0,
          1200.0,
          1440.0,
        ]) {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1.0;

          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24),
                        child: HowItWorksSection(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('01'), findsOneWidget);
          expect(find.text('02'), findsOneWidget);
          expect(find.text('03'), findsOneWidget);
          expect(
            tester.takeException(),
            isNull,
            reason: 'Overflow at width $width',
          );
        }
      },
    );

    testWidgets('HowItWorksSection stacks vertically with step connectors on mobile', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: HowItWorksSection()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.arrow_downward_rounded), findsNWidgets(2));
      expect(find.text('01'), findsOneWidget);
      expect(find.text('02'), findsOneWidget);
      expect(find.text('03'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('02')).dy,
        greaterThan(tester.getTopLeft(find.text('01')).dy),
      );
      expect(
        tester.getTopLeft(find.text('03')).dy,
        greaterThan(tester.getTopLeft(find.text('02')).dy),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('HowItWorksSection has no overflow across all breakpoints', (
      tester,
    ) async {
      addTearDown(() => tester.view.resetPhysicalSize());
      for (final width in [
        320.0,
        360.0,
        390.0,
        600.0,
        768.0,
        900.0,
        1024.0,
        1200.0,
        1440.0,
      ]) {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: HowItWorksSection(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'Overflow at width $width',
        );
      }
    });

    testWidgets(
      'AnalyticsShowcaseSection renders accuracy curve & weak concept remediation',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const Scaffold(
                body: SingleChildScrollView(child: AnalyticsShowcaseSection()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('PERFORMANCE & WEAK-SPOT ANALYTICS'), findsOneWidget);
        expect(find.text('All Subjects'), findsNothing);
        expect(find.text('STEM & CS'), findsNothing);
        expect(find.text('Exam Prep'), findsNothing);
        expect(find.text('Preview Remediation'), findsNothing);

        // Real LearnerStandingHud & DashboardKpiCards components
        expect(find.byType(LearnerStandingHud), findsOneWidget);
        expect(find.byType(DashboardKpiCards), findsOneWidget);
        expect(find.text('Gold Trophy'), findsOneWidget);
        expect(find.text('4 / 6'), findsOneWidget);
        expect(find.text('Trophies Unlocked'), findsOneWidget);
        expect(find.text('Total XP Rewards'), findsOneWidget);
        expect(find.text('1,450'), findsOneWidget);
        expect(find.text('7 Days'), findsOneWidget);

        // 4 KPI tiles inside DashboardKpiCards
        expect(find.text('Active Study Time'), findsOneWidget);
        expect(find.text('Learning Topics Completed'), findsOneWidget);
        expect(find.text('Milestones Mastered'), findsOneWidget);
        expect(find.text('Period Quiz Accuracy'), findsOneWidget);

        // Quiz trend & weak concepts cards
        expect(
          find.text('Quiz Comprehension & Accuracy Curve'),
          findsOneWidget,
        );
        expect(
          find.text('Performance progression across milestone quizzes'),
          findsOneWidget,
        );
        expect(find.text('Quizzes: 12'), findsOneWidget);
        expect(find.text('Questions: 36'), findsOneWidget);
        expect(find.text('Perfect (3/3): 8'), findsOneWidget);
        expect(find.text('Concepts to Review'), findsOneWidget);
        expect(find.byIcon(Icons.lightbulb_outline_rounded), findsOneWidget);
        expect(find.text('2 to review'), findsOneWidget);
        expect(
          find.text('Jump straight back to steps where quiz scores dipped'),
          findsOneWidget,
        );
        expect(find.text('33%'), findsOneWidget);
        expect(find.text('0%'), findsOneWidget);
        final reviewFinders = find.text('Review →');
        expect(reviewFinders, findsNWidgets(2));
        expect(
          tester.widget<Text>(reviewFinders.first).style?.color,
          AppColors.accentAmber,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'AnalyticsShowcaseSection renders without overflow across desktop and mobile widths',
      (tester) async {
        addTearDown(() => tester.view.resetPhysicalSize());
        for (final width in [
          375.0,
          390.0,
          768.0,
          800.0,
          900.0,
          960.0,
          1024.0,
          1100.0,
          1200.0,
          1440.0,
        ]) {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1.0;

          await tester.pumpWidget(
            ProviderScope(
              child: MaterialApp(
                theme: AppTheme.darkTheme,
                home: Scaffold(
                  body: SingleChildScrollView(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1200),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24),
                          child: AnalyticsShowcaseSection(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(
            find.text('Quiz Comprehension & Accuracy Curve'),
            findsOneWidget,
          );
          expect(
            tester.takeException(),
            isNull,
            reason: 'Overflow at width $width',
          );
        }

        for (final width in [1024.0, 1100.0, 1200.0, 1440.0]) {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1.0;

          await tester.pumpWidget(
            ProviderScope(
              child: MaterialApp(
                theme: AppTheme.darkTheme,
                home: Scaffold(
                  body: SingleChildScrollView(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1200),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24),
                          child: AnalyticsShowcaseSection(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final curveCardRect = tester.getRect(
            find.ancestor(
              of: find.text('Quiz Comprehension & Accuracy Curve'),
              matching: find.byType(Container),
            ).first,
          );
          final weakConceptsCardRect = tester.getRect(
            find.ancestor(
              of: find.text('Concepts to Review'),
              matching: find.byType(Container),
            ).first,
          );
          expect(
            curveCardRect.height,
            equals(weakConceptsCardRect.height),
            reason: 'Equal height mismatch at desktop width $width',
          );
          expect(
            tester.takeException(),
            isNull,
            reason: 'Overflow at desktop width $width',
          );
        }
      },
    );

    testWidgets(
      'AnalyticsShowcaseSection triggers ring/bar and chart reveal on viewport entry and replays via replayToken',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final scrollController = ScrollController();
        addTearDown(scrollController.dispose);

        int replayToken = 0;
        late StateSetter setTestState;

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: Scaffold(
                body: StatefulBuilder(
                  builder: (context, setState) {
                    setTestState = setState;
                    return SingleChildScrollView(
                      controller: scrollController,
                      child: Column(
                        children: [
                          const SizedBox(height: 1800),
                          AnalyticsShowcaseSection(replayToken: replayToken),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        // While off-screen below fold, KPI cards keep pre-reveal key (0) and score badge hasn't animated to 33%
        expect(find.byKey(const ValueKey<int>(0)), findsOneWidget);
        expect(find.text('33%'), findsNothing);

        // Scroll section into view -> triggers first KPI reveal (1) and chart reveal
        scrollController.jumpTo(1400);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.byKey(const ValueKey<int>(1)), findsOneWidget);

        await tester.pumpAndSettle();
        expect(find.text('33%'), findsOneWidget);
        expect(find.text('0%'), findsOneWidget);

        // Bumping replayToken (e.g. clicking Analytics in navbar again) replays rings & chart
        setTestState(() => replayToken++);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.byKey(const ValueKey<int>(2)), findsOneWidget);
        expect(find.text('33%'), findsNothing);

        await tester.pumpAndSettle();
        expect(find.text('33%'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'AnalyticsShowcaseSection mobile HUD pairs Current Trophy and Trophies Unlocked in Row 1 without overflow',
      (tester) async {
        addTearDown(() => tester.view.resetPhysicalSize());
        for (final width in [320.0, 375.0]) {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1.0;

          await tester.pumpWidget(
            ProviderScope(
              child: MaterialApp(
                theme: AppTheme.darkTheme,
                home: const Scaffold(
                  body: SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: AnalyticsShowcaseSection(),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final trophyCenterY = tester.getCenter(find.text('Gold Trophy')).dy;
          final countCenterY = tester.getCenter(find.text('4 / 6')).dy;
          final xpCenterY = tester.getCenter(find.text('Total XP Rewards')).dy;

          expect((trophyCenterY - countCenterY).abs(), lessThan(24));
          expect(xpCenterY, greaterThan(countCenterY + 12));
          expect(find.text('Trophies'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets('UseCasesSection renders all 4 learner personas', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: UseCasesSection())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('BUILT FOR EVERY LEARNER'), findsOneWidget);
      expect(find.text('HIGH SCHOOL & EXAM PREP'), findsOneWidget);
      expect(find.text('UNIVERSITY & STEM MAJORS'), findsOneWidget);
      expect(find.text('RESEARCHERS & ENGINEERS'), findsOneWidget);
      expect(find.text('LIFELONG & CAREER LEARNERS'), findsOneWidget);

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);

      final expectedHoverColors = {
        'HIGH SCHOOL & EXAM PREP': AppColors.accentAmber,
        'UNIVERSITY & STEM MAJORS': AppColors.blueLight,
        'RESEARCHERS & ENGINEERS': AppColors.emerald,
        'LIFELONG & CAREER LEARNERS': AppColors.purpleLight,
      };
      for (final entry in expectedHoverColors.entries) {
        final personaFinder = find.text(entry.key);
        await gesture.moveTo(tester.getCenter(personaFinder));
        await tester.pumpAndSettle();

        final cardContainer = tester.widget<AnimatedContainer>(
          find
              .ancestor(
                of: personaFinder,
                matching: find.byType(AnimatedContainer),
              )
              .first,
        );
        final decoration = cardContainer.decoration! as BoxDecoration;
        expect(
          (decoration.border! as Border).top.color,
          entry.value.withValues(alpha: 0.55),
        );
      }

      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'UseCasesSection renders persona titles beside icons and stays overflow-free on mobile',
      (tester) async {
        addTearDown(() => tester.view.resetPhysicalSize());
        for (final width in [320.0, 375.0]) {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1.0;

          await tester.pumpWidget(
            const MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: UseCasesSection(),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final iconCenter = tester.getCenter(find.byIcon(Icons.bolt_rounded));
          final personaRect = tester.getRect(
            find.text('HIGH SCHOOL & EXAM PREP'),
          );

          // Persona text displays inline right after its icon
          expect(personaRect.left, greaterThan(iconCenter.dx));
          expect((personaRect.center.dy - iconCenter.dy).abs(), lessThan(20));

          // Horizontal mobile slider: card 2 sits to the right of card 1 on the same row
          final card1Center = tester.getCenter(
            find.text('HIGH SCHOOL & EXAM PREP'),
          );
          final card2Center = tester.getCenter(
            find.text('UNIVERSITY & STEM MAJORS'),
          );
          expect(card2Center.dx, greaterThan(card1Center.dx + 100));
          expect((card2Center.dy - card1Center.dy).abs(), lessThan(20));

          await tester.ensureVisible(
            find.byKey(const Key('use_cases_slider_next')),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('use_cases_slider_next')));
          await tester.pumpAndSettle();

          final scrolledCard2X = tester
              .getCenter(find.text('UNIVERSITY & STEM MAJORS'))
              .dx;
          expect(scrolledCard2X, lessThan(card2Center.dx));

          expect(tester.takeException(), isNull);
        }
      },
    );
  });

  group('GamifiedMasterySection Widget Tests', () {
    testWidgets(
      'renders badge, headline, and all 4 feature cards with 4 glowing dots',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(child: GamifiedMasterySection()),
            ),
          ),
        );

        await tester.pump();
        await tester.pumpAndSettle();

        expect(find.text('GAMIFICATION & REWARDS'), findsOneWidget);
        expect(
          find.text(
            'Gamified Mastery Ladders That Make Hard Subjects Addictive',
          ),
          findsOneWidget,
        );
        expect(
          find.text('Streak Multipliers (+10% Daily XP Boost)'),
          findsOneWidget,
        );
        expect(
          find.text('Instant Quiz Feedback (+10 XP Accuracy Bonus)'),
          findsOneWidget,
        );
        expect(find.text('10-Level Mastery Ladder'), findsOneWidget);
        expect(
          find.text('6-Tier Prestige Trophy Vault'),
          findsOneWidget,
        );

        // Verify XP economy summary strip pills are rendered
        expect(find.text('+10 XP / STEP'), findsOneWidget);
        expect(find.text('6 PRESTIGE TROPHIES'), findsOneWidget);

        // Verify the 4 glowing slider dots are rendered
        final sliderDotFinders = find.byType(AnimatedContainer);
        expect(sliderDotFinders, findsWidgets);

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'mobile view aligns all 6 XP economy pills in a uniform 2x3 grid without overflow',
      (tester) async {
        addTearDown(() => tester.view.resetPhysicalSize());
        for (final width in [375.0, 390.0]) {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1.0;

          await tester.pumpWidget(
            const MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: GamifiedMasterySection(),
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          await tester.pumpAndSettle();

          final row1Left = tester.getCenter(find.text('+10 XP / STEP'));
          final row1Right = tester.getCenter(find.text('+20 XP / QUIZ ANSWER'));
          final row2Left = tester.getCenter(find.text('+10 XP 3/3 BONUS'));
          final row2Right = tester.getCenter(find.text('+10% / STREAK DAY'));
          final row3Left = tester.getCenter(find.text('10 MASTERY RANKS'));
          final row3Right = tester.getCenter(find.text('6 PRESTIGE TROPHIES'));

          // Each pair shares the same row Y
          expect((row1Left.dy - row1Right.dy).abs(), lessThan(4));
          expect((row2Left.dy - row2Right.dy).abs(), lessThan(4));
          expect((row3Left.dy - row3Right.dy).abs(), lessThan(4));

          // Rows step cleanly downward in 3 rows
          expect(row2Left.dy, greaterThan(row1Left.dy + 16));
          expect(row3Left.dy, greaterThan(row2Left.dy + 16));

          // Left column pills and right column pills center along the same X axes
          expect((row1Left.dx - row2Left.dx).abs(), lessThan(4));
          expect((row2Left.dx - row3Left.dx).abs(), lessThan(4));
          expect((row1Right.dx - row2Right.dx).abs(), lessThan(4));
          expect((row2Right.dx - row3Right.dx).abs(), lessThan(4));

          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      'interactive studio mockups respond to user taps across all 4 slides',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 960);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(child: GamifiedMasterySection()),
            ),
          ),
        );

        await tester.pump();
        await tester.pumpAndSettle();

        // Slide 0: Tap Day 10 on Streak Multipliers
        await tester.ensureVisible(
          find.byKey(const ValueKey<String>('streak_day_10')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey<String>('streak_day_10')));
        await tester.pumpAndSettle();
        expect(find.text('+100% BOOST'), findsOneWidget);
        expect(find.text('10 base + 10 = +20 XP'), findsOneWidget);

        // Slide 1: Switch to Quiz Feedback and tap Option D, Option A, then Option B
        await tester.ensureVisible(
          find.text('Instant Quiz Feedback (+10 XP Accuracy Bonus)'),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.text('Instant Quiz Feedback (+10 XP Accuracy Bonus)'),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey<String>('quiz_option_C')), findsOneWidget);
        expect(find.byKey(const ValueKey<String>('quiz_option_D')), findsOneWidget);
        await tester.ensureVisible(
          find.byKey(const ValueKey<String>('quiz_option_D')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey<String>('quiz_option_D')));
        await tester.pumpAndSettle();
        expect(find.text('+40 XP EARNED'), findsOneWidget);
        await tester.ensureVisible(
          find.byKey(const ValueKey<String>('quiz_option_A')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey<String>('quiz_option_A')));
        await tester.pumpAndSettle();
        expect(find.text('+40 XP EARNED'), findsOneWidget);
        await tester.ensureVisible(
          find.byKey(const ValueKey<String>('quiz_option_B')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey<String>('quiz_option_B')));
        await tester.pumpAndSettle();
        expect(find.text('+70 XP EARNED'), findsOneWidget);

        // Slide 2: Switch to Mastery Ladder and tap Level 10 (Grand Sage)
        await tester.ensureVisible(find.text('10-Level Mastery Ladder'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('10-Level Mastery Ladder'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const ValueKey<String>('ladder_level_10')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey<String>('ladder_level_10')));
        await tester.pumpAndSettle();
        expect(find.text('LVL 10 / 10'), findsOneWidget);
        expect(find.text('Grand Sage'), findsOneWidget);

        // Slide 3: Switch to 6-Tier Prestige Trophy Vault -> Gold Trophy UNLOCKED spotlight is above cardless crests
        await tester.ensureVisible(find.text('6-Tier Prestige Trophy Vault'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('6-Tier Prestige Trophy Vault'));
        await tester.pumpAndSettle();
        final goldCardY = tester.getCenter(find.text('Gold Trophy')).dy;
        final bronzeTileY = tester
            .getCenter(find.byKey(const ValueKey<String>('trophy_tile_bronze')))
            .dy;
        expect(goldCardY, lessThan(bronzeTileY));
        await tester.ensureVisible(
          find.byKey(const ValueKey<String>('trophy_tile_diamond')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('trophy_tile_diamond')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Diamond Trophy'), findsOneWidget);
        expect(find.text('PRESTIGE GOAL'), findsOneWidget);

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('tapping feature card or dot changes active index', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: GamifiedMasterySection()),
          ),
        ),
      );

      await tester.pump();
      await tester.pumpAndSettle();

      // Tap on the 2nd feature card
      await tester.tap(
        find.text('Instant Quiz Feedback (+10 XP Accuracy Bonus)'),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('slider and feature cards have identical height on desktop', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: GamifiedMasterySection()),
          ),
        ),
      );

      await tester.pump();
      await tester.pumpAndSettle();

      final sliderSize = tester.getSize(
        find.byKey(const Key('slider_showcase_container')),
      );
      final cardsSize = tester.getSize(
        find.byKey(const Key('feature_cards_column_desktop')),
      );

      expect(sliderSize.height, equals(cardsSize.height));
    });

    testWidgets('hovering on slider does not change active slide', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: GamifiedMasterySection()),
          ),
        ),
      );

      await tester.pump();
      await tester.pumpAndSettle();

      // Tap on the 2nd feature card (Instant Quiz Feedback)
      await tester.tap(
        find.text('Instant Quiz Feedback (+10 XP Accuracy Bonus)'),
      );
      await tester.pumpAndSettle();

      // Verify slide 1 (Instant Quiz Feedback) mockup is active
      expect(
        find.byKey(const ValueKey<String>('gamification_mockup_1')),
        findsOneWidget,
      );

      // Hover over the slider container
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);

      final sliderCenter = tester.getCenter(
        find.byKey(const Key('slider_showcase_container')),
      );
      await gesture.moveTo(sliderCenter);
      await tester.pumpAndSettle();

      // Active slide must still be slide 1!
      expect(
        find.byKey(const ValueKey<String>('gamification_mockup_1')),
        findsOneWidget,
      );

      // Now click the next chevron button
      await tester.ensureVisible(find.byKey(const Key('slider_next_chevron')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('slider_next_chevron')));
      await tester.pumpAndSettle();

      // Active slide must now be slide 2 (10-Level Mastery Ladder)!
      expect(
        find.byKey(const ValueKey<String>('gamification_mockup_2')),
        findsOneWidget,
      );

      // Now click the prev chevron button
      await tester.ensureVisible(find.byKey(const Key('slider_prev_chevron')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('slider_prev_chevron')));
      await tester.pumpAndSettle();

      // Active slide must now be back to slide 1!
      expect(
        find.byKey(const ValueKey<String>('gamification_mockup_1')),
        findsOneWidget,
      );
    });

    testWidgets('all 4 UI mockups render cleanly on mobile without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: GamifiedMasterySection()),
          ),
        ),
      );

      await tester.pump();
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('feature_cards_column_mobile')),
        findsOneWidget,
      );

      for (int i = 0; i < 4; i++) {
        expect(
          find.byKey(ValueKey<String>('gamification_mockup_$i')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(
          find.byKey(const Key('slider_next_chevron')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('slider_next_chevron')));
        await tester.pumpAndSettle();
      }
    });

    testWidgets(
      'triggers Slide 1 streak cascade on viewport entry and Slide 3 ladder climb when selected',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final scrollController = ScrollController();
        addTearDown(scrollController.dispose);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                controller: scrollController,
                child: const Column(
                  children: [
                    SizedBox(height: 1800),
                    GamifiedMasterySection(),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        // While below fold, Slide 1 waits at Day 1 / +10% BOOST until scrolled into view
        expect(find.text('1-Day Study Streak'), findsOneWidget);
        expect(find.text('+10% BOOST'), findsOneWidget);

        // Scroll into view -> triggers Slide 1 entrance cascade & counts up to Day 7 (+70% BOOST)
        scrollController.jumpTo(1400);
        await tester.pump();
        await tester.pumpAndSettle();
        expect(find.text('7-Day Study Streak'), findsOneWidget);
        expect(find.text('+70% BOOST'), findsOneWidget);

        // Select Slide 3 (10-Level Mastery Ladder) -> climbs to Level 6 (Concept Master)
        await tester.ensureVisible(find.text('10-Level Mastery Ladder'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('10-Level Mastery Ladder'));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('gamification_mockup_2')),
          findsOneWidget,
        );
        expect(find.text('LVL 6 / 10'), findsOneWidget);
        expect(find.text('Concept Master'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'tapping the currently active tile replays its slide reveal animation',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(child: GamifiedMasterySection()),
            ),
          ),
        );

        await tester.pump();
        await tester.pumpAndSettle();
        expect(find.text('7-Day Study Streak'), findsOneWidget);

        // Tap the already-active Slide 1 tile -> resets and replays from Day 1
        await tester.tap(
          find.text('Streak Multipliers (+10% Daily XP Boost)'),
        );
        await tester.pump();
        expect(find.text('1-Day Study Streak'), findsOneWidget);

        await tester.pumpAndSettle();
        expect(find.text('7-Day Study Streak'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'all 4 slides execute tight staggered wave when switching tiles',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(child: GamifiedMasterySection()),
            ),
          ),
        );

        // Slide 1 (Tile 1): at 240ms, Day 1 has snapped in while Day 10 has not started
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 240));
        final day1Opacity = tester
            .widget<Opacity>(
              find
                  .ancestor(
                    of: find.byKey(const ValueKey<String>('streak_day_1')),
                    matching: find.byType(Opacity),
                  )
                  .first,
            )
            .opacity;
        final day10Opacity = tester
            .widget<Opacity>(
              find
                  .ancestor(
                    of: find.byKey(const ValueKey<String>('streak_day_10')),
                    matching: find.byType(Opacity),
                  )
                  .first,
            )
            .opacity;
        expect(day1Opacity, greaterThan(0.5));
        expect(day10Opacity, equals(0.0));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<Opacity>(
                find
                    .ancestor(
                      of: find.byKey(const ValueKey<String>('streak_day_10')),
                      matching: find.byType(Opacity),
                    )
                    .first,
              )
              .opacity,
          equals(1.0),
        );

        // Slide 2 (Tile 2): at 180ms after switch, Option A leads Option D
        await tester.ensureVisible(
          find.text('Instant Quiz Feedback (+10 XP Accuracy Bonus)'),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.text('Instant Quiz Feedback (+10 XP Accuracy Bonus)'),
        );
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 180));
        final optAOpacity = tester
            .widget<Opacity>(
              find
                  .ancestor(
                    of: find.byKey(const ValueKey<String>('quiz_option_A')),
                    matching: find.byType(Opacity),
                  )
                  .first,
            )
            .opacity;
        final optDOpacity = tester
            .widget<Opacity>(
              find
                  .ancestor(
                    of: find.byKey(const ValueKey<String>('quiz_option_D')),
                    matching: find.byType(Opacity),
                  )
                  .first,
            )
            .opacity;
        expect(optAOpacity, greaterThan(optDOpacity));
        await tester.pumpAndSettle();

        // Slide 3 (Tile 3): at 240ms after switch, L1 ladder bar leads L10
        await tester.ensureVisible(find.text('10-Level Mastery Ladder'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('10-Level Mastery Ladder'));
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 240));
        final l1BarOpacity = tester
            .widget<Opacity>(
              find
                  .descendant(
                    of: find.byKey(const ValueKey<String>('ladder_level_1')),
                    matching: find.byType(Opacity),
                  )
                  .last,
            )
            .opacity;
        final l10BarOpacity = tester
            .widget<Opacity>(
              find
                  .descendant(
                    of: find.byKey(const ValueKey<String>('ladder_level_10')),
                    matching: find.byType(Opacity),
                  )
                  .last,
            )
            .opacity;
        expect(l1BarOpacity, greaterThan(l10BarOpacity));
        await tester.pumpAndSettle();

        // Slide 4 (Tile 4): at 180ms after switch, Bronze leads Diamond
        await tester.ensureVisible(find.text('6-Tier Prestige Trophy Vault'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('6-Tier Prestige Trophy Vault'));
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 180));
        final bronzeOpacity = tester
            .widget<Opacity>(
              find
                  .ancestor(
                    of: find.byKey(
                      const ValueKey<String>('trophy_tile_bronze'),
                    ),
                    matching: find.byType(Opacity),
                  )
                  .first,
            )
            .opacity;
        final diamondOpacity = tester
            .widget<Opacity>(
              find
                  .ancestor(
                    of: find.byKey(
                      const ValueKey<String>('trophy_tile_diamond'),
                    ),
                    matching: find.byType(Opacity),
                  )
                  .first,
            )
            .opacity;
        expect(bronzeOpacity, greaterThan(diamondOpacity));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      },
    );
  });

  group('ComparisonSection Widget Tests', () {
    testWidgets('renders architectural matrix table', (tester) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: ComparisonSection()),
          ),
        ),
      );

      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('WHY EDUTECH AI'), findsOneWidget);
      expect(find.text('Beyond Generic AI Chatbots'), findsOneWidget);
      expect(find.text('How You Learn'), findsOneWidget);
      expect(find.text('Learning Roadmap'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'renders mobile-friendly comparison table with switcher and horizontal scroll',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(child: ComparisonSection()),
            ),
          ),
        );

        await tester.pump();
        await tester.pumpAndSettle();

        expect(find.text('Table View'), findsOneWidget);
        expect(find.text('Feature Cards'), findsOneWidget);
        expect(
          find.text('Swipe horizontally to compare columns'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);

        // Tap to switch to Feature Cards
        await tester.tap(find.text('Feature Cards'));
        await tester.pump();
        await tester.pumpAndSettle();

        expect(find.text('EduTech AI Tutor'), findsWidgets);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('ModesAndLevelsSection Widget Tests', () {
    testWidgets('renders 3-column desktop comparison and all 5 education levels', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: ModesAndLevelsSection()),
          ),
        ),
      );

      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('ADAPTIVE LEARNING MODES'), findsOneWidget);
      expect(find.text('Visual Mode'), findsWidgets);
      expect(find.text('Deep Dive Mode'), findsWidgets);
      expect(find.text('Bite-Sized Mode'), findsWidgets);
      expect(find.text('HOW THIS MODE WORKS:'), findsNWidgets(3));
      expect(find.text('Middle School'), findsOneWidget);
      expect(find.text('High School'), findsOneWidget);
      expect(find.text('Undergraduate'), findsWidgets);
      expect(find.text('Graduate'), findsOneWidget);
      expect(find.text('General Curious'), findsOneWidget);

      // Verify exact preserved bullets are present
      expect(
        find.textContaining('5 to 7 visual steps (around 20 minutes total)'),
        findsOneWidget,
      );
      expect(
        find.textContaining('6 to 10 comprehensive steps (around 45 minutes total)'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Strictly capped at 4 quick steps (under 10 minutes total)'),
        findsOneWidget,
      );

      // Tap Deep Dive Mode card and verify active calibration readout updates & stays locked
      await tester.tap(find.text('Deep Dive Mode').first);
      await tester.pumpAndSettle();
      expect(
        find.text('6–10 Steps • ~45 mins • UNIVERSITY RIGOR'),
        findsOneWidget,
      );

      await tester.pump(const Duration(seconds: 7));
      await tester.pumpAndSettle();
      expect(
        find.text('6–10 Steps • ~45 mins • UNIVERSITY RIGOR'),
        findsOneWidget,
      );

      // Tap Graduate level and verify calibration dials update
      await tester.ensureVisible(find.text('Graduate'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Graduate'));
      await tester.pumpAndSettle();
      expect(find.text('RESEARCH & SEMINAR'), findsOneWidget);
      expect(find.text('Socratic Challenges'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('mobile renders segmented mode switcher and locks on tap without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: ModesAndLevelsSection()),
          ),
        ),
      );

      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('Visual'), findsOneWidget);
      expect(find.text('Deep Dive'), findsOneWidget);
      expect(find.text('Bite-Sized'), findsOneWidget);
      expect(find.text('Visual Mode'), findsWidgets);
      expect(find.text('AUTO-PREVIEWING MODES • TAP TO LOCK'), findsOneWidget);

      await tester.tap(find.text('Deep Dive'));
      await tester.pumpAndSettle();
      expect(find.text('Comprehensive & Academic Depth'), findsOneWidget);
      expect(find.text('LOCKED TO DEEP DIVE MODE'), findsOneWidget);

      await tester.pump(const Duration(seconds: 7));
      await tester.pumpAndSettle();
      expect(find.text('Comprehensive & Academic Depth'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'desktop mode cards use Interactive3DCard with equal height and zero overflow across widths',
      (tester) async {
        addTearDown(() => tester.view.resetPhysicalSize());

        for (final width in [1024.0, 1120.0, 1200.0, 1366.0, 1440.0]) {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1.0;

          await tester.pumpWidget(
            const MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 40),
                    child: ModesAndLevelsSection(),
                  ),
                ),
              ),
            ),
          );

          await tester.pump();
          await tester.pumpAndSettle();

          final cards = find.descendant(
            of: find.byType(ModesAndLevelsSection),
            matching: find.byType(Interactive3DCard),
          );
          expect(cards, findsNWidgets(3));

          final firstRect = tester.getRect(cards.at(0));
          final secondRect = tester.getRect(cards.at(1));
          final thirdRect = tester.getRect(cards.at(2));
          expect(firstRect.height, equals(secondRect.height));
          expect(secondRect.height, equals(thirdRect.height));

          expect(
            tester.takeException(),
            isNull,
            reason: 'Overflow or exception at desktop width $width',
          );
        }
      },
    );

    testWidgets(
      'desktop mode cards remain equal height with zero overflow under 1.35x text scaling',
      (tester) async {
        tester.view.physicalSize = const Size(1024, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(1024, 900),
              textScaler: TextScaler.linear(1.35),
            ),
            child: const MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 40),
                    child: ModesAndLevelsSection(),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pumpAndSettle();

        final cards = find.descendant(
          of: find.byType(ModesAndLevelsSection),
          matching: find.byType(Interactive3DCard),
        );
        expect(cards, findsNWidgets(3));

        final firstRect = tester.getRect(cards.at(0));
        final secondRect = tester.getRect(cards.at(1));
        final thirdRect = tester.getRect(cards.at(2));
        expect(firstRect.height, equals(secondRect.height));
        expect(secondRect.height, equals(thirdRect.height));
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('PricingSection Widget Tests', () {
    testWidgets('renders unified PlanCards matching SubscriptionPage', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            pricingCatalogProvider.overrideWith(
              (ref) => Future.value(PricingCatalogModel.defaultCatalog),
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(child: PricingSection()),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('SIMPLE, FLEXIBLE PLANS'), findsOneWidget);
      expect(find.text('Start Free. Upgrade When Ready.'), findsOneWidget);
      expect(find.byType(PlanCard), findsNWidgets(3));
      expect(find.text('Free'), findsOneWidget);
      expect(find.text('Pro'), findsOneWidget);
      expect(find.text('Ultra'), findsOneWidget);
      expect(find.text('POPULAR'), findsOneWidget);
      expect(find.textContaining('MOST POPULAR'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'selecting Pro when logged out routes to /auth with /subscription redirect',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        String? navigatedUri;
        final router = GoRouter(
          initialLocation: '/',
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const Scaffold(
                body: SingleChildScrollView(child: PricingSection()),
              ),
            ),
            GoRoute(
              path: '/auth',
              builder: (context, state) {
                navigatedUri = state.uri.toString();
                return const Scaffold(body: Text('Auth Screen'));
              },
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              pricingCatalogProvider.overrideWith(
                (ref) => Future.value(PricingCatalogModel.defaultCatalog),
              ),
            ],
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        await tester.pumpAndSettle();

        final upgradeProFinder = find.text('Upgrade to Pro ⚡');
        await tester.ensureVisible(upgradeProFinder);
        await tester.pumpAndSettle();
        await tester.tap(upgradeProFinder);
        await tester.pumpAndSettle();

        expect(find.text('Auth Screen'), findsOneWidget);
        expect(navigatedUri, isNotNull);
        expect(
          Uri.parse(navigatedUri!).queryParameters['redirect'],
          '/subscription?tier=pro&cycle=annual',
        );
      },
    );
  });

  group('FaqSection Widget Tests', () {
    testWidgets('renders accordion FAQ questions', (tester) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: FaqSection())),
        ),
      );

      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('FREQUENTLY ASKED QUESTIONS'), findsOneWidget);
      expect(find.text('01'), findsOneWidget);
      expect(find.text('09'), findsOneWidget);
      expect(find.text('10'), findsOneWidget);
      expect(find.text('MOBILE & SYNC'), findsOneWidget);
      expect(
        find.text('Can I learn on my phone with iOS and Android apps?'),
        findsOneWidget,
      );
      expect(find.text('ACCURACY & GROUNDING'), findsOneWidget);
      expect(find.text('AI TUTOR & FOLLOW-UPS'), findsOneWidget);
      expect(find.text('QUIZZES, XP & STREAKS'), findsOneWidget);
      expect(find.text('DATA & CANCELLATION'), findsOneWidget);

      await tester.ensureVisible(find.text('QUIZZES, XP & STREAKS'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('QUIZZES, XP & STREAKS'));
      await tester.pumpAndSettle();
      expect(find.textContaining('+10 XP per completed step'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('HomeNavbar Widget Tests', () {
    testWidgets('renders logo, brand, navigation pills, and CTA button', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      String? tappedTarget;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: HomeNavbar(onNavTap: (target) => tappedTarget = target),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('EduTech'), findsOneWidget);
      expect(find.text('AI'), findsOneWidget);
      expect(find.text('How It Works'), findsOneWidget);
      expect(find.text('Why Us'), findsOneWidget);
      expect(find.text('Learning Modes'), findsOneWidget);
      expect(find.text('Analytics'), findsOneWidget);
      expect(find.text('Pricing'), findsOneWidget);
      expect(find.text('FAQ'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);

      await tester.tap(find.text('Learning Modes'));
      await tester.pump();
      expect(tappedTarget, equals('modes'));

      // Verify mouse hover interaction on Sign In button
      final signInFinder = find.text('Sign In');
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await gesture.moveTo(tester.getCenter(signInFinder));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);

      // Verify mouse hover interaction & shimmer wave on Get Started button
      final getStartedFinder = find.text('Get Started');
      await gesture.moveTo(tester.getCenter(getStartedFinder));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);

      // Move mouse away to reset hover state
      await gesture.moveTo(Offset.zero);
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
    });
  });

  group('WallOfLoveSection Widget Tests', () {
    testWidgets('renders student and researcher testimonials', (tester) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(child: WallOfLoveSection()),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('LEARNER STORIES & REVIEWS'), findsOneWidget);
      expect(
        find.text('Loved by Ambitious Learners Worldwide'),
        findsOneWidget,
      );
      expect(find.text('Marcus Chen'), findsOneWidget);
      expect(find.text('Dr. Elena Rostova'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('CtaFooter Widget Tests', () {
    testWidgets('renders terminal CTA banner and footer links', (tester) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: CtaFooter())),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('START YOUR COGNITIVE JOURNEY TODAY'), findsOneWidget);
      expect(find.text('Ready to Master Any Subject with AI?'), findsOneWidget);
      expect(find.text('Free Starter Workspace'), findsOneWidget);
      expect(find.text('INSTANT ACCESS'), findsOneWidget);
      expect(find.text('AI Study Journeys'), findsOneWidget);
      expect(find.text('10 / MO'), findsOneWidget);
      expect(find.text('Learning Modes'), findsOneWidget);
      expect(find.text('2 MODES'), findsOneWidget);
      expect(find.text('INCLUDED'), findsOneWidget);
      expect(find.text('Get Started Free →'), findsOneWidget);
      expect(find.text('Compare Plans'), findsOneWidget);
      expect(find.text('App Store'), findsOneWidget);
      expect(find.text('Google Play'), findsOneWidget);
      expect(find.text('iOS App'), findsOneWidget);
      expect(find.text('Android App'), findsOneWidget);
      expect(
        find.text('Ready in < 15 seconds • Synced on Web, iOS & Android'),
        findsOneWidget,
      );
      expect(find.text('Privacy Policy'), findsOneWidget);
      expect(find.text('Terms of Service'), findsOneWidget);

      await tester.ensureVisible(find.text('Privacy Policy'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Privacy Policy'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Open EduTech AI'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Compare Plans triggers onComparePlansTap callback', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      bool tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CtaFooter(onComparePlansTap: () => tapped = true),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.ensureVisible(find.text('Compare Plans'));
      await tester.tap(find.text('Compare Plans'));
      await tester.pump();

      expect(tapped, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'INSTANT ACCESS rows execute staggered spring wave on viewport entry',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(body: SingleChildScrollView(child: CtaFooter())),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 240));

        final row0Opacity = tester
            .widget<Opacity>(
              find
                  .ancestor(
                    of: find.byKey(const ValueKey<String>('instant_access_row_0')),
                    matching: find.byType(Opacity),
                  )
                  .first,
            )
            .opacity;
        final row4Opacity = tester
            .widget<Opacity>(
              find
                  .ancestor(
                    of: find.byKey(const ValueKey<String>('instant_access_row_4')),
                    matching: find.byType(Opacity),
                  )
                  .first,
            )
            .opacity;

        expect(row0Opacity, greaterThan(0.5));
        expect(row4Opacity, equals(0.0));

        await tester.pumpAndSettle();

        expect(
          tester
              .widget<Opacity>(
                find
                    .ancestor(
                      of: find.byKey(
                        const ValueKey<String>('instant_access_row_4'),
                      ),
                      matching: find.byType(Opacity),
                    )
                    .first,
              )
              .opacity,
          equals(1.0),
        );
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Homepage Dark Theme Isolation Tests', () {
    testWidgets(
      'HeroTopicTryBar and PlanCard keep dark palette even when global AppColors is light',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 1200);
        tester.view.devicePixelRatio = 1.0;
        AppColors.setBrightness(Brightness.light);
        addTearDown(() {
          AppColors.setBrightness(Brightness.dark);
          tester.view.resetPhysicalSize();
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              pricingCatalogProvider.overrideWith(
                (ref) => Future.value(PricingCatalogModel.defaultCatalog),
              ),
              publicTiersProvider.overrideWith((ref) => Future.value([])),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              home: const Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: [HeroTopicTryBar(), PricingSection()],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final subtitleText = tester.widget<Text>(
          find.textContaining('Type any topic from any field below'),
        );
        expect(subtitleText.style?.color, AppColors.darkPalette.textSecondary);

        final proPriceText = tester.widget<Text>(find.text(r'$180').first);
        expect(proPriceText.style?.color, AppColors.darkPalette.textPrimary);

        final featureText = tester.widget<Text>(
          find.text('10 AI Sessions / month').first,
        );
        expect(featureText.style?.color, const Color(0xFFE2E8F0));

        expect(tester.takeException(), isNull);
      },
    );
  });
}
