import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/api_error.dart';
import 'package:rikipath_mobile/core/widgets/jlpt_badge.dart';
import 'package:rikipath_mobile/features/auth/application/auth_session_controller.dart';
import 'package:rikipath_mobile/features/home/application/sidebar_counters_controller.dart';
import 'package:rikipath_mobile/features/home/data/sidebar_counters_repository.dart';
import 'package:rikipath_mobile/features/home/domain/sidebar_counters.dart';
import 'package:rikipath_mobile/features/learning/application/learning_controller.dart';
import 'package:rikipath_mobile/features/learning/application/learning_path_controller.dart';
import 'package:rikipath_mobile/features/learning/application/lesson_controller.dart';
import 'package:rikipath_mobile/features/learning/application/lesson_practice_controller.dart';
import 'package:rikipath_mobile/features/learning/application/standard_roadmap_controller.dart';
import 'package:rikipath_mobile/features/learning/domain/learning_path_repository.dart';
import 'package:rikipath_mobile/features/learning/domain/learning_repository.dart';
import 'package:rikipath_mobile/features/learning/domain/lesson.dart';
import 'package:rikipath_mobile/features/learning/domain/lesson_practice.dart';
import 'package:rikipath_mobile/features/learning/domain/lesson_repository.dart';
import 'package:rikipath_mobile/features/learning/domain/recommended_learning_path.dart';
import 'package:rikipath_mobile/features/learning/domain/standard_roadmap_repository.dart';
import 'package:rikipath_mobile/features/learning/presentation/lesson_screen.dart';
import 'package:rikipath_mobile/features/practice/application/daily_review_controller.dart';
import 'package:rikipath_mobile/features/practice/domain/daily_review_repository.dart';
import 'package:rikipath_mobile/features/practice/domain/srs_v2.dart';
import 'package:rikipath_mobile/features/subscriptions/application/subscription_controller.dart';
import 'package:rikipath_mobile/features/subscriptions/data/subscription_repository.dart';
import 'package:rikipath_mobile/features/subscriptions/domain/subscription_models.dart';
import 'package:rikipath_mobile/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/test_auth_session.dart';

