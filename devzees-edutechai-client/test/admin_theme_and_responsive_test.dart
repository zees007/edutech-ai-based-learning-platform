import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:devzees_edutechai_client/core/providers/admin_provider.dart';
import 'package:devzees_edutechai_client/core/providers/auth_provider.dart';
import 'package:devzees_edutechai_client/core/providers/feedback_provider.dart';
import 'package:devzees_edutechai_client/core/theme/app_colors.dart';
import 'package:devzees_edutechai_client/core/theme/app_theme.dart';
import 'package:devzees_edutechai_client/core/theme/theme_palette.dart';
import 'package:devzees_edutechai_client/presentation/pages/admin/widgets/admin_sidebar.dart';
import 'package:devzees_edutechai_client/data/models/admin/paginated_role_response.dart';
import 'package:devzees_edutechai_client/data/models/admin/paginated_user_response.dart';
import 'package:devzees_edutechai_client/data/models/admin/privilege_response.dart';
import 'package:devzees_edutechai_client/data/models/admin/role_response.dart';
import 'package:devzees_edutechai_client/data/models/admin/subscription_tier_model.dart';
import 'package:devzees_edutechai_client/data/models/admin/system_setting_model.dart';
import 'package:devzees_edutechai_client/data/models/admin/user_response.dart';
import 'package:devzees_edutechai_client/data/models/auth/user_current_profile_response.dart';
import 'package:devzees_edutechai_client/data/models/feedback/feedback_model.dart';
import 'package:devzees_edutechai_client/presentation/pages/admin/admin_page.dart';
import 'package:devzees_edutechai_client/presentation/pages/admin/widgets/admin_data_table.dart';
import 'package:devzees_edutechai_client/presentation/widgets/smooth_collapsible_sidebar.dart';

class _MockAuthNotifier extends AuthNotifier {
  @override
  AuthState build() => AuthState(
    status: AuthStatus.authenticated,
    user: UserCurrentProfileResponse(
      id: 'admin-1',
      firstName: 'Ada',
      lastName: 'Admin',
      email: 'ada@edutech.ai',
      createdAt: DateTime(2026, 1, 1),
      roles: const ['Admin'],
    ),
  );
}

class _MockUsersNotifier extends AdminUsersNotifier {
  final PaginatedUserResponse _data;
  _MockUsersNotifier(this._data);

  @override
  AdminUsersState build() => AdminUsersState(data: _data);

  @override
  Future<void> loadUsers({int? size}) async {}
}

class _MockRolesNotifier extends AdminRolesNotifier {
  final PaginatedRoleResponse _data;
  _MockRolesNotifier(this._data);

  @override
  AdminRolesState build() => AdminRolesState(data: _data);

  @override
  Future<void> loadRoles({int? size}) async {}
}

class _MockSettingsNotifier extends AdminSettingsNotifier {
  final List<SystemSettingModel> _items;
  _MockSettingsNotifier(this._items);

  @override
  AdminSettingsState build() => AdminSettingsState(
    items: _items,
    selectedSetting: _items.isNotEmpty ? _items.first : null,
  );

  @override
  Future<void> loadSettings() async {}
}

class _MockTiersNotifier extends AdminTiersNotifier {
  final List<SubscriptionTierModel> _tiers;
  _MockTiersNotifier(this._tiers);

  @override
  AdminTiersState build() => AdminTiersState(tiers: _tiers);

  @override
  Future<void> loadTiers({bool includeRetired = false}) async {}
}

class _MockFeedbackNotifier extends AdminFeedbackNotifier {
  final AdminFeedbackState _state;
  _MockFeedbackNotifier(this._state);

  @override
  AdminFeedbackState build() => _state;

  @override
  Future<void> loadFeedbacks({
    String? status,
    String? query,
    int? page,
    int? pageSize,
  }) async {}
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  final mockRole = RoleResponse(
    id: 'r1',
    name: 'Administrator',
    privileges: const [
      PrivilegeResponse(id: 1, name: 'Manage Users', code: 'ADMIN_USERS'),
    ],
    createdAt: DateTime(2026, 1, 1),
  );

  final mockUsers = PaginatedUserResponse(
    items: [
      AdminUserResponse(
        id: 'u1',
        firstName: 'Alice',
        lastName: 'Smith',
        email: 'alice@example.com',
        country: 'US',
        roles: [mockRole],
        createdAt: DateTime(2026, 1, 1),
      ),
    ],
    total: 1,
    page: 0,
    size: 25,
    totalPages: 1,
  );

  final mockRoles = PaginatedRoleResponse(
    items: [mockRole],
    total: 1,
    page: 0,
    size: 25,
    totalPages: 1,
  );

