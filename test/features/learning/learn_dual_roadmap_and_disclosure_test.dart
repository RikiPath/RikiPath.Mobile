import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/app/router/app_router.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/widgets/jlpt_badge.dart';
import 'package:rikipath_mobile/features/catalog/application/jlpt_catalog_controller.dart';
import 'package:rikipath_mobile/features/learning/application/learning_controller.dart';
import 'package:rikipath_mobile/features/learning/application/learning_path_controller.dart';
import 'package:rikipath_mobile/features/learning/application/standard_roadmap_controller.dart';
import 'package:rikipath_mobile/features/learning/domain/learning_path_repository.dart';
import 'package:rikipath_mobile/features/learning/domain/learning_repository.dart';
import 'package:rikipath_mobile/features/learning/domain/learning_snapshot.dart';
import 'package:rikipath_mobile/features/learning/domain/recommended_learning_path.dart';
import 'package:rikipath_mobile/features/learning/domain/standard_roadmap.dart';
import 'package:rikipath_mobile/features/learning/domain/standard_roadmap_repository.dart';
import 'package:rikipath_mobile/features/placement_test/application/placement_test_controller.dart';
import 'package:rikipath_mobile/features/placement_test/domain/placement_test.dart';
import 'package:rikipath_mobile/features/placement_test/domain/placement_test_repository.dart';
import 'package:rikipath_mobile/features/profile/application/user_profile_controller.dart';
import 'package:rikipath_mobile/features/profile/domain/learner_setup_state.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile_repository.dart';

import '../../support/test_auth_session.dart';
import '../../support/test_jlpt_catalog.dart';

