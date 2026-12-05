import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/router/navigation_helpers.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/notifications/riki_toast_service.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/cohorts/application/cohort_controller.dart';
import 'package:rikipath_mobile/features/cohorts/domain/study_cohort.dart';
import 'package:rikipath_mobile/features/home/application/sidebar_counters_controller.dart';
import 'package:rikipath_mobile/features/meeting/application/meeting_link_launcher.dart';
import 'package:rikipath_mobile/features/meeting/application/upcoming_meeting_provider.dart';
import 'package:rikipath_mobile/features/meeting/domain/meeting_models.dart';
import 'package:rikipath_mobile/features/meeting/domain/meeting_native_rollout.dart';
import 'package:rikipath_mobile/features/meeting/domain/meeting_room.dart';
import 'package:rikipath_mobile/features/meeting/domain/upcoming_meeting.dart';

/// Dedicated Learner hub matching Web's "Học cùng Giáo viên" sidebar group.
class TeacherLearningOverviewScreen extends ConsumerWidget {
  const TeacherLearningOverviewScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    Future<void> settle(Future<Object?> request) async {
      try {
        await request;
      } catch (_) {
        // Each section degrades independently.
      }
    }

    await Future.wait(<Future<void>>[
      settle(ref.refresh(learnerMyCoursesProvider.future)),
      settle(ref.read(sidebarCountersProvider.notifier).refresh()),
    ]);
  }

  Future<void> _joinUpcomingSession(
    BuildContext context,
    WidgetRef ref,
    Uri uri,
  ) async {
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final coursesAsync = ref.watch(learnerMyCoursesProvider);
    final counters = ref.watch(sidebarCountersProvider).value;
    final upcomingMeeting = ref.watch(upcomingMeetingProvider).value;

    final courses =
        coursesAsync.value ?? const <LearnerStudyCourseDetail>[];
    final activeClassCount = courses
        .where((c) => c.status == 'Active' || c.status == 'Ready')
        .length;
    final awaitingPaymentCount = courses
        .where((c) => c.isAwaitingPayment)
        .length;
    final homeworkPendingCount = counters?.homeworkPendingCount ?? 0;

    return Scaffold(
      key: const ValueKey<String>('teacher_learning_overview_screen'),
      backgroundColor: AppColors.learnerBackground,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          key: const ValueKey<String>('teacher_learning_back_button'),
          icon: const Icon(Icons.arrow_back),
          onPressed: () => popOrGo(context, AppRoutes.home),
        ),
        title: Text(l10n.homeTeacherLearningTitle),
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          color: AppColors.brandPrimary,
          onRefresh: () => _refresh(ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              AppSpacing.space4,
              AppSpacing.screenHorizontal,
              AppSpacing.space8,
            ),
            children: [
              if (upcomingMeeting != null) ...[
                _UpcomingSessionCard(
                  meeting: upcomingMeeting,
                  onOpenDetail: () => context.push(
                    AppRoutes.learnerCohortDetail(upcomingMeeting.bookingId),
                  ),
                  onJoin: () => _joinUpcomingSession(
                    context,
                    ref,
                    upcomingMeeting.meetingUri,
                  ),
                ),
                const SizedBox(height: AppSpacing.space4),
              ],
              SakuraNavigationCard(
                key: const ValueKey<String>('teacher_learning_my_courses_card'),
                icon3d: Sakura3DIconType.classroom,
                fallbackIcon: Icons.groups_outlined,
                title: 'Lớp của tôi',
                description:
                    'Quản lý lớp đã tham gia, lịch học và hoạt động lớp.',
                descriptionMaxLines: 2,
                badge: activeClassCount > 0
                    ? RikiStatusBadge(
                        label: '$activeClassCount lớp',
                        tone: RikiStatusTone.brand,
                      )
                    : awaitingPaymentCount > 0
                    ? RikiStatusBadge(
                        label: '$awaitingPaymentCount chờ thanh toán',
                        tone: RikiStatusTone.warning,
                      )
                    : null,
                onTap: () => context.push(AppRoutes.learnerMyCourses),
              ),
              const SizedBox(height: AppSpacing.space3),
              SakuraNavigationCard(
                key: const ValueKey<String>('teacher_learning_homework_card'),
                icon3d: Sakura3DIconType.essay,
                fallbackIcon: Icons.assignment_outlined,
                title: 'Bài tập về nhà',
                description:
                    'Xem bài được giao, nộp bài và theo dõi phản hồi giáo viên.',
                descriptionMaxLines: 2,
                badge: homeworkPendingCount > 0
                    ? RikiCountBadge(count: homeworkPendingCount)
                    : null,
                onTap: () => context.push(AppRoutes.homework),
              ),
              const SizedBox(height: AppSpacing.space3),
              SakuraNavigationCard(
                key: const ValueKey<String>('teacher_learning_schedule_card'),
                icon3d: Sakura3DIconType.calendar,
                fallbackIcon: Icons.calendar_month_outlined,
                title: 'Lịch học',
                description:
                    'Xem buổi học sắp tới, lịch đã qua và tham gia lớp trực tuyến.',
                descriptionMaxLines: 2,
                badge: upcomingMeeting != null
                    ? const RikiStatusBadge(
                        label: 'Sắp tới',
                        tone: RikiStatusTone.info,
                      )
                    : null,
                onTap: () => context.push(AppRoutes.calendar),
              ),
              const SizedBox(height: AppSpacing.space3),
              SakuraNavigationCard(
                key: const ValueKey<String>('teacher_learning_cohorts_card'),
                icon3d: Sakura3DIconType.lesson,
                fallbackIcon: Icons.explore_outlined,
                title: 'Khám phá lớp học',
                description:
                    'Tìm lớp ôn JLPT theo nhóm phù hợp trình độ và thời gian.',
                descriptionMaxLines: 2,
                onTap: () => context.push(AppRoutes.learnerCohorts),
              ),
              const SizedBox(height: AppSpacing.space3),
              SakuraNavigationCard(
                key: const ValueKey<String>('teacher_learning_mentors_card'),
                icon3d: Sakura3DIconType.mentor,
                fallbackIcon: Icons.people_outline_rounded,
                title: 'Tìm Giáo viên',
                description:
                    'Khám phá hồ sơ giáo viên, trình độ JLPT và lớp đang mở.',
                descriptionMaxLines: 2,
                onTap: () => context.push(AppRoutes.learnerMentors),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpcomingSessionCard extends StatelessWidget {
  const _UpcomingSessionCard({
    required this.meeting,
    required this.onOpenDetail,
    required this.onJoin,
  });

  final UpcomingMeeting meeting;
  final VoidCallback onOpenDetail;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    final scheduled = meeting.scheduledAt.displayValue;
    final material = MaterialLocalizations.of(context);
    final date = material.formatMediumDate(scheduled);
    final time = material.formatTimeOfDay(
      TimeOfDay.fromDateTime(scheduled),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    final mentor = meeting.mentorName?.trim();
    final courseName = meeting.courseName?.trim();
    final status = meeting.status == MentorMeetingStatus.accepted
        ? context.l10n.mentorStatusAccepted
        : context.l10n.mentorStatusAssigned;

    return RikiCard(
      key: const ValueKey<String>('teacher_learning_upcoming_session_card'),
      borderColor: AppFeatureTones.meeting.border,
      backgroundColor: AppColors.surface,
      boxShadow: AppShadows.cardSoft,
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const RikiFeatureIcon(
                icon: Icons.videocam_outlined,
                icon3d: Sakura3DIconType.classroom,
                tone: AppFeatureTones.meeting,
              ),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      courseName != null && courseName.isNotEmpty
                          ? courseName
                          : context.l10n.homeUpcomingMeetingTitle,
                      style: AppTypography.cardTitle,
                    ),
                    if (mentor != null && mentor.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.space1),
                      Text(
                        'Giáo viên: $mentor',
                        style: AppTypography.bodySmall,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.space1),
                    Text(
                      context.l10n.homeMeetingSchedule(date, time),
                      style: AppTypography.metadata,
                    ),
                    const SizedBox(height: AppSpacing.space1),
                    Text(
                      status,
                      style: AppTypography.badgeText.copyWith(
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space3),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                key: const ValueKey<String>(
                  'teacher_learning_upcoming_detail_btn',
                ),
                onPressed: onOpenDetail,
                style: TextButton.styleFrom(
                  foregroundColor: AppFeatureTones.meeting.foreground,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space3,
                    vertical: AppSpacing.space2,
                  ),
                ),
                child: Text(context.l10n.meetingDetailsAction),
              ),
              const SizedBox(width: AppSpacing.space2),
              Flexible(
                child: FilledButton.icon(
                  key: const ValueKey<String>(
                    'teacher_learning_upcoming_join_btn',
                  ),
                  onPressed: onJoin,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space4,
                      vertical: AppSpacing.space2,
                    ),
                    backgroundColor: AppColors.brandPrimary,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.videocam_rounded, size: 18),
                  label: Text(
                    context.l10n.meetingEnterRoom,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