  final mockSettings = [
    SystemSettingModel(
      id: 1,
      code: 'PRIMARY_LLM_MODEL',
      value: 'gemini-2.5-flash',
      orderNumber: 1,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 2),
    ),
  ];

  const mockTiers = [
    SubscriptionTierModel(
      id: 't1',
      slug: 'pro',
      name: 'Pro Plan',
      roleId: 'r1',
      roleName: 'Administrator',
      priceMonthly: 19,
      priceAnnual: 180,
      monthlySessionLimit: 25,
      followUpLimitPerStep: 5,
      youtubeLimitPerStep: 3,
      streakMultiplier: 1.5,
      activeSubscribersCount: 12,
    ),
  ];

  final mockMetrics = AdminMetrics(
    totalUsers: 25,
    freeCount: 15,
    proCount: 7,
    ultraCount: 3,
    totalRoles: 4,
  );

  const mockFeedbackState = AdminFeedbackState(
    isLoading: false,
    items: [
      AdminFeedbackModel(
        id: 1,
        feedbackId: 'fb_1234567890',
        sessionId: 'sess_1',
        userId: 'u1',
        userName: 'Alice Smith',
        userEmail: 'alice@example.com',
        educationLevel: 'Undergraduate',
        country: 'US',
        rating: 5,
        quote: 'Very clear explanations!',
        topicTag: 'Linear Algebra',
        isPublicConsent: true,
        status: 'pending',
      ),
    ],
    total: 1,
    metrics: AdminFeedbackSummaryMetrics(
      totalCount: 1,
      pendingCount: 1,
      featuredCount: 0,
      archivedCount: 0,
      averageRating: 5.0,
    ),
  );

  Widget buildAdminApp(ThemeMode themeMode) {
    return ProviderScope(
      overrides: [
        authProvider.overrideWith(() => _MockAuthNotifier()),
        adminUsersProvider.overrideWith(() => _MockUsersNotifier(mockUsers)),
        adminRolesProvider.overrideWith(() => _MockRolesNotifier(mockRoles)),
        adminPrivilegesProvider.overrideWith(
          (ref) async => mockRole.privileges,
        ),
        adminSettingsProvider.overrideWith(
          () => _MockSettingsNotifier(mockSettings),
        ),
        adminTiersProvider.overrideWith(() => _MockTiersNotifier(mockTiers)),
        adminMetricsProvider.overrideWith((ref) async => mockMetrics),
        adminFeedbackProvider.overrideWith(
          () => _MockFeedbackNotifier(mockFeedbackState),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        home: const AdminPage(),
      ),
    );
  }

  const viewports = <String, Size>{
    'mobile': Size(375, 812),
    'tablet': Size(800, 1024),
    'desktop': Size(1280, 800),
    'largeDesktop': Size(1520, 900),
  };

  group('AdminPage Responsive & Theme Aesthetics Verification', () {
    for (final entry in viewports.entries) {
      for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
        testWidgets(
          'renders all admin sections without overflow on ${entry.key} (${themeMode.name})',
          (tester) async {
            tester.view.physicalSize = entry.value;
            tester.view.devicePixelRatio = 1.0;
            addTearDown(() {
              tester.view.resetPhysicalSize();
              tester.view.resetDevicePixelRatio();
            });

            await tester.pumpWidget(buildAdminApp(themeMode));
            await tester.pump(const Duration(milliseconds: 300));
            expect(tester.takeException(), isNull);

            // Verify tablet collapses sidebar to 80px while desktop expands to 260px
            if (entry.key == 'tablet') {
              final sidebarSize = tester.getSize(
                find.byType(SmoothCollapsibleSidebar),
              );
              expect(sidebarSize.width, equals(80.0));
            } else if (entry.key == 'desktop' || entry.key == 'largeDesktop') {
              final sidebarSize = tester.getSize(
                find.byType(SmoothCollapsibleSidebar),
              );
              expect(sidebarSize.width, equals(260.0));
              // Verify EduTech AI brand logo and active primary blue tab styling
              expect(
                find.descendant(
                  of: find.byType(AdminSidebar),
                  matching: find.text('EduTech'),
                ),
                findsOneWidget,
              );
              expect(
                find.descendant(
                  of: find.byType(AdminSidebar),
                  matching: find.text('AI'),
                ),
                findsOneWidget,
              );
              expect(find.text('ADMIN CONSOLE'), findsOneWidget);
              expect(find.text('EduTechAI Admin Console'), findsNothing);
              expect(
                find.text('User Directory & Role Assignment'),
                findsOneWidget,
              );

              final activeTile = tester.widget<AnimatedContainer>(
                find
                    .ancestor(
                      of: find.descendant(
                        of: find.byType(AdminSidebar),
                        matching: find.text('User Directory'),
                      ),
                      matching: find.byType(AnimatedContainer),
                    )
                    .first,
              );
              final activeDeco = activeTile.decoration! as BoxDecoration;
              expect(
                activeDeco.color,
                equals(AppColors.primary.withValues(alpha: 0.14)),
              );
            }

            // Verify AdminDataTable uses reactive surface color from AppThemeColors
            final expectedSurface = themeMode == ThemeMode.light
                ? AppThemeColors.light.surface
                : AppThemeColors.dark.surface.withValues(alpha: 0.88);
            final tableContainer = tester.widget<Container>(
              find
                  .descendant(
                    of: find.byType(AdminDataTable).first,
                    matching: find.byType(Container),
                  )
                  .first,
            );
            final tableDeco = tableContainer.decoration! as BoxDecoration;
            expect(tableDeco.color, equals(expectedSurface));

            // Switch through every section and verify zero overflows
            final sections = [
              ('Roles & Privileges', Icons.shield_outlined),
              ('Subscriptions', Icons.credit_card_outlined),
              ('System Settings', Icons.tune_outlined),
              ('Analytics', Icons.bar_chart_rounded),
              ('Feedbacks & Reviews', Icons.rate_review_outlined),
            ];

            for (final section in sections) {
              if (entry.key == 'mobile') {
                await tester.tap(find.byIcon(Icons.menu_rounded));
                await tester.pump();
                await tester.pump(const Duration(milliseconds: 350));
                await tester.tap(
                  find.descendant(
                    of: find.byType(AdminSidebar),
                    matching: find.text(section.$1),
                  ),
                );
                await tester.pump();
                await tester.pump(const Duration(milliseconds: 350));
              } else if (entry.key == 'tablet') {
                await tester.tap(
                  find
                      .descendant(
                        of: find.byType(AdminSidebar),
                        matching: find.byIcon(section.$2),
                      )
                      .first,
                );
                await tester.pump();
                await tester.pump(const Duration(milliseconds: 350));
              } else {
                await tester.tap(
                  find.descendant(
                    of: find.byType(AdminSidebar),
                    matching: find.text(section.$1),
                  ),
                );
                await tester.pump();
                await tester.pump(const Duration(milliseconds: 350));
              }
              expect(
                tester.takeException(),
                isNull,
                reason:
                    'Overflow or error in ${section.$1} on ${entry.key} (${themeMode.name})',
              );

              // Verify Upgrade/Change User Subscription Tier appears above table & toggle Subscription Tiers sub-tab
              if (section.$1 == 'Subscriptions') {
                final tierHeading = find.text(
                  'Upgrade / Change User Subscription Tier',
                );
                final subTable = find.byType(AdminDataTable).first;
                expect(tierHeading, findsOneWidget);
                expect(
                  tester.getTopLeft(tierHeading).dy,
                  lessThan(tester.getTopLeft(subTable).dy),
                );
                await tester.tap(find.text('Subscription Tiers (Plans)'));
                await tester.pump();
                await tester.pump(const Duration(milliseconds: 250));
                expect(tester.takeException(), isNull);
              }
            }
          },
        );
      }
    }

    testWidgets(
      'AdminDataTable renders page size selector (25, 50, 75, 1000) and direct page jump',
      (tester) async {
        int currentPage = 0;
        int currentSize = 25;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: StatefulBuilder(
                  builder: (context, setState) {
                    return AdminDataTable(
                      columns: const ['Name', 'Email'],
                      rows: const [
                        [Text('Alice'), Text('alice@example.com')],
                      ],
                      currentPage: currentPage,
                      totalPages: 6,
                      totalItems: 150,
                      pageSize: currentSize,
                      onPageChanged: (p) => setState(() => currentPage = p),
                      onPageSizeChanged: (s) => setState(() {
                        currentSize = s;
                        currentPage = 0;
                      }),
                    );
                  },
                ),
              ),
            ),
          ),
        );

        expect(find.text('Showing 1–1 of 150'), findsOneWidget);
        expect(find.text('25'), findsOneWidget);

        // Verify page size options 25, 50, 75, 1000 exist when opening dropdown
        await tester.tap(find.byType(DropdownButton<int>));
        await tester.pumpAndSettle();
        expect(find.text('50').last, findsOneWidget);
        expect(find.text('75').last, findsOneWidget);
        expect(find.text('1000').last, findsOneWidget);
        await tester.tap(find.text('50').last);
        await tester.pumpAndSettle();
        expect(currentSize, equals(50));

        // No numbered ellipsis/page pills should exist
        expect(find.text('...'), findsNothing);
        expect(find.text('of 6'), findsOneWidget);

        // Out-of-range page number shows error message and stays on page 0
        await tester.enterText(find.byType(TextField), '9');
        await tester.tap(find.text('Go'));
        await tester.pumpAndSettle();
        expect(find.text('Page must be between 1 and 6'), findsOneWidget);
        expect(currentPage, equals(0));

        // Direct page jump to valid page 4 -> clears error & currentPage becomes 3
        await tester.enterText(find.byType(TextField), '4');
        await tester.tap(find.text('Go'));
        await tester.pumpAndSettle();
        expect(find.text('Page must be between 1 and 6'), findsNothing);
        expect(currentPage, equals(3));
      },
    );
  });
}
