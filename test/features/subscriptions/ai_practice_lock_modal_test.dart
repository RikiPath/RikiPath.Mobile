import 'dart:typed_data';
import 'dart:ui' show PointerDeviceKind;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/api_error_mapper.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/core/storage/json_preference_store.dart';
import 'package:rikipath_mobile/core/widgets/feature_locked_view.dart';
import 'package:rikipath_mobile/core/widgets/riki_toast_host.dart';
import 'package:rikipath_mobile/features/analytics/application/analytics_controller.dart';
import 'package:rikipath_mobile/features/analytics/domain/analytics_repository.dart';
import 'package:rikipath_mobile/features/analytics/domain/learner_analytics.dart';
import 'package:rikipath_mobile/features/mock_test/presentation/practice_screen.dart';
import 'package:rikipath_mobile/features/notifications/application/notification_controller.dart';
import 'package:rikipath_mobile/features/notifications/domain/app_notification.dart';
import 'package:rikipath_mobile/features/notifications/domain/notification_repository.dart';
import 'package:rikipath_mobile/features/practice/application/daily_review_controller.dart';
import 'package:rikipath_mobile/features/practice/domain/daily_review.dart';
import 'package:rikipath_mobile/features/practice/domain/daily_review_repository.dart';
import 'package:rikipath_mobile/features/profile/application/user_profile_controller.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile.dart';
import 'package:rikipath_mobile/features/speech/data/speech_api_paths.dart';
import 'package:rikipath_mobile/features/speech/data/speech_audio_repository.dart';
import 'package:rikipath_mobile/features/subscriptions/application/subscription_controller.dart';
import 'package:rikipath_mobile/features/subscriptions/domain/subscription_models.dart';
import 'package:rikipath_mobile/features/writing_practice/application/essay_writing_controller.dart';
import 'package:rikipath_mobile/features/writing_practice/domain/essay_writing.dart';
import 'package:rikipath_mobile/features/writing_practice/presentation/essay_writing_screen.dart';
import 'package:rikipath_mobile/l10n/generated/app_localizations.dart';

import '../../support/test_json_preference_store.dart';
import '../../support/test_live_mock_data.dart';