void main() {
  testWidgets(
    'Learn -> Lộ trình exposes both Lộ trình hệ thống đề xuất and Lộ trình AI without overflow at 320dp or 2.0x textScale',
    (tester) async {
      final profileRepo = _DualProfileRepo();
      for (final scenario in <(Size, double)>[
        (const Size(390, 844), 1.0),
        (const Size(320, 700), 1.0),
        (const Size(360, 780), 2.0),
      ]) {
        await _pumpLearnDual(
          tester,
          viewportSize: scenario.$1,
          textScale: scenario.$2,
          profileRepo: profileRepo,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        expect(
          find.byKey(const ValueKey<String>('learn_roadmap_mode_switcher')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('learn_roadmap_mode_standard')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('learn_roadmap_mode_ai')),
          findsOneWidget,
        );

        // Starts in AI roadmap since activePath is present.
        expect(
          find.byKey(const PageStorageKey('learning_personalized_roadmap')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);

        // Switch to Lộ trình hệ thống đề xuất right inside /learn.
        await tester.tap(
          find.byKey(const ValueKey<String>('learn_roadmap_mode_standard')),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        expect(
          find.byKey(const ValueKey<String>('standard_roadmap_summary')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('roadmap_stage_10')),
          findsOneWidget,
        );
        expect(profileRepo.switchedModes, contains(LearningMode.standard));

        // Switch back to Lộ trình AI.
        await tester.tap(
          find.byKey(const ValueKey<String>('learn_roadmap_mode_ai')),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          find.byKey(const PageStorageKey('learning_personalized_roadmap')),
          findsOneWidget,
        );
      }
    },
  );

  testWidgets(
    'RikiDisclosure avoids duplicate Bài X – Bài X titles and survives jump-to-current and filter transitions without TickerProvider crash',
    (tester) async {
      await _pumpLearnDual(
        tester,
        viewportSize: const Size(390, 844),
        textScale: 1.0,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Multiple [N5-1] lessons in a group no longer render "Bài 1 – Bài 1".
      expect(find.textContaining('Bài 1 – Bài 1'), findsNothing);
      expect(find.textContaining('Mục 1–10'), findsWidgets);

      // Scroll down to trigger floating 'Tới bài đang học' button.
      final scroller = find.byKey(
        const PageStorageKey('learning_personalized_roadmap'),
      );
      await tester.drag(scroller, const Offset(0, -600));
      await tester.pumpAndSettle();

      // Tap 'Tới bài đang học' multiple times (previously bumped _groupEpoch and crashed AnimatedSize).
      final jumpBtn = find.byKey(
        const ValueKey<String>('roadmap_jump_to_current'),
      );
      expect(jumpBtn, findsOneWidget);
      await tester.tap(jumpBtn);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Expand/collapse disclosure headers rapidly & switch filters / stage tabs.
      final group0 = find.byKey(const ValueKey<String>('roadmap_group_1_0'));
      await tester.dragUntilVisible(
        group0,
        scroller,
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      await tester.tap(group0);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(group0);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final todoFilter = find.byKey(const ValueKey<String>('roadmap_filter_todo'));
      await tester.dragUntilVisible(todoFilter, scroller, const Offset(0, 200));
      await tester.pumpAndSettle();
      await tester.tap(todoFilter);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('roadmap_filter_all')));
      await tester.pumpAndSettle();
      final stageTab0 = find.byKey(const ValueKey<String>('roadmap_stage_tab_0'));
      await tester.ensureVisible(stageTab0);
      await tester.pumpAndSettle();
      await tester.tap(stageTab0);
      await tester.pumpAndSettle();
      final stageTab1 = find.byKey(const ValueKey<String>('roadmap_stage_tab_1'));
      await tester.ensureVisible(stageTab1);
      await tester.pumpAndSettle();
      await tester.tap(stageTab1);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _pumpLearnDual(
  WidgetTester tester, {
  required Size viewportSize,
  required double textScale,
  _DualProfileRepo? profileRepo,
}) async {
  tester.view.physicalSize = viewportSize;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final session = createTestAuthSession(userId: 42);
  final router = createAppRouter(
    authSession: session,
    initialLocation: AppRoutes.learn,
  );
  addTearDown(() {
    session.dispose();
    router.dispose();
  });

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        learningRepositoryProvider.overrideWithValue(_LongCatalogRepo()),
        learningPathRepositoryProvider.overrideWithValue(_LongAiPathRepo()),
        standardRoadmapRepositoryProvider.overrideWithValue(
          _DualStandardRoadmapRepo(),
        ),
        placementTestRepositoryProvider.overrideWithValue(
          _ReadyPlacementRepo(),
        ),
        jlptCatalogRepositoryProvider.overrideWithValue(
          TestJlptCatalogRepository(),
        ),
        userProfileRepositoryProvider.overrideWithValue(
          profileRepo ?? _DualProfileRepo(),
        ),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    ),
  );
}

class _LongAiPathRepo extends Fake implements LearningPathRepository {
  RecommendedLearningPath _buildPath() {
    final days = <RecommendedLearningDay>[];
    var id = 1001;
    // Stage 1: Day 1..30 (1 lesson per day -> 30 completed)
    for (var d = 1; d <= 30; d++) {
      days.add(
        RecommendedLearningDay(
          day: d,
          title: 'Ngày $d',
          focus: 'Nền tảng',
          lessons: <RecommendedLesson>[
            RecommendedLesson(lessonId: id, title: '[N5-1] Bài nền tảng $d'),
          ],
        ),
      );
      id++;
    }
    // Stage 2: Day 31..55 (25 lessons -> triggers grouping into Mục 1–10, 11–20, 21–25)
    // First 15 share [N5-1], next 10 share [N5-4]; lesson 5 (id 1036) is uncompleted!
    for (var d = 31; d <= 55; d++) {
      final code = d <= 45 ? 'N5-1' : 'N5-4';
      days.add(
        RecommendedLearningDay(
          day: d,
          title: 'Ngày $d',
          focus: 'Phát triển kỹ năng',
          lessons: <RecommendedLesson>[
            RecommendedLesson(lessonId: id, title: '[$code] Từ vựng $d'),
          ],
        ),
      );
      id++;
    }
    return RecommendedLearningPath(
      userId: 42,
      generatedAt: DateTime.utc(2026, 12, 1),
      summary: 'Lộ trình cá nhân hóa đã xác nhận',
      strengths: const <String>['Từ vựng'],
      weaknesses: const <String>['Ngữ pháp'],
      feasibility: 'Khả thi',
      isExamDateRealistic: true,
      recommendedStudyDays: 55,
      focusTopics: const <String>['Giao tiếp'],
      dailySchedules: days,
      phases: const <LearningPathPhase>[
        LearningPathPhase(
          title: 'Nền tảng cơ bản',
          focus: 'Làm quen bảng chữ',
          startDay: 1,
          endDay: 30,
        ),
        LearningPathPhase(
          title: 'Phát triển kỹ năng và vận dụng',
          focus: 'Nâng dần độ khó',
          startDay: 31,
          endDay: 200,
        ),
      ],
      startingJlptLevelId: 101,
      targetJlptLevelId: 204,
      pathId: 77,
      version: 1,
      status: LearningPathStatus.active,
    );
  }

  @override
  Future<RecommendedLearningPath?> loadLatest() async => _buildPath();
}

class _LongCatalogRepo implements LearningRepository {
  @override
  Future<LearningSnapshot> loadLearningSnapshot({
    required int certificateLevelId,
  }) async {
    final lessons = <LearningLessonSummary>[];
    for (var id = 1001; id <= 1055; id++) {
      // Mark 1001..1045 completed, 1046..1055 incomplete so Stage 2 group 1 has mixed done/todo.
      final completed = id <= 1045;
      lessons.add(
        LearningLessonSummary(
          lessonId: id,
          title: 'Bài $id',
          description: '',
          sortOrder: id - 1000,
          languageSkillId: 1,
          languageSkillName: 'Từ vựng',
          progressPercent: completed ? 100 : 0,
          resumePositionSeconds: 0,
          isCompleted: completed,
        ),
      );
    }
    return LearningSnapshot(
      initials: 'LA',
      jlptTarget: JlptLevel.n4,
      streakDays: 1,
      hasUnreadNotifications: false,
      examDateLabel: '',
      overallProgress: 0.7,
      completedLessons: 45,
      totalLessons: 55,
      completedChapters: 1,
      totalChapters: 2,
      metrics: const <LearningMetric>[],
      currentLesson: const CurrentLessonSummary(
        routeId: '1046',
        chapterNumber: 2,
        lessonNumber: 1,
        title: 'Bài hiện tại',
        category: 'Từ vựng',
        pattern: '',
        durationMinutes: 15,
        progress: 0,
      ),
      sections: const <LearningSectionSummary>[],
      chapters: const <RoadmapChapter>[],
      skillProgress: const <LearningSkillProgress>[],
      certificateLevelId: certificateLevelId,
      lessons: lessons,
    );
  }
}

class _DualStandardRoadmapRepo implements StandardRoadmapRepository {
  @override
  Future<StandardRoadmap> load() async => const StandardRoadmap(
    currentStudyLevelId: 101,
    currentStudyLevelName: 'N5',
    targetJlptLevelId: 204,
    targetJlptLevelName: 'N4',
    learningMode: LearningMode.standard,
    totalLessons: 2,
    completedLessons: 1,
    dailyStudyMinutes: 30,
    nextLessonId: 502,
    lessons: <StandardRoadmapLesson>[],
    stages: <StandardRoadmapStage>[
      StandardRoadmapStage(
        stageId: 10,
        title: 'Nền tảng N5',
        levelCode: 'N5',
        sortOrder: 1,
        status: 'InProgress',
        totalLessons: 2,
        completedLessons: 1,
        lessons: <StandardRoadmapLesson>[
          StandardRoadmapLesson(
            lessonId: 501,
            title: 'Bảng chữ cái',
            sortOrder: 1,
            progressPercent: 100,
            isCompleted: true,
          ),
          StandardRoadmapLesson(
            lessonId: 502,
            title: 'Chào hỏi hằng ngày',
            sortOrder: 2,
            progressPercent: 0,
            isCompleted: false,
          ),
        ],
      ),
    ],
  );
}

class _ReadyPlacementRepo extends Fake implements PlacementTestRepository {
  @override
  Future<PlacementTestStatus> loadStatus() async => const PlacementTestStatus(
    hasCompletedPlacementTest: true,
    isReadyForLearningPath: true,
    placementDecision: PlacementDecision.completed,
    targetJlptLevelId: 204,
  );
}

class _DualProfileRepo extends Fake
    implements UserProfileRepository, LearnerSetupStateRepository {
  final List<LearningMode> switchedModes = <LearningMode>[];
  LearningMode _mode = LearningMode.aiPersonalized;

  UserProfile _buildProfile() => UserProfile(
    userId: 42,
    email: 'learner@test',
    firstName: 'Test',
    lastName: 'User',
    avatarUrl: null,
    role: 'Learner',
    isEmailVerified: true,
    currentStudyLevelId: 101,
    currentStudyLevelName: 'N5',
    targetJlptLevelId: 204,
    targetJlptLevelName: 'N4',
    learningMode: _mode,
    placementDecision: PlacementDecision.completed,
    dailyStudyMinutes: 30,
    emailNotificationsEnabled: true,
    systemNotificationsEnabled: true,
  );

  @override
  Future<UserProfile> loadProfile() async => _buildProfile();

  @override
  Future<LearnerSetupState> loadSetupState() async => LearnerSetupState(
    onboardingCompleted: true,
    hasConfirmedGoal: true,
    targetJlptLevelId: 204,
    targetJlptLevelName: 'N4',
    startingJlptLevelId: 101,
    startingJlptLevelName: 'N5',
    dailyStudyMinutes: 30,
    hasValidExamDate: false,
    learningGoalVersion: 1,
    placementStatus: 'Completed',
    placementDecision: 'Completed',
    hasActivePlacementAttempt: false,
    hasPendingPlacementSubmission: false,
    hasValidCompletedPlacement: true,
    latestPlacementIsComprehensive: true,
    placementCompatibilityStatus: 'Compatible',
    isPlacementExplicitlySkipped: false,
    placementQuotaInitialized: true,
    placementAttemptLimit: 3,
    placementAttemptsStarted: 1,
    placementAttemptsRemaining: 2,
    placementCanStart: true,
    standardRoadmapEligible: true,
    aiRoadmapEligible: true,
    hasInitializedRoadmap: true,
    aiRoadmapState: 'Active',
    hasActiveAiRoadmap: true,
    activeAiRoadmapMatchesGoal: true,
    activeAiRoadmapId: 77,
    activeAiRoadmapTargetLevelId: 204,
    hasDraftAiRoadmapPreview: false,
    activeRoadmapType: _mode == LearningMode.standard
        ? 'STANDARD'
        : 'AI_PERSONALIZED',
    hasAnyValidRoadmap: true,
    setupStage: 'Ready',
    nextAction: 'Study',
    hasValidRoadmapProgress: true,
    roadmapCompletedLessons: 45,
    roadmapTotalLessons: 55,
    roadmapCompletionPercent: 81.8,
  );

  @override
  Future<void> setRoadmapMode({required LearningMode mode}) async {
    _mode = mode;
    switchedModes.add(mode);
  }
}
