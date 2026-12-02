import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/api_error_mapper.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/analytics/application/analytics_controller.dart';
import 'package:rikipath_mobile/features/analytics/domain/analytics_repository.dart';
import 'package:rikipath_mobile/features/analytics/domain/learner_analytics.dart';
import 'package:rikipath_mobile/features/auth/application/auth_session_controller.dart';
import 'package:rikipath_mobile/features/home/application/sidebar_counters_controller.dart';
import 'package:rikipath_mobile/features/home/data/sidebar_counters_repository.dart';
import 'package:rikipath_mobile/features/home/domain/sidebar_counters.dart';
import 'package:rikipath_mobile/features/practice/application/daily_review_controller.dart';
import 'package:rikipath_mobile/features/practice/data/api_daily_review_repository.dart';
import 'package:rikipath_mobile/features/practice/data/daily_review_api_paths.dart';
import 'package:rikipath_mobile/features/practice/domain/daily_review.dart';
import 'package:rikipath_mobile/features/practice/domain/daily_review_repository.dart';
import 'package:rikipath_mobile/features/practice/domain/srs_v2.dart';
import 'package:rikipath_mobile/features/practice/presentation/daily_review_screen.dart';
import 'package:rikipath_mobile/l10n/generated/app_localizations.dart';

import '../../support/test_auth_session.dart';

