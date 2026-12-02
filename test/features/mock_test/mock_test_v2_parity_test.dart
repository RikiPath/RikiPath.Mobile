import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/api_error_mapper.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/core/widgets/jlpt_badge.dart';
import 'package:rikipath_mobile/features/analytics/application/analytics_controller.dart';
import 'package:rikipath_mobile/features/analytics/domain/analytics_repository.dart';
import 'package:rikipath_mobile/features/analytics/domain/learner_analytics.dart';
import 'package:rikipath_mobile/features/catalog/application/jlpt_catalog_controller.dart';
import 'package:rikipath_mobile/features/catalog/domain/jlpt_catalog_repository.dart';
import 'package:rikipath_mobile/features/catalog/domain/jlpt_level_catalog.dart';
import 'package:rikipath_mobile/features/mock_test/application/mock_test_controller.dart';
import 'package:rikipath_mobile/features/mock_test/data/api_mock_test_repository.dart';
import 'package:rikipath_mobile/features/mock_test/data/mock_test_api_paths.dart';
import 'package:rikipath_mobile/features/mock_test/domain/mock_test.dart';
import 'package:rikipath_mobile/features/mock_test/domain/mock_test_attempt_status.dart';
import 'package:rikipath_mobile/features/mock_test/domain/mock_test_repository.dart';
import 'package:rikipath_mobile/features/mock_test/domain/mock_test_v2.dart';
import 'package:rikipath_mobile/features/mock_test/presentation/practice_sets_screen.dart';
import 'package:rikipath_mobile/features/practice/presentation/mock_test_screen.dart';
import 'package:rikipath_mobile/features/profile/application/user_profile_controller.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile_repository.dart';
import 'package:rikipath_mobile/l10n/generated/app_localizations.dart';

