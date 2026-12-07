import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/app/router/app_router.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/widgets/riki_card.dart';
import 'package:rikipath_mobile/features/catalog/application/jlpt_catalog_controller.dart';
import 'package:rikipath_mobile/features/learning/application/learning_path_controller.dart';
import 'package:rikipath_mobile/features/learning/application/standard_roadmap_controller.dart';
import 'package:rikipath_mobile/features/learning/domain/learning_path_repository.dart';
import 'package:rikipath_mobile/features/learning/domain/recommended_learning_path.dart';
import 'package:rikipath_mobile/features/learning/domain/standard_roadmap.dart';
import 'package:rikipath_mobile/features/learning/domain/standard_roadmap_repository.dart';
import 'package:rikipath_mobile/features/placement_test/application/placement_test_controller.dart';
import 'package:rikipath_mobile/features/placement_test/domain/placement_test.dart';
import 'package:rikipath_mobile/features/placement_test/domain/placement_test_repository.dart';
import 'package:rikipath_mobile/features/profile/application/user_profile_controller.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile_repository.dart';

import '../../support/test_auth_session.dart';
import '../../support/test_jlpt_catalog.dart';

void main() {
  testWidgets(
    'Vertical Stage Cards strip hardcoded prefixes, open Stage Detail, and keep next lesson unlocked even when needsReview is true',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final session = createTestAuthSession();
      final router = createAppRouter(
        authSession: session,
        initialLocation: AppRoutes.learnRoadmap,
      );
      addTearDown(() {
        session.dispose();
        router.dispose();
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            standardRoadmapRepositoryProvider.overrideWithValue(
              _StageSyncRoadmapRepository(),
            ),
            placementTestRepositoryProvider.overrideWithValue(
              _ReadyPlacementRepo(),
            ),
            learningPathRepositoryProvider.overrideWithValue(_EmptyPathRepo()),
            jlptCatalogRepositoryProvider.overrideWithValue(
              TestJlptCatalogRepository(),
            ),
            userProfileRepositoryProvider.overrideWithValue(_StubProfileRepo()),
          ],
          child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      // Dynamic stages shown without legacy Sakura/Edo hardcoded names.
      expect(find.byKey(const ValueKey<String>('roadmap_stage_10')), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('roadmap_stage_20')), findsOneWidget);
      expect(find.text('Nền tảng giao tiếp và Hán tự sơ cấp'), findsOneWidget);
      expect(find.text('Bạn đang ở đây'), findsOneWidget);
      expect(find.textContaining('Sakura'), findsNothing);
      expect(find.textContaining('Edo'), findsNothing);

      // Next lesson (8102) remains unlocked even though 8101 has needsReview=true.
      final nextLessonCard = tester.widget<RikiCard>(
        find.byKey(const ValueKey<String>('standard_lesson_8102')),
      );
      expect(nextLessonCard.onTap, isNotNull);
      expect(find.text('Cần ôn lại'), findsWidgets);

      // Navigate into Stage Detail Screen.
      final stageBtn = find.byKey(const ValueKey<String>('stage_detail_btn_10'));
      await tester.dragUntilVisible(
        stageBtn,
        find.byType(ListView).first,
        const Offset(0, -250),
      );
      await tester.pumpAndSettle();
      await tester.tap(stageBtn);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>('stage_detail_view_10')),
        findsOneWidget,
      );
      expect(find.text('Chi tiết chặng học'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('roadmap_checkpoint_901')),
        findsOneWidget,
      );
    },
  );
}

class _StageSyncRoadmapRepository implements StandardRoadmapRepository {
  @override
  Future<StandardRoadmap> load() async => const StandardRoadmap(
    currentStudyLevelId: 101,
    currentStudyLevelName: 'N5',
    targetJlptLevelId: 204,
    targetJlptLevelName: 'N4',
    learningMode: LearningMode.standard,
    totalLessons: 3,
    completedLessons: 1,
    dailyStudyMinutes: 30,
    nextLessonId: 8102,
    lessons: <StandardRoadmapLesson>[],
    stages: <StandardRoadmapStage>[
      StandardRoadmapStage(
        stageId: 10,
        title: 'N5 Chặng 1: Nền tảng giao tiếp và Hán tự sơ cấp',
        levelCode: 'N5',
        sortOrder: 1,
        status: 'InProgress',
        totalLessons: 2,
        completedLessons: 1,
        needsReview: true,
        lessons: <StandardRoadmapLesson>[
          StandardRoadmapLesson(
            lessonId: 8101,
            title: 'Chào hỏi cơ bản',
            sortOrder: 1,
            progressPercent: 100,
            isCompleted: true,
            needsReview: true,
          ),
          StandardRoadmapLesson(
            lessonId: 8102,
            title: 'Giới thiệu bản thân',
            sortOrder: 2,
            progressPercent: 0,
            isCompleted: false,
            isLocked: false,
          ),
        ],
        groupQuiz: RoadmapCheckpoint(
          exerciseId: 901,
          title: 'Kiểm tra cuối chặng 1',
          scope: 'GroupQuiz',
          skillCode: 'VOCABULARY',
          questionCount: 5,
          isUnlocked: true,
          isPassed: false,
          isCompleted: false,
          needsReview: false,
          status: 'Unlocked',
        ),
      ),
      StandardRoadmapStage(
        stageId: 20,
        title: 'Chặng 2 — Hành động hằng ngày và ngữ pháp',
        levelCode: 'N5',
        sortOrder: 2,
        status: 'NotStarted',
        totalLessons: 1,
        completedLessons: 0,
        lessons: <StandardRoadmapLesson>[
          StandardRoadmapLesson(
            lessonId: 8201,
            title: 'Động từ thường dùng',
            sortOrder: 1,
            progressPercent: 0,
            isCompleted: false,
            isLocked: true,
          ),
        ],
      ),
    ],
  );
}

class _ReadyPlacementRepo extends Fake implements PlacementTestRepository {
  @override
  Future<PlacementTestStatus> loadStatus() async => const PlacementTestStatus(
    hasCompletedPlacementTest: false,
    isReadyForLearningPath: false,
  );
}

class _EmptyPathRepo extends Fake implements LearningPathRepository {
  @override
  Future<RecommendedLearningPath?> loadLatest() async => null;
}

class _StubProfileRepo extends Fake implements UserProfileRepository {
  @override
  Future<UserProfile> loadProfile() async => const UserProfile(
    userId: 42,
    email: 'learner@test',
    firstName: 'Test',
    lastName: 'User',
    avatarUrl: null,
    role: 'Learner',
    isEmailVerified: true,
    dailyStudyMinutes: 30,
    currentStudyLevelId: 101,
    currentStudyLevelName: 'N5',
    targetJlptLevelId: 204,
    targetJlptLevelName: 'N4',
    emailNotificationsEnabled: true,
    systemNotificationsEnabled: true,
  );
}