void main() {
  group('SRS V2 API contract & mapper parity', () {
    test(
      'ApiDailyReviewRepository implements SrsV2Repository across all SRS endpoints',
      () async {
        final client = _RecordingSrsApiClient();
        final repo = ApiDailyReviewRepository(client);

        final summary = await repo.loadSummary();
        expect(summary.totalCards, 12);
        expect(summary.dueTodayCount, 4);
        expect(summary.preferredReviewMode, SrsStudyMode.flip);
        expect(summary.forecastNext7Days.single.dueCount, 4);

        final calendar = await repo.loadCalendar(year: 2026, month: 10);
        expect(calendar.single.reviewedCount, 7);

        final prefs = await repo.loadPreferences();
        expect(prefs.dailyNewLimit, 20);
        expect(prefs.dailyReviewLimit, 100);

        final updatedPrefs = await repo.updatePreferences(
          prefs.copyWith(
            preferredReviewMode: SrsStudyMode.mixed,
            dailyNewLimit: 15,
          ),
        );
        expect(updatedPrefs.preferredReviewMode, SrsStudyMode.mixed);

        final cardsPage = await repo.loadCards(status: 'Active', page: 1);
        expect(cardsPage.totalCount, 1);
        expect(cardsPage.items.single.term, '食べる');
        expect(cardsPage.items.single.mcqOptions.length, 2);

        await repo.suspendCard(101);
        await repo.resumeCard(101);
        await repo.restoreCard(101);
        await repo.deleteCard(101);

        await repo.createCustomCard(
          frontText: '約束',
          backText: 'lời hứa',
          reading: 'やくそく',
          jlptLevel: 'N4',
        );

        final activeNull = await repo.loadActiveSession();
        expect(activeNull, isNull);

        final started = await repo.startSession(studyMode: SrsStudyMode.mcq);
        expect(started.sessionKey, 'sess-001');
        expect(started.pendingItems.single.reviewCardId, 101);

        final outcome = await repo.submitV2Result(
          reviewCardId: 101,
          quality: 4,
          studyMode: SrsStudyMode.mcq,
          userAnswer: 'A',
          responseTimeMs: 1200,
          sessionKey: 'sess-001',
        );
        expect(outcome.isCorrect, isTrue);
        expect(outcome.currentStreakDays, 6);

        final finished = await repo.finishSession('sess-001');
        expect(finished.status, 'Completed');
        await repo.abandonSession('sess-001');

        final templates = await repo.loadPublishedTemplates(jlptLevel: 'N4');
        expect(templates.single.id, 99);
        await repo.enrollTemplate(templates.single);

        expect(
          client.calls.map((c) => '${c.method} ${c.path}').toList(),
          containsAll(<String>[
            'GET ${DailyReviewApiPaths.summary}',
            'GET ${DailyReviewApiPaths.calendar}',
            'GET ${DailyReviewApiPaths.preferences}',
            'PUT ${DailyReviewApiPaths.preferences}',
            'GET ${DailyReviewApiPaths.cards}',
            'POST ${DailyReviewApiPaths.cardSuspend(101)}',
            'POST ${DailyReviewApiPaths.cardResume(101)}',
            'POST ${DailyReviewApiPaths.cardRestore(101)}',
            'DELETE ${DailyReviewApiPaths.card(101)}',
            'POST ${DailyReviewApiPaths.enroll}',
            'GET ${DailyReviewApiPaths.sessionsActive}',
            'POST ${DailyReviewApiPaths.sessionsStart}',
            'POST ${DailyReviewApiPaths.submit}',
            'POST ${DailyReviewApiPaths.sessionFinish('sess-001')}',
            'POST ${DailyReviewApiPaths.sessionAbandon('sess-001')}',
            'GET ${DailyReviewApiPaths.publishedTemplates}',
          ]),
        );
      },
    );
  });

  group('SRS V2 Workspace UI & Controller', () {
    testWidgets(
      'renders V2 tabs, reveals and rates card, and invalidates sidebar counters',
      (tester) async {
        final fakeRepo = _FakeSrsV2Repository();
        final fakeSidebarRepo = _CountingSidebarCountersRepository();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authSessionControllerProvider.overrideWith(
                (_) => createTestAuthSession(),
              ),
              dailyReviewRepositoryProvider.overrideWithValue(fakeRepo),
              sidebarCountersRepositoryProvider.overrideWithValue(
                fakeSidebarRepo,
              ),
              analyticsRepositoryProvider.overrideWithValue(
                const _FakeAnalyticsRepository(),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const DailyReviewScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey<String>('srs_v2_tab_overview')), findsOneWidget);
        expect(find.byKey(const ValueKey<String>('srs_v2_tab_study')), findsOneWidget);
        expect(find.byKey(const ValueKey<String>('srs_v2_tab_cards')), findsOneWidget);
        expect(find.byKey(const ValueKey<String>('srs_v2_overview_tab')), findsOneWidget);

        // Start study session -> switches to Study tab and shows active card.
        await tester.tap(
          find.byKey(const ValueKey<String>('srs_v2_start_session_button')),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey<String>('srs_v2_active_study_card')), findsOneWidget);
        await tester.tap(
          find.byKey(const ValueKey<String>('srs_v2_flip_reveal_btn')),
        );
        await tester.pumpAndSettle();

        final sidebarReadsBefore = fakeSidebarRepo.calls;
        final container = ProviderScope.containerOf(
          tester.element(find.byType(DailyReviewScreen)),
        );
        // Trigger sidebarCountersProvider listener so invalidation causes a reload.
        await container.read(sidebarCountersProvider.future);
        final readsAfterListen = fakeSidebarRepo.calls;

        await tester.ensureVisible(
          find.byKey(const ValueKey<String>('srs_v2_rate_good')),
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('srs_v2_rate_good')),
        );
        await tester.pumpAndSettle();

        expect(fakeRepo.submittedQualities, <int>[4]);
        await container.read(sidebarCountersProvider.future);
        expect(fakeSidebarRepo.calls, greaterThan(readsAfterListen));
        expect(sidebarReadsBefore, 0);

        // Switch to Cards tab
        await tester.tap(
          find.byKey(const ValueKey<String>('srs_v2_tab_cards')),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey<String>('srs_v2_cards_tab')), findsOneWidget);
      },
    );
  });
}

class _ApiCall {
  const _ApiCall(this.method, this.path, this.data, this.queryParameters);
  final String method;
  final String path;
  final Object? data;
  final Map<String, dynamic>? queryParameters;
}

class _RecordingSrsApiClient extends ApiClient {
  _RecordingSrsApiClient() : super(Dio(), const ApiErrorMapper());

