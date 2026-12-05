import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rikipath_mobile/app/router/app_router.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/widgets/riki_toast_host.dart';
import 'package:rikipath_mobile/features/analytics/application/analytics_controller.dart';
import 'package:rikipath_mobile/features/analytics/domain/analytics_repository.dart';
import 'package:rikipath_mobile/features/analytics/domain/learner_analytics.dart';
import 'package:rikipath_mobile/features/auth/application/auth_session_controller.dart';
import 'package:rikipath_mobile/features/calendar/application/learner_calendar_controller.dart';
import 'package:rikipath_mobile/features/calendar/domain/sakura_calendar_models.dart';
import 'package:rikipath_mobile/features/calendar/presentation/learner_calendar_screen.dart';
import 'package:rikipath_mobile/features/cohorts/application/cohort_controller.dart';
import 'package:rikipath_mobile/features/cohorts/domain/cohort_operations.dart';
import 'package:rikipath_mobile/features/cohorts/domain/study_cohort.dart';
import 'package:rikipath_mobile/features/cohorts/presentation/learner_cohorts_screen.dart';
import 'package:rikipath_mobile/features/cohorts/presentation/learner_homework_hub_screen.dart';
import 'package:rikipath_mobile/features/cohorts/presentation/learner_my_courses_screen.dart';
import 'package:rikipath_mobile/features/cohorts/presentation/widgets/cohort_summary_facts.dart';
import 'package:rikipath_mobile/features/home/application/home_controller.dart';
import 'package:rikipath_mobile/features/home/application/sidebar_counters_controller.dart';
import 'package:rikipath_mobile/features/home/data/fixture_home_repository.dart';
import 'package:rikipath_mobile/features/home/data/sidebar_counters_repository.dart';
import 'package:rikipath_mobile/features/home/domain/sidebar_counters.dart';
import 'package:rikipath_mobile/features/learning/application/learning_controller.dart';
import 'package:rikipath_mobile/features/learning/data/fixture_learning_repository.dart';
import 'package:rikipath_mobile/features/meeting/application/upcoming_meeting_provider.dart';
import 'package:rikipath_mobile/features/meeting/domain/meeting_models.dart';
import 'package:rikipath_mobile/features/meeting/domain/upcoming_meeting.dart';
import 'package:rikipath_mobile/features/mentor/application/learner_mentor_controller.dart';
import 'package:rikipath_mobile/features/mentor/data/learner_mentor_dtos.dart';
import 'package:rikipath_mobile/features/mentor/domain/learner_mentor_meeting.dart';
import 'package:rikipath_mobile/features/mentor/domain/learner_mentor_repository.dart';
import 'package:rikipath_mobile/features/mentor/presentation/learner_mentor_discovery_screen.dart';
import 'package:rikipath_mobile/features/mentor/presentation/learner_mentor_profile_screen.dart';
import 'package:rikipath_mobile/features/notifications/application/notification_controller.dart';
import 'package:rikipath_mobile/features/notifications/domain/app_notification.dart';
import 'package:rikipath_mobile/features/notifications/domain/notification_repository.dart';
import 'package:rikipath_mobile/features/practice/application/demo_practice_controller.dart';
import 'package:rikipath_mobile/features/practice/domain/demo_practice.dart';
import 'package:rikipath_mobile/features/practice/domain/practice_session_repository.dart';
import 'package:rikipath_mobile/features/teacher_learning/presentation/teacher_learning_overview_screen.dart';

import '../../support/test_auth_session.dart';

