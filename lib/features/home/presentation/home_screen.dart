import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/notifications/riki_toast_service.dart';
import 'package:rikipath_mobile/core/widgets/sakura_scroll_scaffold.dart';
import 'package:rikipath_mobile/features/analytics/application/analytics_controller.dart';
import 'package:rikipath_mobile/features/analytics/domain/learner_analytics.dart';
import 'package:rikipath_mobile/features/cohorts/application/cohort_controller.dart';
import 'package:rikipath_mobile/features/home/application/home_controller.dart';
import 'package:rikipath_mobile/features/home/application/learning_moments_controller.dart';
import 'package:rikipath_mobile/features/home/application/sidebar_counters_controller.dart';
import 'package:rikipath_mobile/features/home/domain/learning_moment.dart';
import 'package:rikipath_mobile/features/home/presentation/widgets/home_dashboard_view.dart';
import 'package:rikipath_mobile/features/home/presentation/widgets/home_header.dart';
import 'package:rikipath_mobile/features/learning/application/learner_journey_controller.dart';
import 'package:rikipath_mobile/features/learning/application/learning_controller.dart';
import 'package:rikipath_mobile/features/learning/application/standard_roadmap_controller.dart';
import 'package:rikipath_mobile/features/meeting/application/meeting_link_launcher.dart';
import 'package:rikipath_mobile/features/meeting/application/upcoming_meeting_provider.dart';
import 'package:rikipath_mobile/features/meeting/domain/meeting_native_rollout.dart';
import 'package:rikipath_mobile/features/meeting/domain/meeting_room.dart';
import 'package:rikipath_mobile/features/notifications/application/notification_controller.dart';
import 'package:rikipath_mobile/features/practice/application/daily_review_controller.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final Set<String> _dismissedMomentKeys = <String>{};

  LearningMoment? _selectVisibleMoment(PendingLearningMoments? snapshot) {
    final items = snapshot?.items ?? const <LearningMoment>[];
    for (final moment in items) {
      if (_dismissedMomentKeys.contains(moment.occurrenceKey)) continue;
      if (describeLearningMoment(moment) != null) return moment;
    }
    return null;
  }

  Future<void> _claimAndNavigateMoment(LearningMoment moment) async {
    setState(() => _dismissedMomentKeys.add(moment.occurrenceKey));
    try {
      await ref.read(learningMomentsRepositoryProvider).claim(moment.occurrenceKey);
      ref.invalidate(pendingLearningMomentsProvider);
      ref.invalidate(learnerAchievementsProvider);
    } catch (_) {
      // Never block user navigation if claim network call flakes.
    }
    if (!mounted) return;
    final route = _resolveMomentRoute(moment);
    if (route != null) {
      context.push(route);
    }
  }

  Future<void> _dismissMoment(LearningMoment moment) async {
    setState(() => _dismissedMomentKeys.add(moment.occurrenceKey));
    try {
      await ref.read(learningMomentsRepositoryProvider).claim(moment.occurrenceKey);
      ref.invalidate(pendingLearningMomentsProvider);
    } catch (_) {
      // Kept dismissed locally for this visit.
    }
  }

  String? _resolveMomentRoute(LearningMoment moment) {
    final href = (moment.ctaHref ?? '').trim().toLowerCase();
    if (href.contains('placement')) return AppRoutes.placementTest;
    if (href.contains('daily-srs') || href.contains('review')) {
      return AppRoutes.dailyReview;
    }
    if (href.contains('mock-test')) return AppRoutes.practice;
    if (href.contains('roadmap') || href.contains('learning-path')) {
      return AppRoutes.learnRoadmap;
    }
    if (href.contains('goal') || href.contains('onboarding')) {
      return AppRoutes.profileJlptGoal;
    }
    return switch (moment.type) {
      'PLACEMENT_COMPLETED' => AppRoutes.learnRoadmap,
      'LEARNING_PATH_CREATED' => AppRoutes.learnRoadmap,
      'DAILY_SRS_COMPLETED' => AppRoutes.dailyReview,
      'MOCK_TEST_COMPLETED' => AppRoutes.practice,
      _ => AppRoutes.learn,
    };
  }

  @override
  Widget build(BuildContext context) {
    final dashboardState = ref.watch(homeControllerProvider);
    final journeyState = ref.watch(learnerJourneyControllerProvider);
    final learningState = ref.watch(learningControllerProvider);
    final analyticsState = ref.watch(learnerAnalyticsControllerProvider);
    final roadmapState = journeyState.value?.hasSelectedLevel == true
        ? ref.watch(standardRoadmapProvider)
        : null;
    final dailyReviewState = ref.watch(dailyReviewControllerProvider);
    final notificationState = ref.watch(notificationControllerProvider);
    final upcomingMeetingState = ref.watch(upcomingMeetingProvider);
    final sidebarCounters = ref.watch(sidebarCountersProvider).value;
    final pendingMoment = _selectVisibleMoment(
      ref.watch(pendingLearningMomentsProvider).value,
    );
    final analytics = analyticsState.value;
    final liveStreak = analytics?.isAvailable(AnalyticsSection.streak) == true
        ? analytics?.streakDays
        : null;

    return SakuraScrollScaffold(
      backgroundColor: AppColors.learnerBackground,
      appBarBuilder: (context, isScrolled) => HomeHeader(
        isScrolled: isScrolled,
        streakDays: liveStreak,
        isStreakLoading: analyticsState.isLoading,
        unreadNotificationCount: notificationState.value?.unreadCount,
        onNotificationsPressed: () => context.push(AppRoutes.notifications),
        onCalendarPressed: () => context.push(AppRoutes.calendar),
      ),
      body: SafeArea(
        top: false,
        child: HomeDashboardView(
          dashboardState: dashboardState,
          journeyState: journeyState,
          learningState: learningState,
          analyticsState: analyticsState,
          roadmapState: roadmapState,
          dailyReviewState: dailyReviewState,
          upcomingMeetingState: upcomingMeetingState,
          srsDueCount: sidebarCounters?.srsDueCount ?? 0,
          homeworkPendingCount: sidebarCounters?.homeworkPendingCount ?? 0,
          pendingMoment: pendingMoment,
          onClaimMoment: _claimAndNavigateMoment,
          onDismissMoment: _dismissMoment,
          onRefreshLive: () => _refreshLiveData(ref),
          onRetryHome: ref.read(homeControllerProvider.notifier).retry,
          onRetryLearning: ref.read(learningControllerProvider.notifier).retry,
          onRetryAnalytics: ref
              .read(learnerAnalyticsControllerProvider.notifier)
              .retry,
          onRetryPractice: ref
              .read(dailyReviewControllerProvider.notifier)
              .retry,
          onOpenLearning: () {
            final journey = journeyState.value;
            final learning = learningState.value;
            if (journey?.hasSelectedLevel != true || learning == null) {
              context.go(AppRoutes.learn);
              return;
            }
            if (!learning.hasCurrentLesson) {
              context.push(AppRoutes.learnRoadmap);
              return;
            }
            context.push(AppRoutes.lesson(learning.currentLesson.routeId));
          },
          onOpenRoadmap: () {
            if (journeyState.value?.hasSelectedLevel == true) {
              context.push(AppRoutes.learnRoadmap);
            } else {
              context.go(AppRoutes.learn);
            }
          },
          onOpenNotebook: () => context.go(AppRoutes.notebook),
          onOpenPractice: () {
            context.go(AppRoutes.practice);
          },
          onOpenReview: () => context.push(AppRoutes.dailyReview),
          onOpenAnalytics: () => context.push(AppRoutes.analytics),
          onOpenCalendarDate: (date) =>
              context.push(AppRoutes.calendarOn(date)),
          onOpenMeeting: () => context.push(AppRoutes.learnerMyCourses),
          onOpenMeetingDetail: (courseId) =>
              context.push(AppRoutes.learnerCohortDetail(courseId)),
          onJoinMeeting: (uri) => _openMeeting(ref, context, uri),
          onOpenVocabulary: () => context.push(AppRoutes.vocabulary),
          onOpenGrammar: () => context.push(AppRoutes.grammar),
          onOpenWriting: () => context.push(AppRoutes.writingHiragana),
        ),
      ),
    );
  }
}