  final List<_ApiCall> calls = <_ApiCall>[];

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
    calls.add(_ApiCall('GET', path, null, queryParameters));
    if (path == DailyReviewApiPaths.summary) {
      return _ok(path, <String, Object?>{
        'totalCards': 12,
        'dueTodayCount': 4,
        'preferredReviewMode': 'flip',
        'dailyNewLimit': 20,
        'dailyReviewLimit': 100,
        'forecastNext7Days': <Object?>[
          <String, Object?>{'date': '2026-10-21', 'label': 'T4', 'dueCount': 4},
        ],
      });
    }
    if (path == DailyReviewApiPaths.calendar) {
      return _ok(path, <Object?>[
        <String, Object?>{'date': '2026-10-20', 'reviewedCount': 7, 'rememberedCount': 6},
      ]);
    }
    if (path == DailyReviewApiPaths.preferences) {
      return _ok(path, <String, Object?>{
        'dailyNewLimit': 20,
        'dailyReviewLimit': 100,
        'preferredReviewMode': 'flip',
      });
    }
    if (path == DailyReviewApiPaths.cards) {
      return _ok(path, <String, Object?>{
        'totalCount': 1,
        'items': <Object?>[_sampleCardJson()],
      });
    }
    if (path == DailyReviewApiPaths.sessionsActive) {
      return _ok(path, null);
    }
    if (path == DailyReviewApiPaths.publishedTemplates) {
      return _ok(path, <Object?>[
        <String, Object?>{
          'id': 99,
          'title': '食べる (N5)',
          'frontText': '食べる',
          'backText': 'ăn',
          'cardType': 'Vocabulary',
          'jlptLevel': 'N5',
        },
      ]);
    }
    throw UnimplementedError('Unexpected GET $path');
  }

  @override
  Future<Response<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    calls.add(_ApiCall('PUT', path, data, queryParameters));
    if (path == DailyReviewApiPaths.preferences) {
      return _ok(path, data);
    }
    throw UnimplementedError('Unexpected PUT $path');
  }

  @override
  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    calls.add(_ApiCall('POST', path, data, queryParameters));
    if (path == DailyReviewApiPaths.sessionsStart) {
      return _ok(path, <String, Object?>{
        'sessionKey': 'sess-001',
        'studyMode': 'mcq',
        'sessionKind': 'Scheduled',
        'status': 'Active',
        'totalInitialCards': 1,
        'pendingItems': <Object?>[_sampleCardJson()],
      });
    }
    if (path == DailyReviewApiPaths.submit) {
      return _ok(path, <String, Object?>{
        'reviewCardId': 101,
        'qualitySubmitted': 4,
        'shouldRepeatInSession': false,
        'isCorrect': true,
        'newEaseFactor': 2.5,
        'newIntervalDays': 1,
        'repetitions': 1,
        'currentStreakDays': 6,
      });
    }
    if (path.endsWith('/finish')) {
      return _ok(path, <String, Object?>{
        'sessionKey': 'sess-001',
        'status': 'Completed',
        'reviewedCount': 1,
      });
    }
    return _ok(path, <String, Object?>{});
  }

  @override
  Future<Response<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    calls.add(_ApiCall('DELETE', path, data, queryParameters));
    return _ok(path, <String, Object?>{});
  }

  static Map<String, Object?> _sampleCardJson() => <String, Object?>{
    'reviewCardId': 101,
    'contentType': 'Vocabulary',
    'cardType': 'Vocabulary',
    'term': '食べる',
    'reading': 'たべる',
    'meaning': 'ăn',
    'backText': 'ăn',
    'assignedStudyMode': 'mcq',
    'mcqOptions': <Object?>[
      <String, Object?>{'optionKey': 'A', 'text': 'ăn'},
      <String, Object?>{'optionKey': 'B', 'text': 'uống'},
    ],
  };
}

