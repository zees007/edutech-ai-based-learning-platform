import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:devzees_edutechai_client/core/providers/active_session_provider.dart';
import 'package:devzees_edutechai_client/core/providers/permission_provider.dart';
import 'package:devzees_edutechai_client/core/services/permission_service.dart';
import 'package:devzees_edutechai_client/data/models/learning/milestone_step.dart';
import 'package:devzees_edutechai_client/data/models/learning/session_response.dart';
import 'package:devzees_edutechai_client/presentation/pages/learning/widgets/workspace/split_learning_workspace.dart';
import 'package:devzees_edutechai_client/presentation/widgets/step_pill.dart';

SessionResponse _buildSession({
  required String status,
  bool isPrerequisite = true,
  int stepsCompleted = 1,
  int currentStepIndex = 1,
}) {
  final steps = List.generate(5, (index) {
    return MilestoneStep(
      index: index,
      title: 'Step ${index + 1} Title',
      description: 'Description for step ${index + 1}',
      isPrerequisite: index == 1 ? isPrerequisite : false,
      prerequisite: index == 1 && isPrerequisite ? 'Foundations' : null,
      status: index == 1 ? status : (index < stepsCompleted ? 'complete' : 'pending'),
      tutorExplanation: 'Explanation for step ${index + 1}',
      socraticQuestions: const ['Why does this work?'],
    );
  });

  return SessionResponse(
    sessionId: 'sess-header-test',
    topic: 'Distributed Systems',
    learningMode: 'Deep Dive',
    studentLevel: 'University',
    createdAt: DateTime(2026, 1, 1),
    currentStepIndex: currentStepIndex,
    stepsCompleted: stepsCompleted,
    steps: steps,
  );
}

Widget _buildHarness({
  required SessionResponse session,
  required int currentStepIndex,
  required int maxUnlockedIndex,
  required ValueChanged<int> onStepChange,
  double sidebarWidth = 280,
}) {
  return ProviderScope(
    overrides: [
      permissionProvider.overrideWithValue(
        PermissionChecker([PrivilegeCodes.etAll]),
      ),
    ],
    child: MaterialApp(
      home: Scaffold(
        body: Row(
          children: [
            SizedBox(width: sidebarWidth),
            Expanded(
              child: SplitLearningWorkspace(
                session: session,
                activeState: ActiveSessionState(
                  session: session,
                  activeStepIndex: currentStepIndex,
                ),
                currentStepIndex: currentStepIndex,
                totalSteps: session.steps.length,
                maxUnlockedIndex: maxUnlockedIndex,
                isQuizGated: false,
                onStepChange: onStepChange,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

void _expectWithinHorizontalBounds(
  WidgetTester tester,
  Finder finder,
  Rect containerRect,
  String label,
) {
  expect(finder, findsOneWidget, reason: '$label should exist');
  final rect = tester.getRect(finder);
  expect(
    rect.left,
    greaterThanOrEqualTo(containerRect.left - 0.5),
    reason: '$label left (${rect.left}) must be >= container left (${containerRect.left})',
  );
  expect(
    rect.right,
    lessThanOrEqualTo(containerRect.right + 0.5),
    reason: '$label right (${rect.right}) must be <= container right (${containerRect.right})',
  );
}

void main() {
  group('Socratic chat header control console responsiveness', () {
    for (final viewport in [
      const Size(800, 900), // Tablet (261px left panel with 280px sidebar)
      const Size(900, 900), // Tablet (336px left panel with 280px sidebar)
      const Size(1024, 800), // Small desktop (404px left panel with 280px sidebar)
      const Size(1280, 800), // Small/medium desktop (545px left panel with 280px sidebar)
      const Size(1440, 900), // Large desktop (633px left panel with 280px sidebar)
    ]) {
      testWidgets(
        'reviewing step shows Prev, StepPill, Prereq, Next, and Zoom fully visible at ${viewport.width.toInt()}x${viewport.height.toInt()}',
        (tester) async {
          tester.view.physicalSize = viewport;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          int? changedStep;
          final session = _buildSession(
            status: 'complete',
            isPrerequisite: true,
            stepsCompleted: 3,
            currentStepIndex: 3,
          );

          await tester.pumpWidget(
            _buildHarness(
              session: session,
              currentStepIndex: 1,
              maxUnlockedIndex: 3,
              onStepChange: (i) => changedStep = i,
            ),
          );
          await tester.pump(const Duration(milliseconds: 500));

          final contentWidth = viewport.width - 280 - 9;
          final leftPanelWidth = (contentWidth * 0.55).clamp(
            250.0,
            contentWidth - 250.0,
          );
          final leftPanelBounds = Rect.fromLTWH(280, 0, leftPanelWidth, viewport.height);

          _expectWithinHorizontalBounds(tester, find.text('Socratic Tutor'), leftPanelBounds, 'Title');
          _expectWithinHorizontalBounds(tester, find.text('Online'), leftPanelBounds, 'Online badge');
          _expectWithinHorizontalBounds(tester, find.text('Prev'), leftPanelBounds, 'Prev button');
          _expectWithinHorizontalBounds(tester, find.byType(StepPill), leftPanelBounds, 'StepPill');
          _expectWithinHorizontalBounds(tester, find.text('Prereq'), leftPanelBounds, 'Prereq badge');
          _expectWithinHorizontalBounds(tester, find.text('Next'), leftPanelBounds, 'Next button');
          _expectWithinHorizontalBounds(
            tester,
            find.byIcon(Icons.open_in_full_rounded).first,
            leftPanelBounds,
            'Zoom icon',
          );

          await tester.tap(find.text('Prev'));
          expect(changedStep, 0);

          await tester.tap(find.text('Next'));
          expect(changedStep, 2);
        },
      );

      testWidgets(
        'active step shows Prev, StepPill, Prereq, Regen, and Zoom fully visible at ${viewport.width.toInt()}x${viewport.height.toInt()}',
        (tester) async {
          tester.view.physicalSize = viewport;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          final session = _buildSession(
            status: 'in_progress',
            isPrerequisite: true,
            stepsCompleted: 1,
            currentStepIndex: 1,
          );

          await tester.pumpWidget(
            _buildHarness(
              session: session,
              currentStepIndex: 1,
              maxUnlockedIndex: 1,
              onStepChange: (_) {},
            ),
          );
          await tester.pump(const Duration(milliseconds: 500));

          final contentWidth = viewport.width - 280 - 9;
          final leftPanelWidth = (contentWidth * 0.55).clamp(
            250.0,
            contentWidth - 250.0,
          );
          final leftPanelBounds = Rect.fromLTWH(280, 0, leftPanelWidth, viewport.height);

          _expectWithinHorizontalBounds(tester, find.text('Prev'), leftPanelBounds, 'Prev button');
          _expectWithinHorizontalBounds(tester, find.byType(StepPill), leftPanelBounds, 'StepPill');
          _expectWithinHorizontalBounds(tester, find.text('Prereq'), leftPanelBounds, 'Prereq badge');
          _expectWithinHorizontalBounds(tester, find.text('Regen'), leftPanelBounds, 'Regen button');
          _expectWithinHorizontalBounds(
            tester,
            find.byIcon(Icons.open_in_full_rounded).first,
            leftPanelBounds,
            'Zoom icon',
          );
        },
      );
    }
  });
}