void main() {
  group('AI credits entitlement lock & optional JLPT goal', () {
    test(
      'resolveFeatureAccess enforces 0-credit lock even when TEST_FREE is sent',
      () {
        const access = StudyAccessStatus(
          active: false,
          speaking: false,
          writing: false,
          aiGradingUsesRemaining: 0,
          speakingUsesRemaining: 0,
          writingUsesRemaining: 0,
          learningPathUsesRemaining: 0,
          purchases: <PurchasedSubscriptionRecord>[],
          features: <FeatureEntitlement>[
            FeatureEntitlement(
              code: 'AI_WRITING',
              name: 'Luyện viết',
              allowed: false,
              accessMode: 'CREDIT_REQUIRED',
              accessSource: 'TEST_FREE',
              requiresCredit: true,
              creditsRemaining: 0,
              creditCost: 1,
              lockReason:
                  'Bạn chưa có lượt AI nào. Mua gói lượt AI để sử dụng tính năng này.',
            ),
            FeatureEntitlement(
              code: 'AI_SPEAKING',
              name: 'Luyện nói',
              allowed: false,
              accessMode: 'CREDIT_REQUIRED',
              accessSource: 'TEST_FREE',
              requiresCredit: true,
              creditsRemaining: 0,
              creditCost: 1,
            ),
          ],
        );

        final writing = resolveFeatureAccess(
          access,
          'AI_WRITING',
          creditKey: 'writing',
        );
        final speaking = resolveFeatureAccess(
          access,
          'AI_SPEAKING',
          creditKey: 'speaking',
        );

        expect(writing.allowed, isFalse);
        expect(writing.isTestFree, isFalse);
        expect(writing.creditsRemaining, 0);
        expect(speaking.allowed, isFalse);
        expect(speaking.isTestFree, isFalse);
      },
    );

    test('resolveFeatureAccess unlocks AI features when credits >= 1', () {
      const access = StudyAccessStatus(
        active: false,
        speaking: true,
        writing: true,
        aiGradingUsesRemaining: 3,
        speakingUsesRemaining: 3,
        writingUsesRemaining: 3,
        learningPathUsesRemaining: 0,
        unifiedAiUsesRemaining: 3,
        purchases: <PurchasedSubscriptionRecord>[],
        features: <FeatureEntitlement>[
          FeatureEntitlement(
            code: 'AI_WRITING',
            name: 'Luyện viết',
            allowed: true,
            accessMode: 'CREDIT_REQUIRED',
            accessSource: 'CREDIT',
            requiresCredit: true,
            creditsRemaining: 3,
            creditCost: 1,
          ),
          FeatureEntitlement(
            code: 'AI_SPEAKING',
            name: 'Luyện nói',
            allowed: true,
            accessMode: 'CREDIT_REQUIRED',
            accessSource: 'CREDIT',
            requiresCredit: true,
            creditsRemaining: 3,
            creditCost: 1,
          ),
        ],
      );

      expect(
        resolveFeatureAccess(access, 'AI_WRITING', creditKey: 'writing').allowed,
        isTrue,
      );
      expect(
        resolveFeatureAccess(
          access,
          'AI_SPEAKING',
          creditKey: 'speaking',
        ).allowed,
        isTrue,
      );
    });

    test(
      'SpeechAudioRepository omits certificateLevelId when learner has no JLPT goal',
      () async {
        final requests = <RequestOptions>[];
        final dio = Dio(BaseOptions(baseUrl: 'https://qa.example'));
        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              requests.add(options);
              handler.resolve(
                Response<Object?>(
                  requestOptions: options,
                  statusCode: 200,
                  data: <String, Object?>{
                    'isSuccess': true,
                    'result': <String, Object?>{
                      'submissionId': 77,
                      'type': 'Speaking',
                      'grading': null,
                    },
                  },
                ),
              );
            },
          ),
        );

        final repo = SpeechAudioRepository(
          ApiClient(dio, const ApiErrorMapper()),
        );

        await repo.gradeTranscript(textContent: 'こんにちは');
        await repo.gradeAudio(
          bytes: Uint8List.fromList(<int>[1, 2, 3]),
          fileName: 'sample.wav',
        );

        expect(requests, hasLength(2));
        expect(requests[0].path, '/api/PracticeSubmission/submit');
        expect(requests[0].data, <String, Object?>{
          'type': 'Speaking',
          'textContent': 'こんにちは',
        });

        expect(requests[1].path, SpeechApiPaths.grade);
        final form = requests[1].data! as FormData;
        expect(
          form.fields.any((entry) => entry.key == 'certificateLevelId'),
          isFalse,
        );
      },
    );

    testWidgets(
      'PracticeScreen locks AI Writing & Speaking when credits == 0, exposes arrow tooltip, and opens purchase modal',
      (tester) async {
        const lockedAccess = StudyAccessStatus(
          active: false,
          speaking: false,
          writing: false,
          aiGradingUsesRemaining: 0,
          speakingUsesRemaining: 0,
          writingUsesRemaining: 0,
          learningPathUsesRemaining: 0,
          purchases: <PurchasedSubscriptionRecord>[],
          features: <FeatureEntitlement>[
            FeatureEntitlement(
              code: 'AI_WRITING',
              name: 'Luyện viết',
              allowed: false,
              accessMode: 'CREDIT_REQUIRED',
              accessSource: 'LOCKED',
              requiresCredit: true,
              creditsRemaining: 0,
              creditCost: 1,
              lockReason:
                  'Bạn chưa có lượt AI nào. Mua gói lượt AI để sử dụng tính năng này.',
            ),
            FeatureEntitlement(
              code: 'AI_SPEAKING',
              name: 'Luyện nói',
              allowed: false,
              accessMode: 'CREDIT_REQUIRED',
              accessSource: 'LOCKED',
              requiresCredit: true,
              creditsRemaining: 0,
              creditCost: 1,
              lockReason:
                  'Bạn chưa có lượt AI nào. Mua gói lượt AI để sử dụng tính năng này.',
            ),
          ],
        );

        await tester.pumpWidget(_buildPracticeRouterApp(lockedAccess));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey<String>('practice_tab_ai')));
        await tester.pumpAndSettle();

        final writingCard = find.byKey(
          const ValueKey<String>('practice_essay_writing_card'),
        );
        final speakingCard = find.byKey(
          const ValueKey<String>('practice_speech_card'),
        );

        expect(writingCard, findsOneWidget);
        expect(speakingCard, findsOneWidget);
        expect(
          find.descendant(
            of: writingCard,
            matching: find.byIcon(Icons.lock_outline_rounded),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: speakingCard,
            matching: find.byIcon(Icons.lock_outline_rounded),
          ),
          findsOneWidget,
        );
        expect(find.text('Chưa có lượt AI'), findsNWidgets(2));

        final writingTooltip = tester.widget<RikiArrowTooltip>(
          find.descendant(
            of: writingCard,
            matching: find.byType(RikiArrowTooltip),
          ),
        );
        expect(
          writingTooltip.message,
          'Bạn chưa có lượt AI nào. Mua gói lượt AI để sử dụng tính năng này.',
        );

        final speakingTooltip = tester.widget<RikiArrowTooltip>(
          find.descendant(
            of: speakingCard,
            matching: find.byType(RikiArrowTooltip),
          ),
        );
        expect(
          speakingTooltip.message,
          'Bạn chưa có lượt AI nào. Mua gói lượt AI để sử dụng tính năng này.',
        );

        // Hovering the locked card shows the arrow Tooltip message.
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(writingCard));
        await tester.pump(const Duration(seconds: 1));
        expect(
          find.text(
            'Bạn chưa có lượt AI nào. Mua gói lượt AI để sử dụng tính năng này.',
          ),
          findsOneWidget,
        );
        await mouse.moveTo(Offset.zero);
        await tester.pumpAndSettle();

        // Tap Speaking card -> opens Image-3 style modal popup and allows dismissing.
        await tester.tap(speakingCard);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('feature_unlock_dialog')),
          findsOneWidget,
        );
        expect(find.text('Tính năng cần lượt AI'), findsOneWidget);
        expect(find.text('YÊU CẦU LƯỢT AI'), findsOneWidget);
        expect(find.text('Mở khóa Luyện nói tiếng Nhật'), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey<String>('feature_unlock_dialog_cancel')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('feature_unlock_dialog')),
          findsNothing,
        );

        // Tap Writing card -> opens Image-3 style modal popup -> navigate to plans.
        await tester.tap(writingCard);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('feature_unlock_dialog')),
          findsOneWidget,
        );
        expect(find.text('Mở khóa Luyện viết tiếng Nhật'), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey<String>('feature_unlock_dialog_buy')),
        );
        await tester.pumpAndSettle();
        expect(find.text('plans_destination'), findsOneWidget);
      },
    );

    testWidgets(
      'PracticeScreen leaves AI Writing & Speaking unlocked when credits >= 1',
      (tester) async {
        const unlockedAccess = StudyAccessStatus(
          active: false,
          speaking: true,
          writing: true,
          aiGradingUsesRemaining: 3,
          speakingUsesRemaining: 3,
          writingUsesRemaining: 3,
          learningPathUsesRemaining: 0,
          unifiedAiUsesRemaining: 3,
          purchases: <PurchasedSubscriptionRecord>[],
          features: <FeatureEntitlement>[
            FeatureEntitlement(
              code: 'AI_WRITING',
              name: 'Luyện viết',
              allowed: true,
              accessMode: 'CREDIT_REQUIRED',
              accessSource: 'CREDIT',
              requiresCredit: true,
              creditsRemaining: 3,
              creditCost: 1,
            ),
            FeatureEntitlement(
              code: 'AI_SPEAKING',
              name: 'Luyện nói',
              allowed: true,
              accessMode: 'CREDIT_REQUIRED',
              accessSource: 'CREDIT',
              requiresCredit: true,
              creditsRemaining: 3,
              creditCost: 1,
            ),
          ],
        );

        await tester.pumpWidget(_buildPracticeRouterApp(unlockedAccess));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey<String>('practice_tab_ai')));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.lock_outline_rounded), findsNothing);
        expect(find.byType(RikiArrowTooltip), findsNothing);
        expect(find.text('1 lượt AI'), findsNWidgets(2));
      },
    );

    testWidgets(
      'EssayWritingScreen grades without requiring JLPT goal when AI credits are available',
      (tester) async {
        final fakeWritingRepo = _CapturingEssayWritingRepository();
        final dio = Dio(BaseOptions(baseUrl: 'https://qa.example'));
        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              handler.resolve(
                Response<Object?>(
                  requestOptions: options,
                  statusCode: 200,
                  data: <String, Object?>{
                    'isSuccess': true,
                    'result': <Object?>[],
                  },
                ),
              );
            },
          ),
        );

        const unlockedAccess = StudyAccessStatus(
          active: false,
          speaking: false,
          writing: true,
          aiGradingUsesRemaining: 2,
          speakingUsesRemaining: 0,
          writingUsesRemaining: 2,
          learningPathUsesRemaining: 0,
          unifiedAiUsesRemaining: 2,
          purchases: <PurchasedSubscriptionRecord>[],
          features: <FeatureEntitlement>[
            FeatureEntitlement(
              code: 'AI_WRITING',
              name: 'Luyện viết',
              allowed: true,
              accessMode: 'CREDIT_REQUIRED',
              accessSource: 'CREDIT',
              requiresCredit: true,
              creditsRemaining: 2,
              creditCost: 1,
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              apiClientProvider.overrideWithValue(
                ApiClient(dio, const ApiErrorMapper()),
              ),
              studyAccessProvider.overrideWith((_) async => unlockedAccess),
              userProfileRepositoryProvider.overrideWithValue(
                const _NoGoalProfileRepository(),
              ),
              essayWritingRepositoryProvider.overrideWithValue(fakeWritingRepo),
            ],
            child: MaterialApp(
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: AppTheme.light,
              home: const RikiToastHost(child: EssayWritingScreen()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('essay_writing_detail')),
          findsOneWidget,
        );

        await tester.enterText(
          find.byKey(const ValueKey<String>('essay_writing_input')),
          '今日は学校へ行きました。',
        );
        await tester.pump();

        await tester.tap(
          find.byKey(const ValueKey<String>('essay_writing_submit')),
        );
        await tester.pumpAndSettle();

        expect(fakeWritingRepo.calls, 1);
        expect(fakeWritingRepo.lastCertificateLevelId, isNull);
        expect(fakeWritingRepo.lastTextContent, '今日は学校へ行きました。');
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'EssayWritingScreen blocks access directly with FeatureLockedView when AI_WRITING has 0 credits',
      (tester) async {
        final dio = Dio(BaseOptions(baseUrl: 'https://qa.example'));
        const lockedAccess = StudyAccessStatus(
          active: false,
          speaking: false,
          writing: false,
          aiGradingUsesRemaining: 0,
          speakingUsesRemaining: 0,
          writingUsesRemaining: 0,
          learningPathUsesRemaining: 0,
          purchases: <PurchasedSubscriptionRecord>[],
          features: <FeatureEntitlement>[
            FeatureEntitlement(
              code: 'AI_WRITING',
              name: 'Luyện viết',
              allowed: false,
              accessMode: 'CREDIT_REQUIRED',
              accessSource: 'LOCKED',
              requiresCredit: true,
              creditsRemaining: 0,
              creditCost: 1,
              lockReason:
                  'Bạn chưa có lượt AI nào. Mua gói lượt AI để sử dụng tính năng này.',
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              apiClientProvider.overrideWithValue(
                ApiClient(dio, const ApiErrorMapper()),
              ),
              studyAccessProvider.overrideWith((_) async => lockedAccess),
              userProfileRepositoryProvider.overrideWithValue(
                const _NoGoalProfileRepository(),
              ),
            ],
            child: MaterialApp(
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: AppTheme.light,
              home: const RikiToastHost(child: EssayWritingScreen()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('feature_locked_view')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('essay_writing_detail')),
          findsNothing,
        );
      },
    );
  });
}