void main() {
  testWidgets(
    'UnifiedLessonPlayer runs linear flow (Mở bài -> Học kiến thức -> Kiểm tra nhanh -> Kết quả & Bài tiếp theo), persists resume page, unlocks at 0%, and supports opt-in wrong-answer SRS batch enroll',
    (tester) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues(<String, Object>{});

      final lessonRepo = _UnifiedFakeLessonRepo();
      final practiceRepo = _V2FakePracticeRepo();

      await tester.pumpWidget(
        _wrapPlayer(
          lessonRepo: lessonRepo,
          practiceRepo: practiceRepo,
          accessStatus: const StudyAccessStatus(
            active: true,
            planName: 'Gói Tự học',
            speaking: false,
            writing: false,
            aiGradingUsesRemaining: 0,
            speakingUsesRemaining: 0,
            writingUsesRemaining: 0,
            learningPathUsesRemaining: 0,
            features: <FeatureEntitlement>[
              FeatureEntitlement(
                code: 'LESSONS_CONTENT',
                name: 'Nội dung bài học',
                allowed: true,
              ),
            ],
            purchases: <PurchasedSubscriptionRecord>[],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Step 1: Mở bài
      expect(
        find.byKey(const ValueKey<String>('unified_step_intro')),
        findsOneWidget,
      );
      expect(find.text('Bắt đầu học'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey<String>('unified_next_button')));
      await tester.pumpAndSettle();

      // Step 2 Page 0: Reading/Listening Audio + Content
      expect(
        find.byKey(const ValueKey<String>('unified_step_knowledge')),
        findsOneWidget,
      );
      expect(lessonRepo.interactedLessonIds, contains(8101));
      expect(
        find.byKey(const ValueKey<String>('lesson_listening_audio_player')),
        findsOneWidget,
      );

      // Advance to Vocabulary page (page 1)
      await tester.tap(find.byKey(const ValueKey<String>('unified_next_button')));
      await tester.pumpAndSettle();
      expect(find.text('食べる'), findsOneWidget);
      expect(find.text('毎日りんごを食べます。'), findsOneWidget);

      // Previous button returns to page 0, then Next goes back forward
      await tester.tap(find.byKey(const ValueKey<String>('unified_prev_button')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('lesson_listening_audio_player')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey<String>('unified_next_button')));
      await tester.pumpAndSettle();

      // Advance to Kanji page (page 2): Hán Việt, On/Kun, strokes
      await tester.tap(find.byKey(const ValueKey<String>('unified_next_button')));
      await tester.pumpAndSettle();
      expect(find.text('食'), findsOneWidget);
      expect(find.textContaining('THỰC'), findsOneWidget);
      expect(find.textContaining('Số nét: 9'), findsOneWidget);

      // Saved resume position updated to page 2
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('lesson_resume_42_8101'), 2);

      // Advance to Grammar page (page 3): structure + usage + example
      await tester.tap(find.byKey(const ValueKey<String>('unified_next_button')));
      await tester.pumpAndSettle();
      expect(find.text('〜てみる'), findsOneWidget);
      expect(find.textContaining('Vて + みる'), findsOneWidget);

      // Last knowledge page transitions via 'Sang kiểm tra nhanh'
      await tester.tap(find.byKey(const ValueKey<String>('unified_next_button')));
      await tester.pumpAndSettle();

      // Step 3: Kiểm tra nhanh (V2 quiz)
      expect(lessonRepo.completedLessonIds, contains('8101'));
      expect(
        find.byKey(const ValueKey<String>('unified_step_quiz')),
        findsOneWidget,
      );
      expect(practiceRepo.v2StartCalls, 1);

      await tester.tap(find.byKey(const ValueKey<String>('quiz_option_1001_1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('unified_next_button')));
      await tester.pumpAndSettle();

      // Step 4: Result at 0% STILL unlocks Bài tiếp theo + renders wrong-answer SRS suggestions
      expect(practiceRepo.v2SubmitCalls, 1);
      expect(
        find.byKey(const ValueKey<String>('unified_step_result')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('unified_next_lesson_button')),
        findsOneWidget,
      );
      expect(find.text('Từ câu làm sai'), findsOneWidget);

      // User must opt in; zero auto-enroll until button tap
      expect(lessonRepo.batchEnrolled.length, 0);
      final batchBtn = find.byKey(
        const ValueKey<String>('lesson_srs_enroll_batch_8101'),
      );
      await tester.ensureVisible(batchBtn);
      await tester.tap(batchBtn);
      await tester.pumpAndSettle();
      expect(lessonRepo.batchEnrolled.length, 1);
      expect(lessonRepo.batchEnrolled.single.frontText, '食べる');
    },
  );

  testWidgets(
    'UnifiedLessonPlayer resumes directly into saved knowledge step page from SharedPreferences',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'lesson_resume_42_8101': 2,
      });

      await tester.pumpWidget(
        _wrapPlayer(
          lessonRepo: _UnifiedFakeLessonRepo(),
          practiceRepo: _V2FakePracticeRepo(),
        ),
      );
      await tester.pumpAndSettle();

      // Restored directly onto Kanji page (index 2) from SharedPreferences
      expect(
        find.byKey(const ValueKey<String>('unified_step_knowledge')),
        findsOneWidget,
      );
      expect(find.textContaining('THỰC'), findsOneWidget);
      expect(find.textContaining('Số nét: 9'), findsOneWidget);
    },
  );

  testWidgets(
    'SELF_STUDY_PACKAGE_REQUIRED renders shared FeatureLockedView on LessonScreen',
    (tester) async {
      await tester.pumpWidget(
        _wrapPlayer(
          lessonRepo: _UnifiedFakeLessonRepo(
            loadError: const ForbiddenError(
              errorCode: 'SELF_STUDY_PACKAGE_REQUIRED',
              message: 'Cần kích hoạt gói tự học để mở bài này.',
            ),
          ),
          practiceRepo: _V2FakePracticeRepo(),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>('lesson_subscription_locked_view')),
        findsOneWidget,
      );
      expect(find.text('Xem gói học'), findsOneWidget);
    },
  );
}

Widget _wrapPlayer({
  required _UnifiedFakeLessonRepo lessonRepo,
  required _V2FakePracticeRepo practiceRepo,
  StudyAccessStatus? accessStatus,
}) {
  final session = createTestAuthSession(userId: 42);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const LessonScreen(
          lessonId: '8101',
          sourceMode: 'standard',
          stageId: 10,
        ),
      ),
      GoRoute(
        path: AppRoutes.profileSubscriptions,
        builder: (context, state) => const Scaffold(body: Text('Plans')),
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      authSessionControllerProvider.overrideWith((_) => session),
      lessonRepositoryProvider.overrideWithValue(lessonRepo),
      lessonPracticeRepositoryProvider.overrideWithValue(practiceRepo),
      subscriptionRepositoryProvider.overrideWithValue(
        _StubSubRepo(accessStatus),
      ),
      dailyReviewRepositoryProvider.overrideWithValue(_StubSrsRepo()),
      standardRoadmapRepositoryProvider.overrideWithValue(_StubRoadmapRepo()),
      learningPathRepositoryProvider.overrideWithValue(_StubPathRepo()),
      learningRepositoryProvider.overrideWithValue(_StubLearningRepo()),
      sidebarCountersRepositoryProvider.overrideWithValue(_StubSidebarRepo()),
    ],
    child: MaterialApp.router(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('vi'),
      routerConfig: router,
    ),
  );
}