void main() {
  group('MockTest V2 API contract & mapper parity', () {
    test(
      'ApiMockTestRepository calls batch PUT, practice sets, preview, paged history, and AI explain',
      () async {
        final client = _RecordingMockV2ApiClient();
        final repo = ApiMockTestRepository(client);

        await repo.saveAnswersBatch(9001, const <MockTestAnswerSubmission>[
          MockTestAnswerSubmission(questionId: 1201, selectedOptionId: 4401),
          MockTestAnswerSubmission(
            questionId: 1202,
            response: <String>['私', 'は'],
          ),
        ]);

        final sets = await repo.loadPracticeSets(
          certificateLevelId: 3,
          keyword: 'N3',
        );
        expect(sets.single.id, 88);
        expect(sets.single.questionCount, 15);
        expect(sets.single.includedSkills, <String>['Vocabulary', 'Grammar']);

        final preview = await repo.loadPracticeSetPreview(88);
        expect(preview.mockTestId, 88);
        expect(preview.timeLimitMinutes, 20);

        final page = await repo.loadPagedHistory(kind: 'MOCK_EXAM', page: 1);
        expect(page.totalCount, 12);
        expect(page.totalPages, 2);
        expect(page.hasMore, isTrue);
        expect(page.items.single.attemptId, 777);

        final explanation = await repo.explainQuestion(9001, 1201);
        expect(explanation.questionId, 1201);
        expect(explanation.explanation, contains('Trợ từ'));
        expect(explanation.options.single.isCorrect, isTrue);

        expect(
          client.calls.map((c) => '${c.method} ${c.path}').toList(),
          equals(<String>[
            'PUT ${MockTestApiPaths.saveAnswersBatch(9001)}',
            'GET ${MockTestApiPaths.practiceSets}',
            'GET ${MockTestApiPaths.practiceSetPreview(88)}',
            'GET ${MockTestApiPaths.historyPaged}',
            'POST ${MockTestApiPaths.explainQuestion(9001, 1201)}',
          ]),
        );
      },
    );
  });

  group('MockTestController V2 debounced batch autosave & progress parity', () {
    test(
      'batches answers over 400ms window and flushes before submit; answeredQuestionCount includes structured answers',
      () async {
        final repo = _FakeMockTestV2Repository();
        final container = ProviderContainer(
          overrides: [
            mockTestRepositoryProvider.overrideWithValue(repo),
            userProfileRepositoryProvider.overrideWithValue(
              const _FakeProfileRepo(),
            ),
            analyticsRepositoryProvider.overrideWithValue(
              const _FakeAnalyticsRepo(),
            ),
          ],
        );
        addTearDown(container.dispose);

        await container.read(mockTestControllerProvider.future);
        final controller = container.read(mockTestControllerProvider.notifier);

        expect(controller.selectTest(731), isTrue);
        expect(await controller.startSelectedTest(), isTrue);

        // Answer both single-choice and structured ordering question rapidly.
        expect(controller.selectAnswer(1201, 4402), isTrue);
        expect(
          controller.setOrderingAnswer(1202, const <String>['A', 'B']),
          isTrue,
        );

        final midState = container.read(mockTestControllerProvider).requireValue;
        expect(midState.answeredQuestionCount, 2);
        // Not flushed yet within 400ms debounce window.
        expect(repo.batchCalls, isEmpty);

        // Submit immediately triggers _flushAutosave BEFORE submit().
        final outcome = await controller.submit();
        expect(outcome, MockTestSubmitOutcome.success);
        expect(repo.batchCalls.length, 1);
        expect(repo.batchCalls.single.length, 2);
        expect(repo.events, equals(<String>['batch', 'submit']));

        final explanation = await controller.explainQuestion(1201);
        expect(explanation?.explanation, 'Giải thích mẫu');
      },
    );
  });

  group('MockTest V2 UI parity', () {
    testWidgets('PracticeSetsScreen renders practice sets list from V2 repo', (
      tester,
    ) async {
      final repo = _FakeMockTestV2Repository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            mockTestRepositoryProvider.overrideWithValue(repo),
            userProfileRepositoryProvider.overrideWithValue(
              const _FakeProfileRepo(),
            ),
            jlptCatalogRepositoryProvider.overrideWithValue(
              const _FakeCatalogRepo(),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const PracticeSetsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey<String>('practice_sets_list')), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('practice_set_card_88')), findsOneWidget);
      expect(find.text('Luyện Kanji N3'), findsOneWidget);
    });

    testWidgets(
      'MockTestScreen Ordering question highlights star slot indicator',
      (tester) async {
        final repo = _FakeMockTestV2Repository(orderingStarIndex: 1);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              mockTestRepositoryProvider.overrideWithValue(repo),
              userProfileRepositoryProvider.overrideWithValue(
                const _FakeProfileRepo(),
              ),
              analyticsRepositoryProvider.overrideWithValue(
                const _FakeAnalyticsRepo(),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const MockTestScreen(testId: '731'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(MockTestScreen)),
        );
        final controller = container.read(mockTestControllerProvider.notifier);
        controller.selectTest(731);
        await controller.startSelectedTest();
        controller.showQuestion(1);
        await tester.pumpAndSettle();

        expect(find.textContaining('★'), findsWidgets);
      },
    );
  });
}

class _CallLog {
  const _CallLog(this.method, this.path, this.data, this.query);
  final String method;
  final String path;
  final Object? data;
  final Map<String, dynamic>? query;
}

class _RecordingMockV2ApiClient extends ApiClient {
  _RecordingMockV2ApiClient() : super(Dio(), const ApiErrorMapper());

  final List<_CallLog> calls = <_CallLog>[];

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
    calls.add(_CallLog('GET', path, null, queryParameters));
    if (path == MockTestApiPaths.practiceSets) {
      return _ok(path, <Object?>[
        <String, Object?>{
          'mockTestId': 88,
          'title': 'Luyện Kanji N3',
          'description': 'Bộ đề luyện tập kỹ năng',
          'jlptLevelName': 'N3',
          'examKind': 'PracticeSet',
          'timeLimitMinutes': 20,
          'questionCount': 15,
          'includedSkills': <Object?>['Vocabulary', 'Grammar'],
          'userStatus': 'NOT_STARTED',
        },
      ]);
    }
    if (path == MockTestApiPaths.practiceSetPreview(88)) {
      return _ok(path, <String, Object?>{
        'mockTestId': 88,
        'title': 'Luyện Kanji N3',
        'description': 'Preview set',
        'jlptLevelName': 'N3',
        'timeLimitMinutes': 20,
        'questionCount': 15,
      });
    }
    if (path == MockTestApiPaths.historyPaged) {
      return _ok(path, <String, Object?>{
        'page': 1,
        'pageSize': 10,
        'totalCount': 12,
        'totalPages': 2,
        'items': <Object?>[
          <String, Object?>{
            'attemptId': 777,
            'mockTestId': 731,
            'title': 'N3 Mock 01',
            'jlptLevelName': 'N3',
            'submittedAt': '2026-10-20T10:00:00Z',
            'totalScore': 85,
          },
        ],
      });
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
    calls.add(_CallLog('PUT', path, data, queryParameters));
    return _ok(path, <String, Object?>{});
  }