Widget _buildPracticeRouterApp(StudyAccessStatus access) {
  final dio = Dio(BaseOptions(baseUrl: 'https://qa.example'));
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: PracticeScreen()),
      ),
      GoRoute(
        path: AppRoutes.profileSubscriptions,
        builder: (_, _) => const Scaffold(body: Text('plans_destination')),
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      apiClientProvider.overrideWithValue(
        ApiClient(dio, const ApiErrorMapper()),
      ),
      studyAccessProvider.overrideWith((_) async => access),
      userProfileRepositoryProvider.overrideWithValue(
        const _NoGoalProfileRepository(),
      ),
      jsonPreferenceStoreProvider.overrideWithValue(TestJsonPreferenceStore()),
      dailyReviewRepositoryProvider.overrideWithValue(
        const _EmptyDailyReviewRepo(),
      ),
      analyticsRepositoryProvider.overrideWithValue(
        const _EmptyAnalyticsRepo(),
      ),
      notificationRepositoryProvider.overrideWithValue(
        const _EmptyNotificationRepo(),
      ),
    ],
    child: MaterialApp.router(
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light,
      routerConfig: router,
    ),
  );
}

class _CapturingEssayWritingRepository implements EssayWritingRepository {
  int calls = 0;
  int? lastCertificateLevelId;
  String? lastTextContent;