Future<void> _openMeeting(WidgetRef ref, BuildContext context, Uri uri) async {
  final room = MeetingRoomReference.resolve(webUri: uri);
  if (MeetingNativeRollout.isEnabled) {
    if (room == null) {
      ref
          .read(rikiToastServiceProvider.notifier)
          .error(
            title: context.l10n.meetingOpenFailedTitle,
            description: context.l10n.meetingLinkInvalid,
          );
      return;
    }
    await context.push(AppRoutes.meetingRoom(room.roomId), extra: room);
    return;
  }
  final opened = await ref.read(meetingLinkLauncherProvider).open(uri);
  if (opened || !context.mounted) return;
  ref
      .read(rikiToastServiceProvider.notifier)
      .error(
        title: context.l10n.meetingOpenFailedTitle,
        description: context.l10n.meetingOpenFailedDescription,
      );
}

Future<void> _refreshLiveData(WidgetRef ref) async {
  Future<void> settle(Future<Object?> request) async {
    try {
      await request;
    } catch (_) {
      // Each live section owns and renders its error independently.
    }
  }

  await Future.wait(<Future<void>>[
    settle(ref.refresh(homeControllerProvider.future)),
    settle(ref.refresh(learningControllerProvider.future)),
    settle(ref.refresh(learnerAnalyticsControllerProvider.future)),
    settle(ref.refresh(notificationControllerProvider.future)),
    settle(ref.refresh(learnerMyCoursesProvider.future)),
    settle(ref.refresh(dailyReviewControllerProvider.future)),
    settle(ref.read(sidebarCountersProvider.notifier).refresh()),
    settle(ref.refresh(pendingLearningMomentsProvider.future)),
  ]);
}