class _UnifiedFakeLessonRepo
    implements
        LessonRepository,
        LessonSrsSuggestionsRepository,
        LessonUnifiedSyncRepository {
  _UnifiedFakeLessonRepo({this.loadError});

  final Object? loadError;
  final List<int> interactedLessonIds = <int>[];
  final List<String> completedLessonIds = <String>[];
  final List<LessonSrsSuggestion> batchEnrolled = <LessonSrsSuggestion>[];

  Lesson _buildLesson() => Lesson(
    routeId: '8101',
    remoteLessonId: 8101,
    title: 'Bài 1: Động từ ăn uống',
    focus: 'Vocabulary',
    level: JlptLevel.n5,
    category: 'Listening',
    curriculum: 'JLPT N5',
    chapterNumber: 1,
    lessonNumber: 1,
    durationSeconds: 300,
    objective: 'Đoạn hội thoại và từ vựng liên quan đến bữa ăn hằng ngày.',
    audioUrl: Uri.parse('https://cdn.rikipath.test/audio/lesson8101.mp3'),
    parts: const <LessonPart>[],
    vocabulary: const <LessonVocabularyItem>[
      LessonVocabularyItem(
        vocabularyId: 7001,
        word: '食べる',
        reading: 'たべる',
        meaning: 'Ăn',
        exampleSentence: '毎日りんごを食べます。',
        exampleSentenceMeaning: 'Mỗi ngày tôi đều ăn táo.',
        isSaved: false,
      ),
    ],
    kanji: const <LessonKanjiItem>[
      LessonKanjiItem(
        kanjiId: 9001,
        character: '食',
        meaning: 'Ăn, thực phẩm',
        sinoVietnamese: 'THỰC',
        onYomi: 'ショク',
        kunYomi: 'た.べる',
        strokeCount: 9,
        isSaved: false,
      ),
    ],
    detailVocabularyCount: 1,
    videoVocabularyCount: 0,
    relatedGrammar: const <LessonRelatedGrammar>[
      LessonRelatedGrammar(
        grammarPatternId: 6001,
        number: 1,
        title: '〜てみる',
        structure: 'Vて + みる',
        description: 'Thử làm một hành động nào đó.',
        exampleSentence: '日本料理を食べてみます。',
        exampleSentenceMeaning: 'Tôi sẽ thử ăn món Nhật.',
      ),
    ],
    article: const LessonArticle(
      formulas: <String>[],
      meaning: '',
      usageSteps: <String>[],
      examples: <LessonExample>[],
      importantNotes: <String>[],
    ),
    progress: const LessonProgress(
      progressPercent: 0,
      resumePositionSeconds: 0,
      isCompleted: false,
    ),
    availability: LessonAvailability.available,
    noteCount: 0,
    streakDays: 1,
    detailXp: 0,
    completionXp: 0,
    masteryItems: const <LessonMasteryItem>[],
    mediaSource: const LessonMediaSource.none(),
    nextLesson: const LessonLink(
      routeId: '8102',
      lessonNumber: 2,
      title: 'Bài 2: Mua sắm',
      subtitle: 'Hội thoại cửa hàng',
      durationMinutes: 10,
      level: JlptLevel.n5,
    ),
  );

  @override
  Future<Lesson> loadLesson(String routeId) async {
    if (loadError != null) throw loadError!;
    return _buildLesson();
  }

  @override
  Future<Lesson> loadLessonForSource(
    String routeId, {
    String? sourceMode,
  }) async => loadLesson(routeId);

  @override
  Future<LessonProgress> completeLesson({required String routeId}) async {
    completedLessonIds.add(routeId);
    return const LessonProgress(
      progressPercent: 100,
      resumePositionSeconds: 0,
      isCompleted: true,
    );
  }

  @override
  Future<LessonProgress> completeLessonForSource(
    String routeId, {
    String? sourceMode,
  }) => completeLesson(routeId: routeId);

  @override
  Future<LessonProgress> updatePlaybackPosition({
    required String routeId,
    required int positionSeconds,
    required int durationSeconds,
  }) async => const LessonProgress(
    progressPercent: 50,
    resumePositionSeconds: 0,
    isCompleted: false,
  );

  @override
  Future<void> recordInteraction(int lessonId) async {
    interactedLessonIds.add(lessonId);
  }

  @override
  Future<List<LessonSrsSuggestion>> loadSrsSuggestions(int lessonId) async =>
      const <LessonSrsSuggestion>[
        LessonSrsSuggestion(
          suggestedKey: 'vocab_7001',
          cardType: 'Vocabulary',
          sourceType: 'Lesson',
          lessonId: 8101,
          vocabularyId: 7001,
          frontText: '食べる',
          backText: 'Ăn',
          reading: 'たべる',
          meaning: 'Ăn',
          alreadyEnrolled: false,
        ),
      ];

  @override
  Future<void> enrollSrsSuggestion(LessonSrsSuggestion suggestion) async {}

  @override
  Future<void> enrollSrsSuggestionsBatch(
    List<LessonSrsSuggestion> suggestions,
  ) async {
    batchEnrolled.addAll(suggestions);
  }
}