  @override
  Future<EssayWritingResult> submit({
    int? certificateLevelId,
    required String textContent,
  }) async {
    calls++;
    lastCertificateLevelId = certificateLevelId;
    lastTextContent = textContent;
    return const EssayWritingResult(
      submissionId: 501,
      grading: EssayGrading(
        overallScore: 85,
        criteria: <EssayCriterion>[],
        strengths: <String>['Rõ ràng'],
        improvements: <String>[],
        corrections: <EssayCorrection>[],
      ),
    );
  }
}

class _NoGoalProfileRepository extends TestMockProfileRepository {
  const _NoGoalProfileRepository();

  @override
  Future<UserProfile> loadProfile() async => const UserProfile(
    userId: 1,
    email: 'learner@test.local',
    fullName: 'Test Learner',
    avatarUrl: null,
    role: 'Learner',
    isEmailVerified: true,
    targetJlptLevelId: null,
    targetJlptLevelName: null,
    currentStudyLevelId: null,
    dailyStudyMinutes: 30,
    emailNotificationsEnabled: false,
    systemNotificationsEnabled: false,
  );
}

class _EmptyDailyReviewRepo implements DailyReviewRepository {
  const _EmptyDailyReviewRepo();

  @override
  Future<DailyReviewQueue> loadDailyQueue() async => const DailyReviewQueue(
    totalDue: 0,
    items: <DailyReviewCard>[],
  );

  @override
  Future<DailyReviewSubmitResult> submitResult({
    required int reviewCardId,
    required int quality,
  }) async => DailyReviewSubmitResult(
    reviewCardId: reviewCardId,
    qualitySubmitted: quality,
    shouldRepeatInSession: false,
    newEaseFactor: 2.5,
    newIntervalDays: 1,
    repetitions: 1,
    nextReviewDate: DateTime.utc(2026, 12, 8),
  );
}

class _EmptyAnalyticsRepo implements AnalyticsRepository {
  const _EmptyAnalyticsRepo();

  @override
  Future<LearnerAnalytics> loadLearnerAnalytics() async => const LearnerAnalytics(
    streakDays: 0,
    completedLessons: 0,
    totalLessons: 0,
    skills: <SkillBreakdown>[],
  );
}

class _EmptyNotificationRepo implements NotificationRepository {
  const _EmptyNotificationRepo();

  @override
  Future<List<AppNotification>> loadNotifications({
    bool unreadOnly = false,
  }) async => const <AppNotification>[];

  @override
  Future<int> loadUnreadCount() async => 0;

  @override
  Future<void> markAllRead() async {}

  @override
  Future<void> markRead(int notificationId) async {}
}
