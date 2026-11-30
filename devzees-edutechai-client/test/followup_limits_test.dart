import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:devzees_edutechai_client/core/providers/active_session_provider.dart';
import 'package:devzees_edutechai_client/core/providers/auth_provider.dart';
import 'package:devzees_edutechai_client/core/providers/learning_provider.dart';
import 'package:devzees_edutechai_client/core/providers/permission_provider.dart';
import 'package:devzees_edutechai_client/core/providers/session_quota_provider.dart';
import 'package:devzees_edutechai_client/core/services/learning_service.dart';
import 'package:devzees_edutechai_client/core/services/learning_websocket_service.dart';
import 'package:devzees_edutechai_client/core/services/permission_service.dart';
import 'package:devzees_edutechai_client/core/services/subscription_service.dart';
import 'package:devzees_edutechai_client/data/models/admin/subscription_tier_model.dart';
import 'package:devzees_edutechai_client/data/models/auth/subscription_response.dart';
import 'package:devzees_edutechai_client/data/models/auth/user_current_profile_response.dart';
import 'package:devzees_edutechai_client/data/models/learning/milestone_step.dart';
import 'package:devzees_edutechai_client/data/models/learning/session_quota.dart';
import 'package:devzees_edutechai_client/data/models/learning/session_response.dart';
import 'package:devzees_edutechai_client/presentation/pages/learning/widgets/workspace/socratic_tutor_chat.dart';
import 'package:devzees_edutechai_client/presentation/pages/subscription/subscription_page.dart';

class _FakeLearningService extends LearningService {
  int fetchQuotaCalls = 0;
  final SessionQuota quotaToReturn;
  final SessionResponse? sessionToReturn;

  _FakeLearningService({
    required this.quotaToReturn,
    this.sessionToReturn,
  });

  @override
  Future<SessionQuota> fetchSessionQuota() async {
    fetchQuotaCalls++;
    return quotaToReturn;
  }

  @override
  Future<SessionResponse> fetchSessionById(String sessionId) async {
    return sessionToReturn!;
  }
}

class _FakeWebSocketService extends LearningWebSocketService {
  final StreamController<Map<String, dynamic>> _ctrl =
      StreamController<Map<String, dynamic>>.broadcast();
  final List<String> sentChats = [];
  bool _connected = false;

  @override
  Stream<Map<String, dynamic>> get events => _ctrl.stream;

  @override
  bool get isConnected => _connected;

  @override
  Future<void> connect(String sessionId) async {
    _connected = true;
  }

  @override
  void disconnect() {
    _connected = false;
  }

  @override
  void sendChat(String content) {
    sentChats.add(content);
  }

  void emitEvent(Map<String, dynamic> event) {
    _ctrl.add(event);
  }

  void close() {
    _ctrl.close();
  }
}

UserCurrentProfileResponse _makeUser({
  required String tier,
  String status = 'active',
  List<String> roles = const [],
  List<String> privilegeCodes = const [],
}) {
  return UserCurrentProfileResponse(
    id: 'user-1',
    firstName: 'Test',
    lastName: 'User',
    email: 'test@example.com',
    createdAt: DateTime(2026, 1, 1),
    roles: roles,
    privilegeCodes: privilegeCodes,
    subscription: SubscriptionResponse(
      id: 1,
      userId: 'user-1',
      tier: tier,
      status: status,
    ),
  );
}