class _V2FakePracticeRepo
    implements LessonPracticeRepository, LessonPracticeV2Repository {
  int v2StartCalls = 0;
  int v2SubmitCalls = 0;

  @override
  Future<List<LessonPracticeExercise>> loadForLesson(int lessonId) async =>
      loadForLessonV2(lessonId);

  @override
  Future<List<LessonPracticeExercise>> loadForLessonV2(int lessonId) async =>
      const <LessonPracticeExercise>[
        LessonPracticeExercise(
          id: 500,
          lessonId: 8101,
          title: 'Kiểm tra nhanh Bài 1',
          questionCount: 1,
          passingScorePercent: 70,
        ),
      ];

  @override
  Future<LessonPracticeAttempt> start(int exerciseId) => startV2(exerciseId);

  @override
  Future<LessonPracticeAttempt> startV2(
    int exerciseId, {
    bool fromCatalog = false,
    String? skill,
  }) async {
    v2StartCalls++;
    return const LessonPracticeAttempt(
      attemptId: 9001,
      exerciseId: 500,
      title: 'Kiểm tra nhanh Bài 1',
      questions: <LessonPracticeQuestion>[
        LessonPracticeQuestion(
          id: 1001,
          text: 'Nghĩa của 食べる là gì?',
          options: <LessonPracticeOption>[
            LessonPracticeOption(id: 1, text: 'Ngủ'),
            LessonPracticeOption(id: 2, text: 'Ăn'),
          ],
        ),
      ],
      savedOptionIds: <int, int>{},
      savedTextAnswers: <int, String>{},
    );
  }

  @override
  Future<LessonPracticeResult> submit({
    required int attemptId,
    required Map<int, int> selectedOptionIds,
    required Map<int, String> textAnswers,
  }) => submitV2(
    attemptId: attemptId,
    selectedOptionIds: selectedOptionIds,
    textAnswers: textAnswers,
  );

  @override
  Future<LessonPracticeResult> submitV2({
    required int attemptId,
    required Map<int, int> selectedOptionIds,
    required Map<int, String> textAnswers,
  }) async {
    v2SubmitCalls++;
    return const LessonPracticeResult(
      attemptId: 9001,
      scorePercent: 0,
      correctCount: 0,
      gradedQuestions: 1,
      totalQuestions: 1,
      passed: false,
      needsReview: true,
      questionResults: <LessonPracticeQuestionResult>[
        LessonPracticeQuestionResult(
          questionId: 1001,
          questionText: 'Nghĩa của 食べる là gì?',
          isCorrect: false,
          selectedOptionText: 'Ngủ',
          correctOptionText: 'Ăn',
          explanation: '食べる nghĩa là ăn.',
        ),
      ],
      reviewVocabularySuggestions: <LessonSrsSuggestion>[
        LessonSrsSuggestion(
          suggestedKey: 'vocab_7001',
          cardType: 'Vocabulary',
          sourceType: 'QuizMistake',
          lessonId: 8101,
          vocabularyId: 7001,
          frontText: '食べる',
          backText: 'Ăn',
          reading: 'たべる',
          meaning: 'Ăn',
        ),
      ],
      progression: LessonPracticeProgression(
        milestone: 'lesson_completed',
        nextLessonId: 8102,
        nextLessonTitle: 'Bài 2: Mua sắm',
      ),
    );
  }
}