class _FakeSrsV2Repository
    implements DailyReviewRepository, SrsV2Repository {
  final List<int> submittedQualities = <int>[];

  static const SrsCardItem _card = SrsCardItem(
    reviewCardId: 501,
    contentType: DailyReviewContentType.vocabulary,
    cardType: 'Vocabulary',
    term: '約束',
    reading: 'やくそく',
    meaning: 'lời hứa',
    backText: 'lời hứa',
    assignedStudyMode: SrsStudyMode.flip,
  );

  @override
  Future<DailyReviewQueue> loadDailyQueue() async => DailyReviewQueue(
    totalDue: 1,
    items: <DailyReviewCard>[_card.toLegacyCard()],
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
    nextReviewDate: DateTime.utc(2026, 10, 22),
  );

  @override
  Future<SrsSummary> loadSummary() async => const SrsSummary(
    totalCards: 1,
    activeCards: 1,
    dueTodayCount: 1,
    totalDueCards: 1,
  );

  @override
  Future<List<SrsCalendarDay>> loadCalendar({int? year, int? month}) async =>
      const <SrsCalendarDay>[];

  @override
  Future<SrsUserPreferences> loadPreferences() async =>
      const SrsUserPreferences();

  @override
  Future<SrsUserPreferences> updatePreferences(
    SrsUserPreferences preferences,
  ) async => preferences;

  @override
  Future<SrsCardLibraryPage> loadCards({
    String? status,
    String? search,
    String? cardType,
    int page = 1,
    int pageSize = 25,
  }) async => const SrsCardLibraryPage(
    totalCount: 1,
    items: <SrsCardItem>[_card],
  );

  @override
  Future<SrsReviewSession?> loadActiveSession({SrsSessionKind? kind}) async =>
      null;

  @override
  Future<SrsReviewSession> startSession({
    required SrsStudyMode studyMode,
    SrsSessionKind sessionKind = SrsSessionKind.scheduled,
    int maxCards = 25,
    bool shuffle = false,
  }) async => SrsReviewSession(
    sessionKey: 'local-sess-1',
    studyMode: studyMode,
    sessionKind: sessionKind,
    totalInitialCards: 1,
    pendingItems: const <SrsCardItem>[_card],
  );

  @override
  Future<SrsSubmitOutcomeV2> submitV2Result({
    required int reviewCardId,
    required int quality,
    SrsStudyMode studyMode = SrsStudyMode.flip,
    String? userAnswer,
    int? responseTimeMs,
    String? sessionKey,
  }) async {
    submittedQualities.add(quality);
    return SrsSubmitOutcomeV2(
      reviewCardId: reviewCardId,
      qualitySubmitted: quality,
      shouldRepeatInSession: false,
      isCorrect: quality >= 3,
      newEaseFactor: 2.5,
      newIntervalDays: 1,
      repetitions: 1,
      currentStreakDays: 3,
    );
  }

  @override
  Future<SrsReviewSession> finishSession(String sessionKey) async =>
      SrsReviewSession(sessionKey: sessionKey, status: 'Completed');

  @override
  Future<void> abandonSession(String sessionKey) async {}

  @override
  Future<void> suspendCard(int cardId) async {}

  @override
  Future<void> resumeCard(int cardId) async {}

  @override
  Future<void> restoreCard(int cardId) async {}

  @override
  Future<void> deleteCard(int cardId) async {}

  @override
  Future<void> createCustomCard({
    required String frontText,
    required String backText,
    String? reading,
    String? meaning,
    String? personalNote,
    String? jlptLevel,
  }) async {}

  @override
  Future<List<SrsTemplateItem>> loadPublishedTemplates({
    String? jlptLevel,
    String? search,
  }) async => const <SrsTemplateItem>[];

  @override
  Future<void> enrollTemplate(SrsTemplateItem template) async {}
}

class _CountingSidebarCountersRepository implements SidebarCountersRepository {
  int calls = 0;

  @override
  Future<SidebarCountersSnapshot> loadMyCounters() async {
    calls += 1;
    return const SidebarCountersSnapshot();
  }
}

class _FakeAnalyticsRepository implements AnalyticsRepository {
  const _FakeAnalyticsRepository();

  @override
  Future<LearnerAnalytics> loadLearnerAnalytics() async =>
      const LearnerAnalytics(
        streakDays: 3,
        completedLessons: 5,
        totalLessons: 10,
        skills: <SkillBreakdown>[],
        unavailableSections: <AnalyticsSection>{},
      );
}
