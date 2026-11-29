import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/data/models/learning/milestone_step.dart';
import 'package:devzees_edutechai_client/data/models/learning/session_response.dart';
import 'package:devzees_edutechai_client/presentation/pages/learning/widgets/main_content/neural_inference_loader.dart';
import 'package:devzees_edutechai_client/presentation/pages/learning/widgets/workspace/milestone_roadmap_stepper.dart';
import 'package:devzees_edutechai_client/presentation/pages/learning/widgets/mobile/mobile_learning_top_bar.dart';
import 'package:devzees_edutechai_client/presentation/widgets/animated_tutor_icon.dart';
import 'package:devzees_edutechai_client/presentation/widgets/theme_toggle_button.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('Mobile Step Header Logic & UI tests', () {
    Widget buildHeaderHarness({
      required int stepIndex,
      required int totalSteps,
      required int maxUnlockedIndex,
      required String stepStatus,
      required int stepsCompleted,
      required ValueChanged<int> onStepChange,
      required VoidCallback onRegenerate,
      bool isRegenerating = false,
    }) {
      final bool isLastStep = totalSteps > 0 && stepIndex >= totalSteps - 1;
      final bool isSessionComplete = totalSteps > 0 && stepsCompleted >= totalSteps;
      final bool isCurrentStepComplete = stepStatus == 'complete' ||
          (isLastStep && isSessionComplete) ||
          (stepIndex < stepsCompleted);

      final bool canGoBack = stepIndex > 0;
      final bool canGoForward = stepIndex < totalSteps - 1 &&
          (isCurrentStepComplete || stepIndex < maxUnlockedIndex);

      return MaterialApp(
        home: Scaffold(
          body: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.topBarBackground,
            ),
            child: Row(
              children: [
                if (canGoBack) ...[
                  Tooltip(
                    message: 'Go back to Step $stepIndex',
                    child: GestureDetector(
                      key: const Key('btn_prev'),
                      onTap: () => onStepChange(stepIndex - 1),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                // Step pill
                Container(
                  key: const Key('step_pill'),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  child: Text('Step ${stepIndex + 1}/$totalSteps'),
                ),
                const SizedBox(width: 10),
                // Title
                const Expanded(
                  child: Text('Test Step Title'),
                ),
                // Trailing end
                if (!isCurrentStepComplete) ...[
                  const SizedBox(width: 8),
                  Tooltip(
                    message: 'Regenerate Step ${stepIndex + 1}',
                    child: GestureDetector(
                      key: const Key('btn_regen'),
                      onTap: isRegenerating ? null : onRegenerate,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          gradient: AppColors.royalBlueIndigoGradient,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(
                          Icons.refresh_rounded,
                          size: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ] else if (canGoForward) ...[
                  const SizedBox(width: 8),
                  Tooltip(
                    message: 'Go forward to Step ${stepIndex + 2}',
                    child: GestureDetector(
                      key: const Key('btn_next'),
                      onTap: () => onStepChange(stepIndex + 1),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.glassBase,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    testWidgets('Uncompleted step 0: shows regenerate icon with royalBlueIndigoGradient, no back, no forward', (tester) async {
      int stepChangeCall = -1;
      bool regenCalled = false;

      await tester.pumpWidget(
        buildHeaderHarness(
          stepIndex: 0,
          totalSteps: 3,
          maxUnlockedIndex: 0,
          stepStatus: 'in_progress',
          stepsCompleted: 0,
          onStepChange: (index) => stepChangeCall = index,
          onRegenerate: () => regenCalled = true,
        ),
      );

      expect(find.byKey(const Key('btn_prev')), findsNothing);
      expect(find.byKey(const Key('btn_next')), findsNothing);
      expect(find.byKey(const Key('btn_regen')), findsOneWidget);

      // Verify gradient decoration on regenerate button
      final container = tester.widget<Container>(
        find.descendant(
          of: find.byKey(const Key('btn_regen')),
          matching: find.byType(Container),
        ),
      );
      final boxDec = container.decoration as BoxDecoration;
      expect(boxDec.gradient, equals(AppColors.royalBlueIndigoGradient));

      // Tap regenerate
      await tester.tap(find.byKey(const Key('btn_regen')));
      expect(regenCalled, isTrue);
      expect(stepChangeCall, equals(-1));
    });

    testWidgets('Completed step 0: shows go forward icon at trailing end, no regen, no back', (tester) async {
      int stepChangeCall = -1;
      bool regenCalled = false;

      await tester.pumpWidget(
        buildHeaderHarness(
          stepIndex: 0,
          totalSteps: 3,
          maxUnlockedIndex: 1,
          stepStatus: 'complete',
          stepsCompleted: 1,
          onStepChange: (index) => stepChangeCall = index,
          onRegenerate: () => regenCalled = true,
        ),
      );

      expect(find.byKey(const Key('btn_prev')), findsNothing);
      expect(find.byKey(const Key('btn_regen')), findsNothing);
      expect(find.byKey(const Key('btn_next')), findsOneWidget);

      await tester.tap(find.byKey(const Key('btn_next')));
      expect(stepChangeCall, equals(1));
      expect(regenCalled, isFalse);
    });

    testWidgets('Reviewing step 1 of 3 (completed): shows both back and forward icons', (tester) async {
      int stepChangeCall = -1;

      await tester.pumpWidget(
        buildHeaderHarness(
          stepIndex: 1,
          totalSteps: 3,
          maxUnlockedIndex: 2,
          stepStatus: 'complete',
          stepsCompleted: 2,
          onStepChange: (index) => stepChangeCall = index,
          onRegenerate: () {},
        ),
      );

      expect(find.byKey(const Key('btn_prev')), findsOneWidget);
      expect(find.byKey(const Key('btn_next')), findsOneWidget);
      expect(find.byKey(const Key('btn_regen')), findsNothing);

      await tester.tap(find.byKey(const Key('btn_prev')));
      expect(stepChangeCall, equals(0));

      await tester.tap(find.byKey(const Key('btn_next')));
      expect(stepChangeCall, equals(2));
    });

    testWidgets('Final step (completed): shows back icon, neither forward nor regen', (tester) async {
      await tester.pumpWidget(
        buildHeaderHarness(
          stepIndex: 2,
          totalSteps: 3,
          maxUnlockedIndex: 2,
          stepStatus: 'complete',
          stepsCompleted: 3,
          onStepChange: (_) {},
          onRegenerate: () {},
        ),
      );

      expect(find.byKey(const Key('btn_prev')), findsOneWidget);
      expect(find.byKey(const Key('btn_next')), findsNothing);
      expect(find.byKey(const Key('btn_regen')), findsNothing);
    });

    testWidgets('NeuralInferenceLoader in mobile width renders AnimatedTutorIcon inside spinner', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: NeuralInferenceLoader(
              title: 'Synthesizing Step 2: CNNs',
              subtitle: 'Multi-Agents generating content...',
            ),
          ),
        ),
      );

      // Verify AnimatedTutorIcon is found in mobile view
      expect(find.byType(AnimatedTutorIcon), findsOneWidget);
      final tutorIcon = tester.widget<AnimatedTutorIcon>(find.byType(AnimatedTutorIcon));
      expect(tutorIcon.size, equals(34.0));
      expect(tutorIcon.showHalo, isFalse);
    });

    testWidgets('NeuralInferenceLoader renders Cancel Journey button and triggers onCancel', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      bool cancelled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NeuralInferenceLoader(
              title: 'Synthesizing Step 1: Python',
              subtitle: 'Agents working...',
              onCancel: () {
                cancelled = true;
              },
            ),
          ),
        ),
      );

      expect(find.text('Cancel'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      expect(cancelled, isTrue);
    });

    testWidgets('MilestoneRoadmapStepper in mobile width auto-scrolls to center active step cleanly without edge overlays', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final List<MilestoneStep> testSteps = List.generate(
        7,
        (i) => MilestoneStep(
          index: i,
          title: 'Step ${i + 1} Topic',
          description: 'Step ${i + 1} description',
          status: i < 3 ? 'complete' : 'in_progress',
        ),
      );

      // Pump with activeIndex = 0
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 360,
              child: MilestoneRoadmapStepper(
                steps: testSteps,
                activeIndex: 0,
                maxUnlockedIndex: 3,
                onStepTapped: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // No edge chevron overlay icons should exist
      expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
      expect(find.byIcon(Icons.chevron_left_rounded), findsNothing);

      // Now update activeIndex to 4 (Step 5)
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 360,
              child: MilestoneRoadmapStepper(
                steps: testSteps,
                activeIndex: 4,
                maxUnlockedIndex: 4,
                onStepTapped: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Still no edge chevrons
      expect(find.byIcon(Icons.chevron_left_rounded), findsNothing);
      expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);

      // Verify scroll offset moved past 200 to center Step 5
      final scrollable = tester.widget<SingleChildScrollView>(find.byType(SingleChildScrollView));
      expect(scrollable.controller!.offset, greaterThan(200.0));
    });

    testWidgets('MilestoneRoadmapStepper in light theme: reviewing step 0 shows REVIEWING, in-process step 1 shows high-contrast IN PROCESS pill', (tester) async {
      AppColors.setBrightness(Brightness.light); // Force Light Theme

      final testSteps = List.generate(
        3,
        (i) => MilestoneStep(
          index: i,
          title: 'Step ${i + 1} Title',
          description: 'Step ${i + 1} Desc',
          status: i == 0 ? 'complete' : (i == 1 ? 'in_progress' : 'pending'),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(),
          home: Scaffold(
            body: SizedBox(
              width: 500,
              child: MilestoneRoadmapStepper(
                steps: testSteps,
                activeIndex: 0, // Reviewing step 0
                maxUnlockedIndex: 1, // Step 1 is in progress
                onStepTapped: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Active completed step 0 displays REVIEWING
      expect(find.text('REVIEWING'), findsOneWidget);

      // In-process step 1 displays IN PROCESS
      expect(find.text('IN PROCESS'), findsOneWidget);

      // Verify the IN PROCESS text is rendered with visible AppColors.primaryViolet, NOT invisible white
      final inProcessTextWidget = tester.widget<Text>(find.text('IN PROCESS'));
      expect(inProcessTextWidget.style?.color, equals(AppColors.primaryViolet));
      expect(inProcessTextWidget.style?.color, isNot(equals(Colors.white)));
    });

    testWidgets('MobileLearningTopBar displays centered unified command hub capsule with step pill and XP', (tester) async {
      bool hubOpened = false;

      final session = SessionResponse(
        sessionId: 'test-session-1',
        topic: 'Machine Learning Basics',
        learningMode: 'interactive',
        studentLevel: 'intermediate',
        createdAt: DateTime.now(),
        steps: List.generate(
          5,
          (i) => MilestoneStep(
            index: i,
            title: 'Step ${i + 1}',
            description: 'Desc ${i + 1}',
            status: i == 0 ? 'complete' : 'pending',
          ),
        ),
        currentStepIndex: 1,
        xpEarned: 240,
        stepsCompleted: 1,
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              appBar: MobileLearningTopBar(
                session: session,
                activeStepIndex: 1,
                onOpenCommandHub: () => hubOpened = true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify app logo on left
      expect(find.text('EduTech'), findsOneWidget);
      expect(find.text('AI'), findsOneWidget);

      // Verify unified capsule in center displays Topic, StepPill (2/5) and XP (240)
      expect(find.text('Machine Learning Basics'), findsOneWidget);
      expect(find.text('2/5'), findsOneWidget);
      expect(find.text('240'), findsOneWidget);
      expect(find.byIcon(Icons.track_changes_rounded), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsOneWidget);

      // Tap unified capsule to open Command Hub
      await tester.tap(find.text('Machine Learning Basics'));
      expect(hubOpened, isTrue);
    });

    testWidgets('MobileLearningTopBar displays Growth & Mastery Analytics instead of EduTech AI logo when on dashboard', (tester) async {
      final router = GoRouter(
        initialLocation: '/learning/dashboard',
        routes: [
          GoRoute(
            path: '/learning/dashboard',
            builder: (context, state) => const Scaffold(
              appBar: MobileLearningTopBar(session: null),
              body: SizedBox.shrink(),
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Displays gradient title on mobile header
      expect(find.text('Growth & Mastery Analytics'), findsOneWidget);
      // EduTech AI logo is NOT displayed
      expect(find.text('EduTech'), findsNothing);
      expect(find.text('AI'), findsNothing);
      // Redundant Learning Dashboard text is NOT displayed
      expect(find.text('Learning Dashboard'), findsNothing);
      // Theme toggle is present
      expect(find.byType(ThemeToggleButton), findsOneWidget);
    });

    testWidgets('MobileLearningTopBar renders without RenderFlex overflow on narrow 320px and 180px widths', (tester) async {
      final session = SessionResponse(
        sessionId: 'test-session-narrow',
        topic: 'Distributed Consensus Algorithms and Paxos',
        learningMode: 'interactive',
        studentLevel: 'intermediate',
        createdAt: DateTime.now(),
        steps: List.generate(
          12,
          (i) => MilestoneStep(
            index: i,
            title: 'Step ${i + 1}',
            description: 'Desc ${i + 1}',
            status: i == 0 ? 'complete' : 'pending',
          ),
        ),
        currentStepIndex: 9,
        xpEarned: 12450,
        stepsCompleted: 9,
      );

      for (final size in [const Size(360, 800), const Size(320, 640), const Size(180, 640)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                appBar: MobileLearningTopBar(
                  session: session,
                  activeStepIndex: 9,
                  onOpenCommandHub: () {},
                ),
                body: const SizedBox.shrink(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(ThemeToggleButton), findsOneWidget);
      }
    });
  });
}

