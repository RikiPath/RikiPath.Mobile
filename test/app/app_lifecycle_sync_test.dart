import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rikipath_mobile/app/app.dart';
import 'package:rikipath_mobile/app/router/app_router.dart';
import 'package:rikipath_mobile/core/errors/api_error_mapper.dart';
import 'package:rikipath_mobile/core/localization/locale_controller.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/core/storage/session_reset_service.dart';
import 'package:rikipath_mobile/features/notifications/application/push_notification_service.dart';
import 'package:rikipath_mobile/features/auth/application/auth_session_controller.dart';
import 'package:rikipath_mobile/features/auth/domain/backend_user_role.dart';
import 'package:rikipath_mobile/features/home/application/learning_moments_controller.dart';
import 'package:rikipath_mobile/features/home/application/sidebar_counters_controller.dart';
import 'package:rikipath_mobile/features/home/data/learning_moments_repository.dart';
import 'package:rikipath_mobile/features/home/data/sidebar_counters_repository.dart';
import 'package:rikipath_mobile/features/home/domain/learning_moment.dart';
import 'package:rikipath_mobile/features/home/domain/sidebar_counters.dart';
import 'package:rikipath_mobile/features/learning/application/learning_path_controller.dart';
import 'package:rikipath_mobile/features/learning/application/standard_roadmap_controller.dart';
import 'package:rikipath_mobile/features/learning/domain/learning_path_repository.dart';
import 'package:rikipath_mobile/features/learning/domain/recommended_learning_path.dart';
import 'package:rikipath_mobile/features/learning/domain/standard_roadmap.dart';
import 'package:rikipath_mobile/features/learning/domain/standard_roadmap_repository.dart';
import 'package:rikipath_mobile/features/practice/application/daily_review_controller.dart';
import 'package:rikipath_mobile/features/practice/application/srs_v2_controller.dart';
import 'package:rikipath_mobile/features/practice/domain/daily_review_repository.dart';
import 'package:rikipath_mobile/features/practice/domain/srs_v2.dart';
import 'package:rikipath_mobile/features/profile/application/user_profile_controller.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile_repository.dart';
import 'package:rikipath_mobile/features/subscriptions/application/subscription_controller.dart';
import 'package:rikipath_mobile/features/subscriptions/data/subscription_repository.dart';
import 'package:rikipath_mobile/features/subscriptions/domain/subscription_models.dart';

import '../support/test_auth_session.dart';

void main() {
  test(
    'SessionResetService recognizes lesson resume and purchase prefixes as user-scoped',
    () {
      expect(
        SessionResetService.isUserScopedKey('lesson_resume_42_501'),
        isTrue,
      );
      expect(
        SessionResetService.isUserScopedKey('pending_study_purchase_42'),
        isTrue,
      );
      expect(
        SessionResetService.isUserScopedKey('preferred_language_code'),
        isFalse,
      );
    },
  );

  test(
    'srsV2ControllerProvider reloads isolated data when authenticated user changes',
    () async {
      final session = createTestAuthSession(userId: 42);
      final srsRepo = _CountingSrsRepository();
      final container = ProviderContainer(
        overrides: [
          authSessionControllerProvider.overrideWith((_) => session),
          dailyReviewRepositoryProvider.overrideWithValue(srsRepo),
        ],
      );
      addTearDown(() {
        session.dispose();
        container.dispose();
      });

      final firstState = await container.read(srsV2ControllerProvider.future);
      expect(firstState.summary.dueTodayCount, 1);
      expect(srsRepo.summaryCalls, 1);

      session.markAuthenticated(userId: 99, role: BackendUserRole.learner);
      await container.pump();
      final secondState = await container.read(srsV2ControllerProvider.future);
      expect(secondState.summary.dueTodayCount, 2);
      expect(srsRepo.summaryCalls, 2);
    },
  );

  testWidgets(
    'RikiPathApp refreshes cross-device roadmap and access state on AppLifecycleState.resumed',
    (tester) async {
      final session = createTestAuthSession(userId: 42);
      final roadmapRepo = _CountingRoadmapRepository();
      final subRepo = _CountingSubRepository();
      final srsRepo = _CountingSrsRepository();
      final profileRepo = _StubProfileRepo();
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => Consumer(
              builder: (context, ref, _) {
                final roadmap = ref.watch(standardRoadmapProvider);
                final access = ref.watch(studyAccessProvider);
                return Scaffold(
                  body: Text(
                    'r=${roadmap.value?.completedLessons ?? -1},p=${access.value?.planName ?? ''}',
                  ),
                );
              },
            ),
          ),
        ],
      );
      addTearDown(() {
        session.dispose();
        router.dispose();
      });

      final fakeClient = ApiClient(Dio(), const ApiErrorMapper());
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            apiClientProvider.overrideWithValue(fakeClient),
            pushNotificationServiceProvider.overrideWithValue(
              PushNotificationService(apiClient: fakeClient),
            ),
            localeControllerProvider.overrideWith(_ViLocaleController.new),
            authSessionControllerProvider.overrideWith((_) => session),
            appRouterProvider.overrideWithValue(router),
            standardRoadmapRepositoryProvider.overrideWithValue(roadmapRepo),
            subscriptionRepositoryProvider.overrideWithValue(subRepo),
            dailyReviewRepositoryProvider.overrideWithValue(srsRepo),
            userProfileRepositoryProvider.overrideWithValue(profileRepo),
            learningPathRepositoryProvider.overrideWithValue(_StubPathRepo()),
            sidebarCountersRepositoryProvider.overrideWithValue(
              _StubSidebarRepo(),
            ),
            learningMomentsRepositoryProvider.overrideWithValue(
              _StubMomentsRepo(),
            ),
          ],
          child: const RikiPathApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(roadmapRepo.calls, 1);
      expect(subRepo.accessCalls, 1);
      expect(find.text('r=1,p=Gói Tự học'), findsOneWidget);

      roadmapRepo.completedLessons = 2;
      subRepo.planName = 'Gói Toàn diện';
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(roadmapRepo.calls, 2);
      expect(subRepo.accessCalls, 2);
      expect(find.text('r=2,p=Gói Toàn diện'), findsOneWidget);
    },
  );
}