class _StubSubRepo implements SubscriptionRepository {
  _StubSubRepo(this._access);

  final StudyAccessStatus? _access;

  @override
  Future<String> checkPurchaseStatus(int purchaseId) async => 'Paid';

  @override
  Future<StudyAccessStatus> fetchMyAccess() async =>
      _access ??
      const StudyAccessStatus(
        active: true,
        speaking: false,
        writing: false,
        aiGradingUsesRemaining: 0,
        speakingUsesRemaining: 0,
        writingUsesRemaining: 0,
        learningPathUsesRemaining: 0,
        purchases: <PurchasedSubscriptionRecord>[],
      );

  @override
  Future<List<SubscriptionPlanOffer>> fetchPlans() async =>
      const <SubscriptionPlanOffer>[];

  @override
  Future<SubscriptionCheckoutResult> purchasePlan(int planId) async =>
      const SubscriptionCheckoutResult(purchaseId: 1, checkoutUrl: '');
}

class _StubSrsRepo extends Fake
    implements DailyReviewRepository, SrsV2Repository {
  @override
  Future<SrsSummary> loadSummary() async => const SrsSummary();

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

class _StubRoadmapRepo extends Fake implements StandardRoadmapRepository {}

class _StubPathRepo extends Fake implements LearningPathRepository {
  @override
  Future<RecommendedLearningPath?> loadLatest() async => null;
}

class _StubLearningRepo extends Fake implements LearningRepository {}

class _StubSidebarRepo implements SidebarCountersRepository {
  @override
  Future<SidebarCountersSnapshot> loadMyCounters() async =>
      const SidebarCountersSnapshot();
}
