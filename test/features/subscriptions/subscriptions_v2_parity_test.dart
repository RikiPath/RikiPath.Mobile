import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/api_error_mapper.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/auth/application/auth_session_controller.dart';
import 'package:rikipath_mobile/features/home/application/learning_moments_controller.dart';
import 'package:rikipath_mobile/features/home/application/sidebar_counters_controller.dart';
import 'package:rikipath_mobile/features/home/data/learning_moments_repository.dart';
import 'package:rikipath_mobile/features/home/data/sidebar_counters_repository.dart';
import 'package:rikipath_mobile/features/home/domain/learning_moment.dart';
import 'package:rikipath_mobile/features/home/domain/sidebar_counters.dart';
import 'package:rikipath_mobile/features/subscriptions/application/subscription_controller.dart';
import 'package:rikipath_mobile/features/subscriptions/data/subscription_repository.dart';
import 'package:rikipath_mobile/features/subscriptions/domain/subscription_models.dart';
import 'package:rikipath_mobile/features/subscriptions/presentation/subscriptions_screen.dart';
import 'package:rikipath_mobile/l10n/generated/app_localizations.dart';

import '../../support/test_auth_session.dart';

class _SubCall {
  const _SubCall(this.method, this.path, this.queryParameters);
  final String method;
  final String path;
  final Map<String, dynamic>? queryParameters;
}

class _RecordingSubscriptionApiClient extends ApiClient {
  _RecordingSubscriptionApiClient() : super(Dio(), const ApiErrorMapper());

  final List<_SubCall> calls = <_SubCall>[];

  Response<T> _ok<T>(String path, Object? result) => Response<T>(
    requestOptions: RequestOptions(path: path),
    statusCode: 200,
    data: <String, Object?>{'isSuccess': true, 'statusCode': 200, 'result': result}
        as T,
  );

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    calls.add(_SubCall('GET', path, queryParameters));
    if (path == '/api/subscriptions/plans') {
      return _ok(path, <Object?>[
        <String, Object?>{
          'id': 1,
          'name': 'Gói Tự học JLPT N3',
          'description': 'Mở toàn bộ lộ trình & 30 lượt AI',
          'price': 299000,
          'durationDays': 30,
          'aiUses': 30,
          'isPopular': true,
          'kind': 'self_study',
        },
      ]);
    }
    if (path == '/api/subscriptions/me') {
      return _ok(path, <String, Object?>{
        'active': true,
        'planName': 'Gói Tự học Plus',
        'speaking': true,
        'writing': false,
        'aiGradingUsesRemaining': 8,
        'speakingUsesRemaining': 0,
        'writingUsesRemaining': 4,
        'learningPathUsesRemaining': 3,
        'selfStudyDaysRemaining': 21,
        'selfStudyExpiresAt': '2026-12-31T00:00:00Z',
        'purchases': const <Object?>[],
      });
    }
    if (path == '/api/subscriptions/history') {
      final page = (queryParameters?['page'] as num?)?.toInt() ?? 1;
      final status = queryParameters?['status']?.toString();
      final category = queryParameters?['category']?.toString();
      if (page == 2) {
        return _ok(path, <String, Object?>{
          'total': 3,
          'page': 2,
          'pageSize': 8,
          'hasMore': false,
          'availableCategories': <String>['self_study', 'speaking'],
          'items': <Object?>[
            <String, Object?>{
              'id': 803,
              'planId': 1,
              'planName': 'Gói Nền tảng Cũ',
              'amountPaid': 199000,
              'active': false,
              'aiUsesRemaining': 0,
              'status': 'expired',
              'category': 'self_study',
            },
          ],
        });
      }
      final all = <Map<String, Object?>>[
        <String, Object?>{
          'id': 801,
          'planId': 1,
          'planName': 'Gói Tự học Plus',
          'amountPaid': 299000,
          'active': true,
          'aiUsesRemaining': 15,
          'status': 'active',
          'category': 'self_study',
          'endDate': '2026-12-31T00:00:00Z',
        },
        <String, Object?>{
          'id': 802,
          'planId': 2,
          'planName': 'Gói Luyện nói AI 20',
          'amountPaid': 99000,
          'active': false,
          'aiUsesRemaining': 0,
          'status': 'expired',
          'category': 'speaking',
        },
      ];
      final filtered = all
          .where((item) {
            if (status != null && item['status'] != status) return false;
            if (category != null && item['category'] != category) return false;
            return true;
          })
          .toList(growable: false);
      return _ok(path, <String, Object?>{
        'total': filtered.length + (status == null && category == null ? 1 : 0),
        'page': 1,
        'pageSize': 8,
        'hasMore': status == null && category == null,
        'availableCategories': <String>['self_study', 'speaking'],
        'items': filtered,
      });
    }
    if (path == '/api/subscriptions/purchases/900') {
      return _ok(path, <String, Object?>{'status': 'Paid'});
    }
    throw UnimplementedError('Unexpected GET $path');
  }
}