void main() {
  group('Teacher Learning DTOs', () {
    test('BookableMentorDto parses ratings, experience, recruiting counts and defaults', () {
      final full = BookableMentorDto.fromJson(const <String, Object?>{
        'mentorId': 21,
        'name': 'Sensei Haruka',
        'avatarUrl': 'https://example.com/haruka.png',
        'expertise': 'Luyện thi N2 & Kaiwa',
        'bio': '8 năm giảng dạy JLPT tại Tokyo.',
        'jlptLevel': 'N1',
        'teachingJlptLevels': <String>['N3', 'N2', 'N1'],
        'yearsOfExperience': 8,
        'workplace': 'Riki Academy Tokyo',
        'isBookable': true,
        'averageRating': 4.8,
        'reviewCount': 24,
        'recruitingCohortCount': 3,
        'openRecruitingCohortCount': 2,
        'completedCohortCount': 11,
      }).toDomain();

      expect(full.id, 21);
      expect(full.jlptCertificate, 'N1');
      expect(full.jlptLevels, <String>['N3', 'N2', 'N1']);
      expect(full.averageRating, 4.8);
      expect(full.reviewCount, 24);
      expect(full.yearsOfExperience, 8);
      expect(full.recruitingCohortCount, 3);
      expect(full.openRecruitingCohortCount, 2);
      expect(full.completedCohortCount, 11);
      expect(full.isBookable, isTrue);

      final minimal = BookableMentorDto.fromJson(const <String, Object?>{
        'id': 9,
        'name': 'Sensei Minimal',
      }).toDomain();
      expect(minimal.id, 9);
      expect(minimal.reviewCount, 0);
      expect(minimal.openRecruitingCohortCount, 0);
      expect(minimal.completedCohortCount, 0);
      expect(minimal.isBookable, isTrue);
    });
  });

  group('Teacher Learning Home & Overview Navigation', () {
    testWidgets(
      'Home replaces Phòng họp with Học cùng Giáo viên + pending badge and opens Overview',
      (tester) async {
        final harness = await _pumpWorkspaceApp(
          tester,
          initialLocation: AppRoutes.home,
          homeworkPendingCount: 3,
        );
        addTearDown(harness.dispose);

        expect(
          find.byKey(const ValueKey<String>('home_meeting_fallback_card')),
          findsNothing,
        );
        expect(find.text('Phòng họp'), findsNothing);

        final card = find.byKey(
          const ValueKey<String>('home_teacher_learning_card'),
        );
        await tester.scrollUntilVisible(card, 300);
        await tester.pumpAndSettle();

        expect(card, findsOneWidget);
        expect(find.text('Học cùng Giáo viên'), findsOneWidget);
        expect(
          find.text(
            'Khám phá lớp học, quản lý lịch học và kết nối với giáo viên.',
          ),
          findsOneWidget,
        );
        expect(find.text('3'), findsWidgets);

        await tester.tap(card);
        await tester.pumpAndSettle();

        expect(find.byType(TeacherLearningOverviewScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Overview renders all 5 cards, real summary & upcoming session, and navigates to all 5 destinations',
      (tester) async {
        final harness = await _pumpWorkspaceApp(
          tester,
          initialLocation: AppRoutes.teacherLearning,
          homeworkPendingCount: 2,
          includeUpcomingMeeting: true,
        );
        addTearDown(harness.dispose);

        expect(find.byType(TeacherLearningOverviewScreen), findsOneWidget);
        expect(find.text('Lớp đang học'), findsNothing);
        expect(find.text('BTVN cần làm'), findsNothing);
        expect(find.text('Buổi sắp tới'), findsNothing);
        expect(
          find.text(
            'Quản lý lớp học nhóm, bài tập, lịch học và kết nối với giáo viên.',
          ),
          findsNothing,
        );
        expect(
          find.byKey(
            const ValueKey<String>('teacher_learning_upcoming_session_card'),
          ),
          findsOneWidget,
        );
        expect(find.text('Giáo viên: Sensei Haruka'), findsOneWidget);

        // 1. Lớp của tôi
        expect(tester.takeException(), isNull);
        await tester.tap(
          find.byKey(const ValueKey<String>('teacher_learning_my_courses_card')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(LearnerMyCoursesScreen), findsOneWidget);
        expect(find.text('Lớp của tôi'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(find.byIcon(Icons.arrow_back).first);
        await tester.pumpAndSettle();
        expect(find.byType(TeacherLearningOverviewScreen), findsOneWidget);

        // 2. Bài tập về nhà
        await tester.tap(
          find.byKey(const ValueKey<String>('teacher_learning_homework_card')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(LearnerHomeworkHubScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(find.byIcon(Icons.arrow_back).first);
        await tester.pumpAndSettle();

        // 3. Lịch học
        final scheduleCard = find.byKey(
          const ValueKey<String>('teacher_learning_schedule_card'),
        );
        await tester.scrollUntilVisible(scheduleCard, 200);
        await tester.pumpAndSettle();
        await tester.tap(scheduleCard);
        await tester.pumpAndSettle();
        expect(find.byType(LearnerCalendarScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
        harness.router.pop();
        await tester.pumpAndSettle();

        // 4. Khám phá lớp học
        final cohortsCard = find.byKey(
          const ValueKey<String>('teacher_learning_cohorts_card'),
        );
        await tester.scrollUntilVisible(cohortsCard, 200);
        await tester.pumpAndSettle();
        await tester.tap(cohortsCard);
        await tester.pumpAndSettle();
        expect(find.byType(LearnerCohortsScreen), findsOneWidget);
        expect(find.text('Khám phá lớp học'), findsOneWidget);
        expect(tester.takeException(), isNull);
        harness.router.pop();
        await tester.pumpAndSettle();

        // 5. Tìm Giáo viên
        final mentorsCard = find.byKey(
          const ValueKey<String>('teacher_learning_mentors_card'),
        );
        await tester.scrollUntilVisible(mentorsCard, 200);
        await tester.pumpAndSettle();
        await tester.tap(mentorsCard);
        await tester.pumpAndSettle();
        expect(find.byType(LearnerMentorDiscoveryScreen), findsOneWidget);
        expect(find.text('Tìm Giáo viên'), findsOneWidget);

        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Tìm Giáo viên & Public Profile under AppTheme.light', () {
    testWidgets(
      'Mentor Discovery shows ratings, experience, recruiting filter and navigates to Profile',
      (tester) async {
        final harness = await _pumpWorkspaceApp(
          tester,
          initialLocation: AppRoutes.learnerMentors,
        );
        addTearDown(harness.dispose);

        expect(find.byType(LearnerMentorDiscoveryScreen), findsOneWidget);
        expect(find.text('Sensei Haruka'), findsOneWidget);
        expect(find.text('4.8 (24)'), findsOneWidget);
        expect(find.text('8 năm kinh nghiệm'), findsOneWidget);
        expect(find.text('2 lớp đang mở'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('mentor_filter_jlpt')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('mentor_filter_only_recruiting')),
          findsOneWidget,
        );

        await tester.tap(find.text('Xem hồ sơ').first);
        await tester.pumpAndSettle();

        expect(find.byType(LearnerMentorProfileScreen), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Đánh giá từ học viên'),
          200,
        );
        await tester.pumpAndSettle();
        expect(find.text('Đánh giá từ học viên'), findsOneWidget);
        expect(find.text('Học viên lớp nhóm'), findsOneWidget);
        expect(find.text('Giáo viên giảng dạy rất dễ hiểu.'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}

class _WorkspaceHarness {
  const _WorkspaceHarness(this.router, this.session);

  final GoRouter router;
  final AuthSessionController session;

  void dispose() {
    router.dispose();
    session.dispose();
  }
}

Future<_WorkspaceHarness> _pumpWorkspaceApp(
  WidgetTester tester, {
  required String initialLocation,
  int homeworkPendingCount = 0,
  bool includeUpcomingMeeting = false,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final session = createTestAuthSession();
  final router = createAppRouter(
    authSession: session,
    initialLocation: initialLocation,
  );

  final upcoming = includeUpcomingMeeting
      ? UpcomingMeeting(
          bookingId: 101,
          scheduledAt: MentorTimestamp.parse(
            DateTime.now()
                .add(const Duration(hours: 2))
                .toUtc()
                .toIso8601String(),
          ),
          meetingUri: Uri.parse(
            'https://riki-path-web.vercel.app/meeting-room/5d75c4cc-5404-4f9a-91e8-b8596f31d2a2',
          ),
          status: MentorMeetingStatus.accepted,
          mentorName: 'Sensei Haruka',
          courseName: 'JLPT N2 Chuyên sâu Tối',
        )
      : null;

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authSessionControllerProvider.overrideWithValue(session),
        homeRepositoryProvider.overrideWithValue(const FixtureHomeRepository()),
        learningRepositoryProvider.overrideWithValue(
          const FixtureLearningRepository(),
        ),
        analyticsRepositoryProvider.overrideWithValue(const _StubAnalytics()),
        notificationRepositoryProvider.overrideWithValue(
          const _StubNotificationRepo(),
        ),
        practiceSessionRepositoryProvider.overrideWithValue(
          _StubPracticeRepo(),
        ),
        sidebarCountersRepositoryProvider.overrideWithValue(
          _StubSidebarCountersRepo(homeworkPendingCount: homeworkPendingCount),
        ),
        learnerMyCoursesProvider.overrideWith(_StubMyCoursesController.new),
        upcomingMeetingProvider.overrideWithValue(
          AsyncData<UpcomingMeeting?>(upcoming),
        ),
        learnerAllHomeworkProvider.overrideWith(
          (ref) async => <CohortHomeworkAssignment>[
            CohortHomeworkAssignment(
              id: 701,
              title: 'Bài tập Kanji N2 tuần 1',
              status: 'Assigned',
              assignmentScope: 'CohortCommon',
              cohortId: 10,
              cohortName: 'JLPT N2 Chuyên sâu Tối',
              dueAt: DateTime.now().add(const Duration(days: 2)),
            ),
          ],
        ),
        cohortWorkspaceV2RepositoryProvider.overrideWithValue(null),
        learnerCalendarEventsProvider.overrideWith(
          (ref) async => <SakuraCalendarEvent>[],
        ),
        learnerCalendarSrsEventsProvider.overrideWith(
          (ref) async => <SakuraCalendarEvent>[],
        ),
        learnerCalendarLearningEventsProvider.overrideWith(
          (ref) async => <SakuraCalendarEvent>[],
        ),
        learnerCalendarHomeworkEventsProvider.overrideWith(
          (ref) async => <SakuraCalendarEvent>[],
        ),
        learnerCalendarExamEventsProvider.overrideWith(
          (ref) async => <SakuraCalendarEvent>[],
        ),
        learnerCohortDiscoveryProvider.overrideWith(
          _StubCohortDiscoveryController.new,
        ),
        learnerMentorRepositoryProvider.overrideWithValue(_StubMentorRepo()),
        mentorPublishedCohortsProvider.overrideWith(
          (ref, mentorId) async => _sampleCohorts,
        ),
        learnerMentorReviewSummaryProvider.overrideWith(
          (ref, mentorId) async => MentorCohortReviewSummary(
            mentorId: mentorId,
            averageRating: 4.8,
            reviewCount: 24,
            comments: <CohortReviewComment>[
              CohortReviewComment(
                rating: 5,
                comment: 'Giáo viên giảng dạy rất dễ hiểu.',
                createdAtUtc: DateTime.utc(2026, 11, 20),
              ),
            ],
          ),
        ),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light,
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        builder: (context, child) =>
            RikiToastHost(child: child ?? const SizedBox.shrink()),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return _WorkspaceHarness(router, session);
}

final _sampleCohorts = <StudyCohortSummary>[
  StudyCohortSummary(
    id: 10,
    planId: 2,
    name: 'JLPT N2 Chuyên sâu Tối',
    mentorId: 21,
    mentorName: 'Sensei Haruka',
    startsAt: DateTime.utc(2026, 12, 10, 12, 0),
    endsAt: DateTime.utc(2027, 2, 10, 13, 30),
    capacity: 6,
    enrolledCount: 4,
    seatsAvailable: 2,
    status: 'Recruiting',
    level: 'N2',
    totalSessions: 24,
    sessionMinutes: 90,
    price: 2500000,
    enrollmentClosesAtUtc: DateTime.utc(2026, 12, 9, 12, 0),
    requiresEntitlement: false,
    hasApprovedEntitlement: false,
    entitlementReference: null,
    entitlementStatusMessage: null,
    myEnrollmentCourseId: null,
    myEnrollmentStatus: null,
    enrollmentOpen: true,
    sessions: const <CohortSessionSlot>[],
    intensity: 'Standard',
    intensityLabel: 'Tiêu chuẩn',
    sessionsPerWeek: 3,
  ),
];

class _StubMyCoursesController extends LearnerMyCoursesController {
  @override
  Future<List<LearnerStudyCourseDetail>> build() async => <LearnerStudyCourseDetail>[
    LearnerStudyCourseDetail(
      id: 101,
      name: 'JLPT N2 Chuyên sâu Tối',
      planId: 2,
      cohortId: 10,
      sessionType: 'Group',
      level: 'N2',
      mentorId: 21,
      mentorName: 'Sensei Haruka',
      durationMonths: 2,
      sessionsPerWeek: 3,
      totalSessions: 24,
      sessionMinutes: 90,
      amount: 2500000,
      paymentStatus: 'Paid',
      status: 'Active',
      startsAt: DateTime.utc(2026, 12, 1, 12),
      endsAt: DateTime.utc(2027, 2, 1, 13, 30),
      completedAt: null,
      eligibility: const CourseEligibilitySummary(
        canClaim: false,
        passedOnTimeHomework: 2,
        requiredHomework: 10,
        absentSessions: 0,
        countedSessions: 12,
        reasons: <String>[],
      ),
      sessions: const <CourseSessionItem>[],
      requests: const <CourseRetakeRequestItem>[],
    ),
  ];
}

class _StubCohortDiscoveryController extends LearnerCohortDiscoveryController {
  @override
  Future<CohortDiscoveryData> build() async => CohortDiscoveryData(
    cohorts: _sampleCohorts,
    entitlements: const <CohortEntitlementItem>[],
  );
}

class _StubMentorRepo implements LearnerMentorRepository {
  static final _mentors = <BookableMentor>[
    const BookableMentor(
      id: 21,
      name: 'Sensei Haruka',
      headline: 'Chuyên gia luyện thi JLPT N2 & Kaiwa',
      bio: '8 năm kinh nghiệm giảng dạy tiếng Nhật cho học viên Việt Nam.',
      jlptLevels: <String>['N3', 'N2', 'N1'],
      teachingMethod: 'Riki Academy Tokyo',
      jlptCertificate: 'N1',
      averageRating: 4.8,
      reviewCount: 24,
      yearsOfExperience: 8,
      recruitingCohortCount: 3,
      openRecruitingCohortCount: 2,
      completedCohortCount: 11,
      isBookable: true,
    ),
    const BookableMentor(
      id: 22,
      name: 'Sensei Kenji',
      headline: 'Nền tảng vững chắc N5–N4',
      bio: 'Chú trọng phát âm và ngữ pháp thực hành.',
      jlptLevels: <String>['N5', 'N4'],
      teachingMethod: 'RikiPath Online',
      jlptCertificate: 'N1',
      averageRating: 4.7,
      reviewCount: 12,
      yearsOfExperience: 5,
      recruitingCohortCount: 0,
      openRecruitingCohortCount: 0,
      completedCohortCount: 6,
      isBookable: true,
    ),
  ];

  @override
  Future<List<BookableMentor>> loadMentors() async => _mentors;

  @override
  Future<BookableMentor?> loadPublicProfile(int mentorId) async =>
      _mentors.where((m) => m.id == mentorId).firstOrNull;
}

class _StubSidebarCountersRepo implements SidebarCountersRepository {
  const _StubSidebarCountersRepo({required this.homeworkPendingCount});

  final int homeworkPendingCount;

  @override
  Future<SidebarCountersSnapshot> loadMyCounters() async =>
      SidebarCountersSnapshot(
        role: 'Learner',
        counters: <String, SidebarCounterItem>{
          'learner.homework_pending': SidebarCounterItem(
            key: 'learner.homework_pending',
            count: homeworkPendingCount,
            kind: 'ActionRequired',
          ),
        },
      );
}

class _StubAnalytics implements AnalyticsRepository {
  const _StubAnalytics();

  @override
  Future<LearnerAnalytics> loadLearnerAnalytics() async =>
      const LearnerAnalytics(
        streakDays: 5,
        completedLessons: 12,
        totalLessons: 40,
        skills: <SkillBreakdown>[],
      );
}

class _StubNotificationRepo implements NotificationRepository {
  const _StubNotificationRepo();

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

class _StubPracticeRepo implements PracticeSessionRepository {
  @override
  Future<DemoPracticeSessions?> load({
    required List<DemoReviewCard> reviewCards,
    required DemoMockTest mockTest,
  }) async => DemoPracticeSessions(
    reviewSession: DemoReviewSession(cards: reviewCards),
  );

  @override
  Future<void> reset() async {}

  @override
  Future<void> save(DemoPracticeSessions sessions) async {}
}