class _ViLocaleController extends LocaleController {
  @override
  Locale build() => const Locale('vi');
}

class _CountingRoadmapRepository implements StandardRoadmapRepository {
  int calls = 0;
  int completedLessons = 1;

  @override
  Future<StandardRoadmap> load() async {
    calls++;
    return StandardRoadmap(
      currentStudyLevelId: 1,
      currentStudyLevelName: 'N5',
      targetJlptLevelId: 2,
      targetJlptLevelName: 'N4',
      learningMode: LearningMode.standard,
      totalLessons: 3,
      completedLessons: completedLessons,
      nextLessonId: 102,
      lessons: const <StandardRoadmapLesson>[],
    );
  }
}

class _CountingSubRepository implements SubscriptionRepository {
  int accessCalls = 0;
  String planName = 'Gói Tự học';

  @override
  Future<String> checkPurchaseStatus(int purchaseId) async => 'Paid';

  @override
  Future<StudyAccessStatus> fetchMyAccess() async {
    accessCalls++;
    return StudyAccessStatus(
      active: true,
      planName: planName,
      speaking: true,
      writing: true,
      aiGradingUsesRemaining: 5,
      speakingUsesRemaining: 5,
      writingUsesRemaining: 5,
      learningPathUsesRemaining: 5,
      purchases: const <PurchasedSubscriptionRecord>[],
    );
  }

  @override
  Future<List<SubscriptionPlanOffer>> fetchPlans() async =>
      const <SubscriptionPlanOffer>[];

  @override
  Future<SubscriptionCheckoutResult> purchasePlan(int planId) async =>
      const SubscriptionCheckoutResult(purchaseId: 1, checkoutUrl: '');
}

class _CountingSrsRepository extends Fake
    implements DailyReviewRepository, SrsV2Repository {
  int summaryCalls = 0;

  @override
  Future<SrsSummary> loadSummary() async {
    summaryCalls++;
    return SrsSummary(dueTodayCount: summaryCalls);
  }

  @override
  Future<SrsUserPreferences> loadPreferences() async =>
      const SrsUserPreferences();

  @override
  Future<SrsCardLibraryPage> loadCards({
    String? status,
    String? search,
    String? cardType,
    int page = 1,
    int pageSize = 25,
  }) async => const SrsCardLibraryPage();

  @override
  Future<SrsReviewSession?> loadActiveSession({SrsSessionKind? kind}) async =>
      null;

  @override
  Future<List<SrsTemplateItem>> loadPublishedTemplates({
    String? jlptLevel,
    String? search,
  }) async => const <SrsTemplateItem>[];
}

class _StubProfileRepo extends Fake implements UserProfileRepository {}

class _StubPathRepo extends Fake implements LearningPathRepository {
  @override
  Future<RecommendedLearningPath?> loadLatest() async => null;
}

class _StubSidebarRepo implements SidebarCountersRepository {
  @override
  Future<SidebarCountersSnapshot> loadMyCounters() async =>
      const SidebarCountersSnapshot();
}

class _StubMomentsRepo implements LearningMomentsRepository {
  @override
  Future<ClaimLearningMomentResult> claim(String occurrenceKey) async =>
      const ClaimLearningMomentResult(claimed: false);

  @override
  Future<LearnerAchievementsSnapshot> loadAchievements() async =>
      const LearnerAchievementsSnapshot();

  @override
  Future<PendingLearningMoments> loadPending() async =>
      const PendingLearningMoments();
}