class _CountingMomentsRepo implements LearningMomentsRepository {
  int pendingCalls = 0;

  @override
  Future<ClaimLearningMomentResult> claim(String occurrenceKey) async =>
      const ClaimLearningMomentResult(claimed: false);

  @override
  Future<LearnerAchievementsSnapshot> loadAchievements() async =>
      const LearnerAchievementsSnapshot();

  @override
  Future<PendingLearningMoments> loadPending() async {
    pendingCalls += 1;
    return const PendingLearningMoments();
  }
}

class _CountingSidebarRepo implements SidebarCountersRepository {
  int calls = 0;

  @override
  Future<SidebarCountersSnapshot> loadMyCounters() async {
    calls += 1;
    return const SidebarCountersSnapshot();
  }
}

class _LegacyOnlySubRepository implements SubscriptionRepository {
  @override
  Future<String> checkPurchaseStatus(int purchaseId) async => 'Pending';

  @override
  Future<StudyAccessStatus> fetchMyAccess() async => StudyAccessStatus(
    active: true,
    planName: 'Gói Cơ bản',
    speaking: false,
    writing: false,
    aiGradingUsesRemaining: 5,
    speakingUsesRemaining: 3,
    writingUsesRemaining: 2,
    learningPathUsesRemaining: 1,
    purchases: const <PurchasedSubscriptionRecord>[
      PurchasedSubscriptionRecord(
        id: 77,
        planId: 9,
        planName: 'Gói Legacy Fallback',
        amountPaid: 149000,
        active: true,
        aiUsesRemaining: 5,
      ),
    ],
  );

  @override
  Future<List<SubscriptionPlanOffer>> fetchPlans() async =>
      const <SubscriptionPlanOffer>[];

  @override
  Future<SubscriptionCheckoutResult> purchasePlan(int planId) async =>
      const SubscriptionCheckoutResult(purchaseId: 1, checkoutUrl: '');
}

