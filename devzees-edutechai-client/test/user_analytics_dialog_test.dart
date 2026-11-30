import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:devzees_edutechai_client/core/providers/dashboard_provider.dart';
import 'package:devzees_edutechai_client/data/models/admin/user_response.dart';
import 'package:devzees_edutechai_client/data/models/dashboard/dashboard_response.dart';
import 'package:devzees_edutechai_client/presentation/pages/admin/widgets/user_analytics_dialog.dart';
import 'package:devzees_edutechai_client/presentation/widgets/date_range_filter_dropdown.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  final testUser = AdminUserResponse(
    id: 'user-123',
    firstName: 'Ada',
    lastName: 'Lovelace',
    email: 'ada@example.com',
    createdAt: DateTime(2026, 1, 1),
  );

  const testDashboard = DashboardResponse(
    summary: DashboardSummary(
      totalSessions: 4,
      completedSessions: 3,
      completionRate: 75.0,
      totalStepsMastered: 12,
      totalStudyMinutes: 90,
      averageQuizScoreOverall: 80.0,
      totalXp: 500,
      currentLevel: 2,
      levelTitle: 'Scholar',
    ),
    quizMetrics: QuizMetrics(
      totalQuizzesTaken: 4,
      totalQuestionsEvaluated: 12,
      questionsCorrect: 10,
      conceptsNeedingReinforcement: [
        WeakConceptItem(
          sessionId: 'sess-1',
          topic: 'Calculus',
          stepIndex: 0,
          stepTitle: 'Derivatives',
          quizScore: 33.3,
          correctCount: 1,
        ),
      ],
    ),
    modeDistribution: ModeDistribution(
      visual: 2,
      deepDive: 1,
      biteSized: 1,
    ),
  );

  const testStanding = LearnerStanding(
    totalXp: 543,
    highestTrophyId: 'bronze',
    highestTrophyTitle: 'Bronze',
    nextTrophyId: 'silver',
    nextTrophyTitle: 'Silver',
    trophyProgressFraction: 0.5,
  );

  const adminStanding = LearnerStanding(
    totalXp: 98765,
    highestTrophyId: 'diamond',
    highestTrophyTitle: 'Diamond',
    nextTrophyId: null,
    nextTrophyTitle: 'Max',
    trophyProgressFraction: 1.0,
  );

  test('UserDashboardParams equality distinguishes custom start/end dates', () {
    final p1 = UserDashboardParams(
      userId: 'u1',
      timeRange: 'custom',
      startDate: DateTime(2026, 11, 1),
      endDate: DateTime(2026, 11, 10),
    );
    final p2 = UserDashboardParams(
      userId: 'u1',
      timeRange: 'custom',
      startDate: DateTime(2026, 11, 1),
      endDate: DateTime(2026, 11, 10),
    );
    final p3 = UserDashboardParams(
      userId: 'u1',
      timeRange: 'custom',
      startDate: DateTime(2026, 11, 2),
      endDate: DateTime(2026, 11, 10),
    );

    expect(p1, equals(p2));
    expect(p1.hashCode, equals(p2.hashCode));
    expect(p1, isNot(equals(p3)));
  });

  testWidgets(
    'UserAnalyticsDialog hides Review button and supports Custom date range selection',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final capturedParams = <UserDashboardParams>[];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            userDashboardFutureProvider.overrideWith((ref, params) async {
              capturedParams.add(params);
              return testDashboard;
            }),
            userStandingFutureProvider.overrideWith((ref, userId) async {
              return testStanding;
            }),
            learnerStandingProvider.overrideWith(
              () => _MockAdminStandingNotifier(adminStanding),
            ),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: UserAnalyticsDialog(user: testUser),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Default 30d load, Review button hidden in Admin dialog, inspected user's standing shown (not admin's)
      expect(tester.takeException(), isNull);
      expect(capturedParams.last.timeRange, '30d');
      expect(find.text('543'), findsOneWidget);
      expect(find.text('98,765'), findsNothing);
      expect(find.text('Concepts to Review'), findsOneWidget);
      expect(find.text('Review'), findsNothing);
      expect(find.byType(DateRangeFilterDropdown), findsOneWidget);
      expect(find.text('Last 30 Days'), findsOneWidget);

      // Open the unified date dropdown, then tap 'Custom Range...' to open date range picker
      await tester.tap(find.text('Last 30 Days'));
      await tester.pumpAndSettle();
      expect(find.text('Custom Range...'), findsOneWidget);

      await tester.tap(find.text('Custom Range...'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      expect(find.byType(DateRangePickerDialog), findsOneWidget);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(capturedParams.last.timeRange, 'custom');
      expect(capturedParams.last.startDate, isNotNull);
      expect(capturedParams.last.endDate, isNotNull);

      // Open dropdown again and test 'Reset to 30 Days'
      await tester.tap(find.byType(DateRangeFilterDropdown));
      await tester.pumpAndSettle();
      expect(find.text('Reset to 30 Days'), findsOneWidget);

      await tester.tap(find.text('Reset to 30 Days'));
      await tester.pumpAndSettle();

      final resetDropdown = tester.widget<DateRangeFilterDropdown>(
        find.byType(DateRangeFilterDropdown),
      );
      expect(resetDropdown.activeRange, '30d');
      expect(resetDropdown.customStart, isNull);
      expect(resetDropdown.customEnd, isNull);
      expect(find.text('Last 30 Days'), findsOneWidget);

      // Select 'Last 7 Days' and verify a new 7d request is issued
      await tester.tap(find.byType(DateRangeFilterDropdown));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Last 7 Days'));
      await tester.pumpAndSettle();

      expect(capturedParams.last.timeRange, '7d');
      expect(capturedParams.last.startDate, isNull);
      expect(capturedParams.last.endDate, isNull);
      expect(find.text('Admin Inspection'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'UserAnalyticsDialog mobile header aligns date filter, refresh, and close buttons without Admin Inspection pill',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            userDashboardFutureProvider.overrideWith((ref, params) async {
              return testDashboard;
            }),
            userStandingFutureProvider.overrideWith((ref, userId) async {
              return testStanding;
            }),
            learnerStandingProvider.overrideWith(
              () => _MockAdminStandingNotifier(adminStanding),
            ),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: UserAnalyticsDialog(user: testUser),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Admin Inspection'), findsNothing);

      final dropdownRect = tester.getRect(find.byType(DateRangeFilterDropdown));
      final refreshRect = tester.getRect(find.byIcon(Icons.refresh_rounded));
      final closeRect = tester.getRect(find.byIcon(Icons.close_rounded));

      // Date filter and refresh sit on the same horizontal row; close sits at top-right aligned with refresh
      expect((dropdownRect.center.dy - refreshRect.center.dy).abs(), lessThan(1.0));
      expect(dropdownRect.right, lessThan(refreshRect.left));
      expect(closeRect.top, lessThan(dropdownRect.top));
      expect((closeRect.center.dx - refreshRect.center.dx).abs(), lessThan(1.0));
    },
  );
}

class _MockAdminStandingNotifier extends LearnerStandingNotifier {
  final LearnerStanding _standing;
  _MockAdminStandingNotifier(this._standing);

  @override
  Future<LearnerStanding> build() async => _standing;
}