void main() {
  group('PermissionChecker follow-up limit & tier-aware fallback', () {
    test('uses dynamic quota limit when loaded, overriding fallback', () {
      final proWithCustomQuota = PermissionChecker(
        const [],
        _makeUser(tier: 'pro', roles: const ['Pro']),
        12,
        true,
      );
      expect(proWithCustomQuota.followUpLimitPerStep, 12);
      expect(proWithCustomQuota.isFollowUpLimitReached(11), false);
      expect(proWithCustomQuota.isFollowUpLimitReached(12), true);

      final ultraLoaded = PermissionChecker(
        const [],
        _makeUser(tier: 'ultra', roles: const ['Ultra']),
        null,
        true,
      );
      expect(ultraLoaded.followUpLimitPerStep, isNull);
      expect(ultraLoaded.isFollowUpLimitReached(99), false);
    });

    test('uses tier-aware fallback before quota loads', () {
      final freeFallback = PermissionChecker(
        const [],
        _makeUser(tier: 'free', roles: const ['Free']),
      );
      expect(freeFallback.followUpLimitPerStep, 1);
      expect(freeFallback.isFollowUpLimitReached(0), false);
      expect(freeFallback.isFollowUpLimitReached(1), true);

      final proFallback = PermissionChecker(
        const [],
        _makeUser(tier: 'pro', roles: const ['Pro']),
      );
      expect(proFallback.followUpLimitPerStep, 5);
      expect(proFallback.isFollowUpLimitReached(4), false);
      expect(proFallback.isFollowUpLimitReached(5), true);

      final ultraFallback = PermissionChecker(
        const [],
        _makeUser(tier: 'ultra', roles: const ['Ultra']),
      );
      expect(ultraFallback.followUpLimitPerStep, isNull);
      expect(ultraFallback.isFollowUpLimitReached(50), false);

      final adminFallback = PermissionChecker(
        const [PrivilegeCodes.etAll],
        _makeUser(tier: 'free', roles: const ['Admin']),
      );
      expect(adminFallback.followUpLimitPerStep, isNull);
      expect(adminFallback.isFollowUpLimitReached(50), false);
    });
  });

  group('SessionQuotaNotifier lifecycle', () {
    test('automatically fetches quota when currentUserIdProvider is already set',
        () async {
      final fakeService = _FakeLearningService(
        quotaToReturn: const SessionQuota(
          tier: 'pro',
          isUnlimited: true,
          used: 2,
          followUpLimit: 5,
        ),
      );

      final container = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWithValue('user-1'),
          learningServiceProvider.overrideWithValue(fakeService),
        ],
      );
      addTearDown(container.dispose);

      // Initial read triggers build() -> microtask fetchQuota()
      container.read(sessionQuotaProvider);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(fakeService.fetchQuotaCalls, 1);
      expect(container.read(sessionQuotaProvider).quota?.followUpLimit, 5);
    });
  });

  group('ActiveSessionNotifier followUpCount sync & rollback', () {
    test('optimistically increments, syncs from final chunk, and rolls back on error',
        () async {
      final session = SessionResponse(
        sessionId: 'sess-1',
        topic: 'Quantum Mechanics',
        learningMode: 'bite_sized',
        studentLevel: 'general',
        createdAt: DateTime(2026, 1, 1),
        steps: const [
          MilestoneStep(
            index: 0,
            title: 'Wave-Particle Duality',
            description: 'Basics',
            status: 'in_progress',
            tutorExplanation: 'Light behaves as both wave and particle.',
            followUpCount: 1,
          ),
        ],
      );

      final fakeService = _FakeLearningService(
        quotaToReturn: const SessionQuota(
          tier: 'pro',
          isUnlimited: true,
          used: 0,
          followUpLimit: 5,
        ),
        sessionToReturn: session,
      );
      final fakeWs = _FakeWebSocketService();
      addTearDown(fakeWs.close);

      final container = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWithValue('user-1'),
          learningServiceProvider.overrideWithValue(fakeService),
          learningWebSocketServiceProvider.overrideWithValue(fakeWs),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(activeSessionProvider.notifier);
      await notifier.loadSession('sess-1');
      expect(
        container.read(activeSessionProvider).session!.steps[0].followUpCount,
        1,
      );

      // Optimistic increment
      notifier.sendFollowUpChat('Why?', stepIndex: 0);
      expect(fakeWs.sentChats, ['Why?']);
      expect(
        container.read(activeSessionProvider).session!.steps[0].followUpCount,
        2,
      );

      // Non-limit WS error rolls back optimistic increment
      fakeWs.emitEvent({'event_type': 'error', 'message': 'LLM timeout'});
      await Future<void>.delayed(Duration.zero);
      expect(
        container.read(activeSessionProvider).session!.steps[0].followUpCount,
        1,
      );

      // Next follow-up syncs authoritative server count on final chunk
      notifier.sendFollowUpChat('Explain again?', stepIndex: 0);
      expect(
        container.read(activeSessionProvider).session!.steps[0].followUpCount,
        2,
      );
      fakeWs.emitEvent({
        'event_type': 'explanation_chunk',
        'step_index': 0,
        'content': '',
        'is_final': true,
        'follow_up_count': 2,
      });
      await Future<void>.delayed(Duration.zero);
      expect(
        container.read(activeSessionProvider).session!.steps[0].followUpCount,
        2,
      );
    });
  });

  group('SubscriptionTierModel dynamic follow-up labels & UI', () {
    test('formats tier follow-up labels accurately', () {
      final tiers = [
        const SubscriptionTierModel(
          id: 't1',
          slug: 'free',
          name: 'Free',
          roleId: 'r1',
          followUpLimitPerStep: 2,
        ),
        const SubscriptionTierModel(
          id: 't2',
          slug: 'pro',
          name: 'Pro',
          roleId: 'r2',
          followUpLimitPerStep: 10,
        ),
        const SubscriptionTierModel(
          id: 't3',
          slug: 'ultra',
          name: 'Ultra',
          roleId: 'r3',
          followUpLimitPerStep: null,
        ),
      ];

      expect(
        SubscriptionTierModel.followUpLabelForSlug(tiers, 'free', fallbackLimit: 1),
        '2 Follow-Up Questions / step',
      );
      expect(
        SubscriptionTierModel.followUpLabelForSlug(tiers, 'pro', fallbackLimit: 5),
        '10 Follow-Up Questions / step',
      );
      expect(
        SubscriptionTierModel.followUpLabelForSlug(tiers, 'ultra', fallbackLimit: null),
        'Unlimited Follow-Up Chat',
      );
      expect(
        SubscriptionTierModel.followUpLabelForSlug(const [], 'free', fallbackLimit: 1),
        '1 Follow-Up Question / step',
      );
    });

    testWidgets('SubscriptionPage renders dynamic follow-up limits from publicTiersProvider',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            publicTiersProvider.overrideWith(
              (ref) async => const [
                SubscriptionTierModel(
                  id: 't1',
                  slug: 'free',
                  name: 'Free',
                  roleId: 'r1',
                  followUpLimitPerStep: 3,
                ),
                SubscriptionTierModel(
                  id: 't2',
                  slug: 'pro',
                  name: 'Pro',
                  roleId: 'r2',
                  followUpLimitPerStep: 12,
                ),
                SubscriptionTierModel(
                  id: 't3',
                  slug: 'ultra',
                  name: 'Ultra',
                  roleId: 'r3',
                  followUpLimitPerStep: null,
                ),
              ],
            ),
          ],
          child: const MaterialApp(home: SubscriptionPage()),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('3 Follow-Up Questions / step'), findsOneWidget);
      expect(find.text('12 Follow-Up Questions / step'), findsOneWidget);
      expect(find.text('Unlimited Follow-Up Chat'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('SocraticTutorChat gates input using authoritative followUpCount',
        (tester) async {
      final fakeWs = _FakeWebSocketService();
      addTearDown(fakeWs.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learningWebSocketServiceProvider.overrideWithValue(fakeWs),
            permissionProvider.overrideWithValue(
              PermissionChecker(
                const [],
                _makeUser(tier: 'pro', roles: const ['Pro']),
                5,
                true,
              ),
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: SocraticTutorChat(
                stepIndex: 0,
                stepTitle: 'Test Step',
                tutorExplanation: 'Here is the explanation.',
                followUpCount: 5,
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(
        find.text('Follow-up limit (5) reached. Upgrade for more.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