void main() {
  group('Subscriptions V2 Wallet, History Pagination & Moments parity', () {
    test(
      'ApiSubscriptionRepository implements SubscriptionV2Repository fetchHistory and Paid invalidates moments & counters',
      () async {
        final client = _RecordingSubscriptionApiClient();
        final repo = ApiSubscriptionRepository(client);

        final page = await repo.fetchHistory(
          status: 'active',
          category: 'speaking',
          days: 30,
          page: 2,
          pageSize: 8,
        );
        final historyCall = client.calls.single;
        expect(historyCall.path, '/api/subscriptions/history');
        expect(historyCall.queryParameters?['status'], 'active');
        expect(historyCall.queryParameters?['category'], 'speaking');
        expect(historyCall.queryParameters?['days'], 30);
        expect(historyCall.queryParameters?['page'], 2);
        expect(historyCall.queryParameters?['pageSize'], 8);
        expect(page.total, 3);
        expect(page.availableCategories, <String>['self_study', 'speaking']);
        expect(page.items.single.status, 'expired');
        expect(page.items.single.category, 'self_study');

        final momentsRepo = _CountingMomentsRepo();
        final sidebarRepo = _CountingSidebarRepo();
        final container = ProviderContainer(
          overrides: [
            authSessionControllerProvider.overrideWith(
              (_) => createTestAuthSession(),
            ),
            apiClientProvider.overrideWithValue(client),
            learningMomentsRepositoryProvider.overrideWithValue(momentsRepo),
            sidebarCountersRepositoryProvider.overrideWithValue(sidebarRepo),
          ],
        );
        addTearDown(container.dispose);

        final s1 = container.listen(pendingLearningMomentsProvider, (_, _) {});
        final s2 = container.listen(sidebarCountersProvider, (_, _) {});
        addTearDown(s1.close);
        addTearDown(s2.close);
        await container.read(pendingLearningMomentsProvider.future);
        await container.read(sidebarCountersProvider.future);
        final momentsBefore = momentsRepo.pendingCalls;
        final sidebarBefore = sidebarRepo.calls;

        final status = await container
            .read(subscriptionActionsProvider)
            .checkPurchaseStatus(900);
        expect(status, 'Paid');

        await container.read(pendingLearningMomentsProvider.future);
        await container.read(sidebarCountersProvider.future);
        expect(momentsRepo.pendingCalls, greaterThan(momentsBefore));
        expect(sidebarRepo.calls, greaterThan(sidebarBefore));
      },
    );

    testWidgets(
      'SubscriptionsScreen displays AI Credit Wallet, filterable history chips, and Tải thêm pagination',
      (tester) async {
        final client = _RecordingSubscriptionApiClient();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authSessionControllerProvider.overrideWith(
                (_) => createTestAuthSession(),
              ),
              apiClientProvider.overrideWithValue(client),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('vi'),
              home: const SubscriptionsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('subscription_access_card')), findsOneWidget);
        expect(
          find.byKey(const Key('subscription_ai_wallet_summary')),
          findsOneWidget,
        );
        expect(find.textContaining('Ví lượt AI · 15+ lượt'), findsOneWidget);
        expect(find.text('Chấm AI: 8 lượt'), findsOneWidget);
        expect(find.text('Luyện nói AI: Mở'), findsOneWidget);
        expect(find.text('Luyện viết AI: 4 lượt'), findsOneWidget);
        expect(find.text('Lộ trình AI: 3 lượt'), findsOneWidget);

        final loadMoreBtn = find.byKey(const Key('sub_history_load_more_button'));
        await tester.dragUntilVisible(
          loadMoreBtn,
          find.byType(Scrollable).first,
          const Offset(0, -250),
        );
        await tester.pumpAndSettle();
        expect(loadMoreBtn, findsOneWidget);
        await tester.tap(loadMoreBtn);
        await tester.pumpAndSettle();
        expect(find.text('Gói Nền tảng Cũ'), findsOneWidget);

        await tester.ensureVisible(
          find.byKey(const Key('sub_history_category_filter')),
        );
        await tester.tap(find.byKey(const Key('sub_history_category_filter')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const Key('sub_history_category_speaking')).last,
        );
        await tester.pumpAndSettle();
        expect(
          client.calls.any(
            (c) =>
                c.path == '/api/subscriptions/history' &&
                c.queryParameters?['category'] == 'speaking',
          ),
          isTrue,
        );
        expect(find.text('Gói Luyện nói AI 20'), findsOneWidget);
      },
    );

    testWidgets(
      'SubscriptionsScreen falls back to access.purchases when SubscriptionV2Repository is absent',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authSessionControllerProvider.overrideWith(
                (_) => createTestAuthSession(),
              ),
              subscriptionRepositoryProvider.overrideWithValue(
                _LegacyOnlySubRepository(),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('vi'),
              home: const SubscriptionsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('subscription_ai_wallet_summary')),
          findsOneWidget,
        );
        expect(find.text('Ví lượt AI · 11 lượt'), findsOneWidget);
        expect(find.byKey(const Key('sub_history_status_all')), findsNothing);
        expect(find.text('Gói Legacy Fallback'), findsOneWidget);
      },
    );
  });
}