  @override
  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    calls.add(_CallLog('POST', path, data, queryParameters));
    return _ok(path, <String, Object?>{
      'questionId': 1201,
      'score': 0,
      'maxScore': 1,
      'explanation': 'Trợ từ に được dùng đúng ngữ cảnh.',
      'options': <Object?>[
        <String, Object?>{
          'optionId': 4401,
          'selected': false,
          'isCorrect': true,
          'reason': 'Đúng trợ từ.',
        },
      ],
    });
  }
}

class _FakeMockTestV2Repository
    implements MockTestRepository, MockTestV2Repository {
  _FakeMockTestV2Repository({this.orderingStarIndex = 1});

  final int orderingStarIndex;
  final List<List<MockTestAnswerSubmission>> batchCalls =
      <List<MockTestAnswerSubmission>>[];
  final List<String> events = <String>[];

  static const _summary = LiveMockTestSummary(
    id: 731,
    title: 'N3 Mock Exam',
    description: 'Published mock test',
    jlptLevelName: 'N3',
    timeLimitMinutes: 45,
  );

  @override
  Future<List<LiveMockTestSummary>> loadTestsByLevel(int jlptLevelId) async =>
      const <LiveMockTestSummary>[_summary];

  @override
  Future<LiveMockTestAttempt?> loadActive(int mockTestId) async => null;

  @override
  Future<LiveMockTestAttempt> start(int mockTestId) async => LiveMockTestAttempt(
    id: 9001,
    mockTestId: mockTestId,
    startedAt: DateTime.now().toUtc(),
    timeLimitMinutes: 45,
    previouslyWrongQuestionIds: const <int>[],
    questions: <LiveMockTestQuestion>[
      const LiveMockTestQuestion(
        id: 1201,
        mockTestSectionId: 82,
        sectionTitle: 'Vocabulary',
        sectionOrder: 1,
        order: 1,
        content: 'Chọn đáp án đúng',
        audioUrl: null,
        imageUrl: null,
        options: <LiveMockTestOption>[
          LiveMockTestOption(id: 4401, content: 'A', order: 1),
          LiveMockTestOption(id: 4402, content: 'B', order: 2),
        ],
      ),
      LiveMockTestQuestion(
        id: 1202,
        mockTestSectionId: 82,
        sectionTitle: 'Grammar',
        sectionOrder: 1,
        order: 2,
        questionType: 'Ordering',
        interactionData: <String, Object?>{
          'tokens': <String>['A', 'B', 'C'],
          'starIndex': orderingStarIndex,
        },
        content: 'Sắp xếp câu',
        audioUrl: null,
        imageUrl: null,
        options: const <LiveMockTestOption>[],
      ),
    ],
  );

  @override
  Future<void> saveAnswer(
    int attemptId,
    MockTestAnswerSubmission answer,
  ) async {}

  @override
  Future<void> saveAnswersBatch(
    int attemptId,
    List<MockTestAnswerSubmission> answers,
  ) async {
    events.add('batch');
    batchCalls.add(answers);
  }

  @override
  Future<LiveMockTestResult> submit(
    int attemptId,
    List<MockTestAnswerSubmission> answers,
  ) async {
    events.add('submit');
    return LiveMockTestResult(
      attemptId: attemptId,
      mockTestId: 731,
      status: MockTestAttemptStatus.completed,
      startedAt: DateTime.utc(2026, 10, 19, 8, 30),
      submittedAt: DateTime.utc(2026, 10, 19, 8, 45),
      totalScore: 80,
      wrongQuestionIds: const <int>[],
      sections: const <LiveMockTestSectionResult>[],
    );
  }

  @override
  Future<LiveMockTestResult> finalizeExpired(int attemptId) async =>
      submit(attemptId, const <MockTestAnswerSubmission>[]);

  @override
  Future<LiveMockTestResult> loadResult(int attemptId) async =>
      submit(attemptId, const <MockTestAnswerSubmission>[]);

  @override
  Future<LiveMockTestDetailedResult> loadDetailedResult(int attemptId) async =>
      LiveMockTestDetailedResult(
        attemptId: attemptId,
        mockTestId: 731,
        totalScore: 80,
        questions: const <LiveMockTestQuestionReview>[],
      );

  @override
  Future<List<PracticeSetSummary>> loadPracticeSets({
    int? certificateLevelId,
    String? examKind,
    String? keyword,
    String? status,
  }) async => const <PracticeSetSummary>[
    PracticeSetSummary(
      id: 88,
      title: 'Luyện Kanji N3',
      description: 'Bộ luyện tập Kanji',
      jlptLevelName: 'N3',
      examKind: 'PracticeSet',
      timeLimitMinutes: 20,
      questionCount: 15,
    ),
  ];

  @override
  Future<PracticeSetPreview> loadPracticeSetPreview(int practiceTestId) async =>
      const PracticeSetPreview(
        mockTestId: 88,
        title: 'Luyện Kanji N3',
        description: 'Preview',
        jlptLevelName: 'N3',
        timeLimitMinutes: 20,
        questionCount: 15,
      );

  @override
  Future<MockTestHistoryPage> loadPagedHistory({
    String? kind,
    String? status,
    String? level,
    int page = 1,
    int pageSize = 10,
  }) async => const MockTestHistoryPage();

  @override
  Future<MockQuestionAiExplanation> explainQuestion(
    int attemptId,
    int questionId,
  ) async => MockQuestionAiExplanation(
    questionId: questionId,
    score: 1,
    maxScore: 1,
    explanation: 'Giải thích mẫu',
  );
}

class _FakeProfileRepo implements UserProfileRepository {
  const _FakeProfileRepo();

  @override
  Future<UserProfile> loadProfile() async => const UserProfile(
    userId: 42,
    email: 'learner@example.com',
    firstName: 'Learner',
    lastName: 'QA',
    avatarUrl: null,
    role: 'Learner',
    isEmailVerified: true,
    targetJlptLevelId: 3,
    targetJlptLevelName: 'N3',
    dailyStudyMinutes: 30,
    emailNotificationsEnabled: true,
    systemNotificationsEnabled: true,
  );

  @override
  Future<UserProfile> setJlptGoal({
    required int targetJlptLevelId,
    required int dailyStudyMinutes,
  }) => throw UnimplementedError();

  @override
  Future<UserProfile> updateNotificationSettings({
    required bool emailNotificationsEnabled,
    required bool systemNotificationsEnabled,
  }) => throw UnimplementedError();

  @override
  Future<UserProfile> updateProfile({required String fullName}) =>
      throw UnimplementedError();

  @override
  Future<UserProfile> uploadAvatar(ProfileAvatarUpload upload) =>
      throw UnimplementedError();
}

class _FakeCatalogRepo implements JlptCatalogRepository {
  const _FakeCatalogRepo();

  @override
  Future<List<JlptLevelCatalogItem>> loadLevels() async =>
      const <JlptLevelCatalogItem>[
        JlptLevelCatalogItem(
          id: 3,
          code: 'N3',
          level: JlptLevel.n3,
          sortOrder: 3,
        ),
      ];
}

class _FakeAnalyticsRepo implements AnalyticsRepository {
  const _FakeAnalyticsRepo();

  @override
  Future<LearnerAnalytics> loadLearnerAnalytics() async =>
      const LearnerAnalytics(
        streakDays: 2,
        completedLessons: 4,
        totalLessons: 10,
        skills: <SkillBreakdown>[],
        unavailableSections: <AnalyticsSection>{},
      );
}
